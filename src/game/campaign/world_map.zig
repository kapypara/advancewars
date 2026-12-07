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

const briefings = @import("briefings.zig");
const scoring = @import("scoring.zig");


pub fn setCampaignModeAndUnlock(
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

/// Set campaign mode `0` (`[0x0803DE50]`) and select active mission map from `[0x0803DE54] + 4` (`0x0803DE28`).
pub fn campaignSelectMissionMode0Abi() callconv(.c) void {
    if (!abi.enter(0x0803DE28)) return;
    setCampaignModeAndUnlock(0, 0x0803DE50, 0x0803DE54, 0x0803DE58, true, 0x0803DE5C, 0x0803DE35, 0x0803DE4B);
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
    if (!abi.call(scoring.campaignScoringApplyRankAndUnitsAbi, 0x0803F7CB)) return;
    abi.fetches(4);
    if (!abi.call(campaignMissionResultFinalizeMapAbi, 0x0803F7CF)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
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

/// Initialize world/campaign screen background layer descriptors (`0x080381C4`).
pub fn campaignWorldBgLayersInitAbi() callconv(.c) void {
    if (!abi.enter(0x080381C4)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(ui.dialogs.uiDlgBgTileSetup6Abi, 0x080381CB)) return;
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

/// Initialize campaign unlock/portrait screen with fade-in (`0x0803C758`).
pub fn campaignUnlockPortraitScreenFadeAbi() callconv(.c) void {
    if (!abi.enter(0x0803C758)) return;
    briefings.initCampaignCardDisplay(.{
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

    if (!briefings.uploadDmaBatch0800(&.{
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

pub fn campaignSaveFlagClearBitAbi() callconv(.c) void {
    if (!abi.enter(0x0803F008)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    abi.popReturnTo(1);
}

pub fn campaignFlowScoringHelperAAbi() callconv(.c) void {
    if (!abi.enter(0x0803A00C)) return;
    const v0: u8 = @truncate(rt.r[0]);
    const v1: u16 = @truncate(rt.r[1]);
    const v2: u16 = @truncate(rt.r[2]);
    const base = abi.read32(0x0803A098);
    const mask = abi.read32(0x0803A09C);
    if (v0 == 0) {
        abi.write32(base +% 0x24, abi.read32(base +% 0x24) & mask);
    }
    var idx: u8 = 0;
    while (idx <= 0x20) : (idx +%= 1) {
        const entry = base +% @as(u32, idx) *% 4;
        if (((abi.read32(entry +% 0x24) >> 8) & 0xFFF) == 0) {
            abi.write8(entry +% 0x24, v0);
            const bits = (@as(u32, v1) & abi.read32(0x0803A0A0)) << 8;
            abi.write32(entry +% 0x24, (abi.read32(entry +% 0x24) & mask) | bits);
            abi.write16(entry +% 0x26, @truncate((abi.read16(entry +% 0x26) & 0xF) | (@as(u32, v2) << 4)));
            const next_entry = base +% @as(u32, idx +% 1) *% 4;
            abi.write8(next_entry +% 0x24, 0);
            abi.write32(next_entry +% 0x24, abi.read32(next_entry +% 0x24) & mask);
            break;
        }
    }
    abi.retLr();
}

pub fn campaignFlowBonusMapUnlockStepAbi() callconv(.c) void {
    if (!abi.enter(0x0803A140)) return;
    const saved_lr = rt.r[14];
    var bonus_unlocked: u32 = 0;
    if (!abi.call(campaignFlowCheckArmyAliveAbi, 0x0803A14F)) return;
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        if (!abi.call(state.init.stateWinOverlayFlagSetDAbi, 0x0803A1F1)) return;
    } else {
        const p4 = abi.read32(0x0803A1D0);
        const p5 = abi.read32(0x0803A1D4);
        const p6 = abi.read32(0x0803A1D8);
        const s5 = abi.read32(p5);
        rt.r[0] = abi.read8(p4 +% 0x2) -% 0x82;
        rt.r[1] = abi.read8(s5 +% 0x85);
        rt.r[2] = abi.read8(s5 +% 0x96);
        rt.r[3] = abi.read8(p6 +% 0x21);
        if (!abi.call(sprite_anim.spritePoolAllocWithCallbackAbi, 0x0803A175)) return;
        const map_id: u8 = @truncate(abi.read8(p4 +% 0x2) +% 0x7E);
        rt.r[0] = map_id;
        rt.r[1] = abi.read16(abi.read32(0x0803A1DC));
        rt.r[2] = abi.read16(abi.read32(p5) +% 0x9A);
        if (!abi.call(campaignFlowScoringHelperAAbi, 0x0803A18B)) return;
        if (!abi.call(state.init.stateInvokeCallbackR0Abi, 0x0803A18F)) return;
        abi.write8(p6 +% 0x20, map_id);
        rt.r[0] = map_id;
        if (!abi.call(campaignFlowScoringHelperBAbi, 0x0803A19F)) return;
        if (map_id == 0x22) {
            if (!abi.call(battle.damage.unlockCampaignClearedBonusMaps, 0x0803A1A9)) return;
            bonus_unlocked = 1;
            if (!abi.call(campaignFlowScoringDivAbi, 0x0803A1B1)) return;
            const score = rt.r[0];
            const slot_idx = abi.read8(p6 +% 0x21);
            const slot_addr = p6 +% 0xAC +% @as(u32, slot_idx) *% 2;
            if (score >= abi.read16(slot_addr)) {
                abi.write16(slot_addr, @truncate(score));
            }
            if (slot_idx != 0) {
                abi.write8(p6 +% 0x1D, 4);
            } else if (abi.read8(p6 +% 0x1D) <= 2) {
                abi.write8(p6 +% 0x1D, 3);
            }
        }
    }
    if (!abi.call(turn.missions.initBattleUiModeAndSettings, 0x0803A1F5)) return;
    if (bonus_unlocked != 0) {
        if (!abi.call(ui.screens.uiSpawnProc3DB38Abi, 0x0803A1FF)) return;
    } else {
        rt.r[0] = abi.read8(abi.read32(0x0803A21C) +% 0x1);
        if (!abi.call(sprite_anim.spritePoolTickCallbacksAbi, 0x0803A209)) return;
        rt.r[0] = @bitCast(@as(i32, @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))))));
        rt.r[1] = abi.read32(0x0803A220);
        if (!abi.call(campaignSaveAudioCueAndProcAbi, 0x0803A213)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignFlowBlendAndSpawnAnimAbi() callconv(.c) void {
    if (!abi.enter(0x0803A38C)) return;
    const saved_lr = rt.r[14];
    rt.r[13] -%= 0x8;
    const anim_base = abi.read32(0x0803A428);
    rt.r[0] = anim_base;
    rt.r[1] = 0x800;
    rt.r[2] = 0x174;
    if (!abi.call(proc.fadeTargetModeSetAbi, 0x0803A3AB)) return;
    const tbl = abi.read32(0x0803A42C);
    if (abi.read32(tbl) != 0) {
        var idx: u8 = 0;
        while (true) {
            const stride = @as(u32, idx) *% 28;
            const flag = abi.read8(tbl +% 4 +% abi.read8(abi.read32(0x0803A430) +% 9) +% stride);
            const is_zero: u32 = if (flag == 0) 1 else 0;
            const y_pos: u32 = (@as(u32, idx) << 1) +% 2;
            abi.write32(rt.r[13], 0x8000);
            abi.write32(rt.r[13] +% 4, is_zero);
            rt.r[0] = 8;
            rt.r[1] = y_pos;
            rt.r[2] = anim_base;
            rt.r[3] = abi.read32(tbl +% stride);
            if (!sprite_anim.spawnSpriteAnimCall(0x0803A3FF)) return;
            rt.r[0] = idx;
            if (!abi.call(campaignFlowRouteStepBAbi, 0x0803A405)) return;
            const step_res = rt.r[0];
            const ex_tbl = abi.read32(abi.read32(0x0803A434) +% stride);
            abi.write32(rt.r[13], 0x8000);
            abi.write32(rt.r[13] +% 4, is_zero);
            if (ex_tbl != 0) {
                rt.r[0] = 0x10;
                rt.r[1] = y_pos;
                rt.r[2] = anim_base;
                rt.r[3] = abi.read32(ex_tbl +% step_res *% 4);
                if (!sprite_anim.spawnSpriteAnimCall(0x0803A427)) return;
            } else {
                rt.r[0] = 0x14;
                rt.r[1] = y_pos;
                rt.r[2] = anim_base;
                rt.r[3] = step_res;
                if (!sprite_anim.spawnSpriteAnimExCall(0x0803A44B)) return;
            }
            idx +%= 1;
            if (abi.read32(abi.read32(0x0803A47C) +% @as(u32, idx) *% 28) == 0) break;
        }
    }
    rt.r[0] = 0;
    if (!abi.call(proc.bgControlShadowSetAbi, 0x0803A46D)) return;
    rt.r[13] +%= 0x8;
    rt.recompReturn(saved_lr);
}

fn routeStepCost(
    x: i32,
    y: i32,
    actor_lit: u32,
    unit_idx_lit: u32,
    unit_tbl_lit: u32,
    cost_tbl_lit: u32,
    grid_lit: u32,
    row_off_lit: u32,
    tile_off_lit: u32,
    weather_lit: u32,
    terrain_tbl_lit: u32,
) u8 {
    const actor = abi.read32(actor_lit);
    var col_off = @as(u32, abi.read8(actor +% 0x2C)) << 2;
    const unit_idx = abi.read8(abi.read32(unit_idx_lit)) >> 6;
    const unit_base = abi.read32(abi.read32(unit_tbl_lit)) +% @as(u32, unit_idx) *% 0x68;
    col_off +%= @as(u32, abi.read8(unit_base +% 0x68 +% 0x1E)) << 7;
    const row_stride_off: u32 = if (abi.read8(actor +% 8) == 0)
        0x124
    else
        @as(u32, abi.read8(unit_base +% 0x68 +% 0x1D)) *% 0x124;
    const cost_ptr = abi.read32(abi.read32(cost_tbl_lit) +% col_off +% row_stride_off);
    const grid_base = abi.read32(abi.read32(grid_lit));
    const y_off: u32 = @bitCast(y * 2);
    const row_off = abi.read16(grid_base +% abi.read32(row_off_lit) +% y_off);
    const tile_idx = row_off +% @as(u32, @bitCast(x));
    const tile_id = abi.read8(grid_base +% abi.read32(tile_off_lit) +% tile_idx) & 0x1F;
    const weather = abi.read8(abi.read32(abi.read32(weather_lit)));
    const terrain_cat = abi.read8(abi.read32(terrain_tbl_lit) +% @as(u32, weather) *% 112 +% 0x60);
    return abi.read8(cost_ptr +% tile_id +% @as(u32, terrain_cat) *% 20);
}

pub fn campaignFlowRouteBoundsCheckAbi() callconv(.c) void {
    if (!abi.enter(0x0803A6C8)) return;
    const limit: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))));
    const ptr_addr = abi.read32(0x0803A770);
    const route = abi.read32(ptr_addr);
    const cur_len: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(route +% 0x42)))));
    if (cur_len >= limit) {
        var idx: i32 = limit - 1;
        abi.write8(route +% 0x42, @truncate(@as(u32, @bitCast(idx))));
        const route2 = abi.read32(ptr_addr);
        const new_len: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(route2 +% 0x42)))));
        abi.write8(route2 +% 0x36 +% @as(u32, @bitCast(new_len)), abi.read8(route2 +% 0x41));
        if (idx >= 1) {
            while (true) {
                const r_cur = abi.read32(ptr_addr);
                const u_idx: u32 = @bitCast(idx);
                const prev = abi.read8(r_cur +% 0x36 +% (u_idx -% 1));
                const x: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(r_cur +% 0x20 +% u_idx)))));
                const y: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(r_cur +% 0x2B +% u_idx)))));
                const cost = routeStepCost(x, y, 0x0803A774, 0x0803A780, 0x0803A784, 0x0803A818, 0x0803A81C, 0x0803A820, 0x0803A824, 0x0803A778, 0x0803A77C);
                abi.write8(r_cur +% 0x36 +% u_idx, prev -% cost);
                idx = @as(i8, @bitCast(@as(u8, @truncate(@as(u32, @bitCast(idx)) +% 1))));
                const max_len: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(r_cur +% 0x42)))));
                if (idx > max_len) break;
            }
        }
    }
    abi.retLr();
}

