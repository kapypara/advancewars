//! Lifted Advance Wars battle damage computation, combat overlays & turn phase helpers (`0x08022220..0x0802C4B4`).

const std = @import("std");
const state = @import("../state.zig");
const rt = @import("runtime");
const legacy_clusters = @import("../legacy_clusters.zig");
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
    if (comptime hal.config.is_native) {
        rt.r[0] = menuIsSoundFlagOnNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802D928);
            rt.r[0] = abi.read8(rt.r[0] +% 0xC);
            rt.cpuSub(null, rt.r[0], 0x1, true);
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
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        else => unreachable,
    }
}


/// Return `0` when `battle_ui_state.sound_flag == 0`, else `1` (`0x0802D930`).
pub fn menuIsSoundFlagOffNative() u8 {
    return if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.sound_flag_off) == 0) 0 else 1;
}


/// Menu predicate: `sound_flag == 0` (`0x0802D930`).
pub fn menuIsSoundFlagOff() callconv(.c) void {
    if (!abi.enter(0x0802D930)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuIsSoundFlagOffNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802D93C);
            rt.r[0] = abi.read8(rt.r[0] +% 0xC);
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        else => unreachable,
    }
}


/// Return `0` when `tile_info_table[map_id].u16_1E == 1`, else `1` (`0x0802D988`).
pub fn menuIsMapParam1ENot1Native() u8 {
    return if (shared.readCurrentMapParam1E() == 1) 0 else 1;
}


/// Menu predicate: `tile_info[map_id].u16_1E != 1` (`0x0802D988`).
pub fn menuIsMapParam1ENot1() callconv(.c) void {
    if (!abi.enter(0x0802D988)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuIsMapParam1ENot1Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0802D9A0);
            rt.r[1] = abi.read32(0x0802D9A4);
            rt.r[3] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x1, true);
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
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanUseCoPowerNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0802D9C4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(co.isCoPowerReady, 0x0802D9B7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0802D9C8);
            rt.r[1] = abi.read8(rt.r[1] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        cycleBattleAnimModeAndPreviewNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[1] = rt.r[13];
            rt.r[0] = abi.read32(0x0802DFAC);
            legacy_clusters.ldmRegs(0, &.{ 3, 4, 7 });
            legacy_clusters.stmRegs(1, &.{ 3, 4, 7 });
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[4] = abi.read32(0x0802DFB0);
            rt.r[0] = abi.read8(rt.r[4] +% 0x9);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[4] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.r[0] +%= rt.r[13];
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(math.callViaR3, 0x0802DF99)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[4] +% 0x9, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateBuildWindowMenuPanelAAbi, 0x0802DF9D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0802DFB4);
            rt.r[0] = abi.read8(rt.r[4] +% 0x9);
            abi.write16(rt.r[1] +% 0x1A, @truncate(rt.r[0]));
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        toggleBattleSoundFlagAndRefreshNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0802DFD0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[2] = abi.read8(rt.r[1] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write8(rt.r[1] +% 0xC, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0xC);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(sound.startWarRoomMusicProcAbi, 0x0802DFD9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802DFEC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(co.coThemeBgmTriggerAbi, 0x0802DFE3)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateBuildWindowMenuPanelAAbi, 0x0802DFE7)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        finishUnitActionWaitAndAdvanceNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x0802E053)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0802E084);
            rt.r[0] = abi.read32(0x0802E088);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(0x0802E08C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802E090);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(unit.overlay.unitClearByte24AndRefreshAbi, 0x0802E07B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802E090);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802E073)) return;
            continue :blk 2;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0802E07F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        openBattleStatusMenuCallbackNative(@truncate(rt.r[2]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateReadLinkFxPanelStateAbi, 0x0802E0A7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x0802E0AB)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(turn.missions.enterTurnPhase17, 0x0802E0AF)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(ui.screens.uiSpawnProc46DFCAbi, 0x0802E0B3)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        executeEndTurnActionNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x0802E0BF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(unit.actions.advanceTurnWeatherAndResetUnits, 0x0802E0C3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0802E0DC);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(turn.missions.sendWeatherActionPacket, 0x0802E0D9)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        cycleBattleUiMode2CNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0802E0F4);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2C, true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(turn.missions.loadWeatherTilesAndPalette, 0x0802E107)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        openBattleOptionsMenuCallbackNative(@truncate(rt.r[2]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x0802E11F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(ui.screens.uiResolveText2C66CAbi, 0x0802E123)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        commitMenuWaitActionNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0802E18C);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x0802E155)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(unit.actions.saveUnitMoveOrigin, 0x0802E159)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(unit.records.commitActiveUnitWaitAction, 0x0802E15D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(unit.actions.restoreUnitMoveOrigin, 0x0802E161)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802E190);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802E194);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0802E1AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1);
            if (!abi.call(unit.overlay.unitActionCommand7DispatchAbi, 0x0802E1A9)) return;
            continue :blk 5;
        },
        9 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802E198);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802E189)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            continue :blk 5;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        commitMenuCaptureActionNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0802E1E8);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x0802E1BD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(unit.actions.saveUnitMoveOrigin, 0x0802E1C1)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(unit.actions.commitActiveUnitCaptureAction, 0x0802E1C5)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(unit.records.commitActiveUnitWaitAction, 0x0802E1C9)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(unit.actions.restoreUnitMoveOrigin, 0x0802E1CD)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802E1EC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802E1F0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802E1E5)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        commitMenuLoadActionNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0802E22C);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x0802E201)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(unit.actions.saveUnitMoveOrigin, 0x0802E205)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(unit.records.commitActiveUnitLoadAction, 0x0802E209)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(unit.records.commitActiveUnitWaitAction, 0x0802E20D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(unit.actions.restoreUnitMoveOrigin, 0x0802E211)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802E230);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802E234);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802E229)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        commitMenuJoinActionNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = abi.read32(0x0802E290);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x0802E245)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0802E294);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x32, true);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(unit.actions.saveUnitMoveOrigin, 0x0802E27D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[5] = abi.read8(rt.r[1] +% 0xD);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(unit.records.executeUnitJoin, 0x0802E281)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0802E298);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x0802E29C);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(unit.records.consumeUnitFuel, 0x0802E263)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(unit.records.commitActiveUnitWaitAction, 0x0802E285)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[5]));
            continue :blk 6;
        },
        9 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802E2A0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802E279)) return;
            continue :blk 2;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(unit.actions.restoreUnitMoveOrigin, 0x0802E289)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        startMenuUnloadSlot0Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0802E2C8);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0802E2E8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0802E2CC);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(unit.overlay.unitCaptureProcSpawnAbi, 0x0802E2DB)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x0802E2DF)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802E2E3)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        commitMenuSupplyActionNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0802E33C);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x0802E319)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(facade.scene_ui.battleAiEnableOverlayBit20Abi, 0x0802E31D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(unit.records.commitActiveUnitWaitAction, 0x0802E321)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802E340);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802E344);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802E339)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        commitMenuHideOrSurfaceActionNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0802E378);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x0802E355)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(facade.scene_ui.battleAiDisableOverlayBit20Abi, 0x0802E359)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(unit.records.commitActiveUnitWaitAction, 0x0802E35D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802E37C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802E380);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xB);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802E375)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        commitMenuDeleteRefundActionNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[1] = abi.read32(0x0802E3C8);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x0802E391)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0802E3CC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x0802E3AB)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802E3F4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            if (!abi.call(unit.records.addArmyFunds, 0x0802E3DF)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[3] = abi.read32(0x0802E3D0);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[4] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 1));
            continue :blk 4;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(unit.records.commitActiveUnitPostMoveFlags, 0x0802E3E3)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802E3F8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(unit.actions.destroyUnitAndCargo, 0x0802E3EB)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x0802E3EF)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        enterAttackTargetSelectCallbackNative(@truncate(rt.r[2]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            if (!abi.call(map.terrain.fillReachabilityGrid, 0x0802E451)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0802E47C);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[2] = abi.read32(0x0802E480);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            if (!abi.call(pathfinding.markUnitAttackableTargetsAtTile, 0x0802E463)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802E484);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(proc.procSpawnRootAbi, 0x0802E46B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x0802E46F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapConfigTacticalBlendMode2Abi, 0x0802E473)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802E477)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        loadBattleMenuActionIconsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = abi.read32(0x0802E4D4);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x0802E4D8);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x0802E4DC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0802E4E0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 28);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 30);
            abi.setRegNz(&rt.r[1], rt.r[1] << 14);
            abi.setRegNz(&rt.r[2], rt.r[4] << 7);
            rt.r[3] = abi.read32(0x0802E4E4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0802E4C1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}


