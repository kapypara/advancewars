//! Turn transitions, day/CO phase controllers, and tactical menu flow.

const std = @import("std");
const rt = @import("runtime");
const clusters = @import("../clusters.zig");
const link = @import("../link.zig");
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
const pathfinding = @import("../pathfinding.zig");
const proc = @import("../proc.zig");
const cutscene = @import("../cutscene.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

const facade = @import("../turn.zig");
const shared = @import("shared.zig");


/// Send 128-byte link transfer chunks, track progress %, and clear proc when complete (`0x08034490`).
pub fn tickLinkDataSendProcNative() void {
    const proc_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const proc_ptr = types.addr.proc_table +% @as(u32, @bitCast(proc_idx *% @as(i32, types.proc_slot_stride)));
    if (mem.readU32(proc_ptr +% 0x20) != 0) {
        rt.r[0] = proc_ptr;
        _ = shared.callAbiPreservingLr(math.callViaR1, 0x080344AF);
    }
    const flag48c4 = mem.readU8(types.addr.ai_turn_flag_48c4);
    if (flag48c4 != 0) return;

    var sent = mem.readU16(proc_ptr +% 0x2C);
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    if (sent != mem.readU16(tm +% 0x22) -% 1) {
        mem.writeU32(proc_ptr +% 0x24, mem.readU32(proc_ptr +% 0x24) +% 0x80);
        const total: i32 = mem.readU16(proc_ptr +% 0x2A);
        const pct: i32 = @divTrunc(@as(i32, sent) *% 100, total);
        mem.writeU8(proc_ptr +% 0x2F, @truncate(@as(u32, @bitCast(pct))));
        sent +%= 1;
        mem.writeU16(proc_ptr +% 0x2C, sent);
    }
    facade.cycle.enqueueExtendedActionCommandPacketNative(mem.readU32(proc_ptr +% 0x24));
    const tm2 = mem.readU32(types.addr.turn_mode_ptr);
    _ = mem.readU8(tm2 +% 0x1D);
    mem.writeU8(tm2 +% 0x1D, flag48c4);
    if (mem.readU16(proc_ptr +% 0x2C) >= mem.readU16(proc_ptr +% 0x2A)) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x080344FD);
    }
}


/// Tick link data send proc (`0x08034490`).
pub fn tickLinkDataSendProc() callconv(.c) void {
    if (!abi.enter(0x08034490)) return;
        tickLinkDataSendProcNative();
        abi.retLr();
}


/// Poll `dequeueRemoteActionCommandPacketNative(link_recv_staging_buf)` and unpack transfer header (`0x08034554`).
pub fn initLinkDataRecvProcNative() u32 {
    const proc_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const proc_ptr = types.addr.proc_table +% @as(u32, @bitCast(proc_idx *% @as(i32, types.proc_slot_stride)));
    const staging = types.addr.link_recv_staging_buf;
    if (@as(i16, @truncate(facade.cycle.dequeueRemoteActionCommandPacketNative(staging))) == -1) return 1;
    mem.writeU8(proc_ptr +% 0x28, mem.readU8(staging));
    mem.writeU16(proc_ptr +% 0x2A, (@as(u16, mem.readU8(staging +% 1)) << 8) | mem.readU8(staging +% 2));
    mem.writeU8(proc_ptr +% 0x2E, mem.readU8(staging +% 3));
    return 0;
}


/// Init link data recv proc (`0x08034554`).
pub fn initLinkDataRecvProc() callconv(.c) void {
    if (!abi.enter(0x08034554)) return;
        rt.r[0] = initLinkDataRecvProcNative();
        abi.retLr();
}


/// Receive 128-byte link transfer chunks plus partial tail, update progress %, and clear proc at end (`0x080345B0`).
pub fn stepLinkDataRecvProcNative() void {
    const proc_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const proc_ptr = types.addr.proc_table +% @as(u32, @bitCast(proc_idx *% @as(i32, types.proc_slot_stride)));
    const total: i32 = mem.readU16(proc_ptr +% 0x2A);
    const recvd: i32 = mem.readU16(proc_ptr +% 0x2C);
    if (recvd >= total - 1) {
        const staging = types.addr.link_recv_staging_buf;
        if (@as(i16, @truncate(facade.cycle.dequeueExtendedRemoteActionCommandPacketNative(staging))) != -1) {
            const tail_len: i32 = mem.readU8(proc_ptr +% 0x2E);
            var i: i32 = 0;
            while (i < tail_len) : (i += 1) {
                const dst = mem.readU32(proc_ptr +% 0x24);
                mem.writeU8(dst, mem.readU8(staging +% @as(u32, @intCast(i))));
                mem.writeU32(proc_ptr +% 0x24, dst +% 1);
            }
            const pct: i32 = @divTrunc(@as(i32, mem.readU16(proc_ptr +% 0x2C)) *% 100, @as(i32, mem.readU16(proc_ptr +% 0x2A)));
            mem.writeU8(proc_ptr +% 0x2F, @truncate(@as(u32, @bitCast(pct))));
            mem.writeU16(proc_ptr +% 0x2C, mem.readU16(proc_ptr +% 0x2C) +% 1);
        }
    } else {
        if (@as(i16, @truncate(facade.cycle.dequeueExtendedRemoteActionCommandPacketNative(mem.readU32(proc_ptr +% 0x24)))) != -1) {
            mem.writeU32(proc_ptr +% 0x24, mem.readU32(proc_ptr +% 0x24) +% 0x80);
            const pct: i32 = @divTrunc(@as(i32, mem.readU16(proc_ptr +% 0x2C)) *% 100, @as(i32, mem.readU16(proc_ptr +% 0x2A)));
            mem.writeU8(proc_ptr +% 0x2F, @truncate(@as(u32, @bitCast(pct))));
            mem.writeU16(proc_ptr +% 0x2C, mem.readU16(proc_ptr +% 0x2C) +% 1);
        }
    }
    if (mem.readU32(proc_ptr +% 0x20) != 0) {
        rt.r[0] = proc_ptr;
        _ = shared.callAbiPreservingLr(math.callViaR1, 0x0803465B);
    }
    if (mem.readU16(proc_ptr +% 0x2C) >= mem.readU16(proc_ptr +% 0x2A)) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x0803466B);
    }
}


/// Step link data recv proc (`0x080345B0`).
pub fn stepLinkDataRecvProc() callconv(.c) void {
    if (!abi.enter(0x080345B0)) return;
        stepLinkDataRecvProcNative();
        abi.retLr();
}


/// Spawn `link_transfer_proc_def` (`0x0828_C9DC`) for `(buf, len, hdr, mode)`, returning `-1` if `len > 0x7FFF80` (`0x08034678`).
pub fn spawnLinkTransferProcNative(buf: u32, len: u32, hdr: u32, mode: u8) i32 {
    if (len > 0x7FFF80) return -1;
    var chunks: u16 = @truncate((len >> 7) +% 1);
    const rem: u32 = len & 0x7F;
    if (rem != 0) chunks +%= 1;

    rt.r[0] = types.addr.link_transfer_proc_def;
    rt.r[1] = 0;
    _ = shared.callAbiPreservingLr(proc.procSpawnChildAbi, 0x080346B7);
    const proc_ptr = rt.r[0];
    mem.writeU32(proc_ptr +% 0x24, buf);
    mem.writeU8(proc_ptr +% 0x28, mode);
    mem.writeU32(proc_ptr +% 0x20, hdr);
    mem.writeU16(proc_ptr +% 0x2A, chunks);
    mem.writeU8(proc_ptr +% 0x2E, @truncate(rem));
    mem.writeU8(proc_ptr +% 0x2F, 0);
    mem.writeU16(proc_ptr +% 0x2C, 0);
    return 0;
}


/// Spawn link transfer proc (`0x08034678`).
pub fn spawnLinkTransferProc() callconv(.c) void {
    if (!abi.enter(0x08034678)) return;
        const res = spawnLinkTransferProcNative(rt.r[0], rt.r[1], rt.r[2], @truncate(rt.r[3]));
        rt.r[0] = @bitCast(res);
        abi.retLr();
}


/// Clear `ai_turn_active_flag` and dispatch AI turn UI (`battle_ui_mode_4220 == 0` -> poll, `== 4` -> step) (`0x080347BC`).
pub fn stepAiTurnUiDispatchNative() void {
    mem.writeU8(types.addr.ai_turn_active_flag, 0);
    const mode = mem.readU16(types.addr.battle_ui_mode_4220);
    if (mode == 0) {
        pollAiActionCommandAndStartNative();
    } else if (mode == 4) {
        stepAiActionExecutionNative();
    }
}


/// Step AI turn UI dispatch (`0x080347BC`).
pub fn stepAiTurnUiDispatch() callconv(.c) void {
    if (!abi.enter(0x080347BC)) return;
        stepAiTurnUiDispatchNative();
        abi.retLr();
}


/// Update AI camera/fast-forward and poll `ai_scratch_50f0`; when ready, enter `ai_state_51b0=3, substate=0, mode=4` (`0x080347EC`).
pub fn pollAiActionCommandAndStartNative() void {
    updateAiTurnCameraAndFastForwardNative();
    if (@as(i16, @truncate(facade.cycle.dequeueRemoteActionCommandPacketNative(types.addr.ai_scratch_50f0))) != -1) {
        mem.writeU16(types.addr.ai_state_51b0, 3);
        mem.writeU16(types.addr.ai_action_substate_5010, 0);
        mem.writeU16(types.addr.battle_ui_mode_4220, 4);
    }
}


/// Poll AI action command and start (`0x080347EC`).
pub fn pollAiActionCommandAndStart() callconv(.c) void {
    if (!abi.enter(0x080347EC)) return;
        pollAiActionCommandAndStartNative();
        abi.retLr();
}


/// Update AI camera/fast-forward, step `dispatchAiUnitActionSubstateNative`, reset `battle_ui_mode_4220=0` when `ai_state_51b0==2` (`0x0803482C`).
pub fn stepAiActionExecutionNative() void {
    updateAiTurnCameraAndFastForwardNative();
    ai.actions.dispatchAiUnitActionSubstateNative();
    if (mem.readU16(types.addr.ai_state_51b0) == 2) {
        mem.writeU16(types.addr.battle_ui_mode_4220, 0);
    }
}


/// Step AI action execution (`0x0803482C`).
pub fn stepAiActionExecution() callconv(.c) void {
    if (!abi.enter(0x0803482C)) return;
        stepAiActionExecutionNative();
        abi.retLr();
}


/// Write unit move origin/target + packed path nibbles into `action_cmd_packet_buf` when `ai_turn_active_flag != 1` (`0x080348BC`).
pub fn commitUnitMoveActionPacketNative() void {
    if (mem.readU8(types.addr.ai_turn_active_flag) == 1) return;
    const pkt = types.addr.action_cmd_packet_buf;
    mem.writeU8(pkt +% 2, @truncate(mem.readU16(types.addr.unit_move_target)));
    mem.writeU8(pkt +% 3, @truncate(mem.readU16(types.addr.unit_move_target +% 2)));
    mem.writeU8(pkt +% 4, @truncate(mem.readU16(types.addr.unit_move_origin)));
    mem.writeU8(pkt +% 5, @truncate(mem.readU16(types.addr.unit_move_origin +% 2)));
    pathfinding.packPathDirectionsToNibblesNative(types.addr.path_step_buf, pkt +% 0xC);
    mem.writeU8(types.addr.ai_turn_active_flag, 1);
}


/// Commit unit move action packet (`0x080348BC`).
pub fn commitUnitMoveActionPacket() callconv(.c) void {
    if (!abi.enter(0x080348BC)) return;
        commitUnitMoveActionPacketNative();
        abi.retLr();
}