pub fn campaignFlowRouteStepEvalAbi() callconv(.c) void {
    if (!abi.enter(0x0803A828)) return;
    const x: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))));
    const y: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[1]))));
    const route = abi.read32(abi.read32(0x0803A8BC));
    const new_len: u8 = abi.read8(route +% 0x42) +% 1;
    abi.write8(route +% 0x42, new_len);
    const idx: u32 = @bitCast(@as(i32, @as(i8, @bitCast(new_len))));
    abi.write8(route +% 0x20 +% idx, @truncate(@as(u32, @bitCast(x))));
    abi.write8(route +% 0x2B +% idx, @truncate(@as(u32, @bitCast(y))));
    const prev = abi.read8(route +% 0x36 +% (idx -% 1));
    const cost = routeStepCost(x, y, 0x0803A8C4, 0x0803A8C8, 0x0803A8CC, 0x0803A8C0, 0x0803A934, 0x0803A938, 0x0803A93C, 0x0803A944, 0x0803A940);
    abi.write8(route +% 0x36 +% idx, prev -% cost);
    abi.retLr();
}

pub fn campaignFlowRouteDispatchEvalAbi() callconv(.c) void {
    if (!abi.enter(0x0803A9B8)) return;
    const saved_lr = rt.r[14];
    var idx: u8 = 0;
    while (true) {
        const si: i32 = @as(i8, @bitCast(idx));
        idx +%= 1;
        const cmd = abi.read8(abi.read32(0x0803A9E4) +% @as(u32, @bitCast(si))) +% 1;
        if (cmd > 0xA) continue;
        const target = abi.read32(abi.read32(0x0803A9E8) +% @as(u32, cmd) *% 4);
        var dx: i8 = 0;
        var dy: i8 = 0;
        var use_dy_ret = false;
        switch (target & ~@as(u32, 1)) {
            0x0803AAB0 => break,
            0x0803A9BC => continue,
            0x0803AA18 => dx = -1,
            0x0803AA34 => dx = 1,
            0x0803AA60 => {
                dy = -1;
                use_dy_ret = true;
            },
            0x0803AA84 => {
                dy = 1;
                use_dy_ret = true;
            },
            else => {
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
        const route = abi.read32(abi.read32(0x0803AA30));
        const last_idx: u32 = @bitCast(@as(i32, @as(i8, @bitCast(@as(u8, @truncate(abi.read8(route +% 0x42)))))));
        const nx: i8 = @bitCast(@as(u8, @truncate(abi.read8(route +% 0x20 +% last_idx) +% @as(u8, @bitCast(dx)))));
        const ny: i8 = @bitCast(@as(u8, @truncate(abi.read8(route +% 0x2B +% last_idx) +% @as(u8, @bitCast(dy)))));
        rt.r[0] = @bitCast(@as(i32, nx));
        rt.r[1] = @bitCast(@as(i32, ny));
        if (use_dy_ret) {
            if (!abi.call(campaignFlowRouteStepEvalAbi, 0x0803AAAB)) return;
        } else {
            if (!abi.call(campaignFlowRouteStepEvalAbi, 0x0803AA5B)) return;
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignSaveCallbackInvokeR0Abi() callconv(.c) void {
    if (!abi.enter(0x0803E170)) return;
    const saved_lr = rt.r[14];
    const table = rt.r[0];
    const out_buf = rt.r[1];
    var out_len: u8 = 0;
    var idx: u8 = 0;
    while (abi.read8(table +% @as(u32, idx) *% 0x14) != 0xFF) : (idx +%= 1) {
        const entry = table +% @as(u32, idx) *% 0x14;
        rt.r[0] = abi.read32(entry +% 0x4);
        if (!abi.call(math.callViaR0, 0x0803E193)) return;
        const res: u8 = @truncate(rt.r[0]);
        if (res == 1) {
            abi.write8(out_buf +% out_len, abi.read8(entry));
            out_len +%= 1;
        } else if (res == 2) {
            abi.write8(out_buf +% out_len, 0x80 | abi.read8(entry));
            out_len +%= 1;
        }
    }
    if (out_len >= 1 and out_len <= 4) {
        var i: u8 = 0;
        while (i < out_len) : (i +%= 1) {
            abi.write8(out_buf +% out_len +% i, abi.read8(out_buf +% i));
        }
        out_len +%= i;
    }
    abi.write8(out_buf +% out_len, 0xFF);
    rt.recompReturn(saved_lr);
}

pub fn campaignSaveTableScanHelperAbi() callconv(.c) void {
    if (!abi.enter(0x0803E820)) return;
    const dst = abi.read32(0x0803E8BC);
    const src_ptr = abi.read32(0x0803E8C0);
    const src = abi.read32(src_ptr);
    abi.write8(dst +% 0x9, abi.read8(src +% 0x2));
    abi.write16(abi.read32(0x0803E8C4) +% 0x1A, abi.read8(src +% 0x2));
    abi.write8(dst +% 0xD, abi.read8(src +% 0x0));
    abi.write8(dst +% 0x30, abi.read8(src +% 0x3));
    abi.write32(dst +% 0x28, rt.sext16(abi.read16(src +% 0x4)));
    abi.write8(dst +% 0x31, abi.read8(src +% 0x7));
    abi.write8(dst +% 0x8, abi.read8(src +% 0x1));
    var i: u8 = 0;
    while (i <= 3) : (i +%= 1) {
        const s = abi.read32(src_ptr);
        const d_idx = @as(u32, i) +% 1;
        abi.write8(dst +% 0x3D +% d_idx, abi.read8(s +% 0x20 +% i));
        abi.write8(dst +% 0x38 +% d_idx, abi.read8(s +% 0x9 +% i));
        abi.write8(dst +% 0x33 +% d_idx, abi.read8(s +% 0xD +% i));
        abi.write8(dst +% 0x42 +% d_idx, abi.read8(s +% 0x11 +% i));
    }
    const mode = abi.read8(abi.read32(src_ptr) +% 0x6);
    switch (mode) {
        0 => {
            abi.write8(dst +% 0x2D, 1);
            abi.write8(dst +% 0x2C, 0);
            abi.write8(dst +% 0x2E, 0);
            abi.write8(dst +% 0x2F, 0);
        },
        2 => {
            abi.write8(dst +% 0x2D, 3);
            abi.write8(dst +% 0x2C, 2);
            abi.write8(dst +% 0x2E, 2);
            abi.write8(dst +% 0x2F, 2);
        },
        3 => {
            abi.write8(dst +% 0x2D, 3);
            abi.write8(dst +% 0x2C, 1);
            abi.write8(dst +% 0x2E, 1);
            abi.write8(dst +% 0x2F, 1);
        },
        else => {
            abi.write8(dst +% 0x2D, 0);
            abi.write8(dst +% 0x2C, 0);
            abi.write8(dst +% 0x2E, 0);
            abi.write8(dst +% 0x2F, 0);
        },
    }
    abi.retLr();
}

fn unlockBitUpdateAllFrom(start_stage: u8, start_i: u8, pop_frame: bool) void {
    const saved_lr = if (pop_frame) 0 else rt.r[14];
    var i: u8 = start_i;
    if (start_stage <= 0) {
        while (i <= 8) : (i +%= 1) {
            rt.r[0] = i;
            rt.r[1] = 1;
            if (!abi.call(save_flags.campaignUnlockBitSetPlus0Abi, 0x0803EC5D)) return;
        }
        i = 0;
    }
    if (start_stage <= 1) {
        while (i <= 0xAF) : (i +%= 1) {
            rt.r[0] = i;
            rt.r[1] = 1;
            if (!abi.call(save_flags.campaignUnlockBitSetPlus3Abi, 0x0803EC71)) return;
        }
        i = 0;
    }
    while (i <= 0xB) : (i +%= 1) {
        rt.r[0] = i;
        rt.r[1] = 1;
        if (!abi.call(save_flags.campaignUnlockBitSetPlus1AAbi, 0x0803EC85)) return;
    }
    i = 0;
    while (i <= 0x12) : (i +%= 1) {
        rt.r[0] = i;
        rt.r[1] = 0;
        if (!abi.call(campaignMissionFlagQueryPairAbi, 0x0803EC99)) return;
    }
    i = 0;
    while (i <= 6) : (i +%= 1) {
        rt.r[0] = i;
        rt.r[1] = 0;
        if (!abi.call(campaignMissionFlagReadSlotAbi, 0x0803ECAD)) return;
    }
    const base = abi.read32(0x0803ED0C);
    i = 0;
    while (true) : (i +%= 1) {
        const off = @as(u32, i) *% 0x18;
        if (abi.read32(base +% 4 +% off) == 0xFFFFFFFF) break;
        rt.r[0] = abi.read32(base +% 0x10 +% off);
        rt.r[1] = 0;
        rt.r[2] = abi.read32(base +% 0xC +% off);
        if (!abi.call(math.callViaR2, 0x0803ECE5)) return;
    }
    rt.r[0] = 5;
    rt.r[1] = 1;
    if (!abi.call(save_flags.campaignUnlockBitSetPlus0Abi, 0x0803ED05)) return;
    if (pop_frame) {
        abi.popRegsSeq(&.{ 4, 5, 6 });
        abi.popRegsSeq(&.{ 0 });
        rt.r[15] = rt.r[0];
        rt.recompReturn(rt.r[0]);
    } else {
        rt.recompReturn(saved_lr);
    }
}

pub fn campaignUnlockBitUpdateAllAAbi() callconv(.c) void {
    if (!abi.enter(0x0803EC50)) return;
    unlockBitUpdateAllFrom(0, 0, false);
}

pub fn campaignUnlockBitUpdateAllBAbi() callconv(.c) void {
    if (!abi.enter(0x0803EC5C)) return;
    unlockBitUpdateAllFrom(0, @truncate(rt.r[4] +% 1), true);
}

pub fn campaignUnlockBitUpdateAllCAbi() callconv(.c) void {
    if (!abi.enter(0x0803EC70)) return;
    unlockBitUpdateAllFrom(1, @truncate(rt.r[4] +% 1), true);
}

pub fn campaignSaveDataTransformViaR1Abi() callconv(.c) void {
    if (!abi.enter(0x0803ED44)) return;
    const saved_lr = rt.r[14];
    const out_buf = rt.r[0];
    const slot_arr = abi.read32(0x0803EDDC);
    for (0..16) |k| {
        const p = slot_arr +% @as(u32, @intCast(k)) *% 8;
        abi.write32(p, 0);
        abi.write8(p +% 4, 0);
    }
    const tbl = abi.read32(0x0803EDD8);
    var out_cnt: u32 = 0;
    var entry_idx: u32 = 0;
    var off: u32 = 0;
    while (abi.read32(tbl +% 4 +% off) != 0xFFFFFFFF) : ({
        off +%= 0x18;
        entry_idx +%= 1;
    }) {
        rt.r[0] = abi.read32(tbl +% 0x10 +% off);
        rt.r[1] = abi.read32(tbl +% 0x8 +% off);
        if (!abi.call(math.callViaR1, 0x0803ED8F)) return;
        if (rt.r[0] == 1) {
            rt.r[0] = abi.read32(tbl +% 0x8 +% off);
            if (!abi.call(campaignSaveDataTransformCoreAbi, 0x0803ED99)) return;
            if (@as(u8, @truncate(rt.r[0])) != 0) {
                abi.write8(out_buf +% out_cnt, @truncate(entry_idx));
                out_cnt +%= 1;
            }
        }
        if (@as(i32, @bitCast(out_cnt)) > 0x1F) break;
    }
    abi.write8(out_buf +% out_cnt, 0xFF);
    rt.recompReturn(saved_lr);
}

pub fn campaignMissionResultRecordAbi() callconv(.c) void {
    if (!abi.enter(0x0803F6D8)) return;
    const saved_lr = rt.r[14];
    const src = rt.r[1];
    rt.r[1] = src +% abi.read32(0x0803F79C);
    if (!abi.call(campaignMapWorkspaceResetAbi, 0x0803F6ED)) return;
    const map_ptr_addr = abi.read32(0x0803F7A0);
    abi.write8(abi.read32(map_ptr_addr) +% abi.read32(0x0803F7A8), abi.read8(src +% abi.read32(0x0803F7A4)));
    const d3 = abi.read32(0x0803F7AC);
    const s3 = src +% abi.read32(0x0803F7B0);
    for (0..5) |i| {
        abi.write8(d3 +% @as(u32, @intCast(i)), abi.read8(s3 +% @as(u32, @intCast(i))));
    }
    const m2 = abi.read32(map_ptr_addr);
    abi.write16(m2 +% 0, @truncate(abi.read16(src +% 0)));
    abi.write16(m2 +% 2, @truncate(abi.read16(src +% 2)));
    if (!abi.call(map.terrain.buildMapRowOffsetTable, 0x0803F727)) return;
    const row_off_lit = abi.read32(0x0803F7B4);
    const tile_off_lit = abi.read32(0x0803F7B8);
    var src_idx: u16 = 0;
    var y: u16 = 0;
    while (y < abi.read16(abi.read32(map_ptr_addr) +% 2)) : (y +%= 1) {
        var x: u16 = 0;
        while (x < abi.read16(abi.read32(map_ptr_addr) +% 0)) : (x +%= 1) {
            const mp = abi.read32(map_ptr_addr);
            const tile_idx = abi.read16(mp +% row_off_lit +% @as(u32, y) *% 2) +% x;
            abi.write16(mp +% tile_off_lit +% tile_idx *% 2, @truncate(abi.read16(src +% 4 +% @as(u32, src_idx) *% 2)));
            src_idx +%= 1;
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignMissionResultFinalizeMapAbi() callconv(.c) void {
    if (!abi.enter(0x0803F7D4)) return;
    const saved_lr = rt.r[14];
    const map_ptr_addr = abi.read32(0x0803F868);
    const terrain_src_ptr = abi.read32(0x0803F86C);
    const row_off_lit = abi.read32(0x0803F870);
    const dst_off_lit = abi.read32(0x0803F874);
    const src_off_lit = abi.read32(0x0803F878);
    var y: u16 = 0;
    while (y < abi.read16(abi.read32(map_ptr_addr) +% 2)) : (y +%= 1) {
        var x: u16 = 0;
        while (x < abi.read16(abi.read32(map_ptr_addr) +% 0)) : (x +%= 1) {
            const mp = abi.read32(map_ptr_addr);
            const tile_idx = abi.read16(mp +% row_off_lit +% @as(u32, y) *% 2) +% x;
            const terrain_id = abi.read16(mp +% src_off_lit +% tile_idx *% 2);
            const terrain_byte = abi.read8(terrain_id +% abi.read32(terrain_src_ptr));
            abi.write8(mp +% dst_off_lit +% tile_idx, terrain_byte);
        }
    }
    if (!abi.call(map.terrain.rebuildMapPropertyLists, 0x0803F853)) return;
    if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0803F857)) return;
    rt.recompReturn(saved_lr);
}

pub fn campaignMissionEntryLoadAndResetAbi() callconv(.c) void {
    if (!abi.enter(0x0803F898)) return;
    const saved_lr = rt.r[14];
    const slot_idx: u8 = @truncate(rt.r[0]);
    const buf = abi.read32(0x0803F8C4);
    if (slot_idx <= 3) {
        const save_slot: u8 = slot_idx +% 5;
        rt.r[0] = save_slot;
        if (!abi.call(state.init.stateSaveSlotReadPayloadCoreAbi, 0x0803F8B1)) return;
        if (rt.r[0] == 0) {
            rt.r[0] = save_slot;
            rt.r[1] = buf;
            if (!abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x0803F8D5)) return;
            const entry_off = @as(u32, slot_idx) << 5;
            const tbl = abi.read32(0x0803F924);
            rt.r[0] = entry_off +% tbl;
            rt.r[1] = buf +% abi.read32(0x0803F928);
            if (!abi.call(campaignMapWorkspaceResetAbi, 0x0803F8E3)) return;
            const base1 = (tbl -% 4) +% entry_off;
            const off2 = abi.read32(0x0803F92C);
            abi.write8(base1 +% 0x15, abi.read8(buf +% off2));
            abi.write8(base1 +% 0x1B, abi.read8(buf +% off2 +% 6));
            abi.write8(base1 +% 0x1C, abi.read8(buf +% off2 +% 7));
            const src3 = buf +% abi.read32(0x0803F930);
            const dst3 = entry_off +% (tbl +% 0x12);
            for (0..5) |k| {
                abi.write8(dst3 +% @as(u32, @intCast(k)), abi.read8(src3 +% @as(u32, @intCast(k))));
            }
            rt.r[0] = 1;
            rt.recompReturn(saved_lr);
            return;
        }
    }
    abi.write8(abi.read32(0x0803F8C8) +% (@as(u32, slot_idx) << 5) +% 0x15, 0xFF);
    rt.r[0] = 0;
    rt.recompReturn(saved_lr);
}

pub fn campaignFlowPathPreviewStepAbi() callconv(.c) void {
    if (!abi.enter(0x0803A4DC)) return;
    const saved_lr = rt.r[14];
    const ctx = rt.r[0];
    var dirty: u32 = 0;
    const keys_ptr = abi.read32(0x0803A4F8);
    const keys = abi.read32(keys_ptr);
    const btn_held = abi.read16(keys +% 4);
    if ((btn_held & 9) != 0) {
        abi.write32(ctx +% 8, 0);
        rt.recompReturn(saved_lr);
        return;
    }
    if ((btn_held & 2) != 0) {
        abi.write16(abi.read32(0x0803A510), 1);
        abi.write32(ctx +% 8, 0);
        rt.recompReturn(saved_lr);
        return;
    }
    const btn_rep = abi.read16(keys +% 2);
    if ((btn_rep & 0x40) != 0) {
        const cur: i16 = @bitCast(@as(u16, @truncate(abi.read16(ctx +% 0x1E))));
        if (cur != 0) {
            abi.write16(ctx +% 0x1E, @truncate(@as(u16, @bitCast(cur -% 1))));
        } else if ((btn_held & 0x40) != 0) {
            abi.write16(ctx +% 0x1E, @truncate(abi.read16(ctx +% 0x20)));
            dirty = 1;
        }
    }
    const keys2 = abi.read32(keys_ptr);
    const btn_rep2 = abi.read16(keys2 +% 2);
    if ((btn_rep2 & 0x80) != 0) {
        const cur2 = abi.read16(ctx +% 0x1E);
        if (cur2 != abi.read16(ctx +% 0x20)) {
            abi.write16(ctx +% 0x1E, @truncate(cur2 +% 1));
        } else if ((abi.read16(keys2 +% 4) & 0x80) != 0) {
            abi.write16(ctx +% 0x1E, 0);
            dirty = 1;
        }
    }
    const btn_rep3 = abi.read16(abi.read32(abi.read32(0x0803A614)) +% 2);
    if ((btn_rep3 & 0x10) != 0) {
        rt.r[0] = abi.read8(ctx +% 0x1E);
        if (!abi.call(campaignFlowRouteStepBAbi, 0x0803A57F)) return;
        var val = rt.r[0];
        const cur_i: i32 = @as(i16, @bitCast(@as(u16, @truncate(abi.read16(ctx +% 0x1E)))));
        const tbl = abi.read32(0x0803A618);
        const stride: u32 = @bitCast(cur_i * 28);
        if (val < abi.read32(tbl +% 0x10 +% stride)) {
            val +%= abi.read32(tbl +% 0x14 +% stride);
            dirty = 1;
        }
        rt.r[0] = abi.read8(ctx +% 0x1E);
        rt.r[1] = val;
        if (!abi.call(campaignFlowRouteStepCAbi, 0x0803A5AD)) return;
    }
    const btn_rep4 = abi.read16(abi.read32(abi.read32(0x0803A614)) +% 2);
    if ((btn_rep4 & 0x20) != 0) {
        rt.r[0] = abi.read8(ctx +% 0x1E);
        if (!abi.call(campaignFlowRouteStepBAbi, 0x0803A5C1)) return;
        var val = rt.r[0];
        const cur_i: i32 = @as(i16, @bitCast(@as(u16, @truncate(abi.read16(ctx +% 0x1E)))));
        const tbl = abi.read32(0x0803A618);
        const stride: u32 = @bitCast(cur_i * 28);
        if (val > abi.read32(tbl +% 0xC +% stride)) {
            val -%= abi.read32(tbl +% 0x14 +% stride);
            dirty = 1;
        }
        rt.r[0] = abi.read8(ctx +% 0x1E);
        rt.r[1] = val;
        if (!abi.call(campaignFlowRouteStepCAbi, 0x0803A5EF)) return;
    }
    if (dirty != 0) {
        rt.r[0] = ctx;
        if (!abi.call(campaignFlowBlendAndSpawnAnimAbi, 0x0803A5F9)) return;
    }
    const sel: u32 = abi.read16(ctx +% 0x1E);
    const y_param: u32 = @bitCast(@as(i32, @bitCast((sel << 20) +% (@as(u32, 0x80) << 13))) >> 16);
    rt.r[0] = 0x40;
    rt.r[1] = y_param;
    rt.r[2] = 3;
    if (!abi.call(ui.dialogs.uiDlgBgTileSetup4Abi, 0x0803A60D)) return;
    rt.recompReturn(saved_lr);
}

fn routeDmaLookupMoveByte(unit_ptr: u32, unit_tbl_lit: u32, tbl_lit: u32, unit_arr_lit: u32, actor_lit: u32) u8 {
    const unit_type = abi.read8(unit_ptr);
    const unit_base = abi.read32(abi.read32(unit_tbl_lit));
    const unit_idx: u32 = @bitCast(@as(i32, @bitCast((unit_ptr -% unit_base) *% 0xAAAAAAAB)) >> 8);
    const unit_entry = abi.read32(abi.read32(unit_arr_lit)) +% unit_idx *% 0x68;
    var off = (@as(u32, unit_type) << 2) +% (@as(u32, abi.read8(unit_entry +% 0x68 +% 0x1E)) << 7);
    if (abi.read8(abi.read32(actor_lit) +% 8) == 0) {
        off +%= 0x124;
    } else {
        off +%= @as(u32, abi.read8(unit_entry +% 0x68 +% 0x1D)) *% 0x124;
    }
    const ptr = abi.read32(abi.read32(tbl_lit) +% 0x40 +% off);
    return abi.read8(ptr +% 7);
}

pub fn campaignFlowRouteDmaSetupAbi() callconv(.c) void {
    if (!abi.enter(0x0803AC5C)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = abi.read32(0x0803ACD8);
    rt.r[1] = 0x98 << 2;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0803AC6B)) return;
    rt.r[0] = abi.read32(0x0803ACDC);
    rt.r[1] = abi.read32(0x0803ACE0);
    rt.r[2] = 0xA0 << 4;
    if (!dma.enqueueOrCopyAbiCall(0x0803AC77)) return;
    const unit_ptr = abi.read32(abi.read32(0x0803ACE4));
    const fuel_or_mp: i32 = @intCast(abi.read8(unit_ptr +% 6) & 0x7F);
    const stat_c: i32 = @intCast(abi.read8(abi.read32(0x0803ACE8) +% @as(u32, abi.read8(unit_ptr)) *% 112 +% 0xC));
    const mod_b: i32 = @as(i8, @bitCast(routeDmaLookupMoveByte(unit_ptr, 0x0803ACF0, 0x0803ACEC, 0x0803ACF4, 0x0803ACF8)));
    if (fuel_or_mp < stat_c + mod_b) {
        abi.write8(abi.read32(abi.read32(0x0803AD2C)) +% 0x41, abi.read8(abi.read32(abi.read32(0x0803AD30)) +% 6) & 0x7F);
    } else {
        const unit_ptr2 = abi.read32(abi.read32(0x0803AD98));
        const stat_c2 = abi.read8(abi.read32(0x0803AD94) +% @as(u32, abi.read8(unit_ptr2)) *% 112 +% 0xC);
        const mod_b2 = routeDmaLookupMoveByte(unit_ptr2, 0x0803ADA0, 0x0803AD9C, 0x0803ADA4, 0x0803ADA8);
        abi.write8(abi.read32(abi.read32(0x0803AD90)) +% 0x41, stat_c2 +% mod_b2);
    }
    rt.r[0] = 0;
    if (!abi.call(campaignFlowRouteBoundsCheckAbi, 0x0803ADCD)) return;
    const unit_ptr3 = abi.read32(abi.read32(0x0803AE00));
    rt.r[0] = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(unit_ptr3 +% 2)))));
    rt.r[1] = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(unit_ptr3 +% 3)))));
    if (!abi.call(campaignFlowRouteStepEvalAbi, 0x0803ADDF)) return;
    const r = abi.read32(abi.read32(0x0803AE04));
    abi.write8(r +% 0x36, abi.read8(r +% 0x41));
    rt.r[0] = abi.read32(0x0803AE08);
    if (!abi.call(campaignFlowRouteTailBAbi, 0x0803ADF5)) return;
    if (!abi.call(campaignFlowPathReconstructAbi, 0x0803ADF9)) return;
    rt.recompReturn(saved_lr);
}