/// Return battle popup window row (`0x10` if active menu proc's `+0x48` halfword > `0xF`, else `1`) (`0x0802E4E8`).
pub fn getBattlePopupWindowRowNative() u16 {
    rt.r[0] = types.addr.battle_popup_window_proc_def;
    _ = shared.callAbiPreservingLr(link.linkFxPanelStateReadAbi, 0x0802E4F1);
    const row_val = mem.readU16(rt.r[0] +% 0x48);
    return if (row_val > 0xF) 0x10 else 1;
}


/// Get battle popup window row (`0x0802E4E8`).
pub fn getBattlePopupWindowRow() callconv(.c) void {
    if (!abi.enter(0x0802E4E8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getBattlePopupWindowRowNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0802E4FC);
            if (!abi.call(link.linkFxPanelStateReadAbi, 0x0802E4F1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x10);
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
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        populateProductionBuyListNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[2] = abi.read32(0x0802E83C);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[2] +% rt.r[1]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(20);
            rt.r[0] = rt.r[13];
            rt.r[1] = abi.read16(rt.r[0] +% 0x8);
            rt.r[0] = abi.read32(0x0802E980);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.r[3] = abi.read32(0x0802E978);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(3);
            continue :blk 4;
        },
        4 => {
            abi.fetches(15);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[6] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0802E894);
            abi.setRegNz(&rt.r[0], rt.r[6] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[5] = abi.read8(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(24);
            rt.r[2] = abi.read32(0x0802E898);
            rt.r[3] = abi.read32(0x0802E89C);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[7] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read16(rt.r[4] +% 0x18);
            rt.r[0] = abi.read32(0x0802E8A0);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[6] << 2);
            rt.r[4] = abi.read8(rt.r[5] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[4] << 7);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0802E8A4);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.r[8] = rt.r[2];
            rt.r[9] = rt.r[3];
            rt.r[2] = rt.r[12];
            rt.r[10] = rt.r[0];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[2] = abi.read32(0x0802E97C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            continue :blk 1;
        },
        7 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[5] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 9;
        },
        9 => {
            abi.fetches(24);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[7], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.r[2] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[7] = rt.r[8];
            rt.r[7] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[0] << 7);
            rt.r[7] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[7] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x0802E8FD)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_C) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.r[3] = abi.read32(0x0802E914);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x2);
            continue :blk 16;
        },
        15 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.r[5] = abi.read32(0x0802E978);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 16;
        },
        16 => {
            abi.fetches(12);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[7] = abi.read32(0x0802E978);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[6]));
            continue :blk 6;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        openProductionBuyMenuNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x0802E7B0);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 15));
            rt.r[5] = abi.read32(0x0802E7B4);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[5], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(0x0802E7B8);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(populateProductionBuyList, 0x0802E801)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0802E7BC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0802E7EC => continue :blk 4,
                0x0802E7FA => continue :blk 1,
                0x0802E7F0 => continue :blk 5,
                0x0802E7F4 => continue :blk 6,
                0x0802E7F8 => continue :blk 7,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802E814);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.procSpawnRootAbi, 0x0802E809)) return;
            continue :blk 8;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x7);
            continue :blk 1;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x10);
            continue :blk 1;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x20);
            continue :blk 1;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x8);
            continue :blk 1;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802E80D)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        openMapOrUnitActionMenuNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[0], 0x11);
            if (!abi.call(state.init.stateLockCutsceneScriptAbi, 0x0802E60B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0802E644);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0802E648);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x14);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0802E62F)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0802E64C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(map.overlay.mapPrepareTileWindowDefaultAbi, 0x0802E63B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802E63F)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        openBattleSubmenuFallbackNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], 0x11);
            if (!abi.call(state.init.stateLockCutsceneScriptAbi, 0x0802E659)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateOpenDefaultFramedWindowAbi, 0x0802E661)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802E665)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        openFieldOptionsMenuNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[0] = abi.read32(0x0802E6AC);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0802E6B0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x14);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0802E68F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0802E6B4);
            rt.r[1] = abi.read32(0x0802E6B8);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(ui.screens.uiWidgetDraw5ArgAbi, 0x0802E6A1)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802E6A5)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        openCoCommandMenuNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[0] = abi.read32(0x0802E700);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0802E704);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x14);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0802E6E3)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0802E708);
            rt.r[1] = abi.read32(0x0802E70C);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(ui.screens.uiWidgetDraw5ArgAbi, 0x0802E6F5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802E6F9)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        openUnitActionMenuNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[0] = abi.read32(0x0802E76C);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0802E770);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x14);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0802E755)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0802E774);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(map.overlay.mapPrepareTileWindowDefaultAbi, 0x0802E761)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802E765)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        clearBuyMenuBgTilemapNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[1], 0x5);
            rt.r[5] = abi.read32(0x0802E9C4);
            abi.setRegNz(&rt.r[4], 0xBA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[3], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[3], 11));
            continue :blk 2;
        },
        2 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x12, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0802E9BF)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        drawBuyMenuUnitLabelsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(sprite_anim.spriteDescLoadSlotAAbi, 0x0802E9D1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x0802EA70);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(sprite_anim.winPrimarySlotRegisterAbi, 0x0802E9DF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x0802EA74);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802EA7C);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(sprite_anim.winPrimarySlotRegisterAbi, 0x0802EA2D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[6] = abi.read32(0x0802EA78);
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = abi.read32(0x0802EA74);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[6] = abi.read32(0x0802EA78);
            continue :blk 11;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        9 => {
            abi.fetches(12);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(sprite_anim.winGlyphSlotQueryAbi, 0x0802EA0F)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 3;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            continue :blk 10;
        },
        13 => {
            abi.fetches(12);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(sprite_anim.winGlyphSlotQueryAbi, 0x0802EA59)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 8;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        drawBuyMenuVisibleRowsNative(@bitCast(@as(u16, @truncate(rt.r[0]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[1] = abi.read32(0x0802EA9C);
            abi.setRegNz(&rt.r[5], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 14));
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0802EC23)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0802EABC);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[10] = rt.r[0];
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[10] = rt.r[2];
            continue :blk 8;
        },
        8 => {
            abi.fetches(29);
            abi.setRegNz(&rt.r[6], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x5, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read32(0x0802EB40);
            rt.r[3] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[5], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[7], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[3] = abi.read32(0x0802EB44);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[9];
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[2] = abi.read32(0x0802EB48);
            if (!sprite_anim.spawnSpriteAnimCall(0x0802EB01)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(27);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[1] = abi.read32(0x0802EB44);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x18);
            rt.r[3] = abi.read32(0x0802EB4C);
            rt.r[12] = rt.r[3];
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[3] = abi.read32(0x0802EB50);
            rt.r[0] = abi.read32(0x0802EB54);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[3] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(0x0802EB58);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.r[8] = rt.r[5];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 12;
        },
        12 => {
            abi.fetches(24);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[0], true);
            rt.r[4] = abi.read32(0x0802EB9C);
            rt.r[2] = abi.read32(0x0802EBA0);
            rt.r[0] = abi.read32(0x0802EBA4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[0] << 7);
            rt.r[0] = abi.read32(0x0802EBA8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 15;
        },
        15 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x0802EBC1)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x5, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[2] = rt.r[9];
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = abi.read32(0x0802EC34);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0802EBDF)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.r[5] = abi.read32(0x0802EC38);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[3], 16));
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[10];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(0x0802EC34);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(map.overlay.mapWritePackedTilemapDefaultAbi, 0x0802EC03)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[7], 0x6, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[5] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 1;
        },
        else => unreachable,
    }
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
    _ = shared.callAbiPreservingLr(campaign.scoring.campaignOpenDefaultMissionCardAbi, 0x0802ED31);
}