/// Build type-`0xC` weather action packet in `action_cmd_packet_buf` and enqueue locally (`0x08034940`).
pub fn sendWeatherActionPacketNative(cmd_arg: u8) void {
    const pkt = types.addr.action_cmd_packet_buf;
    const wts = types.addr.weather_turn_state;
    mem.writeU8(pkt, 0xC);
    mem.writeU8(pkt +% 6, cmd_arg);
    mem.writeU8(pkt +% 7, mem.readU8(wts));
    mem.writeU8(pkt +% 0xC, mem.readU8(wts +% 1));
    mem.writeU8(pkt +% 0xD, mem.readU8(wts +% 2));
    for (0..4) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(pkt +% 0xE +% off, mem.readU8(wts +% 4 +% off));
    }
    facade.cycle.enqueueLocalActionCommandPacketNative(pkt);
}


/// Send weather action packet (`0x08034940`).
pub fn sendWeatherActionPacket() callconv(.c) void {
    if (!abi.enter(0x08034940)) return;
        sendWeatherActionPacketNative(@truncate(rt.r[0]));
        abi.retLr();
}


/// Step AI camera/cursor, handle B fast-forward (`ui.uiSendPacket4Cmd39Abi`), and attach battle preview mode `3` (`0x080349EC`).
pub fn updateAiTurnCameraAndFastForwardNative() void {
    map.cursor_fog.stepCameraTargetTowardsGoalNative();
    map.cursor_fog.stepAiDpadCursorRepeatNative();
    map.cursor_fog.updateCameraFollowCursorNative();
    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 2) != 0) {
        _ = shared.callAbiPreservingLr(ui.screens.uiSendPacket4Cmd39Abi, 0x08034A0D);
    }
    battle.damage.attachBattlePreviewModeProcNative(3);
}


/// Update AI turn camera and fast-forward (`0x080349EC`).
pub fn updateAiTurnCameraAndFastForward() callconv(.c) void {
    if (!abi.enter(0x080349EC)) return;
        updateAiTurnCameraAndFastForwardNative();
        abi.retLr();
}


/// Main 18-entry turn phase state machine (`turn_phase 0..17`) gated by `battle_lock_a`/`battle_lock_b`/`co_power_wait_proc_def` (`0x08034A1C`).
pub fn stepTurnPhaseStateMachineNative() void {
    if (mem.readI16(types.addr.battle_lock_a) == 0 and mem.readI16(types.addr.battle_lock_b) == 0) {
        const phase = mem.readU16(types.addr.turn_phase);
        if (phase <= 17) {
            switch (phase) {
                0, 9 => {},
                1 => checkDayLimitAndResolveVictoryNative(),
                2 => beginTurnStartUiTransitionNative(),
                3 => advanceTurnBannerAndActiveArmyNative(),
                4 => waitTurnPhaseAudioAndAdvance11Native(),
                5 => battle.preview.dispatchBattleSubstateNative(),
                6 => {
                    if (mem.readI16(types.addr.battle_turn_counter) == 0) {
                        ai.actions.stepAiTurnStateMachineNative();
                    }
                },
                7 => {
                    _ = shared.callAbiPreservingLr(facade.cycle.refreshFogAndAdvancePhase8, 0x08034AC5);
                },
                8 => {
                    _ = shared.callAbiPreservingLr(facade.phase_ui.turnClearOverlaySetPhase10Abi, 0x08034ACB);
                },
                10 => dispatchTurnControllerPhaseNative(),
                11 => beginActiveArmyTurnPhaseNative(),
                12 => applyDailyTurnUpkeepAndAdvancePhaseNative(),
                13 => {
                    _ = shared.callAbiPreservingLr(facade.phase_ui.turnPromotePendingSubPhaseAbi, 0x08034AF7);
                },
                14 => {
                    _ = shared.callAbiPreservingLr(state.init.stateSetTurnPhase0FAbi, 0x08034AFD);
                },
                15 => stepTurnPhase14EventCheckNative(),
                16 => stepAiTurnUiDispatchNative(),
                17 => {
                    finishCoPowerProcAndAdvancePhase5Native();
                    return;
                },
                else => unreachable,
            }
        }
    }

    if (mem.readU16(types.addr.turn_phase) != 6 and mem.readU16(types.addr.pending_turn_phase) != 6) {
        return;
    }
    rt.r[0] = types.addr.co_power_wait_proc_def;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x08034B21);
    const wait_slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (wait_slot == -1 and mem.readI16(types.addr.battle_lock_a) != 0) {
        return;
    }
    battle.damage.attachBattlePreviewModeProcNative(3);
}


/// Step turn phase state machine (`0x08034A1C`).
pub fn stepTurnPhaseStateMachine() callconv(.c) void {
    if (!abi.enter(0x08034A1C)) return;
        stepTurnPhaseStateMachineNative();
        abi.retLr();
}


/// Reset battle UI defaults, then set `mode_flag_09` and controller defaults from `game_mode` (`0x08034B50`).
pub fn initBattleUiModeAndSettingsNative() void {
    resetBattleUiStateDefaultsNative();
    const bui = types.addr.battle_ui_state;
    const gm = mem.readU8(bui +% types.BattleUiState.game_mode_off);
    if (gm == 0) {
        mem.writeU8(bui +% types.BattleUiState.mode_flag_09_off, 1);
    } else if (gm > 2) {
        mem.writeU8(bui +% types.BattleUiState.mode_flag_09_off, @truncate(mem.readU16(types.addr.result_summary_buf +% 0x1A)));
    } else {
        mem.writeU8(bui +% types.BattleUiState.mode_flag_09_off, @truncate(mem.readU16(types.addr.result_summary_buf +% 0x1A)));
        mem.writeU8(bui +% 0x39, 1);
        mem.writeU8(bui +% 0x3A, 2);
        mem.writeU8(bui +% 0x3B, 2);
        mem.writeU8(bui +% 0x3C, 2);
    }
}


/// Init battle UI mode and settings (`0x08034B50`).
pub fn initBattleUiModeAndSettings() callconv(.c) void {
    if (!abi.enter(0x08034B50)) return;
        initBattleUiModeAndSettingsNative();
        abi.retLr();
}


/// Reset battle UI state defaults (`0x08034BA8`).
pub fn resetBattleUiStateDefaultsNative() void {
    mem.writeU32(types.addr.co_command_menu_cursor, 0);
    mem.writeU32(types.addr.field_options_menu_cursor, 0);
    const bui = types.addr.battle_ui_state;
    mem.writeU8(bui +% 0x39, 1);
    mem.writeU8(bui +% 0x3A, 1);
    mem.writeU8(bui +% 0x3B, 1);
    mem.writeU8(bui +% 0x3C, 1);
    mem.writeU8(bui +% 0x34, 1);
    mem.writeU8(bui +% 0x35, 2);
    mem.writeU8(bui +% 0x36, 3);
    mem.writeU8(bui +% 0x37, 4);
    mem.writeU8(bui +% 0x3E, 1);
    mem.writeU8(bui +% 0x3F, 2);
    mem.writeU8(bui +% 0x40, 4);
    mem.writeU8(bui +% 0x41, 3);
    _ = shared.callAbiPreservingLr(state.init.stateInitDefaultPlayerOrderAbi, 0x08034BFB);
    mem.writeU8(bui +% 0x30, 0);
    mem.writeU8(bui +% 0x31, 0);
    mem.writeU32(bui +% 0x28, 1000);
    mem.writeU32(bui +% 0x24, 0);
    mem.writeU32(bui +% 0x14, 0);
    mem.writeU32(bui +% 0x18, 0);
    mem.writeU32(bui +% 0x1C, 0);
    mem.writeU32(bui +% 0x20, 0);
    mem.writeU8(bui +% 0x0D, 0);
    mem.writeU8(bui +% 0x2F, 0);
    mem.writeU8(bui +% 0x2C, 0);
    mem.writeU8(bui +% 0x2D, 0);
    mem.writeU8(bui +% 0x2E, 0);
    mem.writeU8(bui +% 0x04, 3);
    mem.writeU8(bui +% 0x05, 1);
    mem.writeU8(bui +% 0x06, 0);
    mem.writeU8(bui +% 0x08, 1);
    mem.writeU8(bui +% 0x09, @truncate(mem.readU16(types.addr.result_summary_buf +% 0x1A)));
    const gm = mem.readU8(bui +% 1);
    mem.writeU8(bui +% 0x07, if (gm >= 2 and gm <= 3) 1 else 0);
}


/// Reset battle UI state defaults (`0x08034BA8`).
pub fn resetBattleUiStateDefaults() callconv(.c) void {
    if (!abi.enter(0x08034BA8)) return;
        resetBattleUiStateDefaultsNative();
        abi.retLr();
}


/// Check day limit at turn start and resolve property-count tiebreak victory (`0x08034D68`).
pub fn checkDayLimitAndResolveVictoryNative() void {
    _ = shared.callAbiPreservingLr(cutscene.cutsceneFlagSetAbi, 0x08034D6F);
    const day_limit = mem.readU8(types.addr.battle_ui_state +% 0x30);
    if (day_limit == 0 or facade.cycle.willNextTurnAdvanceDayNative() == 0 or day_limit != mem.readU8(types.addr.day_counter)) {
        mem.writeU16(types.addr.turn_phase, 2);
        return;
    }

    _ = shared.callAbiPreservingLr(cutscene.cutsceneFlagClearAbi, 0x08034DA5);
    const entity_base = mem.readU32(types.addr.entity_table_ptr);
    var max_props: u8 = 0;
    var army: u8 = 1;
    while (army <= 4) : (army += 1) {
        if (unit.records.isArmyAliveNative(army) == 0) continue;
        const prop_cnt = mem.readU8(entity_base +% (@as(u32, army) *% @as(u32, types.entity_stride)) +% types.UnitEntity.zone_prop_count_10_off);
        if (prop_cnt > max_props) max_props = prop_cnt;
    }

    army = 1;
    while (army <= 4) : (army += 1) {
        if (unit.records.isArmyAliveNative(army) == 0) continue;
        const prop_cnt = mem.readU8(entity_base +% (@as(u32, army) *% @as(u32, types.entity_stride)) +% types.UnitEntity.zone_prop_count_10_off);
        if (prop_cnt < max_props) {
            battle.combat_flow.markArmyDefeatedNative(army, 0x40);
        }
    }

    unit.records.reviveAlliedDefeatedArmiesNative();
    battle.combat_flow.finishBattleAndAdvancePhaseNative();
    mem.writeU16(types.addr.turn_phase, 0xE);
}


/// Check day limit and resolve victory (`0x08034D68`).
pub fn checkDayLimitAndResolveVictory() callconv(.c) void {
    if (!abi.enter(0x08034D68)) return;
        checkDayLimitAndResolveVictoryNative();
        abi.retLr();
}


/// Begin turn-start UI transition and set `turn_phase = 3` (`0x08034E1C`).
pub fn beginTurnStartUiTransitionNative() void {
    if (facade.cycle.hasMultipleHumanTeamsAliveNative() != 0) {
        _ = shared.callAbiPreservingLr(unit.overlay.unitJoinProcSpawnAbi, 0x08034E2D);
    }
    _ = shared.callAbiPreservingLr(ui.dialogs.uiDlgBgTileSetup6Abi, 0x08034E31);
    _ = shared.callAbiPreservingLr(cutscene.cutsceneFlagSetAbi, 0x08034E35);
    mem.writeU16(types.addr.turn_phase, 3);
}


