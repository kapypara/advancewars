//! Lifted Advance Wars battle damage computation, combat overlays & turn phase helpers (`0x08022220..0x0802C4B4`).

const std = @import("std");
const state = @import("../state.zig");
const rt = @import("runtime");
const clusters = @import("../clusters.zig");
const link = @import("../link.zig");
const abi = @import("../abi.zig");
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
const pathfinding = @import("../pathfinding.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state_mod = @import("../state.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

const facade = @import("../battle.zig");
const shared = @import("shared.zig");


/// Return `0` when `battle_ui_state.sound_flag == 1`, else `1` (`0x0802D91C`).
pub fn menuIsSoundFlagOnNative() u8 {
    return if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.sound_flag_off) == 1) 0 else 1;
}


/// Menu predicate: `sound_flag == 1` (`0x0802D91C`).
pub fn menuIsSoundFlagOn() callconv(.c) void {
    if (!abi.enter(0x0802D91C)) return;
    rt.r[0] = menuIsSoundFlagOnNative();
    abi.retLr();
    return;
}


/// Return `0` when `battle_ui_state.sound_flag == 0`, else `1` (`0x0802D930`).
pub fn menuIsSoundFlagOffNative() u8 {
    return if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.sound_flag_off) == 0) 0 else 1;
}


/// Menu predicate: `sound_flag == 0` (`0x0802D930`).
pub fn menuIsSoundFlagOff() callconv(.c) void {
    if (!abi.enter(0x0802D930)) return;
    rt.r[0] = menuIsSoundFlagOffNative();
    abi.retLr();
    return;
}


/// Return `0` when `tile_info_table[map_id].u16_1E == 1`, else `1` (`0x0802D988`).
pub fn menuIsMapParam1ENot1Native() u8 {
    return if (shared.readCurrentMapParam1E() == 1) 0 else 1;
}


/// Menu predicate: `tile_info[map_id].u16_1E != 1` (`0x0802D988`).
pub fn menuIsMapParam1ENot1() callconv(.c) void {
    if (!abi.enter(0x0802D988)) return;
    rt.r[0] = menuIsMapParam1ENot1Native();
    abi.retLr();
    return;
}


/// Return `0` when active army CO power is ready and `co_powers_enabled` bit is set, else `1` (`0x0802D9AC`).
pub fn menuCanUseCoPowerNative() u8 {
    const ready = co.isCoPowerReadyNative(mem.readU8(types.addr.active_cursor_state));
    const enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_powers_enabled_off);
    return if ((ready & enabled) != 0) 0 else 1;
}


/// Menu predicate: CO Power usable (`0x0802D9AC`).
pub fn menuCanUseCoPower() callconv(.c) void {
    if (!abi.enter(0x0802D9AC)) return;
    rt.r[0] = menuCanUseCoPowerNative();
    abi.retLr();
    return;
}


/// Cycle `battle_ui_state.mode_flag_09` (`0..3`), invoke preview callback in `0x0808_1A34`, refresh menu & record summary (`0x0802DF58`).
pub fn cycleBattleAnimModeAndPreviewNative(arg0: u8, arg1: u8, arg2: u8) void {
    const mode_addr = types.addr.battle_ui_state +% types.BattleUiState.mode_flag_09_off;
    const next_raw = mem.readU8(mode_addr) +% 1;
    const mode: u8 = if (next_raw > 3) 0 else next_raw;
    mem.writeU8(mode_addr, mode);

    const fn_ptr = mem.readU32(types.addr.battle_anim_mode_preview_fns +% (@as(u32, mode) << 2));
    const preview_fn = dispatch.recompLookupFn(fn_ptr) orelse
        @panic("battle: anim mode preview fn missing from dispatch.bx_table");
    rt.r[0] = arg0;
    rt.r[1] = arg1;
    rt.r[2] = arg2;
    _ = shared.callAbiPreservingLr(preview_fn, 0x0802DF99);
    _ = shared.callAbiPreservingLr(state.init.stateBuildWindowMenuPanelAAbi, 0x0802DF9D);
    mem.writeU16(types.addr.result_summary_buf +% 0x1A, mode);
}


/// Cycle battle anim mode and preview (`0x0802DF58`).
pub fn cycleBattleAnimModeAndPreview() callconv(.c) void {
    if (!abi.enter(0x0802DF58)) return;
    cycleBattleAnimModeAndPreviewNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]));
    abi.retLr();
    return;
}


/// Toggle `battle_ui_state.sound_flag` (`0 <-> 1`), mute or start active army CO BGM, and refresh menu (`0x0802DFB8`).
pub fn toggleBattleSoundFlagAndRefreshNative() void {
    const flag_addr = types.addr.battle_ui_state +% types.BattleUiState.sound_flag_off;
    const next: u8 = 1 -% mem.readU8(flag_addr);
    mem.writeU8(flag_addr, next);
    if (next == 0) {
        _ = shared.callAbiPreservingLr(sound.startWarRoomMusicProcAbi, 0x0802DFD9);
    } else if (next == 1) {
        rt.r[0] = mem.readU8(types.addr.active_cursor_state);
        _ = shared.callAbiPreservingLr(co.coThemeBgmTriggerAbi, 0x0802DFE3);
    }
    _ = shared.callAbiPreservingLr(state.init.stateBuildWindowMenuPanelAAbi, 0x0802DFE7);
}


/// Toggle battle sound flag and refresh menu (`0x0802DFB8`).
pub fn toggleBattleSoundFlagAndRefresh() callconv(.c) void {
    if (!abi.enter(0x0802DFB8)) return;
    toggleBattleSoundFlagAndRefreshNative();
    abi.retLr();
    return;
}


/// Finish unit wait/turn advance, record RNG seed, notify replay/link if active, and refresh active army (`0x0802E04C`).
pub fn finishUnitActionWaitAndAdvanceNative() void {
    _ = shared.callAbiPreservingLr(proc.procScriptDispatchHandleAbi, 0x0802E053);
    mem.writeU32(types.addr.action_cmd_packet_buf +% 8, mem.readU32(types.addr.rng_seed));
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = 0xE;
        rt.r[1] = 0;
        rt.r[2] = mem.readU8(types.addr.active_cursor_state);
        rt.r[3] = 0;
        _ = shared.callAbiPreservingLr(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802E073);
    }
    rt.r[0] = mem.readU8(types.addr.active_cursor_state);
    _ = shared.callAbiPreservingLr(unit.overlay.unitClearByte24AndRefreshAbi, 0x0802E07B);
    _ = shared.callAbiPreservingLr(unit.overlay.unitMapOverlayRefreshAbi, 0x0802E07F);
}


/// Finish unit wait action and advance turn (`0x0802E04C`).
pub fn finishUnitActionWaitAndAdvance() callconv(.c) void {
    if (!abi.enter(0x0802E04C)) return;
    finishUnitActionWaitAndAdvanceNative();
    abi.retLr();
    return;
}


/// Menu callback: open battle status screen when `(key_flags & 2) == 0` (`0x0802E094`).
pub fn openBattleStatusMenuCallbackNative(key_flags: u8) void {
    if ((key_flags & 2) != 0) return;
    _ = shared.callAbiPreservingLr(state.init.stateReadLinkFxPanelStateAbi, 0x0802E0A7);
    _ = shared.callAbiPreservingLr(proc.procScriptDispatchHandleAbi, 0x0802E0AB);
    _ = shared.callAbiPreservingLr(turn.missions.enterTurnPhase17, 0x0802E0AF);
    _ = shared.callAbiPreservingLr(ui.screens.uiSpawnProc46DFCAbi, 0x0802E0B3);
}


/// Open battle status menu callback (`0x0802E094`).
pub fn openBattleStatusMenuCallback() callconv(.c) void {
    if (!abi.enter(0x0802E094)) return;
    openBattleStatusMenuCallbackNative(@truncate(rt.r[2]));
    abi.retLr();
    return;
}


/// Execute End Turn action: dismiss overlay, advance weather/units, and send replay/link weather packet if active (`0x0802E0B8`).
pub fn executeEndTurnActionNative() void {
    _ = shared.callAbiPreservingLr(proc.procScriptDispatchHandleAbi, 0x0802E0BF);
    unit.records.advanceTurnWeatherAndResetUnitsNative();
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.pending_weather_off);
        _ = shared.callAbiPreservingLr(turn.missions.sendWeatherActionPacket, 0x0802E0D9);
    }
}


/// Execute end turn action (`0x0802E0B8`).
pub fn executeEndTurnAction() callconv(.c) void {
    if (!abi.enter(0x0802E0B8)) return;
    executeEndTurnActionNative();
    abi.retLr();
    return;
}


/// Cycle `battle_ui_state + 0x2C` (`0 -> 1 -> 2 -> 0`) and apply weather/UI mode graphics via `0x08035274` (`0x0802E0E0`).
pub fn cycleBattleUiMode2CNative() void {
    const mode_addr = types.addr.battle_ui_state +% types.BattleUiState.weather_off;
    const cur = mem.readU8(mode_addr);
    const next: u8 = if (cur <= 1) cur +% 1 else 0;
    mem.writeU8(mode_addr, next);
    rt.r[0] = mem.readU8(mode_addr);
    _ = shared.callAbiPreservingLr(turn.missions.loadWeatherTilesAndPalette, 0x0802E107);
}


/// Cycle battle UI mode `0x2C` (`0x0802E0E0`).
pub fn cycleBattleUiMode2C() callconv(.c) void {
    if (!abi.enter(0x0802E0E0)) return;
    cycleBattleUiMode2CNative();
    abi.retLr();
    return;
}


/// Menu callback: open battle options submenu when `(key_flags & 2) == 0` (`0x0802E10C`).
pub fn openBattleOptionsMenuCallbackNative(key_flags: u8) void {
    if ((key_flags & 2) != 0) return;
    _ = shared.callAbiPreservingLr(proc.procScriptDispatchHandleAbi, 0x0802E11F);
    _ = shared.callAbiPreservingLr(ui.screens.uiResolveText2C66CAbi, 0x0802E123);
}


/// Open battle options menu callback (`0x0802E10C`).
pub fn openBattleOptionsMenuCallback() callconv(.c) void {
    if (!abi.enter(0x0802E10C)) return;
    openBattleOptionsMenuCallbackNative(@truncate(rt.r[2]));
    abi.retLr();
    return;
}


/// Commit Wait menu action: mark done, commit active unit wait, restore move origin, and notify replay/link (`0x0802E148`).
pub fn commitMenuWaitActionNative() void {
    mem.writeU8(types.addr.action_menu_done_flag, 1);
    _ = shared.callAbiPreservingLr(proc.procScriptDispatchHandleAbi, 0x0802E155);
    unit.actions.saveUnitMoveOriginNative();
    unit.records.commitActiveUnitWaitActionNative();
    unit.actions.restoreUnitMoveOriginNative();
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        const dir_x = mem.readU8(types.addr.action_selected_dir_pair);
        const dir_y = mem.readU8(types.addr.action_selected_dir_pair +% 1);
        const unit_idx = mem.readU8(types.addr.selected_unit_idx);
        if (dir_x == 0 and dir_y == 0) {
            rt.r[0] = 2;
            rt.r[1] = unit_idx;
            rt.r[2] = 0;
            rt.r[3] = 0;
            _ = shared.callAbiPreservingLr(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802E189);
        } else {
            rt.r[0] = unit_idx;
            rt.r[1] = dir_x;
            rt.r[2] = dir_y;
            _ = shared.callAbiPreservingLr(unit.overlay.unitActionCommand7DispatchAbi, 0x0802E1A9);
        }
    }
}


/// Commit menu Wait action (`0x0802E148`).
pub fn commitMenuWaitAction() callconv(.c) void {
    if (!abi.enter(0x0802E148)) return;
    commitMenuWaitActionNative();
    abi.retLr();
    return;
}


/// Commit Capture menu action (`0x0802E1B0`).
pub fn commitMenuCaptureActionNative() void {
    mem.writeU8(types.addr.action_menu_done_flag, 1);
    _ = shared.callAbiPreservingLr(proc.procScriptDispatchHandleAbi, 0x0802E1BD);
    unit.actions.saveUnitMoveOriginNative();
    unit.actions.commitActiveUnitCaptureActionNative();
    unit.records.commitActiveUnitWaitActionNative();
    unit.actions.restoreUnitMoveOriginNative();
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = 3;
        rt.r[1] = mem.readU8(types.addr.selected_unit_idx);
        rt.r[2] = 0;
        rt.r[3] = 0;
        _ = shared.callAbiPreservingLr(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802E1E5);
    }
}


/// Commit menu Capture action (`0x0802E1B0`).
pub fn commitMenuCaptureAction() callconv(.c) void {
    if (!abi.enter(0x0802E1B0)) return;
    commitMenuCaptureActionNative();
    abi.retLr();
    return;
}


