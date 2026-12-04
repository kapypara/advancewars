//! Turn transitions, day/CO phase controllers, and tactical menu flow.

const std = @import("std");
const rt = @import("runtime");
const link = @import("../link.zig");
const legacy_clusters = @import("../legacy_clusters.zig");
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
const pathfinding = @import("../pathfinding.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

const facade = @import("../turn.zig");
const shared = @import("shared.zig");


/// Center an 8px-per-tile label horizontally across the 240px GBA screen.
pub fn centerTileSpanX(tile_count: u32) u32 {
    return (0xF0 -% (tile_count << 3)) >> 1;
}


/// Reset hardware audio/display state and enable battle transition blending (`0x08032200`).
pub fn initTurnTransitionBlend() callconv(.c) void {
    if (!abi.enter(0x08032200)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.clearWindowShadows, 0x08032207)) return;
    abi.fetches(25);
    const reg_addr = abi.read32(0x08032234);
    abi.write8(reg_addr, @truncate((abi.read8(reg_addr) & 0x3F) | 0x44));
    abi.write8(reg_addr +% 1, @truncate(abi.read8(reg_addr +% 1) | 0x18));
    abi.write16(abi.read32(0x08032238), 0xF);
    abi.write16(abi.read32(0x0803223C), 6);
    abi.popReturn();
}


/// Advance turn controller state to step `5` (`0x080334F0`).
pub fn advanceTurnPhase5() callconv(.c) void {
    if (!abi.enter(0x080334F0)) return;
    shared.updateTurnPhaseVia32B34(5, 0x0803350C, 0x08033501, 7, null, null);
}


/// Advance turn controller state to step `11` (`0x080335D4`).
pub fn advanceTurnPhase11() callconv(.c) void {
    if (!abi.enter(0x080335D4)) return;
    shared.updateTurnPhaseVia32B34(0xB, 0x080335F0, 0x080335E5, 7, null, null);
}


/// Advance turn controller state to step `15` and mirror backup state (`0x0803362C`).
pub fn advanceTurnPhase15() callconv(.c) void {
    if (!abi.enter(0x0803362C)) return;
    shared.updateTurnPhaseVia32B34(0xF, 0x08033650, 0x0803363D, 11, 0x08033658, 0x08033654);
}


/// End day-banner proc `0x0828_C54C` and reset substate offset `+2` to `3` (`0x080338FC`).
pub fn endDayBannerProc() callconv(.c) void {
    if (!abi.enter(0x080338FC)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08033910);
    if (!proc.killProcByCallbackCall(0x08033905)) return;
    abi.fetches(8);
    const ctrl_ptr = abi.read32(abi.read32(0x08033914));
    abi.write16(ctrl_ptr +% 2, 3);
    abi.popReturn();
}


/// Play SFX `0x6C` and advance turn controller to phase `0xC` when mode is `3` (`0x08033464`).
pub fn playSfxAndAdvanceTurnPhase12() callconv(.c) void {
    if (!abi.enter(0x08033464)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.pushReg(4);
    if (!sound.playSfxCall(0x6C, 0x0803346D)) return;
    abi.fetches(7);
    if (!shared.advanceTurnPhaseIfMode3(0xC, 2, 0x08033485)) return;
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}


/// Advance turn controller to phase `0xD` when mode is `3` (`0x08033498`).
pub fn advanceTurnPhase13IfMode3() callconv(.c) void {
    if (!abi.enter(0x08033498)) return;
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(4);
    if (!shared.advanceTurnPhaseIfMode3(0xD, 0, 0x080334B3)) return;
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}


/// Dispatch banner/phase event `r0.0x1C + 5` via `0x0801A7A4` when mode is `3` (`0x080334C4`).
pub fn dispatchTurnBannerEvent() callconv(.c) void {
    if (!abi.enter(0x080334C4)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.cpuAdd(&rt.r[1], rt.r[0], 0, true);
    const mode = mem.readU8(mem.readU32(types.addr.turn_mode_ptr));
    rt.r[0] = mode;
    rt.cpuSub(null, mode, 3, true);
    if (mode == 3) {
        abi.fetches(11);
        const idx: u8 = mem.readU8(rt.r[1] +% 0x1C) +% 5;
        abi.setRegNz(&rt.r[0], idx);
        rt.r[1] = 0x0202_D000;
        abi.setRegNz(&rt.r[2], @as(u32, 0xE5) << 3);
        if (!abi.call(state.init.stateSaveFlashEraseAndSyncAbi, 0x080334E5)) return;
    }
    abi.fetches(4);
    abi.popReturn();
}


/// Return centered horizontal X coordinate `(240 - width_tiles * 8) / 2` (`0x08034E44`).
pub fn computeCenteredBannerX() callconv(.c) void {
    if (!abi.enter(0x08034E44)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(crt.cStrlen, 0x08034E4B)) return;
    abi.fetches(9);
    abi.setRegNz(&rt.r[0], centerTileSpanX(rt.r[0]));
    shared.popReturnValue();
}


/// Refresh map fog/HUD via `0x0802ACF8` and transition phase to `8` (`0x08035004`).
pub fn refreshFogAndAdvancePhase8() callconv(.c) void {
    if (!abi.enter(0x08035004)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(unit.overlay.unitTurnEndOverlayProcSpawnAbi, 0x0803500B)) return;
    abi.fetches(7);
    abi.write16(abi.read32(0x08035014), 8);
    abi.popReturn();
}


/// Native Zig helper transitioning to battle turn phase `0xD` and stashing the prior phase.
pub fn enterBattlePhase0xDNative() void {
    const cur = mem.readU16(types.addr.turn_phase);
    if (cur != 0xD) {
        mem.writeU16(types.addr.pending_turn_phase, cur);
        mem.writeU16(types.addr.turn_phase, 0xD);
    }
}


/// Enter battle turn sub-phase `0xD`, preserving the prior phase in `addr.pending_turn_phase` (`0x08028B80`).
pub fn enterBattlePhase0xD() callconv(.c) void {
    if (!abi.enter(0x08028B80)) return;
    if (comptime hal.config.is_native) {
        enterBattlePhase0xDNative();
        abi.retLr();
        return;
    }
    abi.fetches(6);
    const cur = mem.readU16(types.addr.turn_phase);
    rt.r[2] = types.addr.turn_phase;
    rt.r[1] = cur;
    rt.cpuSub(null, cur, 0xD, true);
    if (cur != 0xD) {
        abi.fetches(6);
        mem.writeU16(types.addr.pending_turn_phase, cur);
        mem.writeU16(types.addr.turn_phase, 0xD);
        rt.r[0] = 0xD;
    }
    abi.fetches(3);
    abi.retLr();
}


/// Center map cursor on the `UnitRecord` referenced by proc halfword `+0x28` (`0x08046DB8`).
pub fn focusAiUnitCursor() callconv(.c) void {
    if (!abi.enter(0x08046DB8)) return;
    abi.fetches(7);
    abi.pushLr();
    const proc_ptr = rt.r[0];
    const rel_slot = mem.readU16(proc_ptr +% 0x28);
    rt.r[1] = proc_ptr;
    rt.r[0] = rel_slot;
    rt.cpuSub(null, rel_slot, 0, true);
    if (rel_slot != 0) {
        abi.fetches(16);
        const abs_slot = @as(u32, rel_slot) +% mem.readU16(types.addr.active_army_unit_base);
        const list_base = mem.readU32(types.addr.unit_list_ptr);
        const unit_ptr: u32 = list_base +% abs_slot *% @as(u32, types.unit_record_stride);
        rt.r[2] = types.addr.unit_list_ptr;
        rt.r[0] = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
        rt.r[1] = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
        if (!abi.call(ui.hud.focusCursorAndPanCamera, 0x08046DDF)) return;
    }
    abi.fetches(4);
    const lr_val = abi.popReg();
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}



/// Increment global day counter up to `max_day_counter` (`999`) (`0x08016938`).
pub fn incrementDayCounterNative() void {
    const day = mem.readU16(types.addr.day_counter);
    if (day <= 0x3E6) mem.writeU16(types.addr.day_counter, day +% 1);
}


/// Increment `addr.day_counter` if `<= 998` (`0x08016938`).
pub fn incrementDayCounter() callconv(.c) void {
    if (!abi.enter(0x08016938)) return;
    if (comptime hal.config.is_native) {
        incrementDayCounterNative();
        abi.retLr();
        return;
    }
    abi.fetches(7);
    const old_day = mem.readU16(types.addr.day_counter);
    rt.r[2] = types.addr.day_counter;
    rt.r[1] = old_day;
    rt.r[0] = 0x3E6;
    rt.cpuSub(null, old_day, 0x3E6, true);
    if (old_day <= 0x3E6) {
        abi.fetches(4);
        rt.cpuAdd(&rt.r[0], old_day, 1, true);
        abi.write16(types.addr.day_counter, @truncate(rt.r[0]));
    }
    abi.fetches(3);
    abi.retLr();
}


/// Return the next alive army slot after `start_army` (`1..4`, wrapping `4 -> 1`) (`0x08024CF8`).
pub fn findNextAliveArmyNative(start_army: u16) u16 {
    var cur = start_army;
    var steps: u8 = 0;
    while (steps < 4) : (steps += 1) {
        cur +%= 1;
        if (cur == 5) cur = 1;
        if (unit.records.isArmyAliveNative(@truncate(cur)) != 0) return cur;
    }
    return cur;
}


/// Return the next alive army slot in `r0` after `u16(r0)` (`0x08024CF8`).
pub fn findNextAliveArmy() callconv(.c) void {
    if (!abi.enter(0x08024CF8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = findNextAliveArmyNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(5);
    abi.pushLr();
    abi.pushReg(4);
    var cur: u16 = @truncate(rt.r[0]);
    while (true) {
        abi.fetches(7);
        cur +%= 1;
        if (cur == 5) {
            abi.fetches(3);
            cur = 1;
        }
        abi.fetches(6);
        rt.r[0] = @as(u8, @truncate(cur));
        if (!abi.call(unit.records.isArmyAlive, 0x08024D13)) return;
        abi.fetches(5);
        if (@as(u8, @truncate(rt.r[0])) != 0) break;
    }
    abi.setRegNz(&rt.r[0], cur);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturnR1();
}


/// Return `1` if advancing from the active army wraps back past it to start a new day (`0x08024D20`).
pub fn willNextTurnAdvanceDayNative() u8 {
    const cur = mem.readU16(types.addr.active_cursor_state);
    const next = findNextAliveArmyNative(cur);
    return if (next < cur) 1 else 0;
}


/// Return `1` in `r0` if the next turn wraps to a lower army index (`0x08024D20`).
pub fn willNextTurnAdvanceDay() callconv(.c) void {
    if (!abi.enter(0x08024D20)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = willNextTurnAdvanceDayNative();
        abi.retLr();
        return;
    }
    abi.fetches(5);
    abi.pushLr();
    abi.pushReg(4);
    var cur: u16 = mem.readU16(types.addr.active_cursor_state);
    while (true) {
        abi.fetches(7);
        cur +%= 1;
        if (cur == 5) {
            abi.fetches(3);
            cur = 1;
        }
        abi.fetches(6);
        rt.r[0] = @as(u8, @truncate(cur));
        if (!abi.call(unit.records.isArmyAlive, 0x08024D3B)) return;
        abi.fetches(5);
        if (@as(u8, @truncate(rt.r[0])) != 0) break;
    }
    abi.fetches(6);
    const active_army = mem.readU16(types.addr.active_cursor_state);
    rt.cpuSub(null, cur, active_army, true);
    const wraps: u32 = if (cur < active_army) 1 else 0;
    abi.fetches(if (wraps == 1) @as(u32, 3) else 4);
    abi.setRegNz(&rt.r[0], wraps);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturnR1();
}


/// Advance active army slot to the next alive army, incrementing `day_counter` on wrap `5 -> 1` (`0x08024D58`).
pub fn advanceActiveArmyAndDayNative() void {
    var cur = mem.readU16(types.addr.active_cursor_state);
    var steps: u8 = 0;
    while (steps < 4) : (steps += 1) {
        cur +%= 1;
        mem.writeU16(types.addr.active_cursor_state, cur);
        if (cur == 5) {
            incrementDayCounterNative();
            cur = 1;
            mem.writeU16(types.addr.active_cursor_state, 1);
        }
        if (unit.records.isArmyAliveNative(@truncate(cur)) != 0) break;
    }
}


/// Advance `addr.active_cursor_state` to next alive army and increment day on wrap (`0x08024D58`).
pub fn advanceActiveArmyAndDay() callconv(.c) void {
    if (!abi.enter(0x08024D58)) return;
    if (comptime hal.config.is_native) {
        advanceActiveArmyAndDayNative();
        abi.retLr();
        return;
    }
    abi.fetches(4);
    abi.pushLr();
    abi.pushReg(4);
    while (true) {
        abi.fetches(9);
        var cur = mem.readU16(types.addr.active_cursor_state) +% 1;
        abi.write16(types.addr.active_cursor_state, cur);
        if (cur == 5) {
            abi.fetches(4);
            if (!abi.call(incrementDayCounter, 0x08024D6F)) return;
            abi.fetches(4);
            cur = 1;
            abi.write16(types.addr.active_cursor_state, 1);
        }
        abi.fetches(5);
        rt.r[0] = @as(u8, @truncate(cur));
        if (!abi.call(unit.records.isArmyAlive, 0x08024D79)) return;
        abi.fetches(5);
        if (@as(u8, @truncate(rt.r[0])) != 0) break;
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}


/// Return `1` in VS mode with Fog of War enabled when at least two distinct human teams are alive (`0x08034CE4`).
pub fn hasMultipleHumanTeamsAliveNative() u8 {
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) return 0;
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off) == 0) return 0;
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.game_mode_off) != 3) return 0;
    const base = mem.entityTableBase();
    var first_team: u8 = 0;
    var has_first = false;
    for (1..5) |slot| {
        if (unit.records.isArmyAliveNative(@intCast(slot)) == 0) continue;
        const ea = mem.entitySlotAddr(base, slot);
        if (mem.readU8(ea +% @offsetOf(types.UnitEntity, "controller_type")) != 1) continue;
        const team = mem.readU8(ea +% @offsetOf(types.UnitEntity, "team_id"));
        if (!has_first) {
            first_team = team;
            has_first = true;
        } else if (first_team != team) {
            return 1;
        }
    }
    return 0;
}