pub fn campaignFlowPathReconstructAbi() callconv(.c) void {
    if (!abi.enter(0x0803AE0C)) return;
    const saved_lr = rt.r[14];
    const grid_ptrs = abi.read32(0x0803AE78);
    const coords = abi.read32(0x0803AE7C);
    const cx = abi.read16(coords +% 0);
    const cy = abi.read16(coords +% 2);
    const cell: i32 = @as(i8, @bitCast(abi.read8(abi.read32(grid_ptrs +% cy *% 4) +% cx)));
    const route_ptr_addr = abi.read32(0x0803AE80);
    const route0 = abi.read32(route_ptr_addr);
    const rx0: i32 = @as(i8, @bitCast(abi.read8(route0 +% 0x1E)));
    const ry0: i32 = @as(i8, @bitCast(abi.read8(route0 +% 0x1F)));
    if (rx0 == @as(i32, cx) and ry0 == @as(i32, cy)) {
        rt.recompReturn(saved_lr);
        return;
    }
    rt.r[0] = cx;
    rt.r[1] = cy;
    if (!abi.call(campaignFlowRouteTailBAbi, 0x0803AE3F)) return;
    if (cell == -1) {
        rt.recompReturn(saved_lr);
        return;
    }
    rt.r[0] = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(coords +% 0)))));
    rt.r[1] = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(coords +% 2)))));
    if (!abi.call(campaignFlowRouteMaskCheckAbi, 0x0803AE59)) return;
    const found_idx: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))));
    if (found_idx != -1) {
        rt.r[0] = @bitCast(@as(i32, @as(i8, @bitCast(@as(u8, @truncate(@as(u32, @bitCast(found_idx)) +% 1))))));
        if (!abi.call(campaignFlowRouteBoundsCheckAbi, 0x0803AE71)) return;
        const r_end = abi.read32(route_ptr_addr);
        const len_idx: u32 = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(r_end +% 0x42)))));
        abi.write8(abi.read32(0x0803AE84), abi.read8(r_end +% 0x41) -% abi.read8(r_end +% 0x36 +% len_idx));
        rt.recompReturn(saved_lr);
        return;
    }
    const r_cur = abi.read32(route_ptr_addr);
    const cur_len: u32 = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(r_cur +% 0x42)))));
    const rem: i32 = @as(i8, @bitCast(abi.read8(r_cur +% 0x36 +% cur_len)));
    const step_cost: i32 = routeStepCost(@as(i32, cx), @as(i32, cy), 0x0803AEE0, 0x0803AEE4, 0x0803AEE8, 0x0803AEDC, 0x0803AF68, 0x0803AF70, 0x0803AF74, 0x0803AF7C, 0x0803AF78);
    if (rem >= step_cost) {
        const r_adj = abi.read32(abi.read32(0x0803AF80));
        const adj_len: u32 = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(r_adj +% 0x42)))));
        const last_x: i32 = @as(i8, @bitCast(abi.read8(r_adj +% 0x20 +% adj_len)));
        const last_y: i32 = @as(i8, @bitCast(abi.read8(r_adj +% 0x2B +% adj_len)));
        const c_xi: i32 = @intCast(cx);
        const c_yi: i32 = @intCast(cy);
        const adj_x = (last_x - c_xi == 1 or c_xi - last_x == 1) and last_y == c_yi;
        const adj_y = (last_x == c_xi) and (last_y - c_yi == 1 or c_yi - last_y == 1);
        if (adj_x or adj_y) {
            rt.r[0] = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(coords +% 0)))));
            rt.r[1] = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(coords +% 2)))));
            if (!abi.call(campaignFlowRouteStepEvalAbi, 0x0803AFF7)) return;
            const r_end = abi.read32(abi.read32(0x0803B01C));
            const len_idx: u32 = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(r_end +% 0x42)))));
            abi.write8(abi.read32(0x0803B018), abi.read8(r_end +% 0x41) -% abi.read8(r_end +% 0x36 +% len_idx));
            rt.recompReturn(saved_lr);
            return;
        }
    }
    const r2 = abi.read32(abi.read32(0x0803AF80));
    const l2: u32 = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(r2 +% 0x42)))));
    if (@as(i8, @bitCast(abi.read8(r2 +% 0x36 +% l2))) == 0) {
        rt.r[0] = 1;
        if (!abi.call(campaignFlowRouteBoundsCheckAbi, 0x0803B041)) return;
    }
    rt.r[0] = abi.read32(abi.read32(0x0803B074)) +% abi.read32(0x0803B078);
    if (!abi.call(pathfinding.bindReachabilityGrid, 0x0803B04D)) return;
    if (!abi.call(state.init.stateSpawnWeatherParticleSlotAbi, 0x0803B051)) return;
    const grid_ptrs2 = abi.read32(0x0803B07C);
    const coords2 = abi.read32(0x0803B080);
    const cx2 = abi.read16(coords2 +% 0);
    const cy2 = abi.read16(coords2 +% 2);
    const cell2: i32 = @as(i8, @bitCast(abi.read8(abi.read32(grid_ptrs2 +% cy2 *% 4) +% cx2)));
    if (cell2 == -1) {
        if (!abi.call(state.init.stateEnableFlag1AndRecalcPathAbi, 0x0803B071)) return;
    } else {
        rt.r[0] = cx2;
        rt.r[1] = cy2;
        rt.r[2] = abi.read32(0x0803B0B4);
        if (!abi.call(pathfinding.reconstructShortestPath, 0x0803B08F)) return;
        if (!abi.call(campaignFlowRouteDispatchEvalAbi, 0x0803B093)) return;
        if (!abi.call(flow.hasUniqueMovePathCoords, 0x0803B097)) return;
        if (@as(u8, @truncate(rt.r[0])) == 0) {
            if (!abi.call(state.init.stateEnableFlag1AndRecalcPathAbi, 0x0803B0A1)) return;
        }
    }
    rt.r[0] = abi.read32(abi.read32(0x0803B0B8)) +% abi.read32(0x0803B0BC);
    if (!abi.call(pathfinding.bindReachabilityGrid, 0x0803B0AD)) return;
    rt.recompReturn(saved_lr);
}