/// Begin turn-start UI transition (`0x08034E1C`).
pub fn beginTurnStartUiTransition() callconv(.c) void {
    if (!abi.enter(0x08034E1C)) return;
        beginTurnStartUiTransitionNative();
        abi.retLr();
}


/// Show pass-and-play turn banner if multi-human, else advance active army/day and set `turn_phase = 4` (`0x08034EE8`).
pub fn advanceTurnBannerAndActiveArmyNative() void {
    if (facade.cycle.hasMultipleHumanTeamsAliveNative() != 0) {
        const entity_base = mem.readU32(types.addr.entity_table_ptr);
        const cur_army = mem.readU16(types.addr.active_cursor_state);
        const next_army = facade.cycle.findNextAliveArmyNative(cur_army);
        const ent = entity_base +% (@as(u32, next_army) *% @as(u32, types.entity_stride));
        const co_m1: u32 = @as(u32, mem.readU8(ent +% 0x1A)) -% 1;
        rt.r[0] = 0x14D;
        rt.r[1] = @as(u16, @truncate(co_m1));
        _ = shared.callAbiPreservingLr(battle.scene_ui.battleCopyIconTilesAndReturnAreaAbi, 0x08034F21);

        const pal_idx = mem.readU8(types.addr.battle_menu_icon_gfx_table +% (co_m1 << 3) +% 4);
        rt.r[0] = types.addr.turn_banner_pal_rom +% (@as(u32, pal_idx) << 5);
        rt.r[1] = 0x98 << 2;
        rt.r[2] = 0x20;
        _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x08034F39);

        rt.r[0] = 0x38;
        rt.r[1] = types.addr.turn_next_phase_str;
        _ = shared.callAbiPreservingLr(facade.phase_ui.turnResolveFactionSlotAndDrawAbi, 0x08034F41);

        const next_army2 = facade.cycle.findNextAliveArmyNative(mem.readU16(types.addr.active_cursor_state));
        const co_id2 = mem.readU8(mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, next_army2) *% @as(u32, types.entity_stride)) +% 0x1A);
        rt.r[0] = 0x4E;
        rt.r[1] = mem.readU32(types.addr.co_name_ptr_table +% (@as(u32, co_id2) << 2));
        _ = shared.callAbiPreservingLr(facade.phase_ui.turnCenterPromptWithBracketsAbi, 0x08034F63);

        const bob_idx = (mem.readU32(types.addr.frame_gate_mask) / 3) % 10;
        const bob_y = mem.readU16(types.addr.turn_prompt_bob_table +% (bob_idx << 1)) +% 0x68;
        rt.r[0] = bob_y;
        rt.r[1] = types.addr.turn_press_a_str;
        _ = shared.callAbiPreservingLr(facade.phase_ui.turnResolveFactionSlotAndDrawAbi, 0x08034F83);

        const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
        if ((keys & 1) == 0) return;
    }

    facade.cycle.advanceActiveArmyAndDayNative();
    _ = shared.callAbiPreservingLr(battle.scene_ui.battleBeginArmyTurnForwardAbi, 0x08034F99);
    rt.r[0] = mem.readU8(types.addr.active_cursor_state);
    _ = shared.callAbiPreservingLr(co.coEntityActiveFlagClearAbi, 0x08034FA1);
    _ = shared.callAbiPreservingLr(unit.overlay.unitMapOverlayRefreshAbi, 0x08034FA5);
    ai.scoring.rebuildAllArmiesAiStrategicRoutesNative();
    if (facade.cycle.hasMultipleHumanTeamsAliveNative() != 0) {
        _ = shared.callAbiPreservingLr(unit.overlay.unitLoadProcSpawnAbi, 0x08034FB7);
    }
    noopTurnHookNative();
    _ = shared.callAbiPreservingLr(sound.startWarRoomMusicProcAbi, 0x08034FBF);
    mem.writeU16(types.addr.turn_phase, 4);
}


/// Advance turn banner and active army (`0x08034EE8`).
pub fn advanceTurnBannerAndActiveArmy() callconv(.c) void {
    if (!abi.enter(0x08034EE8)) return;
        advanceTurnBannerAndActiveArmyNative();
        abi.retLr();
}


/// Empty turn hook stub (`0x08035000`).
pub fn noopTurnHookNative() void {}


/// No-op turn hook (`0x08035000`).
pub fn noopTurnHook() callconv(.c) void {
    if (!abi.enter(0x08035000)) return;
    if (comptime hal.config.is_native) {
        noopTurnHookNative();
        abi.retLr();
        return;
    }
    abi.fetches(3);
    rt.recompReturn(rt.r[14]);
}


/// Dispatch turn phase according to active army controller type (`0x0803502C`).
pub fn dispatchTurnControllerPhaseNative() void {
    battle.damage.attachBattlePreviewModeProcNative(0);
    const army = mem.readU16(types.addr.active_cursor_state);
    const ent = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, army) *% @as(u32, types.entity_stride));
    const ctrl = mem.readU8(ent +% 0x1B);
    const idx = @as(u32, ctrl) -% 1;
    if (idx > 5) return;
    switch (idx) {
        0 => mem.writeU16(types.addr.turn_phase, 5),
        1 => {
            if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0 and
                state.link.getLocalLinkPlayerSlotNative() != 0)
            {
                mem.writeU16(types.addr.turn_phase, 0x10);
            } else {
                mem.writeU16(types.addr.ai_state_51b0, 0);
                mem.writeU16(types.addr.turn_phase, 6);
            }
        },
        2, 3, 4, 5 => mem.writeU16(types.addr.turn_phase, 0x10),
        else => unreachable,
    }
}


/// Dispatch turn controller phase (`0x0803502C`).
pub fn dispatchTurnControllerPhase() callconv(.c) void {
    if (!abi.enter(0x0803502C)) return;
        dispatchTurnControllerPhaseNative();
        abi.retLr();
}


/// Wait until turn banner audio proc clears, then advance to `turn_phase = 11` (`0x080350C0`).
pub fn waitTurnPhaseAudioAndAdvance11Native() void {
    _ = shared.callAbiPreservingLr(sound.isBgmFadeProcActive, 0x080350C7);
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        mem.writeU16(types.addr.turn_phase, 0xB);
    }
}


/// Wait for turn phase audio and advance to 11 (`0x080350C0`).
pub fn waitTurnPhaseAudioAndAdvance11() callconv(.c) void {
    if (!abi.enter(0x080350C0)) return;
        waitTurnPhaseAudioAndAdvance11Native();
        abi.retLr();
}


/// Wait for CO wait proc, focus camera, apply CO turn passive, init HUD & weather, set `turn_phase = 12` (`0x080350DC`).
pub fn beginActiveArmyTurnPhaseNative() void {
    rt.r[0] = types.addr.co_power_wait_proc_def;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x080350E5);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    rt.r[0] = 0;
    _ = shared.callAbiPreservingLr(unit.overlay.unitBgVramTilesUploadAbi, 0x080350F7);

    const cur_army = mem.readU16(types.addr.active_cursor_state);
    const ent = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, cur_army) *% @as(u32, types.entity_stride));
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) == 0 or
        mem.readU8(ent +% 0x1B) == 1)
    {
        const sx = mem.readU8(ent +% types.UnitEntity.saved_cursor_x_off);
        const sy = mem.readU8(ent +% types.UnitEntity.saved_cursor_y_off);
        ui.hud.focusCursorAndPanCameraNative(sx, sy);
    }

    rt.r[0] = types.addr.co_power_wait_proc_def;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x08035137);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    rt.r[0] = mem.readU8(types.addr.active_cursor_state);
    _ = shared.callAbiPreservingLr(co.coThemeBgmTriggerAbi, 0x0803514B);
    ui.hud.initHudPanelStateNative();
    syncAndSpawnWeatherTransitionProcNative();
    mem.writeU16(types.addr.turn_phase, 0xC);
}


/// Begin active army turn phase (`0x080350DC`).
pub fn beginActiveArmyTurnPhase() callconv(.c) void {
    if (!abi.enter(0x080350DC)) return;
        beginActiveArmyTurnPhaseNative();
        abi.retLr();
}


/// Apply daily upkeep and transition `turn_phase` to `8` on day 1 else `7` (`0x08035170`).
pub fn applyDailyTurnUpkeepAndAdvancePhaseNative() void {
    _ = shared.callAbiPreservingLr(unit.overlay.unitMovePromptProcSpawnAbi, 0x08035177);
    const day = mem.readU16(types.addr.day_counter);
    mem.writeU16(types.addr.turn_phase, if (day == 1) 8 else 7);
}


/// Apply daily turn upkeep and advance phase (`0x08035170`).
pub fn applyDailyTurnUpkeepAndAdvancePhase() callconv(.c) void {
    if (!abi.enter(0x08035170)) return;
        applyDailyTurnUpkeepAndAdvancePhaseNative();
        abi.retLr();
}


/// Poll active script slots; when idle, finalize turn end UI and reset `turn_phase = 0` (`0x080351C8`).
pub fn stepTurnPhase14EventCheckNative() void {
    _ = shared.callAbiPreservingLr(state.init.stateScriptPoolLookupAAbi, 0x080351CF);
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        _ = shared.callAbiPreservingLr(ui.screens.uiSpawnProc39EFCAbi, 0x080351DB);
        mem.writeU16(types.addr.turn_phase, 0);
    }
}


/// Step turn phase 14/15 event check (`0x080351C8`).
pub fn stepTurnPhase14EventCheck() callconv(.c) void {
    if (!abi.enter(0x080351C8)) return;
        stepTurnPhase14EventCheckNative();
        abi.retLr();
}


/// Transition `turn_phase = 17` (`0x11`) (`0x080351E8`).
pub fn enterTurnPhase17Native() void {
    mem.writeU16(types.addr.turn_phase, 0x11);
}


/// Enter turn phase 17 (`0x080351E8`).
pub fn enterTurnPhase17() callconv(.c) void {
    if (!abi.enter(0x080351E8)) return;
    if (comptime hal.config.is_native) {
        enterTurnPhase17Native();
        abi.retLr();
        return;
    }
    abi.fetches(5);
    rt.r[1] = types.addr.turn_phase;
    abi.setRegNz(&rt.r[0], 0x11);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]);
}


/// Flush pending CO Power proc callback if `co_power_proc_flag_31f4 != 0` and return to `turn_phase = 5` (`0x080351F4`).
pub fn finishCoPowerProcAndAdvancePhase5Native() void {
    if (mem.readU16(types.addr.co_power_proc_flag_31f4) != 0) {
        _ = shared.callAbiPreservingLr(state.init.stateOpenDefaultFramedWindowAbi, 0x08035203);
        _ = shared.callAbiPreservingLr(state.init.stateIncrTurnSubCounterAAbi, 0x08035207);
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 0);
    }
    mem.writeU16(types.addr.turn_phase, 5);
}


/// Finish CO Power proc and advance to phase 5 (`0x080351F4`).
pub fn finishCoPowerProcAndAdvancePhase5() callconv(.c) void {
    if (!abi.enter(0x080351F4)) return;
        finishCoPowerProcAndAdvancePhase5Native();
        abi.retLr();
}


/// Decrement `battle_turn_counter` by 1 if nonzero (`0x0803525C`).
pub fn decrementBattleTurnCounterNative() void {
    const cnt = mem.readI16(types.addr.battle_turn_counter);
    if (cnt != 0) {
        mem.writeU16(types.addr.battle_turn_counter, @as(u16, @bitCast(cnt)) -% 1);
    }
}


/// Decrement battle turn counter (`0x0803525C`).
pub fn decrementBattleTurnCounter() callconv(.c) void {
    if (!abi.enter(0x0803525C)) return;
        decrementBattleTurnCounterNative();
        abi.retLr();
}