/// Return `1` in `r0` if VS Fog match has >= 2 distinct alive human teams (`0x08034CE4`).
pub fn hasMultipleHumanTeamsAlive() callconv(.c) void {
    if (!abi.enter(0x08034CE4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = hasMultipleHumanTeamsAliveNative();
        abi.retLr();
        return;
    }
    abi.fetches(10);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    rt.r[13] -%= 4;
    var res: u32 = 0;
    const ui_base = types.addr.battle_ui_state;
    const skip_f = mem.readU8(ui_base +% types.BattleUiState.skip_fuel_off);
    if (skip_f == 0) {
        abi.fetches(5);
        const fog_on = mem.readU8(ui_base +% types.BattleUiState.fog_enabled_off);
        if (fog_on != 0) {
            abi.fetches(5);
            const mode = mem.readU8(ui_base +% types.BattleUiState.game_mode_off);
            if (mode == 3) {
                abi.fetches(6);
                var has_first = false;
                var first_team: u8 = 0;
                var slot: u32 = 1;
                while (slot <= 4) : (slot += 1) {
                    abi.fetches(6);
                    rt.r[0] = slot;
                    abi.write32(rt.r[13], types.addr.entity_table_ptr);
                    if (!abi.call(unit.records.isArmyAlive, 0x08034D11)) return;
                    abi.fetches(6);
                    const alive = @as(u8, @truncate(rt.r[0]));
                    if (alive != 0) {
                        abi.fetches(13);
                        const ea = mem.entitySlotAddr(mem.entityTableBase(), slot);
                        const ctrl = mem.readU8(ea +% @offsetOf(types.UnitEntity, "controller_type"));
                        if (ctrl == 1) {
                            abi.fetches(5);
                            const team = mem.readU8(ea +% @offsetOf(types.UnitEntity, "team_id"));
                            if (!has_first) {
                                first_team = team;
                                has_first = true;
                            } else if (first_team != team) {
                                abi.fetches(4);
                                res = 1;
                                break;
                            }
                        }
                    }
                    abi.fetches(7);
                }
                if (res == 0) abi.fetches(3);
            } else {
                abi.fetches(3);
            }
        } else {
            abi.fetches(3);
        }
    } else {
        abi.fetches(3);
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}


/// Compute weighted score `min(999, 5*speed + 2*power + 3*technique)` for `army_slot` (`0x080248AC`).
pub fn calcWeightedRankScoreNative(army_slot: u8) u32 {
    const ea = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    const speed: u32 = mem.readU8(ea +% types.UnitEntity.speed_score_off);
    const power: u32 = mem.readU8(ea +% types.UnitEntity.power_score_off);
    const tech: u32 = mem.readU8(ea +% types.UnitEntity.technique_score_off);
    const total = speed *% 5 +% power *% 2 +% tech *% 3;
    return if (total <= types.max_rank_score) total else types.max_rank_score;
}


/// Return weighted score `min(999, 5*speed + 2*power + 3*tech)` in `r0` for `u8(r0)` (`0x080248AC`).
pub fn calcWeightedRankScore() callconv(.c) void {
    if (!abi.enter(0x080248AC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = calcWeightedRankScoreNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(26);
    const ea = mem.entitySlotAddr(mem.entityTableBase(), @as(u8, @truncate(rt.r[0])));
    const speed: u32 = mem.readU8(ea +% types.UnitEntity.speed_score_off);
    const power: u32 = mem.readU8(ea +% types.UnitEntity.power_score_off);
    const tech: u32 = mem.readU8(ea +% types.UnitEntity.technique_score_off);
    const total = speed *% 5 +% power *% 2 +% tech *% 3;
    const clamped: u32 = if (total <= types.max_rank_score) total else types.max_rank_score;
    abi.fetches(if (total <= types.max_rank_score) @as(u32, 3) else 6);
    rt.r[1] = types.max_rank_score;
    rt.r[2] = ea +% types.UnitEntity.technique_score_off;
    rt.r[3] = tech;
    abi.setRegNz(&rt.r[0], clamped);
    abi.retLr();
}


/// Compute `0..100` Speed score for `army_slot` from map par days vs `day_counter` (`0x080248E8`).
pub fn calcSpeedScoreNative(army_slot: u8) u8 {
    const ui_base = types.addr.battle_ui_state;
    const map_id: u32 = mem.readU8(ui_base +% types.BattleUiState.map_id_off);
    const mode = mem.readU8(ui_base +% types.BattleUiState.game_mode_off);
    const par = shared.resolveSpeedParDays(map_id, mode).par;
    if (unit.records.isArmyAliveNative(army_slot) == 0) return 0;
    const day: i32 = @intCast(mem.readU16(types.addr.day_counter));
    const par_i: i32 = @intCast(par);
    if (day <= par_i) return 100;
    if (day >= par_i *% 4) return 0;
    const ratio = @divTrunc(100 *% (day -% par_i), par_i *% 3);
    return @truncate(@as(u32, @bitCast(100 -% ratio)));
}


/// Return `0..100` Speed score in `r0` for `u8(r0)` (`0x080248E8`).
pub fn calcSpeedScore() callconv(.c) void {
    if (!abi.enter(0x080248E8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = calcSpeedScoreNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(16);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const army: u8 = @truncate(rt.r[0]);
    const ui_base = types.addr.battle_ui_state;
    const map_id: u32 = mem.readU8(ui_base +% types.BattleUiState.map_id_off);
    const mode = mem.readU8(ui_base +% types.BattleUiState.game_mode_off);
    if (mode == 1) abi.fetches(7);
    const par_res = shared.resolveSpeedParDays(map_id, mode);
    if (par_res.adv_loaded) abi.fetches(7);
    const par_i: i32 = @intCast(par_res.par);
    abi.fetches(5);
    rt.r[0] = army;
    if (!abi.call(unit.records.isArmyAlive, 0x0802491F)) return;
    abi.fetches(5);
    var res: u32 = 0;
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        abi.fetches(3);
    } else {
        abi.fetches(6);
        const day: i32 = @intCast(mem.readU16(types.addr.day_counter));
        if (day <= par_i) {
            abi.fetches(4);
            res = 100;
        } else {
            abi.fetches(6);
            if (day >= par_i *% 4) {
                abi.fetches(3);
                res = 0;
            } else {
                abi.fetches(9);
                rt.r[0] = @bitCast(100 *% (day -% par_i));
                rt.r[1] = @bitCast(par_i *% 3);
                if (!math.divSigned32Call(0x0802495B)) return;
                abi.fetches(8);
                res = (100 -% rt.r[0]) & 0xFF;
            }
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturnR1();
}


/// Compute `0..100` Power score for `army_slot` from `max_kill_count * 1000 / total_enemy_built` (`0x08024970`).
pub fn calcPowerScoreNative(army_slot: u8) u8 {
    if (unit.records.isArmyAliveNative(army_slot) == 0) return 0;
    const ui_base = types.addr.battle_ui_state;
    if (mem.readU8(ui_base +% types.BattleUiState.map_id_off) == 0x81) return 100;
    if (mem.readU8(ui_base +% types.BattleUiState.game_mode_off) == 1 and
        mem.readU8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off) != 0)
    {
        return 100;
    }
    const base = mem.entityTableBase();
    const my_ea = mem.entitySlotAddr(base, army_slot);
    const my_team = mem.readU8(my_ea +% @offsetOf(types.UnitEntity, "team_id"));
    var enemy_built: i32 = 0;
    for (1..5) |e| {
        const eb = mem.entitySlotAddr(base, e);
        if (mem.readU8(eb +% @offsetOf(types.UnitEntity, "controller_type")) == 0) continue;
        if (mem.readU8(eb +% @offsetOf(types.UnitEntity, "team_id")) == my_team) continue;
        for (1..25) |u| {
            enemy_built +%= mem.readU8(eb +% types.UnitEntity.units_built_base_off +% @as(u32, @intCast(u)));
        }
    }
    if (enemy_built == 0) return 0;
    const max_kills: i32 = @intCast(mem.readU16(my_ea +% @offsetOf(types.UnitEntity, "max_kill_count")));
    const pct = @divTrunc(max_kills *% 1000, enemy_built);
    return if (pct <= 100) @truncate(@as(u32, @bitCast(pct))) else 100;
}


/// Return `0..100` Power score in `r0` for `u8(r0)` (`0x08024970`).
pub fn calcPowerScore() callconv(.c) void {
    if (!abi.enter(0x08024970)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = calcPowerScoreNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(11);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r9 = rt.r[9];
    const saved_r8 = rt.r[8];
    const army: u8 = @truncate(rt.r[0]);
    rt.r[0] = army;
    if (!abi.call(unit.records.isArmyAlive, 0x08024983)) return;
    abi.fetches(5);
    var res: u32 = 0;
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        abi.fetches(4);
    } else {
        abi.fetches(6);
        const ui_base = types.addr.battle_ui_state;
        const map_id = mem.readU8(ui_base +% types.BattleUiState.map_id_off);
        if (map_id == 0x81) {
            abi.fetches(4);
            res = 100;
        } else {
            abi.fetches(5);
            const mode = mem.readU8(ui_base +% types.BattleUiState.game_mode_off);
            var adv_auto = false;
            if (mode == 1) {
                abi.fetches(7);
                adv_auto = mem.readU8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off) != 0;
                if (adv_auto) {
                    abi.fetches(4);
                    res = 100;
                }
            }
            if (!adv_auto) {
                abi.fetches(14);
                const base = mem.entityTableBase();
                const my_team = mem.readU8(mem.entitySlotAddr(base, army) +% @offsetOf(types.UnitEntity, "team_id"));
                var enemy_built: i32 = 0;
                var e: u32 = 1;
                while (e <= 4) : (e += 1) {
                    abi.fetches(9);
                    const eb = mem.entitySlotAddr(base, e);
                    if (mem.readU8(eb +% @offsetOf(types.UnitEntity, "controller_type")) != 0) {
                        abi.fetches(9);
                        if (mem.readU8(eb +% @offsetOf(types.UnitEntity, "team_id")) != my_team) {
                            abi.fetches(10);
                            var u: u32 = 1;
                            while (u <= 24) : (u += 1) {
                                abi.fetches(13);
                                enemy_built +%= mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), e) +% types.UnitEntity.units_built_base_off +% u);
                            }
                        }
                    }
                    abi.fetches(6);
                }
                abi.fetches(4);
                if (enemy_built == 0) {
                    abi.fetches(4);
                    res = 0;
                } else {
                    abi.fetches(16);
                    const my_ea = mem.entitySlotAddr(mem.entityTableBase(), army);
                    const max_kills: i32 = @intCast(mem.readU16(my_ea +% @offsetOf(types.UnitEntity, "max_kill_count")));
                    rt.r[0] = @bitCast(max_kills *% 1000);
                    rt.r[1] = @bitCast(enemy_built);
                    if (!bios.divSwiCall(0x08024A31)) return;
                    abi.fetches(5);
                    const q: i32 = @bitCast(rt.r[0]);
                    if (q > 100) {
                        abi.fetches(3);
                        res = 100;
                    } else {
                        res = rt.r[0] & 0xFF;
                    }
                    abi.fetches(4);
                }
            }
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(8);
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}


/// Compute `0..100` Technique score for `army_slot` from units built vs lost (`0x08024A48`).
pub fn calcTechniqueScoreNative(army_slot: u8) u8 {
    if (unit.records.isArmyAliveNative(army_slot) == 0) return 0;
    const ui_base = types.addr.battle_ui_state;
    const mode = mem.readU8(ui_base +% types.BattleUiState.game_mode_off);
    const grace: i32 = if (mode == 1) blk: {
        if (mem.readU8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off) != 0) return 100;
        break :blk 20;
    } else 10;
    const ea = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    var built: i32 = 0;
    var lost: i32 = 0;
    for (1..25) |u| {
        const off = @as(u32, @intCast(u));
        built +%= mem.readU8(ea +% types.UnitEntity.units_built_base_off +% off);
        lost +%= mem.readU8(ea +% types.UnitEntity.units_lost_base_off +% off);
    }
    if (built == 0 or built < lost) return 0;
    const pct_lost = @divTrunc(100 *% lost, built);
    const raw = grace -% (pct_lost -% 100);
    if (raw > 99) return 100;
    if (raw < 0) return 0;
    return @truncate(@as(u32, @bitCast(raw)));
}


/// Return `0..100` Technique score in `r0` for `u8(r0)` (`0x08024A48`).
pub fn calcTechniqueScore() callconv(.c) void {
    if (!abi.enter(0x08024A48)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = calcTechniqueScoreNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const army: u8 = @truncate(rt.r[0]);
    rt.r[0] = army;
    if (!abi.call(unit.records.isArmyAlive, 0x08024A55)) return;
    abi.fetches(5);
    var res: u32 = 0;
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        abi.fetches(3);
    } else {
        abi.fetches(6);
        const mode = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.game_mode_off);
        var grace: i32 = 10;
        var adv_auto = false;
        if (mode == 1) {
            abi.fetches(7);
            if (mem.readU8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off) != 0) {
                abi.fetches(4);
                res = 100;
                adv_auto = true;
            } else {
                abi.fetches(4);
                grace = 20;
            }
        } else {
            abi.fetches(3);
        }
        if (!adv_auto) {
            abi.fetches(14);
            const ea = mem.entitySlotAddr(mem.entityTableBase(), army);
            var built: i32 = 0;
            var lost: i32 = 0;
            var u: u32 = 1;
            while (u <= 24) : (u += 1) {
                abi.fetches(13);
                built +%= mem.readU8(ea +% types.UnitEntity.units_built_base_off +% u);
                lost +%= mem.readU8(ea +% types.UnitEntity.units_lost_base_off +% u);
            }
            abi.fetches(4);
            if (built == 0) {
                abi.fetches(3);
                res = 0;
            } else {
                abi.fetches(4);
                if (built < lost) {
                    abi.fetches(3);
                    res = 0;
                } else {
                    abi.fetches(7);
                    rt.r[0] = @bitCast(100 *% lost);
                    rt.r[1] = @bitCast(built);
                    if (!math.divSigned32Call(0x08024ABB)) return;
                    abi.fetches(6);
                    const pct_lost: i32 = @bitCast(rt.r[0]);
                    const raw = grace -% (pct_lost -% 100);
                    if (raw > 99) {
                        abi.fetches(4);
                        res = 100;
                    } else {
                        abi.fetches(4);
                        if (raw < 0) {
                            abi.fetches(3);
                            res = 0;
                        } else {
                            abi.fetches(5);
                            res = @as(u32, @bitCast(raw)) & 0xFF;
                        }
                    }
                }
            }
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturnR1();
}


/// Map total match score `i16` to rank index `0..5` (`0..4` = C..S, `5` = S+ when campaign/mode != 0) (`0x080397B8`).
pub fn scoreToRankGradeNative(score: i16) u8 {
    if (score <= 0xF9) return 0;
    if (score <= 0x1C1) return 1;
    if (score <= 0x289) return 2;
    if (score <= 0x351) return 3;
    if (score <= 0x3B5) return 4;
    return if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.game_mode_off) != 0) 5 else 4;
}


/// Convert `i16(r0)` total score into rank tier `0..5` in `r0` (`0x080397B8`).
pub fn scoreToRankGrade() callconv(.c) void {
    if (!abi.enter(0x080397B8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = scoreToRankGradeNative(@bitCast(@as(u16, @truncate(rt.r[0]))));
        abi.retLr();
        return;
    }
    abi.fetches(6);
    const score: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const score_i32: i32 = score;
    const grade = scoreToRankGradeNative(score);
    abi.fetches(if (score <= 0xF9) @as(u32, 7) else if (score <= 0x1C1) @as(u32, 12) else if (score <= 0x289) @as(u32, 17) else if (score <= 0x351) @as(u32, 22) else if (score <= 0x3B5) @as(u32, 27) else 32);
    rt.r[1] = @bitCast(score_i32);
    abi.setRegNz(&rt.r[0], grade);
    abi.retLr();
}


/// Compute Speed, Power, Technique, Total, and Rank Grade across armies `1..4` (`0x08024AE0`).
pub fn computeAllArmyScoresNative() void {
    const base = mem.entityTableBase();
    for (1..5) |slot| {
        const army: u8 = @intCast(slot);
        const ea = mem.entitySlotAddr(base, slot);
        mem.writeU8(ea +% types.UnitEntity.speed_score_off, calcSpeedScoreNative(army));
        mem.writeU8(ea +% types.UnitEntity.power_score_off, calcPowerScoreNative(army));
        mem.writeU8(ea +% types.UnitEntity.technique_score_off, calcTechniqueScoreNative(army));
        const weighted = calcWeightedRankScoreNative(army);
        const new_total: u16 = @truncate(weighted +% mem.readU16(ea +% types.UnitEntity.total_score_off));
        mem.writeU16(ea +% types.UnitEntity.total_score_off, new_total);
        mem.writeU8(ea +% types.UnitEntity.rank_grade_off, scoreToRankGradeNative(@bitCast(new_total)));
    }
}


/// Compute and persist Speed/Power/Technique/Total/Grade across all 4 armies (`0x08024AE0`).
pub fn computeAllArmyScores() callconv(.c) void {
    if (!abi.enter(0x08024AE0)) return;
    if (comptime hal.config.is_native) {
        computeAllArmyScoresNative();
        abi.retLr();
        return;
    }
    abi.fetches(5);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    var slot: u32 = 1;
    while (slot <= 4) : (slot += 1) {
        abi.fetches(5);
        rt.r[0] = slot;
        if (!abi.call(calcSpeedScore, 0x08024AED)) return;
        abi.fetches(12);
        abi.write8(mem.entitySlotAddr(mem.entityTableBase(), slot) +% types.UnitEntity.speed_score_off, @truncate(rt.r[0]));
        rt.r[0] = slot;
        if (!abi.call(calcPowerScore, 0x08024B01)) return;
        abi.fetches(9);
        abi.write8(mem.entitySlotAddr(mem.entityTableBase(), slot) +% types.UnitEntity.power_score_off, @truncate(rt.r[0]));
        rt.r[0] = slot;
        if (!abi.call(calcTechniqueScore, 0x08024B0F)) return;
        abi.fetches(9);
        abi.write8(mem.entitySlotAddr(mem.entityTableBase(), slot) +% types.UnitEntity.technique_score_off, @truncate(rt.r[0]));
        rt.r[0] = slot;
        if (!abi.call(calcWeightedRankScore, 0x08024B1D)) return;
        abi.fetches(11);
        const ea = mem.entitySlotAddr(mem.entityTableBase(), slot);
        const sum: u16 = @truncate(rt.r[0] +% mem.readU16(ea +% types.UnitEntity.total_score_off));
        abi.write16(ea +% types.UnitEntity.total_score_off, sum);
        rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(sum))));
        if (!abi.call(scoreToRankGrade, 0x08024B2F)) return;
        abi.fetches(11);
        const grade_addr = mem.entitySlotAddr(mem.entityTableBase(), slot) +% types.UnitEntity.rank_grade_off;
        abi.write8(grade_addr, @truncate(rt.r[0]));
        rt.r[4] = grade_addr;
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}


