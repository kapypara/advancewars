//! Lifted Advance Wars campaign/save unlock bitsets (`0x0201_F9A8`) and mission record accessors (`0x0201_F9F0`).

const std = @import("std");
const rt = @import("runtime");
const legacy_clusters = @import("../legacy_clusters.zig");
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

fn setCampaignModeAndUnlock(
    comptime mode_val: u8,
    comptime mode_ptr_ref: u32,
    comptime tbl_ref: u32,
    comptime idx_ptr_ref: u32,
    comptime tbl_plus4_first: bool,
    comptime proc_ref: u32,
    comptime ret1: u32,
    comptime ret2: u32,
) void {
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const st_ptr = abi.read32(mode_ptr_ref);
    rt.r[4] = st_ptr;
    abi.write8(st_ptr +% 1, mode_val);
    abi.setRegNz(&rt.r[0], mode_val);
    if (!abi.call(map.overlay.mapLookupIndexAndPopulateMapsAbi, ret1)) return;

    abi.fetches(if (tbl_plus4_first) 13 else 14);
    const val = if (tbl_plus4_first)
        abi.read8(abi.read8(abi.read32(idx_ptr_ref) +% 0x1F) +% (abi.read32(tbl_ref) +% 4))
    else
        abi.read8(abi.read8(abi.read32(idx_ptr_ref) +% 0x20) +% (abi.read32(tbl_ref) +% 4));
    abi.write8(st_ptr +% 2, val);
    rt.r[0] = abi.read32(proc_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procSpawnChildAbi, ret2)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Complete map summary `0x0803AE0C` and set overlay flag `[0x0803B364]` via `0x08015824(..., 2)` (`0x0803B350`).
pub fn campaignMapSummaryFinishAbi() callconv(.c) void {
    if (!abi.enter(0x0803B350)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(campaignFlowPathReconstructAbi, 0x0803B357)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x0803B364);
    abi.setRegNz(&rt.r[1], 2);
    if (!abi.call(sprite_anim.oamQueuePushIndexedAbi, 0x0803B35F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Look up CO display metric `0x08040310([0x0803B390])`, offset/mask, and draw label via `0x0801B888` (`0x0803B368`).
pub fn campaignCoDisplayMetricDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0803B368)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read8(abi.read32(0x0803B390));
    if (!abi.call(save_flags.campaignMissionEntryField08Abi, 0x0803B373)) return;

    abi.fetches(14);
    const val = (abi.read16(abi.read32(0x0803B394)) +% rt.r[0]) & abi.read32(0x0803B398);
    abi.setRegNz(&rt.r[0], val);
    rt.r[1] = abi.read8(abi.read32(0x0803B39C));
    rt.r[2] = abi.read32(0x0803B3A0);
    rt.r[3] = abi.read32(0x0803B3A4);
    if (!hw.drawDispatchCall(0x0803B38B)) return;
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

/// Load campaign mission `[0x0803CCC0]` via `0x080241DC(u8(r0))`, spawn `[0x0803CCC4]`, and populate `[0x0803CCC8]` (`0x0803CC90`).
pub fn campaignLoadMissionAndPopulateAbi() callconv(.c) void {
    if (!abi.enter(0x0803CC90)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const mission_tbl = abi.read32(0x0803CCC0);
    rt.r[4] = mission_tbl;
    rt.r[1] = rt.r[0] & 0xFF;
    rt.r[0] = mission_tbl;
    rt.updateNz(rt.r[1]);
    if (!abi.call(unit.records.initUnitRecordSupply, 0x0803CCA1)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x0803CCC4);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x0803CCA9)) return;

    abi.fetches(14);
    const dst = abi.read32(abi.read32(0x0803CCC8));
    abi.write8(dst, 0x80);
    abi.write32(dst +% 4, mission_tbl);
    const cnt: u8 = @truncate(abi.read16(abi.read32(0x0803CCCC)));
    abi.write8(dst +% 8, cnt);
    rt.r[0] = cnt;
    rt.r[1] = dst;
    rt.r[2] = abi.read32(0x0803CCC8);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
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

/// Stop/release War Room sound (`0x0803D968`) and return to menu `0x08000C54(0)` (`0x0803DDFC`).
pub fn campaignStopWarRoomMusicToMenuAbi() callconv(.c) void {
    if (!abi.enter(0x0803DDFC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(sound.startWarRoomMusicProcAbi, 0x0803DE03)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(menu.system.menuSetFlagAndSpawnProcAbi, 0x0803DE09)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Set campaign mode `0` (`[0x0803DE50]`) and select active mission map from `[0x0803DE54] + 4` (`0x0803DE28`).
pub fn campaignSelectMissionMode0Abi() callconv(.c) void {
    if (!abi.enter(0x0803DE28)) return;
    setCampaignModeAndUnlock(0, 0x0803DE50, 0x0803DE54, 0x0803DE58, true, 0x0803DE5C, 0x0803DE35, 0x0803DE4B);
}

/// Set campaign mode `1` (`[0x0803DF2C]`) and select active War Room map from `[0x0803DF30] + 4` (`0x0803DF00`).
pub fn campaignSelectWarRoomMode1Abi() callconv(.c) void {
    if (!abi.enter(0x0803DF00)) return;
    setCampaignModeAndUnlock(1, 0x0803DF2C, 0x0803DF30, 0x0803DF34, false, 0x0803DF38, 0x0803DF0D, 0x0803DF25);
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

/// Resolve bitflag `0x0801DE88(r0)` in `[0x0803F010] + 3` bitset (`0x0803EFE8`).
pub fn campaignTileInfoBitTestPlus3Abi() callconv(.c) void {
    if (!abi.enter(0x0803EFE8)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[3] = rt.r[0];
    if (!abi.call(pathfinding.findTileInfoIndex, 0x0803EFF1)) return;

    abi.fetches(19);
    const idx = rt.r[0] & 0xFFFF;
    const bit: u5 = @truncate(idx & 7);
    const addr = (idx >> 3) +% (abi.read32(0x0803F010) +% 3);
    const byte_val = abi.read8(addr);
    const res = (@as(u32, 1) << bit) & byte_val;
    rt.r[1] = idx & 7;
    rt.r[2] = byte_val;
    rt.r[3] = idx;
    abi.setRegNz(&rt.r[0], res);
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Update War Room slot `0x0803F314(u8(r0))` and commit `[0x0803F35C]` via `0x0803F628` (`0x0803F348`).
pub fn campaignWarRoomSlotUpdateCommitAbi() callconv(.c) void {
    if (!abi.enter(0x0803F348)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(campaignWarRoomSlotResetAndBuildAbi, 0x0803F353)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x0803F35C);
    if (!abi.call(campaignScoringApplyRankAndUnitsAbi, 0x0803F359)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Record mission result via `0x0803F6D8`, apply rank `0x0803F628(r1)`, and finalize `0x0803F7D4` (`0x0803F7BC`).
pub fn campaignMissionResultCommitAbi() callconv(.c) void {
    if (!abi.enter(0x0803F7BC)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const saved = rt.r[1];
    rt.r[4] = saved;
    if (!abi.call(campaignMissionResultRecordAbi, 0x0803F7C5)) return;
    abi.fetches(5);
    rt.r[0] = saved;
    if (!abi.call(campaignScoringApplyRankAndUnitsAbi, 0x0803F7CB)) return;
    abi.fetches(4);
    if (!abi.call(campaignMissionResultFinalizeMapAbi, 0x0803F7CF)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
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

/// Populate two campaign map row strips (rows `7` and `0xD`) via `0x08012A68` from `[0x0803C640]` (`0x0803C5CC`).
pub fn campaignMapRowStripsPopulateAbi() callconv(.c) void {
    if (!abi.enter(0x0803C5CC)) return;
    abi.fetches(36);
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
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r9);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);
    rt.r[13] -%= 8;

    const ptr_arg = rt.r[1];
    const col_x = ((rt.r[0] & 0xFF) +% 8) >> 3;
    const dst = abi.read32(0x0803C63C);
    const tbl = abi.read32(0x0803C640);
    const entry_off1 = @as(u32, abi.read8(ptr_arg)) *% 0x70;
    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = col_x;
    abi.setRegNz(&rt.r[1], 7);
    rt.r[2] = dst;
    rt.r[3] = abi.read32(tbl +% entry_off1 +% 4);
    if (!sprite_anim.spawnSpriteAnimCall(0x0803C611)) return;

    abi.fetches(17);
    const entry_off2 = @as(u32, abi.read8(ptr_arg)) *% 0x70;
    abi.write32(rt.r[13], 0x8000);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = col_x;
    abi.setRegNz(&rt.r[1], 0xD);
    rt.r[2] = dst;
    rt.r[3] = abi.read32(tbl +% entry_off2 +% 8);
    if (!sprite_anim.spawnSpriteAnimCall(0x0803C62F)) return;

    abi.fetches(9);
    rt.r[13] +%= 8;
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
    rt.r[7] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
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
    if (!abi.call(ui.legacy_wrap_2.func_080221D0, 0x0803C6E9)) return;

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
    if (!abi.call(campaignScoringUploadCoPortraitsAbi, 0x0803CD15)) return;

    abi.fetches(8);
    rt.r[0] = abi.read8(abi.read32(state_ref));
    rt.r[1] = abi.read32(row_ptr);
    if (!abi.call(campaignMapRowStripsPopulateAbi, 0x0803CD21)) return;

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
    if (!abi.call(campaignScoringUploadCoPortraitsAbi, 0x0803CD67)) return;

    abi.fetches(7);
    const st2 = abi.read32(state_ref);
    rt.r[0] = abi.read8(st2);
    rt.r[1] = abi.read32(st2 +% 4);
    if (!abi.call(campaignMapRowStripsPopulateAbi, 0x0803CD71)) return;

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

/// Reset campaign map transition (`0x0803E37C`, `0x0803E3BC`, `0x08042E24`) and set window `0x08011060` (`0x0803DB9C`).
pub fn campaignResetMapTransitionWinAbi() callconv(.c) void {
    if (!abi.enter(0x0803DB9C)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(save_flags.campaignSaveFlagsSnapshotAbi, 0x0803DBA3)) return;
    abi.fetches(4);
    if (!abi.call(campaignSaveShadowClearAAbi, 0x0803DBA7)) return;
    abi.fetches(4);
    if (!abi.call(ui.screens.uiMenuStepClusterAbi, 0x0803DBAB)) return;
    abi.fetches(7);
    rt.r[0] = abi.read32(0x0803DBB8);
    rt.r[1] = abi.read32(0x0803DBBC);
    rt.r[2] = abi.read32(0x0803DBC0);
    if (!abi.call(proc.fadeIoProcSpawnAbi, 0x0803DBB5)) return;
    abi.fetches(4);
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

/// Populate War Room / campaign map badge via `0x0803F3AC`, `0x080395A8`, `0x0803FB18`, and `0x0803902C` (`0x0803F244`).
pub fn campaignWarRoomBadgePopulateAbi() callconv(.c) void {
    if (!abi.enter(0x0803F244)) return;
    abi.fetches(12);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    const a0 = rt.r[0];
    const a1 = rt.r[1];
    const buf = abi.read32(0x0803F288);
    rt.r[0] = abi.read32(0x0803F28C);
    rt.r[1] = buf;
    abi.setRegNz(&rt.r[2], 1);
    if (!abi.call(campaignWarRoomEvalPassAAbi, 0x0803F259)) return;

    abi.fetches(5);
    rt.r[0] = buf;
    if (!abi.call(state.loop.setTileInfoProcPtr, 0x0803F25F)) return;

    abi.fetches(4);
    if (!abi.call(unit.records.snapshotArmyTeamIds, 0x0803F263)) return;

    abi.fetches(17);
    const char_bank = ((abi.read32(abi.read32(0x0803F290)) << 28) >> 30) << 14;
    abi.write32(rt.r[13], 5);
    rt.r[0] = char_bank +% (@as(u32, 0xC0) << 19);
    abi.setRegNz(&rt.r[1], 0);
    rt.r[2] = a0;
    rt.r[3] = a1;
    if (!abi.call(state.init.stateResetPanelAndSpawnPromptAbi, 0x0803F281)) return;

    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Apply War Room CO/turn card `r0`/`r1` via `0x0801AC1C`, `0x0803F7BC`, `0x080246E4`, and `0x08021DF8` (`0x0803F2C8`).
pub fn campaignWarRoomCoTurnCardApplyAbi() callconv(.c) void {
    if (!abi.enter(0x0803F2C8)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const a1 = rt.r[1];
    const buf = abi.read32(0x0803F30C);
    const tile_idx = ((rt.r[0] << 24) +% (@as(u32, 0xA0) << 19)) >> 24;
    abi.setRegNz(&rt.r[0], tile_idx);
    rt.r[1] = buf;
    if (!abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x0803F2DF)) return;

    abi.fetches(6);
    rt.r[0] = a1;
    rt.r[1] = buf;
    if (!abi.call(campaignMissionResultCommitAbi, 0x0803F2E7)) return;

    abi.fetches(16);
    const cfg = abi.read32(0x0803F310);
    rt.r[0] = abi.read8(cfg +% 0x34);
    rt.r[1] = abi.read8(cfg +% 0x35);
    rt.r[2] = abi.read8(cfg +% 0x36);
    rt.r[3] = abi.read8(cfg +% 0x37);
    if (!abi.call(unit.actions.reorderUnitsByArmyOrder, 0x0803F303)) return;

    abi.fetches(4);
    if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0803F307)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

const CampaignDmaPair = struct {
    src_pool: u32,
    dst_pool: u32,
    ret: u32,
};

fn uploadDmaBatch0800(comptime pairs: []const CampaignDmaPair) bool {
    inline for (pairs, 0..) |p, i| {
        abi.fetches(if (i == 0) 9 else 7);
        rt.r[0] = abi.read32(p.src_pool);
        rt.r[1] = abi.read32(p.dst_pool);
        rt.r[2] = 0x800;
        if (!abi.call(dma.copyAutoAbi, p.ret)) return false;
    }
    return true;
}

/// Initialize world/campaign screen background layer descriptors (`0x080381C4`).
pub fn campaignWorldBgLayersInitAbi() callconv(.c) void {
    if (!abi.enter(0x080381C4)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(ui.legacy_wrap_2.func_080220F8, 0x080381CB)) return;
    abi.fetches(4);
    if (!abi.call(hw.flushPaletteShadowToHwAbi, 0x080381CF)) return;

    const cfg_pools = [_]struct { u32, u32 }{
        .{ 0x08038214, 0x080381D5 },
        .{ 0x08038218, 0x080381DB },
        .{ 0x0803821C, 0x080381E1 },
        .{ 0x08038220, 0x080381E7 },
        .{ 0x08038224, 0x080381ED },
        .{ 0x08038228, 0x080381F3 },
        .{ 0x0803822C, 0x080381F9 },
        .{ 0x08038230, 0x080381FF },
        .{ 0x08038234, 0x08038205 },
    };
    inline for (cfg_pools) |p| {
        abi.fetches(5);
        rt.r[0] = abi.read32(p[0]);
        if (!abi.call(hw.setVBlankHookAbi, p[1])) return;
    }

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08038238);
    if (!abi.call(state.loop.setVBlankCallback, 0x0803820B)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x0803823C);
    if (!abi.call(state.init.stateSetActiveSceneCallbackAbi, 0x08038211)) return;

    abi.fetches(4);
    abi.popReturn();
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
    if (!abi.call(ui.legacy_wrap_2.func_080221D0, 0x080388B5)) return;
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

fn initCampaignCardDisplay(comptime cfg: CampaignCardCfg) void {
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
    if (!abi.call(campaignScoringUploadCoPortraitsAbi, cfg.ret_card)) return;

    if (cfg.portrait_args) |pa| {
        abi.fetches(5);
        abi.setRegNz(&rt.r[0], 0);
        if (!abi.call(proc.bgControlShadowSetAbi, cfg.ret_tail0)) return;

        abi.fetches(4);
        if (!abi.call(ui.legacy_wrap_2.func_080221D0, cfg.ret_tail1)) return;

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
        if (!abi.call(campaignMapRowStripsPopulateAbi, cfg.ret_tail2)) return;
        abi.fetches(6);
    }

    rt.r[13] +%= cfg.stack_bytes;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Reset campaign map state, setup BG3 window `(7, 1, 15, 16)`, query unlock byte into `[r0 + 0x20]` (`0x0803A480`).
pub fn campaignFlowResetMapAndQueryUnlockAbi() callconv(.c) void {
    if (!abi.enter(0x0803A480)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const ctx = rt.r[0];
    rt.r[4] = ctx;
    rt.r[0] = abi.read32(0x0803A4D0);
    if (!abi.call(proc.fadeBgResetAndStartAbi, 0x0803A48B)) return;

    abi.fetches(8);
    const flags_ptr = abi.read32(0x0803A4D4);
    abi.write8(flags_ptr +% 0xD, 1);
    abi.write8(flags_ptr +% 0x7, 1);
    if (!abi.call(state.init.stateClearScreenSwitchBg3Abi, 0x0803A497)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x0803A4D8);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procSpawnRootAbi, 0x0803A49F)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(sprite_anim.winTileChain3SegGAbi, 0x0803A4A5)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x0803A4AB)) return;

    abi.fetches(8);
    rt.r[0] = 7;
    rt.r[1] = 1;
    rt.r[2] = 0xF;
    rt.r[3] = 0x10;
    if (!abi.call(state.init.stateDrawFramedWindowBoxAAbi, 0x0803A4B7)) return;

    abi.fetches(5);
    rt.r[0] = ctx;
    if (!abi.call(campaignFlowBlendAndSpawnAnimAbi, 0x0803A4BD)) return;

    abi.fetches(4);
    if (!abi.call(campaignFlowRouteStepAAbi, 0x0803A4C1)) return;

    abi.fetches(9);
    const res = (rt.r[0] & 0xFF) -% 1;
    abi.write16(ctx +% 0x20, @truncate(res));
    rt.r[4] = abi.read32(rt.r[13]);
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

/// Initialize campaign unlock/portrait screen with fade-in (`0x0803C758`).
pub fn campaignUnlockPortraitScreenFadeAbi() callconv(.c) void {
    if (!abi.enter(0x0803C758)) return;
    initCampaignCardDisplay(.{
        .stack_bytes = 8,
        .init_a0_pool = 0x0803C7F0,
        .init_a1_pool = 0x0803C7F4,
        .state_ptr_pool = 0x0803C7F8,
        .init_stack_pool = 0x0803C7FC,
        .fade_before = true,
        .gfx0_src_pool = 0x0803C800,
        .gfx0_dst_pool = 0x0803C804,
        .pal_base_pool = 0x0803C808,
        .gfx1_src_pool = null,
        .gfx1_dst_pool = null,
        .ret_init = 0x0803C773,
        .ret_fade0 = 0x0803C779,
        .ret_gfx0 = 0x0803C781,
        .ret_pal0 = 0x0803C78F,
        .ret_pal1 = 0x0803C79D,
        .ret_gfx1 = 0,
        .ret_card = 0x0803C7A7,
        .ret_tail0 = 0x0803C7AD,
        .ret_tail1 = 0x0803C7B1,
        .ret_tail2 = 0,
        .portrait_args = .{
            .pal_tbl_pool = 0x0803C80C,
            .ptr_tbl_pool = 0x0803C810,
            .lut_pool = 0x0803C814,
            .ret = 0x0803C7E3,
        },
    });
}

/// Set up campaign map backdrop tilesets via 4 `0x800`-byte transfers and initialize world layers (`0x0803DA20`).
pub fn campaignWorldMapBackdropInitAbi() callconv(.c) void {
    if (!abi.enter(0x0803DA20)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[0] = abi.read32(0x0803DA74);
    if (!abi.call(proc.fadeBgResetAndStartAbi, 0x0803DA29)) return;

    abi.fetches(4);
    if (!abi.call(proc.procVramSyncStepAbi, 0x0803DA2D)) return;

    abi.fetches(4);
    if (!abi.call(proc.fadeCommitAndStepAbi, 0x0803DA31)) return;

    if (!uploadDmaBatch0800(&.{
        .{ .src_pool = 0x0803DA78, .dst_pool = 0x0803DA7C, .ret = 0x0803DA3F },
        .{ .src_pool = 0x0803DA80, .dst_pool = 0x0803DA84, .ret = 0x0803DA49 },
        .{ .src_pool = 0x0803DA88, .dst_pool = 0x0803DA8C, .ret = 0x0803DA53 },
        .{ .src_pool = 0x0803DA90, .dst_pool = 0x0803DA94, .ret = 0x0803DA5D },
    })) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x0803DA63)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x0803DA98);
    if (!abi.call(state.init.stateSetActiveSceneCallbackAbi, 0x0803DA69)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x0803DA9C);
    if (!abi.call(state.loop.setVBlankCallback, 0x0803DA6F)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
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


pub fn campaignPlaySfxHelperAbi() callconv(.c) void { legacy_clusters.popReturnFetches4Legacy(0x0803FD0C); }

pub fn campaignSaveFlagClearBitAbi() callconv(.c) void {
    if (!abi.enter(0x0803F008)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    legacy_clusters.popReturnTo(1);
}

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
    legacy_clusters.popRegsSeq(&.{ 4, 5 });
    legacy_clusters.popReturnTo(0);
}

pub fn campaignFlowScoringHelperAAbi() callconv(.c) void {
    if (!abi.enter(0x0803A00C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[12] = rt.r[2];
            rt.r[6] = abi.read32(0x0803A098);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(rt.r[6] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x24);
            rt.r[1] = abi.read32(0x0803A09C);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[6] +% 0x24, rt.r[0]);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x20, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x20, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(32);
            abi.setRegNz(&rt.r[2], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(0x0803A0A0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[7]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            rt.r[3] = abi.read32(0x0803A09C);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[7] = abi.read16(rt.r[2] +% 0x26);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[2] +% 0x26, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write32(rt.r[1] +% 0x24, rt.r[0]);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn campaignFlowBonusMapUnlockStepAbi() callconv(.c) void {
    if (!abi.enter(0x0803A140)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            if (!abi.call(campaignFlowCheckArmyAliveAbi, 0x0803A14F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateWinOverlayFlagSetDAbi, 0x0803A1F1)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(18);
            rt.r[4] = abi.read32(0x0803A1D0);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x82, true);
            rt.r[5] = abi.read32(0x0803A1D4);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x85, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x96, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[6] = abi.read32(0x0803A1D8);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x21, true);
            rt.r[3] = abi.read8(rt.r[7] +% 0x0);
            if (!abi.call(sprite_anim.spritePoolAllocWithCallbackAbi, 0x0803A175)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(turn.missions.initBattleUiModeAndSettings, 0x0803A1F5)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(13);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7E, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x0803A1DC);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x9A, true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            if (!abi.call(campaignFlowScoringHelperAAbi, 0x0803A18B)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateInvokeCallbackR0Abi, 0x0803A18F)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(ui.screens.uiSpawnProc3DB38Abi, 0x0803A1FF)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803A21C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            if (!abi.call(sprite_anim.spritePoolTickCallbacksAbi, 0x0803A209)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(10);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7E, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x20, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(campaignFlowScoringHelperBAbi, 0x0803A19F)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(3);
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = abi.read32(0x0803A220);
            if (!abi.call(campaignSaveAudioCueAndProcAbi, 0x0803A213)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x22, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 15;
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
            abi.fetches(4);
            if (!abi.call(battle.damage.unlockCampaignClearedBonusMaps, 0x0803A1A9)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[8] = rt.r[0];
            if (!abi.call(campaignFlowScoringDivAbi, 0x0803A1B1)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xAC, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write8(rt.r[6] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 4;
        },
        21 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1D);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write8(rt.r[6] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn campaignFlowBlendAndSpawnAnimAbi() callconv(.c) void {
    if (!abi.enter(0x0803A38C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0803A428);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            abi.setRegNz(&rt.r[2], 0xBA);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!abi.call(proc.fadeTargetModeSetAbi, 0x0803A3AB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0803A42C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(proc.bgControlShadowSetAbi, 0x0803A46D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(0x0803A430);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[5], rt.r[0] << 2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x9);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[1] = abi.read32(0x0803A42C);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[8] = rt.r[2];
            continue :blk 6;
        },
        6 => {
            abi.fetches(23);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 17);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 10);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            rt.r[0] = abi.read32(0x0803A428);
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(0x0803A42C);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimCall(0x0803A3FF)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = rt.r[9];
            if (!abi.call(campaignFlowRouteStepBAbi, 0x0803A405)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0803A434);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimCall(0x0803A427)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(11);
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.r[0] = rt.r[8];
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x14);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0803A44B)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(3);
            continue :blk 12;
        },
        12 => {
            abi.fetches(16);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[9];
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read32(0x0803A47C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn campaignFlowRouteBoundsCheckAbi() callconv(.c) void {
    if (!abi.enter(0x0803A6C8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[2] = abi.read32(0x0803A770);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x42, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(23);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x41, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.r[8] = rt.r[2];
            rt.r[1] = abi.read32(0x0803A774);
            rt.r[12] = rt.r[1];
            rt.r[2] = abi.read32(0x0803A778);
            rt.r[10] = rt.r[2];
            rt.r[7] = abi.read32(0x0803A77C);
            rt.r[9] = rt.r[7];
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(32);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[3] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 24));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], rt.r[0], true);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            rt.r[7] = abi.read32(0x0803A780);
            rt.r[7] = abi.read8(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[7] >> 6);
            rt.r[0] = abi.read32(0x0803A784);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[7] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[7] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(62);
            rt.r[2] = abi.read32(0x0803A818);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read32(0x0803A81C);
            rt.r[3] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2B, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0803A820);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x0803A824);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x1F);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            rt.r[3] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[2], true);
            rt.r[6] = abi.read8(rt.r[6] +% 0x0);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[5], true);
            rt.r[7] = abi.read32(rt.r[13] +% 0x0);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[3], rt.r[4] >> 24);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn campaignFlowRouteStepEvalAbi() callconv(.c) void {
    if (!abi.enter(0x0803A828)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(67);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 24);
            rt.r[2] = abi.read32(0x0803A8BC);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2B, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[8] = rt.r[2];
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[12] = rt.r[1];
            rt.r[7] = abi.read32(0x0803A8C0);
            rt.r[3] = abi.read32(0x0803A8C4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[0] << 2);
            rt.r[0] = abi.read32(0x0803A8C8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 6);
            rt.r[0] = abi.read32(0x0803A8CC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x92);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(49);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0803A934);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 23));
            rt.r[5] = abi.read32(0x0803A938);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x0803A93C);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[3], 0x1F);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[2]);
            rt.r[2] = abi.read32(0x0803A940);
            rt.r[0] = abi.read32(0x0803A944);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            rt.r[3] = rt.r[12];
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[5] = rt.r[8];
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignFlowRouteDispatchEvalAbi() callconv(.c) void {
    if (!abi.enter(0x0803A9B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x0803A9E4);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 17);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803A9E8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0803AAB0 => continue :blk 7,
                0x0803AA18 => continue :blk 3,
                0x0803AA34 => continue :blk 4,
                0x0803AA84 => continue :blk 6,
                0x0803AA60 => continue :blk 5,
                0x0803A9BC => continue :blk 1,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        3 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0803AA30);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[2] = rt.sext8(abi.read8(rt.r[0] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x22, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 8;
        },
        4 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x0803AA5C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[2] = rt.sext8(abi.read8(rt.r[0] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x22, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 8;
        },
        5 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0803AA80);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[2] = rt.sext8(abi.read8(rt.r[0] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x22, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2B, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 9;
        },
        6 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x0803AAAC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[2] = rt.sext8(abi.read8(rt.r[0] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x22, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2B, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2B, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            if (!abi.call(campaignFlowRouteStepEvalAbi, 0x0803AA5B)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            if (!abi.call(campaignFlowRouteStepEvalAbi, 0x0803AAAB)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            continue :blk 1;
        },
        11 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn campaignScoringDrawDigitsAAbi() callconv(.c) void {
    if (!abi.enter(0x0803B1DC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x0803B278);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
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
            abi.fetches(20);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2B, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            abi.setRegNz(&rt.r[2], 0x8);
            abi.setRegNz(&rt.r[3], 0x8);
            if (!abi.call(campaignScoringTableStepCAbi, 0x0803B21F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(40);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            rt.r[12] = rt.r[4];
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[1] = abi.read32(0x0803B27C);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[3] = abi.read32(0x0803B280);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2B, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.r[2] = abi.read16(rt.r[2] +% 0x6);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = rt.r[12];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x42, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[3] = rt.sext8(abi.read8(rt.r[2] +% rt.r[3]));
            rt.cpuSub(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803B271)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn campaignScoringDrawSummaryRowAbi() callconv(.c) void {
    if (!abi.enter(0x0803B284)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[0] = abi.read32(0x0803B33C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x42, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(6);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 24);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0803B340);
            rt.r[9] = rt.r[0];
            continue :blk 4;
        },
        4 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x0803B33C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[5], 24));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[2] = rt.sext8(abi.read8(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2B, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            abi.setRegNz(&rt.r[4], rt.r[2] << 4);
            abi.setRegNz(&rt.r[6], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x10);
            abi.setRegNz(&rt.r[3], 0x10);
            if (!abi.call(campaignScoringTableStepCAbi, 0x0803B2D1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x0803B344);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(&rt.r[2], rt.r[4], rt.r[2], true);
            rt.r[8] = rt.r[2];
            rt.r[2] = abi.read32(0x0803B348);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.r[8] = rt.r[2];
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            rt.cpuSub(&rt.r[6], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(campaignScoringTableStepBAbi, 0x0803B2FB)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[5], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(campaignScoringTableStepAAbi, 0x0803B303)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 23);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] +%= rt.r[9];
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 6);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[1]);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = abi.read32(0x0803B34C);
            if (!hw.drawDispatchCall(0x0803B329)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn campaignScoringCopyAndWinFrameAbi() callconv(.c) void {
    if (!abi.enter(0x0803B690)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            if (!abi.call(proc.winFrameTileApplyAbi, 0x0803B6A3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x0803B6F8);
            rt.r[1] = rt.r[8];
            if (!dma.copyVramCheckedCall(0x0803B6AD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            if (!abi.call(proc.winFrameAttrApplyAbi, 0x0803B72F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x1, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x20, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(0x0803B6FC);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[6] << 8);
            rt.r[6] = abi.read32(0x0803B700);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 7;
        },
        10 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.r[6] = abi.read8(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[2] << 8);
            rt.r[0] +%= rt.r[8];
            rt.r[2] = abi.read32(0x0803B704);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.copyAutoAbiCall(0x0803B6F5)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        13 => {
            abi.fetches(3);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn campaignFactionDialogDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x0803BB30)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[1] = abi.read32(0x0803BBA4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[0] +% 0x1C, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(0x0803BBA8);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0803BBAC);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x82, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0803BC00);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(state.init.stateEntityReadByte25Abi, 0x0803BBCD)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[0] = rt.sext8(abi.read8(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            rt.r[5] = abi.read32(0x0803BBB0);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            continue :blk 9;
        },
        8 => {
            abi.fetches(21);
            rt.r[2] = abi.read32(0x0803BC04);
            rt.r[0] = abi.read32(0x0803BC08);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x8);
            if (!abi.call(unit.overlay.unitShowFactionDialogScriptAbi, 0x0803BBFB)) return;
            continue :blk 1;
        },
        9 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[2] = rt.sext8(abi.read8(rt.r[4] +% rt.r[2]));
            rt.r[3] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] = abi.read32(0x0803BBB4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(state.init.stateEntityReadByte25Abi, 0x0803BB83)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x8, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[0] = rt.sext8(abi.read8(rt.r[4] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = abi.read8(rt.r[4] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            continue :blk 1;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x4);
            if (!abi.call(unit.overlay.unitShowFactionDialogScriptAbi, 0x0803BBA1)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn campaignCoFactionProcAndSfxAbi() callconv(.c) void {
    if (!abi.enter(0x0803BCC0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(27);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[7], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[6], rt.r[3] >> 16);
            rt.r[4] = abi.read32(0x0803BD40);
            rt.r[2] = abi.read32(0x0803BD44);
            rt.r[0] = abi.read32(0x0803BD48);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(co.coAliasRemapAbi, 0x0803BCF3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[5] = abi.read32(0x0803BD4C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(sound.playSignedSfxAbi, 0x0803BD0D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803BD50);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0803BD23)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            continue :blk 3;
        },
        5 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = rt.r[9];
            abi.write8(rt.r[0] +% 0x1E, @truncate(rt.r[2]));
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[0] +% 0x1F, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[7]));
            abi.write16(rt.r[0] +% 0x22, @truncate(rt.r[6]));
            abi.write16(rt.r[0] +% 0x24, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x26, @truncate(rt.r[1]));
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

pub fn campaignScoringTrigAnimateAbi() callconv(.c) void {
    if (!abi.enter(0x0803BDE0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[1] = abi.read16(rt.r[7] +% 0x24);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[8] = rt.r[0];
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[7] +% 0x24, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0803BE09)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read16(rt.r[7] +% 0x24);
            if (!math.divSigned32Call(0x0803BE13)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0803BE1F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[7] +% 0x24);
            if (!math.divSigned32Call(0x0803BE2B)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0803BE37)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read16(rt.r[7] +% 0x24);
            if (!math.divSigned32Call(0x0803BE41)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0803BE4D)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read16(rt.r[7] +% 0x24);
            if (!math.divSigned32Call(0x0803BE57)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[7] +% rt.r[2]));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0803BE6D)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[7] +% 0x24);
            rt.cpuSub(null, rt.r[3], 0xF9, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[7] +% 0x24, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            if (!abi.call(state.init.stateStepAnimatorAndOamAbi, 0x0803BE7F)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(23);
            rt.r[2] = abi.read8(rt.r[7] +% 0x1E);
            abi.setRegNz(&rt.r[1], rt.r[2] << 4);
            rt.r[0] = abi.read32(0x0803BEF4);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x8, true);
            rt.r[1] = abi.read8(rt.r[7] +% 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            abi.setRegNz(&rt.r[3], 0x6);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!abi.call(proc.fadeSlotClearAllAbi, 0x0803BEB7)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803BE88);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0803BE87)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(3);
            continue :blk 18;
        },
        17 => {
            abi.fetches(24);
            rt.r[1] = abi.read32(0x0803BEF8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.r[2] = abi.read16(rt.r[7] +% 0x28);
            abi.setRegNz(&rt.r[0], rt.r[2] << 9);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[1]);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[3]);
            rt.r[2] = abi.read32(0x0803BEFC);
            rt.r[1] = abi.read16(rt.r[7] +% 0x22);
            abi.setRegNz(&rt.r[3], rt.r[1] << 12);
            rt.r[7] = abi.read16(rt.r[7] +% 0x20);
            rt.cpuAdd(&rt.r[3], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x0803BEE9)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignScoringClearAllAndDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0803BF00)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x24);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x3, true);
            rt.cpuSub(null, rt.r[0], 0x11, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.r[5] = abi.read32(0x0803BFE8);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[4] +% 0x1F);
            abi.setRegNz(&rt.r[1], rt.r[3] << 4);
            abi.setRegNz(&rt.r[3], 0x6);
            rt.r[2] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!abi.call(proc.fadeSlotClearAllAbi, 0x0803BFA3)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803BF18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0803BF64 => continue :blk 4,
                0x0803BF84 => continue :blk 1,
                0x0803BF6C => continue :blk 5,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write16(rt.r[4] +% 0x20, @truncate(rt.r[0]));
            continue :blk 1;
        },
        5 => {
            abi.fetches(11);
            rt.r[0] = abi.read16(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[4] +% 0x20, @truncate(rt.r[0]));
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0803BF80);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0803BF7F)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(27);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.r[5] = abi.read32(0x0803BFEC);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[3] = abi.read8(rt.r[4] +% 0x1F);
            abi.setRegNz(&rt.r[1], rt.r[3] << 4);
            rt.r[2] = abi.read16(rt.r[2] +% 0x6);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x0803BFF0);
            rt.r[5] = abi.read16(rt.r[4] +% 0x22);
            abi.setRegNz(&rt.r[3], rt.r[5] << 12);
            rt.r[5] = abi.read16(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!hw.drawDispatchCall(0x0803BFDB)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[0]));
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignSpawnProcSfxAndRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x0803CBC4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0803CBCD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0803CC0C);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(0x0803CC10);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(0x0803CC14);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0803CBDF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803CC18);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0803CBE7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[4] +% 0x2);
            rt.r[0] = abi.read32(0x0803CC1C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 4;
        },
        6 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0803CC20);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x2, @truncate(rt.r[5]));
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0803CC50);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.write8(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x3);
            rt.r[0] = abi.read32(0x0803CC54);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xA);
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 13;
        },
        13 => {
            abi.fetches(23);
            abi.write8(rt.r[1] +% 0x3, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.write32(rt.r[2] +% 0x4, rt.r[4]);
            rt.r[0] = abi.read32(0x0803CC8C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x65, 0x0803CC87)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignBriefingDrawHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0803CD88)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[7], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 24);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[10] = rt.r[2];
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 24));
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(31);
            rt.r[0] = abi.read32(0x0803CE60);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0803CE64);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[5] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[6] = abi.read32(0x0803CE74);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[2] << 20);
            rt.r[2] = abi.read32(0x0803CE78);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x0803CE25)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(33);
            rt.r[0] = abi.read32(0x0803CE60);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0803CE64);
            abi.setRegNz(&rt.r[0], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x0803CE68);
            abi.setRegNz(&rt.r[3], rt.r[7] >> 25);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[4] = abi.read32(0x0803CE6C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[6] = abi.read32(0x0803CE70);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[4]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!hw.drawDispatchCall(0x0803CDEB)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(24);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[3], rt.r[2] << 4);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 25);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x0803CE7C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x0803CE51)) return;
            continue :blk 4;
        },
        4 => {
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

pub fn campaignBriefingDrawWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0803CE80)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[1] = abi.read32(0x0803CEB0);
            rt.r[0] = abi.read32(0x0803CEB4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x7, true);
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
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[6], 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.r[5] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0xD);
            continue :blk 9;
        },
        9 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 24));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(campaignBriefingDrawHelperAbi, 0x0803CF01)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            continue :blk 5;
        },
        12 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0xFF);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn campaignScoringDrawResultDigitsAbi() callconv(.c) void {
    if (!abi.enter(0x0803CF20)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!abi.call(save_flags.campaignUnlockBitTestPlus21Abi, 0x0803CF2D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803CF84);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!dma.copyOamOrTilesCall(0x0803CF41)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 2;
        },
        4 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803CF88);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!dma.copyOamOrTilesCall(0x0803CF4B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x28);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803CF57)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0803CF8C);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x38);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!dma.copyOamOrTilesCall(0x0803CF67)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803CF90);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateResetFieldAndPaletteSyncAbi, 0x0803CF79)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803CF94);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0803CF81)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(campaignMissionFlagReadSlotAbi, 0x0803CFAB)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            continue :blk 17;
        },
        14 => {
            abi.fetches(3);
            continue :blk 17;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(campaignMissionFlagReadSlotAbi, 0x0803CFBF)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[2] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        18 => {
            abi.fetches(3);
            continue :blk 17;
        },
        19 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803CFFC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 20;
        },
        22 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 17;
        },
        else => unreachable,
    }
}