pub fn campaignResolveCoAndMapMetaAbi() callconv(.c) void {
    if (!abi.enter(0x0803E608)) return;
    const saved_lr = rt.r[14];
    const dst = rt.r[0];
    const src = abi.read32(0x0803E644);
    abi.write8(dst +% 0, abi.read8(src +% 0xD));
    abi.write8(dst +% 1, abi.read8(src +% 0x8));
    abi.write8(dst +% 3, abi.read8(src +% 0x30));
    abi.write16(dst +% 4, @truncate(abi.read32(src +% 0x28)));
    abi.write8(dst +% 7, abi.read8(src +% 0x31));
    abi.write8(dst +% 2, if (abi.read8(src +% 0x32) == 0) @truncate(abi.read16(abi.read32(0x0803E660) +% 0x1A)) else 1);
    const r0_base = abi.read32(0x0803E664);
    const mode6: u8 = if (abi.read8(r0_base +% 0x2D) == 1)
        0
    else switch (abi.read8(r0_base +% 0x2F)) {
        1 => 3,
        2 => 2,
        else => 1,
    };
    abi.write8(dst +% 6, mode6);
    if (!abi.call(co.coResolveFactionSelectAbi, 0x0803E685)) return;
    abi.write8(dst +% 0x17, @truncate(rt.r[0]));
    if (!abi.call(co.coLookupRosterSlotBAbi, 0x0803E68B)) return;
    abi.write32(dst +% 0x18, rt.r[0]);
    const tbl5 = abi.read32(0x0803E734);
    var i: u8 = 0;
    while (i <= 3) : (i +%= 1) {
        abi.write8(dst +% 9 +% i, abi.read8(tbl5 +% 1 +% i));
        abi.write8(dst +% 0x11 +% i, abi.read8(tbl5 +% 0xA +% 1 +% i));
    }
    if (abi.read8(dst +% 0x2C) == 1) {
        abi.write8(dst +% 2, abi.read8((tbl5 -% 0x38) +% 9));
        const unit_base = abi.read32(abi.read32(0x0803E738));
        i = 0;
        while (i <= 3) : (i +%= 1) {
            abi.write8(dst +% 0x20 +% i, abi.read8(unit_base +% @as(u32, i) *% 0x68 +% 0x68 +% 0x1D));
        }
        i = 0;
        while (i <= 3) : (i +%= 1) {
            abi.write8(dst +% 0xD +% i, abi.read8(unit_base +% @as(u32, i) *% 0x68 +% 0x68 +% 0x1A));
        }
        if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x0803E727)) return;
        abi.write8(dst +% 8, @truncate(rt.r[0]));
        abi.write8(dst +% 0x15, 0);
        abi.write8(dst +% 0x16, 0x80);
    } else {
        const co_list = abi.read32(0x0803E778);
        if (abi.read8(co_list) != 0xFF) {
            const co_key_off = abi.read32(0x0803E77C);
            var slot: u8 = 0;
            while (slot <= 3) : (slot +%= 1) {
                const key = abi.read8(co_key_off +% slot +% 1);
                var k: u8 = 0;
                while (true) {
                    if (abi.read8(co_list +% k) == key) {
                        abi.write8(dst +% 0x1C +% slot, k);
                        break;
                    }
                    k +%= 1;
                    if (abi.read8(co_list +% k) == 0xFF) break;
                }
            }
        }
        const tbl10 = tbl5 -% 0x38;
        const map_id = abi.read8(tbl10 +% 2);
        if (@as(u8, @truncate(map_id +% 0x5C)) <= 0xB) {
            const src_off = (@as(u32, map_id -% 0xA4) << 5) +% 1;
            const src_tbl = abi.read32(0x0803E7CC);
            i = 0;
            while (i <= 3) : (i +%= 1) {
                abi.write8(dst +% 0xD +% i, abi.read8(src_tbl +% src_off +% i));
            }
        } else {
            const src_off = @as(u32, map_id) *% 60;
            const src_tbl = abi.read32(0x0803E81C);
            i = 0;
            while (i <= 3) : (i +%= 1) {
                abi.write8(dst +% 0xD +% i, abi.read8(src_tbl +% src_off +% i));
            }
        }
        rt.r[0] = map_id;
        if (!abi.call(map.cursor_fog.getTileInfoCategoryByte, 0x0803E801)) return;
        abi.write8(dst +% 8, @truncate(rt.r[0]));
        rt.r[0] = dst +% 0x15;
        rt.r[1] = dst +% 0x16;
        if (!abi.call(map.terrain.countMapFactoriesAndCities, 0x0803E80B)) return;
    }
    rt.recompReturn(saved_lr);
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
    const idx = rt.r[0] & 0xFF;
    const tbl = abi.read32(0x0803F13C);
    const off = idx << 5;
    rt.r[0] = if (abi.read8(tbl +% off +% 0x15) == 0xFF) abi.read32(0x0803F144) else tbl +% 4 +% off;
    abi.retLr();
}