/// Add `delta` to `entity[army_slot].bonus_score` (`+0x34`), clamped to `999` (`0x08024B50`).
pub fn addBonusScoreCappedNative(army_slot: u8, delta: u16) void {
    const ea = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    const cur = mem.readU16(ea +% types.UnitEntity.bonus_score_off);
    const head = @as(i32, 0x3E7) -% @as(i32, cur);
    const clamped: u16 = if (head >= @as(i32, delta)) cur +% delta else 0x3E7;
    mem.writeU16(ea +% types.UnitEntity.bonus_score_off, clamped);
}


/// Add `u16(r1)` bonus score to army `u8(r0)`, saturating at `999` (`0x08024B50`).
pub fn addBonusScoreCapped() callconv(.c) void {
    if (!abi.enter(0x08024B50)) return;
    if (comptime hal.config.is_native) {
        addBonusScoreCappedNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(17);
    abi.pushLr();
    abi.pushReg(4);
    const army: u8 = @truncate(rt.r[0]);
    const delta: u16 = @truncate(rt.r[1]);
    const ea = mem.entitySlotAddr(mem.entityTableBase(), army);
    const cur = mem.readU16(ea +% types.UnitEntity.bonus_score_off);
    const head = @as(i32, 0x3E7) -% @as(i32, cur);
    const clamped: u16 = if (head >= @as(i32, delta)) cur +% delta else 0x3E7;
    abi.fetches(9);
    abi.write16(ea +% types.UnitEntity.bonus_score_off, clamped);
    rt.r[1] = cur;
    rt.r[2] = ea;
    rt.r[3] = 0x3E7;
    rt.r[4] = abi.popReg();
    abi.popReturn();
}


/// Increment active army's weather-turn counter and return `1` if all other alive armies match (`0x080352EC`).
pub fn advanceWeatherTurnCounterNative() u8 {
    const active = mem.readU16(types.addr.active_cursor_state);
    const active_addr = types.addr.weather_turn_state +% 3 +% active;
    const new_val: u8 = mem.readU8(active_addr) +% 1;
    mem.writeU8(active_addr, new_val);
    for (1..5) |slot| {
        const s: u16 = @intCast(slot);
        if (s == active) continue;
        if (unit.records.isArmyAliveNative(@truncate(s)) == 0) continue;
        if (mem.readU8(types.addr.weather_turn_state +% 3 +% s) != new_val) return 0;
    }
    return 1;
}


/// Increment per-army weather turn counter and return `1` in `r0` when round completes (`0x080352EC`).
pub fn advanceWeatherTurnCounter() callconv(.c) void {
    if (!abi.enter(0x080352EC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = advanceWeatherTurnCounterNative();
        abi.retLr();
        return;
    }
    abi.fetches(16);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const active = mem.readU16(types.addr.active_cursor_state);
    const active_addr = types.addr.weather_turn_state +% 3 +% active;
    const new_val: u8 = mem.readU8(active_addr) +% 1;
    abi.write8(active_addr, new_val);
    var res: u32 = 1;
    var slot: u32 = 1;
    while (slot <= 4) : (slot += 1) {
        abi.fetches(4);
        if (slot != active) {
            abi.fetches(11);
            rt.r[0] = slot;
            if (!abi.call(unit.records.isArmyAlive, 0x08035329)) return;
            abi.fetches(5);
            if (@as(u8, @truncate(rt.r[0])) != 0) {
                abi.fetches(6);
                if (mem.readU8(types.addr.weather_turn_state +% 3 +% slot) != new_val) {
                    abi.fetches(4);
                    res = 0;
                    break;
                }
            }
        }
        abi.fetches(5);
    }
    if (res == 1) abi.fetches(3);
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturnR1();
}


/// Clear per-army weather turn counters and set `weather_turn_state[0] = 30` (`0x08035348`).
pub fn resetWeatherTurnStateNative() void {
    for (1..5) |slot| {
        mem.writeU8(types.addr.weather_turn_state +% 3 +% @as(u32, @intCast(slot)), 0);
    }
    mem.writeU8(types.addr.weather_turn_state, 0x1E);
}


/// Clear per-army weather counters and initialize `weather_turn_state[0] = 30` (`0x08035348`).
pub fn resetWeatherTurnState() callconv(.c) void {
    if (!abi.enter(0x08035348)) return;
    if (comptime hal.config.is_native) {
        resetWeatherTurnStateNative();
        abi.retLr();
        return;
    }
    abi.fetches(6);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    var slot: u32 = 1;
    while (slot <= 4) : (slot += 1) {
        abi.fetches(5);
        rt.r[0] = slot;
        if (!abi.call(unit.records.isArmyAlive, 0x08035357)) return;
        abi.fetches(5);
        if (@as(u8, @truncate(rt.r[0])) != 0) {
            abi.fetches(4);
            _ = mem.readU16(types.addr.active_cursor_state);
        }
        abi.fetches(10);
        abi.write8(types.addr.weather_turn_state +% 3 +% slot, 0);
    }
    abi.fetches(7);
    abi.write8(types.addr.weather_turn_state, 0x1E);
    rt.r[1] = types.addr.weather_turn_state;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}


/// Reset random weather turn counters when switching into a new non-clear weather (`0x08035388`).
pub fn syncRandomWeatherStartNative(new_weather: u8) void {
    if (new_weather == 0) return;
    if (new_weather == mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off)) return;
    resetWeatherTurnStateNative();
}


/// Reset weather turn counters if `u8(r0) != 0` and differs from current weather (`0x08035388`).
pub fn syncRandomWeatherStart() callconv(.c) void {
    if (!abi.enter(0x08035388)) return;
    if (comptime hal.config.is_native) {
        syncRandomWeatherStartNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(7);
    abi.pushLr();
    const nw: u8 = @truncate(rt.r[0]);
    rt.r[1] = nw;
    if (nw != 0) {
        abi.fetches(7);
        const cur_w = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off);
        if (nw != cur_w) {
            abi.fetches(4);
            if (!abi.call(resetWeatherTurnState, 0x080353A1)) return;
        }
    }
    abi.fetches(4);
    abi.popReturn();
}


/// Advance random weather for the turn and return resulting weather code `0..2` (`0x080353D4`).
pub fn stepRandomWeatherNative() u8 {
    const ui_base = types.addr.battle_ui_state;
    var cur: u8 = mem.readU8(ui_base +% types.BattleUiState.weather_off);
    const mode = mem.readU8(ui_base +% types.BattleUiState.weather_mode_off);
    if (cur > 2) cur = 0;
    if (cur == 0) {
        if (mode != 1) return cur;
        if (math.rollPercentChanceNative(mem.readU8(types.addr.weather_turn_state +% 2)) != 0) return 1;
        if (math.rollPercentChanceNative(mem.readU8(types.addr.weather_turn_state +% 1)) != 0) return 2;
        return cur;
    }
    if (mode == 2) return cur;
    if (cur == mem.readU8(ui_base +% types.BattleUiState.base_weather_off) and mode == 3) return cur;
    if (advanceWeatherTurnCounterNative() == 0) return cur;
    return mem.readU8(ui_base +% types.BattleUiState.base_weather_off);
}


/// Step weather state machine for the turn and return weather id in `r0` (`0x080353D4`).
pub fn stepRandomWeather() callconv(.c) void {
    if (!abi.enter(0x080353D4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = stepRandomWeatherNative();
        abi.retLr();
        return;
    }
    abi.fetches(10);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const ui_base = types.addr.battle_ui_state;
    rt.r[2] = ui_base;
    var cur: u8 = mem.readU8(ui_base +% types.BattleUiState.weather_off);
    const mode = mem.readU8(ui_base +% types.BattleUiState.weather_mode_off);
    var res: u32 = cur;
    if (cur != 0) {
        abi.fetches(4);
        if (cur > 2) {
            abi.fetches(3);
            cur = 0;
            res = 0;
        } else {
            abi.fetches(11);
            if (mode == 2) {
                // keep cur
            } else {
                abi.fetches(7);
                const base_w = mem.readU8(ui_base +% types.BattleUiState.base_weather_off);
                var hold_fixed = false;
                if (cur == base_w) {
                    abi.fetches(4);
                    if (mode == 3) hold_fixed = true;
                }
                if (!hold_fixed) {
                    abi.fetches(4);
                    if (!abi.call(advanceWeatherTurnCounter, 0x0803543D)) return;
                    abi.fetches(5);
                    if (@as(u8, @truncate(rt.r[0])) != 0) {
                        abi.fetches(5);
                        res = mem.readU8(ui_base +% types.BattleUiState.base_weather_off);
                    }
                }
            }
            abi.fetches(6);
            rt.r[0] = res;
            rt.r[4] = abi.popReg();
            rt.r[5] = abi.popReg();
            abi.popReturnR1();
            return;
        }
    }
    abi.fetches(6);
    if (mode == 1) {
        abi.fetches(6);
        rt.r[0] = mem.readU8(types.addr.weather_turn_state +% 2);
        if (!abi.call(math.rollPercentChance, 0x080353FF)) return;
        abi.fetches(5);
        if (@as(u8, @truncate(rt.r[0])) != 0) {
            abi.fetches(4);
            res = 1;
        } else {
            abi.fetches(5);
            rt.r[0] = mem.readU8(types.addr.weather_turn_state +% 1);
            if (!abi.call(math.rollPercentChance, 0x08035417)) return;
            abi.fetches(5);
            if (@as(u8, @truncate(rt.r[0])) != 0) {
                abi.fetches(4);
                res = 2;
            }
        }
    }
    abi.fetches(6);
    rt.r[0] = res;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturnR1();
}


/// Set `battle_cmd_flag = 1` and return `1` if `day_counter <= 4`, else `0` (`0x08037254`).
pub fn checkMissionDayLe4Native() u8 {
    return shared.checkMissionDayReturnNative(.le, 4);
}

pub fn checkMissionDayLe4() callconv(.c) void {
    if (!abi.enter(0x08037254)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = checkMissionDayLe4Native();
        abi.retLr();
        return;
    }
    shared.checkMissionDayReturnAbi(.le, 4);
}


/// Set `battle_cmd_flag = 1` and return `1` if `day_counter <= 10`, else `0` (`0x08037270`).
pub fn checkMissionDayLe10Native() u8 {
    return shared.checkMissionDayReturnNative(.le, 10);
}

pub fn checkMissionDayLe10() callconv(.c) void {
    if (!abi.enter(0x08037270)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = checkMissionDayLe10Native();
        abi.retLr();
        return;
    }
    shared.checkMissionDayReturnAbi(.le, 10);
}


/// Set `battle_cmd_flag = 1` and return `1` if `day_counter > 9`, else `0` (`0x0803728C`).
pub fn checkMissionDayGt9Native() u8 {
    return shared.checkMissionDayReturnNative(.gt, 9);
}

pub fn checkMissionDayGt9() callconv(.c) void {
    if (!abi.enter(0x0803728C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = checkMissionDayGt9Native();
        abi.retLr();
        return;
    }
    shared.checkMissionDayReturnAbi(.gt, 9);
}


/// Set `battle_cmd_flag = 1` if `day_counter == 2` (`0x080372A8`).
pub fn triggerMissionDayEq2Native() void {
    shared.triggerMissionDayFlagNative(.eq, 2);
}

pub fn triggerMissionDayEq2() callconv(.c) void {
    if (!abi.enter(0x080372A8)) return;
    if (comptime hal.config.is_native) {
        triggerMissionDayEq2Native();
        abi.retLr();
        return;
    }
    shared.triggerMissionDayFlagAbi(.eq, 2);
}


/// Set `battle_cmd_flag = 1` if `day_counter == 3` (`0x080372C0`).
pub fn triggerMissionDayEq3Native() void {
    shared.triggerMissionDayFlagNative(.eq, 3);
}

pub fn triggerMissionDayEq3() callconv(.c) void {
    if (!abi.enter(0x080372C0)) return;
    if (comptime hal.config.is_native) {
        triggerMissionDayEq3Native();
        abi.retLr();
        return;
    }
    shared.triggerMissionDayFlagAbi(.eq, 3);
}


/// Set `battle_cmd_flag = 1` if `day_counter <= 10` (`0x080372D8`).
pub fn triggerMissionDayLe10Native() void {
    shared.triggerMissionDayFlagNative(.le, 10);
}

pub fn triggerMissionDayLe10() callconv(.c) void {
    if (!abi.enter(0x080372D8)) return;
    if (comptime hal.config.is_native) {
        triggerMissionDayLe10Native();
        abi.retLr();
        return;
    }
    shared.triggerMissionDayFlagAbi(.le, 10);
}


/// Set `battle_cmd_flag = 1` if `day_counter > 9` (`0x080372F0`).
pub fn triggerMissionDayGt9Native() void {
    shared.triggerMissionDayFlagNative(.gt, 9);
}

pub fn triggerMissionDayGt9() callconv(.c) void {
    if (!abi.enter(0x080372F0)) return;
    if (comptime hal.config.is_native) {
        triggerMissionDayGt9Native();
        abi.retLr();
        return;
    }
    shared.triggerMissionDayFlagAbi(.gt, 9);
}


/// Set `battle_cmd_flag = 1` if `day_counter <= 8` (`0x08037A2C`).
pub fn triggerMissionDayLe8Native() void {
    shared.triggerMissionDayFlagNative(.le, 8);
}

pub fn triggerMissionDayLe8() callconv(.c) void {
    if (!abi.enter(0x08037A2C)) return;
    if (comptime hal.config.is_native) {
        triggerMissionDayLe8Native();
        abi.retLr();
        return;
    }
    shared.triggerMissionDayFlagAbi(.le, 8);
}


/// Set `battle_cmd_flag = 1` if `day_counter <= 10` (or `<= 14` in Advance Campaign) (`0x08037A8C`).
pub fn triggerCampaignDayLimit10or14Native() void {
    shared.triggerCampaignDayLimitNative(10, 14);
}

pub fn triggerCampaignDayLimit10or14() callconv(.c) void {
    if (!abi.enter(0x08037A8C)) return;
    if (comptime hal.config.is_native) {
        triggerCampaignDayLimit10or14Native();
        abi.retLr();
        return;
    }
    shared.triggerCampaignDayLimitAbi(10, 14);
}


/// Set `battle_cmd_flag = 1` if `day_counter <= 12` (or `<= 16` in Advance Campaign) (`0x08037B0C`).
pub fn triggerCampaignDayLimit12or16Native() void {
    shared.triggerCampaignDayLimitNative(12, 16);
}

pub fn triggerCampaignDayLimit12or16() callconv(.c) void {
    if (!abi.enter(0x08037B0C)) return;
    if (comptime hal.config.is_native) {
        triggerCampaignDayLimit12or16Native();
        abi.retLr();
        return;
    }
    shared.triggerCampaignDayLimitAbi(12, 16);
}


/// Enter link battle input mode (`+4=6, +1=2`), sync ring cursors, and play SFX `0xCE` (`0x08031880`).
pub fn enterLinkBattleInputModeNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU16(tm +% 4, 0);
    mem.writeU8(tm +% 1, 0);
    _ = shared.callAbiPreservingLr(battle.scene_ui.battleResetAnimHeaderAbi, 0x08031897);

    mem.writeU16(types.addr.link_sio_timer_state +% 6, 0xA);
    mem.writeU16(types.addr.link_sio_timer_state +% 0xA, 0);
    shared.syncLinkRingCursorsNative();

    const tm2 = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm2 +% 1, 2);
    mem.writeU16(tm2 +% 4, 6);
    _ = shared.callAbiPreservingLr(sound.setAudioConfigWordAbi, 0x080318D3);
    rt.r[0] = 0xCE;
    _ = shared.callAbiPreservingLr(sound.switchBgmAndSyncVolume, 0x080318D9);
}


/// Enter link battle input mode (`0x08031880`).
pub fn enterLinkBattleInputMode() callconv(.c) void {
    if (!abi.enter(0x08031880)) return;
    if (comptime hal.config.is_native) {
        enterLinkBattleInputModeNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            _ = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[4]));
            rt.r[2] = abi.read8(rt.r[0] +% 0x1);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
            if (!abi.call(battle.scene_ui.battleResetAnimHeaderAbi, 0x08031897)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[1] = types.addr.link_sio_timer_state;
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[4]));
            rt.r[1] = types.addr.link_send_tail_idx;
            rt.r[0] = abi.read16(types.addr.link_send_head_idx);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = types.addr.link_recv_read_idx;
            rt.r[2] = types.addr.link_recv_write_idx;
            abi.setRegNz(&rt.r[3], 0x3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 2;
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            _ = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            if (!abi.call(sound.setAudioConfigWordAbi, 0x080318D3)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xCE);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x080318D9)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Reset link session state and enter lobby host wait mode (`+1=1, +4=6`, timer `0x88`) (`0x080318F8`).
pub fn enterLinkLobbyHostWaitModeNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU16(tm +% 4, 0);
    mem.writeU8(tm +% 1, 0);
    state.link.resetLinkSessionStateNative();

    mem.writeU16(types.addr.link_sio_timer_state +% 0xA, 0x88);
    mem.writeU16(types.addr.link_sio_timer_state +% 6, 0x88);
    shared.syncLinkRingCursorsNative();

    const tm2 = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm2 +% 1, 1);
    mem.writeU16(tm2 +% 4, 6);
}