pub fn campaignSpritePoolFindAndStepAbi() callconv(.c) void {
    if (!abi.enter(0x0803E0C8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = abi.read32(0x0803E124);
            rt.r[0] = abi.read16(rt.r[0] +% 0x18);
            if (!abi.call(ui.screens.uiSetCursorByteFD93Abi, 0x0803E0D3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x0803E128);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[6] = abi.read32(0x0803E128);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(sprite_anim.spritePoolTickCallbacksAbi, 0x0803E0F1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state.init.stateReadPoolSlotByteAbi, 0x0803E101)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(sprite_anim.spritePoolTickCallbacksAbi, 0x0803E137)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state.init.stateReadPoolSlotByteAbi, 0x0803E141)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.spritePoolFindByNameAbi, 0x0803E10D)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0803E124);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 11;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[6], true);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 18;
        },
        15 => {
            abi.fetches(4);
            abi.write8(rt.r[6] +% 0x1, @truncate(rt.r[0]));
            continue :blk 19;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.spritePoolFindByNameAbi, 0x0803E14D)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[6], true);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 18;
        },
        18 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[6], true);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 18;
        },
        else => unreachable,
    }
}

pub fn campaignSaveCallbackInvokeR0Abi() callconv(.c) void {
    if (!abi.enter(0x0803E170)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!abi.call(math.callViaR0, 0x0803E193)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[6], true);
            if (rt.CPU_C) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[6], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[6], true);
            if (!rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            continue :blk 4;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        12 => {
            abi.fetches(3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 11;
        },
        13 => {
            abi.fetches(3);
            continue :blk 11;
        },
        14 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[4]);
            continue :blk 12;
        },
        else => unreachable,
    }
}