pub fn campaignSaveRecordSlotWriteAbi() callconv(.c) void {
    if (!abi.enter(0x0803FB00)) return;
    const base = abi.read32(0x0803FB14);
    for (0..5) |i| {
        abi.write8(base +% @as(u32, @intCast(i)), @truncate(i));
    }
    abi.retLr();
}

pub fn campaignFlowRestoreUiAndSettingsAbi() callconv(.c) void {
    if (!abi.enter(0x0803A244)) return;
    const saved_lr = rt.r[14];
    if (!abi.call(turn.missions.initBattleUiModeAndSettings, 0x0803A24B)) return;
    if (abi.read8(abi.read32(0x0803A25C) +% 0x32) != 0) {
        if (!abi.call(save_flags.campaignSaveFlagsRestoreAbi, 0x0803A265)) return;
        if (!abi.call(ui.screens.uiSpawnProc3DB7CAbi, 0x0803A269)) return;
        if (!abi.call(turn.phase_ui.turnClearIrqDmaFlagsAndUpdateAbi, 0x0803A26D)) return;
    } else {
        if (!abi.call(ui.screens.uiSpawnProc3DB7CAbi, 0x0803A259)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignFlowRouteStepAAbi() callconv(.c) void {
    if (!abi.enter(0x0803A2E8)) return;
    const tbl = abi.read32(0x0803A314);
    var cnt: u32 = 0;
    while (abi.read32(tbl +% cnt *% 28) != 0) : (cnt = (cnt +% 1) & 0xFF) {}
    rt.r[0] = cnt;
    abi.retLr();
}

pub fn campaignFlowRouteStepBAbi() callconv(.c) void {
    if (!abi.enter(0x0803A318)) return;
    const entry = abi.read32(0x0803A334) +% (rt.r[0] & 0xFF) *% 28;
    const size = abi.read8(entry +% 7);
    const ptr = abi.read32(entry +% 8);
    rt.r[0] = switch (size) {
        1 => abi.read8(ptr),
        4 => abi.read32(ptr),
        else => 0,
    };
    abi.retLr();
}

pub fn campaignFlowRouteStepCAbi() callconv(.c) void {
    if (!abi.enter(0x0803A354)) return;
    const val = rt.r[1];
    const entry = abi.read32(0x0803A370) +% (rt.r[0] & 0xFF) *% 28;
    const size = abi.read8(entry +% 7);
    const ptr = abi.read32(entry +% 8);
    switch (size) {
        1 => abi.write8(ptr, @truncate(val)),
        4 => abi.write32(ptr, val),
        else => {},
    }
    abi.retLr();
}

pub fn campaignFlowKillProcCallbackAbi() callconv(.c) void {
    if (!abi.enter(0x0803A61C)) return;
    const saved_lr = rt.r[14];
    const ptr = abi.read32(0x0803A648);
    const val = abi.read32(ptr +% 0x14);
    abi.write32(ptr +% 0x18, val);
    abi.write32(ptr +% 0x1C, val);
    abi.write32(ptr +% 0x20, val);
    if (abi.read8(ptr +% 0x2C) == 3) {
        abi.write8(ptr +% 0x2C, 0);
        abi.write8(ptr +% 0x2D, 1);
    }
    rt.r[0] = abi.read32(0x0803A64C);
    if (!proc.killProcByCallbackCall(0x0803A643)) return;
    rt.recompReturn(saved_lr);
}

pub fn campaignWorldTransitionChainAbi() callconv(.c) void {
    if (!abi.enter(0x0803DB50)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = 0x15;
    if (!abi.call(campaignSaveSyncStepAAbi, 0x0803DB59)) return;
    if (@as(u8, @truncate(rt.r[0])) != 0) {
        rt.r[0] = 0x15;
        if (!abi.call(campaignSaveSyncStepBAbi, 0x0803DB65)) return;
        if (!abi.call(campaignSaveSyncStepCAbi, 0x0803DB69)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignWorldSceneStepAAbi() callconv(.c) void {
    if (!abi.enter(0x0803DC6C)) return;
    const saved_lr = rt.r[14];
    if (@as(i8, @bitCast(@as(u8, @truncate(abi.read8(abi.read32(0x0803DC84) +% 3))))) == 0) {
        if (!abi.call(ui.screens.uiOpenWindowMode3Abi, 0x0803DC8D)) return;
    } else {
        rt.r[0] = 4;
        if (!abi.call(state.init.stateSpawnCutsceneFlagProcAbi, 0x0803DC81)) return;
    }
    rt.recompReturn(saved_lr);
}

fn worldSceneStepHelper(
    pool_addr_lit: u32,
    offset: u32,
    tick_arg: u32,
    comptime zero_fn: anytype,
    comptime ret_zero: u32,
    comptime ret_tick: u32,
    comptime ret_spawn: u32,
) void {
    const saved_lr = rt.r[14];
    if (@as(i8, @bitCast(@as(u8, @truncate(abi.read8(abi.read32(pool_addr_lit) +% offset))))) == 0) {
        if (!abi.call(zero_fn, ret_zero)) return;
    } else {
        rt.r[0] = tick_arg;
        if (!abi.call(sprite_anim.spritePoolTickCallbacksAbi, ret_tick)) return;
        rt.r[0] = @as(u16, @bitCast(@as(i16, @as(i8, @bitCast(@as(u8, @truncate(rt.r[0])))))));
        if (!abi.call(state.init.stateSpawnCutsceneFlagProcAbi, ret_spawn)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignWorldSceneStepBAbi() callconv(.c) void {
    if (!abi.enter(0x0803DC90)) return;
    worldSceneStepHelper(0x0803DCB0, 0x0, 0x0, campaignSelectMissionMode0Abi, 0x0803DCB9, 0x0803DCA5, 0x0803DCAF);
}

pub fn campaignWorldSceneStepDAbi() callconv(.c) void {
    if (!abi.enter(0x0803DCF8)) return;
    worldSceneStepHelper(0x0803DD18, 0x2, 0x2, ui.screens.uiSetMode2SpawnProc3DE24Abi, 0x0803DD21, 0x0803DD0D, 0x0803DD17);
}

pub fn campaignMissionCheckUnlockFlagAbi() callconv(.c) void {
    if (!abi.enter(0x0803DE60)) return;
    const saved_lr = rt.r[14];
    const base = abi.read32(0x0803DE94);
    abi.write8(base +% 0x21, 0);
    abi.write8(base +% 0x20, 0);
    abi.write32(base +% 0x24, abi.read32(base +% 0x24) & abi.read32(0x0803DE98));
    abi.write8(base +% 0x24, 0);
    var i: u32 = 0;
    while (i <= 0x12) : (i += 1) {
        rt.r[0] = i;
        rt.r[1] = 0;
        if (!abi.call(campaignMissionFlagQueryPairAbi, 0x0803DE89)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignMissionCheckPlus21FlagAbi() callconv(.c) void {
    if (!abi.enter(0x0803DE9C)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = 0;
    if (!abi.call(save_flags.campaignUnlockBitTestPlus21Abi, 0x0803DEA5)) return;
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        rt.r[0] = 0;
    } else {
        const flags = abi.read16(abi.read32(abi.read32(0x0803DEBC)));
        rt.r[0] = if ((flags & 4) != 0) 1 else 0;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignSelectWarRoomUnlockCheckedAbi() callconv(.c) void {
    if (!abi.enter(0x0803DEC8)) return;
    const saved_lr = rt.r[14];
    if (!abi.call(campaignMissionCheckUnlockFlagAbi, 0x0803DECF)) return;
    if (!abi.call(campaignMissionCheckPlus21FlagAbi, 0x0803DED3)) return;
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        abi.write8(abi.read32(0x0803DEFC) +% 0x21, 0);
    } else {
        abi.write8(abi.read32(0x0803DEE4) +% 0x21, 1);
    }
    if (!abi.call(sprite_anim.spritePoolGetBasePtrAbi, 0x0803DEF3)) return;
    if (!abi.call(scoring.campaignSelectWarRoomMode1Abi, 0x0803DEF7)) return;
    rt.recompReturn(saved_lr);
}

fn saveShadowClearCore(base: u32, zero_val: u8) void {
    abi.write8(base +% 0xD, 1);
    abi.write8(base +% 0x7, 1);
    abi.write8(base +% 0x8, 1);
    abi.write8(base +% 0x2D, 1);
    abi.write8(base +% 0x2C, zero_val);
    abi.write8(base +% 0x2E, zero_val);
    abi.write8(base +% 0x2F, zero_val);
    abi.write8(base +% 0x30, zero_val);
    abi.write32(base +% 0x28, 1000);
    abi.write8(base +% 0x31, zero_val);
    if (abi.read8(base +% 0x32) != 0) {
        abi.write8(base +% 0x9, 1);
    }
    rt.recompReturn(rt.r[14]);
}

pub fn campaignSaveShadowClearAAbi() callconv(.c) void {
    if (!abi.enter(0x0803E3BC)) return;
    const base = abi.read32(0x0803E3FC);
    abi.write8(base +% 0x1, 3);
    saveShadowClearCore(base, 0);
}

pub fn campaignSaveShadowClearBAbi() callconv(.c) void {
    if (!abi.enter(0x0803E3C4)) return;
    saveShadowClearCore(rt.r[2], @truncate(rt.r[1]));
}

fn invertByteToSignedOne(comptime func: anytype, comptime ret_addr: u32) void {
    const saved_lr = rt.r[14];
    if (!abi.call(func, ret_addr)) return;
    rt.r[0] = if (@as(u8, @truncate(rt.r[0])) != 0) 0xFFFFFFFF else 1;
    rt.recompReturn(saved_lr);
}

pub fn campaignTileInfoBitQueryAAbi() callconv(.c) void {
    if (!abi.enter(0x0803E960)) return;
    invertByteToSignedOne(campaignTileInfoBitTestPlus3Abi, 0x0803E967);
}

pub fn campaignTileInfoBitQueryBAbi() callconv(.c) void {
    if (!abi.enter(0x0803E978)) return;
    invertByteToSignedOne(campaignTileInfoBitTestPlus3Abi, 0x0803E97F);
}

pub fn campaignUnlockBitCheck21AAbi() callconv(.c) void {
    if (!abi.enter(0x0803EA50)) return;
    const saved_lr = rt.r[14];
    if (abi.read8(abi.read32(0x0803EA60) +% 0x1D) <= 2) {
        rt.r[0] = 0;
        rt.recompReturn(saved_lr);
        return;
    }
    rt.r[0] = 0;
    if (!abi.call(save_flags.campaignUnlockBitTestPlus21Abi, 0x0803EA6B)) return;
    rt.r[0] = if (@as(u8, @truncate(rt.r[0])) != 0) 0xFFFFFFFF else 1;
    rt.recompReturn(saved_lr);
}

pub fn campaignUnlockBitCheck00Abi() callconv(.c) void {
    if (!abi.enter(0x0803EA7C)) return;
    invertByteToSignedOne(save_flags.campaignUnlockBitTestPlus0Abi, 0x0803EA83);
}

pub fn campaignUnlockResolveMapCAbi() callconv(.c) void {
    if (!abi.enter(0x0803EB04)) return;
    const saved_lr = rt.r[14];
    if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EB0B)) return;
    if (@as(u8, @truncate(rt.r[0])) != 0) {
        rt.r[0] = 0xFFFFFFFF;
    } else {
        rt.r[0] = if (abi.read8(abi.read32(0x0803EB24) +% 0x1D) > 2) 1 else 0;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignUnlockBitCheck1DAbi() callconv(.c) void {
    if (!abi.enter(0x0803EC38)) return;
    invertByteToSignedOne(save_flags.campaignUnlockBitTestPlus1DAbi, 0x0803EC3F);
}

pub fn campaignSaveDataTransformCoreAbi() callconv(.c) void {
    if (!abi.enter(0x0803ED10)) return;
    const arg = rt.r[0];
    var ptr = abi.read32(0x0803ED20);
    var idx: u32 = 0;
    while (idx <= 0xF) : ({
        ptr +%= 8;
        idx +%= 1;
    }) {
        const cur = abi.read32(ptr);
        if (cur == 0) {
            abi.write32(ptr, arg);
            abi.write8(ptr +% 4, @truncate(abi.read8(ptr +% 4) +% 1));
            rt.r[0] = 1;
            rt.recompReturn(rt.r[14]);
            return;
        }
        if (cur == arg) {
            const cnt = abi.read8(ptr +% 4);
            if (cnt > 1) {
                rt.r[0] = 0;
            } else {
                abi.write8(ptr +% 4, @truncate(cnt +% 1));
                rt.r[0] = 1;
            }
            rt.recompReturn(rt.r[14]);
            return;
        }
    }
    rt.r[0] = 0;
    rt.recompReturn(rt.r[14]);
}

pub fn campaignMissionFlagQueryPairAbi() callconv(.c) void {
    if (!abi.enter(0x0803EF74)) return;
    abi.fetches(22);
    abi.pushRegs(&.{ 4, 14 });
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
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
}

pub fn campaignMissionFlagReadSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0803EFA0)) return;
    abi.fetches(22);
    abi.pushRegs(&.{ 4, 14 });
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
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
}

pub fn campaignSaveSlotDivCalcAbi() callconv(.c) void {
    if (!abi.enter(0x0803F080)) return;
    const saved_lr = rt.r[14];
    const diff: u16 = @as(u16, @truncate(rt.r[0])) -% 0xA4;
    if (diff > 0xB) {
        rt.r[0] = 1;
        rt.recompReturn(saved_lr);
        return;
    }
    rt.r[0] = diff;
    rt.r[1] = 3;
    if (!bios.divSwiCall(0x0803F09B)) return;
    rt.r[0] = @as(u8, @truncate(rt.r[0] +% 1));
    rt.recompReturn(saved_lr);
}

pub fn campaignTileCategoryQueryAbi() callconv(.c) void {
    if (!abi.enter(0x0803F0A8)) return;
    const saved_lr = rt.r[14];
    rt.r[0] &= 0xFFFF;
    if (!abi.call(map.cursor_fog.getTileInfoCategoryByte, 0x0803F0B3)) return;
    const b: u8 = @truncate(rt.r[0]);
    rt.r[0] = if (b == 0xFF or b == 0) 0 else 1;
    rt.recompReturn(saved_lr);
}

fn workspaceCopyLoop(dst: u32, src: u32, start_idx: u8, pop_frame: bool) void {
    var idx = start_idx;
    while (abi.read8(src +% idx) != 0) : (idx +%= 1) {
        abi.write8(dst +% idx, abi.read8(src +% idx));
        abi.write8(dst +% idx +% 1, abi.read8(src +% idx +% 1));
    }
    abi.write8(dst +% idx, 0);
    if (pop_frame) {
        abi.popRegsSeq(&.{ 4, 5 });
        abi.popRegsSeq(&.{ 0 });
        rt.r[15] = rt.r[0];
        rt.recompReturn(rt.r[0]);
    } else {
        abi.retLr();
    }
}

pub fn campaignMapWorkspaceResetAbi() callconv(.c) void {
    if (!abi.enter(0x0803F0C8)) return;
    workspaceCopyLoop(rt.r[0], rt.r[1], 0, false);
}

pub fn campaignMapWorkspaceStepAbi() callconv(.c) void {
    if (!abi.enter(0x0803F0E6)) return;
    workspaceCopyLoop(rt.r[5], rt.r[4], @truncate(rt.r[0] >> 24), true);
}

pub fn campaignMapWorkspaceInitWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0803F0FC)) return;
    const saved_lr = rt.r[14];
    const dst = rt.r[1];
    const entry_off = (rt.r[0] & 0xFF) << 5;
    const table = abi.read32(0x0803F11C);
    if (abi.read8(table +% entry_off +% 0x15) == 0xFF) {
        rt.r[0] = 0;
        rt.recompReturn(saved_lr);
        return;
    }
    rt.r[0] = dst;
    rt.r[1] = table +% 4 +% entry_off;
    if (!abi.call(campaignMapWorkspaceResetAbi, 0x0803F119)) return;
    rt.r[0] = 1;
    rt.recompReturn(saved_lr);
}

pub fn campaignMissionEntryWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0803F87C)) return;
    const saved_lr = rt.r[14];
    var i: u8 = 0;
    while (i <= 0xB) : (i +%= 1) {
        rt.r[0] = i;
        if (!abi.call(campaignMissionEntryLoadAndResetAbi, 0x0803F887)) return;
    }
    rt.recompReturn(saved_lr);
}

fn missionNoopReturnTail(val0: u32) void {
    abi.write8(rt.r[1] +% 0x1B, @truncate(val0));
    const idx2 = rt.r[2] +% 1;
    abi.write8(rt.r[1] +% 0x1C, abi.read8(rt.r[6] +% idx2));
    const base3 = rt.r[6] +% abi.read32(0x0803F930);
    const base5 = rt.r[5] +% 0x12;
    var k: u8 = 0;
    while (k <= 4) : (k +%= 1) {
        abi.write8(rt.r[4] +% base5 +% k, abi.read8(base3 +% k));
    }
    rt.r[0] = 1;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn campaignMissionNoopReturnAAbi() callconv(.c) void {
    if (!abi.enter(0x0803F8F2)) return;
    missionNoopReturnTail(abi.read8(rt.r[0]));
}

pub fn campaignMissionNoopReturnBAbi() callconv(.c) void {
    if (!abi.enter(0x0803F8F4)) return;
    missionNoopReturnTail(rt.r[0]);
}

pub fn campaignSaveRecordSlotQueryAbi() callconv(.c) void {
    if (!abi.enter(0x0803FB44)) return;
    const dst = abi.read32(0x0803FB64);
    const src = rt.r[0] +% abi.read32(0x0803FB68);
    for (0..5) |i| {
        abi.write8(dst +% @as(u32, @intCast(i)), abi.read8(src +% @as(u32, @intCast(i))));
    }
    abi.retLr();
}

pub fn campaignSaveAudioCueAAbi() callconv(.c) void {
    if (!abi.enter(0x0803FB6C)) return;
    const saved_lr = rt.r[14];
    const slot: u8 = @truncate(rt.r[0]);
    if (slot != 0) {
        rt.r[0] = @bitCast(@as(i32, @as(i8, @bitCast(slot))));
        rt.r[1] = 0;
        if (!abi.call(state.init.stateWritePoolSlotByteAbi, 0x0803FB81)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignSaveAudioCueAndProcAbi() callconv(.c) void {
    if (!abi.enter(0x0803FB84)) return;
    const saved_lr = rt.r[14];
    const payload = rt.r[1];
    const slot: u8 = @truncate(rt.r[0]);
    if (slot != 0) {
        rt.r[0] = @bitCast(@as(i32, @as(i8, @bitCast(slot))));
        rt.r[1] = 0;
        if (!abi.call(state.init.stateWritePoolSlotByteAbi, 0x0803FB9D)) return;
    }
    rt.r[0] = abi.read32(0x0803FBB0);
    rt.r[1] = 0;
    if (!proc.spawnProcCall(0x0803FBA5)) return;
    abi.write16(rt.r[0] +% 0x1E, slot);
    abi.write32(rt.r[0] +% 0x18, payload);
    rt.recompReturn(saved_lr);
}

pub fn campaignFlowScoringHelperBAbi() callconv(.c) void {
    if (!abi.enter(0x0803A0A4)) return;
    const val: u8 = @truncate(rt.r[0]);
    const base = abi.read32(0x0803A0E4);
    var idx: u8 = 0;
    while (idx <= 0x20) : (idx +%= 1) {
        const entry_addr = base +% 0x24 +% @as(u32, idx) *% 4;
        if (((abi.read32(entry_addr) >> 8) & 0xFFF) == 0) {
            abi.write8(entry_addr, val);
            break;
        }
    }
    abi.retLr();
}

pub fn campaignFlowScoringDivAbi() callconv(.c) void {
    if (!abi.enter(0x0803A0E8)) return;
    const saved_lr = rt.r[14];
    var ptr = abi.read32(0x0803A124);
    const end_ptr = ptr +% 0x80;
    var sum: u32 = 0;
    var count: u32 = 0;
    while (((abi.read32(ptr +% 0x24) >> 8) & 0xFFF) != 0) {
        count +%= 1;
        sum +%= abi.read16(ptr +% 0x26) >> 4;
        ptr +%= 4;
        if (@as(i32, @bitCast(ptr)) > @as(i32, @bitCast(end_ptr))) break;
    }
    rt.r[0] = sum;
    rt.r[1] = count;
    if (!bios.divSwiCall(0x0803A11D)) return;
    rt.recompReturn(saved_lr);
}

pub fn campaignFlowScoringTransitionAbi() callconv(.c) void {
    if (!abi.enter(0x0803A270)) return;
    const saved_lr = rt.r[14];
    abi.write8(abi.read32(abi.read32(0x0803A2D8)) +% 0x1A, 0);
    const dst = abi.read32(0x0803A2DC);
    for (1..5) |i| {
        abi.write8(dst +% 0x33 +% @as(u32, @intCast(i)), @truncate(i));
    }
    abi.write8(dst +% 0x3E, 1);
    abi.write8(dst +% 0x3F, 3);
    abi.write8(dst +% 0x40, 9);
    abi.write8(dst +% 0x41, 6);
    if (abi.read8(dst +% 0x1) != 3) {
        abi.write8(dst +% 0x39, 1);
        abi.write8(dst +% 0x3A, 2);
        abi.write8(dst +% 0x3B, 2);
        abi.write8(dst +% 0x3C, 2);
        if (!abi.call(state.init.stateInitDefaultPlayerOrderAbi, 0x0803A2D1)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignFlowCheckArmyAliveAbi() callconv(.c) void {
    if (!abi.enter(0x0803A664)) return;
    const saved_lr = rt.r[14];
    var count: u8 = 0;
    var army: u8 = 1;
    while (army <= 4) : (army +%= 1) {
        rt.r[0] = army;
        if (!abi.call(unit.records.isArmyAlive, 0x0803A671)) return;
        if (@as(u8, @truncate(rt.r[0])) != 0) {
            const base = abi.read32(abi.read32(0x0803A6A8));
            if (abi.read8(base +% 0x8E) == abi.read8(base +% @as(u32, army) *% 0x68 +% 0x26)) {
                count +%= 1;
            }
        }
    }
    rt.r[0] = if (count != 0) 1 else 0;
    rt.recompReturn(saved_lr);
}

pub fn campaignFlowRouteMaskCheckAbi() callconv(.c) void {
    if (!abi.enter(0x0803A948)) return;
    const target_x: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))));
    const target_y: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[1]))));
    const base = abi.read32(abi.read32(0x0803A99C));
    const max_idx: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(base +% 0x42)))));
    var idx: u8 = 0;
    while (true) : (idx +%= 1) {
        const si: i32 = @as(i8, @bitCast(idx));
        if (si > max_idx) {
            rt.r[0] = 0xFFFFFFFF;
            break;
        }
        const u_si: u32 = @bitCast(si);
        if (@as(i8, @bitCast(@as(u8, @truncate(abi.read8(base +% 0x20 +% u_si))))) == target_x and
            @as(i8, @bitCast(@as(u8, @truncate(abi.read8(base +% 0x2B +% u_si))))) == target_y)
        {
            rt.r[0] = u_si;
            break;
        }
    }
    abi.retLr();
}