/// Enter link lobby host wait mode (`0x080318F8`).
pub fn enterLinkLobbyHostWaitMode() callconv(.c) void {
    if (!abi.enter(0x080318F8)) return;
    if (comptime hal.config.is_native) {
        enterLinkLobbyHostWaitModeNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            _ = abi.read8(rt.r[1] +% 0x1);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[2]));
            if (!abi.call(state.link.resetLinkSessionState, 0x0803190F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[1] = types.addr.link_sio_timer_state;
            abi.setRegNz(&rt.r[0], 0x88);
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.r[1] = types.addr.link_send_tail_idx;
            rt.r[0] = abi.read16(types.addr.link_send_head_idx);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = types.addr.link_recv_read_idx;
            rt.r[2] = types.addr.link_recv_write_idx;
            abi.setRegNz(&rt.r[3], 0x3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 2;
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.r[2] = types.addr.turn_mode_ptr;
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            _ = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Reset link session state and enter lobby client wait mode (`+1=1, +4=6`, timer `0x26`) (`0x08031964`).
pub fn enterLinkLobbyClientWaitModeNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU16(tm +% 4, 0);
    mem.writeU8(tm +% 1, 0);
    state.link.resetLinkSessionStateNative();
    _ = shared.callAbiPreservingLr(sound.startWarRoomMusicProcAbi, 0x0803197F);

    mem.writeU16(types.addr.link_sio_timer_state +% 0xA, 0x26);
    mem.writeU16(types.addr.link_sio_timer_state +% 6, 0x26);
    shared.syncLinkRingCursorsNative();

    const tm2 = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm2 +% 1, 1);
    mem.writeU16(tm2 +% 4, 6);
}


/// Enter link lobby client wait mode (`0x08031964`).
pub fn enterLinkLobbyClientWaitMode() callconv(.c) void {
    if (!abi.enter(0x08031964)) return;
    if (comptime hal.config.is_native) {
        enterLinkLobbyClientWaitModeNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            _ = abi.read8(rt.r[1] +% 0x1);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[2]));
            if (!abi.call(state.link.resetLinkSessionState, 0x0803197B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(sound.startWarRoomMusicProcAbi, 0x0803197F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(13);
            rt.r[1] = types.addr.link_sio_timer_state;
            abi.setRegNz(&rt.r[0], 0x26);
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.r[1] = types.addr.link_send_tail_idx;
            rt.r[0] = abi.read16(types.addr.link_send_head_idx);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = types.addr.link_recv_read_idx;
            rt.r[2] = types.addr.link_recv_write_idx;
            abi.setRegNz(&rt.r[3], 0x3);
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 3;
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            _ = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Enter link resume sync mode (`+1=3`), send `0x7FFF` sync word, and clear `link_ring_buf+0x212` (`0x080319D4`).
pub fn enterLinkResumeSyncModeNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm +% 1, 3);
    _ = shared.callAbiPreservingLr(battle.scene_ui.battleResetAnimHeaderAbi, 0x080319EF);

    mem.writeU16(types.addr.link_sio_timer_state +% 6, 0xA);
    mem.writeU16(types.addr.link_sio_timer_state +% 0xA, 0);
    _ = state.link.sendLinkSyncWordValueNative(0x7FFF, 1);

    shared.syncLinkRingCursorsNative();
    mem.writeU16(mem.readU32(types.addr.link_ring_buf_ptr) +% 0x212, 0);
}


/// Enter link resume sync mode (`0x080319D4`).
pub fn enterLinkResumeSyncMode() callconv(.c) void {
    if (!abi.enter(0x080319D4)) return;
    if (comptime hal.config.is_native) {
        enterLinkResumeSyncModeNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x4;
            rt.r[1] = 0x7FFF;
            rt.r[0] = rt.r[13];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            _ = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            if (!abi.call(battle.scene_ui.battleResetAnimHeaderAbi, 0x080319EF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[1] = types.addr.link_sio_timer_state;
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[4]));
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(state.link.sendLinkSyncWord, 0x080319FF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[1] = types.addr.link_send_tail_idx;
            rt.r[0] = abi.read16(types.addr.link_send_head_idx);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = types.addr.link_recv_read_idx;
            rt.r[2] = types.addr.link_recv_write_idx;
            abi.setRegNz(&rt.r[3], 0x3);
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 3;
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(types.addr.link_ring_buf_ptr);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x212, true);
            _ = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Exit link mode (`+1=0`), send `0x7FFF`, sync cursors, and clear ack/ready/link flags (`0x08031A58`).
pub fn exitLinkModeAndClearFlagsNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm +% 1, 0);
    _ = state.link.sendLinkSyncWordValueNative(0x7FFF, 1);
    shared.syncLinkRingCursorsNative();
    mem.writeU8(0x0300_4448, 0);
    mem.writeU8(types.addr.link_player_ready_mask, 0);
    mem.writeU8(types.addr.link_player_ack_mask, 0);
}


/// Exit link mode and clear flags (`0x08031A58`).
pub fn exitLinkModeAndClearFlags() callconv(.c) void {
    if (!abi.enter(0x08031A58)) return;
    if (comptime hal.config.is_native) {
        exitLinkModeAndClearFlagsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x4;
            rt.r[1] = 0x7FFF;
            rt.r[0] = rt.r[13];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            _ = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(state.link.sendLinkSyncWord, 0x08031A75)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[1] = types.addr.link_send_tail_idx;
            rt.r[0] = abi.read16(types.addr.link_send_head_idx);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = types.addr.link_recv_read_idx;
            rt.r[2] = types.addr.link_recv_write_idx;
            abi.setRegNz(&rt.r[3], 0x3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 2;
            continue :blk 3;
        },
        3 => {
            abi.fetches(15);
            rt.r[3] = types.addr.link_player_ack_mask;
            rt.r[2] = types.addr.link_player_ready_mask;
            rt.r[1] = 0x0300_4448;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Pop local TX action command packet if head (`+0x1AAC`) has tag `0x3F`; writes payload len to `out_len_ptr` (`0x08031AD0`).
pub fn popLocalActionCommandPacketNative(out_len_ptr: u32) u32 {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    const idx = mem.readU8(tm +% 0x1AAC);
    const entry = tm +% 0x12C +% (@as(u32, idx) *% 136);
    if (mem.readU8(entry) != 0x3F) return 0;
    mem.writeU32(out_len_ptr, mem.readU16(entry +% 4));
    return entry;
}


/// Pop local action command packet (`0x08031AD0`).
pub fn popLocalActionCommandPacket() callconv(.c) void {
    if (!abi.enter(0x08031AD0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = popLocalActionCommandPacketNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(19);
    const out_len_ptr = rt.r[0];
    const res = popLocalActionCommandPacketNative(out_len_ptr);
    if (res == 0) {
        abi.fetches(8);
        abi.setRegNz(&rt.r[0], 0);
    } else {
        abi.fetches(26);
        abi.setRegNz(&rt.r[0], res);
    }
    abi.retLr();
}


/// Enqueue remote RX action command packet into `turn_mode_ptr+0x122C` (`+0x1AAF` mod 16) (`0x08031B28`).
pub fn enqueueRemoteActionCommandPacketNative(pkt_ptr: u32) void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    const idx = mem.readU8(tm +% 0x1AAF);
    const entry = tm +% 0x122C +% (@as(u32, idx) *% 136);
    mem.writeU8(entry, mem.readU8(pkt_ptr));
    mem.writeU8(entry +% 1, mem.readU8(pkt_ptr +% 1));
    mem.writeU16(entry +% 2, mem.readU16(pkt_ptr +% 2));
    const len = mem.readU16(pkt_ptr +% 4);
    mem.writeU16(entry +% 4, len);
    var i: u32 = 0;
    while (i < len) : (i += 1) {
        mem.writeU8(entry +% 6 +% i, mem.readU8(pkt_ptr +% 6 +% i));
    }
    mem.writeU8(tm +% 0x1AAF, (idx +% 1) & 0xF);
}


/// Enqueue remote action command packet (`0x08031B28`).
pub fn enqueueRemoteActionCommandPacket() callconv(.c) void {
    if (!abi.enter(0x08031B28)) return;
    if (comptime hal.config.is_native) {
        enqueueRemoteActionCommandPacketNative(rt.r[0]);
        abi.retLr();
        return;
    }
    const pkt_ptr = rt.r[0];
    const len = mem.readU16(pkt_ptr +% 4);
    abi.fetches(28);
    if (len > 0) {
        abi.fetches(4 +% @as(u32, len) *% 10);
    }
    enqueueRemoteActionCommandPacketNative(pkt_ptr);
    abi.fetches(19);
    abi.retLr();
}


/// Enqueue a 20-byte `0x3F` local action command packet into `turn_mode_ptr+0x12C` (`0x08031BA0`).
pub fn enqueueLocalActionCommandPacketNative(payload_ptr: u32) void {
    shared.enqueueLocalActionCommandPacketSizedNative(payload_ptr, 0x14);
}


/// Enqueue 20-byte local action command packet (`0x08031BA0`).
pub fn enqueueLocalActionCommandPacket() callconv(.c) void {
    if (!abi.enter(0x08031BA0)) return;
    if (comptime hal.config.is_native) {
        enqueueLocalActionCommandPacketNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(33 +% 20 * 11 +% 19);
    enqueueLocalActionCommandPacketNative(rt.r[0]);
    abi.retLr();
}


/// Enqueue a 128-byte `0x3F` extended local action command packet into `turn_mode_ptr+0x12C` (`0x08031C1C`).
pub fn enqueueExtendedActionCommandPacketNative(payload_ptr: u32) void {
    shared.enqueueLocalActionCommandPacketSizedNative(payload_ptr, 0x80);
}


/// Enqueue 128-byte extended local action command packet (`0x08031C1C`).
pub fn enqueueExtendedActionCommandPacket() callconv(.c) void {
    if (!abi.enter(0x08031C1C)) return;
    if (comptime hal.config.is_native) {
        enqueueExtendedActionCommandPacketNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(33 +% 128 * 11 +% 19);
    enqueueExtendedActionCommandPacketNative(rt.r[0]);
    abi.retLr();
}


/// Dequeue 20-byte remote action command packet matching expected sequence; sends `0x3E` ack on mismatch (`0x08031C98`).
pub fn dequeueRemoteActionCommandPacketNative(out_buf: u32) i32 {
    return shared.dequeueRemoteActionCommandPacketSizedNative(out_buf, 0x14);
}


/// Dequeue 20-byte remote action command packet (`0x08031C98`).
pub fn dequeueRemoteActionCommandPacket() callconv(.c) void {
    if (!abi.enter(0x08031C98)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(dequeueRemoteActionCommandPacketNative(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{7});
            rt.r[8] = rt.r[0];
            continue :blk 1;
        },
        1 => {
            abi.fetches(17);
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[4] = abi.read32(rt.r[2] +% 0x0);
            rt.r[7] = 0x1AAE;
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[7], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = 0x122C;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x3F, true);
            if (!rt.CPU_Z) continue :blk 3;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read8(rt.r[5] +% 0x1);
            rt.r[0] = abi.read8(rt.r[4] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x24, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[5] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{3});
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        6 => {
            abi.fetches(16);
            rt.r[0] = types.addr.link_pkt_scratch_buf;
            abi.setRegNz(&rt.r[1], 0x3E);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x6);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
            rt.r[3] = abi.read8(rt.r[5] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x4);
            if (!abi.call(state.link.enqueueLinkSendPacket, 0x08031D09)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x6, true);
            continue :blk 9;
        },
        8 => {
            abi.fetches(17);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[4]));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            _ = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            _ = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        9 => {
            abi.fetches(12);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x13, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 9;
            continue :blk 10;
        },
        10 => {
            abi.fetches(27);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x24, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            _ = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = 0x1AAE;
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            _ = abi.read8(rt.r[3] +% 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            _ = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        else => unreachable,
    }
}


/// Dequeue 128-byte extended remote action command packet matching expected sequence (`0x08031D84`).
pub fn dequeueExtendedRemoteActionCommandPacketNative(out_buf: u32) i32 {
    return shared.dequeueRemoteActionCommandPacketSizedNative(out_buf, 0x80);
}


/// Dequeue 128-byte extended remote action command packet (`0x08031D84`).
pub fn dequeueExtendedRemoteActionCommandPacket() callconv(.c) void {
    if (!abi.enter(0x08031D84)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(dequeueExtendedRemoteActionCommandPacketNative(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{7});
            rt.r[8] = rt.r[0];
            continue :blk 1;
        },
        1 => {
            abi.fetches(17);
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[4] = abi.read32(rt.r[2] +% 0x0);
            rt.r[6] = 0x1AAE;
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = 0x122C;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x3F, true);
            if (!rt.CPU_Z) continue :blk 3;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read8(rt.r[5] +% 0x1);
            rt.r[0] = abi.read8(rt.r[4] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x24, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[5] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{3});
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        6 => {
            abi.fetches(16);
            rt.r[0] = types.addr.link_pkt_scratch_buf;
            abi.setRegNz(&rt.r[1], 0x3E);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x6);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
            rt.r[3] = abi.read8(rt.r[5] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x4);
            if (!abi.call(state.link.enqueueLinkSendPacket, 0x08031DF5)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 9;
        },
        8 => {
            abi.fetches(17);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[4]));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            _ = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            _ = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x6, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(12);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 10;
            continue :blk 11;
        },
        11 => {
            abi.fetches(27);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            rt.r[3] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x24, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            _ = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = 0x1AAE;
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            _ = abi.read8(rt.r[3] +% 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            _ = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        else => unreachable,
    }
}


/// Poll link slot validity; if connected, transition to phase `5`, set `battle_ui_state+0x32=1`, send sync, and clear proc (`0x08031EE8`).
pub fn stepLinkAbortCheckProcNative() void {
    if (!pollLinkSlotValidityNative()) return;
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm +% 0x1E, 0);
    mem.writeU16(tm +% 4, 5);
    mem.writeU8(types.addr.battle_ui_state +% 0x32, 1);
    _ = state.link.sendLinkSyncWordNative(types.addr.frame_gate_mask, 1);
    rt.r[0] = mem.readU8(types.addr.active_proc_idx);
    _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08031F25);
}


/// Step link abort check proc (`0x08031EE8`).
pub fn stepLinkAbortCheckProc() callconv(.c) void {
    if (!abi.enter(0x08031EE8)) return;
    if (comptime hal.config.is_native) {
        stepLinkAbortCheckProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(pollLinkSlotValidity, 0x08031EEF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(21);
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            _ = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x5);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = types.addr.battle_ui_state;
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = types.addr.frame_gate_mask;
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(state.link.sendLinkSyncWord, 0x08031F1D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(types.addr.active_proc_idx);
            if (!proc.clearProcSlotCall(0x08031F25)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}


/// Step SIO transfer, store slot into `turn_mode_ptr[+6]`, and return `true` if slot != `-1` (`0x08031F38`).
pub fn pollLinkSlotValidityNative() bool {
    const slot = battle.preview.stepLinkSioTransferNative();
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm +% 6, @truncate(@as(u32, @bitCast(slot))));
    const signed_slot: i8 = @bitCast(mem.readU8(tm +% 6));
    return signed_slot != -1;
}


/// Poll link slot validity (`0x08031F38`).
pub fn pollLinkSlotValidity() callconv(.c) void {
    if (!abi.enter(0x08031F38)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(pollLinkSlotValidityNative());
        abi.retLr();
        return;
    }
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(battle.preview.stepLinkSioTransfer, 0x08031F3F)) return;
    abi.fetches(14);
    const tm = abi.read32(types.addr.turn_mode_ptr);
    _ = abi.read8(tm +% 6);
    abi.write8(tm +% 6, @truncate(rt.r[0]));
    const slot_s: i8 = @bitCast(abi.read8(tm +% 6));
    const ok: u32 = if (slot_s == -1) 0 else 1;
    abi.fetches(if (slot_s == -1) @as(u32, 3) else 4);
    abi.setRegNz(&rt.r[0], ok);
    abi.fetches(4);
    legacy_clusters.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}


/// Every 16 ticks of `turn_mode_ptr[+0x1E]`, send 26-byte `0x2C` result summary packet (`0x08031FA0`).
pub fn sendLinkResultSummaryPacketNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    const cnt = mem.readU8(tm +% 0x1E);
    if (cnt <= 0xF) {
        mem.writeU8(tm +% 0x1E, cnt +% 1);
        return;
    }
    const pkt = types.addr.link_result_pkt_buf;
    for (0..0xC) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(pkt +% 6 +% off, mem.readU8(types.addr.result_summary_buf +% off));
    }
    mem.writeU8(pkt, 0x2C);
    const tm2 = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(pkt +% 1, mem.readU8(tm2 +% 6));
    mem.writeU16(pkt +% 2, mem.readU8(tm2));
    _ = state.link.enqueueLinkSendPacketNative(pkt, 0x1A);
    mem.writeU8(mem.readU32(types.addr.turn_mode_ptr) +% 0x1E, 0);
}


/// Send link result summary packet (`0x08031FA0`).
pub fn sendLinkResultSummaryPacket() callconv(.c) void {
    if (!abi.enter(0x08031FA0)) return;
    if (comptime hal.config.is_native) {
        sendLinkResultSummaryPacketNative();
        abi.retLr();
        return;
    }
    abi.fetches(9);
    const tm = abi.read32(types.addr.turn_mode_ptr);
    const cnt = abi.read8(tm +% 0x1E);
    if (cnt <= 0xF) {
        abi.fetches(7 +% 5);
        sendLinkResultSummaryPacketNative();
        abi.retLr();
        return;
    }
    abi.fetches(6 +% 12 * 9 +% 14);
    const pkt = types.addr.link_result_pkt_buf;
    for (0..0xC) |i| {
        const off: u32 = @intCast(i);
        abi.write8(pkt +% 6 +% off, abi.read8(types.addr.result_summary_buf +% off));
    }
    abi.write8(pkt, 0x2C);
    abi.write8(pkt +% 1, abi.read8(tm +% 6));
    abi.write16(pkt +% 2, abi.read8(tm));
    rt.r[0] = pkt;
    abi.setRegNz(&rt.r[1], 0x1A);
    if (!abi.call(state.link.enqueueLinkSendPacket, 0x08031FEB)) return;
    abi.fetches(5 +% 5);
    const tm2 = abi.read32(types.addr.turn_mode_ptr);
    _ = abi.read8(tm2 +% 0x1E);
    abi.write8(tm2 +% 0x1E, 0);
    abi.retLr();
}


/// Populate `army_alive_table[1..4]` from connected link players and mark local slot in `battle_ui_state` (`0x08032000`).
pub fn populateArmyAliveTableFromLinkNative() void {
    for (0..4) |i| {
        const idx: u32 = @intCast(i);
        const val: u8 = if (state.link.isLinkPlayerConnectedNative(@intCast(i))) @intCast(idx +% 3) else 0;
        mem.writeU8(types.addr.army_alive_table +% 1 +% idx, val);
    }
    const local_slot: i8 = @bitCast(mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 6));
    const dst: u32 = @bitCast(@as(i32, @bitCast(types.addr.battle_ui_state)) +% @as(i32, local_slot) +% 0x39);
    mem.writeU8(dst, 1);
}


/// Populate `army_alive_table` from link players (`0x08032000`).
pub fn populateArmyAliveTableFromLink() callconv(.c) void {
    if (!abi.enter(0x08032000)) return;
    if (comptime hal.config.is_native) {
        populateArmyAliveTableFromLinkNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = types.addr.army_alive_table;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state.link.isLinkPlayerConnected, 0x0803200F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x3, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = types.addr.battle_ui_state;
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x39, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Snapshot local slot (`+0x1AB4`), connected count (`+0x1AB3`), bitmask (`+0x1AB2`), and frame gate (`+0x1AB0`) (`0x08032054`).
pub fn snapshotConnectedArmiesForBattleNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm +% 0x1AB4, mem.readU8(tm +% 6));
    mem.writeU8(tm +% 0x1AB3, 0);
    mem.writeU8(tm +% 0x1AB2, 0);
    for (0..4) |i| {
        if (state.link.isLinkPlayerConnectedNative(@intCast(i))) {
            const tm_cur = mem.readU32(types.addr.turn_mode_ptr);
            mem.writeU8(tm_cur +% 0x1AB3, mem.readU8(tm_cur +% 0x1AB3) +% 1);
            mem.writeU8(tm_cur +% 0x1AB2, mem.readU8(tm_cur +% 0x1AB2) | @as(u8, @truncate(@as(u32, 1) << @intCast(i))));
        }
    }
    const tm_end = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU16(tm_end +% 0x1AB0, @truncate(mem.readU32(types.addr.frame_gate_mask)));
}


/// Snapshot connected armies for battle (`0x08032054`).
pub fn snapshotConnectedArmiesForBattle() callconv(.c) void {
    if (!abi.enter(0x08032054)) return;
    if (comptime hal.config.is_native) {
        snapshotConnectedArmiesForBattleNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[1] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read8(rt.r[0] +% 0x6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1AB4, true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1AB3, true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1AB2, true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state.link.isLinkPlayerConnected, 0x08032087)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1AB3, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            _ = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1AB2, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.armLsl(rt.r[1], rt.r[4] & 0xFF));
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            _ = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        6 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[1] = abi.read32(types.addr.frame_gate_mask);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1AB0, true);
            _ = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Handle link cancel wait proc (`link_cancel_proc_def`) and B-button cancellation (`0x08032988`).
pub fn stepLinkCancelWaitProcNative() void {
    mem.writeU16(types.addr.co_power_proc_flag_31f4, 0);
    rt.r[0] = types.addr.link_cancel_proc_def;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x08032997);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) == -1) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x080329AB);
    }
    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 2) != 0) {
        rt.r[0] = 0x66;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x080329BF);
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x080329CB);
    }
    const ov = mem.readU32(types.addr.map_overlay_ptr);
    const next = switchTurnOverlayStageNative(mem.readU16(ov), 0, 2);
    mem.writeU16(mem.readU32(types.addr.map_overlay_ptr), next);
}