/// Load weather OBJ tiles to VRAM and copy weather palette to palette slot 0 (`0x08035274`).
pub fn loadWeatherTilesAndPaletteNative(weather_id: u16) void {
    const tiles_src = types.addr.weather_tiles_rom +% (if (weather_id == 1) @as(u32, 0xE00) else 0);
    rt.r[0] = tiles_src;
    rt.r[1] = types.addr.vram_weather_tiles_dst;
    rt.r[2] = 0xE00;
    _ = shared.callAbiPreservingLr(dma.copyAutoAbi, 0x08035293);

    rt.r[0] = mem.readU32(types.addr.weather_pal_table +% (@as(u32, weather_id) << 3));
    rt.r[1] = 0;
    rt.r[2] = 0x100;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x080352A5);
}


/// Load weather tiles and palette (`0x08035274`).
pub fn loadWeatherTilesAndPalette() callconv(.c) void {
    if (!abi.enter(0x08035274)) return;
        loadWeatherTilesAndPaletteNative(@truncate(rt.r[0]));
        abi.retLr();
}


/// Sync random weather and spawn weather transition proc if pending weather differs from active (`0x08035454`).
pub fn syncAndSpawnWeatherTransitionProcNative() void {
    const pending_addr = types.addr.battle_ui_state +% types.BattleUiState.pending_weather_off;
    facade.cycle.syncRandomWeatherStartNative(mem.readU8(pending_addr));
    const cur_w = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off);
    const new_pending = mem.readU8(pending_addr);
    if (cur_w == new_pending) return;

    rt.r[0] = types.addr.weather_transition_proc_def;
    rt.r[1] = 0;
    _ = shared.callAbiPreservingLr(proc.procSpawnChildAbi, 0x08035475);
    mem.writeU16(rt.r[0] +% 0x20, mem.readU8(pending_addr));
}


/// Sync and spawn weather transition proc (`0x08035454`).
pub fn syncAndSpawnWeatherTransitionProc() callconv(.c) void {
    if (!abi.enter(0x08035454)) return;
        syncAndSpawnWeatherTransitionProcNative();
        abi.retLr();
}


/// Initialize battle weather turn state and CO modifiers across active armies 1..4 (`0x080356EC`).
pub fn initWeatherOverlayForBattleNative() void {
    const wts = types.addr.weather_turn_state;
    mem.writeU8(wts +% 1, 6);
    mem.writeU8(wts +% 2, 6);

    const entity_base = mem.readU32(types.addr.entity_table_ptr);
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    var army: u32 = 1;
    while (army <= 4) : (army += 1) {
        const ent = entity_base +% (army *% @as(u32, types.entity_stride));
        if (mem.readU8(ent +% 0x1B) != 0) {
            mem.writeU8(wts +% 1, mem.readU8(wts +% 1) -% 1);
            mem.writeU8(wts +% 2, mem.readU8(wts +% 2) -% 1);

            const co_off = types.CoData.coOffset(mem.readU8(ent +% types.UnitEntity.co_id_off), co_enabled);
            const co_entry = types.addr.co_data_table +% co_off;
            mem.writeU8(wts +% 1, mem.readU8(wts +% 1) +% mem.readU8(co_entry +% 5));
            mem.writeU8(wts +% 2, mem.readU8(wts +% 2) +% mem.readU8(co_entry +% 4));
        }
        mem.writeU8(0x0300_4883 +% army, 0);
    }

    _ = shared.callAbiPreservingLr(facade.phase_ui.turnCommitWeatherSubwindowsAbi, 0x080357B5);
}


/// Initialize weather overlay for battle (`0x080356EC`).
pub fn initWeatherOverlayForBattle() callconv(.c) void {
    if (!abi.enter(0x080356EC)) return;
        initWeatherOverlayForBattleNative();
        abi.retLr();
}


/// Return unit anim slot flag (`4` or `15`) by `(idx & 1)` (`0x08035A3C`).
pub fn getUnitAnimSlotFlagNative(idx: i16) i16 {
    const off: u32 = @as(u32, @intCast(@as(i32, idx) & 1)) << 1;
    return mem.readI16(types.addr.unit_anim_flag_table +% off);
}


/// Get unit anim slot flag (`0x08035A3C`).
pub fn getUnitAnimSlotFlag() callconv(.c) void {
    if (!abi.enter(0x08035A3C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(@as(i32, getUnitAnimSlotFlagNative(@bitCast(@as(u16, @truncate(rt.r[0]))))));
        abi.retLr();
        return;
    }
    abi.fetches(11);
    rt.r[2] = types.addr.unit_anim_flag_table;
    abi.setRegNz(&rt.r[0], rt.sext16(@truncate(rt.r[0])));
    abi.setRegNz(&rt.r[1], 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.setRegNz(&rt.r[0], rt.r[0] << 1);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
    abi.setRegNz(&rt.r[1], 0x0);
    rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
    rt.recompReturn(rt.r[14]);
}


/// Read anim descriptor `+0x18` halfword, doubling with signed 15-bit sign extension unless `mode_flag_09 == 1` (`0x08035A54`).
pub fn getAnimDescriptorHalfwordNative(anim_id: u16) i16 {
    const entry = types.addr.unit_anim_desc_table +% (@as(u32, anim_id) *% types.unit_anim_desc_stride);
    const raw_u16 = mem.readU16(entry +% 0x18);
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.mode_flag_09_off) == 1) {
        return @bitCast(raw_u16);
    }
    const doubled: u32 = @as(u32, raw_u16) << 17;
    return @truncate(@as(i32, @bitCast(doubled)) >> 16);
}


/// Get anim descriptor halfword (`0x08035A54`).
pub fn getAnimDescriptorHalfword() callconv(.c) void {
    if (!abi.enter(0x08035A54)) return;
        rt.r[0] = @bitCast(@as(i32, getAnimDescriptorHalfwordNative(@truncate(rt.r[0]))));
        abi.retLr();
}


/// Return `u32` script pointer at `unit_anim_desc_table[anim_id].+0x14` (`0x08035ABC`).
pub fn getAnimDescriptorScriptPtrNative(anim_id: u16) u32 {
    const entry = types.addr.unit_anim_desc_table +% (@as(u32, anim_id) *% types.unit_anim_desc_stride);
    return mem.readU32(entry +% 0x14);
}


/// Get anim descriptor script pointer (`0x08035ABC`).
pub fn getAnimDescriptorScriptPtr() callconv(.c) void {
    if (!abi.enter(0x08035ABC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getAnimDescriptorScriptPtrNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(11);
    abi.setRegNz(&rt.r[0], @as(u16, @truncate(rt.r[0])));
    rt.r[2] = types.addr.unit_anim_desc_table;
    abi.setRegNz(&rt.r[1], rt.r[0] << 3);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
    abi.setRegNz(&rt.r[1], rt.r[1] << 2);
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x14, true);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
    rt.r[0] = abi.read32(rt.r[1] +% 0x0);
    rt.recompReturn(rt.r[14]);
}


/// Return `1` if `slot_ptr` sits on sea terrain (`terrain_id == 2`), else `0` (`0x08035BE0`).
pub fn isUnitAnimSlotOnSeaTileNative(slot_ptr: u32) u8 {
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const tx: i32 = @divTrunc(@as(i32, mem.readI16(slot_ptr +% 0x14)) +% 8, 16);
    const ty: i32 = @divTrunc(@as(i32, mem.readI16(slot_ptr +% 0x16)) +% 8, 16);
    const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @bitCast(ty)) << 1));
    const terrain = mem.readU8(cam +% types.MapWorkspace.fog_overlay_layer_off +% row_off +% @as(u32, @bitCast(tx))) & 0x1F;
    return if (terrain == 2) 1 else 0;
}


/// Check if unit anim slot is on sea tile (`0x08035BE0`).
pub fn isUnitAnimSlotOnSeaTile() callconv(.c) void {
    if (!abi.enter(0x08035BE0)) return;
        rt.r[0] = isUnitAnimSlotOnSeaTileNative(rt.r[0]);
        abi.retLr();
}


/// Return `1` if current battle weather is Rain (`1`), else `0` (`0x08035C3C`).
pub fn isRainWeatherActiveNative() u8 {
    return if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off) == 1) 1 else 0;
}


/// Check if rain weather is active (`0x08035C3C`).
pub fn isRainWeatherActive() callconv(.c) void {
    if (!abi.enter(0x08035C3C)) return;
        rt.r[0] = isRainWeatherActiveNative();
        abi.retLr();
}


/// Select unit movement SFX ID for `slot_ptr` based on sea tile, rain weather, or 19-arm terrain table (`0x08035C54`).
pub fn selectUnitMoveSfxIdNative(slot_ptr: u32) u16 {
    if (isUnitAnimSlotOnSeaTileNative(slot_ptr) != 0) return 0x2D;
    if (isRainWeatherActiveNative() != 0) return 0x43;

    const cam = mem.readU32(types.addr.camera_state_ptr);
    const tx: i32 = @divTrunc(@as(i32, mem.readI16(slot_ptr +% 0x14)) +% 8, 16);
    const ty: i32 = @divTrunc(@as(i32, mem.readI16(slot_ptr +% 0x16)) +% 8, 16);
    const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @bitCast(ty)) << 1));
    const terrain = mem.readU8(cam +% types.MapWorkspace.fog_overlay_layer_off +% row_off +% @as(u32, @bitCast(tx))) & 0x1F;

    return switch (terrain) {
        1, 5, 6, 8, 10, 11, 12, 14 => 0x29,
        2, 7, 9, 19 => 0x2D,
        3 => 0x4B,
        4, 13 => 0x47,
        else => 0,
    };
}


/// Select unit move SFX ID (`0x08035C54`).
pub fn selectUnitMoveSfxId() callconv(.c) void {
    if (!abi.enter(0x08035C54)) return;
        rt.r[0] = selectUnitMoveSfxIdNative(rt.r[0]);
        abi.retLr();
}


/// Fade out unit loop SFX proc volume and clear `on_idle` once timer exceeds `0x27F` (`0x08035D64`).
pub fn fadeUnitLoopSfxProcNative(proc_ptr: u32) void {
    if (mem.readI16(proc_ptr +% 0x1E) > 0x27F) {
        mem.writeU32(proc_ptr +% 8, 0);
    }
    const next_t: u16 = mem.readU16(proc_ptr +% 0x1E) +% 0x14;
    mem.writeU16(proc_ptr +% 0x1E, next_t);
    const vol1: i16 = @bitCast(0 -% next_t);
    rt.r[0] = types.addr.m4a_player_sfx_a;
    rt.r[1] = 1;
    rt.r[2] = @bitCast(@as(i32, vol1));
    _ = shared.callAbiPreservingLr(sound.m4aPlyFadeStepAbi, 0x08035D8B);

    const vol2: i16 = @bitCast(0 -% mem.readU16(proc_ptr +% 0x1E));
    rt.r[0] = types.addr.m4a_player_sfx_b;
    rt.r[1] = 1;
    rt.r[2] = @bitCast(@as(i32, vol2));
    _ = shared.callAbiPreservingLr(sound.m4aPlyFadeStepAbi, 0x08035D9B);
}


/// Fade unit loop SFX proc (`0x08035D64`).
pub fn fadeUnitLoopSfxProc() callconv(.c) void {
    if (!abi.enter(0x08035D64)) return;
        fadeUnitLoopSfxProcNative(rt.r[0]);
        abi.retLr();
}