pub fn campaignSaveTableScanHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0803E820)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(36);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[0] = abi.read32(0x0803E8BC);
            rt.r[12] = rt.r[0];
            rt.r[3] = abi.read32(0x0803E8C0);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[2] = rt.r[12];
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0803E8C4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            abi.write16(rt.r[2] +% 0x1A, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.r[2] = rt.r[12];
            abi.write8(rt.r[2] +% 0xD, @truncate(rt.r[0]));
            rt.r[2] = abi.read8(rt.r[1] +% 0x3);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[2] = rt.r[12];
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[1] +% 0x7);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x31, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.r[1] = rt.r[12];
            abi.write8(rt.r[1] +% 0x8, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            rt.r[3] = rt.r[12];
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            rt.r[6] = rt.r[12];
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x42, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(37);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3D, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x38, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xD, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[6], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x11, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 24);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x6);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(12);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2D, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(3);
            continue :blk 4;
        },
        9 => {
            abi.fetches(6);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2D, true);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(5);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2D, true);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 12;
        },
        12 => {
            abi.fetches(11);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 7;
        },
        13 => {
            abi.fetches(3);
            continue :blk 4;
        },
        14 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockBitUpdateAllAAbi() callconv(.c) void {
    if (!abi.enter(0x0803EC50)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(save_flags.campaignUnlockBitSetPlus0Abi, 0x0803EC5D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(save_flags.campaignUnlockBitSetPlus3Abi, 0x0803EC71)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xAF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(save_flags.campaignUnlockBitSetPlus1AAbi, 0x0803EC85)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xB, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(campaignMissionFlagQueryPairAbi, 0x0803EC99)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x12, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 10;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(campaignMissionFlagReadSlotAbi, 0x0803ECAD)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x0803ED0C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x4, true);
            continue :blk 18;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x5);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(save_flags.campaignUnlockBitSetPlus0Abi, 0x0803ED05)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(math.callViaR2, 0x0803ECE5)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        20 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockBitUpdateAllBAbi() callconv(.c) void {
    if (!abi.enter(0x0803EC5C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(save_flags.campaignUnlockBitSetPlus0Abi, 0x0803EC5D)) return;
            continue :blk 0;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(save_flags.campaignUnlockBitSetPlus3Abi, 0x0803EC71)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xAF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(save_flags.campaignUnlockBitSetPlus1AAbi, 0x0803EC85)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xB, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(campaignMissionFlagQueryPairAbi, 0x0803EC99)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x12, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(campaignMissionFlagReadSlotAbi, 0x0803ECAD)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x0803ED0C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x4, true);
            continue :blk 17;
        },
        16 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x5);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(save_flags.campaignUnlockBitSetPlus0Abi, 0x0803ED05)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(math.callViaR2, 0x0803ECE5)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        19 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockBitUpdateAllCAbi() callconv(.c) void {
    if (!abi.enter(0x0803EC70)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xAF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(save_flags.campaignUnlockBitSetPlus3Abi, 0x0803EC71)) return;
            continue :blk 0;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(save_flags.campaignUnlockBitSetPlus1AAbi, 0x0803EC85)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xB, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(campaignMissionFlagQueryPairAbi, 0x0803EC99)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x12, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(campaignMissionFlagReadSlotAbi, 0x0803ECAD)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x0803ED0C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x4, true);
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x5);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(save_flags.campaignUnlockBitSetPlus0Abi, 0x0803ED05)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(math.callViaR2, 0x0803ECE5)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn campaignSaveDataTransformViaR1Abi() callconv(.c) void {
    if (!abi.enter(0x0803ED44)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0803EDD8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = abi.read32(0x0803EDDC);
            abi.setRegNz(&rt.r[5], 0xF);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.write32(rt.r[1] +% 0x0, rt.r[2]);
            abi.write8(rt.r[1] +% 0x4, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[10] = rt.r[2];
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[0] +%= rt.r[10];
            rt.r[8] = rt.r[0];
            continue :blk 5;
        },
        4 => {
            abi.fetches(13);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(10);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], rt.r[0], true);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            if (!abi.call(math.callViaR1, 0x0803ED8F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            if (!abi.call(campaignSaveDataTransformCoreAbi, 0x0803ED99)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x18, true);
            abi.setRegNz(&rt.r[0], 0x18);
            rt.r[8] +%= rt.r[0];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x1F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x0803EDD8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        11 => {
            abi.fetches(6);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn campaignScoringApplyRankAndUnitsAbi() callconv(.c) void {
    if (!abi.enter(0x0803F628)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0803F64C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[10] = rt.r[0];
            rt.r[0] = abi.read32(0x0803F650);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            if (!abi.call(unit.records.clearAllUnitSlots, 0x0803F647)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803F6D4);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x0803F6C8);
            rt.r[1] = rt.r[10];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0803F6D0);
            rt.r[2] = rt.r[13];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x1, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0803F6C8);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[5], rt.r[1] << 16);
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            continue :blk 2;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803F6CC);
            rt.r[0] +%= rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 30);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.r[2] = rt.r[8];
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0803F6D0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 6);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[2], 0x3F);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[5], 16));
            if (!abi.call(unit.records.spawnMapUnit, 0x0803F691)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(0x0803F6D4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn campaignMissionResultRecordAbi() callconv(.c) void {
    if (!abi.enter(0x0803F6D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[2] = abi.read32(0x0803F79C);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[2], true);
            if (!abi.call(campaignMapWorkspaceResetAbi, 0x0803F6ED)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0803F7A0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0803F7A4);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(0x0803F7A8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[3] = abi.read32(0x0803F7AC);
            rt.r[0] = abi.read32(0x0803F7B0);
            rt.cpuAdd(&rt.r[2], rt.r[6], rt.r[0], true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(0x0803F7A0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[6] +% 0x2);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(map.terrain.buildMapRowOffsetTable, 0x0803F727)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[8] = rt.r[1];
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[9];
            continue :blk 7;
        },
        6 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x1, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.r[12] = rt.r[10];
            abi.setRegNz(&rt.r[5], rt.r[1] << 1);
            continue :blk 10;
        },
        9 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        10 => {
            abi.fetches(29);
            rt.r[0] = rt.r[12];
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0803F7B4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x0803F7B8);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[3], true);
            if (!rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn campaignMissionResultFinalizeMapAbi() callconv(.c) void {
    if (!abi.enter(0x0803F7D4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x0803F868);
            rt.r[12] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.rebuildMapPropertyLists, 0x0803F853)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[10] = rt.r[12];
            rt.r[9] = rt.r[12];
            rt.r[2] = abi.read32(0x0803F86C);
            rt.r[8] = rt.r[2];
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0803F857)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[7] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(5);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[6], rt.r[1] << 1);
            rt.r[5] = rt.r[8];
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[2] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        8 => {
            abi.fetches(27);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[7] = abi.read32(0x0803F870);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[7] = abi.read32(0x0803F874);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0803F878);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn campaignMissionEntryLoadAndResetAbi() callconv(.c) void {
    if (!abi.enter(0x0803F898)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x0803F8C4);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803F8C8);
            abi.setRegNz(&rt.r[1], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[1] +% 0x15, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x5, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(state.init.stateSaveSlotReadPayloadCoreAbi, 0x0803F8B1)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x0803F8D5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            rt.r[5] = abi.read32(0x0803F924);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.r[2] = abi.read32(0x0803F928);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[2], true);
            if (!abi.call(campaignMapWorkspaceResetAbi, 0x0803F8E3)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(10);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[2] = abi.read32(0x0803F92C);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x15, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x6, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            abi.write8(rt.r[1] +% 0x1B, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x1C, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x12, true);
            rt.r[0] = abi.read32(0x0803F930);
            rt.cpuAdd(&rt.r[3], rt.r[6], rt.r[0], true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn campaignScoringTailNoopAAbi() callconv(.c) void {
    if (!abi.enter(0x0803F9F2)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[0] +%= rt.r[13];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[4], 0x20);
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.r[5] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x0803FAF0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            rt.r[8] = rt.r[2];
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = abi.read32(0x0803FAFC);
            abi.setRegNz(&rt.r[3], 0x68);
            continue :blk 13;
        },
        12 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[5] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x1A, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(6);
            rt.r[6] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[12] = rt.r[1];
            rt.r[7] = rt.r[9];
            continue :blk 17;
        },
        15 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0803FAF0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        16 => {
            abi.fetches(10);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        17 => {
            abi.fetches(31);
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0803FAF4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read32(0x0803FAF8);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 5);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn campaignScoringTailNoopBAbi() callconv(.c) void {
    if (!abi.enter(0x0803F9F6)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[0] +%= rt.r[13];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[4], 0x20);
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.r[5] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x0803FAF0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            rt.r[8] = rt.r[2];
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = abi.read32(0x0803FAFC);
            abi.setRegNz(&rt.r[3], 0x68);
            continue :blk 12;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[5] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x1A, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            rt.r[6] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[12] = rt.r[1];
            rt.r[7] = rt.r[9];
            continue :blk 16;
        },
        14 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0803FAF0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        15 => {
            abi.fetches(10);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(31);
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0803FAF4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read32(0x0803FAF8);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 5);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 14;
        },
        else => unreachable,
    }
}

pub fn campaignVictoryScreenInitPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x0803FBD4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            if (!abi.call(proc.fadeChannelInitAbi, 0x0803FBDB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0803FC84);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0803FC88);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(hw.flushPaletteShadowToHwAbi, 0x0803FBEF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0803FC8C);
            if (!abi.call(hw.setVBlankHookAbi, 0x0803FBF5)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0803FC90);
            if (!abi.call(state.init.stateSetActiveSceneCallbackAbi, 0x0803FBFB)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0803FC94);
            if (!abi.call(state.loop.setVBlankCallback, 0x0803FC01)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0803FC98);
            if (!abi.call(proc.fadeBgResetAndStartAbi, 0x0803FC07)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(proc.procVramSyncStepAbi, 0x0803FC0B)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(proc.fadeCommitAndStepAbi, 0x0803FC0F)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08046E24, 0x0803FC19)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803FC9C);
            rt.r[1] = abi.read32(0x0803FCA0);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!dma.copyAutoAbiCall(0x0803FC27)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0803FCA4);
            rt.r[1] = abi.read32(0x0803FCA8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!dma.copyAutoAbiCall(0x0803FC31)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0803FCAC);
            rt.r[1] = abi.read32(0x0803FCB0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!dma.copyAutoAbiCall(0x0803FC3B)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0803FCB4);
            rt.r[1] = abi.read32(0x0803FCB8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!dma.copyAutoAbiCall(0x0803FC45)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapLoadMarkerGraphicsAndPalettesAbi, 0x0803FC49)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x0803FC4F)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x0803FC55)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0803FCBC);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0803FC61)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0803FCC0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0803FCC4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            if (!abi.call(campaignFlowCheckArmyAliveAbi, 0x0803FC73)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 19;
        },
        21 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignVictoryScreenInitSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x0803FBFA)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0803FC94);
            if (!abi.call(state.loop.setVBlankCallback, 0x0803FC01)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0803FC98);
            if (!abi.call(proc.fadeBgResetAndStartAbi, 0x0803FC07)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(proc.procVramSyncStepAbi, 0x0803FC0B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(proc.fadeCommitAndStepAbi, 0x0803FC0F)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08046E24, 0x0803FC19)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803FC9C);
            rt.r[1] = abi.read32(0x0803FCA0);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!dma.copyAutoAbiCall(0x0803FC27)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0803FCA4);
            rt.r[1] = abi.read32(0x0803FCA8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!dma.copyAutoAbiCall(0x0803FC31)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0803FCAC);
            rt.r[1] = abi.read32(0x0803FCB0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!dma.copyAutoAbiCall(0x0803FC3B)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0803FCB4);
            rt.r[1] = abi.read32(0x0803FCB8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!dma.copyAutoAbiCall(0x0803FC45)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapLoadMarkerGraphicsAndPalettesAbi, 0x0803FC49)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x0803FC4F)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x0803FC55)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0803FCBC);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0803FC61)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0803FCC0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0803FCC4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(campaignFlowCheckArmyAliveAbi, 0x0803FC73)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 15;
        },
        17 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignFlowPathPreviewStepAbi() callconv(.c) void {
    if (!abi.enter(0x0803A4DC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0803A4F8);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.write32(rt.r[4] +% 0x8, rt.r[5]);
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0803A510);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write32(rt.r[4] +% 0x8, rt.r[5]);
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x40);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(7);
            rt.r[2] = abi.read16(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[7], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[7]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 7;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1E);
            rt.r[6] = abi.read16(rt.r[4] +% 0x20);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803A614);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[4] +% 0x20);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 7;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 11;
        },
        15 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            if (!abi.call(campaignFlowRouteStepBAbi, 0x0803A57F)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803A614);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 11;
        },
        18 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[3] = abi.read32(0x0803A618);
            abi.setRegNz(&rt.r[7], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            if (!abi.call(campaignFlowRouteStepBAbi, 0x0803A5C1)) return;
            continue :blk 23;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        21 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x14, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(campaignFlowRouteStepCAbi, 0x0803A5AD)) return;
            continue :blk 16;
        },
        23 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[3] = abi.read32(0x0803A618);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(campaignFlowBlendAndSpawnAnimAbi, 0x0803A5F9)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(12);
            rt.r[4] = abi.read16(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[1], rt.r[4] << 20);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 13);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(ui.legacy_wrap_2.func_08020CDC, 0x0803A60D)) return;
            continue :blk 5;
        },
        26 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x14, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(campaignFlowRouteStepCAbi, 0x0803A5EF)) return;
            continue :blk 20;
        },
        else => unreachable,
    }
}