/// Step link cancel wait proc (`0x08032988`).
pub fn stepLinkCancelWaitProc() callconv(.c) void {
    if (!abi.enter(0x08032988)) return;
    if (comptime hal.config.is_native) {
        stepLinkCancelWaitProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = types.addr.co_power_proc_flag_31f4;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = types.addr.link_cancel_proc_def;
            if (!proc.allocProcSlotCall(0x08032997)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(types.addr.ai_input_state_ptr_31b4);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 5;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(types.addr.active_proc_idx);
            if (!proc.clearProcSlotCall(0x080329AB)) return;
            continue :blk 2;
        },
        4 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x080329BF)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(switchTurnOverlayStage, 0x080329D9)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(types.addr.active_proc_idx);
            if (!proc.clearProcSlotCall(0x080329CB)) return;
            continue :blk 5;
        },
        7 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Transition turn overlay banner sprite from `cur_stage` to `next_stage` with `param` (`0x08032B34`).
pub fn switchTurnOverlayStageNative(cur_stage: u16, next_stage: u16, param: u16) u16 {
    if (cur_stage == next_stage) return next_stage;
    _ = shared.callAbiPreservingLr(sprite_anim.winOverlayProcsKillAllAbi, 0x08032B4B);
    {
        rt.r[13] -%= 8;
        defer rt.r[13] +%= 8;
        abi.write32(rt.r[13], 2);
        abi.write32(rt.r[13] +% 4, 0xBA << 1);
        rt.r[0] = types.addr.bg2_reach_tilemap_buf;
        rt.r[1] = 3;
        rt.r[2] = 0x11;
        rt.r[3] = 0x1A;
        _ = shared.callAbiPreservingLr(hw.fillBgTilemapRectAbi, 0x08032B63);

        const oam_ptr = mem.readU32(types.addr.turn_banner_proc_table +% (@as(u32, next_stage) << 2));
        abi.write32(rt.r[13], 0xC0 << 6);
        abi.write32(rt.r[13] +% 4, 0x98 << 1);
        rt.r[0] = 3;
        rt.r[1] = 0x11;
        rt.r[2] = types.addr.bg2_reach_tilemap_buf;
        rt.r[3] = oam_ptr;
        _ = shared.callAbiPreservingLr(sprite_anim.winOverlayProcAllocAbi, 0x08032B81);
    }
    mem.writeU8(rt.r[0] +% 0x3A, @truncate(param));
    return next_stage;
}