/// Refresh buy menu scroll and unit description (`0x0802ECDC`).
pub fn refreshBuyMenuScrollAndDesc() callconv(.c) void {
    if (!abi.enter(0x0802ECDC)) return;
    if (comptime hal.config.is_native) {
        refreshBuyMenuScrollAndDescNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            rt.r[2] = abi.read16(rt.r[4] +% 0x1E);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x6, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 3;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x7, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(clearBuyMenuBgTilemap, 0x0802ED19)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 6;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!abi.call(drawBuyMenuVisibleRows, 0x0802ED21)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0802ED38);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(campaign.scoring.campaignOpenDefaultMissionCardAbi, 0x0802ED31)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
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
        _ = shared.callAbiPreservingLr(campaign.scoring.campaignSpawnChildProcsPairAbi, 0x0802EE35);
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
    _ = shared.callAbiPreservingLr(ui.legacy_wrap_2.func_08020CDC, 0x0802EEBD);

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
    if (comptime hal.config.is_native) {
        stepProductionBuyMenuProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(facade.damage.attachBattlePreviewModeProc, 0x0802ED45)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(proc.procTemplateIsRunningAbi, 0x0802ED49)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x0802ED88);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x0802ED8C);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(0x0802ED90);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 7;
        },
        5 => {
            abi.fetches(10);
            rt.r[6] = abi.read32(0x0802ED94);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0802EE44);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        8 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x0802ED85)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x65, 0x0802ED9F)) return;
            continue :blk 13;
        },
        10 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0802EE19)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(3);
            continue :blk 7;
        },
        13 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x2B, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802EE48);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0802EE2D)) return;
            continue :blk 18;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2A, true);
            if (!abi.call(state.init.stateLockCutsceneScriptAbi, 0x0802EDB5)) return;
            continue :blk 21;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(unit.records.allocArmyUnitSlot, 0x0802EDBF)) return;
            continue :blk 22;
        },
        18 => {
            abi.fetches(4);
            if (!abi.call(clearBuyMenuBgTilemap, 0x0802EE31)) return;
            continue :blk 23;
        },
        19 => {
            abi.fetches(9);
            rt.r[2] = abi.read16(rt.r[5] +% 0x20);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[3], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 24;
        },
        20 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802EEF0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 27;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        23 => {
            abi.fetches(4);
            if (!abi.call(campaign.scoring.campaignSpawnChildProcsPairAbi, 0x0802EE35)) return;
            continue :blk 30;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[5] +% 0x20, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(refreshBuyMenuScrollAndDesc, 0x0802EE6F)) return;
            continue :blk 31;
        },
        25 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[5] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 32;
        },
        26 => {
            abi.fetches(18);
            rt.r[2] = abi.read32(0x0802EEF4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[5] +% 0x20);
            rt.r[0] = abi.read16(rt.r[5] +% 0x1E);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(ui.legacy_wrap_2.func_08020CDC, 0x0802EEBD)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(3);
            continue :blk 7;
        },
        28 => {
            abi.fetches(4);
            if (!abi.call(facade.scene_ui.battleEnqueueMessageScriptAbi, 0x0802EDC7)) return;
            continue :blk 34;
        },
        29 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x0802EE38);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[2] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            if (!abi.call(unit.actions.purchaseAndSpawnUnitAtTile, 0x0802EDDD)) return;
            continue :blk 35;
        },
        30 => {
            abi.fetches(3);
            continue :blk 7;
        },
        31 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x0802EE75)) return;
            continue :blk 20;
        },
        32 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[5] +% 0x20, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(refreshBuyMenuScrollAndDesc, 0x0802EE97)) return;
            continue :blk 36;
        },
        33 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        34 => {
            abi.fetches(3);
            continue :blk 7;
        },
        35 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0802EE3C);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x2);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0802EE40);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 39;
        },
        36 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x0802EE9D)) return;
            continue :blk 26;
        },
        37 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x44);
            abi.setRegNz(&rt.r[1], 0x2A);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x0802EECF)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7, true);
            rt.r[1] = abi.read32(0x0802EEF8);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 40;
        },
        39 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802EE05)) return;
            continue :blk 6;
        },
        40 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x44);
            abi.setRegNz(&rt.r[1], 0x96);
            abi.setRegNz(&rt.r[2], 0x5);
            if (!abi.call(map.overlay.mapSpawnJitteredParticleAbi, 0x0802EEE9)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}