pub fn campaignFlowRouteDmaSetupAbi() callconv(.c) void {
    if (!abi.enter(0x0803AC5C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = abi.read32(0x0803ACD8);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0803AC6B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0803ACDC);
            rt.r[1] = abi.read32(0x0803ACE0);
            abi.setRegNz(&rt.r[2], 0xA0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.enqueueOrCopyAbiCall(0x0803AC77)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(43);
            rt.r[0] = abi.read32(0x0803ACE4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[2] << 25);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 25);
            rt.r[2] = abi.read32(0x0803ACE8);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0xC);
            rt.r[6] = abi.read32(0x0803ACEC);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[0] = abi.read32(0x0803ACF0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[1] = abi.read32(0x0803ACF4);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x0803ACF8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 5;
        },
        5 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x0803AD2C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0803AD30);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x41, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 8;
        },
        7 => {
            abi.fetches(41);
            rt.r[0] = abi.read32(0x0803AD90);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0803AD94);
            rt.r[0] = abi.read32(0x0803AD98);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[2], true);
            rt.r[6] = abi.read32(0x0803AD9C);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[0] = abi.read32(0x0803ADA0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[1] = abi.read32(0x0803ADA4);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x0803ADA8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(campaignFlowRouteBoundsCheckAbi, 0x0803ADCD)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 12;
        },
        11 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0803AE00);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            if (!abi.call(campaignFlowRouteStepEvalAbi, 0x0803ADDF)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read8(rt.r[4] +% 0xC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 8;
        },
        13 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0803AE04);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x41, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0803AE08);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(campaignFlowRouteTailBAbi, 0x0803ADF5)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(campaignFlowPathReconstructAbi, 0x0803ADF9)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignFlowPathReconstructAbi() callconv(.c) void {
    if (!abi.enter(0x0803AE0C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[1] = abi.read32(0x0803AE78);
            rt.r[4] = abi.read32(0x0803AE7C);
            rt.r[3] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(0x0803AE80);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(campaignFlowRouteTailBAbi, 0x0803AE3F)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(&rt.r[5], 0, rt.r[5], true);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[1] = rt.sext8(abi.read8(rt.r[4] +% rt.r[1]));
            if (!abi.call(campaignFlowRouteMaskCheckAbi, 0x0803AE59)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 17);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(campaignFlowRouteBoundsCheckAbi, 0x0803AE71)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(36);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[12] = rt.r[0];
            rt.r[5] = abi.read32(0x0803AEDC);
            rt.r[3] = abi.read32(0x0803AEE0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[0] << 2);
            rt.r[0] = abi.read32(0x0803AEE4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 6);
            rt.r[0] = abi.read32(0x0803AEE8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0803AE84);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            continue :blk 14;
        },
        12 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            continue :blk 15;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[7], 0x92);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[7], true);
            continue :blk 15;
        },
        14 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x41, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        15 => {
            abi.fetches(43);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0803AF68);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0803AF6C);
            rt.r[0] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0803AF70);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[6] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[7] = abi.read32(0x0803AF74);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.r[4] = abi.read32(0x0803AF78);
            rt.r[0] = abi.read32(0x0803AF7C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[2], true);
            rt.r[4] = abi.read32(0x0803AF80);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[12], rt.r[5], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[6], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 20;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        21 => {
            abi.fetches(3);
            continue :blk 23;
        },
        22 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2B, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[7] = abi.read16(rt.r[3] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2B, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[2] = rt.sext8(abi.read8(rt.r[0] +% rt.r[2]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x2);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(campaignFlowRouteBoundsCheckAbi, 0x0803B041)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0803B074);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0803B078);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x0803B04D)) return;
            continue :blk 29;
        },
        26 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[1] = rt.sext8(abi.read8(rt.r[3] +% rt.r[1]));
            if (!abi.call(campaignFlowRouteStepEvalAbi, 0x0803AFF7)) return;
            continue :blk 30;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        28 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 32;
        },
        29 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateSpawnWeatherParticleSlotAbi, 0x0803B051)) return;
            continue :blk 33;
        },
        30 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0803B018);
            rt.r[0] = abi.read32(0x0803B01C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 14;
        },
        31 => {
            abi.fetches(3);
            continue :blk 17;
        },
        32 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 26;
        },
        33 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x0803B07C);
            rt.r[1] = abi.read32(0x0803B080);
            rt.r[4] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateEnableFlag1AndRecalcPathAbi, 0x0803B071)) return;
            continue :blk 36;
        },
        35 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803B0B4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(pathfinding.reconstructShortestPath, 0x0803B08F)) return;
            continue :blk 37;
        },
        36 => {
            abi.fetches(3);
            continue :blk 38;
        },
        37 => {
            abi.fetches(4);
            if (!abi.call(campaignFlowRouteDispatchEvalAbi, 0x0803B093)) return;
            continue :blk 39;
        },
        38 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0803B0B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x0803B0BC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x0803B0AD)) return;
            continue :blk 7;
        },
        39 => {
            abi.fetches(4);
            if (!abi.call(flow.hasUniqueMovePathCoords, 0x0803B097)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 41;
        },
        41 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateEnableFlag1AndRecalcPathAbi, 0x0803B0A1)) return;
            continue :blk 38;
        },
        else => unreachable,
    }
}

pub fn campaignCoPortraitAndPaletteSetupAbi() callconv(.c) void {
    if (!abi.enter(0x0803B75C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(34);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read16(rt.r[5] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read32(0x0803B800);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            rt.r[7] = abi.read32(0x0803B804);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0803B808);
            rt.r[6] = rt.r[8];
            abi.setRegNz(&rt.r[6], rt.r[6] *% rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0803B80C);
            if (!dma.copyVramCheckedCall(0x0803B79D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(co.coUnitPalettePtrAbi, 0x0803B7AD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0803B7B7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803B810);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!proc.spawnProcCall(0x0803B7BF)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            abi.write32(rt.r[5] +% 0x18, rt.r[0]);
            rt.r[4] = abi.read32(0x0803B814);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(co.coAliasRemapAbi, 0x0803B7CD)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 22);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(campaignScoringCopyAndWinFrameAbi, 0x0803B7D9)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0803B818);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0803B7E5)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803B81C);
            rt.r[0] = abi.read32(0x0803B820);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 10;
        },
        9 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803B8D8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0803B860);
            rt.r[1] = abi.read32(0x0803B864);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 28);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 30);
            abi.setRegNz(&rt.r[1], rt.r[1] << 14);
            rt.r[2] = abi.read32(0x0803B868);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.enqueueOrCopyAbiCall(0x0803B84D)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0803B8DC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            continue :blk 19;
        },
        16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 19;
        },
        17 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0803B86C);
            rt.r[1] = abi.read32(0x0803B870);
            rt.r[2] = abi.read32(0x0803B874);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x0803B85D)) return;
            continue :blk 20;
        },
        18 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0803B8C0);
            rt.r[1] = abi.read32(0x0803B8C4);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 28);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 30);
            abi.setRegNz(&rt.r[1], rt.r[1] << 14);
            rt.r[3] = abi.read32(0x0803B8C8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.enqueueOrCopyAbiCall(0x0803B895)) return;
            continue :blk 21;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(co.coAliasRemapAbi, 0x0803B8E7)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            continue :blk 12;
        },
        21 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0803B8CC);
            rt.r[1] = abi.read32(0x0803B8D0);
            rt.r[2] = abi.read32(0x0803B8D4);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x0803B8A5)) return;
            continue :blk 12;
        },
        22 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 19);
            rt.r[1] = abi.read32(0x0803B92C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0803B8F9)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0803B8FD)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803B930);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0803B905)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[3] = abi.read32(0x0803B934);
            rt.r[0] = abi.read32(0x0803B938);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0803B93C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 28;
        },
        27 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 28;
        },
        28 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x18);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x0803B970);
            continue :blk 33;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        33 => {
            abi.fetches(5);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x20, @truncate(rt.r[1]));
            continue :blk 38;
        },
        34 => {
            abi.fetches(3);
            continue :blk 38;
        },
        35 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x18);
            continue :blk 33;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        37 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x18);
            continue :blk 41;
        },
        38 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_080220F8, 0x0803B989)) return;
            continue :blk 42;
        },
        39 => {
            abi.fetches(3);
            continue :blk 38;
        },
        40 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0803B9CC);
            continue :blk 41;
        },
        41 => {
            abi.fetches(3);
            abi.write16(rt.r[2] +% 0x20, @truncate(rt.r[0]));
            continue :blk 38;
        },
        42 => {
            abi.fetches(30);
            rt.r[2] = abi.read32(0x0803B9D0);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[3] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0803B9D4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0803B9D8);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xD0);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x0803B9C1)) return;
            continue :blk 43;
        },
        43 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignScoringDrawHudDigitsAbi() callconv(.c) void {
    if (!abi.enter(0x0803BFF4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[5] = abi.read32(0x0803C0B0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[6] = abi.read32(rt.r[1] +% 0x4);
            rt.r[4] = abi.read32(0x0803C0B4);
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[0] << 21);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 28);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0xFC);
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 28);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C035)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(11);
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0xFC);
            continue :blk 8;
        },
        8 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[2] = abi.read8(rt.r[2] +% 0xD);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C061)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3B, true);
            rt.r[2] = abi.read32(0x0803C0B8);
            rt.r[3] = abi.read32(0x0803C0BC);
            abi.setRegNz(&rt.r[1], 0x3C);
            if (!hw.drawDispatchCall(0x0803C071)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(10);
            rt.r[3] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x11);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(19);
            rt.r[4] = abi.read8(rt.r[0] +% 0x11);
            rt.r[7] = abi.read32(0x0803C0C0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read32(0x0803C0C4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read8(rt.r[2] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x0803C0C8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x11);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 16;
        },
        15 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x0803C170);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.r[2] = abi.read32(0x0803C174);
            rt.r[3] = abi.read32(0x0803C178);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!hw.drawDispatchCall(0x0803C101)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.r[5] = abi.read32(0x0803C17C);
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C11B)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            continue :blk 5;
        },
        19 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.r[2] = abi.read32(0x0803C180);
            rt.r[3] = abi.read32(0x0803C184);
            abi.setRegNz(&rt.r[1], 0x41);
            if (!hw.drawDispatchCall(0x0803C12B)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            rt.r[7] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x60, true);
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x11);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(18);
            rt.r[3] = abi.read8(rt.r[0] +% 0x11);
            rt.r[5] = abi.read32(0x0803C188);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[0] = abi.read32(0x0803C18C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[4] = abi.read8(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(0x0803C190);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            rt.r[2] = abi.read8(rt.r[0] +% 0x11);
            continue :blk 25;
        },
        23 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 26;
        },
        24 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 26;
        },
        25 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C1B7)) return;
            continue :blk 5;
        },
        26 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[0], true);
            continue :blk 25;
        },
        else => unreachable,
    }
}

pub fn campaignScoringDrawCoRosterDigitsAbi() callconv(.c) void {
    if (!abi.enter(0x0803C1BC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[0] = abi.read32(0x0803C300);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = abi.read32(0x0803C304);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[6] = abi.read32(0x0803C300);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x30, true);
            rt.r[4] = abi.read32(0x0803C30C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            if (!abi.call(co.coLookupRosterSlotAAbi, 0x0803C23B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[8] = rt.r[1];
            continue :blk 4;
        },
        3 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 22);
            rt.r[2] = rt.r[9];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 4);
            rt.r[3] = rt.r[9];
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0803C310);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x39);
            if (!hw.drawDispatchCall(0x0803C25D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(27);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[3], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[5], rt.r[3], rt.r[6], true);
            rt.r[0] = abi.read32(0x0803C300);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[7], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[7]));
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[5] = abi.read16(rt.r[5] +% 0x8);
            rt.r[7] = abi.read32(0x0803C308);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[7], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!hw.drawDispatchCall(0x0803C213)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            rt.r[2] = abi.read32(0x0803C314);
            rt.r[1] = abi.read32(0x0803C318);
            rt.r[4] = rt.r[9];
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[1] << 3);
            rt.r[7] = abi.read32(0x0803C31C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[7], true);
            abi.setRegNz(&rt.r[4], 0xA0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 7);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!hw.drawDispatchCall(0x0803C283)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[3], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], rt.r[8], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        7 => {
            abi.fetches(9);
            rt.r[7] = rt.r[9];
            rt.r[7] = abi.read8(rt.r[7] +% 0x6);
            abi.setRegNz(&rt.r[2], rt.r[7] << 25);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 25);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0xFC);
            continue :blk 9;
        },
        9 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 25);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C2AB)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x0803C320);
            rt.r[2] = rt.r[9];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.r[3] = rt.r[9];
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = abi.read8(rt.r[2] +% 0x12);
            rt.cpuSub(null, rt.r[4], 0x9, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0xFC);
            continue :blk 12;
        },
        12 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[2] = abi.read8(rt.r[2] +% 0x12);
            abi.setRegNz(&rt.r[1], 0x30);
            if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C2DF)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[2] = abi.read32(0x0803C324);
            rt.r[3] = abi.read32(0x0803C328);
            abi.setRegNz(&rt.r[1], 0x2C);
            if (!hw.drawDispatchCall(0x0803C2EF)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(campaignBriefingDrawWrapAbi, 0x0803C2F3)) return;
            continue :blk 15;
        },
        15 => {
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

pub fn campaignScoringUploadCoPortraitsAbi() callconv(.c) void {
    if (!abi.enter(0x0803C348)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[7], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 24);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x0803C454);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.r[1] = abi.read32(0x0803C458);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x1A);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            if (!abi.call(co.coLookupRosterSlotAAbi, 0x0803C375)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.r[4] = abi.read32(0x0803C45C);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 22);
            rt.r[2] = rt.r[9];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 4);
            rt.r[3] = rt.r[9];
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x14, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0803C460);
            if (!dma.copyVramCheckedCall(0x0803C399)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0803C464);
            if (!abi.call(hw.resetWindowAndBlendShadowAbi, 0x0803C39F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.copyPaletteCall(0x0803C3D1)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x0803C468);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 4;
        },
        6 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x60);
            rt.r[2] +%= rt.r[8];
            rt.r[10] = rt.r[2];
            rt.r[6] = abi.read32(0x0803C46C);
            abi.setRegNz(&rt.r[7], rt.r[7] >> 27);
            abi.setRegNz(&rt.r[5], 0xBA);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[4], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 11));
            rt.cpuAdd(&rt.r[3], rt.r[7], rt.r[0], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0xE, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(30);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[5], rt.r[0] >> 3);
            rt.r[7] = abi.read32(0x0803C46C);
            rt.r[2] = abi.read32(0x0803C470);
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0xC);
            rt.r[6] = abi.read32(0x0803C474);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(0x0803C454);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0803C458);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[3] = abi.read8(rt.r[3] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[3] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0803C478);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 13;
        },
        13 => {
            abi.fetches(20);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x7);
            rt.r[3] = rt.sext8(abi.read8(rt.r[0] +% rt.r[3]));
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0803C4A5)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(37);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] >> 3);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[1] = abi.read32(0x0803C4FC);
            rt.r[8] = rt.r[1];
            rt.r[2] = rt.r[9];
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0xE);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0803C500);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[6], rt.r[3] << 2);
            rt.r[5] = abi.read32(0x0803C504);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[4] = abi.read32(0x0803C508);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read8(rt.r[2] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            rt.r[0] = abi.read32(0x0803C50C);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.r[10] = rt.r[5];
            rt.r[4] = rt.r[8];
            rt.r[5] = rt.r[12];
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x92);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[2], true);
            continue :blk 17;
        },
        17 => {
            abi.fetches(16);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[6], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(3);
            continue :blk 22;
        },
        21 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[6] = abi.read8(rt.r[0] +% 0xE);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[2] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read32(0x0803C578);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read8(rt.r[1] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[7] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x1);
            continue :blk 25;
        },
        23 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            continue :blk 26;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x92);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            continue :blk 26;
        },
        25 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.r[2] = abi.read32(0x0803C5C8);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0803C5B7)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[3], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 28;
        },
        27 => {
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
        28 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            continue :blk 25;
        },
        else => unreachable,
    }
}

pub fn campaignCameraPanAndResetProcsAbi() callconv(.c) void {
    if (!abi.enter(0x0803C95C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0803C967)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803CB0C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x60);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803CB0C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x90);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x0803C97B)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x0803CA09)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x0803CB10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x9);
            rt.r[2] = abi.read8(rt.r[0] +% 0xA);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0803CB10);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x9, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0803CB10);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x9, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(5);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[1]));
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x0803CA91)) return;
            continue :blk 14;
        },
        9 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803CB4C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(21);
            rt.r[4] = abi.read32(0x0803CB14);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x9);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[3] = abi.read32(0x0803CB18);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(21);
            rt.r[4] = abi.read32(0x0803CB14);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x9);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[3] = abi.read32(0x0803CB18);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = abi.read32(0x0803CB1C);
            rt.r[12] = rt.r[3];
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[5], 0xBA);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            continue :blk 19;
        },
        15 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0803CB35)) return;
            continue :blk 20;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        17 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[3], 0xF);
            continue :blk 23;
        },
        18 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 24;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            continue :blk 25;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x0803CB39)) return;
            continue :blk 26;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xC);
            if (!abi.call(state.init.stateLockCutsceneScriptAbi, 0x0803CB69)) return;
            continue :blk 27;
        },
        22 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        23 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x9, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x9, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        25 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[7] = abi.read8(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[12];
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.cpuSub(null, rt.r[2], 0xD, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 25;
            }
            continue :blk 32;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(campaignSpawnChildProcsPairAbi, 0x0803CB3D)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 34;
        },
        28 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[3]));
            continue :blk 29;
        },
        29 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x9);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 2;
        },
        30 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[5]));
            continue :blk 31;
        },
        31 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x9);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 5;
        },
        32 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 35;
        },
        33 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0803CB50);
            if (!proc.killProcByCallbackCall(0x0803CB43)) return;
            continue :blk 36;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x0803CB71)) return;
            continue :blk 37;
        },
        35 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(proc.bgControlShadowSetAbi, 0x0803CACF)) return;
            continue :blk 38;
        },
        36 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803CB54);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0803CB4B)) return;
            continue :blk 39;
        },
        37 => {
            abi.fetches(4);
            if (!abi.call(campaignSpawnChildProcsPairAbi, 0x0803CB75)) return;
            continue :blk 40;
        },
        38 => {
            abi.fetches(32);
            rt.r[0] = abi.read32(0x0803CB10);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[5] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read8(rt.r[5] +% 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[2] = abi.read32(0x0803CB1C);
            rt.r[6] = abi.read32(0x0803CB14);
            abi.setRegNz(&rt.r[4], 0x9);
            rt.r[4] = rt.sext8(abi.read8(rt.r[5] +% rt.r[4]));
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.r[3] = abi.read32(0x0803CB18);
            rt.r[5] = abi.read32(rt.r[5] +% 0x4);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[3], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 24));
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 6);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.setRegNz(&rt.r[4], 0xF8);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            if (!abi.call(sprite_anim.winOverlaySecondarySpawnAbi, 0x0803CB0B)) return;
            continue :blk 41;
        },
        39 => {
            abi.fetches(3);
            continue :blk 22;
        },
        40 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0803CBAC);
            if (!proc.killProcByCallbackCall(0x0803CB7B)) return;
            continue :blk 42;
        },
        41 => {
            abi.fetches(3);
            continue :blk 22;
        },
        42 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803CBB0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0803CB83)) return;
            continue :blk 43;
        },
        43 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0803CBB4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0803CBB8);
            rt.r[0] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0803CBBC);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read32(0x0803CBC0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(ui.screens.uiSpawnOverlayAndRefreshMapAbi, 0x0803CBA5)) return;
            continue :blk 22;
        },
        else => unreachable,
    }
}

pub fn campaignScoringUpdateAndDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0803D098)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            if (!abi.call(save_flags.campaignFlowNoopCallbackAbi, 0x0803D0A5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803D118);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!dma.copyOamOrTilesCall(0x0803D0AF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x0803D11C);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x20, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[4], rt.r[5] << 19);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 12);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.r[0] +%= rt.r[8];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!dma.copyOamOrTilesCall(0x0803D0D1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803D0E3)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(12);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1E);
            abi.setRegNz(&rt.r[1], rt.r[0] << 19);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[2] = abi.read32(0x0803D120);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!dma.copyOamOrTilesCall(0x0803D101)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0803D124);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[6] +% 0x8, rt.r[0]);
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803D138);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.write32(rt.r[6] +% 0x8, rt.r[1]);
            continue :blk 10;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[3] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0803D1F8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 14;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 17;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 17;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.r[4] = abi.read32(0x0803D1FC);
            continue :blk 21;
        },
        20 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 24;
        },
        23 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0803D1F8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 24;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x0803D1FC);
            rt.r[3] = abi.read8(rt.r[6] +% 0x1E);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0803D208);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(4);
            if (!abi.call(campaignUnlockBitUpdateAllAAbi, 0x0803D1B9)) return;
            continue :blk 31;
        },
        28 => {
            abi.fetches(4);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            continue :blk 26;
        },
        29 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 26;
        },
        30 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0803D234);
            rt.r[6] = abi.read8(rt.r[6] +% 0x1E);
            abi.setRegNz(&rt.r[1], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x0803D200);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x24, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            rt.r[1] = abi.read32(0x0803D204);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            continue :blk 23;
        },
        32 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 34;
        },
        33 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 34;
        },
        34 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn campaignFadeOutAndAudioStepAbi() callconv(.c) void {
    if (!abi.enter(0x0803D2F4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            if (!abi.call(save_flags.campaignFlowNoopCallbackAbi, 0x0803D2FD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803D31C);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!dma.copyOamOrTilesCall(0x0803D307)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(proc.fadeProgressQueryAbi, 0x0803D315)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            continue :blk 7;
        },
        7 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[4] << 19);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[2] = abi.read32(0x0803D36C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!dma.copyOamOrTilesCall(0x0803D33B)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(12);
            rt.r[3] = abi.read16(rt.r[5] +% 0x20);
            abi.setRegNz(&rt.r[1], rt.r[3] << 19);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[2] = abi.read32(0x0803D370);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!dma.copyOamOrTilesCall(0x0803D359)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x0803D3C0);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[3] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 21;
        },
        16 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        17 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0803D374);
            continue :blk 16;
        },
        18 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0803D398);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 24;
        },
        19 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0803D380);
            continue :blk 16;
        },
        20 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x0803D3EC);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 25;
        },
        21 => {
            abi.fetches(4);
            if (!abi.call(ui.screens.uiDispatchPanelInitB478Abi, 0x0803D3BD)) return;
            continue :blk 26;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            continue :blk 27;
        },
        23 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(4);
            if (!abi.call(ui.screens.uiDispatchPanelCleanupB4F8Abi, 0x0803D397)) return;
            continue :blk 30;
        },
        25 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[3] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 31;
        },
        26 => {
            abi.fetches(3);
            continue :blk 27;
        },
        27 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        28 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[5] +% 0x20);
            abi.setRegNz(&rt.r[4], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 32;
        },
        29 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 33;
        },
        30 => {
            abi.fetches(3);
            continue :blk 27;
        },
        31 => {
            abi.fetches(4);
            if (!abi.call(campaignResetFieldSpritesShadowAbi, 0x0803D3E5)) return;
            continue :blk 34;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[5] +% 0x20, @truncate(rt.r[0]));
            continue :blk 29;
        },
        33 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[5] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 35;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(sound.fadeOutAudioFEAbi, 0x0803D3E9)) return;
            continue :blk 36;
        },
        35 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[5] +% 0x20, @truncate(rt.r[0]));
            continue :blk 27;
        },
        36 => {
            abi.fetches(3);
            continue :blk 27;
        },
        else => unreachable,
    }
}

pub fn campaignResolveCoAndMapMetaAbi() callconv(.c) void {
    if (!abi.enter(0x0803E608)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0803E644);
            rt.r[0] = abi.read8(rt.r[1] +% 0xD);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x8);
            abi.write8(rt.r[4] +% 0x1, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[4] +% 0x3, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x28);
            abi.write16(rt.r[4] +% 0x4, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[4] +% 0x7, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0803E660);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1A);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            abi.write8(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0803E664);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            abi.write8(rt.r[4] +% 0x6, @truncate(rt.r[0]));
            if (!abi.call(co.coResolveFactionSelectAbi, 0x0803E685)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 6;
        },
        9 => {
            abi.fetches(5);
            abi.write8(rt.r[4] +% 0x17, @truncate(rt.r[0]));
            if (!abi.call(co.coLookupRosterSlotBAbi, 0x0803E68B)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 6;
        },
        12 => {
            abi.fetches(22);
            abi.write32(rt.r[4] +% 0x18, rt.r[0]);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[0], 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0xD);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[9] = rt.r[1];
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x9, true);
            rt.r[5] = abi.read32(0x0803E734);
            abi.setRegNz(&rt.r[2], 0xA);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[5], true);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[0], 0x38);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[10] = rt.r[0];
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x11, true);
            continue :blk 13;
        },
        13 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[6], rt.r[3], true);
            rt.r[3] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.r[7] = rt.r[12];
            rt.r[7] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[7], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(11);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[1] +% 0x9);
            abi.write8(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x20, true);
            rt.r[0] = abi.read32(0x0803E738);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x68);
            continue :blk 17;
        },
        16 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[6] = abi.read32(0x0803E778);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x15, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x16, true);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            rt.r[12] = rt.r[6];
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.r[8] = rt.r[0];
            continue :blk 18;
        },
        17 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 17;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x1, true);
            rt.r[7] = rt.r[8];
            rt.cpuSub(null, rt.r[7], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[5] = rt.r[9];
            rt.r[0] = abi.read32(0x0803E738);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x68);
            continue :blk 22;
        },
        20 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0803E77C);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            continue :blk 23;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 22;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(8);
            rt.r[7] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[7] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(9);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x0803E727)) return;
            continue :blk 30;
        },
        26 => {
            abi.fetches(4);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            continue :blk 21;
        },
        27 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 21;
        },
        28 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[5] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x1, true);
            rt.r[6] = abi.read32(0x0803E7CC);
            continue :blk 31;
        },
        29 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[5] = rt.r[9];
            rt.r[2] = rt.r[10];
            rt.r[2] = abi.read8(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[2] << 4);
            rt.r[7] = rt.r[10];
            rt.r[7] = abi.read8(rt.r[7] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.r[6] = abi.read32(0x0803E81C);
            continue :blk 32;
        },
        30 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[4] +% 0x8, @truncate(rt.r[0]));
            abi.write8(rt.r[4] +% 0x15, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.write8(rt.r[4] +% 0x16, @truncate(rt.r[0]));
            continue :blk 33;
        },
        31 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 31;
            }
            continue :blk 34;
        },
        32 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 35;
        },
        33 => {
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
        34 => {
            abi.fetches(3);
            continue :blk 35;
        },
        35 => {
            abi.fetches(6);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            if (!abi.call(map.cursor_fog.getTileInfoCategoryByte, 0x0803E801)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(7);
            abi.write8(rt.r[4] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(map.terrain.countMapFactoriesAndCities, 0x0803E80B)) return;
            continue :blk 33;
        },
        else => unreachable,
    }
}

pub fn campaignWarRoomEvalPassAAbi() callconv(.c) void {
    if (!abi.enter(0x0803F3AC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x2C;
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.write32(rt.r[13] +% 0x18, rt.r[2]);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[1] = abi.read32(0x0803F454);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(campaignMapWorkspaceResetAbi, 0x0803F3CD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(20);
            rt.r[2] = abi.read32(0x0803F458);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0803F45C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[7] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = rt.r[13] +% 0x8;
            rt.r[12] = rt.r[3];
            rt.r[4] = rt.r[13];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x10, true);
            abi.write32(rt.r[13] +% 0x20, rt.r[4]);
            rt.r[0] = abi.read32(0x0803F460);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[0], true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0803F45C);
            rt.r[9] = rt.r[1];
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x20);
            rt.r[3] = abi.read32(0x0803F464);
            continue :blk 7;
        },
        7 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x1C, rt.r[2]);
            rt.r[10] = rt.r[2];
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write32(rt.r[13] +% 0x24, rt.r[3]);
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.r[12];
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            continue :blk 16;
        },
        14 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[10], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[3] = abi.read32(0x0803F4A8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(3);
            continue :blk 9;
        },
        18 => {
            abi.fetches(4);
            rt.r[3] = rt.r[12];
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 15;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(0x0803F4AC);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[4] = abi.read32(0x0803F4B0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        21 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0803F508);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 23;
        },
        22 => {
            abi.fetches(15);
            rt.r[4] = rt.r[12];
            rt.r[1] = abi.read8(rt.r[4] +% 0x5);
            rt.r[2] = abi.read32(0x0803F5DC);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[3] = abi.read32(0x0803F5E0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        23 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x28, rt.r[4]);
            rt.r[0] = rt.r[9];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0803F50C);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            rt.r[3] +%= rt.r[8];
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[4] = abi.read32(0x0803F510);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 26;
        },
        24 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0803F5E4);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.r[2] = rt.r[13];
            rt.r[2] = abi.read8(rt.r[2] +% 0x1C);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 27;
        },
        25 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x0803F61C);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 27;
        },
        26 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[13] +% 0x28);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.r[3] = abi.read32(0x0803F514);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        27 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x0803F620);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[0], true);
            rt.r[2] = abi.read32(0x0803F624);
            continue :blk 30;
        },
        28 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803F518);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0803F550 => continue :blk 31,
                0x0803F562 => continue :blk 29,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        29 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        30 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 34;
        },
        31 => {
            abi.fetches(11);
            rt.r[4] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[4] +% 0x5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x5, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[2] >> 5);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 29;
        },
        32 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            continue :blk 33;
        },
        33 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 11;
        },
        34 => {
            abi.fetches(8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 30;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(10);
            rt.r[13] +%= 0x2C;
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

pub fn campaignWarRoomEvalPassBAbi() callconv(.c) void {
    if (!abi.enter(0x0803F3F0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0803F45C);
            rt.r[9] = rt.r[1];
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x20);
            rt.r[3] = abi.read32(0x0803F464);
            continue :blk 5;
        },
        5 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x1C, rt.r[2]);
            rt.r[10] = rt.r[2];
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write32(rt.r[13] +% 0x24, rt.r[3]);
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.r[12];
            continue :blk 13;
        },
        11 => {
            abi.fetches(3);
            continue :blk 14;
        },
        12 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[10], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[3] = abi.read32(0x0803F4A8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(3);
            continue :blk 7;
        },
        16 => {
            abi.fetches(4);
            rt.r[3] = rt.r[12];
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(0x0803F4AC);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[4] = abi.read32(0x0803F4B0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        19 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0803F508);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 21;
        },
        20 => {
            abi.fetches(15);
            rt.r[4] = rt.r[12];
            rt.r[1] = abi.read8(rt.r[4] +% 0x5);
            rt.r[2] = abi.read32(0x0803F5DC);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[3] = abi.read32(0x0803F5E0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x28, rt.r[4]);
            rt.r[0] = rt.r[9];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0803F50C);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            rt.r[3] +%= rt.r[8];
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[4] = abi.read32(0x0803F510);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 24;
        },
        22 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0803F5E4);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.r[2] = rt.r[13];
            rt.r[2] = abi.read8(rt.r[2] +% 0x1C);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 25;
        },
        23 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x0803F61C);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 25;
        },
        24 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[13] +% 0x28);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.r[3] = abi.read32(0x0803F514);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x0803F620);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[0], true);
            rt.r[2] = abi.read32(0x0803F624);
            continue :blk 28;
        },
        26 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803F518);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0803F550 => continue :blk 29,
                0x0803F562 => continue :blk 27,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        27 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 32;
        },
        29 => {
            abi.fetches(11);
            rt.r[4] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[4] +% 0x5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x5, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[2] >> 5);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 27;
        },
        30 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            continue :blk 31;
        },
        31 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 9;
        },
        32 => {
            abi.fetches(8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 28;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(10);
            rt.r[13] +%= 0x2C;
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

pub fn campaignWarRoomEvalPassCAbi() callconv(.c) void {
    if (!abi.enter(0x0803F4E4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[13] +% 0x28);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.r[3] = abi.read32(0x0803F514);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803F518);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0803F550 => continue :blk 3,
                0x0803F562 => continue :blk 2,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            rt.r[4] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[4] +% 0x5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x5, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[2] >> 5);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 2;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            continue :blk 9;
        },
        8 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[10], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[3] = abi.read32(0x0803F4A8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.r[12];
            continue :blk 14;
        },
        11 => {
            abi.fetches(3);
            continue :blk 15;
        },
        12 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(0x0803F4AC);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[4] = abi.read32(0x0803F4B0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 16;
        },
        13 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0803F508);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 16;
        },
        14 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write32(rt.r[13] +% 0x24, rt.r[3]);
            continue :blk 6;
        },
        16 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x28, rt.r[4]);
            rt.r[0] = rt.r[9];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0803F50C);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            rt.r[3] +%= rt.r[8];
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[4] = abi.read32(0x0803F510);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 0;
        },
        17 => {
            abi.fetches(4);
            rt.r[3] = rt.r[12];
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(15);
            rt.r[4] = rt.r[12];
            rt.r[1] = abi.read8(rt.r[4] +% 0x5);
            rt.r[2] = abi.read32(0x0803F5DC);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[3] = abi.read32(0x0803F5E0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0803F5E4);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.r[2] = rt.r[13];
            rt.r[2] = abi.read8(rt.r[2] +% 0x1C);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 22;
        },
        21 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x0803F61C);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x0803F620);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[0], true);
            rt.r[2] = abi.read32(0x0803F624);
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 24;
        },
        24 => {
            abi.fetches(8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 23;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(10);
            rt.r[13] +%= 0x2C;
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

pub fn campaignScoringCalcTotalsAbi() callconv(.c) void {
    if (!abi.enter(0x0803F940)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.r[13] +% 0x8;
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = rt.r[9];
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[4] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[8] = rt.r[5];
            rt.r[1] = abi.read32(0x0803FAF0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.r[10] = rt.r[0];
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            rt.r[0] = rt.r[10];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 9;
        },
        7 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0803FAF0);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0803FAF4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read32(0x0803FAF8);
            rt.cpuAdd(&rt.r[6], rt.r[3], rt.r[0], true);
            continue :blk 10;
        },
        8 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[4] = abi.read32(0x0803FAF0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        9 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(9);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[0] +%= rt.r[13];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 5);
            rt.r[4] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[8] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[3] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 8;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[4], 0x20);
            continue :blk 17;
        },
        16 => {
            abi.fetches(3);
            continue :blk 18;
        },
        17 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.r[5] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(10);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        19 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 20;
        },
        20 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x0803FAF0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(3);
            rt.r[8] = rt.r[2];
            continue :blk 24;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = abi.read32(0x0803FAFC);
            abi.setRegNz(&rt.r[3], 0x68);
            continue :blk 25;
        },
        24 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[5] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x1A, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 18;
        },
        26 => {
            abi.fetches(6);
            rt.r[6] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[12] = rt.r[1];
            rt.r[7] = rt.r[9];
            continue :blk 28;
        },
        27 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0803FAF0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        28 => {
            abi.fetches(31);
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0803FAF4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read32(0x0803FAF8);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 5);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        else => unreachable,
    }
}

pub fn campaignScoringPowerCostDrawAAbi() callconv(.c) void {
    if (!abi.enter(0x0803FEFC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x4);
            rt.r[4] = abi.read32(0x0803FFC8);
            abi.setRegNz(&rt.r[3], 0x68);
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(3);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[5]));
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 6;
        },
        10 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803FFE4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 11;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0xFF);
            rt.r[9] = rt.r[3];
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] = rt.r[0];
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(3);
            continue :blk 19;
        },
        18 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040160);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            continue :blk 19;
        },
        21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803FFE8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08040008 => continue :blk 24,
                0x08040034 => continue :blk 25,
                0x08040068 => continue :blk 26,
                0x080400A0 => continue :blk 27,
                0x080400D0 => continue :blk 28,
                0x080400FC => continue :blk 29,
                0x0804011C => continue :blk 30,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        22 => {
            abi.fetches(4);
            if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
            continue :blk 31;
        },
        23 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        24 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08040030);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x2);
            continue :blk 32;
        },
        25 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(0x0804005C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x08040060);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.r[3] = abi.read32(0x08040064);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040057)) return;
            continue :blk 33;
        },
        26 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            if (!abi.call(co.getCoPowerCost, 0x0804006F)) return;
            continue :blk 34;
        },
        27 => {
            abi.fetches(18);
            rt.r[5] = abi.read32(0x080400CC);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x3);
            if (!ui.hud.drawUiPanelCall(0x080400C1)) return;
            continue :blk 35;
        },
        28 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x080400F8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            continue :blk 36;
        },
        29 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08040118);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            continue :blk 37;
        },
        30 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(0x0804015C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040133)) return;
            continue :blk 38;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040164);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804014F)) return;
            continue :blk 23;
        },
        32 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x08040027)) return;
            continue :blk 39;
        },
        33 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 38;
        },
        34 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x08040098);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x20);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x0804009C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040091)) return;
            continue :blk 40;
        },
        35 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x26, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        36 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x080400F1)) return;
            continue :blk 41;
        },
        37 => {
            abi.fetches(11);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040113)) return;
            continue :blk 42;
        },
        38 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 19;
        },
        39 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write8(rt.r[4] +% 0x1B, @truncate(rt.r[0]));
            continue :blk 19;
        },
        40 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 19;
        },
        41 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 43;
        },
        42 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
            continue :blk 19;
        },
        43 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 19;
        },
        else => unreachable,
    }
}

pub fn campaignScoringPowerCostDrawBAbi() callconv(.c) void {
    if (!abi.enter(0x0803FF00)) return;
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
            abi.setRegNz(&rt.r[5], 0x4);
            rt.r[4] = abi.read32(0x0803FFC8);
            abi.setRegNz(&rt.r[3], 0x68);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(3);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[5]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 5;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803FFE4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 10;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0xFF);
            rt.r[9] = rt.r[3];
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] = rt.r[0];
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(3);
            continue :blk 18;
        },
        17 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040160);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            continue :blk 18;
        },
        20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803FFE8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08040008 => continue :blk 23,
                0x08040034 => continue :blk 24,
                0x08040068 => continue :blk 25,
                0x080400A0 => continue :blk 26,
                0x080400D0 => continue :blk 27,
                0x080400FC => continue :blk 28,
                0x0804011C => continue :blk 29,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        21 => {
            abi.fetches(4);
            if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
            continue :blk 30;
        },
        22 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        23 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08040030);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x2);
            continue :blk 31;
        },
        24 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(0x0804005C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x08040060);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.r[3] = abi.read32(0x08040064);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040057)) return;
            continue :blk 32;
        },
        25 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            if (!abi.call(co.getCoPowerCost, 0x0804006F)) return;
            continue :blk 33;
        },
        26 => {
            abi.fetches(18);
            rt.r[5] = abi.read32(0x080400CC);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x3);
            if (!ui.hud.drawUiPanelCall(0x080400C1)) return;
            continue :blk 34;
        },
        27 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x080400F8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            continue :blk 35;
        },
        28 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08040118);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            continue :blk 36;
        },
        29 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(0x0804015C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040133)) return;
            continue :blk 37;
        },
        30 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040164);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804014F)) return;
            continue :blk 22;
        },
        31 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x08040027)) return;
            continue :blk 38;
        },
        32 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 37;
        },
        33 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x08040098);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x20);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x0804009C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040091)) return;
            continue :blk 39;
        },
        34 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x26, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 18;
        },
        35 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x080400F1)) return;
            continue :blk 40;
        },
        36 => {
            abi.fetches(11);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040113)) return;
            continue :blk 41;
        },
        37 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 18;
        },
        38 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write8(rt.r[4] +% 0x1B, @truncate(rt.r[0]));
            continue :blk 18;
        },
        39 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 18;
        },
        40 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 42;
        },
        41 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
            continue :blk 18;
        },
        42 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 18;
        },
        else => unreachable,
    }
}