/// Commit Load menu action (`0x0802E1F4`).
pub fn commitMenuLoadActionNative() void {
    mem.writeU8(types.addr.action_menu_done_flag, 1);
    _ = shared.callAbiPreservingLr(proc.procScriptDispatchHandleAbi, 0x0802E201);
    unit.actions.saveUnitMoveOriginNative();
    unit.records.commitActiveUnitLoadActionNative();
    unit.records.commitActiveUnitWaitActionNative();
    unit.actions.restoreUnitMoveOriginNative();
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = 6;
        rt.r[1] = mem.readU8(types.addr.selected_unit_idx);
        rt.r[2] = 0;
        rt.r[3] = 0;
        _ = shared.callAbiPreservingLr(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802E229);
    }
}


/// Commit menu Load action (`0x0802E1F4`).
pub fn commitMenuLoadAction() callconv(.c) void {
    if (!abi.enter(0x0802E1F4)) return;
    commitMenuLoadActionNative();
    abi.retLr();
    return;
}


/// Commit Join menu action, consuming fuel pre-join in non-fog replay/link mode (`0x0802E238`).
pub fn commitMenuJoinActionNative() void {
    mem.writeU8(types.addr.action_menu_done_flag, 1);
    _ = shared.callAbiPreservingLr(proc.procScriptDispatchHandleAbi, 0x0802E245);
    const skip_fuel_addr = types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off;
    if (mem.readU8(skip_fuel_addr) != 0) {
        const fog_flag = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off);
        if (fog_flag == 0) {
            unit.records.consumeUnitFuelNative(mem.readU32(types.addr.active_unit_ptr), mem.readU8(types.addr.move_fuel_cost));
            mem.writeU8(types.addr.move_fuel_cost, fog_flag);
        }
        if (mem.readU8(skip_fuel_addr) != 0) {
            rt.r[0] = 9;
            rt.r[1] = mem.readU8(types.addr.selected_unit_idx);
            rt.r[2] = 0;
            rt.r[3] = 0;
            _ = shared.callAbiPreservingLr(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802E279);
        }
    }
    unit.actions.saveUnitMoveOriginNative();
    unit.records.executeUnitJoinNative();
    unit.records.commitActiveUnitWaitActionNative();
    unit.actions.restoreUnitMoveOriginNative();
}


/// Commit menu Join action (`0x0802E238`).
pub fn commitMenuJoinAction() callconv(.c) void {
    if (!abi.enter(0x0802E238)) return;
    commitMenuJoinActionNative();
    abi.retLr();
    return;
}


/// Start cargo slot 0 unload direction picker (`0x0802E2B4`).
pub fn startMenuUnloadSlot0Native() void {
    const dir0 = mem.readU8(types.addr.action_selected_dir_pair);
    mem.writeU8(types.addr.action_cursor_slot_0070, if (dir0 == 0) 0 else 1);
    rt.r[0] = 0;
    _ = shared.callAbiPreservingLr(unit.overlay.unitCaptureProcSpawnAbi, 0x0802E2DB);
    _ = shared.callAbiPreservingLr(proc.procScriptDispatchHandleAbi, 0x0802E2DF);
    _ = shared.callAbiPreservingLr(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802E2E3);
}


/// Start unload slot 0 (`0x0802E2B4`).
pub fn startMenuUnloadSlot0() callconv(.c) void {
    if (!abi.enter(0x0802E2B4)) return;
    startMenuUnloadSlot0Native();
    abi.retLr();
    return;
}


/// Commit Supply menu action (`0x0802E30C`).
pub fn commitMenuSupplyActionNative() void {
    mem.writeU8(types.addr.action_menu_done_flag, 1);
    _ = shared.callAbiPreservingLr(proc.procScriptDispatchHandleAbi, 0x0802E319);
    _ = shared.callAbiPreservingLr(facade.scene_ui.battleAiEnableOverlayBit20Abi, 0x0802E31D);
    unit.records.commitActiveUnitWaitActionNative();
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = 0xA;
        rt.r[1] = mem.readU8(types.addr.selected_unit_idx);
        rt.r[2] = 0;
        rt.r[3] = 0;
        _ = shared.callAbiPreservingLr(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802E339);
    }
}


/// Commit menu Supply action (`0x0802E30C`).
pub fn commitMenuSupplyAction() callconv(.c) void {
    if (!abi.enter(0x0802E30C)) return;
    commitMenuSupplyActionNative();
    abi.retLr();
    return;
}


/// Commit Hide / Surface submarine menu action (`0x0802E348`).
pub fn commitMenuHideOrSurfaceActionNative() void {
    mem.writeU8(types.addr.action_menu_done_flag, 1);
    _ = shared.callAbiPreservingLr(proc.procScriptDispatchHandleAbi, 0x0802E355);
    _ = shared.callAbiPreservingLr(facade.scene_ui.battleAiDisableOverlayBit20Abi, 0x0802E359);
    unit.records.commitActiveUnitWaitActionNative();
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = 0xB;
        rt.r[1] = mem.readU8(types.addr.selected_unit_idx);
        rt.r[2] = 0;
        rt.r[3] = 0;
        _ = shared.callAbiPreservingLr(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802E375);
    }
}


/// Commit menu Hide/Surface action (`0x0802E348`).
pub fn commitMenuHideOrSurfaceAction() callconv(.c) void {
    if (!abi.enter(0x0802E348)) return;
    commitMenuHideOrSurfaceActionNative();
    abi.retLr();
    return;
}


/// Commit Delete menu action: refund `(visual_hp * unit_cost) / 2` funds, destroy active unit & cargo, and refresh fog/map (`0x0802E384`).
pub fn commitMenuDeleteRefundActionNative() void {
    mem.writeU8(types.addr.action_menu_done_flag, 1);
    _ = shared.callAbiPreservingLr(proc.procScriptDispatchHandleAbi, 0x0802E391);
    const active_ptr = mem.readU32(types.addr.active_unit_ptr);
    const raw_hp: u8 = mem.readU8(active_ptr +% @offsetOf(types.UnitRecord, "hp_flags")) & 0x7F;
    const refund: u32 = if (raw_hp == 0) 0 else blk: {
        const vis_hp = bios.div(@as(i32, raw_hp) - 1, 10) + 1;
        const unit_type = mem.readU8(active_ptr +% @offsetOf(types.UnitRecord, "unit_type"));
        const unit_cost: i32 = @intCast(mem.readU16(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.repair_cost_1hp_off));
        break :blk @bitCast(@divTrunc(vis_hp *% unit_cost, 2));
    };
    unit.records.addArmyFundsNative(mem.readU16(types.addr.active_cursor_state), refund);
    unit.records.commitActiveUnitPostMoveFlagsNative();
    unit.actions.destroyUnitAndCargoNative(mem.readU8(types.addr.selected_unit_idx));
    map.cursor_fog.refreshMapFogAndDisplayNative();
}


/// Commit menu Delete refund action (`0x0802E384`).
pub fn commitMenuDeleteRefundAction() callconv(.c) void {
    if (!abi.enter(0x0802E384)) return;
    commitMenuDeleteRefundActionNative();
    abi.retLr();
    return;
}


/// Menu callback: mark attackable targets from `unit_move_target` and enter target selection when `(key_flags & 2) == 0` (`0x0802E43C`).
pub fn enterAttackTargetSelectCallbackNative(key_flags: u8) void {
    if ((key_flags & 2) != 0) return;
    map.terrain.fillReachabilityGridNative(0xFF);
    const tx = mem.readI16(types.addr.unit_move_target);
    const ty = mem.readI16(types.addr.unit_move_target +% 2);
    pathfinding.markUnitAttackableTargetsAtTileNative(tx, ty, mem.readU32(types.addr.active_unit_ptr));
    rt.r[0] = types.addr.attack_target_select_menu_def;
    rt.r[1] = 1;
    _ = shared.callAbiPreservingLr(proc.procSpawnRootAbi, 0x0802E46B);
    _ = shared.callAbiPreservingLr(proc.procScriptDispatchHandleAbi, 0x0802E46F);
    _ = shared.callAbiPreservingLr(map.overlay.mapConfigTacticalBlendMode2Abi, 0x0802E473);
    _ = shared.callAbiPreservingLr(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802E477);
}


/// Enter attack target select callback (`0x0802E43C`).
pub fn enterAttackTargetSelectCallback() callconv(.c) void {
    if (!abi.enter(0x0802E43C)) return;
    enterAttackTargetSelectCallbackNative(@truncate(rt.r[2]));
    abi.retLr();
    return;
}


/// Load battle menu action icon tiles (`0x0828_B71B` list) into BG2 char VRAM (`0x0600_2EA0`) (`0x0802E488`).
pub fn loadBattleMenuActionIconsNative() void {
    var i: u8 = 0;
    while (true) : (i +%= 1) {
        const icon_id = mem.readU8(types.addr.battle_menu_icon_id_list +% i);
        if (icon_id == 0xFF) break;
        const tile_idx: u32 = mem.readU16(types.addr.battle_menu_icon_gfx_table +% (@as(u32, icon_id) << 3));
        const src = types.addr.battle_menu_icon_tiles_rom +% (tile_idx << 5);
        const char_base = ((mem.readU32(types.addr.bg2_cnt_shadow) >> 2) & 0x3) << 14;
        const dst = char_base +% types.addr.vram_battle_menu_icons_dst +% (@as(u32, i) << 7);
        dma.cpuCopyAuto(src, dst, 0x80);
    }
}


/// Load battle menu action icons (`0x0802E488`).
pub fn loadBattleMenuActionIcons() callconv(.c) void {
    if (!abi.enter(0x0802E488)) return;
    loadBattleMenuActionIconsNative();
    abi.retLr();
    return;
}


/// Return battle popup window row (`0x10` if active menu proc's `+0x48` halfword > `0xF`, else `1`) (`0x0802E4E8`).
pub fn getBattlePopupWindowRowNative() u16 {
    rt.r[0] = types.addr.battle_popup_window_proc_def;
    _ = shared.callAbiPreservingLr(facade.fx.linkFxPanelStateReadAbi, 0x0802E4F1);
    const row_val = mem.readU16(rt.r[0] +% 0x48);
    return if (row_val > 0xF) 0x10 else 1;
}


/// Get battle popup window row (`0x0802E4E8`).
pub fn getBattlePopupWindowRow() callconv(.c) void {
    if (!abi.enter(0x0802E4E8)) return;
    rt.r[0] = getBattlePopupWindowRowNative();
    abi.retLr();
    return;
}


/// Populate `buy_menu_unit_list` (`0x0300_43E0`) and `buy_menu_unit_count` (`0x0300_0078`) for `domain_mask` (`0x0802E818`).
pub fn populateProductionBuyListNative(domain_mask: u8) void {
    var order_idx: u8 = 0;
    var out_count: u8 = 0;
    while (true) {
        const unit_type_s8 = mem.readI8(types.addr.production_unit_order_table +% order_idx);
        if (unit_type_s8 == -1) break;
        const unit_type: u8 = @bitCast(unit_type_s8);
        const stats = types.UnitStats.entryAddr(unit_type);
        if ((@as(u32, domain_mask) & mem.readU8(stats +% types.UnitStats.move_domain_off)) != 0) {
            const active_army = mem.readU16(types.addr.active_cursor_state);
            const entity_addr = mem.entitySlotAddr(mem.entityTableBase(), active_army);
            const base_cost: i32 = @intCast(mem.readU16(stats +% types.UnitStats.repair_cost_1hp_off));
            const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
            const co_off = types.CoPower.coOffset(mem.readU8(entity_addr +% @offsetOf(types.UnitEntity, "co_id")), co_enabled);
            const active_off = @as(u32, mem.readU8(entity_addr +% @offsetOf(types.UnitEntity, "active_flag"))) *% types.CoPower.power_active_stride;
            const mod_ptr = mem.readU32(types.addr.co_data_table +% co_off +% active_off +% types.CoPower.unit_mod_table_off +% (@as(u32, unit_type) << 2));
            const cost_delta: i32 = mem.readI16(mod_ptr);
            const scale_pct: i32 = @intCast(mem.readU8(types.addr.co_data_table +% co_off +% active_off +% types.CoPower.deploy_cost_scale_pct_off));
            const final_cost: u32 = @bitCast(math.divSigned32((base_cost +% cost_delta) *% scale_pct, 100) *% 10);
            const funds = mem.readU32(entity_addr +% @offsetOf(types.UnitEntity, "gold"));
            const entry_addr = types.addr.buy_menu_unit_list +% (@as(u32, out_count) << 2);
            mem.writeU8(entry_addr +% 1, if (funds >= final_cost) 0 else 2);
            mem.writeU8(entry_addr, unit_type);
            out_count +%= 1;
        }
        order_idx +%= 1;
    }
    mem.writeU16(types.addr.buy_menu_unit_count, out_count);
    mem.writeU8(types.addr.buy_menu_unit_list +% (@as(u32, out_count) << 2), 0);
}


/// Populate production buy list (`0x0802E818`).
pub fn populateProductionBuyList() callconv(.c) void {
    if (!abi.enter(0x0802E818)) return;
    populateProductionBuyListNative(@truncate(rt.r[0]));
    abi.retLr();
    return;
}