pub fn campaignFlowRoutePathLoopAbi() callconv(.c) void {
    if (!abi.enter(0x0803B032)) return;
    const saved_lr = rt.r[14];
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        rt.r[0] = 1;
        if (!abi.call(campaignFlowRouteBoundsCheckAbi, 0x0803B041)) return;
    }
    rt.r[0] = abi.read32(abi.read32(0x0803B074)) +% abi.read32(0x0803B078);
    if (!abi.call(pathfinding.bindReachabilityGrid, 0x0803B04D)) return;
    if (!abi.call(state.init.stateSpawnWeatherParticleSlotAbi, 0x0803B051)) return;
    const grid_ptrs = abi.read32(0x0803B07C);
    const coords = abi.read32(0x0803B080);
    const cx = abi.read16(coords +% 0);
    const cy = abi.read16(coords +% 2);
    const cell: i32 = @as(i8, @bitCast(@as(u8, @truncate(abi.read8(abi.read32(grid_ptrs +% cy *% 4) +% cx)))));
    if (cell == -1) {
        if (!abi.call(state.init.stateEnableFlag1AndRecalcPathAbi, 0x0803B071)) return;
    } else {
        rt.r[0] = cx;
        rt.r[1] = cy;
        rt.r[2] = abi.read32(0x0803B0B4);
        if (!abi.call(pathfinding.reconstructShortestPath, 0x0803B08F)) return;
        if (!abi.call(campaignFlowRouteDispatchEvalAbi, 0x0803B093)) return;
        if (!abi.call(flow.hasUniqueMovePathCoords, 0x0803B097)) return;
        if (@as(u8, @truncate(rt.r[0])) == 0) {
            if (!abi.call(state.init.stateEnableFlag1AndRecalcPathAbi, 0x0803B0A1)) return;
        }
    }
    rt.r[0] = abi.read32(abi.read32(0x0803B0B8)) +% abi.read32(0x0803B0BC);
    if (!abi.call(pathfinding.bindReachabilityGrid, 0x0803B0AD)) return;
    rt.recompReturn(saved_lr);
}