/// Switch turn overlay stage (`0x08032B34`).
pub fn switchTurnOverlayStage() callconv(.c) void {
    if (!abi.enter(0x08032B34)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = switchTurnOverlayStageNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x08032B4B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            rt.r[4] = types.addr.bg2_reach_tilemap_buf;
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[2], 0x11);
            abi.setRegNz(&rt.r[3], 0x1A);
            if (!hw.fillTileRectCall(0x08032B63)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(17);
            rt.r[1] = types.addr.turn_banner_proc_table;
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x98);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x11);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.winOverlayProcAllocAbi, 0x08032B81)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Main Link Lobby handshake state machine (`0x08032B98`).
pub fn stepLinkLobbyHandshakeProcNative() void {
    var stalled_cnt: u32 = 0;
    const stage_ok = (state.link.countConnectedLinkPlayersNative() > 1) and
        (state.link.buildConnectedLinkMaskFrom8Native() > 1) and
        state.link.areAllConnectedPlayersReadyNative() and
        (mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 6) == 0);
    const next_stage: u16 = if (stage_ok) 2 else 1;
    const ov = mem.readU32(types.addr.map_overlay_ptr);
    mem.writeU16(ov, switchTurnOverlayStageNative(mem.readU16(ov), next_stage, 2));

    const tm = mem.readU32(types.addr.turn_mode_ptr);
    for (0..4) |i| {
        if (mem.readU8(tm +% 0x16 +% @as(u32, @intCast(i))) > 0x3C) {
            stalled_cnt += 1;
        }
    }

    const watchdog_ok = state.link.tickLinkConnectionWatchdogNative();
    const tm2 = mem.readU32(types.addr.turn_mode_ptr);
    if (watchdog_ok == 0 or mem.readU8(tm2 +% 0x1A) > 0x3C or stalled_cnt != 0) {
        mem.writeU16(tm2 +% 4, 7);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08032D41);
        return;
    }

    const local_slot: i8 = @bitCast(mem.readU8(tm2 +% 6));
    const local_status = mem.readU8(@as(u32, @bitCast(@as(i32, @bitCast(tm2)) +% 0xA +% @as(i32, local_slot))));
    if (local_status == 2) {
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08032D41);
        return;
    }

    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 2) != 0) {
        rt.r[0] = 0x68;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08032C65);
    }

    const all_ready = state.link.areAllConnectedPlayersReadyNative();
    const tm3 = mem.readU32(types.addr.turn_mode_ptr);
    const cur_slot = mem.readU8(tm3 +% 6);
    if (all_ready and cur_slot == 0 and (keys & 9) != 0) {
        mem.writeU16(types.addr.link_send_tail_idx, mem.readU16(types.addr.link_send_head_idx));
        mem.writeU16(tm3 +% 4, 6);
        mem.writeU8(tm3 +% 0x1A, 0);
        for (0..4) |i| {
            mem.writeU8(tm3 +% 0x16 +% @as(u32, @intCast(i)), 0);
        }
        mem.writeU8(types.addr.link_recv_staging_buf, 0xFF);
        enqueueLocalActionCommandPacketNative(types.addr.link_recv_staging_buf);
        rt.r[0] = 0x71;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08032D39);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08032D41);
        return;
    }

    const dq = dequeueRemoteActionCommandPacketNative(types.addr.link_recv_staging_buf);
    if (@as(i16, @truncate(dq)) != -1) {
        const tm4 = mem.readU32(types.addr.turn_mode_ptr);
        const ls: i8 = @bitCast(mem.readU8(tm4 +% 6));
        if (state.link.isLinkPlayerConnectedNative(ls) and mem.readU8(types.addr.link_recv_staging_buf) == 0xFF) {
            mem.writeU16(types.addr.link_send_tail_idx, mem.readU16(types.addr.link_send_head_idx));
            mem.writeU16(tm4 +% 4, 6);
            mem.writeU8(tm4 +% 0x1A, 0);
            for (0..4) |i| {
                mem.writeU8(tm4 +% 0x16 +% @as(u32, @intCast(i)), 0);
            }
            mem.writeU16(mem.readU32(types.addr.map_overlay_ptr) +% 2, 2);
            rt.r[0] = 0x71;
            _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08032D39);
            rt.r[0] = mem.readU8(types.addr.active_proc_idx);
            _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08032D41);
            return;
        }
    }
    sendLinkResultSummaryPacketNative();
}


/// Step Link Lobby handshake proc (`0x08032B98`).
pub fn stepLinkLobbyHandshakeProc() callconv(.c) void {
    if (!abi.enter(0x08032B98)) return;
    if (comptime hal.config.is_native) {
        stepLinkLobbyHandshakeProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            if (!abi.call(state.link.countConnectedLinkPlayers, 0x08032BA1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(state.link.buildConnectedLinkMaskFrom8, 0x08032BAD)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(switchTurnOverlayStage, 0x08032BEB)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 2;
            continue :blk 7;
        },
        6 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x16, true);
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(state.link.areAllConnectedPlayersReady, 0x08032BB9)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 8;
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(state.link.tickLinkConnectionWatchdog, 0x08032C0D)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(7);
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x2);
            continue :blk 4;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 17;
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[4] = types.addr.turn_mode_ptr;
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1A);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 17;
            continue :blk 18;
        },
        17 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            continue :blk 19;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) continue :blk 20;
            continue :blk 17;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(types.addr.active_proc_idx);
            if (!proc.clearProcSlotCall(0x08032D41)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(10);
            rt.r[0] = abi.read8(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) continue :blk 23;
            continue :blk 22;
        },
        21 => {
            abi.fetches(3);
            continue :blk 24;
        },
        22 => {
            abi.fetches(6);
            rt.r[1] = types.addr.co_power_proc_flag_31f4;
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        23 => {
            abi.fetches(9);
            rt.r[5] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 26;
            continue :blk 25;
        },
        24 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        25 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x08032C65)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(state.link.areAllConnectedPlayersReady, 0x08032C69)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 29;
            continue :blk 28;
        },
        28 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 29;
            continue :blk 30;
        },
        29 => {
            abi.fetches(6);
            rt.r[5] = types.addr.link_recv_staging_buf;
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(dequeueRemoteActionCommandPacket, 0x08032CD9)) return;
            continue :blk 31;
        },
        30 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 29;
            continue :blk 32;
        },
        31 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) continue :blk 34;
            continue :blk 33;
        },
        32 => {
            abi.fetches(16);
            rt.r[1] = types.addr.link_send_tail_idx;
            rt.r[0] = abi.read16(types.addr.link_send_head_idx);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            _ = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            _ = abi.read8(rt.r[2] +% 0x1A);
            abi.write8(rt.r[2] +% 0x1A, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = types.addr.link_recv_staging_buf;
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 35;
        },
        33 => {
            abi.fetches(9);
            rt.r[4] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state.link.isLinkPlayerConnected, 0x08032CF3)) return;
            continue :blk 36;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(sendLinkResultSummaryPacket, 0x08032D61)) return;
            continue :blk 24;
        },
        35 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x16, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 35;
            continue :blk 37;
        },
        36 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 34;
            continue :blk 38;
        },
        37 => {
            abi.fetches(8);
            _ = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(enqueueLocalActionCommandPacket, 0x08032CBD)) return;
            continue :blk 39;
        },
        38 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) continue :blk 34;
            continue :blk 40;
        },
        39 => {
            abi.fetches(3);
            continue :blk 41;
        },
        40 => {
            abi.fetches(16);
            rt.r[1] = types.addr.link_send_tail_idx;
            rt.r[0] = abi.read16(types.addr.link_send_head_idx);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            _ = abi.read8(rt.r[1] +% 0x1A);
            abi.write8(rt.r[1] +% 0x1A, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[5] = types.addr.map_overlay_ptr;
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 42;
        },
        41 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x71, 0x08032D39)) return;
            continue :blk 19;
        },
        42 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x16, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 42;
            continue :blk 43;
        },
        43 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 41;
        },
        else => unreachable,
    }
}


/// Pack local `save_flags` and `save_records[0..2]` into `link_lobby_save_buf` (`0x08032D68`).
pub fn packLocalSaveFlagsAndRecordsNative() void {
    const buf = types.addr.link_lobby_save_buf;
    for (0..3) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(buf +% off, mem.readU8(types.addr.save_flags +% off));
    }
    for (0..3) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(buf +% 3 +% off, mem.readU8(types.addr.save_flags +% 0x1A +% off));
    }
    for (0..0x17) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(buf +% 6 +% off, mem.readU8(types.addr.save_flags +% 3 +% off));
    }

    rt.r[13] -%= 0x34;
    defer rt.r[13] +%= 0x34;
    const tmp_name_buf = rt.r[13];

    for (0..3) |slot| {
        const s_u32: u32 = @intCast(slot);
        const slot_off = s_u32 << 5;
        rt.r[0] = s_u32;
        _ = shared.callAbiPreservingLr(campaign.save_flags.campaignSaveSlotReadByte15Abi, 0x08032DCF);
        mem.writeU8(buf +% slot_off +% 0x35, @truncate(rt.r[0]));

        rt.r[0] = s_u32;
        rt.r[1] = tmp_name_buf;
        _ = shared.callAbiPreservingLr(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x08032DDF);
        if (@as(u8, @truncate(rt.r[0])) == 1) {
            for (0..0x11) |i| {
                const off: u32 = @intCast(i);
                mem.writeU8(buf +% 0x24 +% slot_off +% off, mem.readU8(tmp_name_buf +% off));
            }
        } else {
            for (0..0x11) |i| {
                const off: u32 = @intCast(i);
                mem.writeU8(buf +% 0x24 +% slot_off +% off, 0);
            }
        }
        for (0..5) |i| {
            const off: u32 = @intCast(i);
            mem.writeU8(buf +% 0x36 +% slot_off +% off, mem.readU8(types.addr.save_records +% slot_off +% 0x16 +% off));
        }
        mem.writeU8(buf +% slot_off +% 0x3B, mem.readU8(types.addr.save_records +% slot_off +% 0x1B));
        mem.writeU8(buf +% slot_off +% 0x3C, mem.readU8(types.addr.save_records +% slot_off +% 0x1C));
    }
}


/// Pack local save flags and records (`0x08032D68`).
pub fn packLocalSaveFlagsAndRecords() callconv(.c) void {
    if (!abi.enter(0x08032D68)) return;
    if (comptime hal.config.is_native) {
        packLocalSaveFlagsAndRecordsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x34;
            rt.r[7] = types.addr.link_lobby_save_buf;
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[4] = types.addr.save_flags;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            _ = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        2 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x6, true);
            abi.setRegNz(&rt.r[0], 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x36);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[9] = rt.r[1];
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x3, true);
            rt.r[5] = types.addr.save_flags +% 0x1A;
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            _ = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 3;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            rt.r[5] = types.addr.save_flags +% 0x3;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            _ = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x16, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 5;
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], rt.r[6] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(campaign.save_flags.campaignSaveSlotReadByte15Abi, 0x08032DCF)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[5], rt.r[6] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x35, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[13];
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x08032DDF)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[12] = types.addr.save_records;
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[0], true);
            continue :blk 12;
        },
        11 => {
            abi.fetches(10);
            rt.r[12] = types.addr.save_records;
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[3], 0x10);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            continue :blk 13;
        },
        12 => {
            abi.fetches(10);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x10, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 12;
            continue :blk 14;
        },
        13 => {
            abi.fetches(7);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 13;
            continue :blk 15;
        },
        14 => {
            abi.fetches(3);
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            rt.r[0] = types.addr.save_records;
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x16, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[0], true);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[3], 0x4);
            continue :blk 16;
        },
        16 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 16;
            continue :blk 17;
        },
        17 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1B);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x3B, true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[2] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[6], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 7;
            continue :blk 18;
        },
        18 => {
            abi.fetches(9);
            rt.r[13] +%= 0x34;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Reset disconnected lobby player slots, pack local save flags/records, and switch overlay stage to `3` (`0x08032E78`).
pub fn resetLinkLobbyPlayersAndStage3Native() void {
    mem.writeU8(types.addr.link_player_ack_mask, 0);
    for (0..4) |i| {
        const idx: u32 = @intCast(i);
        if (!state.link.isLinkPlayerConnectedNative(@intCast(i))) {
            mem.writeU8(mem.readU32(types.addr.turn_mode_ptr) +% 0xA +% idx, 0);
        }
        mem.writeU8(types.addr.link_player_ready_counts +% idx, 0);
    }
    packLocalSaveFlagsAndRecordsNative();
    const ov = mem.readU32(types.addr.map_overlay_ptr);
    mem.writeU16(ov, switchTurnOverlayStageNative(mem.readU16(ov), 3, 2));
}


/// Reset link lobby players and switch to stage 3 (`0x08032E78`).
pub fn resetLinkLobbyPlayersAndStage3() callconv(.c) void {
    if (!abi.enter(0x08032E78)) return;
    if (comptime hal.config.is_native) {
        resetLinkLobbyPlayersAndStage3Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[1] = types.addr.link_player_ack_mask;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state.link.isLinkPlayerConnected, 0x08032E8B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], types.addr.link_player_ready_counts, true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(packLocalSaveFlagsAndRecords, 0x08032EB3)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(switchTurnOverlayStage, 0x08032EC1)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Set overlay submode `2`, broadcast `0x3B` every 16 frames, return `false` when all players acked (`0x08032EDC`).
pub fn syncLinkLobbyStage2HostAckNative() bool {
    mem.writeU16(mem.readU32(types.addr.map_overlay_ptr) +% 2, 2);
    if ((mem.readU32(types.addr.frame_gate_mask) & 0xF) == 0) {
        const pkt = types.addr.link_pkt_scratch_buf +% 4;
        mem.writeU8(pkt, 0x3B);
        mem.writeU8(pkt +% 1, mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 6));
        mem.writeU16(pkt +% 2, 0);
        _ = state.link.enqueueLinkSendPacketNative(pkt, 0x84);
    }
    const conn = mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 9);
    if (conn == mem.readU8(types.addr.link_player_ack_mask)) {
        mem.writeU16(types.addr.link_send_tail_idx, mem.readU16(types.addr.link_send_head_idx));
        mem.writeU8(types.addr.link_player_ready_mask, 0);
        return false;
    }
    return true;
}


/// Sync link lobby stage 2 host ack (`0x08032EDC`).
pub fn syncLinkLobbyStage2HostAck() callconv(.c) void {
    if (!abi.enter(0x08032EDC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(syncLinkLobbyStage2HostAckNative());
        abi.retLr();
        return;
    }
    abi.fetches(13);
    abi.pushLr();
    abi.write16(abi.read32(types.addr.map_overlay_ptr) +% 2, 2);
    const frame_lo = abi.read32(types.addr.frame_gate_mask) & 0xF;
    if (frame_lo == 0) {
        abi.fetches(13);
        const pkt = types.addr.link_pkt_scratch_buf +% 4;
        abi.write8(pkt, 0x3B);
        abi.write8(pkt +% 1, abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 6));
        abi.write16(pkt +% 2, 0);
        rt.r[0] = pkt;
        abi.setRegNz(&rt.r[1], 0x84);
        if (!abi.call(state.link.enqueueLinkSendPacket, 0x08032F09)) return;
    }
    abi.fetches(9);
    const conn = abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 9);
    const ack = abi.read8(types.addr.link_player_ack_mask);
    if (conn == ack) {
        abi.fetches(10);
        abi.write16(types.addr.link_send_tail_idx, abi.read16(types.addr.link_send_head_idx));
        abi.write8(types.addr.link_player_ready_mask, 0);
        abi.setRegNz(&rt.r[0], 0);
    } else {
        abi.fetches(4);
        abi.setRegNz(&rt.r[0], 1);
    }
    abi.fetches(4);
    legacy_clusters.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}


/// Broadcast `0x3B` and `0x3A` packets every 16 frames, returning `false` when all players ready (`0x08032F50`).
pub fn syncLinkLobbyClientAckNative() bool {
    if ((mem.readU32(types.addr.frame_gate_mask) & 0xF) == 0) {
        const slot = mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 6);
        const pkt1 = types.addr.link_pkt_scratch_buf +% 4;
        mem.writeU8(pkt1, 0x3B);
        mem.writeU8(pkt1 +% 1, slot);
        mem.writeU16(pkt1 +% 2, 0);
        _ = state.link.enqueueLinkSendPacketNative(pkt1, 0x84);

        const pkt2 = types.addr.link_pkt_scratch_buf;
        mem.writeU8(pkt2, 0x3A);
        mem.writeU8(pkt2 +% 1, mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 6));
        mem.writeU16(pkt2 +% 2, 0);
        _ = state.link.enqueueLinkSendPacketNative(pkt2, 4);
    }
    const conn = mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 9);
    if (conn == mem.readU8(types.addr.link_player_ready_mask)) {
        mem.writeU16(types.addr.link_send_tail_idx, mem.readU16(types.addr.link_send_head_idx));
        return false;
    }
    return true;
}