/// Open production buy menu for terrain at `(tx, ty)` using 5-arm switch (`0x0802E778`).
pub fn openProductionBuyMenuNative(tx: i16, ty: i16) void {
    const ws = mem.cameraStateAddr();
    const row_off = mem.readU16(ws +% types.MapWorkspace.row_table_off +% @as(u32, @bitCast(@as(i32, ty) << 1)));
    const cell: u32 = @bitCast(@as(i32, row_off) +% @as(i32, tx));
    const terrain_id = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F;
    const domain_mask: u8 = switch (terrain_id) {
        8, 14 => 0x07,
        10 => 0x10,
        11 => 0x20,
        18 => 0x08,
        else => 0x00,
    };
    populateProductionBuyListNative(domain_mask);
    rt.r[0] = types.addr.production_buy_menu_proc_def;
    rt.r[1] = 0;
    _ = shared.callAbiPreservingLr(proc.procSpawnRootAbi, 0x0802E809);
    _ = shared.callAbiPreservingLr(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802E80D);
}


/// Open production buy menu (`0x0802E778`).
pub fn openProductionBuyMenu() callconv(.c) void {
    if (!abi.enter(0x0802E778)) return;
    openProductionBuyMenuNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1]))));
    abi.retLr();
    return;
}


/// Open map action menu unless `stateLockCutsceneScriptAbi(0x11) == 2` (`0x0802E600`).
pub fn openMapOrUnitActionMenuNative() void {
    rt.r[0] = 0x11;
    _ = shared.callAbiPreservingLr(state.init.stateLockCutsceneScriptAbi, 0x0802E60B);
    if (rt.r[0] == 2) return;
    const col = shared.menuLeftOrRightColumn();
    _ = shared.callAbiPreservingLr(unit.overlay.unitMapOverlayRefreshAbi, 0x0802E62F);
    rt.r[0] = types.addr.map_action_menu_def;
    rt.r[1] = col;
    rt.r[2] = 1;
    rt.r[3] = 1;
    _ = shared.callAbiPreservingLr(map.overlay.mapPrepareTileWindowDefaultAbi, 0x0802E63B);
    _ = shared.callAbiPreservingLr(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802E63F);
}


/// Open map or unit action menu (`0x0802E600`).
pub fn openMapOrUnitActionMenu() callconv(.c) void {
    if (!abi.enter(0x0802E600)) return;
    openMapOrUnitActionMenuNative();
    abi.retLr();
    return;
}


/// Open battle submenu fallback (`0x08019A6C` + `0x08035220`) unless `stateLockCutsceneScriptAbi(0x11) == 2` (`0x0802E650`).
pub fn openBattleSubmenuFallbackNative() void {
    rt.r[0] = 0x11;
    _ = shared.callAbiPreservingLr(state.init.stateLockCutsceneScriptAbi, 0x0802E659);
    if (rt.r[0] == 2) return;
    _ = shared.callAbiPreservingLr(state.init.stateOpenDefaultFramedWindowAbi, 0x0802E661);
    _ = shared.callAbiPreservingLr(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802E665);
}


/// Open battle submenu fallback (`0x0802E650`).
pub fn openBattleSubmenuFallback() callconv(.c) void {
    if (!abi.enter(0x0802E650)) return;
    openBattleSubmenuFallbackNative();
    abi.retLr();
    return;
}


/// Open field options menu with initial cursor from `field_options_menu_cursor` (`0x0300_4890`) (`0x0802E668`).
pub fn openFieldOptionsMenuNative() void {
    const col = shared.menuLeftOrRightColumn();
    _ = shared.callAbiPreservingLr(unit.overlay.unitMapOverlayRefreshAbi, 0x0802E68F);
    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    abi.write32(rt.r[13], mem.readU16(types.addr.field_options_menu_cursor));
    rt.r[0] = types.addr.field_options_menu_def;
    rt.r[1] = col;
    rt.r[2] = 1;
    rt.r[3] = 1;
    _ = shared.callAbiPreservingLr(ui.screens.uiWidgetDraw5ArgAbi, 0x0802E6A1);
    _ = shared.callAbiPreservingLr(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802E6A5);
}


/// Open field options menu (`0x0802E668`).
pub fn openFieldOptionsMenu() callconv(.c) void {
    if (!abi.enter(0x0802E668)) return;
    openFieldOptionsMenuNative();
    abi.retLr();
    return;
}


/// Open CO command submenu with initial cursor from `co_command_menu_cursor` (`0x0300_447C`) (`0x0802E6BC`).
pub fn openCoCommandMenuNative() void {
    const col = shared.menuLeftOrRightColumn();
    _ = shared.callAbiPreservingLr(unit.overlay.unitMapOverlayRefreshAbi, 0x0802E6E3);
    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    abi.write32(rt.r[13], mem.readU16(types.addr.co_command_menu_cursor));
    rt.r[0] = types.addr.co_command_menu_def;
    rt.r[1] = col;
    rt.r[2] = 1;
    rt.r[3] = 1;
    _ = shared.callAbiPreservingLr(ui.screens.uiWidgetDraw5ArgAbi, 0x0802E6F5);
    _ = shared.callAbiPreservingLr(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802E6F9);
}


/// Open CO command menu (`0x0802E6BC`).
pub fn openCoCommandMenu() callconv(.c) void {
    if (!abi.enter(0x0802E6BC)) return;
    openCoCommandMenuNative();
    abi.retLr();
    return;
}


/// Open unit action menu (`0x0828_BA7C`) on left or right column (`0x0802E730`).
pub fn openUnitActionMenuNative() void {
    const col = shared.menuLeftOrRightColumn();
    _ = shared.callAbiPreservingLr(unit.overlay.unitMapOverlayRefreshAbi, 0x0802E755);
    rt.r[0] = types.addr.unit_action_menu_def;
    rt.r[1] = col;
    rt.r[2] = 1;
    rt.r[3] = 1;
    _ = shared.callAbiPreservingLr(map.overlay.mapPrepareTileWindowDefaultAbi, 0x0802E761);
    _ = shared.callAbiPreservingLr(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802E765);
}


/// Open unit action menu (`0x0802E730`).
pub fn openUnitActionMenu() callconv(.c) void {
    if (!abi.enter(0x0802E730)) return;
    openUnitActionMenuNative();
    abi.retLr();
    return;
}


/// Clear `bg2_reach_tilemap_buf` (`y = 5..18`, `x = 1..15`) to `0x0174` and mark display dirty (`0x0802E984`).
pub fn clearBuyMenuBgTilemapNative() void {
    var y: i16 = 5;
    while (y <= 0x12) : (y += 1) {
        const row_base: i32 = @as(i32, y) << 5;
        var x: i16 = 1;
        while (x <= 0xF) : (x += 1) {
            const tile_addr = types.addr.bg2_reach_tilemap_buf +% @as(u32, @bitCast((row_base +% @as(i32, x)) << 1));
            mem.writeU16(tile_addr, 0x0174);
        }
    }
    _ = shared.callAbiPreservingLr(proc.bg0OffsetShadowSetAbi, 0x0802E9BF);
}


/// Clear buy menu BG tilemap (`0x0802E984`).
pub fn clearBuyMenuBgTilemap() callconv(.c) void {
    if (!abi.enter(0x0802E984)) return;
    clearBuyMenuBgTilemapNative();
    abi.retLr();
    return;
}


/// Draw dimmed (`status == 2`) and affordable (`status == 0`) unit labels from `buy_menu_unit_list` (`0x0802E9C8`).
pub fn drawBuyMenuUnitLabelsNative() void {
    rt.r[0] = 0;
    _ = shared.callAbiPreservingLr(sprite_anim.spriteDescLoadSlotAAbi, 0x0802E9D1);
    var tile_off: u16 = @truncate(rt.r[0]);

    rt.r[0] = types.addr.buy_menu_dimmed_text_style;
    rt.r[1] = tile_off;
    rt.r[2] = 1;
    rt.r[3] = 1;
    _ = shared.callAbiPreservingLr(sprite_anim.winPrimarySlotRegisterAbi, 0x0802E9DF);
    tile_off = @truncate(rt.r[0]);

    if (mem.readU8(types.addr.buy_menu_unit_list) != 0) {
        var i: u16 = 0;
        while (true) {
            const entry_addr = types.addr.buy_menu_unit_list +% (@as(u32, i) << 2);
            if (mem.readU8(entry_addr +% 1) == 2) {
                const utype = mem.readU8(entry_addr);
                rt.r[0] = mem.readU32(types.UnitStats.entryAddr(utype));
                rt.r[1] = 1;
                rt.r[2] = 1;
                _ = shared.callAbiPreservingLr(sprite_anim.winGlyphSlotQueryAbi, 0x0802EA0F);
                tile_off = @truncate(rt.r[0]);
            }
            i +%= 1;
            if (mem.readU8(types.addr.buy_menu_unit_list +% (@as(u32, i) << 2)) == 0) break;
        }
    }

    rt.r[0] = types.addr.buy_menu_affordable_text_style;
    rt.r[1] = tile_off;
    rt.r[2] = 0;
    rt.r[3] = 0;
    _ = shared.callAbiPreservingLr(sprite_anim.winPrimarySlotRegisterAbi, 0x0802EA2D);

    if (mem.readU8(types.addr.buy_menu_unit_list) != 0) {
        var i: u16 = 0;
        while (true) {
            const entry_addr = types.addr.buy_menu_unit_list +% (@as(u32, i) << 2);
            if (mem.readU8(entry_addr +% 1) == 0) {
                const utype = mem.readU8(entry_addr);
                rt.r[0] = mem.readU32(types.UnitStats.entryAddr(utype));
                rt.r[1] = 0;
                rt.r[2] = 0;
                _ = shared.callAbiPreservingLr(sprite_anim.winGlyphSlotQueryAbi, 0x0802EA59);
            }
            i +%= 1;
            if (mem.readU8(types.addr.buy_menu_unit_list +% (@as(u32, i) << 2)) == 0) break;
        }
    }
}


/// Draw buy menu unit labels (`0x0802E9C8`).
pub fn drawBuyMenuUnitLabels() callconv(.c) void {
    if (!abi.enter(0x0802E9C8)) return;
    drawBuyMenuUnitLabelsNative();
    abi.retLr();
    return;
}


/// Draw up to 7 visible production buy menu rows starting at `scroll_top` (`0x0802EA80`).
pub fn drawBuyMenuVisibleRowsNative(scroll_top: i16) void {
    rt.r[13] -%= 0x10;
    defer rt.r[13] +%= 0x10;

    var row: u16 = 0;
    while (row <= 6) : (row +%= 1) {
        const list_idx: i32 = @as(i32, scroll_top) + @as(i32, row);
        const entry_addr = types.addr.buy_menu_unit_list +% @as(u32, @bitCast(list_idx << 2));
        const unit_type = mem.readU8(entry_addr);
        if (unit_type == 0) break;

        const status = mem.readU8(entry_addr +% 1);
        const palette_flag: u32 = if (status == 0) 0 else 1;
        const army_tile_base: u32 = if (status == 0) mem.readU16(types.addr.active_army_unit_base) else 0x100;

        const tile_y: i16 = @truncate((@as(i32, row) << 1) + 5);
        const stats = types.UnitStats.entryAddr(unit_type);
        const name_ptr = mem.readU32(stats);
        mem.writeU32(rt.r[13], 0x8000);
        mem.writeU32(rt.r[13] +% 4, palette_flag);
        rt.r[0] = 4;
        rt.r[1] = @bitCast(@as(i32, tile_y));
        rt.r[2] = types.addr.bg2_reach_tilemap_buf;
        rt.r[3] = name_ptr;
        _ = shared.callAbiPreservingLr(proc.winPanelDrawAndInitAbi, 0x0802EB01);

        const utype = mem.readU8(entry_addr);
        const utype_stats = types.UnitStats.entryAddr(utype);
        const base_cost: i32 = @intCast(mem.readU16(utype_stats +% types.UnitStats.repair_cost_1hp_off));
        const active_army = mem.readU16(types.addr.active_cursor_state);
        const entity_addr = mem.entitySlotAddr(mem.entityTableBase(), active_army);
        const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
        const co_off = types.CoPower.coOffset(mem.readU8(entity_addr +% @offsetOf(types.UnitEntity, "co_id")), co_enabled);
        const active_off = @as(u32, mem.readU8(entity_addr +% @offsetOf(types.UnitEntity, "active_flag"))) *% types.CoPower.power_active_stride;
        const mod_ptr = mem.readU32(types.addr.co_data_table +% co_off +% active_off +% types.CoPower.unit_mod_table_off +% (@as(u32, utype) << 2));
        const cost_delta: i32 = mem.readI16(mod_ptr);
        const scale_pct: i32 = @intCast(mem.readU8(types.addr.co_data_table +% co_off +% active_off +% types.CoPower.deploy_cost_scale_pct_off));
        const final_cost: u32 = @bitCast(math.divSigned32((base_cost +% cost_delta) *% scale_pct, 100) *% 10);

        mem.writeU32(rt.r[13], 0x8000);
        mem.writeU32(rt.r[13] +% 4, palette_flag);
        rt.r[0] = 0xE;
        rt.r[1] = @bitCast(@as(i32, tile_y));
        rt.r[2] = types.addr.bg2_reach_tilemap_buf;
        rt.r[3] = final_cost;
        _ = shared.callAbiPreservingLr(proc.winPanelBoundsSetAbi, 0x0802EBDF);

        const icon_utype = mem.readU8(entry_addr);
        mem.writeU32(rt.r[13], army_tile_base);
        mem.writeU32(rt.r[13] +% 4, 0);
        mem.writeU32(rt.r[13] +% 8, 0);
        rt.r[0] = types.addr.bg2_reach_tilemap_buf;
        rt.r[1] = 2;
        rt.r[2] = @as(u16, @bitCast(tile_y));
        rt.r[3] = icon_utype;
        _ = shared.callAbiPreservingLr(map.overlay.mapWritePackedTilemapDefaultAbi, 0x0802EC03);
    }
    _ = shared.callAbiPreservingLr(proc.bg0OffsetShadowSetAbi, 0x0802EC23);
}