pub fn campaignBriefingSaveAndScoreAbi() callconv(.c) void {
    if (!abi.enter(0x0803D248)) return;
    const saved_lr = rt.r[14];
    const src = rt.r[0];
    const dst = abi.read32(0x0803D2AC);
    abi.write8(dst +% 0x1D, @truncate(abi.read16(src +% 0x20)));
    abi.write8(dst +% 0x1F, @truncate(abi.read16(src +% 0x22)));
    const val24: u8 = @truncate(abi.read16(src +% 0x24));
    abi.write8(dst +% 0x20, val24);
    const val26 = abi.read16(src +% 0x26);
    abi.write32(dst +% 0x10, val26);
    if (abi.read16(src +% 0x28) < val26) {
        abi.write16(src +% 0x28, @truncate(val26));
    }
    abi.write32(dst +% 0x14, abi.read16(src +% 0x28));
    rt.r[0] = abi.read8(dst +% 0x20);
    if (!abi.call(campaignFlowScoringHelperBAbi, 0x0803D277)) return;
    if (abi.read16(src +% 0x2A) != 0) {
        if (!abi.call(campaignSaveCommitViaR2Abi, 0x0803D281)) return;
    }
    const val2c = abi.read16(src +% 0x2C);
    if (val2c == 0) {
        for (0..4) |i| {
            abi.write8(dst +% 0x1C0 +% @as(u32, @intCast(i)), 0);
        }
    }
    if (!abi.call(state.init.stateResetFieldAndPaletteSyncAbi, 0x0803D2A5)) return;
    rt.recompReturn(saved_lr);
}

pub fn campaignWorldSceneStepCAbi() callconv(.c) void {
    if (!abi.enter(0x0803DCBC)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = 1;
    if (!abi.call(sprite_anim.spritePoolTickCallbacksAbi, 0x0803DCC5)) return;
    const slot: u8 = @truncate(rt.r[0]);
    if (!abi.call(sprite_anim.spritePoolGetBasePtrAbi, 0x0803DCCD)) return;
    rt.r[0] = @bitCast(@as(i32, @as(i8, @bitCast(slot))));
    if (!abi.call(state.init.stateReadPoolSlotByteAbi, 0x0803DCD5)) return;
    if (@as(u8, @truncate(rt.r[0])) != 0) {
        rt.r[0] = slot;
        if (!abi.call(sprite_anim.spritePoolFindByNameAbi, 0x0803DCE1)) return;
        if (@as(u8, @truncate(rt.r[0])) != 0) {
            rt.r[0] = slot;
            if (!abi.call(state.init.stateSpawnCutsceneFlagProcAbi, 0x0803DCED)) return;
            rt.recompReturn(saved_lr);
            return;
        }
    }
    if (!abi.call(scoring.campaignSelectWarRoomMode1Abi, 0x0803DCF3)) return;
    rt.recompReturn(saved_lr);
}

pub fn campaignWorldSceneHelperWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0803DD24)) return;
    const saved_lr = rt.r[14];
    const count: u8 = @truncate(rt.r[0]);
    abi.write8(abi.read32(abi.read32(0x0803DD6C)), count);
    const dst = abi.read32(0x0803DD70);
    for (1..5) |i| {
        abi.write8(dst +% 0x38 +% @as(u32, @intCast(i)), 0);
    }
    if (count >= 1) {
        const arr_a = abi.read32(0x0803DD74);
        const arr_b = abi.read32(0x0803DD78);
        var i: u8 = 1;
        while (i <= count) : (i +%= 1) {
            abi.write8(arr_a +% i, abi.read8(arr_b +% (i - 1)));
            if (i == 1) {
                abi.write8(dst +% 0x39, 1);
            } else {
                abi.write8((arr_a -% 5) +% i, 2);
            }
        }
    }
    if (!abi.call(ui.screens.uiOpenWindowMode3Abi, 0x0803DD8F)) return;
    rt.recompReturn(saved_lr);
}

pub fn campaignSaveSyncStepAAbi() callconv(.c) void {
    if (!abi.enter(0x0803E244)) return;
    const saved_lr = rt.r[14];
    rt.r[13] -%= 0x10;
    rt.r[0] &= 0xFF;
    if (!abi.call(campaignSaveSyncStepDAbi, 0x0803E251)) return;
    const table = abi.read32(abi.read32(0x0803E274));
    const cb = abi.read32(table +% rt.r[0] *% 0x14 +% 0xC);
    if (cb == 0) {
        rt.r[0] = 0;
    } else {
        rt.r[0] = cb;
        rt.r[1] = rt.r[13];
        if (!abi.call(campaignSaveCallbackInvokeR0Abi, 0x0803E269)) return;
        rt.r[0] = if (abi.read8(rt.r[13]) == 0xFF) 0 else 1;
    }
    rt.r[13] +%= 0x10;
    rt.recompReturn(saved_lr);
}