/// Sync link lobby client ack (`0x08032F50`).
pub fn syncLinkLobbyClientAck() callconv(.c) void {
    if (!abi.enter(0x08032F50)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(syncLinkLobbyClientAckNative());
        abi.retLr();
        return;
    }
    abi.fetches(9);
    legacy_clusters.pushRegs(&.{ 4, 5, 14 });
    const frame_lo = abi.read32(types.addr.frame_gate_mask) & 0xF;
    if (frame_lo == 0) {
        abi.fetches(13);
        const pkt1 = types.addr.link_pkt_scratch_buf +% 4;
        abi.write8(pkt1, 0x3B);
        abi.write8(pkt1 +% 1, abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 6));
        abi.write16(pkt1 +% 2, 0);
        rt.r[0] = pkt1;
        abi.setRegNz(&rt.r[1], 0x84);
        if (!abi.call(state.link.enqueueLinkSendPacket, 0x08032F75)) return;
        abi.fetches(12);
        const pkt2 = types.addr.link_pkt_scratch_buf;
        abi.write8(pkt2, 0x3A);
        abi.write8(pkt2 +% 1, abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 6));
        abi.write16(pkt2 +% 2, 0);
        rt.r[0] = pkt2;
        abi.setRegNz(&rt.r[1], 0x4);
        if (!abi.call(state.link.enqueueLinkSendPacket, 0x08032F89)) return;
    }
    abi.fetches(9);
    const conn = abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 9);
    const rdy = abi.read8(types.addr.link_player_ready_mask);
    if (conn == rdy) {
        abi.fetches(7);
        abi.write16(types.addr.link_send_tail_idx, abi.read16(types.addr.link_send_head_idx));
        abi.setRegNz(&rt.r[0], 0);
    } else {
        abi.fetches(4);
        abi.setRegNz(&rt.r[0], 1);
    }
    abi.fetches(5);
    legacy_clusters.popRegsSeq(&.{ 4, 5 });
    legacy_clusters.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}


/// Copy `link_merged_save_buf` back into `save_flags`, and copy 12x32-byte records when `turn_mode_ptr[+0] == 1` (`0x08032FC8`).
pub fn commitLinkLobbySaveFlagsAndRecordsNative() void {
    const merged = types.addr.link_merged_save_buf;
    for (0..3) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(types.addr.save_flags +% off, mem.readU8(merged +% off));
    }
    for (0..3) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(types.addr.save_flags +% 0x1A +% off, mem.readU8(merged +% 3 +% off));
    }
    for (0..0x17) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(types.addr.save_flags +% 3 +% off, mem.readU8(merged +% 6 +% off));
    }
    if (mem.readU8(mem.readU32(types.addr.turn_mode_ptr)) == 1) {
        for (0..12) |slot| {
            const slot_off: u32 = @as(u32, @intCast(slot)) << 5;
            for (0..8) |w| {
                const w_off: u32 = @as(u32, @intCast(w)) << 2;
                mem.writeU32(types.addr.save_records +% slot_off +% w_off, mem.readU32(merged +% 0x20 +% slot_off +% w_off));
            }
        }
    }
}


/// Commit merged link lobby save flags and records (`0x08032FC8`).
pub fn commitLinkLobbySaveFlagsAndRecords() callconv(.c) void {
    if (!abi.enter(0x08032FC8)) return;
    if (comptime hal.config.is_native) {
        commitLinkLobbySaveFlagsAndRecordsNative();
        abi.retLr();
        return;
    }
    abi.fetches(7 +% 3 * 9 +% 5 +% 3 * 9 +% 5 +% 23 * 9 +% 6);
    const copy_records = abi.read8(abi.read32(types.addr.turn_mode_ptr)) == 1;
    if (copy_records) {
        abi.fetches(5 +% 12 * 16);
    }
    commitLinkLobbySaveFlagsAndRecordsNative();
    abi.fetches(5);
    abi.retLr();
}


/// Set `[*(0x0828_C000)+6]=0x5678`, play SFX `0x68` on B, return `1` while `+0x212==0`, else copy send tail & return `0` (`0x080330AC`).
pub fn tickLinkLobbyReadyProcNative() u8 {
    const rb = mem.readU32(types.addr.link_ring_buf_ptr);
    _ = mem.readU16(rb +% 6);
    mem.writeU16(rb +% 6, 0x5678);
    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 2) != 0) {
        rt.r[0] = 0x68;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x080330CD);
    }
    const rb2 = mem.readU32(types.addr.link_ring_buf_ptr);
    if (mem.readU16(rb2 +% 0x212) == 0) return 1;
    mem.writeU16(types.addr.link_send_tail_idx, mem.readU16(types.addr.link_send_head_idx));
    mem.writeU16(rb2 +% 0x212, 0);
    return 0;
}


/// Tick link lobby ready proc (`0x080330AC`).
pub fn tickLinkLobbyReadyProc() callconv(.c) void {
    if (!abi.enter(0x080330AC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = tickLinkLobbyReadyProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = types.addr.link_ring_buf_ptr;
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            _ = abi.read16(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[0], 0x5678);
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.r[0] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = 0x212;
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x080330CD)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[1] = types.addr.link_send_tail_idx;
            rt.r[0] = types.addr.link_send_head_idx;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            _ = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}


/// Count active non-`0xFF` save slots per connected player `0..3` into `link_player_ready_counts`; set `co_power_proc_flag_31f4=1` if `0` (`0x08033510`).
pub fn countReadyLinkPlayersProcNative() void {
    var total_ready: i32 = 0;
    for (0..4) |p| {
        const p_i8: i8 = @intCast(p);
        if (!state.link.isLinkPlayerConnectedNative(p_i8)) continue;
        const p_u32: u32 = @intCast(p);
        var slot_ptr = types.addr.link_merged_save_buf +% (p_u32 *% 96) +% 0x35;
        const cnt_ptr = types.addr.link_player_ready_counts +% p_u32;
        for (0..3) |_| {
            if (mem.readU8(slot_ptr) != 0xFF) {
                total_ready += 1;
                mem.writeU8(cnt_ptr, mem.readU8(cnt_ptr) +% 1);
            }
            slot_ptr +%= 0x20;
        }
    }
    if (total_ready == 0) {
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
    }
}


/// Count ready link players proc (`0x08033510`).
pub fn countReadyLinkPlayersProc() callconv(.c) void {
    if (!abi.enter(0x08033510)) return;
    if (comptime hal.config.is_native) {
        countReadyLinkPlayersProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state.link.isLinkPlayerConnected, 0x0803351F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[2] = types.addr.link_merged_save_buf;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = types.addr.link_player_ready_counts;
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x35, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) continue :blk 10;
            continue :blk 9;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            _ = abi.read8(rt.r[3] +% 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 5;
            continue :blk 4;
        },
        9 => {
            abi.fetches(5);
            rt.r[1] = types.addr.co_power_proc_flag_31f4;
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Reset link turn session when `turn_mode_ptr->+4 == 7`, reset `reg_rcnt = 0x8000`, set `co_power_proc_flag_31f4 = 1` (`0x0803365C`).
pub fn resetLinkTurnSessionIfState7ProcNative() void {
    const tm_ptr = types.addr.turn_mode_ptr;
    const tm0 = mem.readU32(tm_ptr);
    if (mem.readU16(tm0 +% 4) != 7) return;
    mem.writeU8(tm0 +% 1, 0);
    const tm1 = mem.readU32(tm_ptr);
    mem.writeU16(tm1 +% 4, 0);
    mem.writeU8(tm1 +% 6, 0xFF);
    mem.writeU8(mem.readU32(tm_ptr) +% 7, 0);
    mem.writeU8(mem.readU32(tm_ptr) +% 8, 0);
    mem.writeU8(mem.readU32(tm_ptr) +% 9, 0);
    mem.writeU8(mem.readU32(tm_ptr) +% 0x1C, 0);
    mem.writeU8(mem.readU32(tm_ptr) +% 0x1D, 0);
    mem.writeU8(mem.readU32(tm_ptr) +% 0x1E, 0);
    _ = shared.callAbiPreservingLr(battle.scene_ui.battleResetAnimHeaderAbi, 0x080336A5);
    state.link.resetLinkSessionStateNative();
    state.link.initLinkSessionAfterHandshakeNative();
    mem.writeU16(types.addr.reg_rcnt, 0x8000);
    mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
}


/// Reset link turn session if state 7 (`0x0803365C`).
pub fn resetLinkTurnSessionIfState7Proc() callconv(.c) void {
    if (!abi.enter(0x0803365C)) return;
    if (comptime hal.config.is_native) {
        resetLinkTurnSessionIfState7ProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[3] = types.addr.turn_mode_ptr;
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(32);
            _ = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            _ = abi.read8(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            _ = abi.read8(rt.r[0] +% 0x7);
            abi.write8(rt.r[0] +% 0x7, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            _ = abi.read8(rt.r[0] +% 0x8);
            abi.write8(rt.r[0] +% 0x8, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            _ = abi.read8(rt.r[0] +% 0x9);
            abi.write8(rt.r[0] +% 0x9, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            _ = abi.read8(rt.r[0] +% 0x1C);
            abi.write8(rt.r[0] +% 0x1C, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            _ = abi.read8(rt.r[0] +% 0x1D);
            abi.write8(rt.r[0] +% 0x1D, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            _ = abi.read8(rt.r[0] +% 0x1E);
            abi.write8(rt.r[0] +% 0x1E, @truncate(rt.r[2]));
            if (!abi.call(battle.scene_ui.battleResetAnimHeaderAbi, 0x080336A5)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(state.link.resetLinkSessionState, 0x080336A9)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(state.link.initLinkSessionAfterHandshake, 0x080336AD)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            rt.r[1] = types.addr.reg_rcnt;
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = types.addr.co_power_proc_flag_31f4;
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Open link disconnect prompt `(10,5,12,10)`, advance stage, and clear proc if status==2 (`0x080336CC`).
pub fn openLinkDisconnectPromptProcNative() void {
    rt.r[13] -%= 8;
    defer rt.r[13] +%= 8;

    abi.write32(rt.r[13], 0xA);
    abi.write32(rt.r[13] +% 4, 0x33F);
    rt.r[0] = types.addr.bg_overlay_tilemap_buf;
    rt.r[1] = 0xA;
    rt.r[2] = 5;
    rt.r[3] = 0xC;
    _ = shared.callAbiPreservingLr(hw.fillBgTilemapRectAbi, 0x080336E5);

    const tm_ptr = types.addr.turn_mode_ptr;
    const msg_idx: i32 = ((@as(i32, mem.readI8(mem.readU32(tm_ptr) +% 7)) << 17) +% (0x80 << 10)) >> 16;
    rt.r[0] = 0xA;
    rt.r[1] = 5;
    rt.r[2] = 0xC;
    rt.r[3] = @bitCast(msg_idx);
    _ = shared.callAbiPreservingLr(state.init.stateDrawFramedWindowBoxAAbi, 0x08033701);

    rt.r[0] = 0;
    _ = shared.callAbiPreservingLr(facade.phase_ui.turnConfigFactionBlendRegsAbi, 0x08033707);

    const ov = mem.readU32(types.addr.map_overlay_ptr);
    mem.writeU16(ov, switchTurnOverlayStageNative(mem.readU16(ov), 4, 2));
    mem.writeU16(ov +% 2, 1);

    const tm = mem.readU32(tm_ptr);
    const slot: i32 = mem.readI8(tm +% 6);
    if (mem.readU8(tm +% 0xA +% @as(u32, @bitCast(slot))) == 2) {
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x0803373B);
    }
}


/// Open link disconnect prompt proc (`0x080336CC`).
pub fn openLinkDisconnectPromptProc() callconv(.c) void {
    if (!abi.enter(0x080336CC)) return;
    if (comptime hal.config.is_native) {
        openLinkDisconnectPromptProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x8;
            rt.r[0] = types.addr.bg_overlay_tilemap_buf;
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[1] = 0x33F;
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.setRegNz(&rt.r[2], 0x5);
            abi.setRegNz(&rt.r[3], 0xC);
            if (!hw.fillTileRectCall(0x080336E5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.r[5] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 7));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 10);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0x5);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!abi.call(state.init.stateDrawFramedWindowBoxAAbi, 0x08033701)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(facade.phase_ui.turnConfigFactionBlendRegsAbi, 0x08033707)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(switchTurnOverlayStage, 0x08033715)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) continue :blk 5;
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = types.addr.co_power_proc_flag_31f4;
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0803373B)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}


/// Handle link select input (B plays `0x68`; A/Start writes `+9 = u8(+4)`, plays `0x71`, clears proc) (`0x0803375C`).
pub fn handleLinkSelectInputProcNative() void {
    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 2) != 0) {
        rt.r[0] = 0x68;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08033773);
    }
    if ((keys & 9) != 0) {
        const ov = mem.readU32(types.addr.map_overlay_ptr);
        mem.writeU8(ov +% 9, @truncate(mem.readU16(ov +% 4)));
        rt.r[0] = 0x71;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0803378D);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08033795);
    }
}


/// Handle link select input proc (`0x0803375C`).
pub fn handleLinkSelectInputProc() callconv(.c) void {
    if (!abi.enter(0x0803375C)) return;
    if (comptime hal.config.is_native) {
        handleLinkSelectInputProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x08033773)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = types.addr.map_overlay_ptr;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x71, 0x0803378D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08033795)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Step Up/Down over active slots in `link_player_ready_counts`, play `0x67`, and toggle `+0xA` parity (`0x080337A8`).
pub fn stepLinkLobbySlotCursorNative() void {
    const ov_ptr = types.addr.map_overlay_ptr;
    const orig_slot: u16 = mem.readU16(mem.readU32(ov_ptr) +% 4);
    var slot: i16 = @bitCast(orig_slot);
    const max_cnt: i16 = state.link.countConnectedLinkPlayersNative();
    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 0x40) != 0) {
        while (true) {
            slot -%= 1;
            if (slot < 0) slot = max_cnt;
            if (mem.readU8(types.addr.link_player_ready_counts +% @as(u32, @bitCast(@as(i32, slot)))) != 0) break;
        }
    }
    if ((keys & 0x80) != 0) {
        while (true) {
            slot +%= 1;
            if (slot >= max_cnt) slot = 0;
            if (mem.readU8(types.addr.link_player_ready_counts +% @as(u32, @bitCast(@as(i32, slot)))) != 0) break;
        }
    }
    const ov = mem.readU32(ov_ptr);
    const prev_slot = mem.readU16(ov +% 4);
    mem.writeU16(ov +% 6, prev_slot);
    const new_slot: u16 = @bitCast(slot);
    mem.writeU16(ov +% 4, new_slot);
    if (new_slot != prev_slot) {
        rt.r[0] = 0x67;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08033833);
    }
    const ov2 = mem.readU32(ov_ptr);
    if (mem.readU16(ov2 +% 4) != mem.readU16(ov2 +% 6)) {
        mem.writeU16(ov2 +% 0xA, (mem.readU16(ov2 +% 0xA) +% 1) & 1);
    }
}


/// Step link lobby slot cursor (`0x080337A8`).
pub fn stepLinkLobbySlotCursor() callconv(.c) void {
    if (!abi.enter(0x080337A8)) return;
    if (comptime hal.config.is_native) {
        stepLinkLobbySlotCursorNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read16(rt.r[0] +% 0x4);
            if (!abi.call(state.link.countConnectedLinkPlayers, 0x080337B5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.r[0] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(11);
            rt.r[0] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[6] = types.addr.map_overlay_ptr;
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 5;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 8));
            rt.r[2] = types.addr.link_player_ready_counts;
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 24));
            rt.r[5] = types.addr.link_player_ready_counts;
            continue :blk 7;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.write16(rt.r[0] +% 0x6, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (rt.CPU_Z) continue :blk 9;
            continue :blk 8;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            rt.r[4] = 0xFFFF0000;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 11;
            continue :blk 10;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 13;
            continue :blk 12;
        },
        8 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08033833)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[4] = abi.read16(rt.r[2] +% 0x4);
            rt.r[0] = abi.read16(rt.r[2] +% 0x6);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 15;
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 2;
        },
        12 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 5;
        },
        14 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[2] +% 0xA);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Zero `map_overlay_ptr->+0xA` and select lowest active connected slot `3..0` into `+4`/`+6` (`0x08033878`).