/// Draw buy menu visible rows (`0x0802EA80`).
pub fn drawBuyMenuVisibleRows() callconv(.c) void {
    if (!abi.enter(0x0802EA80)) return;
    drawBuyMenuVisibleRowsNative(@bitCast(@as(u16, @truncate(rt.r[0]))));
    abi.retLr();
    return;
}


/// Adjust buy menu scroll offset (`proc+0x1E`), redraw visible rows, and refresh unit description (`0x0802ECDC`).
pub fn refreshBuyMenuScrollAndDescNative(proc_ptr: u32) void {
    const cursor = mem.readI16(proc_ptr +% 0x20);
    const scroll_top = mem.readI16(proc_ptr +% 0x1E);
    if (cursor == scroll_top and cursor > 0) {
        mem.writeU16(proc_ptr +% 0x1E, @bitCast(scroll_top -% 1));
    }
    const cursor2 = mem.readI16(proc_ptr +% 0x20);
    const scroll2 = mem.readI16(proc_ptr +% 0x1E);
    if (@as(i32, cursor2) == @as(i32, scroll2) + 6) {
        const total = mem.readI16(proc_ptr +% 0x22);
        if (@as(i32, scroll2) <= @as(i32, total) - 7) {
            mem.writeU16(proc_ptr +% 0x1E, @bitCast(scroll2 +% 1));
        }
    }
    clearBuyMenuBgTilemapNative();
    drawBuyMenuVisibleRowsNative(mem.readI16(proc_ptr +% 0x1E));
    const final_cursor = mem.readI16(proc_ptr +% 0x20);
    rt.r[0] = mem.readU8(types.addr.buy_menu_unit_list +% @as(u32, @bitCast(@as(i32, final_cursor) << 2)));
    _ = shared.callAbiPreservingLr(campaign.briefings.campaignOpenDefaultMissionCardAbi, 0x0802ED31);
}


/// Refresh buy menu scroll and unit description (`0x0802ECDC`).
pub fn refreshBuyMenuScrollAndDesc() callconv(.c) void {
    if (!abi.enter(0x0802ECDC)) return;
    refreshBuyMenuScrollAndDescNative(rt.r[0]);
    abi.retLr();
    return;
}


/// Step production buy menu proc: handle A purchase, B cancel, Up/Down scrolling, and scroll indicators (`0x0802ED3C`).
pub fn stepProductionBuyMenuProcNative() void {
    facade.damage.attachBattlePreviewModeProcNative(1);
    _ = shared.callAbiPreservingLr(proc.procTemplateIsRunningAbi, 0x0802ED49);
    if (@as(u8, @truncate(rt.r[0])) != 0) return;

    const proc_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const proc_ptr = types.addr.proc_table +% @as(u32, @bitCast(proc_idx *% @as(i32, types.proc_slot_stride)));
    const input_ptr = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    const new_keys = mem.readU16(input_ptr +% 4);

    if ((new_keys & 1) != 0) {
        const cursor: i32 = mem.readI16(proc_ptr +% 0x20);
        const entry_addr = types.addr.buy_menu_unit_list +% @as(u32, @bitCast(cursor << 2));
        if (mem.readU8(entry_addr +% 1) == 2) {
            rt.r[0] = 0x68;
            _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0802ED85);
            return;
        }
        rt.r[0] = 0x65;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0802ED9F);

        const utype = mem.readU8(types.addr.buy_menu_unit_list +% @as(u32, @bitCast(@as(i32, mem.readI16(proc_ptr +% 0x20)) << 2)));
        if (utype == 0x2B) {
            rt.r[0] = @as(u32, utype) +% 0x2A;
            _ = shared.callAbiPreservingLr(state.init.stateLockCutsceneScriptAbi, 0x0802EDB5);
            if (rt.r[0] == 2) return;
        }
        if (unit.records.allocArmyUnitSlotNative() == 0) {
            _ = shared.callAbiPreservingLr(facade.scene_ui.battleEnqueueMessageScriptAbi, 0x0802EDC7);
            return;
        }
        const sx = mem.readI16(types.addr.saved_cursor_tile);
        const sy = mem.readI16(types.addr.saved_cursor_tile +% 2);
        const spawn_utype: i16 = @intCast(mem.readU8(types.addr.buy_menu_unit_list +% @as(u32, @bitCast(@as(i32, mem.readI16(proc_ptr +% 0x20)) << 2))));
        _ = unit.actions.purchaseAndSpawnUnitAtTileNative(sx, sy, spawn_utype);
        mem.writeU16(types.addr.unit_move_target, @bitCast(sx));
        mem.writeU16(types.addr.unit_move_target +% 2, @bitCast(sy));
        if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
            const net_utype = mem.readU8(types.addr.buy_menu_unit_list +% @as(u32, @bitCast(@as(i32, mem.readI16(proc_ptr +% 0x20)) << 2)));
            rt.r[0] = 1;
            rt.r[1] = net_utype;
            rt.r[2] = 0;
            rt.r[3] = 0;
            _ = shared.callAbiPreservingLr(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802EE05);
        }
    }

    const input_ptr2 = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    const new_keys2 = mem.readU16(input_ptr2 +% 4);
    if ((new_keys2 & 2) != 0) {
        rt.r[0] = 0x66;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0802EE19);
    }

    const input_ptr3 = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    if ((mem.readU16(input_ptr3 +% 4) & 3) != 0) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x0802EE2D);
        clearBuyMenuBgTilemapNative();
        _ = shared.callAbiPreservingLr(campaign.briefings.campaignSpawnChildProcsPairAbi, 0x0802EE35);
        return;
    }

    if ((mem.readU16(input_ptr3 +% 2) & 0x80) != 0) {
        const cur = mem.readI16(proc_ptr +% 0x20);
        const max_idx = mem.readI16(proc_ptr +% 0x22);
        if (cur < max_idx) {
            mem.writeU16(proc_ptr +% 0x20, @bitCast(cur +% 1));
            refreshBuyMenuScrollAndDescNative(proc_ptr);
            rt.r[0] = 0x67;
            _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0802EE75);
        }
    }

    const input_ptr4 = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    if ((mem.readU16(input_ptr4 +% 2) & 0x40) != 0) {
        const cur = mem.readI16(proc_ptr +% 0x20);
        if (cur > 0) {
            mem.writeU16(proc_ptr +% 0x20, @bitCast(cur -% 1));
            refreshBuyMenuScrollAndDescNative(proc_ptr);
            rt.r[0] = 0x67;
            _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0802EE9D);
        }
    }

    mem.writeU16(types.addr.cursor_tile_x, 1);
    const row_y: u16 = mem.readU16(proc_ptr +% 0x20) -% mem.readU16(proc_ptr +% 0x1E) +% 2;
    mem.writeU16(types.addr.cursor_tile_x +% 2, row_y);
    const px_y: i16 = @truncate(@as(i32, @as(i16, @bitCast(row_y))) *% 16 +% 8);
    rt.r[0] = 0x10;
    rt.r[1] = @bitCast(@as(i32, px_y));
    rt.r[2] = 3;
    _ = shared.callAbiPreservingLr(ui.dialogs.uiDlgBgTileSetup4Abi, 0x0802EEBD);

    if (mem.readI16(proc_ptr +% 0x1E) != 0) {
        rt.r[0] = 0x44;
        rt.r[1] = 0x2A;
        rt.r[2] = 4;
        _ = shared.callAbiPreservingLr(map.overlay.mapSpawnJitteredParticleAbi, 0x0802EECF);
    }
    if (@as(i32, mem.readI16(proc_ptr +% 0x1E)) + 7 < @as(i32, mem.readI16(types.addr.buy_menu_unit_count))) {
        rt.r[0] = 0x44;
        rt.r[1] = 0x96;
        rt.r[2] = 5;
        _ = shared.callAbiPreservingLr(map.overlay.mapSpawnJitteredParticleAbi, 0x0802EEE9);
    }
}


/// Step production buy menu proc (`0x0802ED3C`).
pub fn stepProductionBuyMenuProc() callconv(.c) void {
    if (!abi.enter(0x0802ED3C)) return;
    stepProductionBuyMenuProcNative();
    abi.retLr();
    return;
}


/// Clear and populate `bg_tilemap_buffer` (`0x0201_3340`) for tile info display and mark BG dirty (`0x0802F384`).
pub fn initBattleBgTilemapBufferNative() void {
    shared.initBattleTilemapBufferHelper(types.addr.bg_tilemap_buffer);
    _ = shared.callAbiPreservingLr(proc.bg1OffsetShadowSetAbi, 0x0802F489);
}


/// Init battle BG tilemap buffer (`0x0802F384`).
pub fn initBattleBgTilemapBuffer() callconv(.c) void {
    if (!abi.enter(0x0802F384)) return;
    initBattleBgTilemapBufferNative();
    abi.retLr();
    return;
}


/// Clear and populate `bg2_reach_tilemap_buf` (`0x0201_2B40`) for tile info display and mark display dirty (`0x0802F4A4`).
pub fn initBattleBg2ReachTilemapBufferNative() void {
    shared.initBattleTilemapBufferHelper(types.addr.bg2_reach_tilemap_buf);
    _ = shared.callAbiPreservingLr(proc.bg0OffsetShadowSetAbi, 0x0802F5A9);
}


/// Init battle BG2 reach tilemap buffer (`0x0802F4A4`).
pub fn initBattleBg2ReachTilemapBuffer() callconv(.c) void {
    if (!abi.enter(0x0802F4A4)) return;
    initBattleBg2ReachTilemapBufferNative();
    abi.retLr();
    return;
}


/// Return true if camera and pixel cursor are both 16px tile-aligned (`0x0802EF2C`).
pub fn isCameraAndCursorTileAlignedNative() bool {
    const cam_flags = mem.readU16(mem.cameraStateAddr() +% types.CameraState.flags_10_off);
    if ((cam_flags & 0xF) != 0) return false;
    const cursor_xy_px = mem.readU32(types.addr.cursor_x_px);
    return (cursor_xy_px & 0x000F_000F) == 0;
}


/// Check camera and cursor tile alignment (`0x0802EF2C`).
pub fn isCameraAndCursorTileAligned() callconv(.c) void {
    if (!abi.enter(0x0802EF2C)) return;
    rt.r[0] = @intFromBool(isCameraAndCursorTileAlignedNative());
    abi.retLr();
    return;
}