/// Clear and populate `bg_tilemap_buffer` (`0x0201_3340`) for tile info display and mark BG dirty (`0x0802F384`).
pub fn initBattleBgTilemapBufferNative() void {
    shared.initBattleTilemapBufferHelper(types.addr.bg_tilemap_buffer);
    _ = shared.callAbiPreservingLr(proc.bg1OffsetShadowSetAbi, 0x0802F489);
}


/// Init battle BG tilemap buffer (`0x0802F384`).
pub fn initBattleBgTilemapBuffer() callconv(.c) void {
    if (!abi.enter(0x0802F384)) return;
    if (comptime hal.config.is_native) {
        initBattleBgTilemapBufferNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[1] = abi.read32(0x0802F498);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[10] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x20, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[1] >> 1);
            rt.r[5] = abi.read32(0x0802F49C);
            abi.setRegNz(&rt.r[2], 0xBA);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[1] = abi.read32(0x0802F4A0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[8] = rt.r[0];
            continue :blk 1;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[7] = abi.read32(0x0802F498);
            rt.r[12] = rt.r[0];
            rt.r[0] = abi.read32(0x0802F49C);
            rt.r[9] = rt.r[0];
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            rt.r[9] = rt.r[10];
            rt.r[7] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[7] = rt.r[8];
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x0802F489)) return;
            continue :blk 13;
        },
        10 => {
            abi.fetches(6);
            rt.r[6] = rt.r[9];
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 14;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], rt.r[12], true);
            if (!rt.CPU_C) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        12 => {
            abi.fetches(3);
            rt.r[12] = rt.r[9];
            continue :blk 15;
        },
        13 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        14 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 11;
        },
        15 => {
            abi.fetches(10);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x10, true);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            continue :blk 18;
        },
        17 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[7] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[8];
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 9;
        },
        18 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[0] = abi.read32(0x0802F49C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[7], 0xA0);
            abi.setRegNz(&rt.r[7], rt.r[7] << 7);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        else => unreachable,
    }
}