pub fn campaignSaveSyncStepBAbi() callconv(.c) void {
    if (!abi.enter(0x0803E280)) return;
    const saved_lr = rt.r[14];
    rt.r[0] &= 0xFF;
    if (!abi.call(campaignSaveSyncStepDAbi, 0x0803E28B)) return;
    const ptr_addr = abi.read32(0x0803E2C4);
    const entry = abi.read32(ptr_addr) +% rt.r[0] *% 0x14;
    const cb = abi.read32(entry +% 0xC);
    abi.write32(ptr_addr, cb);
    const buf = abi.read32(0x0803E2C8);
    rt.r[0] = cb;
    rt.r[1] = buf;
    if (!abi.call(campaignSaveCallbackInvokeR0Abi, 0x0803E2A3)) return;
    if (abi.read8(buf) != abi.read8(buf +% 1)) {
        rt.r[0] = 1;
    } else {
        rt.r[0] = abi.read8(buf);
        if (!abi.call(campaignSaveSyncStepAAbi, 0x0803E2B1)) return;
        if (@as(u8, @truncate(rt.r[0])) == 0) {
            rt.r[0] = 0;
        } else {
            rt.r[0] = abi.read8(buf);
            if (!abi.call(campaignSaveSyncStepBAbi, 0x0803E2BD)) return;
            rt.r[0] &= 0xFF;
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignSaveSyncStepCAbi() callconv(.c) void {
    if (!abi.enter(0x0803E2F0)) return;
    const saved_lr = rt.r[14];
    const ptr_addr = abi.read32(0x0803E300);
    const next_cb = abi.read32(abi.read32(ptr_addr) +% 0x10);
    if (next_cb == 0) {
        rt.r[0] = 0;
        rt.recompReturn(saved_lr);
        return;
    }
    abi.write32(ptr_addr, next_cb);
    const buf = abi.read32(0x0803E330);
    rt.r[0] = next_cb;
    rt.r[1] = buf;
    if (!abi.call(campaignSaveCallbackInvokeR0Abi, 0x0803E30F)) return;
    if (abi.read8(buf) == abi.read8(buf +% 1)) {
        rt.r[0] = abi.read8(buf);
        if (!abi.call(campaignSaveSyncStepAAbi, 0x0803E31D)) return;
        if (@as(u8, @truncate(rt.r[0])) != 0) {
            if (!abi.call(campaignSaveSyncStepCAbi, 0x0803E327)) return;
        }
    }
    rt.r[0] = 1;
    rt.recompReturn(saved_lr);
}

pub fn campaignSaveSyncStepDAbi() callconv(.c) void {
    if (!abi.enter(0x0803E334)) return;
    const arg_byte: u8 = @truncate(rt.r[0]);
    const base = abi.read32(abi.read32(0x0803E35C));
    if (abi.read8(base) == 0xFF) {
        rt.r[0] = 0;
        abi.retLr();
        return;
    }
    const mask = arg_byte & 0x7F;
    var idx: u8 = 0;
    while (true) {
        if (abi.read8(base +% @as(u32, idx) *% 0x14) == mask) {
            rt.r[0] = idx;
            abi.retLr();
            return;
        }
        idx +%= 1;
        if (abi.read8(base +% @as(u32, idx) *% 0x14) == 0xFF) {
            rt.r[0] = 0;
            abi.retLr();
            return;
        }
    }
}

fn unlockBitSyncVariant(bit: u32, comptime ret1: u32, comptime ret2: u32) void {
    const saved_lr = rt.r[14];
    const arg = rt.r[0];
    rt.r[0] = bit;
    if (!abi.call(save_flags.campaignUnlockBitTestPlus0Abi, ret1)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        rt.r[0] = 0;
    } else {
        rt.r[0] = arg;
        if (!abi.call(campaignTileInfoBitTestPlus3Abi, ret2)) return;
        rt.r[0] = if ((rt.r[0] & 0xFF) == 0) 1 else 0xFFFFFFFF;
    }
    rt.recompReturn(saved_lr);
}

fn unlockResolveMapCheck(
    comptime ret1: u32,
    bit: u32,
    comptime ret2: u32,
    ptr_addr: u32,
) void {
    const saved_lr = rt.r[14];
    if (!abi.call(campaignUnlockMapIdLookupAbi, ret1)) return;
    if ((rt.r[0] & 0xFF) != 0) {
        rt.r[0] = 0xFFFFFFFF;
    } else {
        rt.r[0] = bit;
        if (!abi.call(save_flags.campaignUnlockBitTestPlus21Abi, ret2)) return;
        if ((rt.r[0] & 0xFF) == 0) {
            rt.r[0] = 0;
        } else {
            rt.r[0] = if (abi.read8(abi.read32(ptr_addr) +% 0x1D) > 2) 1 else 0;
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignUnlockBitSyncVariantAAbi() callconv(.c) void {
    if (!abi.enter(0x0803E990)) return;
    unlockBitSyncVariant(5, 0x0803E99B, 0x0803E9AB);
}

pub fn campaignUnlockBitSyncVariantBAbi() callconv(.c) void {
    if (!abi.enter(0x0803E9C0)) return;
    unlockBitSyncVariant(7, 0x0803E9CB, 0x0803E9DB);
}

pub fn campaignUnlockBitSyncVariantCAbi() callconv(.c) void {
    if (!abi.enter(0x0803E9F0)) return;
    unlockBitSyncVariant(2, 0x0803E9FB, 0x0803EA0B);
}

pub fn campaignUnlockBitSyncVariantDAbi() callconv(.c) void {
    if (!abi.enter(0x0803EA20)) return;
    unlockBitSyncVariant(3, 0x0803EA2B, 0x0803EA3B);
}

pub fn campaignUnlockResolveMapAAbi() callconv(.c) void {
    if (!abi.enter(0x0803EA94)) return;
    const saved_lr = rt.r[14];
    if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EA9B)) return;
    if ((rt.r[0] & 0xFF) != 0) {
        rt.r[0] = 0xFFFFFFFF;
    } else {
        rt.r[0] = 0xB;
        if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EAAD)) return;
        if ((rt.r[0] & 0xFF) == 0) {
            rt.r[0] = 0;
        } else {
            rt.r[0] = if (abi.read8(abi.read32(0x0803EAC0) +% 0x1D) > 3) 1 else 0;
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignUnlockResolveMapBAbi() callconv(.c) void {
    if (!abi.enter(0x0803EACC)) return;
    unlockResolveMapCheck(0x0803EAD3, 1, 0x0803EAE5, 0x0803EAF8);
}

pub fn campaignUnlockResolveMapDAbi() callconv(.c) void {
    if (!abi.enter(0x0803EB30)) return;
    unlockResolveMapCheck(0x0803EB37, 3, 0x0803EB49, 0x0803EB5C);
}

pub fn campaignUnlockResolveMapEAbi() callconv(.c) void {
    if (!abi.enter(0x0803EB68)) return;
    unlockResolveMapCheck(0x0803EB6F, 4, 0x0803EB81, 0x0803EB94);
}

pub fn campaignUnlockResolveMapFAbi() callconv(.c) void {
    if (!abi.enter(0x0803EBA0)) return;
    unlockResolveMapCheck(0x0803EBA7, 5, 0x0803EBB9, 0x0803EBCC);
}

pub fn campaignUnlockResolveMapGAbi() callconv(.c) void {
    if (!abi.enter(0x0803EBD8)) return;
    const saved_lr = rt.r[14];
    if (!abi.call(campaignUnlockMapIdLookupAbi, 0x0803EBDF)) return;
    if ((rt.r[0] & 0xFF) != 0) {
        rt.r[0] = 0xFFFFFFFF;
        rt.recompReturn(saved_lr);
        return;
    }
    const ids = [_]u32{ 5, 6, 7, 8, 9 };
    const rets = [_]u32{ 0x0803EBF1, 0x0803EBFD, 0x0803EC09, 0x0803EC15, 0x0803EC21 };
    inline for (ids, rets) |id, ret_addr| {
        rt.r[0] = id;
        if (!abi.call(campaignUnlockMapIdLookupAbi, ret_addr)) return;
        if ((rt.r[0] & 0xFF) == 0) {
            rt.r[0] = 0;
            rt.recompReturn(saved_lr);
            return;
        }
    }
    rt.r[0] = 1;
    rt.recompReturn(saved_lr);
}

fn campaignMapOverviewLoadSlot(
    slot: u8,
    buf_addr: u32,
    comptime ret_read: u32,
    comptime ret_load: u32,
    comptime ret_tile: u32,
    comptime ret_query: u32,
) bool {
    rt.r[0] = slot;
    if (!abi.call(state.init.stateSaveSlotReadPayloadCoreAbi, ret_read)) return false;
    if (rt.r[0] != 0) {
        rt.r[0] = 0;
        return false;
    }
    rt.r[0] = slot;
    rt.r[1] = buf_addr;
    if (!abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, ret_load)) return false;
    rt.r[0] = buf_addr;
    if (!abi.call(state.loop.setTileInfoProcPtr, ret_tile)) return false;
    rt.r[0] = buf_addr;
    if (!abi.call(campaignSaveRecordSlotQueryAbi, ret_query)) return false;
    return true;
}

pub fn campaignSaveDataVerifyViaR1Abi() callconv(.c) void {
    if (!abi.enter(0x0803EDE0)) return;
    const saved_lr = rt.r[14];
    const base = abi.read32(0x0803EE18);
    var offset: u32 = 0;
    while (abi.read32(base +% 4 +% offset) != 0xFFFFFFFF) : (offset +%= 0x18) {
        rt.r[0] = abi.read32(base +% 0x10 +% offset);
        rt.r[1] = abi.read32(base +% 8 +% offset);
        if (!abi.call(math.callViaR1, 0x0803EE09)) return;
        if (rt.r[0] != 0xFFFFFFFF) {
            rt.r[0] = 1;
            rt.recompReturn(saved_lr);
            return;
        }
    }
    rt.r[0] = 0;
    rt.recompReturn(saved_lr);
}

pub fn campaignSaveCommitViaR2Abi() callconv(.c) void {
    if (!abi.enter(0x0803EE5C)) return;
    const saved_lr = rt.r[14];
    const base = abi.read32(0x0803EEB4);
    const limit = abi.read32(0x0803EEB8);
    var idx: u8 = 0;
    while (true) : (idx +%= 1) {
        const offset = @as(u32, idx) *% 0x18;
        const val = abi.read32(base +% 4 +% offset);
        if (val == 0xFFFFFFFF) break;
        if (val <= limit) {
            rt.r[0] = abi.read32(base +% 0x10 +% offset);
            rt.r[1] = 1;
            rt.r[2] = abi.read32(base +% 0xC +% offset);
            if (!abi.call(math.callViaR2, 0x0803EE97)) return;
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn campaignMapOverviewDrawAAbi() callconv(.c) void {
    if (!abi.enter(0x0803F158)) return;
    const saved_lr = rt.r[14];
    rt.r[13] -%= 0x4;
    const buf_addr = abi.read32(0x0803F1BC);
    const slot: u8 = @truncate(rt.r[0] +% 5);
    if (!campaignMapOverviewLoadSlot(slot, buf_addr, 0x0803F173, 0x0803F17F, 0x0803F185, 0x0803F18B)) {
        rt.r[13] +%= 0x4;
        rt.recompReturn(saved_lr);
        return;
    }
    const ptr_a = abi.read32(0x0803F1C0);
    const saved_a = abi.read16(ptr_a);
    const ptr_b = abi.read32(0x0803F1C4);
    const saved_b = abi.read16(ptr_b);
    const flags = abi.read32(abi.read32(0x0803F1C8));
    rt.r[0] = (((flags >> 2) & 0x3) << 14) +% 0x06000000;
    abi.write32(rt.r[13], 5);
    rt.r[1] = 1;
    rt.r[2] = 0;
    rt.r[3] = 0;
    if (!abi.call(map.overlay.mapDrawLayerEntrySecondaryAbi, 0x0803F1B3)) return;
    abi.write16(ptr_a, saved_a);
    abi.write16(ptr_b, saved_b);
    rt.r[0] = 1;
    rt.r[13] +%= 0x4;
    rt.recompReturn(saved_lr);
}

pub fn campaignMapOverviewDrawBAbi() callconv(.c) void {
    if (!abi.enter(0x0803F1DC)) return;
    const saved_lr = rt.r[14];
    rt.r[13] -%= 0x4;
    const arg_x = rt.r[0];
    const arg_y = rt.r[1];
    const buf_addr = abi.read32(0x0803F230);
    const slot: u8 = @truncate(rt.r[2] +% 5);
    if (!campaignMapOverviewLoadSlot(slot, buf_addr, 0x0803F1F7, 0x0803F203, 0x0803F209, 0x0803F20F)) {
        rt.r[13] +%= 0x4;
        rt.recompReturn(saved_lr);
        return;
    }
    const flags = abi.read32(abi.read32(0x0803F234));
    rt.r[0] = (((flags >> 2) & 0x3) << 14) +% 0x06000000;
    abi.write32(rt.r[13], 5);
    rt.r[1] = 0;
    rt.r[2] = arg_x;
    rt.r[3] = arg_y;
    if (!abi.call(map.overlay.mapDrawLayerEntrySecondaryAbi, 0x0803F22D)) return;
    rt.r[0] = 1;
    rt.r[13] +%= 0x4;
    rt.recompReturn(saved_lr);
}

pub fn campaignUnlockBitSyncTailEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0803E9EE)) return;
    abi.fetches(3);
    rt.updateNz(rt.r[0]);
    campaignUnlockBitSyncVariantCAbi();
}