/// Start B-button enemy attack range preview for unit at `(tx, ty)`, or open info via `0x0802F634` if empty (`0x0802F648`).
pub fn startEnemyAttackRangePreviewNative(tx: i16, ty: i16) bool {
    const ws = mem.cameraStateAddr();
    const row_off = mem.readU16(ws +% types.MapWorkspace.row_table_off +% @as(u32, @bitCast(@as(i32, ty) << 1)));
    const cell: u32 = @bitCast(@as(i32, row_off) +% @as(i32, tx));
    const unit_idx = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
    mem.writeU8(types.addr.selected_unit_idx, unit_idx);
    const sel_idx = mem.readU8(types.addr.selected_unit_idx);
    const unit_ptr = mem.unitRecordAddr(mem.unitListBase(), sel_idx);
    mem.writeU32(types.addr.active_unit_ptr, unit_ptr);

    if (unit_idx == 0) {
        _ = shared.callAbiPreservingLr(facade.scene_ui.battleSetBlendMode3AndPhase8Abi, 0x0802F69F);
        return true;
    }

    const can_direct = co.canDirectUnitFireNative(unit_ptr);
    const can_indirect = co.canIndirectUnitFireNative(mem.readU32(types.addr.active_unit_ptr));
    if (!can_direct and !can_indirect) {
        rt.r[0] = 0x68;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0802F6D9);
        return false;
    }

    pathfinding.bindReachabilityGridNative(mem.cameraStateAddr() +% types.MapWorkspace.ai_reach_layer_off);
    rt.r[0] = mem.readU32(types.addr.active_unit_ptr);
    _ = shared.callAbiPreservingLr(turn.missions.bindUnitToAnimSlot, 0x0802F6F3);
    _ = shared.callAbiPreservingLr(ui.dialogs.uiDlgBgTileSetup5Abi, 0x0802F6F7);
    map.cursor_fog.refreshMapFogAndDisplayNative();

    if (can_direct) {
        const army_slot: u16 = @as(u16, mem.readU8(types.addr.selected_unit_idx) >> 6) +% 1;
        mem.writeU16(types.addr.active_army_slot_4870, army_slot);
        pathfinding.computeUnitReachableTilesNative(mem.readU32(types.addr.active_unit_ptr));
        mem.writeU16(types.addr.active_army_slot_4870, mem.readU16(types.addr.active_cursor_state));

        const row_ptr_addr = types.addr.reachability_rows +% @as(u32, @bitCast(@as(i32, ty) << 2));
        mem.writeU8(mem.readU32(row_ptr_addr) +% @as(u32, @bitCast(@as(i32, tx))), 0);
        pathfinding.markReachableTileBorderRingNative();
        mem.writeU8(mem.readU32(row_ptr_addr) +% @as(u32, @bitCast(@as(i32, tx))), 0xFF);
    }

    if (can_indirect) {
        if (!can_direct) {
            map.terrain.fillReachabilityGridNative(0xFF);
        }
        const active_u = mem.readU32(types.addr.active_unit_ptr);
        const ux: i16 = @intCast(mem.readU8(active_u +% 2));
        const uy: i16 = @intCast(mem.readU8(active_u +% 3));
        pathfinding.markUnitAttackRangeSignedNative(ux, uy, active_u);
        if (can_direct) {
            const row_ty = mem.readU32(types.addr.reachability_rows +% @as(u32, @bitCast(@as(i32, ty) << 2)));
            mem.writeU8(row_ty +% @as(u32, @bitCast(@as(i32, tx))) -% 1, 0);
            mem.writeU8(row_ty +% @as(u32, @bitCast(@as(i32, tx) +% 1)), 0);
            const row_up = mem.readU32(types.addr.reachability_rows +% @as(u32, @bitCast((@as(i32, ty) -% 1) << 2)));
            mem.writeU8(row_up +% @as(u32, @bitCast(@as(i32, tx))), 0);
            const row_dn = mem.readU32(types.addr.reachability_rows +% @as(u32, @bitCast((@as(i32, ty) +% 1) << 2)));
            mem.writeU8(row_dn +% @as(u32, @bitCast(@as(i32, tx))), 0);
        }
    }

    map.cursor_fog.showReachabilityOverlayNative(@as(u16, @bitCast(tx)), @as(u16, @bitCast(ty)), 1);
    mem.writeU16(types.addr.battle_substate, 6);
    rt.r[0] = 0x69;
    _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0802F7B3);
    return true;
}


/// Start enemy attack range preview (`0x0802F648`).
pub fn startEnemyAttackRangePreview() callconv(.c) void {
    if (!abi.enter(0x0802F648)) return;
    rt.r[0] = @intFromBool(startEnemyAttackRangePreviewNative(
        @bitCast(@as(u16, @truncate(rt.r[0]))),
        @bitCast(@as(u16, @truncate(rt.r[1]))),
    ));
    abi.retLr();
    return;
}


/// Check if the active unit can stop at `(tx, ty)` (reachable <= `0x78` and empty, joinable, or loadable) (`0x0802FA70`).
pub fn canActiveUnitStopAtTileNative(tx: i16, ty: i16) bool {
    const ws = mem.cameraStateAddr();
    const row_off = mem.readU16(ws +% types.MapWorkspace.row_table_off +% @as(u32, @bitCast(@as(i32, ty) << 1)));
    const cell: u32 = @bitCast(@as(i32, row_off) +% @as(i32, tx));
    const occ_idx = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
    const occ_ptr = mem.unitRecordAddr(mem.unitListBase(), occ_idx);

    const sel_army_bits: u32 = mem.readU8(types.addr.selected_unit_idx) & 0xC0;
    const active_base: u32 = mem.readU16(types.addr.active_army_unit_base);
    if (sel_army_bits != active_base) return false;

    const reach_row = mem.readU32(types.addr.reachability_rows +% @as(u32, @bitCast(@as(i32, ty) << 2)));
    const reach_cost = mem.readU8(reach_row +% @as(u32, @bitCast(@as(i32, tx))));
    if (reach_cost > 0x78) return false;

    if (occ_idx == 0) return true;
    if ((@as(u32, occ_idx) & 0xC0) != sel_army_bits) return false;

    const active_ptr = mem.readU32(types.addr.active_unit_ptr);
    if (unit.records.canJoinUnitsNative(active_ptr, occ_ptr)) return true;
    return map.terrain.canActiveUnitLoadAtTileNative(tx, ty) == 1;
}


/// Check if active unit can stop at tile (`0x0802FA70`).
pub fn canActiveUnitStopAtTile() callconv(.c) void {
    if (!abi.enter(0x0802FA70)) return;
    rt.r[0] = @intFromBool(canActiveUnitStopAtTileNative(
        @bitCast(@as(u16, @truncate(rt.r[0]))),
        @bitCast(@as(u16, @truncate(rt.r[1]))),
    ));
    abi.retLr();
    return;
}


/// Walk `path_buf` from `(tx, ty)`; if a fog-hidden enemy blocks a step, truncate with `[0xA, mode]`, update `unit_move_target` & `move_fuel_cost`, and return true (`0x0802FB14`).
pub fn validateAndTruncatePathNative(tx: u16, ty: u16, path_buf: u32, mode: u8) bool {
    var ptr = path_buf;
    var prev_x = tx;
    var prev_y = ty;
    var cur_x = tx;
    var cur_y = ty;

    const first_step = mem.readI8(ptr);
    if (first_step == 4 or first_step == -1) return false;

    const entity_base = mem.entityTableBase();
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const active_team = mem.readU8(mem.entitySlotAddr(entity_base, active_army) +% @offsetOf(types.UnitEntity, "team_id"));

    while (true) {
        const step = mem.readI8(ptr);
        switch (step) {
            0 => cur_x -%= 1,
            1 => cur_x +%= 1,
            2 => cur_y +%= 1,
            3 => cur_y -%= 1,
            else => {},
        }

        const cur_xs: i16 = @bitCast(cur_x);
        const cur_ys: i16 = @bitCast(cur_y);
        const ws = mem.cameraStateAddr();
        const row_off = mem.readU16(ws +% types.MapWorkspace.row_table_off +% @as(u32, @bitCast(@as(i32, cur_ys) << 1)));
        const cell: u32 = @bitCast(@as(i32, row_off) +% @as(i32, cur_xs));
        const occ_idx = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell));

        if (occ_idx != 0) {
            const occ_army_slot: u32 = @as(u32, occ_idx >> 6) +% 1;
            const occ_team = mem.readU8(mem.entitySlotAddr(entity_base, occ_army_slot) +% @offsetOf(types.UnitEntity, "team_id"));
            if (occ_team != active_team) {
                mem.writeU8(ptr, 0xA);
                mem.writeU8(ptr +% 1, mode);
                mem.writeU16(types.addr.unit_move_target, prev_x);
                mem.writeU16(types.addr.unit_move_target +% 2, prev_y);
                const prev_xs: i16 = @bitCast(prev_x);
                const prev_ys: i16 = @bitCast(prev_y);
                const reach_row = mem.readU32(types.addr.reachability_rows +% @as(u32, @bitCast(@as(i32, prev_ys) << 2)));
                const cost = mem.readU8(reach_row +% @as(u32, @bitCast(@as(i32, prev_xs))));
                mem.writeU8(types.addr.move_fuel_cost, cost);
                return true;
            }
        }

        prev_x = cur_x;
        prev_y = cur_y;
        ptr +%= 1;
        const next_step = mem.readI8(ptr);
        if (next_step == 4 or next_step == -1) return false;
    }
}


/// Validate and truncate path (`0x0802FB14`).
pub fn validateAndTruncatePath() callconv(.c) void {
    if (!abi.enter(0x0802FB14)) return;
    rt.r[0] = @intFromBool(validateAndTruncatePathNative(
        @truncate(rt.r[0]),
        @truncate(rt.r[1]),
        rt.r[2],
        @truncate(rt.r[3]),
    ));
    abi.retLr();
    return;
}


/// Confirm unit move path to `(tx, ty)`, build path, validate traps, consume fuel, and advance `battle_substate` (`3` or `5`) (`0x0802F94C`).
pub fn confirmUnitMovePathNative(tx: i16, ty: i16) void {
    if (!canActiveUnitStopAtTileNative(tx, ty)) {
        rt.r[0] = 0x68;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0802F96B);
        return;
    }

    _ = shared.callAbiPreservingLr(map.overlay.mapClearOverlaysAndFocusAbi, 0x0802F971);
    const active_u = mem.readU32(types.addr.active_unit_ptr);
    mem.writeU16(types.addr.unit_move_origin, mem.readU8(active_u +% 2));
    mem.writeU16(types.addr.unit_move_origin +% 2, mem.readU8(active_u +% 3));
    mem.writeU16(types.addr.unit_move_target, @bitCast(tx));
    mem.writeU16(types.addr.unit_move_target +% 2, @bitCast(ty));
    mem.writeU8(types.addr.action_menu_done_flag, 0);
    mem.writeU16(types.addr.battle_substate, 3);

    if (mem.readU32(types.addr.unit_move_origin) == mem.readU32(types.addr.unit_move_target)) return;

    _ = shared.callAbiPreservingLr(campaign.flow.exportMovePathToStepBuf, 0x0802F99D);
    const ox = mem.readU16(types.addr.unit_move_origin);
    const oy = mem.readU16(types.addr.unit_move_origin +% 2);
    if (validateAndTruncatePathNative(ox, oy, types.addr.path_step_buf, 4)) {
        mem.writeU16(types.addr.battle_substate, 5);
    }
    unit.records.consumeActiveUnitMoveFuelNative();
}


/// Confirm unit move path (`0x0802F94C`).
pub fn confirmUnitMovePath() callconv(.c) void {
    if (!abi.enter(0x0802F94C)) return;
    confirmUnitMovePathNative(
        @bitCast(@as(u16, @truncate(rt.r[0]))),
        @bitCast(@as(u16, @truncate(rt.r[1]))),
    );
    abi.retLr();
    return;
}


/// Select tile or unit at `(tx, ty)`: open production buy menu, map/unit action menu, or compute reachability (`0x0802F7E4`).
pub fn selectTileOrUnitOnMapNative(tx: i16, ty: i16) void {
    rt.r[0] = 0;
    _ = shared.callAbiPreservingLr(unit.overlay.unitBgVramTilesUploadAbi, 0x0802F803);
    mem.writeU8(types.addr.ai_turn_active_flag, 0);
    mem.writeU8(types.addr.action_selected_dir_pair, 0);
    mem.writeU8(types.addr.action_selected_dir_pair +% 1, 0);
    mem.writeU8(types.addr.action_cursor_slot_0070, 0);

    const ws = mem.cameraStateAddr();
    const row_off = mem.readU16(ws +% types.MapWorkspace.row_table_off +% @as(u32, @bitCast(@as(i32, ty) << 1)));
    const cell: u32 = @bitCast(@as(i32, row_off) +% @as(i32, tx));
    const unit_idx = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
    mem.writeU8(types.addr.selected_unit_idx, unit_idx);
    const sel_idx = mem.readU8(types.addr.selected_unit_idx);
    const unit_ptr = mem.unitRecordAddr(mem.unitListBase(), sel_idx);
    mem.writeU32(types.addr.active_unit_ptr, unit_ptr);

    if (map.cursor_fog.isTileOwnedBaseOrAirportOrPortNative(tx, ty) != 0) {
        rt.r[0] = 0xE;
        _ = shared.callAbiPreservingLr(state.init.stateLockCutsceneScriptAbi, 0x0802F869);
        if (rt.r[0] == 2) return;
        openProductionBuyMenuNative(tx, ty);
        return;
    }

    const ws2 = mem.cameraStateAddr();
    const row_off2 = mem.readU16(ws2 +% types.MapWorkspace.row_table_off +% @as(u32, @bitCast(@as(i32, ty) << 1)));
    const cell2: u32 = @bitCast(@as(i32, row_off2) +% @as(i32, tx));
    if (mem.readU8(types.MapWorkspace.tileAddrU8(ws2, types.MapWorkspace.unit_layer_off, cell2)) == 0) {
        openMapOrUnitActionMenuNative();
        return;
    }

    const active_u = mem.readU32(types.addr.active_unit_ptr);
    if ((mem.readU8(active_u +% 1) & 1) != 0) {
        openMapOrUnitActionMenuNative();
        return;
    }

    rt.r[0] = 0x2C;
    _ = shared.callAbiPreservingLr(state.init.stateLockCutsceneScriptAbi, 0x0802F8CF);
    if (rt.r[0] == 2) return;

    mem.writeU8(types.addr.path_step_buf, 4);
    rt.r[0] = mem.readU32(types.addr.active_unit_ptr);
    _ = shared.callAbiPreservingLr(turn.missions.bindUnitToAnimSlot, 0x0802F8DF);
    map.cursor_fog.configWeatherFogBlendRegsNative();
    map.cursor_fog.refreshMapFogAndDisplayNative();

    const army_slot: u16 = @as(u16, mem.readU8(types.addr.selected_unit_idx) >> 6) +% 1;
    mem.writeU16(types.addr.active_army_slot_4870, army_slot);
    pathfinding.bindReachabilityGridNative(mem.cameraStateAddr() +% types.MapWorkspace.ai_reach_layer_off);
    pathfinding.computeUnitReachableTilesNative(mem.readU32(types.addr.active_unit_ptr));
    mem.writeU16(types.addr.active_army_slot_4870, mem.readU16(types.addr.active_cursor_state));
    map.cursor_fog.showReachabilityOverlayNative(@as(u16, @bitCast(tx)), @as(u16, @bitCast(ty)), 0);
    mem.writeU16(types.addr.battle_substate, 1);
    _ = shared.callAbiPreservingLr(campaign.world_map.campaignFlowRouteDmaSetupAbi, 0x0802F921);
    rt.r[0] = 0x69;
    _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0802F927);
}