/// Play terrain-aware move SFX or descriptor fixed SFX for `slot_ptr` (`0x08035DD0`).
pub fn playUnitAnimSlotSfxNative(slot_ptr: u32) void {
    const slot_type = mem.readU8(slot_ptr +% 9);
    const desc = types.addr.unit_anim_desc_table +% (@as(u32, slot_type) *% types.unit_anim_desc_stride);
    const toggle_off: u32 = if (mem.readU16(desc +% 0x1E) == 0x8000) mem.readU8(slot_ptr +% 0xC) & 1 else 0;
    if (slot_type == 1 or slot_type == 2) {
        if (mem.readU16(desc +% 0x1A) == 0) return;
        const type_off: u32 = if (slot_type == 2) 2 else 0;
        const sfx = selectUnitMoveSfxIdNative(slot_ptr);
        if (sfx == 0) return;
        const final_sfx: i16 = @truncate(@as(i32, @bitCast(@as(u32, sfx) +% toggle_off +% type_off)));
        rt.r[0] = @bitCast(@as(i32, final_sfx));
        _ = shared.callAbiPreservingLr(sound.playBgmOrSpawnWait, 0x08035E1F);
    } else if (mem.readU16(desc +% 0x1A) != 0) {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(desc +% 0x1A)));
        _ = shared.callAbiPreservingLr(sound.playBgmOrSpawnWait, 0x08035E33);
    }
}


/// Play unit anim slot SFX (`0x08035DD0`).
pub fn playUnitAnimSlotSfx() callconv(.c) void {
    if (!abi.enter(0x08035DD0)) return;
        playUnitAnimSlotSfxNative(rt.r[0]);
        abi.retLr();
}


/// Kill `unit_loop_sfx_proc_def` if descriptor `+0x1E != 0x8000`, then play anim slot SFX (`0x08035E38`).
pub fn stopUnitAnimSlotSfxNative(slot_ptr: u32) void {
    const slot_type = mem.readU8(slot_ptr +% 9);
    const desc = types.addr.unit_anim_desc_table +% (@as(u32, slot_type) *% types.unit_anim_desc_stride);
    if (mem.readU16(desc +% 0x1E) != 0x8000) {
        rt.r[0] = types.addr.unit_loop_sfx_proc_def;
        _ = shared.callAbiPreservingLr(proc.procKillByScriptDefAbi, 0x08035E59);
    }
    playUnitAnimSlotSfxNative(slot_ptr);
}


/// Stop unit anim slot SFX (`0x08035E38`).
pub fn stopUnitAnimSlotSfx() callconv(.c) void {
    if (!abi.enter(0x08035E38)) return;
        stopUnitAnimSlotSfxNative(rt.r[0]);
        abi.retLr();
}


/// Start loop SFX proc if `+0x1E == 0x4000`, else play `+0x1E` SFX if nonzero and `!= 0x8000` (`0x08035E74`).
pub fn startUnitAnimSlotLoopSfxNative(slot_ptr: u32) void {
    const slot_type = mem.readU8(slot_ptr +% 9);
    const desc = types.addr.unit_anim_desc_table +% (@as(u32, slot_type) *% types.unit_anim_desc_stride);
    const sfx_mode = mem.readU16(desc +% 0x1E);
    if (sfx_mode == 0x4000) {
        rt.r[0] = types.addr.unit_loop_sfx_proc_def;
        rt.r[1] = 0;
        _ = shared.callAbiPreservingLr(proc.procSpawnChildAbi, 0x08035EB3);
        mem.writeU32(rt.r[0] +% 0x18, mem.readU32(desc +% 0x20));
    } else if (sfx_mode != 0 and sfx_mode != 0x8000) {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(desc +% 0x1E)));
        _ = shared.callAbiPreservingLr(sound.playBgmOrSpawnWait, 0x08035EDF);
    }
}


/// Start unit anim slot loop SFX (`0x08035E74`).
pub fn startUnitAnimSlotLoopSfx() callconv(.c) void {
    if (!abi.enter(0x08035E74)) return;
        startUnitAnimSlotLoopSfxNative(rt.r[0]);
        abi.retLr();
}


/// Start loop SFX (`0x4000`), step SFX (`0x8000`), or fixed SFX (`!= 0`) (`0x08035EE4`).
pub fn startUnitAnimSlotSfxOrStepNative(slot_ptr: u32) void {
    const slot_type = mem.readU8(slot_ptr +% 9);
    const desc = types.addr.unit_anim_desc_table +% (@as(u32, slot_type) *% types.unit_anim_desc_stride);
    const sfx_mode = mem.readU16(desc +% 0x1E);
    if (sfx_mode == 0x4000) {
        rt.r[0] = types.addr.unit_loop_sfx_proc_def;
        rt.r[1] = 0;
        _ = shared.callAbiPreservingLr(proc.procSpawnChildAbi, 0x08035F29);
        mem.writeU32(rt.r[0] +% 0x18, mem.readU32(desc +% 0x20));
    } else if (sfx_mode == 0x8000) {
        playUnitAnimSlotSfxNative(slot_ptr);
    } else if (sfx_mode != 0) {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(desc +% 0x1E)));
        _ = shared.callAbiPreservingLr(sound.playBgmOrSpawnWait, 0x08035F53);
    }
}


/// Start unit anim slot SFX or step (`0x08035EE4`).
pub fn startUnitAnimSlotSfxOrStep() callconv(.c) void {
    if (!abi.enter(0x08035EE4)) return;
        startUnitAnimSlotSfxOrStepNative(rt.r[0]);
        abi.retLr();
}


/// Play unit anim slot step SFX when descriptor `+0x1E == 0x8000` (`0x08035F58`).
pub fn stepUnitAnimSlotStepSfxNative(slot_ptr: u32) void {
    const slot_type = mem.readU8(slot_ptr +% 9);
    const desc = types.addr.unit_anim_desc_table +% (@as(u32, slot_type) *% types.unit_anim_desc_stride);
    if (mem.readU16(desc +% 0x1E) == 0x8000) {
        playUnitAnimSlotSfxNative(slot_ptr);
    }
}


/// Step unit anim slot step SFX (`0x08035F58`).
pub fn stepUnitAnimSlotStepSfx() callconv(.c) void {
    if (!abi.enter(0x08035F58)) return;
        stepUnitAnimSlotStepSfxNative(rt.r[0]);
        abi.retLr();
}


/// Step unit movement animation script VM (`opcodes -1..10`) (`0x08035F80`).
pub fn stepUnitMoveAnimScriptNative() void {
    const active_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const slot_ptr = mem.readU32(types.addr.proc_table +% @as(u32, @bitCast(active_idx *% @as(i32, types.proc_slot_stride))) +% 0x18);

    while (true) {
        const cursor = mem.readU32(slot_ptr +% 4);
        const op: i32 = mem.readI8(cursor);
        mem.writeU32(slot_ptr +% 4, cursor +% 1);
        const op_idx: u32 = @bitCast(op +% 1);
        if (op_idx > 11) continue;

        switch (op_idx) {
            0 => {
                // -1 (0xFF): start anim SFX/step and finalize proc state
                const cur_idx: i32 = mem.readI16(types.addr.active_proc_idx);
                const cur_slot = mem.readU32(types.addr.proc_table +% @as(u32, @bitCast(cur_idx *% @as(i32, types.proc_slot_stride))) +% 0x18);
                startUnitAnimSlotSfxOrStepNative(cur_slot);
                rt.r[0] = @bitCast(cur_idx);
                _ = shared.callAbiPreservingLr(releaseUnitAnimSlotAndUnlock, 0x080360DD);
                return;
            },
            1, 2, 3, 4 => {
                // 0..3 (Right/Left/Down/Up): step SFX, ripple/dust marker, and update anim direction
                stepUnitAnimSlotStepSfxNative(slot_ptr);
                mem.writeU8(slot_ptr +% 0xC, mem.readU8(slot_ptr +% 0xC) +% 1);

                const cur_army = mem.readU16(types.addr.active_cursor_state);
                const ent = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, cur_army) *% @as(u32, types.entity_stride));
                var show_marker = (mem.readU8(ent +% types.UnitEntity.flags_1c_off) & 2) != 0;
                if (!show_marker) {
                    const cam = mem.readU32(types.addr.camera_state_ptr);
                    const ty: i32 = @divTrunc(@as(i32, mem.readI16(slot_ptr +% 0x16)) +% 8, 16);
                    const tx: i32 = @divTrunc(@as(i32, mem.readI16(slot_ptr +% 0x14)) +% 8, 16);
                    const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @bitCast(ty)) << 1));
                    const fog_val = mem.readU8(cam +% 0x234A +% row_off +% @as(u32, @bitCast(tx)));
                    show_marker = fog_val != 0;
                }
                if (show_marker) {
                    ui.menus.spawnMapEffectMarkerNative(mem.readI16(slot_ptr +% 0x14), mem.readI16(slot_ptr +% 0x16), @truncate(@as(u32, @bitCast(op))));
                }
                if (op != mem.readI8(slot_ptr +% 0xB)) {
                    _ = getAnimDescriptorScriptPtrNative(mem.readU8(slot_ptr +% 9));
                    rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
                    rt.r[1] = @as(u16, @truncate(@as(u32, @bitCast(op))));
                    _ = shared.callAbiPreservingLr(proc.procAnimFrameSetAbi, 0x08036177);
                    mem.writeU8(slot_ptr +% 0xB, @truncate(@as(u32, @bitCast(op))));
                    mem.writeU8(slot_ptr +% 8, 2);
                }
                return;
            },
            5 => {
                // 4 (End): conclude move script
                rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
                _ = shared.callAbiPreservingLr(facade.phase_ui.turnInitPanelSlotActiveAbi, 0x080360B7);
                return;
            },
            6, 7, 8, 9 => {
                // 5..8: face direction (op - 5) without stepping
                const dir: i32 = op -% 5;
                if (dir != mem.readI8(slot_ptr +% 0xB)) {
                    _ = getAnimDescriptorScriptPtrNative(mem.readU8(slot_ptr +% 9));
                    rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
                    rt.r[1] = @as(u16, @truncate(@as(u32, @bitCast(dir))));
                    _ = shared.callAbiPreservingLr(proc.procAnimFrameSetAbi, 0x080361C1);
                    mem.writeU8(slot_ptr +% 0xB, @truncate(@as(u32, @bitCast(dir))));
                }
            },
            10 => {
                // 9: read imm sleep count into +0xE and enter state 3
                const c2 = mem.readU32(slot_ptr +% 4);
                const imm: i16 = mem.readI8(c2);
                mem.writeU32(slot_ptr +% 4, c2 +% 1);
                mem.writeU16(slot_ptr +% 0xE, @bitCast(imm));
                mem.writeU8(slot_ptr +% 8, 3);
                return;
            },
            11 => {
                // 10: capture/supply popup, SFX 0x7D, and link ambush packet
                rt.r[0] = 0xB;
                _ = shared.callAbiPreservingLr(state.init.stateLockCutsceneScriptAbi, 0x08036011);
                const cur_idx: i32 = mem.readI16(types.addr.active_proc_idx);
                const cur_slot = mem.readU32(types.addr.proc_table +% @as(u32, @bitCast(cur_idx *% @as(i32, types.proc_slot_stride))) +% 0x18);
                startUnitAnimSlotSfxOrStepNative(cur_slot);
                mem.writeU8(slot_ptr +% 8, 5);
                const tx: u8 = @truncate(@as(u32, @bitCast(@as(i32, mem.readI16(slot_ptr +% 0x14)) >> 4)));
                const ty: u8 = @truncate(@as(u32, @bitCast(@as(i32, mem.readI16(slot_ptr +% 0x16)) >> 4)));
                battle.damage.spawnCaptureOrSupplyPopupNative(tx, ty);
                rt.r[0] = 0x7D;
                _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0803604B);

                if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0 and
                    mem.readU16(types.addr.turn_phase) != 0x10 and
                    ai.scoring.isAiTurnModeActiveNative() == 0)
                {
                    const byte_off = mem.readU32(slot_ptr +% 0x0) -% mem.unitListBase();
                    const unit_idx = types.UnitRecord.unitIndexFromOffset(byte_off);
                    rt.r[0] = 2;
                    rt.r[1] = @as(u8, @truncate(unit_idx));
                    rt.r[2] = 0;
                    rt.r[3] = 0;
                    _ = shared.callAbiPreservingLr(facade.phase_ui.turnPopulateSummaryAndCommitAbi, 0x08036097);
                }
                return;
            },
            else => unreachable,
        }
    }
}