/// Clear and populate `bg2_reach_tilemap_buf` (`0x0201_2B40`) for tile info display and mark display dirty (`0x0802F4A4`).
pub fn initBattleBg2ReachTilemapBufferNative() void {
    shared.initBattleTilemapBufferHelper(types.addr.bg2_reach_tilemap_buf);
    _ = shared.callAbiPreservingLr(proc.bg0OffsetShadowSetAbi, 0x0802F5A9);
}


/// Init battle BG2 reach tilemap buffer (`0x0802F4A4`).
pub fn initBattleBg2ReachTilemapBuffer() callconv(.c) void {
    if (!abi.enter(0x0802F4A4)) return;
    if (comptime hal.config.is_native) {
        initBattleBg2ReachTilemapBufferNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[1] = abi.read32(0x0802F5B8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[10] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x20, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[1] >> 1);
            rt.r[5] = abi.read32(0x0802F5BC);
            abi.setRegNz(&rt.r[2], 0xBA);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[1] = abi.read32(0x0802F5C0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[8] = rt.r[0];
            continue :blk 1;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[7] = abi.read32(0x0802F5B8);
            rt.r[12] = rt.r[0];
            rt.r[0] = abi.read32(0x0802F5BC);
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            rt.r[9] = rt.r[10];
            rt.r[7] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            rt.r[9] = rt.r[0];
            continue :blk 10;
        },
        8 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[7] = rt.r[8];
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0802F5A9)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(3);
            rt.r[12] = rt.r[9];
            continue :blk 15;
        },
        12 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        13 => {
            abi.fetches(4);
            rt.r[6] = rt.r[9];
            abi.setRegNz(&rt.r[1], 0xA0);
            continue :blk 16;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], rt.r[12], true);
            if (!rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 6;
        },
        15 => {
            abi.fetches(10);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 19;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x10, true);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            continue :blk 20;
        },
        18 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[7] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[8];
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 9;
        },
        19 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 14;
        },
        20 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[0] = abi.read32(0x0802F5BC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[7], 0xA0);
            abi.setRegNz(&rt.r[7], rt.r[7] << 7);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 18;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isCameraAndCursorTileAlignedNative());
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802EF4C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read16(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0802EF50);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0802EF54);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        else => unreachable,
    }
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
    _ = shared.callAbiPreservingLr(ui.legacy_wrap_2.func_08021F78, 0x0802F6F7);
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
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(startEnemyAttackRangePreviewNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
        ));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(43);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.r[5] = abi.read32(0x0802F6A0);
            rt.r[2] = abi.read32(0x0802F6A4);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 15));
            rt.r[6] = abi.read32(0x0802F6A8);
            rt.cpuAdd(&rt.r[4], rt.r[3], rt.r[6], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[1]));
            rt.r[7] = abi.read32(0x0802F6AC);
            rt.r[2] = abi.read32(0x0802F6B0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.write32(rt.r[7] +% 0x0, rt.r[2]);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(co.canDirectUnitFire, 0x0802F6BB)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(facade.scene_ui.battleSetBlendMode3AndPhase8Abi, 0x0802F69F)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            if (!abi.call(co.canIndirectUnitFire, 0x0802F6C5)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[10] = rt.r[0];
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0802F7C4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0802F7C8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x0802F6E9)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        10 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x0802F6D9)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0802F7CC);
            rt.r[9] = rt.r[2];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            if (!abi.call(turn.missions.bindUnitToAnimSlot, 0x0802F6F3)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 9;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_08021F78, 0x0802F6F7)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x0802F6FB)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(9);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[7], rt.r[1] << 16);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x0802F7D0);
            rt.r[0] = abi.read32(0x0802F7D4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            if (!abi.call(pathfinding.computeUnitReachableTiles, 0x0802F71D)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = rt.r[10];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x0802F7D8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0802F7DC);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 14));
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[7], 16));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 21;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 16);
            rt.r[6] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[6] >> 16);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(map.cursor_fog.showReachabilityOverlay, 0x0802F7A7)) return;
            continue :blk 24;
        },
        21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x40);
            if (!abi.call(pathfinding.markReachableTileBorderRing, 0x0802F73B)) return;
            continue :blk 25;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            if (!abi.call(map.terrain.fillReachabilityGrid, 0x0802F757)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(8);
            rt.r[1] = rt.r[9];
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.r[1] = abi.read8(rt.r[2] +% 0x3);
            if (!abi.call(pathfinding.markUnitAttackRangeSigned, 0x0802F763)) return;
            continue :blk 26;
        },
        24 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0802F7E0);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x69, 0x0802F7B3)) return;
            continue :blk 6;
        },
        25 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 17;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 27;
        },
        27 => {
            abi.fetches(28);
            rt.r[5] = abi.read32(0x0802F7DC);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[2], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[7], 16));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 20;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(canActiveUnitStopAtTileNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
        ));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(33);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[4] = abi.read32(0x0802FAF0);
            rt.r[2] = abi.read32(0x0802FAF4);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[3], rt.r[6] << 1);
            rt.r[5] = abi.read32(0x0802FAF8);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x12, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0802FAFC);
            abi.setRegNz(&rt.r[4], 0xC0);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            rt.r[0] = abi.read32(0x0802FB00);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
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
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0802FB04);
            abi.setRegNz(&rt.r[1], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x78, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[4]);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802FB08);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(unit.records.canJoinUnits, 0x0802FAD3)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(map.terrain.canActiveUnitLoadAtTile, 0x0802FAE3)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(validateAndTruncatePathNative(
            @truncate(rt.r[0]),
            @truncate(rt.r[1]),
            rt.r[2],
            @truncate(rt.r[3]),
        ));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 24);
            rt.r[10] = rt.r[3];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[12] = rt.r[1];
            rt.r[7] = rt.r[8];
            rt.r[6] = rt.r[12];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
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
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[9] = rt.r[0];
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(0x0802FC1C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 15));
            rt.r[3] = abi.read32(0x0802FC20);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x0802FC24);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(3);
            continue :blk 12;
        },
        14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            rt.r[1] = abi.read32(0x0802FB78);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 12;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            continue :blk 21;
        },
        17 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 6);
            rt.r[0] = abi.read32(0x0802FC28);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[3] *% rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8E, true);
            rt.r[0] = abi.read32(0x0802FC2C);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 22;
        },
        18 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[8] = rt.r[2];
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[12] = rt.r[3];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 23;
        },
        19 => {
            abi.fetches(3);
            continue :blk 12;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            rt.r[4] = abi.read32(0x0802FC18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            continue :blk 21;
        },
        21 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 12;
        },
        22 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = rt.r[10];
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(0x0802FC30);
            rt.r[1] = rt.r[8];
            continue :blk 24;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(6);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = rt.r[12];
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(0x0802FC34);
            continue :blk 26;
        },
        25 => {
            abi.fetches(3);
            continue :blk 6;
        },
        26 => {
            abi.fetches(5);
            rt.r[3] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            continue :blk 27;
        },
        27 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0802FC38);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 7;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        confirmUnitMovePathNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            if (!abi.call(canActiveUnitStopAtTile, 0x0802F95F)) return;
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
            if (!abi.call(map.overlay.mapClearOverlaysAndFocusAbi, 0x0802F971)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x0802F96B)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(22);
            rt.r[4] = abi.read32(0x0802F9C8);
            rt.r[0] = abi.read32(0x0802F9CC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x3);
            abi.write16(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0802F9D0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[6]));
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(0x0802F9D4);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[5] = abi.read32(0x0802F9D8);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(campaign.flow.exportMovePathToStepBuf, 0x0802F99D)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        8 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.r[4] = abi.read32(0x0802F9DC);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!abi.call(validateAndTruncatePath, 0x0802F9AF)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x5);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.records.consumeActiveUnitMoveFuel, 0x0802F9C1)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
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
    _ = shared.callAbiPreservingLr(campaign.scoring.campaignFlowRouteDmaSetupAbi, 0x0802F921);
    rt.r[0] = 0x69;
    _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0802F927);
}