/// Select tile or unit on map (`0x0802F7E4`).
pub fn selectTileOrUnitOnMap() callconv(.c) void {
    if (!abi.enter(0x0802F7E4)) return;
    selectTileOrUnitOnMapNative(
        @bitCast(@as(u16, @truncate(rt.r[0]))),
        @bitCast(@as(u16, @truncate(rt.r[1]))),
    );
    abi.retLr();
    return;
}


/// Map-battle substate `0` (idle cursor/camera): handle Start, Select, R, L, A, B, and HUD overlay (`0x0802EFE8`).
pub fn stepBattleIdleStateNative() void {
    map.cursor_fog.stepCameraTargetTowardsGoalNative();
    map.cursor_fog.stepPlayerDpadCursorNative();
    map.cursor_fog.updateCameraFollowCursorNative();
    rt.r[0] = 0;
    _ = shared.callAbiPreservingLr(map.overlay.mapPanCameraTowardsCursorAbi, 0x0802EFFD);

    if (isCameraAndCursorTileAlignedNative()) {
        const input_ptr = mem.readU32(types.addr.ai_input_state_ptr_31b4);
        const new_keys = mem.readU16(input_ptr +% 4);

        if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.game_mode_off) != 0) {
            if ((new_keys & 0x8) != 0) {
                _ = shared.callAbiPreservingLr(facade.scene_ui.battlePlayCancelAndCloseSubmenuAbi, 0x0802F023);
                return;
            }
            if ((new_keys & 0x4) != 0) {
                rt.r[0] = 0;
                _ = shared.callAbiPreservingLr(unit.overlay.unitBgVramTilesUploadAbi, 0x0802F03B);
                openMapOrUnitActionMenuNative();
                return;
            }
        }

        if ((new_keys & 0x100) != 0) {
            const ws = mem.cameraStateAddr();
            const cx = mem.readU16(types.addr.cursor_tile_x);
            const cy = mem.readU16(types.addr.cursor_tile_y);
            const row_off = mem.readU16(ws +% types.MapWorkspace.row_table_off +% (@as(u32, cy) << 1));
            const cell = @as(u32, row_off) +% cx;
            if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell)) != 0) {
                rt.r[0] = 0xD;
                _ = shared.callAbiPreservingLr(state.init.stateLockCutsceneScriptAbi, 0x0802F075);
                if (rt.r[0] == 2) return;
                rt.r[0] = 0;
                _ = shared.callAbiPreservingLr(unit.overlay.unitBgVramTilesUploadAbi, 0x0802F081);
                const ws2 = mem.cameraStateAddr();
                const cx2 = mem.readU16(types.addr.cursor_tile_x);
                const cy2 = mem.readU16(types.addr.cursor_tile_y);
                const row_off2 = mem.readU16(ws2 +% types.MapWorkspace.row_table_off +% (@as(u32, cy2) << 1));
                const cell2 = @as(u32, row_off2) +% cx2;
                const uidx = mem.readU8(types.MapWorkspace.tileAddrU8(ws2, types.MapWorkspace.unit_layer_off, cell2));
                rt.r[0] = mem.unitRecordAddr(mem.unitListBase(), uidx);
                _ = shared.callAbiPreservingLr(campaign.briefings.campaignSpawnProcSfxAndRefreshAbi, 0x0802F0A7);
                return;
            } else {
                rt.r[0] = 0xC;
                _ = shared.callAbiPreservingLr(state.init.stateLockCutsceneScriptAbi, 0x0802F0BF);
                if (rt.r[0] == 2) return;
                rt.r[0] = 0;
                _ = shared.callAbiPreservingLr(unit.overlay.unitBgVramTilesUploadAbi, 0x0802F0C9);
                const ws2 = mem.cameraStateAddr();
                const cx2 = mem.readU16(types.addr.cursor_tile_x);
                const cy2 = mem.readU16(types.addr.cursor_tile_y);
                const row_off2 = mem.readU16(ws2 +% types.MapWorkspace.row_table_off +% (@as(u32, cy2) << 1));
                const cell2 = @as(u32, row_off2) +% cx2;
                rt.r[0] = mem.readU8(types.MapWorkspace.tileAddrU8(ws2, types.MapWorkspace.fog_overlay_layer_off, cell2));
                _ = shared.callAbiPreservingLr(ui.screens.uiSpawnOverlayAndRefreshMapAbi, 0x0802F0E5);
                return;
            }
        }

        if ((new_keys & 0x200) != 0) {
            _ = shared.callAbiPreservingLr(facade.scene_ui.battleFindNextUnactedUnitSaveAbi, 0x0802F0FB);
            if (rt.r[0] != 0) {
                rt.r[0] = 0x10;
                _ = shared.callAbiPreservingLr(state.init.stateLockCutsceneScriptAbi, 0x0802F105);
                if (rt.r[0] == 2) return;
            }
            const next_u = facade.damage.findNextUnactedActiveArmyUnitNative();
            if (next_u != 0) {
                rt.r[0] = mem.readU8(next_u +% 2);
                rt.r[1] = mem.readU8(next_u +% 3);
                _ = shared.callAbiPreservingLr(ui.hud.focusCursorAndPanCamera, 0x0802F11B);
                rt.r[0] = types.addr.co_power_wait_proc_def;
                _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x0802F121);
                const slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
                if (slot != -1) {
                    _ = shared.callAbiPreservingLr(facade.scene_ui.battleCommitDisplayWindowRegsAbi, 0x0802F131);
                    return;
                }
            }
        }

        const keys2 = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
        if ((keys2 & 1) != 0) {
            const cx = mem.readI16(types.addr.cursor_tile_x);
            const cy = mem.readI16(types.addr.cursor_tile_x +% 2);
            selectTileOrUnitOnMapNative(cx, cy);
            return;
        }
        if ((keys2 & 2) != 0) {
            const cx = mem.readI16(types.addr.cursor_tile_x);
            const cy = mem.readI16(types.addr.cursor_tile_x +% 2);
            if (startEnemyAttackRangePreviewNative(cx, cy)) return;
        }
    }

    _ = shared.callAbiPreservingLr(ui.menus.enableBattleInfoOverlay, 0x0802F181);
    facade.damage.attachBattlePreviewModeProcNative(0);
}


/// Step battle idle state (`0x0802EFE8`).
pub fn stepBattleIdleState() callconv(.c) void {
    if (!abi.enter(0x0802EFE8)) return;
    stepBattleIdleStateNative();
    abi.retLr();
    return;
}


/// Map-battle substate `1` (unit move path): step path cursor, confirm move with A, or cancel selection with B (`0x0802F190`).
pub fn stepBattleUnitMovePathStateNative() void {
    map.cursor_fog.stepCameraTargetTowardsGoalNative();
    map.cursor_fog.stepPathDpadCursorNative();
    map.cursor_fog.updateCameraFollowCursorNative();

    const ws = mem.cameraStateAddr();
    const cx = mem.readU16(types.addr.cursor_tile_x);
    const cy = mem.readU16(types.addr.cursor_tile_y);
    const row_off = mem.readU16(ws +% types.MapWorkspace.row_table_off +% (@as(u32, cy) << 1));
    const reach_val = mem.readI8(ws +% types.MapWorkspace.ai_reach_layer_off +% @as(u32, row_off) +% cx);
    rt.r[0] = 1;
    _ = shared.callAbiPreservingLr(map.overlay.mapPanCameraTowardsCursorAbi, if (reach_val >= 0) 0x0802F1E3 else 0x0802F1C9);
    _ = shared.callAbiPreservingLr(campaign.world_map.campaignMapSummaryFinishAbi, 0x0802F1E7);

    if (!isCameraAndCursorTileAlignedNative()) return;

    const new_keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((new_keys & 1) != 0) {
        const tx = mem.readI16(types.addr.cursor_tile_x);
        const ty = mem.readI16(types.addr.cursor_tile_x +% 2);
        confirmUnitMovePathNative(tx, ty);
        return;
    }

    if ((new_keys & 2) != 0) {
        if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
            rt.r[0] = 0xF;
            rt.r[1] = mem.readU8(types.addr.selected_unit_idx);
            rt.r[2] = 0;
            rt.r[3] = 0;
            _ = shared.callAbiPreservingLr(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802F239);
        }
        const active_u = mem.readU32(types.addr.active_unit_ptr);
        rt.r[0] = mem.readU8(active_u +% 2);
        rt.r[1] = mem.readU8(active_u +% 3);
        _ = shared.callAbiPreservingLr(ui.hud.focusCursorAndPanCamera, 0x0802F245);
        _ = shared.callAbiPreservingLr(turn.missions.spawnBattleUnitAnimSlotAndUnlock, 0x0802F249);
        map.cursor_fog.refreshMapFogAndDisplayNative();
        _ = shared.callAbiPreservingLr(map.overlay.mapClearOverlaysAndFocusAbi, 0x0802F251);
        mem.writeU16(types.addr.battle_substate, 0);
        rt.r[0] = 0x66;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0802F25B);
    }
}


/// Step battle unit move path state (`0x0802F190`).
pub fn stepBattleUnitMovePathState() callconv(.c) void {
    if (!abi.enter(0x0802F190)) return;
    stepBattleUnitMovePathStateNative();
    abi.retLr();
    return;
}


/// Map-battle substate `2`: select idle allied unit via `0x0802AAF8` on A, or cancel to substate `0` on B (`0x0802F270`).
pub fn stepBattleUnloadTargetStateNative() void {
    map.cursor_fog.stepCameraTargetTowardsGoalNative();
    map.cursor_fog.stepPlayerDpadCursorNative();
    map.cursor_fog.updateCameraFollowCursorNative();
    rt.r[0] = 5;
    _ = shared.callAbiPreservingLr(map.overlay.mapPanCameraTowardsCursorAbi, 0x0802F285);

    if (!isCameraAndCursorTileAlignedNative()) return;

    const new_keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((new_keys & 2) != 0) {
        rt.r[0] = 0x66;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0802F2A3);
        mem.writeU16(types.addr.battle_substate, 0);
        return;
    }

    const ws = mem.cameraStateAddr();
    const cx = mem.readU16(types.addr.cursor_tile_x);
    const cy = mem.readU16(types.addr.cursor_tile_y);
    const row_off = mem.readU16(ws +% types.MapWorkspace.row_table_off +% (@as(u32, cy) << 1));
    const unit_idx = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, @as(u32, row_off) +% cx));
    if (unit_idx == 0) return;

    const army_slot: u16 = @as(u16, unit_idx >> 6) +% 1;
    if (army_slot != mem.readU16(types.addr.active_cursor_state)) return;

    const unit_ptr = mem.unitRecordAddr(mem.unitListBase(), unit_idx);
    if ((mem.readU8(unit_ptr +% 1) & 1) != 0) return;
    if ((new_keys & 1) == 0) return;

    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = 0x10;
        rt.r[1] = unit_idx;
        rt.r[2] = 0;
        rt.r[3] = 0;
        _ = shared.callAbiPreservingLr(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802F315);
    }
    rt.r[0] = unit_ptr;
    _ = shared.callAbiPreservingLr(unit.overlay.unitFocusCursorAndSpawnSlotAbi, 0x0802F31B);
    mem.writeU16(types.addr.battle_substate, 0);
}


/// Step battle unload target state (`0x0802F270`).
pub fn stepBattleUnloadTargetState() callconv(.c) void {
    if (!abi.enter(0x0802F270)) return;
    stepBattleUnloadTargetStateNative();
    abi.retLr();
    return;
}