pub fn initLinkLobbySlotSelectionProcNative() void {
    const ov_ptr = types.addr.map_overlay_ptr;
    mem.writeU16(mem.readU32(ov_ptr) +% 0xA, 0);
    var s: i32 = 3;
    while (s >= 0) : (s -= 1) {
        if (!state.link.isLinkPlayerConnectedNative(@intCast(s))) continue;
        if (mem.readU8(types.addr.link_player_ready_counts +% @as(u32, @intCast(s))) == 0) continue;
        const ov = mem.readU32(ov_ptr);
        mem.writeU16(ov +% 6, @intCast(s));
        mem.writeU16(ov +% 4, @intCast(s));
    }
}


/// Init link lobby slot selection proc (`0x08033878`).
pub fn initLinkLobbySlotSelectionProc() callconv(.c) void {
    if (!abi.enter(0x08033878)) return;
    if (comptime hal.config.is_native) {
        initLinkLobbySlotSelectionProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = types.addr.map_overlay_ptr;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state.link.isLinkPlayerConnected, 0x0803388D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = types.addr.link_player_ready_counts;
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 1;
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write16(rt.r[0] +% 0x6, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[4]));
            continue :blk 4;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Update `map_overlay_ptr->+0` to stage `6` (if `+9 == turn_mode+6`) or `7` (`0x08033A28`).
pub fn updateLinkConfirmStateProcNative() void {
    const ov_ptr = types.addr.map_overlay_ptr;
    const ov = mem.readU32(ov_ptr);
    const ov_slot: u32 = mem.readU8(ov +% 9);
    const tm_slot: u32 = @bitCast(@as(i32, mem.readI8(mem.readU32(types.addr.turn_mode_ptr) +% 6)));
    const next_stage: u16 = if (ov_slot == tm_slot) 6 else 7;
    const ret = switchTurnOverlayStageNative(mem.readU16(ov), next_stage, 2);
    mem.writeU16(mem.readU32(ov_ptr), ret);
}


/// Update link confirm state proc (`0x08033A28`).
pub fn updateLinkConfirmStateProc() callconv(.c) void {
    if (!abi.enter(0x08033A28)) return;
    if (comptime hal.config.is_native) {
        updateLinkConfirmStateProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[2] +% 0x9);
            rt.r[0] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x6);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(switchTurnOverlayStage, 0x08033A57)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// 3-stage link-transfer / multiboot handoff proc (`+0x1E == 0/1/2`) (`0x08034184`).
pub fn stepLinkTransferResultProcNative(proc_ptr: u32) void {
    const sio = types.addr.multiboot_sio_state;
    const tm_ptr = types.addr.turn_mode_ptr;
    const ov_ptr = types.addr.map_overlay_ptr;

    if (mem.readI16(proc_ptr +% 0x1E) == 0) {
        for (1..4) |slot| {
            const tm = mem.readU32(tm_ptr);
            const s_u32: u32 = @intCast(slot);
            const s_sh: u5 = @intCast(slot);
            const bit1d = (@as(i32, mem.readI8(sio +% 0x1D)) >> s_sh) & 1;
            if (bit1d == 0) {
                mem.writeU8(tm +% 0xA +% s_u32, 0);
            } else if (((@as(i32, mem.readI8(sio +% 0x1E)) >> s_sh) & 1) == 0) {
                mem.writeU8(tm +% 0xA +% s_u32, 1);
            } else {
                mem.writeU8(tm +% 0xA +% s_u32, 3);
            }
        }
        const tm = mem.readU32(tm_ptr);
        const mask1e = mem.readU8(sio +% 0x1E);
        mem.writeU8(tm +% 9, mask1e);
        if ((mask1e & 0xE) == 0) {
            const ov = mem.readU32(ov_ptr);
            const next_st = switchTurnOverlayStageNative(mem.readU16(ov), 0, 0);
            mem.writeU16(mem.readU32(ov_ptr), next_st);
        } else {
            const s18 = mem.readU8(sio +% 0x18);
            const target: u16 = if (s18 == 0) 2 else if (s18 == 0xD1) 0xE else 0;
            const ov = mem.readU32(ov_ptr);
            const next_st = switchTurnOverlayStageNative(mem.readU16(ov), target, 0);
            mem.writeU16(mem.readU32(ov_ptr), next_st);
            if (mem.readU8(sio +% 0x18) > 0xDF) {
                const ov2 = mem.readU32(ov_ptr);
                const next_st2 = switchTurnOverlayStageNative(mem.readU16(ov2), 0xE, 0);
                mem.writeU16(mem.readU32(ov_ptr), next_st2);
            }
        }
        if (mem.readI16(proc_ptr +% 0x1E) == 0) {
            const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
            if ((keys & 2) != 0) {
                _ = shared.callAbiPreservingLr(sound.triggerSongStopAbi, 0x08034285);
                mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
                rt.r[0] = mem.readU8(types.addr.active_proc_idx);
                _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08034293);
            }
        }
    }

    if (mem.readI16(proc_ptr +% 0x1E) == 1) {
        rt.r[13] -%= 4;
        defer rt.r[13] +%= 4;
        abi.write32(rt.r[13], 1);
        rt.r[0] = sio;
        rt.r[1] = mem.readU32(types.addr.multiboot_send_start_ptr) +% 0xC0;
        rt.r[2] = mem.readU32(types.addr.multiboot_send_end_ptr) -% 0xC0;
        rt.r[3] = 4;
        _ = shared.callAbiPreservingLr(link.linkSioIndirectDispatchAbi, 0x080342B3);
        mem.writeU16(proc_ptr +% 0x1E, 2);
    }

    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 9) != 0 and mem.readI16(proc_ptr +% 0x1E) == 0 and mem.readU8(sio +% 0x18) == 0 and mem.readU8(sio +% 0x1E) != 0) {
        rt.r[13] -%= 8;
        defer rt.r[13] +%= 8;
        const bg2 = types.addr.bg2_reach_tilemap_buf;
        abi.write32(rt.r[13], 2);
        abi.write32(rt.r[13] +% 4, 0xBA << 1);
        rt.r[0] = bg2;
        rt.r[1] = 3;
        rt.r[2] = 0x11;
        rt.r[3] = 0x1A;
        _ = shared.callAbiPreservingLr(hw.fillBgTilemapRectAbi, 0x080342F7);
        _ = shared.callAbiPreservingLr(sprite_anim.winOverlayProcsKillAllAbi, 0x080342FB);

        abi.write32(rt.r[13], 0xC0 << 6);
        abi.write32(rt.r[13] +% 4, 0x98 << 1);
        rt.r[0] = 3;
        rt.r[1] = 0x11;
        rt.r[2] = bg2;
        rt.r[3] = mem.readU32(types.addr.turn_banner_proc_table +% 0x38);
        _ = shared.callAbiPreservingLr(sprite_anim.winOverlayPrimarySpawnAbi, 0x08034315);
        mem.writeU16(proc_ptr +% 0x1E, 1);
    }

    if (mem.readU16(proc_ptr +% 0x1E) != 1) {
        rt.r[0] = sio;
        _ = shared.callAbiPreservingLr(link.linkMultiBootTransferRunAbi, 0x08034329);
    }
    rt.r[0] = sio;
    _ = shared.callAbiPreservingLr(link.linkSioStateClearAbi, 0x0803432F);
    if (rt.r[0] != 0) {
        mem.writeU16(types.addr.reg_ime, 0);
        mem.writeU16(types.addr.reg_if, 0xFFFF);
        mem.writeU16(types.addr.reg_dispcnt, 0x80);
        rt.r[13] -%= 4;
        defer rt.r[13] +%= 4;
        const zero_tmp = rt.r[13];
        mem.writeU32(zero_tmp, 0);
        const dma3 = types.addr.reg_dma3_sad;
        mem.writeU32(dma3, zero_tmp);
        mem.writeU32(dma3 +% 4, 0x0200_0000);
        mem.writeU32(dma3 +% 8, 0x8501_0000);
        _ = mem.readU32(dma3 +% 8);
        mem.writeU32(zero_tmp, 0);
        mem.writeU32(dma3, zero_tmp);
        mem.writeU32(dma3 +% 4, 0x0600_0000);
        mem.writeU32(dma3 +% 8, 0x8500_6000);
        _ = mem.readU32(dma3 +% 8);
        const payload_start = types.addr.multiboot_payload_start;
        mem.writeU32(dma3, payload_start);
        mem.writeU32(dma3 +% 4, 0x0200_0000);
        var diff: i32 = @bitCast(types.addr.multiboot_payload_end -% payload_start);
        if (diff < 0) diff +%= 3;
        const words: u32 = @bitCast(diff >> 2);
        mem.writeU32(dma3 +% 8, words | 0x8400_0000);
        _ = mem.readU32(dma3 +% 8);
        rt.r[0] = types.addr.multiboot_loader_stub_rom;
        rt.r[1] = types.addr.multiboot_loader_ewram_dst;
        _ = shared.callAbiPreservingLr(hw.dispatchDmaCallbackAbi, 0x08034397);
        rt.r[4] = types.addr.multiboot_loader_ewram_dst;
        _ = shared.callAbiPreservingLr(math.callViaR4, 0x0803439B);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x080343A3);
    }
}


/// Step link transfer result proc (`0x08034184`).
pub fn stepLinkTransferResultProc() callconv(.c) void {
    if (!abi.enter(0x08034184)) return;
    if (comptime hal.config.is_native) {
        stepLinkTransferResultProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{7});
            rt.r[13] -%= 0xC;
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[7] = types.addr.multiboot_sio_state;
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[12] = rt.r[2];
            rt.r[6] = types.addr.map_overlay_ptr;
            abi.setRegNz(&rt.r[5], 0x1);
            rt.r[4] = rt.r[12];
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[7] +% 0x1D);
            abi.setRegNz(&rt.r[2], rt.armAsr(rt.r[2], rt.r[3] & 0xFF));
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[5]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[3] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (!rt.CPU_Z) continue :blk 8;
            continue :blk 7;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 9;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[7] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[3] & 0xFF));
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        7 => {
            abi.fetches(13);
            rt.r[0] = types.addr.multiboot_sio_state;
            rt.r[1] = abi.read32(types.addr.multiboot_send_start_ptr);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC0, true);
            rt.r[2] = abi.read32(types.addr.multiboot_send_end_ptr);
            rt.cpuSub(&rt.r[2], rt.r[2], 0xC0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!abi.call(link.linkSioIndirectDispatchAbi, 0x080342B3)) return;
            continue :blk 12;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 14;
            continue :blk 13;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 3;
            continue :blk 15;
        },
        10 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            continue :blk 9;
        },
        11 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 9;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 8;
        },
        13 => {
            abi.fetches(7);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 14;
            continue :blk 16;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) continue :blk 18;
            continue :blk 17;
        },
        15 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = types.addr.multiboot_sio_state;
            rt.r[0] = abi.read8(rt.r[3] +% 0x1E);
            _ = abi.read8(rt.r[1] +% 0x9);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[1] = abi.read8(rt.r[3] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 20;
            continue :blk 19;
        },
        16 => {
            abi.fetches(6);
            rt.r[1] = types.addr.multiboot_sio_state;
            rt.r[0] = abi.read8(rt.r[1] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 14;
            continue :blk 21;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = types.addr.multiboot_sio_state;
            if (!abi.call(link.linkMultiBootTransferRunAbi, 0x08034329)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            rt.r[0] = types.addr.multiboot_sio_state;
            if (!abi.call(link.linkSioStateClearAbi, 0x0803432F)) return;
            continue :blk 22;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[3] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 24;
            continue :blk 23;
        },
        20 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(switchTurnOverlayStage, 0x08034265)) return;
            continue :blk 25;
        },
        21 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 14;
            continue :blk 26;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 28;
            continue :blk 27;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xD1, true);
            if (rt.CPU_Z) continue :blk 30;
            continue :blk 29;
        },
        24 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x2);
            continue :blk 31;
        },
        25 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            continue :blk 32;
        },
        26 => {
            abi.fetches(14);
            rt.r[4] = types.addr.bg2_reach_tilemap_buf;
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[2], 0x11);
            abi.setRegNz(&rt.r[3], 0x1A);
            if (!hw.fillTileRectCall(0x080342F7)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(40);
            rt.r[1] = types.addr.reg_ime;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x6, true);
            rt.r[2] = 0xFFFF;
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            rt.r[3] = types.addr.reg_dma3_sad;
            rt.r[0] = rt.r[13] +% 0x8;
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 18);
            abi.write32(rt.r[3] +% 0x4, rt.r[2]);
            rt.r[0] = 0x85010000;
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            _ = abi.read32(rt.r[3] +% 0x8);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            rt.r[1] = rt.r[13] +% 0x8;
            abi.write32(rt.r[3] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            rt.r[0] = 0x85006000;
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            _ = abi.read32(rt.r[3] +% 0x8);
            rt.r[1] = types.addr.multiboot_payload_start;
            abi.write32(rt.r[3] +% 0x0, rt.r[1]);
            abi.write32(rt.r[3] +% 0x4, rt.r[2]);
            rt.r[0] = types.addr.multiboot_payload_end;
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 35;
            continue :blk 34;
        },
        28 => {
            abi.fetches(8);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{3});
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        29 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 31;
        },
        30 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xE);
            continue :blk 31;
        },
        31 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(switchTurnOverlayStage, 0x08034231)) return;
            continue :blk 36;
        },
        32 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 37;
        },
        33 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x080342FB)) return;
            continue :blk 38;
        },
        34 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 35;
        },
        35 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[1], 0x84);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            _ = abi.read32(rt.r[3] +% 0x8);
            rt.r[0] = types.addr.multiboot_loader_stub_rom;
            rt.r[4] = types.addr.multiboot_loader_ewram_dst;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!dma.copyVramCheckedCall(0x08034397)) return;
            continue :blk 39;
        },
        36 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = types.addr.multiboot_sio_state;
            rt.r[0] = abi.read8(rt.r[0] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0xDF, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 37;
            continue :blk 40;
        },
        37 => {
            abi.fetches(7);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 41;
        },
        38 => {
            abi.fetches(15);
            rt.r[0] = types.addr.turn_banner_proc_table;
            rt.r[3] = abi.read32(rt.r[0] +% 0x38);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x98);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x11);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.winOverlayPrimarySpawnAbi, 0x08034315)) return;
            continue :blk 42;
        },
        39 => {
            abi.fetches(4);
            if (!legacy_clusters.callViaR4Call(0x0803439B)) return;
            continue :blk 43;
        },
        40 => {
            abi.fetches(9);
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xE);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(switchTurnOverlayStage, 0x0803424B)) return;
            continue :blk 44;
        },
        41 => {
            abi.fetches(9);
            rt.r[0] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 45;
        },
        42 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[2] = rt.r[8];
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 14;
        },
        43 => {
            abi.fetches(6);
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080343A3)) return;
            continue :blk 28;
        },
        44 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            continue :blk 32;
        },
        45 => {
            abi.fetches(4);
            if (!abi.call(sound.triggerSongStopAbi, 0x08034285)) return;
            continue :blk 46;
        },
        46 => {
            abi.fetches(9);
            rt.r[1] = types.addr.co_power_proc_flag_31f4;
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08034293)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}