/// Select tile or unit on map (`0x0802F7E4`).
pub fn selectTileOrUnitOnMap() callconv(.c) void {
    if (!abi.enter(0x0802F7E4)) return;
    if (comptime hal.config.is_native) {
        selectTileOrUnitOnMapNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x0802F803)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x0802F878);
            continue :blk 4;
        },
        4 => {
            abi.fetches(46);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0802F87C);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0802F880);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0802F884);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x0802F888);
            rt.r[9] = rt.r[1];
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[7], rt.r[6] << 1);
            rt.r[2] = abi.read32(0x0802F88C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            rt.r[10] = rt.r[5];
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[5], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.r[3] = rt.r[8];
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[5] = abi.read32(0x0802F890);
            rt.r[0] = abi.read32(0x0802F894);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(map.cursor_fog.isTileOwnedBaseOrAirportOrPort, 0x0802F85D)) return;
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
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!abi.call(state.init.stateLockCutsceneScriptAbi, 0x0802F869)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(14);
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0802F8C4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(openMapOrUnitActionMenu, 0x0802F8C3)) return;
            continue :blk 14;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(openProductionBuyMenu, 0x0802F875)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2C);
            if (!abi.call(state.init.stateLockCutsceneScriptAbi, 0x0802F8CF)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            continue :blk 12;
        },
        15 => {
            abi.fetches(3);
            continue :blk 12;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0802F938);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            if (!abi.call(turn.missions.bindUnitToAnimSlot, 0x0802F8DF)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.configWeatherFogBlendRegs, 0x0802F8E3)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x0802F8E7)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0802F93C);
            rt.r[3] = rt.r[8];
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            continue :blk 21;
        },
        21 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 22;
        },
        22 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x0802F940);
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x0802F8FF)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            if (!abi.call(pathfinding.computeUnitReachableTiles, 0x0802F905)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(3);
            continue :blk 26;
        },
        26 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x0802F944);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[3] >> 16);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(map.cursor_fog.showReachabilityOverlay, 0x0802F919)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802F948);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            if (!abi.call(campaign.scoring.campaignFlowRouteDmaSetupAbi, 0x0802F921)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x69, 0x0802F927)) return;
            continue :blk 12;
        },
        else => unreachable,
    }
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
                _ = shared.callAbiPreservingLr(campaign.scoring.campaignSpawnProcSfxAndRefreshAbi, 0x0802F0A7);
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
    if (comptime hal.config.is_native) {
        stepBattleIdleStateNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            if (!abi.call(map.cursor_fog.stepCameraTargetTowardsGoal, 0x0802EFEF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.stepPlayerDpadCursor, 0x0802EFF3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.updateCameraFollowCursor, 0x0802EFF7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0802EFFD)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(isCameraAndCursorTileAligned, 0x0802F001)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802F024);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.r[2] = abi.read32(0x0802F028);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            continue :blk 11;
        },
        9 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(ui.menus.enableBattleInfoOverlay, 0x0802F181)) return;
            continue :blk 14;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(18);
            rt.r[5] = abi.read32(0x0802F0A8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[4] = abi.read32(0x0802F0AC);
            rt.r[0] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[6] = abi.read32(0x0802F0B0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(facade.damage.attachBattlePreviewModeProc, 0x0802F187)) return;
            continue :blk 21;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(facade.scene_ui.battlePlayCancelAndCloseSubmenuAbi, 0x0802F023)) return;
            continue :blk 22;
        },
        16 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xD);
            if (!abi.call(state.init.stateLockCutsceneScriptAbi, 0x0802F075)) return;
            continue :blk 24;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xC);
            if (!abi.call(state.init.stateLockCutsceneScriptAbi, 0x0802F0BF)) return;
            continue :blk 25;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(facade.scene_ui.battleFindNextUnactedUnitSaveAbi, 0x0802F0FB)) return;
            continue :blk 26;
        },
        20 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802F158);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        21 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        22 => {
            abi.fetches(3);
            continue :blk 21;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x0802F03B)) return;
            continue :blk 29;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 32;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        27 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0802F15C);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(selectTileOrUnitOnMap, 0x0802F155)) return;
            continue :blk 35;
        },
        28 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 36;
        },
        29 => {
            abi.fetches(4);
            if (!abi.call(openMapOrUnitActionMenu, 0x0802F03F)) return;
            continue :blk 37;
        },
        30 => {
            abi.fetches(3);
            continue :blk 21;
        },
        31 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x0802F081)) return;
            continue :blk 38;
        },
        32 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x0802F0C9)) return;
            continue :blk 39;
        },
        33 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x10);
            if (!abi.call(state.init.stateLockCutsceneScriptAbi, 0x0802F105)) return;
            continue :blk 40;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(facade.damage.findNextUnactedActiveArmyUnit, 0x0802F10D)) return;
            continue :blk 41;
        },
        35 => {
            abi.fetches(3);
            continue :blk 21;
        },
        36 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0802F18C);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(startEnemyAttackRangePreview, 0x0802F177)) return;
            continue :blk 42;
        },
        37 => {
            abi.fetches(3);
            continue :blk 21;
        },
        38 => {
            abi.fetches(21);
            rt.r[3] = abi.read32(0x0802F0B4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            if (!abi.call(campaign.scoring.campaignSpawnProcSfxAndRefreshAbi, 0x0802F0A7)) return;
            continue :blk 43;
        },
        39 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read32(0x0802F0E8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(ui.screens.uiSpawnOverlayAndRefreshMapAbi, 0x0802F0E5)) return;
            continue :blk 44;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 34;
        },
        41 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 45;
        },
        42 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 10;
        },
        43 => {
            abi.fetches(3);
            continue :blk 21;
        },
        44 => {
            abi.fetches(3);
            continue :blk 21;
        },
        45 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            if (!abi.call(ui.hud.focusCursorAndPanCamera, 0x0802F11B)) return;
            continue :blk 46;
        },
        46 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0802F134);
            if (!proc.allocProcSlotCall(0x0802F121)) return;
            continue :blk 47;
        },
        47 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 48;
        },
        48 => {
            abi.fetches(4);
            if (!abi.call(facade.scene_ui.battleCommitDisplayWindowRegsAbi, 0x0802F131)) return;
            continue :blk 49;
        },
        49 => {
            abi.fetches(3);
            continue :blk 21;
        },
        else => unreachable,
    }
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
    _ = shared.callAbiPreservingLr(campaign.scoring.campaignMapSummaryFinishAbi, 0x0802F1E7);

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
    if (comptime hal.config.is_native) {
        stepBattleUnitMovePathStateNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            if (!abi.call(map.cursor_fog.stepCameraTargetTowardsGoal, 0x0802F197)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.stepPathDpadCursor, 0x0802F19B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.updateCameraFollowCursor, 0x0802F19F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x0802F1CC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0802F1D0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0802F1D4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read32(0x0802F1D8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0802F1E3)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0802F1C9)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(campaign.scoring.campaignMapSummaryFinishAbi, 0x0802F1E7)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 6;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(isCameraAndCursorTileAligned, 0x0802F1EB)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802F210);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        12 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0802F214);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(confirmUnitMovePath, 0x0802F20D)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(3);
            continue :blk 11;
        },
        15 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802F260);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802F264);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802F239)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0802F268);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            if (!abi.call(ui.hud.focusCursorAndPanCamera, 0x0802F245)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            if (!abi.call(turn.missions.spawnBattleUnitAnimSlotAndUnlock, 0x0802F249)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x0802F24D)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapClearOverlaysAndFocusAbi, 0x0802F251)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802F26C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            if (!sound.playSfxCall(0x66, 0x0802F25B)) return;
            continue :blk 11;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        stepBattleUnloadTargetStateNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            if (!abi.call(map.cursor_fog.stepCameraTargetTowardsGoal, 0x0802F277)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.stepPlayerDpadCursor, 0x0802F27B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.updateCameraFollowCursor, 0x0802F27F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0802F285)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(isCameraAndCursorTileAligned, 0x0802F289)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802F2AC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0802F2A3)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0802F324);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0802F328);
            rt.r[0] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0802F32C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0802F2B0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read32(0x0802F330);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0802F334);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read8(rt.r[5] +% 0x1);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802F338);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802F315)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(unit.overlay.unitFocusCursorAndSpawnSlotAbi, 0x0802F31B)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0802F33C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 6;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        stepBattleEnemyRangePreviewStateNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            if (!abi.call(map.cursor_fog.stepCameraTargetTowardsGoal, 0x0802F347)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.stepPathDpadCursor, 0x0802F34B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.updateCameraFollowCursor, 0x0802F34F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0802F355)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0802F37C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(turn.missions.spawnBattleUnitAnimSlotAndUnlock, 0x0802F36B)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x0802F36F)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapClearOverlaysAndFocusAbi, 0x0802F373)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0802F380);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 5;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        stepBattleWindowShadowPreviewStateNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            if (!abi.call(map.cursor_fog.stepCameraTargetTowardsGoal, 0x0802F5F3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.stepPlayerDpadCursor, 0x0802F5F7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.updateCameraFollowCursor, 0x0802F5FB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(map.overlay.mapPanCameraTowardsCursorAbi, 0x0802F601)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(isCameraAndCursorTileAligned, 0x0802F605)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0802F62C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(hw.clearWindowShadows, 0x0802F621)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0802F630);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 6;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        stepBattlePostActionReturnStateNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0802FA28);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0802FA3C);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(turn.missions.spawnBattleUnitAnimSlotAndUnlock, 0x0802FA17)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x0802FA1B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0802FA2C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            if (!abi.call(selectTileOrUnitOnMap, 0x0802FA27)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        dispatchBattleSubstateNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0802EF74);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0802EF78);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0802EFA0 => continue :blk 3,
                0x0802EFA6 => continue :blk 4,
                0x0802EFAC => continue :blk 5,
                0x0802EFB2 => continue :blk 6,
                0x0802EFB8 => continue :blk 7,
                0x0802EFBE => continue :blk 8,
                0x0802EFC4 => continue :blk 9,
                0x0802EFCA => continue :blk 10,
                0x0802EFD0 => continue :blk 11,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(stepBattleIdleState, 0x0802EFA5)) return;
            continue :blk 12;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(stepBattleUnitMovePathState, 0x0802EFAB)) return;
            continue :blk 13;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(stepBattleUnloadTargetState, 0x0802EFB1)) return;
            continue :blk 14;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(facade.scene_ui.battleApplyCursorFocusPhase4Abi, 0x0802EFB7)) return;
            continue :blk 15;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(stepBattlePostActionReturnState, 0x0802EFBD)) return;
            continue :blk 16;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(facade.scene_ui.battleSelectCursorPairAndWaitAbi, 0x0802EFC3)) return;
            continue :blk 17;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(stepBattleEnemyRangePreviewState, 0x0802EFC9)) return;
            continue :blk 18;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(facade.scene_ui.battleFinalizeCombatCleanupAbi, 0x0802EFCF)) return;
            continue :blk 19;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(stepBattleWindowShadowPreviewState, 0x0802EFD5)) return;
            continue :blk 1;
        },
        12 => {
            abi.fetches(3);
            continue :blk 1;
        },
        13 => {
            abi.fetches(3);
            continue :blk 1;
        },
        14 => {
            abi.fetches(3);
            continue :blk 1;
        },
        15 => {
            abi.fetches(3);
            continue :blk 1;
        },
        16 => {
            abi.fetches(3);
            continue :blk 1;
        },
        17 => {
            abi.fetches(3);
            continue :blk 1;
        },
        18 => {
            abi.fetches(3);
            continue :blk 1;
        },
        19 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        clearCameraOffsetAndWaitKeyProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0802FDF8);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0802FDFC);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0802FE00);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & ~rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0802FE04);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0802FDF5)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        initLinkSioTransferNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0802FE74);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[3]);
            rt.r[0] = abi.read32(0x0802FE78);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.r[0] = abi.read32(0x0802FE7C);
            abi.write32(rt.r[0] +% 0x0, rt.r[3]);
            rt.r[0] = abi.read32(0x0802FE80);
            abi.write32(rt.r[0] +% 0x0, rt.r[3]);
            rt.r[4] = abi.read32(0x0802FE84);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[2] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x0802FE88);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read16(rt.r[2] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x0802FE8C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[2] = abi.read32(0x0802FE90);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 6);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | r1_helper: {
                break :r1_helper rt.r[1];
            });
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0802FE94);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(0x0802FE98);
            abi.setRegNz(&rt.r[0], 0x7);
            if (!abi.call(hw.registerIrqHandler, 0x0802FE57)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write16(rt.r[2] +% 0x6, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0802FE9C);
            abi.setRegNz(&rt.r[0], 0x6);
            if (!abi.call(hw.registerIrqHandler, 0x0802FE5F)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0802FEA0);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(math.testHwFlagMaskAbi, 0x0802FE67)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0802FEA4);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(stepLinkSioTransferNative());
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x0802FEE8);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0802FF38);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(0x0802FF3C);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0802FF40);
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0802FEEC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 7;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802FFA0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0802FFA4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 10;
        },
        7 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            continue :blk 11;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0802FFD8);
            rt.r[0] = abi.read32(0x0802FFDC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.r[0] = ~rt.r[0];
            rt.updateNz(rt.r[0]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0802FFE0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(12);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.r[0] = ~rt.r[0];
            rt.updateNz(rt.r[0]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0802FF44);
            rt.r[0] = abi.read32(0x0802FF48);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], 0xC0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 7);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            continue :blk 15;
        },
        11 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{ 1 });
            continue :blk 16;
        },
        12 => {
            abi.fetches(23);
            rt.r[4] = abi.read32(0x0802FFA8);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[2] = abi.read32(0x0802FFAC);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0802FFE4);
            rt.r[0] = abi.read32(0x0802FFE8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            continue :blk 19;
        },
        14 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08030008);
            rt.r[0] = abi.read32(0x0803000C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], 0xC1);
            abi.setRegNz(&rt.r[4], rt.r[4] << 7);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            continue :blk 20;
        },
        16 => {
            abi.fetches(3);
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        17 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0802FFB0);
            abi.write32(rt.r[0] +% 0x0, rt.r[3]);
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            abi.write32(rt.r[5] +% 0x0, rt.r[3]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            continue :blk 7;
        },
        19 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        20 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 7;
        },
        22 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0802FF4C);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            continue :blk 24;
        },
        24 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802FF50);
            abi.write32(rt.r[0] +% 0x0, rt.r[3]);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            continue :blk 21;
        },
        else => unreachable,
    }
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