/// Map-battle substate `6` (enemy range preview): clear range overlay when B (`0x2`) is released (`0x0802F340`).
pub fn stepBattleEnemyRangePreviewStateNative() void {
    map.cursor_fog.stepCameraTargetTowardsGoalNative();
    map.cursor_fog.stepPathDpadCursorNative();
    map.cursor_fog.updateCameraFollowCursorNative();
    rt.r[0] = 1;
    _ = shared.callAbiPreservingLr(map.overlay.mapPanCameraTowardsCursorAbi, 0x0802F355);

    const held_keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4));
    if ((held_keys & 2) != 0) return;

    _ = shared.callAbiPreservingLr(turn.missions.spawnBattleUnitAnimSlotAndUnlock, 0x0802F36B);
    map.cursor_fog.refreshMapFogAndDisplayNative();
    _ = shared.callAbiPreservingLr(map.overlay.mapClearOverlaysAndFocusAbi, 0x0802F373);
    mem.writeU16(types.addr.battle_substate, 0);
}


/// Step battle enemy range preview state (`0x0802F340`).
pub fn stepBattleEnemyRangePreviewState() callconv(.c) void {
    if (!abi.enter(0x0802F340)) return;
    stepBattleEnemyRangePreviewStateNative();
    abi.retLr();
    return;
}


/// Map-battle substate `8` (window shadow preview): clear window shadows when B (`0x2`) is released (`0x0802F5EC`).
pub fn stepBattleWindowShadowPreviewStateNative() void {
    map.cursor_fog.stepCameraTargetTowardsGoalNative();
    map.cursor_fog.stepPlayerDpadCursorNative();
    map.cursor_fog.updateCameraFollowCursorNative();
    rt.r[0] = 1;
    _ = shared.callAbiPreservingLr(map.overlay.mapPanCameraTowardsCursorAbi, 0x0802F601);

    if (!isCameraAndCursorTileAlignedNative()) return;

    const held_keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4));
    if ((held_keys & 2) != 0) return;

    _ = shared.callAbiPreservingLr(hw.clearWindowShadows, 0x0802F621);
    mem.writeU16(types.addr.battle_substate, 0);
}


/// Step battle window shadow preview state (`0x0802F5EC`).
pub fn stepBattleWindowShadowPreviewState() callconv(.c) void {
    if (!abi.enter(0x0802F5EC)) return;
    stepBattleWindowShadowPreviewStateNative();
    abi.retLr();
    return;
}


/// Map-battle substate `4` (post-action return): reset `battle_substate = 0` if done, else restore unit selection (`0x0802FA08`).
pub fn stepBattlePostActionReturnStateNative() void {
    if (mem.readU8(types.addr.action_menu_done_flag) != 0) {
        mem.writeU16(types.addr.battle_substate, 0);
        return;
    }
    _ = shared.callAbiPreservingLr(turn.missions.spawnBattleUnitAnimSlotAndUnlock, 0x0802FA17);
    map.cursor_fog.refreshMapFogAndDisplayNative();
    const active_u = mem.readU32(types.addr.active_unit_ptr);
    const ux: i16 = @intCast(mem.readU8(active_u +% 2));
    const uy: i16 = @intCast(mem.readU8(active_u +% 3));
    selectTileOrUnitOnMapNative(ux, uy);
}


/// Step battle post-action return state (`0x0802FA08`).
pub fn stepBattlePostActionReturnState() callconv(.c) void {
    if (!abi.enter(0x0802FA08)) return;
    stepBattlePostActionReturnStateNative();
    abi.retLr();
    return;
}


/// Dispatch map-battle substate handler (`0..8`) using 9-arm switch table (`0x0802EF7C`) (`0x0802EF60`).
pub fn dispatchBattleSubstateNative() void {
    const substate = mem.readU16(types.addr.battle_substate);
    switch (substate) {
        0 => stepBattleIdleStateNative(),
        1 => stepBattleUnitMovePathStateNative(),
        2 => stepBattleUnloadTargetStateNative(),
        3 => _ = shared.callAbiPreservingLr(facade.scene_ui.battleApplyCursorFocusPhase4Abi, 0x0802EFB7),
        4 => stepBattlePostActionReturnStateNative(),
        5 => _ = shared.callAbiPreservingLr(facade.scene_ui.battleSelectCursorPairAndWaitAbi, 0x0802EFC3),
        6 => stepBattleEnemyRangePreviewStateNative(),
        7 => _ = shared.callAbiPreservingLr(facade.scene_ui.battleFinalizeCombatCleanupAbi, 0x0802EFCF),
        8 => stepBattleWindowShadowPreviewStateNative(),
        else => {},
    }
}


/// Dispatch battle substate (`0x0802EF60`).
pub fn dispatchBattleSubstate() callconv(.c) void {
    if (!abi.enter(0x0802EF60)) return;
    dispatchBattleSubstateNative();
    abi.retLr();
    return;
}


/// Zero `camera_scroll_x_off`/`camera_scroll_y_off` and clear active proc slot when A or Start pressed (`0x0802FDD4`).
pub fn clearCameraOffsetAndWaitKeyProcNative() void {
    mem.writeU16(types.addr.camera_scroll_x_off, 0);
    mem.writeU16(types.addr.camera_scroll_y_off, 0);
    const keyinput = mem.readU16(types.addr.reg_keyinput);
    if ((~keyinput & 0x9) != 0) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x0802FDF5);
    }
}


/// Clear camera offset and wait key proc (`0x0802FDD4`).
pub fn clearCameraOffsetAndWaitKeyProc() callconv(.c) void {
    if (!abi.enter(0x0802FDD4)) return;
    clearCameraOffsetAndWaitKeyProcNative();
    abi.retLr();
    return;
}


/// Initialize link SIO multiplay transfer state, hardware regs, and IRQ handlers (`0x0802FE08`).
pub fn initLinkSioTransferNative(sio_cfg_ptr: u32) void {
    mem.writeU32(types.addr.link_sio_active_flag, 0);
    mem.writeU32(types.addr.link_sio_cfg_ptr, sio_cfg_ptr);
    mem.writeU32(types.addr.link_sio_state_98, 0);
    mem.writeU32(types.addr.link_sio_state_90, 0);
    mem.writeU32(types.addr.link_sio_baud_bits, mem.readU16(sio_cfg_ptr +% 8) & 0x3);
    mem.writeU32(types.addr.link_sio_flags, mem.readU32(sio_cfg_ptr));
    if (mem.readU16(sio_cfg_ptr +% 6) == 0) {
        mem.writeU16(sio_cfg_ptr +% 6, 0xA);
    }
    mem.writeU16(types.addr.reg_rcnt, 0);
    mem.writeU16(types.addr.reg_siocnt, @truncate(mem.readU32(types.addr.link_sio_baud_bits) | 0x2000));
    mem.writeU16(types.addr.reg_tm3cnt_h, 0);

    rt.r[0] = 7;
    rt.r[1] = types.addr.link_tm3_irq_handler;
    _ = shared.callAbiPreservingLr(hw.registerIrqHandler, 0x0802FE57);

    rt.r[0] = 6;
    rt.r[1] = types.addr.link_sio_irq_handler;
    _ = shared.callAbiPreservingLr(hw.registerIrqHandler, 0x0802FE5F);

    rt.r[0] = 2;
    rt.r[1] = 0x100C0;
    _ = shared.callAbiPreservingLr(math.testHwFlagMaskAbi, 0x0802FE67);

    mem.writeU32(types.addr.link_sio_status, 0xF0);
}


/// Initialize link SIO transfer (`0x0802FE08`).
pub fn initLinkSioTransfer() callconv(.c) void {
    if (!abi.enter(0x0802FE08)) return;
    initLinkSioTransferNative(rt.r[0]);
    abi.retLr();
    return;
}


/// Disable link SIO transfer and clear WRAM transfer state (`0x0802FEA8`).
pub fn disableLinkSioTransferNative() void {
    mem.writeU32(types.addr.link_sio_state_90, 0);
    mem.writeU32(types.addr.link_sio_flags, mem.readU32(types.addr.link_sio_flags) & ~@as(u32, 3));
    mem.writeU32(types.addr.link_sio_state_88, 0);
    mem.writeU32(types.addr.link_sio_phase, 0);
}


/// Disable link SIO transfer (`0x0802FEA8`).
pub fn disableLinkSioTransfer() callconv(.c) void {
    if (!abi.enter(0x0802FEA8)) return;
    if (comptime hal.config.is_native) {
        disableLinkSioTransferNative();
        abi.retLr();
        return;
    }
    abi.fetches(16);
    rt.r[0] = abi.read32(0x0802FEC4);
    abi.setRegNz(&rt.r[2], 0x0);
    abi.write32(rt.r[0] +% 0x0, rt.r[2]);
    rt.r[3] = abi.read32(0x0802FEC8);
    rt.r[0] = abi.read32(rt.r[3] +% 0x0);
    abi.setRegNz(&rt.r[1], 0x4);
    rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.write32(rt.r[3] +% 0x0, rt.r[0]);
    rt.r[0] = abi.read32(0x0802FECC);
    abi.write32(rt.r[0] +% 0x0, rt.r[2]);
    rt.r[0] = abi.read32(0x0802FED0);
    abi.write32(rt.r[0] +% 0x0, rt.r[2]);
    rt.recompReturn(rt.r[14]);
}


/// Step link SIO multiplay transfer state machine (`phase 0 -> 1 -> 2`); returns status or `-1` (`0x0802FED4`).
pub fn stepLinkSioTransferNative() i32 {
    const phase = mem.readU32(types.addr.link_sio_phase);
    if (phase == 0) {
        mem.writeU16(types.addr.reg_rcnt, 0);
        const cfg_ptr = mem.readU32(types.addr.link_sio_cfg_ptr);
        const send_val: u16 = @truncate(~@as(u32, mem.readU16(cfg_ptr +% 4)));
        mem.writeU16(types.addr.reg_siomlt_send, send_val);
        mem.writeU16(types.addr.reg_siocnt, @truncate(mem.readU32(types.addr.link_sio_baud_bits) | 0x6000));
        const siocnt = mem.readU16(types.addr.reg_siocnt);
        if ((siocnt & 0x8) != 0) {
            mem.writeU32(types.addr.link_sio_status, siocnt & 0x4);
            if (mem.readU32(types.addr.link_sio_status) != 0) {
                mem.writeU32(types.addr.link_sio_status, 0xF0);
            }
            mem.writeU32(types.addr.link_sio_active_flag, 0);
            mem.writeU32(types.addr.link_sio_phase, 1);
        }
        return -1;
    }

    if (phase == 1) {
        const siocnt = mem.readU16(types.addr.reg_siocnt);
        if (mem.readU32(types.addr.link_sio_active_flag) != 0 and (siocnt & 0x40) == 0) {
            mem.writeU32(types.addr.link_sio_status, (@as(u32, siocnt) & 0x30) >> 4);
            var flags = mem.readU32(types.addr.link_sio_flags);
            flags &= ~@as(u32, 3);
            mem.writeU32(types.addr.link_sio_flags, flags);
            flags |= 2;
            mem.writeU32(types.addr.link_sio_flags, flags);
            if ((flags & 0xC000) == 0xC000) {
                mem.writeU32(types.addr.link_sio_state_90, 2);
            }
            mem.writeU32(types.addr.link_sio_phase, 2);
            return @bitCast(mem.readU32(types.addr.link_sio_status));
        }

        const cfg_ptr = mem.readU32(types.addr.link_sio_cfg_ptr);
        const send_val: u16 = @truncate(~@as(u32, mem.readU16(cfg_ptr +% 4)));
        mem.writeU16(types.addr.reg_siomlt_send, send_val);
        const mask: u32 = if (mem.readU32(types.addr.link_sio_status) == 0) 0x6080 else 0x6000;
        mem.writeU16(types.addr.reg_siocnt, @truncate(mem.readU32(types.addr.link_sio_baud_bits) | mask));
        return -1;
    }

    return @bitCast(mem.readU32(types.addr.link_sio_status));
}


/// Step link SIO transfer (`0x0802FED4`).
pub fn stepLinkSioTransfer() callconv(.c) void {
    if (!abi.enter(0x0802FED4)) return;
    rt.r[0] = @bitCast(stepLinkSioTransferNative());
    abi.retLr();
    return;
}