pub fn campaignScoringDrawRankCardEAbi() callconv(.c) void {
    if (!abi.enter(0x0803FE00)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE09)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE15)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x0803FFC4);
            rt.r[7] = abi.read32(0x0803FFC8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!dma.copyOamOrTilesCall(0x0803FE33)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE41)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x20);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x18);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE4F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE5F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0803FFCC);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!dma.copyOamOrTilesCall(0x0803FE75)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0803FFD0);
            rt.r[5] = abi.read8(rt.r[5] +% 0xD);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.setRegNz(&rt.r[1], 0x30);
            if (!dma.copyOamOrTilesCall(0x0803FE87)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0803FFD4);
            rt.r[0] = abi.read32(0x0803FFD8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!dma.copyOamOrTilesCall(0x0803FE9B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0803FFDC);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!dma.copyOamOrTilesCall(0x0803FEB1)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.r[2] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[1], rt.r[2] << 19);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[2] = abi.read32(0x0803FFE0);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!dma.copyOamOrTilesCall(0x0803FEBF)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0803FFE4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x68);
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0803FFE4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 15;
        },
        14 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 18;
        },
        16 => {
            abi.fetches(3);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[4]));
            continue :blk 17;
        },
        17 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x4);
            rt.r[4] = abi.read32(0x0803FFC8);
            abi.setRegNz(&rt.r[3], 0x68);
            continue :blk 21;
        },
        20 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 26;
        },
        23 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(3);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[5]));
            continue :blk 25;
        },
        25 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 23;
        },
        27 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 29;
        },
        28 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803FFE4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 28;
        },
        30 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0xFF);
            rt.r[9] = rt.r[3];
            continue :blk 31;
        },
        31 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] = rt.r[0];
            continue :blk 33;
        },
        33 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(3);
            continue :blk 36;
        },
        35 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        36 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040160);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        37 => {
            abi.fetches(3);
            continue :blk 36;
        },
        38 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803FFE8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08040008 => continue :blk 41,
                0x08040034 => continue :blk 42,
                0x08040068 => continue :blk 43,
                0x080400A0 => continue :blk 44,
                0x080400D0 => continue :blk 45,
                0x080400FC => continue :blk 46,
                0x0804011C => continue :blk 47,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        39 => {
            abi.fetches(4);
            if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
            continue :blk 48;
        },
        40 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        41 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08040030);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x2);
            continue :blk 49;
        },
        42 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(0x0804005C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x08040060);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.r[3] = abi.read32(0x08040064);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040057)) return;
            continue :blk 50;
        },
        43 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            if (!abi.call(co.getCoPowerCost, 0x0804006F)) return;
            continue :blk 51;
        },
        44 => {
            abi.fetches(18);
            rt.r[5] = abi.read32(0x080400CC);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x3);
            if (!ui.hud.drawUiPanelCall(0x080400C1)) return;
            continue :blk 52;
        },
        45 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x080400F8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            continue :blk 53;
        },
        46 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08040118);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            continue :blk 54;
        },
        47 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(0x0804015C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040133)) return;
            continue :blk 55;
        },
        48 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040164);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804014F)) return;
            continue :blk 40;
        },
        49 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x08040027)) return;
            continue :blk 56;
        },
        50 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 55;
        },
        51 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x08040098);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x20);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x0804009C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040091)) return;
            continue :blk 57;
        },
        52 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x26, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 36;
        },
        53 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x080400F1)) return;
            continue :blk 58;
        },
        54 => {
            abi.fetches(11);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040113)) return;
            continue :blk 59;
        },
        55 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 36;
        },
        56 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write8(rt.r[4] +% 0x1B, @truncate(rt.r[0]));
            continue :blk 36;
        },
        57 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 36;
        },
        58 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 60;
        },
        59 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
            continue :blk 36;
        },
        60 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 36;
        },
        else => unreachable,
    }
}

pub fn campaignScoringDrawRankCardAAbi() callconv(.c) void {
    if (!abi.enter(0x0803FD88)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1E);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read32(0x0803FF9C);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!dma.copyOamOrTilesCall(0x0803FDA3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803FFA0);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!dma.copyOamOrTilesCall(0x0803FDAD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803FFA4);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!dma.copyOamOrTilesCall(0x0803FDB7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803FFA8);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x18);
            if (!dma.copyOamOrTilesCall(0x0803FDC1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803FFAC);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!dma.copyOamOrTilesCall(0x0803FDCB)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803FFB0);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!dma.copyOamOrTilesCall(0x0803FDD5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803FFB4);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x30);
            if (!dma.copyOamOrTilesCall(0x0803FDDF)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803FFB8);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!dma.copyOamOrTilesCall(0x0803FDE9)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803FFBC);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!dma.copyOamOrTilesCall(0x0803FDF3)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.r[5] = abi.read32(0x0803FFC0);
            rt.r[0] = abi.read8(rt.r[5] +% 0x2);
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.getTileInfoCategoryByte, 0x0803FDFB)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE09)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE15)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x0803FFC4);
            rt.r[7] = abi.read32(0x0803FFC8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!dma.copyOamOrTilesCall(0x0803FE33)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE41)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x20);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x18);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE4F)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE5F)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0803FFCC);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!dma.copyOamOrTilesCall(0x0803FE75)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0803FFD0);
            rt.r[5] = abi.read8(rt.r[5] +% 0xD);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.setRegNz(&rt.r[1], 0x30);
            if (!dma.copyOamOrTilesCall(0x0803FE87)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0803FFD4);
            rt.r[0] = abi.read32(0x0803FFD8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!dma.copyOamOrTilesCall(0x0803FE9B)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0803FFDC);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!dma.copyOamOrTilesCall(0x0803FEB1)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(9);
            rt.r[2] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[1], rt.r[2] << 19);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[2] = abi.read32(0x0803FFE0);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!dma.copyOamOrTilesCall(0x0803FEBF)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0803FFE4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x68);
            continue :blk 27;
        },
        26 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0803FFE4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 28;
        },
        27 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        28 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 31;
        },
        29 => {
            abi.fetches(3);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[4]));
            continue :blk 30;
        },
        30 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x4);
            rt.r[4] = abi.read32(0x0803FFC8);
            abi.setRegNz(&rt.r[3], 0x68);
            continue :blk 34;
        },
        33 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        34 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        35 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 39;
        },
        36 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        37 => {
            abi.fetches(3);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[5]));
            continue :blk 38;
        },
        38 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 36;
        },
        40 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 41;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803FFE4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        42 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 41;
        },
        43 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0xFF);
            rt.r[9] = rt.r[3];
            continue :blk 44;
        },
        44 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        45 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] = rt.r[0];
            continue :blk 46;
        },
        46 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        47 => {
            abi.fetches(3);
            continue :blk 49;
        },
        48 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        49 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040160);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        50 => {
            abi.fetches(3);
            continue :blk 49;
        },
        51 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803FFE8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08040008 => continue :blk 54,
                0x08040034 => continue :blk 55,
                0x08040068 => continue :blk 56,
                0x080400A0 => continue :blk 57,
                0x080400D0 => continue :blk 58,
                0x080400FC => continue :blk 59,
                0x0804011C => continue :blk 60,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        52 => {
            abi.fetches(4);
            if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
            continue :blk 61;
        },
        53 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        54 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08040030);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x2);
            continue :blk 62;
        },
        55 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(0x0804005C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x08040060);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.r[3] = abi.read32(0x08040064);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040057)) return;
            continue :blk 63;
        },
        56 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            if (!abi.call(co.getCoPowerCost, 0x0804006F)) return;
            continue :blk 64;
        },
        57 => {
            abi.fetches(18);
            rt.r[5] = abi.read32(0x080400CC);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x3);
            if (!ui.hud.drawUiPanelCall(0x080400C1)) return;
            continue :blk 65;
        },
        58 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x080400F8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            continue :blk 66;
        },
        59 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08040118);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            continue :blk 67;
        },
        60 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(0x0804015C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040133)) return;
            continue :blk 68;
        },
        61 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040164);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804014F)) return;
            continue :blk 53;
        },
        62 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x08040027)) return;
            continue :blk 69;
        },
        63 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 68;
        },
        64 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x08040098);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x20);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x0804009C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040091)) return;
            continue :blk 70;
        },
        65 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x26, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 49;
        },
        66 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x080400F1)) return;
            continue :blk 71;
        },
        67 => {
            abi.fetches(11);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040113)) return;
            continue :blk 72;
        },
        68 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 49;
        },
        69 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write8(rt.r[4] +% 0x1B, @truncate(rt.r[0]));
            continue :blk 49;
        },
        70 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 49;
        },
        71 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 73;
        },
        72 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
            continue :blk 49;
        },
        73 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 49;
        },
        else => unreachable,
    }
}

pub fn campaignScoringDrawRankCardBAbi() callconv(.c) void {
    if (!abi.enter(0x0803FDF6)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.getTileInfoCategoryByte, 0x0803FDFB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE09)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE15)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x0803FFC4);
            rt.r[7] = abi.read32(0x0803FFC8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!dma.copyOamOrTilesCall(0x0803FE33)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE41)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x20);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x18);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE4F)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE5F)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0803FFCC);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!dma.copyOamOrTilesCall(0x0803FE75)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0803FFD0);
            rt.r[5] = abi.read8(rt.r[5] +% 0xD);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.setRegNz(&rt.r[1], 0x30);
            if (!dma.copyOamOrTilesCall(0x0803FE87)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0803FFD4);
            rt.r[0] = abi.read32(0x0803FFD8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!dma.copyOamOrTilesCall(0x0803FE9B)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0803FFDC);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!dma.copyOamOrTilesCall(0x0803FEB1)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            rt.r[2] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[1], rt.r[2] << 19);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[2] = abi.read32(0x0803FFE0);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!dma.copyOamOrTilesCall(0x0803FEBF)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0803FFE4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x68);
            continue :blk 17;
        },
        16 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0803FFE4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 18;
        },
        17 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[4]));
            continue :blk 20;
        },
        20 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x4);
            rt.r[4] = abi.read32(0x0803FFC8);
            abi.setRegNz(&rt.r[3], 0x68);
            continue :blk 24;
        },
        23 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(3);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[5]));
            continue :blk 28;
        },
        28 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 26;
        },
        30 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803FFE4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 31;
        },
        33 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0xFF);
            rt.r[9] = rt.r[3];
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] = rt.r[0];
            continue :blk 36;
        },
        36 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        37 => {
            abi.fetches(3);
            continue :blk 39;
        },
        38 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        39 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040160);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        40 => {
            abi.fetches(3);
            continue :blk 39;
        },
        41 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803FFE8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08040008 => continue :blk 44,
                0x08040034 => continue :blk 45,
                0x08040068 => continue :blk 46,
                0x080400A0 => continue :blk 47,
                0x080400D0 => continue :blk 48,
                0x080400FC => continue :blk 49,
                0x0804011C => continue :blk 50,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        42 => {
            abi.fetches(4);
            if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
            continue :blk 51;
        },
        43 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        44 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08040030);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x2);
            continue :blk 52;
        },
        45 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(0x0804005C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x08040060);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.r[3] = abi.read32(0x08040064);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040057)) return;
            continue :blk 53;
        },
        46 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            if (!abi.call(co.getCoPowerCost, 0x0804006F)) return;
            continue :blk 54;
        },
        47 => {
            abi.fetches(18);
            rt.r[5] = abi.read32(0x080400CC);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x3);
            if (!ui.hud.drawUiPanelCall(0x080400C1)) return;
            continue :blk 55;
        },
        48 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x080400F8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            continue :blk 56;
        },
        49 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08040118);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            continue :blk 57;
        },
        50 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(0x0804015C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040133)) return;
            continue :blk 58;
        },
        51 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040164);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804014F)) return;
            continue :blk 43;
        },
        52 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x08040027)) return;
            continue :blk 59;
        },
        53 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 58;
        },
        54 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x08040098);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x20);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x0804009C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040091)) return;
            continue :blk 60;
        },
        55 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x26, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 39;
        },
        56 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x080400F1)) return;
            continue :blk 61;
        },
        57 => {
            abi.fetches(11);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040113)) return;
            continue :blk 62;
        },
        58 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 39;
        },
        59 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write8(rt.r[4] +% 0x1B, @truncate(rt.r[0]));
            continue :blk 39;
        },
        60 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 39;
        },
        61 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 63;
        },
        62 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
            continue :blk 39;
        },
        63 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 39;
        },
        else => unreachable,
    }
}

pub fn campaignScoringDrawRankCardCAbi() callconv(.c) void {
    if (!abi.enter(0x0803FDFA)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE09)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE15)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x0803FFC4);
            rt.r[7] = abi.read32(0x0803FFC8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!dma.copyOamOrTilesCall(0x0803FE33)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE41)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x20);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x18);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE4F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE5F)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0803FFCC);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!dma.copyOamOrTilesCall(0x0803FE75)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0803FFD0);
            rt.r[5] = abi.read8(rt.r[5] +% 0xD);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.setRegNz(&rt.r[1], 0x30);
            if (!dma.copyOamOrTilesCall(0x0803FE87)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0803FFD4);
            rt.r[0] = abi.read32(0x0803FFD8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!dma.copyOamOrTilesCall(0x0803FE9B)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0803FFDC);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!dma.copyOamOrTilesCall(0x0803FEB1)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(9);
            rt.r[2] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[1], rt.r[2] << 19);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[2] = abi.read32(0x0803FFE0);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!dma.copyOamOrTilesCall(0x0803FEBF)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0803FFE4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x68);
            continue :blk 16;
        },
        15 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0803FFE4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 17;
        },
        16 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 20;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[4]));
            continue :blk 19;
        },
        19 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x4);
            rt.r[4] = abi.read32(0x0803FFC8);
            abi.setRegNz(&rt.r[3], 0x68);
            continue :blk 23;
        },
        22 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        23 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(3);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[5]));
            continue :blk 27;
        },
        27 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 25;
        },
        29 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803FFE4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 30;
        },
        32 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0xFF);
            rt.r[9] = rt.r[3];
            continue :blk 33;
        },
        33 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] = rt.r[0];
            continue :blk 35;
        },
        35 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(3);
            continue :blk 38;
        },
        37 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        38 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040160);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        39 => {
            abi.fetches(3);
            continue :blk 38;
        },
        40 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803FFE8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08040008 => continue :blk 43,
                0x08040034 => continue :blk 44,
                0x08040068 => continue :blk 45,
                0x080400A0 => continue :blk 46,
                0x080400D0 => continue :blk 47,
                0x080400FC => continue :blk 48,
                0x0804011C => continue :blk 49,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        41 => {
            abi.fetches(4);
            if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
            continue :blk 50;
        },
        42 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        43 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08040030);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x2);
            continue :blk 51;
        },
        44 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(0x0804005C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x08040060);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.r[3] = abi.read32(0x08040064);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040057)) return;
            continue :blk 52;
        },
        45 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            if (!abi.call(co.getCoPowerCost, 0x0804006F)) return;
            continue :blk 53;
        },
        46 => {
            abi.fetches(18);
            rt.r[5] = abi.read32(0x080400CC);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x3);
            if (!ui.hud.drawUiPanelCall(0x080400C1)) return;
            continue :blk 54;
        },
        47 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x080400F8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            continue :blk 55;
        },
        48 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08040118);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            continue :blk 56;
        },
        49 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(0x0804015C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040133)) return;
            continue :blk 57;
        },
        50 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040164);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804014F)) return;
            continue :blk 42;
        },
        51 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x08040027)) return;
            continue :blk 58;
        },
        52 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 57;
        },
        53 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x08040098);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x20);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x0804009C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040091)) return;
            continue :blk 59;
        },
        54 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x26, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 38;
        },
        55 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x080400F1)) return;
            continue :blk 60;
        },
        56 => {
            abi.fetches(11);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040113)) return;
            continue :blk 61;
        },
        57 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 38;
        },
        58 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write8(rt.r[4] +% 0x1B, @truncate(rt.r[0]));
            continue :blk 38;
        },
        59 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 38;
        },
        60 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 62;
        },
        61 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
            continue :blk 38;
        },
        62 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 38;
        },
        else => unreachable,
    }
}

pub fn campaignScoringDrawRankCardDAbi() callconv(.c) void {
    if (!abi.enter(0x0803FDFC)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE09)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE15)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x0803FFC4);
            rt.r[7] = abi.read32(0x0803FFC8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!dma.copyOamOrTilesCall(0x0803FE33)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE41)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x20);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x18);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE4F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803FE5F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0803FFCC);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!dma.copyOamOrTilesCall(0x0803FE75)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0803FFD0);
            rt.r[5] = abi.read8(rt.r[5] +% 0xD);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.setRegNz(&rt.r[1], 0x30);
            if (!dma.copyOamOrTilesCall(0x0803FE87)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0803FFD4);
            rt.r[0] = abi.read32(0x0803FFD8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!dma.copyOamOrTilesCall(0x0803FE9B)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0803FFDC);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!dma.copyOamOrTilesCall(0x0803FEB1)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            rt.r[2] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[1], rt.r[2] << 19);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[2] = abi.read32(0x0803FFE0);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!dma.copyOamOrTilesCall(0x0803FEBF)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0803FFE4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x68);
            continue :blk 15;
        },
        14 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0803FFE4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 16;
        },
        15 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 19;
        },
        17 => {
            abi.fetches(3);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[4]));
            continue :blk 18;
        },
        18 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x4);
            rt.r[4] = abi.read32(0x0803FFC8);
            abi.setRegNz(&rt.r[3], 0x68);
            continue :blk 22;
        },
        21 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(3);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[5]));
            continue :blk 26;
        },
        26 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 24;
        },
        28 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803FFE4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 29;
        },
        31 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0xFF);
            rt.r[9] = rt.r[3];
            continue :blk 32;
        },
        32 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] = rt.r[0];
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(3);
            continue :blk 37;
        },
        36 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040160);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        38 => {
            abi.fetches(3);
            continue :blk 37;
        },
        39 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803FFE8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08040008 => continue :blk 42,
                0x08040034 => continue :blk 43,
                0x08040068 => continue :blk 44,
                0x080400A0 => continue :blk 45,
                0x080400D0 => continue :blk 46,
                0x080400FC => continue :blk 47,
                0x0804011C => continue :blk 48,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        40 => {
            abi.fetches(4);
            if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
            continue :blk 49;
        },
        41 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        42 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08040030);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x2);
            continue :blk 50;
        },
        43 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(0x0804005C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x08040060);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.r[3] = abi.read32(0x08040064);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040057)) return;
            continue :blk 51;
        },
        44 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            if (!abi.call(co.getCoPowerCost, 0x0804006F)) return;
            continue :blk 52;
        },
        45 => {
            abi.fetches(18);
            rt.r[5] = abi.read32(0x080400CC);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x3);
            if (!ui.hud.drawUiPanelCall(0x080400C1)) return;
            continue :blk 53;
        },
        46 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x080400F8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            continue :blk 54;
        },
        47 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08040118);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            continue :blk 55;
        },
        48 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(0x0804015C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040133)) return;
            continue :blk 56;
        },
        49 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040164);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804014F)) return;
            continue :blk 41;
        },
        50 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x08040027)) return;
            continue :blk 57;
        },
        51 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 56;
        },
        52 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x08040098);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x20);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x0804009C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040091)) return;
            continue :blk 58;
        },
        53 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x26, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 37;
        },
        54 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x080400F1)) return;
            continue :blk 59;
        },
        55 => {
            abi.fetches(11);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040113)) return;
            continue :blk 60;
        },
        56 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 37;
        },
        57 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write8(rt.r[4] +% 0x1B, @truncate(rt.r[0]));
            continue :blk 37;
        },
        58 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 37;
        },
        59 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 61;
        },
        60 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
            continue :blk 37;
        },
        61 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 37;
        },
        else => unreachable,
    }
}