/// Step unit move anim script (`0x08035F80`).
pub fn stepUnitMoveAnimScript() callconv(.c) void {
    if (!abi.enter(0x08035F80)) return;
        stepUnitMoveAnimScriptNative();
        abi.retLr();
}


/// Mid-function return stub for unit move anim script (`0x08036006`).
pub fn finishUnitMoveAnimSlotStep() callconv(.c) void {
    if (!abi.enter(0x08036006)) return;
    abi.write8(rt.r[5] +% 0x8, @truncate(rt.r[0]));
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popReturn();
}

/// Set active unit anim slot state to `3` if unit wait check returns 0 (`0x080361D4`).
pub fn checkActiveAnimSlotUnitWaitNative() void {
    const slot = mem.readU32(types.addr.proc_table +% @as(u32, @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)) *% @as(i32, types.proc_slot_stride))) +% 0x18);
    if (!abi.call(unit.overlay.unitCursorProcIsActiveAbi, 0x080361EF)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        mem.writeU8(slot +% 0x8, 3);
    }
}
/// Set active unit anim slot state to `3` if unit wait check returns 0 (`0x080361D4`).
pub fn checkActiveAnimSlotUnitWait() callconv(.c) void {
    if (!abi.enter(0x080361D4)) return;
    if (comptime hal.config.is_native) {
        checkActiveAnimSlotUnitWaitNative();
        abi.retLr();
        return;
    }
    abi.fetches(13);
    abi.pushRegs(&.{ 4, 14 });
    const proc_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const slot = abi.read32(types.addr.proc_table +% @as(u32, @bitCast(proc_idx *% @as(i32, types.proc_slot_stride))) +% 0x18);
    rt.r[4] = slot;
    if (!abi.call(unit.overlay.unitCursorProcIsActiveAbi, 0x080361EF)) return;
    abi.fetches(5);
    if ((rt.r[0] & 0xFF) == 0) {
        abi.write8(rt.r[4] +% 0x8, 3);
    }
    abi.popRegsSeq(&.{4});
    abi.popReturn();
}

/// Spawn `co_power_wait_proc_def` and set active unit anim slot state to `2` if alloc fails (`0x08036208`).
pub fn spawnCoPowerWaitForAnimSlotNative() void {
    const proc_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const slot = mem.readU32(types.addr.proc_table +% @as(u32, @bitCast(proc_idx *% @as(i32, types.proc_slot_stride))) +% 0x18);
    rt.r[0] = types.addr.co_power_wait_proc_def;
    _ = proc.allocProcSlotCall(0x08036225);
    if (@as(i8, @bitCast(@as(u8, @truncate(rt.r[0])))) == -1) {
        mem.writeU8(slot +% 0x8, 2);
    }
}
/// Spawn `co_power_wait_proc_def` and set active unit anim slot state to `2` if alloc fails (`0x08036208`).
pub fn spawnCoPowerWaitForAnimSlot() callconv(.c) void {
    if (!abi.enter(0x08036208)) return;
    if (comptime hal.config.is_native) {
        spawnCoPowerWaitForAnimSlotNative();
        abi.retLr();
        return;
    }
    abi.fetches(14);
    abi.pushRegs(&.{ 4, 14 });
    const proc_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    rt.r[4] = abi.read32(types.addr.proc_table +% @as(u32, @bitCast(proc_idx *% @as(i32, types.proc_slot_stride))) +% 0x18);
    rt.r[0] = types.addr.co_power_wait_proc_def;
    if (!proc.allocProcSlotCall(0x08036225)) return;
    abi.fetches(6);
    if (@as(i8, @bitCast(@as(u8, @truncate(rt.r[0])))) == -1) {
        abi.write8(rt.r[4] +% 0x8, 2);
    }
    abi.popRegsSeq(&.{4});
    abi.popReturn();
}

/// Advance active unit anim slot movement along direction table `0x08081EE4` (`0x08036274`).
pub fn advanceUnitAnimSlotMovementNative() void {
    const proc_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const slot = mem.readU32(types.addr.proc_table +% @as(u32, @bitCast(proc_idx *% @as(i32, types.proc_slot_stride))) +% 0x18);
    const step = mem.readU16(slot +% 0x10);
    const progress = mem.readU16(slot +% 0xE) +% step;
    mem.writeU16(slot +% 0xE, progress);
    const dir: i32 = mem.readI8(slot +% 0xB);
    const dx: i32 = mem.readI16(0x08081EE4 +% @as(u32, @bitCast(dir *% 4)));
    const dy: i32 = mem.readI16(0x08081EE4 +% @as(u32, @bitCast(dir *% 4 +% 2)));
    const px = mem.readU16(slot +% 0x14) +% @as(u16, @truncate(@as(u32, @bitCast(dx *% @as(i32, step)))));
    const py = mem.readU16(slot +% 0x16) +% @as(u16, @truncate(@as(u32, @bitCast(dy *% @as(i32, step)))));
    mem.writeU16(slot +% 0x14, px);
    mem.writeU16(slot +% 0x16, py);
    if (progress > 0xF) {
        const excess = progress -% 0x10;
        mem.writeU16(slot +% 0xE, 0);
        mem.writeU16(slot +% 0x14, px -% @as(u16, @truncate(@as(u32, @bitCast(dx *% @as(i32, excess))))));
        mem.writeU16(slot +% 0x16, py -% @as(u16, @truncate(@as(u32, @bitCast(dy *% @as(i32, excess))))));
    }
}
/// Advance active unit anim slot movement along direction table `0x08081EE4` (`0x08036274`).
pub fn advanceUnitAnimSlotMovement() callconv(.c) void {
    if (!abi.enter(0x08036274)) return;
    advanceUnitAnimSlotMovementNative();
    abi.retLr();
}