test "computeScaledDamage matches Advance Wars integer division formula" {
    try std.testing.expectEqual(@as(i32, 55), facade.damage.computeScaledDamage(0, 55));
    try std.testing.expectEqual(@as(i32, 44), facade.damage.computeScaledDamage(20, 55));
    try std.testing.expectEqual(@as(i32, 0), facade.damage.computeScaledDamage(100, 99));
    try std.testing.expectEqual(@as(i16, 40), facade.damage.computeCounterAttackPower(8, 500));
    try std.testing.expectEqual(@as(i16, 0), facade.damage.computeCounterAttackPower(0, 500));
    try std.testing.expectEqual(@as(i16, 0), facade.damage.computeCounterAttackPower(-3, 500));
    try std.testing.expectEqual(facade.damage.CombatHpPair{ .a = 7, .b = 4 }, facade.damage.clampCombatRemainingHp(7, 4));
    try std.testing.expectEqual(facade.damage.CombatHpPair{ .a = 0, .b = 4 }, facade.damage.clampCombatRemainingHp(-2, 4));
    try std.testing.expectEqual(facade.damage.CombatHpPair{ .a = 5, .b = 0 }, facade.damage.clampCombatRemainingHp(5, -1));
    try std.testing.expectEqual(facade.damage.CombatHpPair{ .a = 1, .b = 0 }, facade.damage.clampCombatRemainingHp(0, 0));
    try std.testing.expectEqual(facade.damage.CombatHpPair{ .a = 1, .b = 0 }, facade.damage.clampCombatRemainingHp(-1, -3));
    try std.testing.expectEqual(facade.damage.CombatHpPair{ .a = 0, .b = 1 }, facade.damage.clampCombatRemainingHp(-4, -1));
    try std.testing.expectEqual(@as(i32, 0), facade.damage.visualHp(0));
    try std.testing.expectEqual(@as(i32, 1), facade.damage.visualHp(1));
    try std.testing.expectEqual(@as(i32, 1), facade.damage.visualHp(10));
    try std.testing.expectEqual(@as(i32, 2), facade.damage.visualHp(11));
    try std.testing.expectEqual(@as(i32, 10), facade.damage.visualHp(100));
    try std.testing.expect(@TypeOf(facade.damage.initBattleSideCtxNative) == fn (u32, i16) void);
    try std.testing.expect(@TypeOf(facade.damage.computeWeaponBaseDamageNative) == fn (u32, u32, i16, u8) void);
    try std.testing.expect(@TypeOf(facade.damage.computeSidePowerAndLuckNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.damage.simulateCombatNative) == fn (i16, i16, u32) void);
    try std.testing.expect(@TypeOf(facade.damage.updateCombatUnitBit7Native) == fn (u32, u32) void);
    try std.testing.expect(@TypeOf(facade.damage.recordArmyCombatKillNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(facade.damage.applyCombatHpAmmoNative) == fn (u32) bool);
    try std.testing.expect(@TypeOf(facade.damage.applyTrainingDay2BonusStateNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.damage.applyCampaignFlag1MapVariantNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.damage.applyCampaignFlags234MapVariantNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.damage.applyCampaignFlag18MapVariantNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.damage.unlockCampaignClearedBonusMapsNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.damage.noopBattleHookNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.damage.consumeUnitDailyFuelAndCheckCrashNative) == fn (u32) u8);
    try std.testing.expect(@TypeOf(facade.damage.findNextUnactedActiveArmyUnitNative) == fn () u32);
    try std.testing.expect(@TypeOf(facade.damage.isUnitVisibleWithAlliesNative) == fn (u32, u16, i16) u8);
    try std.testing.expect(@TypeOf(facade.damage.showUnitActionPopupSpriteNative) == fn (u8, u8, i16, u8) void);
    try std.testing.expect(@TypeOf(facade.damage.spawnLowFuelOrAlertPopupNative) == fn (u8, u8) void);
    try std.testing.expect(@TypeOf(facade.damage.spawnCaptureOrSupplyPopupNative) == fn (u8, u8) void);
    try std.testing.expect(@TypeOf(facade.damage.drawActiveCoStatusPortraitNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.damage.animateCoPowerReadyGaugePaletteNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.damage.drawCoPowerStarMeterNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(facade.damage.showArmyHudOverlayCardNative) == fn (i16, u16, u16) void);
    try std.testing.expect(@TypeOf(facade.damage.slideBattlePreviewRightNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.damage.slideBattlePreviewLeftNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.damage.updateSlidingBattlePreviewProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.damage.updateCornerBattlePreviewProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.damage.attachBattlePreviewModeProcNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(facade.damage.initPropertyCaptureAnimNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.damage.stepCaptureLoweringProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.damage.fadeCaptureSpriteStepNative) == fn (i16) i8);
    try std.testing.expect(@TypeOf(facade.damage.stepCaptureClearSpritesProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.damage.stepCaptureFlashProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.damage.stepCaptureRaisingProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.damage.stepCaptureHoldTimerProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.damage.stepCaptureFlipOwnerProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.damage.initCaptureFlipOwnerProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.spawnPropertyCaptureAnimProcNative) == fn (u16, u16, u16, u16, u16) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.finishBattleAndAdvancePhaseNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.combat_flow.markArmyDefeatedNative) == fn (u16, u8) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.isArmyEligibleForDefeatCheckNative) == fn (u16) bool);
    try std.testing.expect(@TypeOf(facade.combat_flow.isArmyActiveNotDefeatedNative) == fn (u16) bool);
    try std.testing.expect(@TypeOf(facade.combat_flow.isArmyHqIntactNative) == fn (u16) bool);
    try std.testing.expect(@TypeOf(facade.combat_flow.hasArmyRemainingUnitsOrProductionNative) == fn (u16) bool);
    try std.testing.expect(@TypeOf(facade.combat_flow.triggerArmyDefeatNative) == fn (u16, u16) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.checkPropertyCountVictoryNative) == fn () bool);
    try std.testing.expect(@TypeOf(facade.combat_flow.evaluateAndTriggerArmyDefeatsNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.combat_flow.evaluateAndMarkArmyDefeatsSilentNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.combat_flow.hasMultipleHostileSurvivingArmiesNative) == fn () bool);
    try std.testing.expect(@TypeOf(facade.combat_flow.getArmyDefeatReasonMaskNative) == fn (u16) u8);
    try std.testing.expect(@TypeOf(facade.combat_flow.updateUnitDestroyDefeatFlagNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.resolveBattleVictoryAndDefeatChecksNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.combat_flow.stepArmyDefeatProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.stepDailyFuelCrashProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.combat_flow.drawCornerBattlePreviewForCursorNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.combat_flow.drawHudDecimalDigitsNative) == fn (u16, u8, u32) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.drawHudAltDecimalDigitsNative) == fn (u16, u8, u32) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.fillBattleCurtainTileStripNative) == fn (u8, i16, i16) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.initBattleCurtainOpenProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.initBattleCurtainCloseProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.stepBattleCurtainOpenProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.stepBattleCurtainCloseProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.spawnMapBattleOutcomeSpriteNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.finalizeCombatModeSummaryNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.combat_flow.advanceAfterUnitActionNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.combat_flow.copyBytesNative) == fn (u32, u32, u32) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.isCombatMenuRootProcDefNative) == fn (u32) bool);
    try std.testing.expect(@TypeOf(facade.combat_flow.stepCombatUiBlendInProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.waitCombatCameraPanAndInputProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.combat_flow.stepCombatUiBlendOutProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.syncCursorAfterCombatPreviewProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.finalizeMapBattleActionProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.combat_flow.selectMapBattleAttackAnimPtrNative) == fn (u32, u32) u32);
    try std.testing.expect(@TypeOf(facade.combat_flow.initMapBattleHpDrainProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.combat_flow.stepMapBattleHpDrainProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.combat_flow.finishMapBattleProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.combat_flow.isUnitOrderedBeforeInBattleSceneNative) == fn (u32, u32) u8);
    try std.testing.expect(@TypeOf(facade.combat_flow.launchCombatResolutionNative) == fn (u8, u8) void);
    try std.testing.expect(@TypeOf(facade.combat_flow.waitCombatAndResumeActionProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.combat_flow.isNoCombatAnimationProcActiveNative) == fn () u8);
    try std.testing.expect(@TypeOf(facade.combat_flow.menuIsNotMode3Native) == fn () u8);
    try std.testing.expect(@TypeOf(facade.combat_flow.menuIsPredeployedOrNoShopMapNative) == fn () u8);
    try std.testing.expect(@TypeOf(facade.combat_flow.menuIsSkipFuelEnabledNative) == fn () u8);
    try std.testing.expect(@TypeOf(facade.combat_flow.menuIsSkipFuelGuardNative) == fn () u8);
    try std.testing.expect(@TypeOf(facade.combat_flow.menuIsMapId0x74Native) == fn () u8);
    try std.testing.expect(@TypeOf(facade.combat_flow.menuIsMapParam1EZeroNative) == fn () u8);
    try std.testing.expect(@TypeOf(facade.combat_flow.menuCanShowSaveOrSuspendNative) == fn () u8);
    try std.testing.expect(@TypeOf(facade.combat_flow.menuCanShowAnimOption0Native) == fn () u8);
    try std.testing.expect(@TypeOf(facade.combat_flow.menuCanSelectAnimMode0Native) == fn () u8);
    try std.testing.expect(@TypeOf(facade.combat_flow.menuCanSelectAnimMode1Native) == fn () u8);
    try std.testing.expect(@TypeOf(facade.combat_flow.menuCanSelectAnimMode2Native) == fn () u8);
    try std.testing.expect(@TypeOf(facade.combat_flow.menuCanSelectAnimMode3Native) == fn () u8);
    try std.testing.expect(@TypeOf(menuIsSoundFlagOnNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuIsSoundFlagOffNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuIsMapParam1ENot1Native) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanUseCoPowerNative) == fn () u8);
    try std.testing.expect(@TypeOf(cycleBattleAnimModeAndPreviewNative) == fn (u8, u8, u8) void);
    try std.testing.expect(@TypeOf(toggleBattleSoundFlagAndRefreshNative) == fn () void);
    try std.testing.expect(@TypeOf(finishUnitActionWaitAndAdvanceNative) == fn () void);
    try std.testing.expect(@TypeOf(openBattleStatusMenuCallbackNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(executeEndTurnActionNative) == fn () void);
    try std.testing.expect(@TypeOf(cycleBattleUiMode2CNative) == fn () void);
    try std.testing.expect(@TypeOf(openBattleOptionsMenuCallbackNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(commitMenuWaitActionNative) == fn () void);
    try std.testing.expect(@TypeOf(commitMenuCaptureActionNative) == fn () void);
    try std.testing.expect(@TypeOf(commitMenuLoadActionNative) == fn () void);
    try std.testing.expect(@TypeOf(commitMenuJoinActionNative) == fn () void);
    try std.testing.expect(@TypeOf(startMenuUnloadSlot0Native) == fn () void);
    try std.testing.expect(@TypeOf(commitMenuSupplyActionNative) == fn () void);
    try std.testing.expect(@TypeOf(commitMenuHideOrSurfaceActionNative) == fn () void);
    try std.testing.expect(@TypeOf(commitMenuDeleteRefundActionNative) == fn () void);
    try std.testing.expect(@TypeOf(enterAttackTargetSelectCallbackNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(loadBattleMenuActionIconsNative) == fn () void);
    try std.testing.expect(@TypeOf(getBattlePopupWindowRowNative) == fn () u16);
    try std.testing.expect(@TypeOf(populateProductionBuyListNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(openProductionBuyMenuNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(openMapOrUnitActionMenuNative) == fn () void);
    try std.testing.expect(@TypeOf(openBattleSubmenuFallbackNative) == fn () void);
    try std.testing.expect(@TypeOf(openFieldOptionsMenuNative) == fn () void);
    try std.testing.expect(@TypeOf(openCoCommandMenuNative) == fn () void);
    try std.testing.expect(@TypeOf(openUnitActionMenuNative) == fn () void);
    try std.testing.expect(@TypeOf(clearBuyMenuBgTilemapNative) == fn () void);
    try std.testing.expect(@TypeOf(drawBuyMenuUnitLabelsNative) == fn () void);
    try std.testing.expect(@TypeOf(drawBuyMenuVisibleRowsNative) == fn (i16) void);
    try std.testing.expect(@TypeOf(refreshBuyMenuScrollAndDescNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stepProductionBuyMenuProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initBattleBgTilemapBufferNative) == fn () void);
    try std.testing.expect(@TypeOf(initBattleBg2ReachTilemapBufferNative) == fn () void);
    try std.testing.expect(@TypeOf(isCameraAndCursorTileAlignedNative) == fn () bool);
    try std.testing.expect(@TypeOf(startEnemyAttackRangePreviewNative) == fn (i16, i16) bool);
    try std.testing.expect(@TypeOf(canActiveUnitStopAtTileNative) == fn (i16, i16) bool);
    try std.testing.expect(@TypeOf(validateAndTruncatePathNative) == fn (u16, u16, u32, u8) bool);
    try std.testing.expect(@TypeOf(confirmUnitMovePathNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(selectTileOrUnitOnMapNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(stepBattleIdleStateNative) == fn () void);
    try std.testing.expect(@TypeOf(stepBattleUnitMovePathStateNative) == fn () void);
    try std.testing.expect(@TypeOf(stepBattleUnloadTargetStateNative) == fn () void);
    try std.testing.expect(@TypeOf(stepBattleEnemyRangePreviewStateNative) == fn () void);
    try std.testing.expect(@TypeOf(stepBattleWindowShadowPreviewStateNative) == fn () void);
    try std.testing.expect(@TypeOf(stepBattlePostActionReturnStateNative) == fn () void);
    try std.testing.expect(@TypeOf(dispatchBattleSubstateNative) == fn () void);
    try std.testing.expect(@TypeOf(clearCameraOffsetAndWaitKeyProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initLinkSioTransferNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(disableLinkSioTransferNative) == fn () void);
    try std.testing.expect(@TypeOf(stepLinkSioTransferNative) == fn () i32);
}