pub fn campaignFlowRouteTailAAbi() callconv(.c) void {
    if (!abi.enter(0x0803A6B4)) return;
    abi.fetches(3);
    rt.recompReturn(rt.r[14]); return;
}

pub fn campaignFlowRouteTailBAbi() callconv(.c) void {
    if (!abi.enter(0x0803A6B8)) return;
    abi.fetches(8);
    rt.r[3] = abi.read32(0x0803A6C4);
    rt.r[2] = abi.read32(rt.r[3] +% 0x0);
    abi.write8(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
    rt.r[0] = abi.read32(rt.r[3] +% 0x0);
    abi.write8(rt.r[0] +% 0x1F, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn campaignBriefingStateHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0803D598)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803D5A8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        2 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0803D5AC);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn campaignSelectStateStepAAbi() callconv(.c) void {
    if (!abi.enter(0x0803DFA0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0803DFB0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x2);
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

pub fn campaignSelectStateStepDAbi() callconv(.c) void {
    if (!abi.enter(0x0803E008)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0803E018);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x2);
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

pub fn campaignSelectStateStepEAbi() callconv(.c) void {
    if (!abi.enter(0x0803E024)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803E030);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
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

pub fn campaignSelectStateStepFAbi() callconv(.c) void {
    if (!abi.enter(0x0803E060)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803E06C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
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

pub fn campaignMissionFlagSetSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0803EFCC)) return;
    abi.fetches(13);
    rt.r[1] = abi.read32(0x0803EFE4);
    abi.setRegNz(&rt.r[2], rt.r[0] >> 3);
    rt.cpuAdd(&rt.r[1], rt.r[1], 0x3, true);
    rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
    abi.setRegNz(&rt.r[1], 0x7);
    abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
    abi.setRegNz(&rt.r[0], 0x1);
    abi.setRegNz(&rt.r[0], rt.armLsl(rt.r[0], rt.r[1] & 0xFF));
    rt.r[2] = abi.read8(rt.r[2] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    rt.recompReturn(rt.r[14]); return;
}

pub fn campaignUnlockMapIdLookupAbi() callconv(.c) void {
    if (!abi.enter(0x0803F02C)) return;
    abi.fetches(13);
    rt.r[1] = abi.read32(0x0803F044);
    abi.setRegNz(&rt.r[2], rt.r[0] >> 3);
    rt.cpuAdd(&rt.r[1], rt.r[1], 0x1A, true);
    rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
    abi.setRegNz(&rt.r[1], 0x7);
    abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
    abi.setRegNz(&rt.r[0], 0x1);
    abi.setRegNz(&rt.r[0], rt.armLsl(rt.r[0], rt.r[1] & 0xFF));
    rt.r[2] = abi.read8(rt.r[2] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    rt.recompReturn(rt.r[14]); return;
}

pub fn campaignSaveSlotMetaReadAbi() callconv(.c) void {
    if (!abi.enter(0x0803F128)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.r[2] = abi.read32(0x0803F13C);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 19);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x15);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0803F144);
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn campaignSaveRecordSlotWriteAbi() callconv(.c) void {
    if (!abi.enter(0x0803FB00)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0803FB14);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn campaignFlowRestoreUiAndSettingsAbi() callconv(.c) void {
    if (!abi.enter(0x0803A244)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(turn.missions.initBattleUiModeAndSettings, 0x0803A24B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0803A25C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(save_flags.campaignSaveFlagsRestoreAbi, 0x0803A265)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(ui.screens.uiSpawnProc3DB7CAbi, 0x0803A259)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(ui.screens.uiSpawnProc3DB7CAbi, 0x0803A269)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(turn.phase_ui.turnClearIrqDmaFlagsAndUpdateAbi, 0x0803A26D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignFlowRouteStepAAbi() callconv(.c) void {
    if (!abi.enter(0x0803A2E8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0803A314);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.recompReturn(rt.r[14]); return;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn campaignFlowRouteStepBAbi() callconv(.c) void {
    if (!abi.enter(0x0803A318)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = abi.read32(0x0803A334);
            abi.setRegNz(&rt.r[1], rt.r[0] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn campaignFlowRouteStepCAbi() callconv(.c) void {
    if (!abi.enter(0x0803A354)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[2] = abi.read32(0x0803A370);
            abi.setRegNz(&rt.r[1], rt.r[0] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[3]);
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn campaignFlowKillProcCallbackAbi() callconv(.c) void {
    if (!abi.enter(0x0803A61C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0803A648);
            rt.r[0] = abi.read32(rt.r[1] +% 0x14);
            abi.write32(rt.r[1] +% 0x18, rt.r[0]);
            abi.write32(rt.r[1] +% 0x1C, rt.r[0]);
            abi.write32(rt.r[1] +% 0x20, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0803A64C);
            if (!proc.killProcByCallbackCall(0x0803A643)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2D, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignClearProcSlotStatusAbi() callconv(.c) void {
    if (!abi.enter(0x0803BC0C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0803BC24);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1C);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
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
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803BC28);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0803BC21)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn campaignBriefingTilemapCopyAbi() callconv(.c) void {
    if (!abi.enter(0x0803D450)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(dma.copyBgTilemapBlockA, 0x0803D457)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0803D474);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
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
            abi.fetches(4);
            if (!abi.call(ui.screens.uiSpawnProc3D2C0Abi, 0x0803D46B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0803D478);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn campaignBriefingRngDmaSfxAbi() callconv(.c) void {
    if (!abi.enter(0x0803D4FC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0803D52C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(math.advanceRngAbi, 0x0803D51F)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x71, 0x0803D513)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803D534);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x98);
            if (!dma.copyOamOrTilesCall(0x0803D529)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803D530);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0803D51B)) return;
            continue :blk 1;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignWorldTransitionChainAbi() callconv(.c) void {
    if (!abi.enter(0x0803DB50)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], 0x15);
            if (!abi.call(campaignSaveSyncStepAAbi, 0x0803DB59)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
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
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x15);
            if (!abi.call(campaignSaveSyncStepBAbi, 0x0803DB65)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(campaignSaveSyncStepCAbi, 0x0803DB69)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn campaignWorldSceneStepAAbi() callconv(.c) void {
    if (!abi.enter(0x0803DC6C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0803DC84);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(ui.screens.uiOpenWindowMode3Abi, 0x0803DC8D)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            if (!abi.call(state.init.stateSpawnCutsceneFlagProcAbi, 0x0803DC81)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn campaignWorldSceneStepBAbi() callconv(.c) void {
    if (!abi.enter(0x0803DC90)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0803DCB0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(campaignSelectMissionMode0Abi, 0x0803DCB9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(sprite_anim.spritePoolTickCallbacksAbi, 0x0803DCA5)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(state.init.stateSpawnCutsceneFlagProcAbi, 0x0803DCAF)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn campaignWorldSceneStepDAbi() callconv(.c) void {
    if (!abi.enter(0x0803DCF8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0803DD18);
            rt.r[0] = abi.read8(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(ui.screens.uiSetMode2SpawnProc3DE24Abi, 0x0803DD21)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(sprite_anim.spritePoolTickCallbacksAbi, 0x0803DD0D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(state.init.stateSpawnCutsceneFlagProcAbi, 0x0803DD17)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn campaignMissionCheckUnlockFlagAbi() callconv(.c) void {
    if (!abi.enter(0x0803DE60)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[3] = abi.read32(0x0803DE94);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x24);
            rt.r[1] = abi.read32(0x0803DE98);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[3] +% 0x24, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(campaignMissionFlagQueryPairAbi, 0x0803DE89)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x12, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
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

pub fn campaignMissionCheckPlus21FlagAbi() callconv(.c) void {
    if (!abi.enter(0x0803DE9C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(save_flags.campaignUnlockBitTestPlus21Abi, 0x0803DEA5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803DEBC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 2;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn campaignSelectWarRoomUnlockCheckedAbi() callconv(.c) void {
    if (!abi.enter(0x0803DEC8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(campaignMissionCheckUnlockFlagAbi, 0x0803DECF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(campaignMissionCheckPlus21FlagAbi, 0x0803DED3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0803DEFC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803DEE4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(sprite_anim.spritePoolGetBasePtrAbi, 0x0803DEF3)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(campaignSelectWarRoomMode1Abi, 0x0803DEF7)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignSelectHelperAAbi() callconv(.c) void {
    if (!abi.enter(0x0803DF40)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(campaignSelectStateStepDAbi, 0x0803DF47)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x2, true);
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn campaignSelectHelperBAbi() callconv(.c) void {
    if (!abi.enter(0x0803DF58)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(campaignSelectStateStepAAbi, 0x0803DF5F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x2, true);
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn campaignSelectHelperCAbi() callconv(.c) void {
    if (!abi.enter(0x0803DF70)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(campaignSelectStateStepBAbi, 0x0803DF77)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x2, true);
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn campaignSelectHelperDAbi() callconv(.c) void {
    if (!abi.enter(0x0803DF88)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(campaignSelectStateStepCAbi, 0x0803DF8F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x2, true);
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn campaignSelectStateStepBAbi() callconv(.c) void {
    if (!abi.enter(0x0803DFB8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803DFC4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0803DFD8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn campaignSelectStateStepCAbi() callconv(.c) void {
    if (!abi.enter(0x0803DFE0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803DFEC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0803E000);
            rt.r[0] = abi.read8(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn campaignSelectStateCheckBit21Abi() callconv(.c) void {
    if (!abi.enter(0x0803E038)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], 0x6);
            if (!abi.call(save_flags.campaignUnlockBitTestPlus21Abi, 0x0803E041)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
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
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803E054);
            rt.r[0] = abi.read32(rt.r[0] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn campaignSaveShadowClearAAbi() callconv(.c) void {
    if (!abi.enter(0x0803E3BC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0803E3FC);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(27);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.write8(rt.r[2] +% 0xD, @truncate(rt.r[3]));
            abi.write8(rt.r[2] +% 0x7, @truncate(rt.r[3]));
            abi.write8(rt.r[2] +% 0x8, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[3]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn campaignSaveShadowClearBAbi() callconv(.c) void {
    if (!abi.enter(0x0803E3C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(27);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.write8(rt.r[2] +% 0xD, @truncate(rt.r[3]));
            abi.write8(rt.r[2] +% 0x7, @truncate(rt.r[3]));
            abi.write8(rt.r[2] +% 0x8, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[3]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn campaignTileInfoBitQueryAAbi() callconv(.c) void {
    if (!abi.enter(0x0803E960)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(campaignTileInfoBitTestPlus3Abi, 0x0803E967)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn campaignTileInfoBitQueryBAbi() callconv(.c) void {
    if (!abi.enter(0x0803E978)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(campaignTileInfoBitTestPlus3Abi, 0x0803E97F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockBitCheck21AAbi() callconv(.c) void {
    if (!abi.enter(0x0803EA50)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0803EA60);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(save_flags.campaignUnlockBitTestPlus21Abi, 0x0803EA6B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockBitCheck00Abi() callconv(.c) void {
    if (!abi.enter(0x0803EA7C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(save_flags.campaignUnlockBitTestPlus0Abi, 0x0803EA83)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockResolveMapCAbi() callconv(.c) void {
    if (!abi.enter(0x0803EB04)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EB0B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803EB24);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockBitCheck1DAbi() callconv(.c) void {
    if (!abi.enter(0x0803EC38)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(save_flags.campaignUnlockBitTestPlus1DAbi, 0x0803EC3F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn campaignSaveDataTransformCoreAbi() callconv(.c) void {
    if (!abi.enter(0x0803ED10)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = abi.read32(0x0803ED20);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[2] +% 0x4);
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn campaignMissionFlagQueryPairAbi() callconv(.c) void {
    if (!abi.enter(0x0803EF74)) return;
    abi.fetches(22);
    legacy_clusters.pushRegs(&.{ 4, 14 });
    abi.setRegNz(&rt.r[1], rt.r[1] << 24);
    abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
    rt.r[2] = abi.read32(0x0803EF9C);
    abi.setRegNz(&rt.r[3], rt.r[0] >> 3);
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x1D, true);
    rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
    abi.setRegNz(&rt.r[2], 0x7);
    abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
    abi.setRegNz(&rt.r[0], 0x1);
    abi.setRegNz(&rt.r[0], rt.armLsl(rt.r[0], rt.r[2] & 0xFF));
    rt.r[4] = abi.read8(rt.r[3] +% 0x0);
    abi.setRegNz(&rt.r[4], rt.r[4] & ~rt.r[0]);
    rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
    abi.setRegNz(&rt.r[1], rt.armLsl(rt.r[1], rt.r[2] & 0xFF));
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
    legacy_clusters.popRegsSeq(&.{ 4 });
    legacy_clusters.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
}

pub fn campaignMissionFlagReadSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0803EFA0)) return;
    abi.fetches(22);
    legacy_clusters.pushRegs(&.{ 4, 14 });
    abi.setRegNz(&rt.r[1], rt.r[1] << 24);
    abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
    rt.r[2] = abi.read32(0x0803EFC8);
    abi.setRegNz(&rt.r[3], rt.r[0] >> 3);
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x21, true);
    rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
    abi.setRegNz(&rt.r[2], 0x7);
    abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
    abi.setRegNz(&rt.r[0], 0x1);
    abi.setRegNz(&rt.r[0], rt.armLsl(rt.r[0], rt.r[2] & 0xFF));
    rt.r[4] = abi.read8(rt.r[3] +% 0x0);
    abi.setRegNz(&rt.r[4], rt.r[4] & ~rt.r[0]);
    rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
    abi.setRegNz(&rt.r[1], rt.armLsl(rt.r[1], rt.r[2] & 0xFF));
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
    legacy_clusters.popRegsSeq(&.{ 4 });
    legacy_clusters.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
}

pub fn campaignSaveSlotDivCalcAbi() callconv(.c) void {
    if (!abi.enter(0x0803F080)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0xA4, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!bios.divSwiCall(0x0803F09B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn campaignTileCategoryQueryAbi() callconv(.c) void {
    if (!abi.enter(0x0803F0A8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(map.cursor_fog.getTileInfoCategoryByte, 0x0803F0B3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 2;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn campaignMapWorkspaceResetAbi() callconv(.c) void {
    if (!abi.enter(0x0803F0C8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[3], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn campaignMapWorkspaceStepAbi() callconv(.c) void {
    if (!abi.enter(0x0803F0E6)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            continue :blk 0;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[3], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignMapWorkspaceInitWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0803F0FC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.r[1] = abi.read32(0x0803F11C);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 19);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x15);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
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
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(campaignMapWorkspaceResetAbi, 0x0803F119)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn campaignWarRoomSlotResetAndBuildAbi() callconv(.c) void {
    if (!abi.enter(0x0803F314)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.r[0] = abi.read32(0x0803F340);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0803F344);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(campaignMissionResultRecordAbi, 0x0803F33B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x5, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x0803F344);
            if (!abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x0803F333)) return;
            continue :blk 1;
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

pub fn campaignWarRoomRankClampAbi() callconv(.c) void {
    if (!abi.enter(0x0803F5FE)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[13] +%= 0x2C;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 0;
        },
        else => unreachable,
    }
}

pub fn campaignMissionEntryWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0803F87C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(campaignMissionEntryLoadAndResetAbi, 0x0803F887)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xB, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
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

pub fn campaignMissionNoopReturnAAbi() callconv(.c) void {
    if (!abi.enter(0x0803F8F2)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.write8(rt.r[1] +% 0x1B, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x1C, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x12, true);
            rt.r[0] = abi.read32(0x0803F930);
            rt.cpuAdd(&rt.r[3], rt.r[6], rt.r[0], true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn campaignMissionNoopReturnBAbi() callconv(.c) void {
    if (!abi.enter(0x0803F8F4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.write8(rt.r[1] +% 0x1B, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x1C, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x12, true);
            rt.r[0] = abi.read32(0x0803F930);
            rt.cpuAdd(&rt.r[3], rt.r[6], rt.r[0], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn campaignSaveRecordSlotQueryAbi() callconv(.c) void {
    if (!abi.enter(0x0803FB44)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(0x0803FB64);
            rt.r[1] = abi.read32(0x0803FB68);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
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

pub fn campaignSaveAudioCueAAbi() callconv(.c) void {
    if (!abi.enter(0x0803FB6C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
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
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(state.init.stateWritePoolSlotByteAbi, 0x0803FB81)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn campaignSaveAudioCueAndProcAbi() callconv(.c) void {
    if (!abi.enter(0x0803FB84)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803FBB0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0803FBA5)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(state.init.stateWritePoolSlotByteAbi, 0x0803FB9D)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(7);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[4]));
            abi.write32(rt.r[0] +% 0x18, rt.r[5]);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignFlowScoringHelperBAbi() callconv(.c) void {
    if (!abi.enter(0x0803A0A4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = abi.read32(0x0803A0E4);
            rt.r[0] = abi.read32(rt.r[1] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x20, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x20, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn campaignFlowScoringDivAbi() callconv(.c) void {
    if (!abi.enter(0x0803A0E8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = abi.read32(0x0803A124);
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!bios.divSwiCall(0x0803A11D)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x80, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[5] = abi.read16(rt.r[2] +% 0x26);
            abi.setRegNz(&rt.r[0], rt.r[5] >> 4);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn campaignFlowScoringTransitionAbi() callconv(.c) void {
    if (!abi.enter(0x0803A270)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x0803A2D8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x1A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[2] = abi.read32(0x0803A2DC);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x33, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3F, true);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x39, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(state.init.stateInitDefaultPlayerOrderAbi, 0x0803A2D1)) return;
            continue :blk 4;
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

pub fn campaignFlowCheckArmyAliveAbi() callconv(.c) void {
    if (!abi.enter(0x0803A664)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.records.isArmyAlive, 0x0803A671)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0803A6A8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8E, true);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            continue :blk 4;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn campaignFlowRouteMaskCheckAbi() callconv(.c) void {
    if (!abi.enter(0x0803A948)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x0803A99C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[3] = rt.sext8(abi.read8(rt.r[0] +% rt.r[3]));
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 24));
            rt.r[6] = rt.r[12];
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x2B, true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 24);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 24));
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 17);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        7 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn campaignFlowRoutePathLoopAbi() callconv(.c) void {
    if (!abi.enter(0x0803B032)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(campaignFlowRouteBoundsCheckAbi, 0x0803B041)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0803B074);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0803B078);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x0803B04D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateSpawnWeatherParticleSlotAbi, 0x0803B051)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x0803B07C);
            rt.r[1] = abi.read32(0x0803B080);
            rt.r[4] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateEnableFlag1AndRecalcPathAbi, 0x0803B071)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803B0B4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(pathfinding.reconstructShortestPath, 0x0803B08F)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(campaignFlowRouteDispatchEvalAbi, 0x0803B093)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0803B0B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x0803B0BC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x0803B0AD)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(flow.hasUniqueMovePathCoords, 0x0803B097)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateEnableFlag1AndRecalcPathAbi, 0x0803B0A1)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn campaignScoringTableStepAAbi() callconv(.c) void {
    if (!abi.enter(0x0803B0C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x0803B0F0);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[4], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        7 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2B, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 5;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn campaignScoringTableStepBAbi() callconv(.c) void {
    if (!abi.enter(0x0803B124)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.r[0] = abi.read32(0x0803B140);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 5;
        },
        7 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2B, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 5;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn campaignScoringTableStepCAbi() callconv(.c) void {
    if (!abi.enter(0x0803B194)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 24);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read32(0x0803B1D0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[6]));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(null, rt.r[1], rt.r[3], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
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
            rt.cpuSub(null, rt.r[1], 0x9F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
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
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], 0x4);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(null, rt.r[0], rt.r[5], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xEF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn campaignCursorOamQueueStepAbi() callconv(.c) void {
    if (!abi.enter(0x0803B41C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x80, true);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[1] = abi.read16(rt.r[4] +% 0x20);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x20, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x80);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            abi.write16(rt.r[4] +% 0x20, @truncate(rt.r[1]));
            abi.write32(rt.r[4] +% 0x8, rt.r[5]);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(map.overlay.mapQueueCursorOamEntryAbi, 0x0803B451)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[5]));
            abi.write32(rt.r[4] +% 0x8, rt.r[5]);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignAnimatorStepAndClearAAbi() callconv(.c) void {
    if (!abi.enter(0x0803B464)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x0803B4D0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(proc.procAnimPosXSetAbi, 0x0803B471)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x0803B4D4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordXAbi, 0x0803B49F)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            continue :blk 2;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0803B4A9)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(proc.procAnimStepAndClearOamAbi, 0x0803B4B9)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(proc.procAnimFrameSetAbi, 0x0803B4C3)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!proc.clearProcSlotCall(0x0803B4C9)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn campaignAnimatorStepAndClearBAbi() callconv(.c) void {
    if (!abi.enter(0x0803B4F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x0803B544);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.procAnimFrameSetAbi, 0x0803B507)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(proc.procAnimPosXSetAbi, 0x0803B50F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 14);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordXAbi, 0x0803B525)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0803B52F)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!proc.clearProcSlotCall(0x0803B53D)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn campaignAnimatorSlotSpawnWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0803B5E4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x20, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x8, rt.r[5]);
            continue :blk 3;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(11);
            rt.r[0] = abi.read16(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x20, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x22);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write16(rt.r[4] +% 0x22, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 1;
        },
        8 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x24);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!abi.call(campaignAnimatorSlotSpawnPackAbi, 0x0803B62D)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(12);
            rt.r[0] = abi.read16(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x20, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x22);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            abi.write16(rt.r[4] +% 0x22, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[0]));
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn campaignScoringSpawnProcAbi() callconv(.c) void {
    if (!abi.enter(0x0803B64C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0803B68C);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0803B659)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x26, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn campaignScoringSpawnProcWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0803B9DC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x0803BA38);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(11);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0803BA3C);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            rt.r[3] = abi.read32(0x0803BA40);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[2] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            rt.r[0] = abi.read32(0x0803BA44);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(campaignScoringSpawnProcAbi, 0x0803BA29)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[4] +% 0x18);
            rt.r[0] = abi.read16(rt.r[1] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn campaignBgLayersTeardownAbi() callconv(.c) void {
    if (!abi.enter(0x0803BA54)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            abi.pushLr();
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x0803BA94);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(11);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0803BA98);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(0x0803BA9C);
            if (!proc.killProcByCallbackCall(0x0803BA89)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(proc.winBoxStyleInitAAbi, 0x0803BA8D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0803BA91)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn campaignTrigOrbitAnimStepAbi() callconv(.c) void {
    if (!abi.enter(0x0803BD74)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            if (!abi.call(state.init.stateBindAnimatorPaletteAttrAbi, 0x0803BD7F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            abi.write16(rt.r[7] +% 0x28, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0803BD99)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(proc.procWakeByScriptDefAbi, 0x0803BD93)) return;
            continue :blk 2;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 18);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0803BDA5)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 18);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0803BDB3)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 18);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0803BDBF)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 18);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[7] +% rt.r[2]));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0803BDD5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[7] +% 0x24, @truncate(rt.r[0]));
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignRefreshViewportAndDisplayAAbi() callconv(.c) void {
    if (!abi.enter(0x0803C710)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[4] = abi.read32(0x0803C750);
            abi.setRegNz(&rt.r[3], 0xBA);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.r[2] = abi.read32(0x0803C754);
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0803C737)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_080198FC, 0x0803C743)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.refreshViewportTerrainTiles, 0x0803C747)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.refreshViewportOverlayTiles, 0x0803C74B)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignRefreshViewportAndDisplayBAbi() callconv(.c) void {
    if (!abi.enter(0x0803C82C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x0803C833)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[4] = abi.read32(0x0803C870);
            abi.setRegNz(&rt.r[3], 0xBA);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.r[2] = abi.read32(0x0803C874);
            continue :blk 2;
        },
        2 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0803C857)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_080198FC, 0x0803C863)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.refreshViewportTerrainTiles, 0x0803C867)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.refreshViewportOverlayTiles, 0x0803C86B)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignDrawCursorBracketsAbi() callconv(.c) void {
    if (!abi.enter(0x0803C894)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[2] = abi.read32(0x0803C8BC);
            rt.r[0] = abi.read32(0x0803C8C0);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x9);
            rt.r[3] = rt.sext8(abi.read8(rt.r[4] +% rt.r[3]));
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[2], true);
            rt.r[6] = abi.read8(rt.r[2] +% 0x0);
            rt.r[7] = abi.read8(rt.r[2] +% 0x2);
            rt.r[0] = abi.read32(0x0803C8C4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.r[5] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x0803C8D8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x4);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0xB, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(state.init.stateCursorBracketCountQueryAbi, 0x0803C8F3)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            continue :blk 7;
        },
        5 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0803C914);
            rt.r[1] = abi.read32(rt.r[4] +% 0x4);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            continue :blk 3;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            continue :blk 7;
        },
        7 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x0803C918);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!abi.call(map.cursor_fog.drawCursorCornerBrackets, 0x0803C90D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignBriefingSaveAndScoreAbi() callconv(.c) void {
    if (!abi.enter(0x0803D248)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x0803D2AC);
            rt.r[0] = abi.read16(rt.r[4] +% 0x20);
            abi.write8(rt.r[5] +% 0x1D, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x22);
            abi.write8(rt.r[5] +% 0x1F, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x26);
            abi.write32(rt.r[5] +% 0x10, rt.r[0]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x26);
            rt.r[2] = abi.read16(rt.r[4] +% 0x28);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[4] +% 0x28);
            abi.write32(rt.r[5] +% 0x14, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(campaignFlowScoringHelperBAbi, 0x0803D277)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.write16(rt.r[4] +% 0x28, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(campaignSaveCommitViaR2Abi, 0x0803D281)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2C);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[2], 0xE0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateResetFieldAndPaletteSyncAbi, 0x0803D2A5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignBriefingStepTransitionAAbi() callconv(.c) void {
    if (!abi.enter(0x0803D398)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x0803D3C0);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[3] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(ui.screens.uiDispatchPanelInitB478Abi, 0x0803D3BD)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            continue :blk 8;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[5] +% 0x20);
            abi.setRegNz(&rt.r[4], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[5] +% 0x20, @truncate(rt.r[0]));
            continue :blk 10;
        },
        12 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[5] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[5] +% 0x20, @truncate(rt.r[0]));
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn campaignBriefingStepTransitionBAbi() callconv(.c) void {
    if (!abi.enter(0x0803D47C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0803D4AC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(proc.procWakeByScriptDefAbi, 0x0803D4BB)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x5A, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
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
            abi.fetches(4);
            if (!abi.call(ui.screens.uiSpawnProc3D44CAbi, 0x0803D4A1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803D4B0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0803D4A9)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn campaignAnimatorCoordOffsetSetAbi() callconv(.c) void {
    if (!abi.enter(0x0803D628)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x0803D67C);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(proc.procAnimOffsetAddAbi, 0x0803D635)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 13);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            if (!abi.call(sprite_anim.animSetField40Abi, 0x0803D649)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!abi.call(proc.procAnimPosXSetAbi, 0x0803D651)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x10, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordXAbi, 0x0803D66B)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordYAbi, 0x0803D675)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn campaignWorldSceneStepCAbi() callconv(.c) void {
    if (!abi.enter(0x0803DCBC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(sprite_anim.spritePoolTickCallbacksAbi, 0x0803DCC5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            if (!abi.call(sprite_anim.spritePoolGetBasePtrAbi, 0x0803DCCD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state.init.stateReadPoolSlotByteAbi, 0x0803DCD5)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(campaignSelectWarRoomMode1Abi, 0x0803DCF3)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.spritePoolFindByNameAbi, 0x0803DCE1)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(state.init.stateSpawnCutsceneFlagProcAbi, 0x0803DCED)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn campaignWorldSceneHelperWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0803DD24)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.r[0] = abi.read32(0x0803DD6C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[5] = abi.read32(0x0803DD70);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x38, true);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x0803DD74);
            rt.r[0] = abi.read32(0x0803DD78);
            rt.r[12] = rt.r[0];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x39, true);
            rt.cpuSub(&rt.r[7], rt.r[4], 0x5, true);
            abi.setRegNz(&rt.r[6], 0x2);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(ui.screens.uiOpenWindowMode3Abi, 0x0803DD8F)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuSub(&rt.r[1], rt.r[2], 0x1, true);
            rt.r[1] +%= rt.r[12];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(4);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[2]));
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn campaignSelectCallbackInvokeR0Abi() callconv(.c) void {
    if (!abi.enter(0x0803E074)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = abi.read32(0x0803E0C0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0803E0C4);
            abi.setRegNz(&rt.r[0], 0x7F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            if (!abi.call(math.callViaR0, 0x0803E0A3)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn campaignSaveSyncStepAAbi() callconv(.c) void {
    if (!abi.enter(0x0803E244)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(campaignSaveSyncStepDAbi, 0x0803E251)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0803E274);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0xC);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = rt.r[13];
            if (!abi.call(campaignSaveCallbackInvokeR0Abi, 0x0803E269)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 2;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn campaignSaveSyncStepBAbi() callconv(.c) void {
    if (!abi.enter(0x0803E280)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(campaignSaveSyncStepDAbi, 0x0803E28B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(14);
            rt.r[3] = abi.read32(0x0803E2C4);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0xC);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            rt.r[4] = abi.read32(0x0803E2C8);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(campaignSaveCallbackInvokeR0Abi, 0x0803E2A3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(campaignSaveSyncStepAAbi, 0x0803E2B1)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(campaignSaveSyncStepBAbi, 0x0803E2BD)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn campaignSaveSyncStepCAbi() callconv(.c) void {
    if (!abi.enter(0x0803E2F0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[1] = abi.read32(0x0803E300);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[4] = abi.read32(0x0803E330);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(campaignSaveCallbackInvokeR0Abi, 0x0803E30F)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(campaignSaveSyncStepAAbi, 0x0803E31D)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(campaignSaveSyncStepCAbi, 0x0803E327)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn campaignSaveSyncStepDAbi() callconv(.c) void {
    if (!abi.enter(0x0803E334)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x0803E35C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x7F);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[4]);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 3;
        },
        6 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn campaignSubmenuCompletionCheckAbi() callconv(.c) void {
    if (!abi.enter(0x0803E4A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x0803E504);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x0803E508);
            abi.setRegNz(&rt.r[3], 0x1);
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.r[3] = abi.read32(0x0803E508);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 6;
        },
        4 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[2] = abi.read32(0x0803E50C);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x10, true);
            rt.r[4] = abi.read32(0x0803E510);
            abi.setRegNz(&rt.r[3], 0xFA);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            continue :blk 7;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 4;
        },
        7 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            abi.write32(rt.r[2] +% 0x28, rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockBitSyncVariantAAbi() callconv(.c) void {
    if (!abi.enter(0x0803E990)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(save_flags.campaignUnlockBitTestPlus0Abi, 0x0803E99B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(campaignTileInfoBitTestPlus3Abi, 0x0803E9AB)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockBitSyncVariantBAbi() callconv(.c) void {
    if (!abi.enter(0x0803E9C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x7);
            if (!abi.call(save_flags.campaignUnlockBitTestPlus0Abi, 0x0803E9CB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(campaignTileInfoBitTestPlus3Abi, 0x0803E9DB)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockBitSyncVariantCAbi() callconv(.c) void {
    if (!abi.enter(0x0803E9F0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(save_flags.campaignUnlockBitTestPlus0Abi, 0x0803E9FB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(campaignTileInfoBitTestPlus3Abi, 0x0803EA0B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockBitSyncVariantDAbi() callconv(.c) void {
    if (!abi.enter(0x0803EA20)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(save_flags.campaignUnlockBitTestPlus0Abi, 0x0803EA2B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(campaignTileInfoBitTestPlus3Abi, 0x0803EA3B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockResolveMapAAbi() callconv(.c) void {
    if (!abi.enter(0x0803EA94)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EA9B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xB);
            if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EAAD)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803EAC0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockResolveMapBAbi() callconv(.c) void {
    if (!abi.enter(0x0803EACC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EAD3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(save_flags.campaignUnlockBitTestPlus21Abi, 0x0803EAE5)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803EAF8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockResolveMapDAbi() callconv(.c) void {
    if (!abi.enter(0x0803EB30)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EB37)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(save_flags.campaignUnlockBitTestPlus21Abi, 0x0803EB49)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803EB5C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockResolveMapEAbi() callconv(.c) void {
    if (!abi.enter(0x0803EB68)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EB6F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            if (!abi.call(save_flags.campaignUnlockBitTestPlus21Abi, 0x0803EB81)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803EB94);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockResolveMapFAbi() callconv(.c) void {
    if (!abi.enter(0x0803EBA0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EBA7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(save_flags.campaignUnlockBitTestPlus21Abi, 0x0803EBB9)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803EBCC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn campaignUnlockResolveMapGAbi() callconv(.c) void {
    if (!abi.enter(0x0803EBD8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EBDF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EBF1)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x6);
            if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EBFD)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x7);
            if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EC09)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x8);
            if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EC15)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x9);
            if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EC21)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn campaignSaveDataVerifyViaR1Abi() callconv(.c) void {
    if (!abi.enter(0x0803EDE0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[2] = abi.read32(0x0803EE18);
            rt.r[1] = abi.read32(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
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
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x4, true);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(math.callViaR1, 0x0803EE09)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x18, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x18, true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn campaignSaveCommitViaR2Abi() callconv(.c) void {
    if (!abi.enter(0x0803EE5C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x0803EEB4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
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
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x4, true);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x10, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0803EEB8);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(math.callViaR2, 0x0803EE97)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn campaignMapOverviewDrawAAbi() callconv(.c) void {
    if (!abi.enter(0x0803F158)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.r[5] = abi.read32(0x0803F1BC);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(state.init.stateSaveSlotReadPayloadCoreAbi, 0x0803F173)) return;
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
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x0803F17F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(state.loop.setTileInfoProcPtr, 0x0803F185)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(campaignSaveRecordSlotQueryAbi, 0x0803F18B)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x0803F1C0);
            rt.r[8] = rt.r[0];
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(0x0803F1C4);
            rt.r[4] = abi.read16(rt.r[6] +% 0x0);
            rt.r[0] = abi.read32(0x0803F1C8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 28);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 30);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x5);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(map.overlay.mapDrawLayerEntrySecondaryAbi, 0x0803F1B3)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn campaignMapOverviewDrawBAbi() callconv(.c) void {
    if (!abi.enter(0x0803F1DC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            rt.r[5] = abi.read32(0x0803F230);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(state.init.stateSaveSlotReadPayloadCoreAbi, 0x0803F1F7)) return;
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
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x0803F203)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(state.loop.setTileInfoProcPtr, 0x0803F209)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(campaignSaveRecordSlotQueryAbi, 0x0803F20F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x0803F234);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 28);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 30);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x5);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            if (!abi.call(map.overlay.mapDrawLayerEntrySecondaryAbi, 0x0803F22D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn campaignWarRoomSetupAndDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x0803F360)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[4] = abi.read32(0x0803F3A0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(campaignWarRoomEvalPassAAbi, 0x0803F375)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803F3A4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x5, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[2], 0xE5);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(state.init.stateSaveFlashEraseAndSyncAbi, 0x0803F397)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x0803F381)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(campaignMissionEntryWrapAbi, 0x0803F39B)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0803F3A8);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[2], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn campaignScoringRankBadgeGetAbi() callconv(.c) void {
    if (!abi.enter(0x0803FD1C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[2], 0, rt.r[1], true);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            continue :blk 5;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 4;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[4], true);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 10;
        },
        15 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            continue :blk 5;
        },
        16 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            continue :blk 5;
        },
        17 => {
            abi.fetches(3);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn campaignObjBranchTailAAbi() callconv(.c) void { legacy_clusters.bxRegLegacy(0x0803FCF6, 0); }

pub fn campaignObjBranchTailBAbi() callconv(.c) void { legacy_clusters.bxRegLegacy(0x0803FD02, 0); }

pub fn campaignObjBranchTailCAbi() callconv(.c) void { legacy_clusters.bxRegLegacy(0x0803FD1A, 0); }

pub fn campaignUnlockBitSyncTailEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0803E9EE)) return;
    abi.fetches(3);
    rt.updateNz(rt.r[0]);
    campaignUnlockBitSyncVariantCAbi();
}