/// Tick active unit map anim slot proc (`0x08036318`).
pub fn tickUnitMapAnimSlotProcNative() void {
    const active_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const slot = mem.readU32(types.addr.proc_table +% @as(u32, @bitCast(active_idx *% @as(i32, types.proc_slot_stride))) +% 0x18);
    const state_val = mem.readU8(slot +% 0x8);
    var run_visibility = false;
    if (state_val == 0) {
        run_visibility = true;
    } else {
        if (state_val -% 2 <= 1 and mem.readU16(slot +% 0xE) == 0) {
            stepUnitMoveAnimScriptNative();
        }
        const new_state = mem.readU8(slot +% 0x8);
        const handler = mem.readU32(0x0828CAEC +% (@as(u32, new_state) << 2));
        rt.r[0] = handler;
        _ = shared.callAbiPreservingLr(math.callViaR0, 0x08036357);
        run_visibility = true;
    }
    if (run_visibility) {
        _ = ui.menus.updateUnitAnimSlotVisibilityNative(@truncate(active_idx));
        const cur_idx = mem.readU16(types.addr.active_cursor_state);
        const ent_base = mem.readU32(types.addr.entity_table_ptr);
        const ent = ent_base +% @as(u32, cur_idx) *% @as(u32, types.entity_stride);
        const cam_or_unit = if ((mem.readU8(ent +% 0x1C) & 2) != 0) mem.readU32(slot) else mem.readU32(types.addr.camera_state_ptr);
        const tx = @divFloor(mem.readI16(slot +% 0x14) +% 8, 16);
        const ty = @divFloor(mem.readI16(slot +% 0x16) +% 8, 16);
        var visible = true;
        if ((mem.readU8(ent +% 0x1C) & 2) == 0) {
            const row_off = mem.readU16(cam_or_unit +% 0x4682 +% @as(u32, @bitCast(@as(i32, ty) *% 2)));
            if (mem.readU8(cam_or_unit +% 0x234A +% @as(u32, row_off) +% @as(u32, @bitCast(@as(i32, tx)))) == 0) {
                visible = false;
            }
        }
        if (visible) {
            visible = battle.damage.isUnitVisibleWithAlliesNative(cam_or_unit, @truncate(@as(u32, @bitCast(@as(i32, tx)))), @truncate(ty)) != 0;
        }
        rt.r[0] = @as(u32, @bitCast(active_idx));
        rt.r[1] = if (visible) 0 else 1;
        _ = shared.callAbiPreservingLr(sprite_anim.animSetHFlipBitAbi, if (visible) 0x0803641D else 0x080363EF);
    }
}
/// Tick active unit map anim slot proc (`0x08036318`).
pub fn tickUnitMapAnimSlotProc() callconv(.c) void {
    if (!abi.enter(0x08036318)) return;
    const saved_lr = rt.r[14];
    tickUnitMapAnimSlotProcNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Reset all 3 `map_anim_slot_pool` entries and copy anim tileset `0x080BCAFC` (`0x08036464`).
pub fn resetMapAnimSlotsAndTilesNative() void {
    var i: u32 = 0;
    while (i <= 2) : (i += 1) {
        mem.writeU8(types.addr.map_anim_slot_pool +% (i << 5) +% 0x8, 0);
    }
    rt.r[0] = 0x080BCAFC;
    rt.r[1] = mem.readU32(0x08036498);
    rt.r[2] = 0xC0 << 3;
    _ = dma.enqueueOrCopyAbiCall(0x0803648B);
}
/// Reset all 3 `map_anim_slot_pool` entries and copy anim tileset `0x080BCAFC` (`0x08036464`).
pub fn resetMapAnimSlotsAndTiles() callconv(.c) void {
    if (!abi.enter(0x08036464)) return;
    const saved_lr = rt.r[14];
    resetMapAnimSlotsAndTilesNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Update OAM tile frame and DMA unit anim slot sprite tiles (`0x0803649C`).
pub fn updateUnitAnimSlotOamTileDmaNative(slot_idx: i16, oam_ptr: u32) void {
    const saved_sp = rt.r[13];
    rt.r[13] -%= 8;
    rt.r[0] = rt.r[13];
    rt.r[1] = @as(u32, @bitCast(@as(i32, slot_idx)));
    _ = shared.callAbiPreservingLr(sprite_anim.animCopyVecPairToPtrAbi, 0x080364B3);
    const attr01 = mem.readU32(rt.r[13] +% 0x4);
    rt.r[13] = saved_sp;
    const base_tile = (attr01 << 22) >> 22;
    const old_attr2 = mem.readU16(oam_ptr +% 4);
    const tile_off = (old_attr2 -% @as(u16, @truncate(base_tile))) & 0x3FF;
    const frame_mod: u16 = @truncate(tile_off % 9);
    mem.writeU16(oam_ptr +% 4, @truncate(base_tile +% frame_mod +% (old_attr2 & 0xFC00)));
    if (frame_mod == 0) {
        const slot = mem.readU32(types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot_idx) *% @as(i32, types.proc_slot_stride))) +% 0x18);
        const src = mem.readU32(slot +% 0x1C) +% (@as(u32, tile_off) << 5);
        const dst = types.addr.vram_obj_base +% ((attr01 << 22) >> 17);
        rt.r[0] = src;
        rt.r[1] = dst;
        rt.r[2] = 0x120;
        _ = dma.enqueueOrCopyAbiCall(0x08036509);
    }
}
/// Update OAM tile frame and DMA unit anim slot sprite tiles (`0x0803649C`).
pub fn updateUnitAnimSlotOamTileDma() callconv(.c) void {
    if (!abi.enter(0x0803649C)) return;
    const saved_lr = rt.r[14];
    updateUnitAnimSlotOamTileDmaNative(@truncate(@as(i32, @bitCast(rt.r[0]))), rt.r[1]);
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Bind a unit struct to a newly spawned map anim slot (`0x08036520`).
pub fn bindUnitToAnimSlotNative(unit_ptr: u32) i16 {
    mem.writeU8(unit_ptr +% 1, mem.readU8(unit_ptr +% 1) | 6);
    const x = mem.readU8(unit_ptr +% 2);
    const y = mem.readU8(unit_ptr +% 3);
    const unit_base = mem.readU32(types.addr.unit_list_ptr);
    const unit_idx: u16 = @truncate((unit_ptr -% unit_base) / 12);
    const unit_type = mem.readU8(unit_ptr);
    const slot_idx = spawnUnitMapAnimSlotNative(x, y, @bitCast(unit_idx), unit_type);
    if (slot_idx == -1) return 0;
    const slot = mem.readU32(types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot_idx) *% @as(i32, types.proc_slot_stride))) +% 0x18);
    mem.writeU32(slot, unit_ptr);
    return slot_idx;
}
/// Bind a unit struct to a newly spawned map anim slot (`0x08036520`).
pub fn bindUnitToAnimSlot() callconv(.c) void {
    if (!abi.enter(0x08036520)) return;
    const saved_lr = rt.r[14];
    const res = bindUnitToAnimSlotNative(rt.r[0]);
    rt.r[0] = @as(u32, @bitCast(@as(i32, res)));
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Spawn a unit map anim slot proc with OAM, palette, and VRAM tile upload (`0x08036588`).
pub fn spawnUnitMapAnimSlotNative(tx: u16, ty: u16, unit_idx_or_army: i16, anim_id: u16) i16 {
    const pool_idx = allocMapAnimSlotProcNative();
    if (pool_idx == -1) return -1;
    const script_ptr = getAnimDescriptorScriptPtrNative(anim_id);
    const saved_sp = rt.r[13];
    rt.r[13] -%= 4;
    rt.r[0] = types.addr.map_battle_unit_anim_proc_def;
    rt.r[1] = 0xFF;
    rt.r[2] = script_ptr;
    rt.r[3] = 0;
    mem.writeU32(rt.r[13], 2);
    _ = abi.call(proc.procEntitySlotSpawnAbi, 0x080365D3);
    rt.r[13] = saved_sp;
    const proc_idx: i16 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))));
    if (proc_idx == -1) return -1;

    const slot = types.addr.map_anim_slot_pool +% (@as(u32, @intCast(pool_idx)) << 5);
    const proc_entry = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, proc_idx) *% @as(i32, types.proc_slot_stride))) +% 0x18;
    mem.writeU32(proc_entry, slot);
    rt.r[0] = slot;
    _ = shared.callAbiPreservingLr(facade.phase_ui.turnAllocPanelTileBufferAbi, 0x08036609);

    mem.writeU32(slot, 0);
    mem.writeU8(slot +% 0x8, 1);
    mem.writeU16(slot +% 0x14, tx << 4);
    mem.writeU16(slot +% 0x16, ty << 4);
    mem.writeU8(slot +% 0xB, if (unit_idx_or_army == 0 or unit_idx_or_army == 2) 1 else 0);
    mem.writeU16(slot +% 0xE, 0);
    mem.writeU8(slot +% 0xC, 0);
    const halfword = getAnimDescriptorHalfwordNative(mem.readU8(slot +% 0x9));
    mem.writeU16(slot +% 0x10, @bitCast(halfword));
    mem.writeU8(slot +% 0x9, @truncate(anim_id));
    mem.writeU8(slot +% 0xA, @truncate(@as(u16, @bitCast(unit_idx_or_army))));
    mem.writeU8(slot +% 0x12, @truncate(@as(u16, @bitCast(pool_idx))));
    mem.writeU16(slot +% 0x18, 0x100);

    rt.r[0] = @as(u32, @bitCast(@as(i32, proc_idx)));
    rt.r[1] = @as(u32, @intCast(mem.readI8(slot +% 0xB)));
    _ = shared.callAbiPreservingLr(proc.procAnimFrameSetAbi, 0x0803666B);
    rt.r[0] = @as(u32, @bitCast(@as(i32, proc_idx)));
    rt.r[1] = 0x0803649D;
    _ = shared.callAbiPreservingLr(sprite_anim.animSetField44Abi, 0x08036673);

    const saved_sp2 = rt.r[13];
    rt.r[13] -%= 8;
    rt.r[0] = rt.r[13];
    rt.r[1] = @as(u32, @bitCast(@as(i32, proc_idx)));
    _ = shared.callAbiPreservingLr(sprite_anim.animCopyVecPairToPtrAbi, 0x0803667B);
    const attr01 = mem.readU32(rt.r[13]);
    const attr2_old = mem.readU32(rt.r[13] +% 4);
    rt.r[13] = saved_sp2;

    const vram_tile = ((@as(i32, mem.readI8(slot +% 0x12)) *% 9) +% 0x21D) & 0x3FF;
    const pal_idx = @as(u32, @intCast(getUnitAnimSlotFlagNative(pool_idx))) & 0xF;
    const attr2_new = (attr2_old & 0xFFFF0C00) | @as(u32, @bitCast(vram_tile)) | (pal_idx << 12);
    rt.r[0] = @as(u32, @bitCast(@as(i32, proc_idx)));
    rt.r[1] = attr01;
    rt.r[2] = attr2_new;
    _ = shared.callAbiPreservingLr(sprite_anim.animSetVecPairAbi, 0x080366BB);

    const ent_base = mem.readU32(types.addr.entity_table_ptr);
    const army = mem.readU8(slot +% 0xA);
    const pal_id = mem.readU8(ent_base +% (@as(u32, army) *% @as(u32, types.entity_stride)) +% @as(u32, types.entity_stride) +% 0x1A);
    const pal_src = types.addr.blink_pal_slot14_a +% ((@as(u32, pal_id) -% 1) << 5);
    const pal_dst = (pal_idx +% 0x10) << 5;
    rt.r[0] = pal_src;
    rt.r[1] = pal_dst;
    rt.r[2] = 0x20;
    _ = dma.copyPaletteCall(0x080366E1);

    _ = ui.menus.updateUnitAnimSlotVisibilityNative(proc_idx);
    rt.r[0] = slot;
    _ = shared.callAbiPreservingLr(facade.phase_ui.turnLookupCoPortraitFrameAbi, 0x080366ED);
    const src_tiles = mem.readU32(slot +% 0x1C);
    rt.r[1] = src_tiles;
    _ = dma.copyVramCheckedCall(0x080366F3);
    return proc_idx;
}
/// Spawn a unit map anim slot proc with OAM, palette, and VRAM tile upload (`0x08036588`).
pub fn spawnUnitMapAnimSlot() callconv(.c) void {
    if (!abi.enter(0x08036588)) return;
    const saved_lr = rt.r[14];
    const res = spawnUnitMapAnimSlotNative(
        @truncate(rt.r[0]),
        @truncate(rt.r[1]),
        @bitCast(@as(u16, @truncate(rt.r[2]))),
        @truncate(rt.r[3]),
    );
    rt.r[0] = @as(u32, @bitCast(@as(i32, res)));
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Spawn `map_battle_unit_anim_proc_def` and bind `unit_ptr` if allocation succeeds (`0x08036720`).
pub fn spawnBattleUnitAnimSlotProcNative(unit_ptr: u32) void {
    rt.r[0] = types.addr.map_battle_unit_anim_proc_def;
    _ = proc.allocProcSlotCall(0x0803672B);
    const proc_idx: i16 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))));
    if (proc_idx != -1) {
        bindBattleUnitAnimSlotNative(proc_idx, unit_ptr);
    }
}
/// Spawn `map_battle_unit_anim_proc_def` and bind `unit_ptr` if allocation succeeds (`0x08036720`).
pub fn spawnBattleUnitAnimSlotProc() callconv(.c) void {
    if (!abi.enter(0x08036720)) return;
    const saved_lr = rt.r[14];
    spawnBattleUnitAnimSlotProcNative(rt.r[0]);
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Bind `unit_ptr` to battle unit anim slot, pan camera if needed, and stop step SFX (`0x08036750`).
pub fn bindBattleUnitAnimSlotNative(proc_idx: i16, unit_ptr: u32) void {
    const slot = mem.readU32(types.addr.proc_table +% @as(u32, @bitCast(@as(i32, proc_idx) *% @as(i32, types.proc_slot_stride))) +% 0x18);
    mem.writeU32(slot +% 0x4, unit_ptr);
    mem.writeU8(slot +% 0x8, 4);
    const hide_pan = mem.readU8(types.addr.battle_ui_state +% 0x32) != 0;
    if (!hide_pan or mem.readU16(types.addr.turn_phase) != 0x10) {
        const tx = @divFloor(mem.readI16(slot +% 0x14), 16);
        const ty = @divFloor(mem.readI16(slot +% 0x16), 16);
        ui.hud.focusCursorAndPanCameraNative(@truncate(tx), @truncate(ty));
    }
    mem.writeU16(types.addr.battle_lock_b, 1);
    stopUnitAnimSlotSfxNative(slot);
}
/// Bind `unit_ptr` to battle unit anim slot, pan camera if needed, and stop step SFX (`0x08036750`).
pub fn bindBattleUnitAnimSlot() callconv(.c) void {
    if (!abi.enter(0x08036750)) return;
    const saved_lr = rt.r[14];
    bindBattleUnitAnimSlotNative(@bitCast(@as(u16, @truncate(rt.r[0]))), rt.r[1]);
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Spawn unit map anim slot and bind stack-passed `unit_ptr` (`0x080367BC`).
pub fn spawnAndBindUnitMapAnimSlotNative(tx: u16, ty: u16, army: i16, anim_id: u16, unit_ptr: u32) i16 {
    const proc_idx = spawnUnitMapAnimSlotNative(tx, ty, army, anim_id);
    if (proc_idx != -1) {
        bindBattleUnitAnimSlotNative(proc_idx, unit_ptr);
    }
    return proc_idx;
}
/// Spawn unit map anim slot and bind stack-passed `unit_ptr` (`0x080367BC`).
pub fn spawnAndBindUnitMapAnimSlot() callconv(.c) void {
    if (!abi.enter(0x080367BC)) return;
    const saved_lr = rt.r[14];
    const unit_ptr = abi.read32(rt.r[13]);
    const res = spawnAndBindUnitMapAnimSlotNative(
        @truncate(rt.r[0]),
        @truncate(rt.r[1]),
        @bitCast(@as(u16, @truncate(rt.r[2]))),
        @truncate(rt.r[3]),
        unit_ptr,
    );
    rt.r[0] = @as(u32, @bitCast(@as(i32, res)));
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Spawn battle unit anim slot, release bound unit flags, and unlock `battle_lock_b` (`0x080367F0`).
pub fn spawnBattleUnitAnimSlotAndUnlockNative() void {
    rt.r[0] = types.addr.map_battle_unit_anim_proc_def;
    _ = proc.allocProcSlotCall(0x080367F9);
    const proc_idx: i16 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))));
    if (proc_idx == -1) return;
    releaseUnitAnimSlotAndUnlockNative(proc_idx);
}
/// Spawn battle unit anim slot, release bound unit flags, and unlock `battle_lock_b` (`0x080367F0`).
pub fn spawnBattleUnitAnimSlotAndUnlock() callconv(.c) void {
    if (!abi.enter(0x080367F0)) return;
    const saved_lr = rt.r[14];
    spawnBattleUnitAnimSlotAndUnlockNative();
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Clear unit anim busy bits, release slot via `0x08036880`, and clear `battle_lock_b` (`0x08036844`).
pub fn releaseUnitAnimSlotAndUnlockNative(proc_idx: i16) void {
    const slot = mem.readU32(types.addr.proc_table +% @as(u32, @bitCast(@as(i32, proc_idx) *% @as(i32, types.proc_slot_stride))) +% 0x18);
    const bound_unit = mem.readU32(slot);
    if (bound_unit != 0) {
        mem.writeU8(bound_unit +% 1, mem.readU8(bound_unit +% 1) & 0xF9);
    }
    rt.r[0] = @as(u32, @bitCast(@as(i32, proc_idx)));
    _ = shared.callAbiPreservingLr(facade.phase_ui.turnDeactivatePanelSlotAbi, 0x0803686D);
    mem.writeU16(types.addr.battle_lock_b, 0);
}
/// Clear unit anim busy bits, release slot via `0x08036880`, and clear `battle_lock_b` (`0x08036844`).
pub fn releaseUnitAnimSlotAndUnlock() callconv(.c) void {
    if (!abi.enter(0x08036844)) return;
    const saved_lr = rt.r[14];
    releaseUnitAnimSlotAndUnlockNative(@bitCast(@as(u16, @truncate(rt.r[0]))));
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}

/// Allocate a proc slot and return the first free index `0..2` in `map_anim_slot_pool` (`0x080368D8`).
pub fn allocMapAnimSlotProcNative() i16 {
    rt.r[0] = 0;
    _ = proc.allocProcSlotCall(0x080368E1);
    if (@as(i8, @bitCast(@as(u8, @truncate(rt.r[0])))) == -1) return -1;
    var i: u16 = 0;
    while (i <= 2) : (i += 1) {
        if (mem.readU8(types.addr.map_anim_slot_pool +% (@as(u32, i) << 5) +% 0x8) == 0) {
            return @bitCast(i);
        }
    }
    return -1;
}
/// Allocate a proc slot and return the first free index `0..2` in `map_anim_slot_pool` (`0x080368D8`).
pub fn allocMapAnimSlotProc() callconv(.c) void {
    if (!abi.enter(0x080368D8)) return;
    const saved_lr = rt.r[14];
    const res = allocMapAnimSlotProcNative();
    rt.r[0] = @as(u32, @bitCast(@as(i32, res)));
    if (rt.g_ret == 0) {
        rt.r[14] = saved_lr;
        abi.retLr();
    }
}


test "centerTileSpanX centers 8px tiles across 240px viewport" {
    try std.testing.expectEqual(@as(u32, 120), facade.cycle.centerTileSpanX(0));
    try std.testing.expectEqual(@as(u32, 80), facade.cycle.centerTileSpanX(10));
    try std.testing.expectEqual(@as(u32, 0), facade.cycle.centerTileSpanX(30));
    try std.testing.expectEqual(@as(u32, 0x0828_BFFC), types.addr.turn_mode_ptr);
    try std.testing.expectEqual(@as(u32, 0x0828_C05C), types.addr.map_overlay_ptr);
    try std.testing.expect(@TypeOf(facade.cycle.incrementDayCounterNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.findNextAliveArmyNative) == fn (u16) u16);
    try std.testing.expect(@TypeOf(facade.cycle.willNextTurnAdvanceDayNative) == fn () u8);
    try std.testing.expect(@TypeOf(facade.cycle.advanceActiveArmyAndDayNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.hasMultipleHumanTeamsAliveNative) == fn () u8);
    try std.testing.expect(@TypeOf(facade.cycle.calcWeightedRankScoreNative) == fn (u8) u32);
    try std.testing.expect(@TypeOf(facade.cycle.calcSpeedScoreNative) == fn (u8) u8);
    try std.testing.expect(@TypeOf(facade.cycle.calcPowerScoreNative) == fn (u8) u8);
    try std.testing.expect(@TypeOf(facade.cycle.calcTechniqueScoreNative) == fn (u8) u8);
    try std.testing.expect(@TypeOf(facade.cycle.scoreToRankGradeNative) == fn (i16) u8);
    try std.testing.expect(@TypeOf(facade.cycle.computeAllArmyScoresNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.addBonusScoreCappedNative) == fn (u8, u16) void);
    try std.testing.expect(@TypeOf(facade.cycle.advanceWeatherTurnCounterNative) == fn () u8);
    try std.testing.expect(@TypeOf(facade.cycle.resetWeatherTurnStateNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.syncRandomWeatherStartNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(facade.cycle.stepRandomWeatherNative) == fn () u8);
    try std.testing.expect(@TypeOf(facade.cycle.checkMissionDayLe4Native) == fn () u8);
    try std.testing.expect(@TypeOf(facade.cycle.checkMissionDayLe10Native) == fn () u8);
    try std.testing.expect(@TypeOf(facade.cycle.checkMissionDayGt9Native) == fn () u8);
    try std.testing.expect(@TypeOf(facade.cycle.triggerMissionDayEq2Native) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.triggerMissionDayEq3Native) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.triggerMissionDayLe10Native) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.triggerMissionDayGt9Native) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.triggerMissionDayLe8Native) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.triggerCampaignDayLimit10or14Native) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.triggerCampaignDayLimit12or16Native) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.enterLinkBattleInputModeNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.enterLinkLobbyHostWaitModeNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.enterLinkLobbyClientWaitModeNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.enterLinkResumeSyncModeNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.exitLinkModeAndClearFlagsNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.popLocalActionCommandPacketNative) == fn (u32) u32);
    try std.testing.expect(@TypeOf(facade.cycle.enqueueRemoteActionCommandPacketNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.cycle.enqueueLocalActionCommandPacketNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.cycle.enqueueExtendedActionCommandPacketNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.cycle.dequeueRemoteActionCommandPacketNative) == fn (u32) i32);
    try std.testing.expect(@TypeOf(facade.cycle.dequeueExtendedRemoteActionCommandPacketNative) == fn (u32) i32);
    try std.testing.expect(@TypeOf(facade.cycle.stepLinkAbortCheckProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.pollLinkSlotValidityNative) == fn () bool);
    try std.testing.expect(@TypeOf(facade.cycle.sendLinkResultSummaryPacketNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.populateArmyAliveTableFromLinkNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.snapshotConnectedArmiesForBattleNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.stepLinkCancelWaitProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.switchTurnOverlayStageNative) == fn (u16, u16, u16) u16);
    try std.testing.expect(@TypeOf(facade.cycle.stepLinkLobbyHandshakeProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.packLocalSaveFlagsAndRecordsNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.resetLinkLobbyPlayersAndStage3Native) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.syncLinkLobbyStage2HostAckNative) == fn () bool);
    try std.testing.expect(@TypeOf(facade.cycle.syncLinkLobbyClientAckNative) == fn () bool);
    try std.testing.expect(@TypeOf(facade.cycle.commitLinkLobbySaveFlagsAndRecordsNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.tickLinkLobbyReadyProcNative) == fn () u8);
    try std.testing.expect(@TypeOf(facade.cycle.countReadyLinkPlayersProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.resetLinkTurnSessionIfState7ProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.openLinkDisconnectPromptProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.handleLinkSelectInputProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.stepLinkLobbySlotCursorNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.initLinkLobbySlotSelectionProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.updateLinkConfirmStateProcNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.cycle.stepLinkTransferResultProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(tickLinkDataSendProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initLinkDataRecvProcNative) == fn () u32);
    try std.testing.expect(@TypeOf(stepLinkDataRecvProcNative) == fn () void);
    try std.testing.expect(@TypeOf(spawnLinkTransferProcNative) == fn (u32, u32, u32, u8) i32);
    try std.testing.expect(@TypeOf(stepAiTurnUiDispatchNative) == fn () void);
    try std.testing.expect(@TypeOf(pollAiActionCommandAndStartNative) == fn () void);
    try std.testing.expect(@TypeOf(stepAiActionExecutionNative) == fn () void);
    try std.testing.expect(@TypeOf(commitUnitMoveActionPacketNative) == fn () void);
    try std.testing.expect(@TypeOf(sendWeatherActionPacketNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(updateAiTurnCameraAndFastForwardNative) == fn () void);
    try std.testing.expect(@TypeOf(stepTurnPhaseStateMachineNative) == fn () void);
    try std.testing.expect(@TypeOf(initBattleUiModeAndSettingsNative) == fn () void);
    try std.testing.expect(@TypeOf(resetBattleUiStateDefaultsNative) == fn () void);
    try std.testing.expect(@TypeOf(checkDayLimitAndResolveVictoryNative) == fn () void);
    try std.testing.expect(@TypeOf(beginTurnStartUiTransitionNative) == fn () void);
    try std.testing.expect(@TypeOf(advanceTurnBannerAndActiveArmyNative) == fn () void);
    try std.testing.expect(@TypeOf(noopTurnHookNative) == fn () void);
    try std.testing.expect(@TypeOf(dispatchTurnControllerPhaseNative) == fn () void);
    try std.testing.expect(@TypeOf(waitTurnPhaseAudioAndAdvance11Native) == fn () void);
    try std.testing.expect(@TypeOf(beginActiveArmyTurnPhaseNative) == fn () void);
    try std.testing.expect(@TypeOf(applyDailyTurnUpkeepAndAdvancePhaseNative) == fn () void);
    try std.testing.expect(@TypeOf(stepTurnPhase14EventCheckNative) == fn () void);
    try std.testing.expect(@TypeOf(enterTurnPhase17Native) == fn () void);
    try std.testing.expect(@TypeOf(finishCoPowerProcAndAdvancePhase5Native) == fn () void);
    try std.testing.expect(@TypeOf(decrementBattleTurnCounterNative) == fn () void);
    try std.testing.expect(@TypeOf(loadWeatherTilesAndPaletteNative) == fn (u16) void);
    try std.testing.expect(@TypeOf(syncAndSpawnWeatherTransitionProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initWeatherOverlayForBattleNative) == fn () void);
    try std.testing.expect(@TypeOf(getUnitAnimSlotFlagNative) == fn (i16) i16);
    try std.testing.expect(@TypeOf(getAnimDescriptorHalfwordNative) == fn (u16) i16);
    try std.testing.expect(@TypeOf(getAnimDescriptorScriptPtrNative) == fn (u16) u32);
    try std.testing.expect(@TypeOf(isUnitAnimSlotOnSeaTileNative) == fn (u32) u8);
    try std.testing.expect(@TypeOf(isRainWeatherActiveNative) == fn () u8);
    try std.testing.expect(@TypeOf(selectUnitMoveSfxIdNative) == fn (u32) u16);
    try std.testing.expect(@TypeOf(fadeUnitLoopSfxProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(playUnitAnimSlotSfxNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stopUnitAnimSlotSfxNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(startUnitAnimSlotLoopSfxNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(startUnitAnimSlotSfxOrStepNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stepUnitAnimSlotStepSfxNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stepUnitMoveAnimScriptNative) == fn () void);
    try std.testing.expect(@TypeOf(playUnitAnimSlotSfx) == fn () callconv(.c) void);
}
