//! Lifted Advance Wars entity/unit overlay, palette & badge helpers (`0x08019970..0x08021DF8`).

const std = @import("std");
const state = @import("../state.zig");
const rt = @import("runtime");
const clusters = @import("../clusters.zig");
const abi = @import("../abi.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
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
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const turn = @import("../turn.zig");

const facade = @import("../unit.zig");
const shared = @import("shared.zig");


/// Advance turn weather, save cursor, set `turn_phase = 1`, and reset active units (`0x08026750`).
pub fn advanceTurnWeatherAndResetUnits() callconv(.c) void {
    if (!abi.enter(0x08026750)) return;
        facade.records.advanceTurnWeatherAndResetUnitsNative();
        abi.retLr();
}


/// Destroy `unit_idx`, notify defeat tracking, increment army lost-unit count (cap 99), and recursively destroy cargo (`0x0802430C`).
pub fn destroyUnitAndCargoNative(unit_idx: u8) void {
    const unit_list = mem.unitListBase();
    const uptr = mem.unitRecordAddr(unit_list, unit_idx);
    battle.combat_flow.updateUnitDestroyDefeatFlagNative(uptr);

    const army_slot: u32 = (@as(u32, unit_idx) >> 6) +% 1;
    const utype = mem.readU8(uptr);
    const lost_addr = mem.entitySlotAddr(mem.entityTableBase(), army_slot) +% types.UnitEntity.units_lost_base_off +% utype;
    const next_lost = mem.readU8(lost_addr) +% 1;
    mem.writeU8(lost_addr, if (next_lost > 99) 99 else next_lost);

    const cargo_a = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "cargo_a"));
    if (cargo_a != 0) {
        facade.records.noopUnitHookNative();
        destroyUnitAndCargoNative(cargo_a);
    }
    const cargo_b = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "cargo_b"));
    if (cargo_b != 0) {
        facade.records.noopUnitHookNative();
        destroyUnitAndCargoNative(cargo_b);
    }
    mem.writeU8(uptr, 0);
}


/// Destroy unit `u8(r0)` and any carried cargo (`0x0802430C`).
pub fn destroyUnitAndCargo() callconv(.c) void {
    if (!abi.enter(0x0802430C)) return;
        destroyUnitAndCargoNative(@truncate(rt.r[0]));
        abi.retLr();
}


/// Compute CO-adjusted deploy cost, check army gold, spawn `unit_type` at `(x, y)`, spend funds, and return cost or `0` (`0x080243DC`).
pub fn purchaseAndSpawnUnitAtTileNative(x: i16, y: i16, unit_type: i16) u32 {
    const utype_u8: u8 = @truncate(@as(u32, @bitCast(@as(i32, unit_type))));
    const base_cost: i32 = @intCast(mem.readU16(types.UnitStats.entryAddr(utype_u8) +% types.UnitStats.repair_cost_1hp_off));
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const mod_cost: i32 = mem.readI16(co.unitModifierPtrNative(active_army, utype_u8));
    const co_off = co.armyCoTableOffsetNative(active_army);
    const deploy_pct: i32 = @intCast(mem.readU8(types.addr.co_data_table +% co_off.co_off +% co_off.active_off +% types.CoPower.deploy_cost_scale_pct_off));
    const total_cost: u32 = @bitCast(math.divSigned32((base_cost +% mod_cost) *% deploy_pct, 100) *% 10);

    const entity_addr = mem.entitySlotAddr(mem.entityTableBase(), active_army);
    if (mem.readU32(entity_addr +% @offsetOf(types.UnitEntity, "gold")) < total_cost) return 0;
    if (facade.records.spawnUnitAndRefreshMapNative(x, y, unit_type) == 0) return 0;
    facade.records.spendArmyFundsNative(mem.readU16(types.addr.active_cursor_state), total_cost);
    return total_cost;
}


/// Purchase and spawn unit `i16(r2)` at `(i16(r0), i16(r1))`, returning cost or `0` in `r0` (`0x080243DC`).
pub fn purchaseAndSpawnUnitAtTile() callconv(.c) void {
    if (!abi.enter(0x080243DC)) return;
        rt.r[0] = purchaseAndSpawnUnitAtTileNative(
            @truncate(@as(i32, @bitCast(rt.r[0]))),
            @truncate(@as(i32, @bitCast(rt.r[1]))),
            @truncate(@as(i32, @bitCast(rt.r[2]))),
        );
        abi.retLr();
}


/// Reorder unit list slices from `backup_unit_list_buf` according to `(a0, a1, a2, a3)` unless already `(1, 2, 3, 4)` (`0x080246E4`).
pub fn reorderUnitsByArmyOrderNative(a0: u8, a1: u8, a2: u8, a3: u8) void {
    if (a0 == 1 and a1 == 2 and a2 == 3 and a3 == 4) return;
    rt.r[0] = 0xC00;
    _ = shared.callAbiPreservingLr(proc.winFrameTileApplyAbi, 0x08024711);
    const tmp_buf = rt.r[0];

    var i: u32 = 0;
    while (i < 256) : (i += 1) {
        const off = i *% @as(u32, types.unit_record_stride);
        mem.writeU32(tmp_buf +% off, mem.readU32(types.addr.backup_unit_list_buf +% off));
        mem.writeU32(tmp_buf +% off +% 4, mem.readU32(types.addr.backup_unit_list_buf +% off +% 4));
        mem.writeU32(tmp_buf +% off +% 8, mem.readU32(types.addr.backup_unit_list_buf +% off +% 8));
    }

    facade.records.copyArmyUnitSliceNative(tmp_buf, a0);
    facade.records.copyArmyUnitSliceNative(tmp_buf +% 0x300, a1);
    facade.records.copyArmyUnitSliceNative(tmp_buf +% 0x600, a2);
    facade.records.copyArmyUnitSliceNative(tmp_buf +% 0x900, a3);

    rt.r[0] = tmp_buf;
    _ = shared.callAbiPreservingLr(proc.winFrameAttrApplyAbi, 0x08024761);
}


/// Reorder unit slices by `(a0, a1, a2, a3)` in `r0..r3` (`0x080246E4`).
pub fn reorderUnitsByArmyOrder() callconv(.c) void {
    if (!abi.enter(0x080246E4)) return;
        reorderUnitsByArmyOrderNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]), @truncate(rt.r[3]));
        abi.retLr();
}


/// Fill empty army controller slots (`1..num_armies`) with AI controller `2` and unique random allowed CO IDs (`0x080247DC`).
pub fn fillEmptyArmySlotsWithRandomAiCosNative() void {
    const ui_base = types.addr.battle_ui_state;
    const num_armies = map.cursor_fog.getTileInfoCategoryByteNative(mem.readU8(ui_base +% types.BattleUiState.map_id_off));
    if (num_armies < 1) return;

    var slot: u8 = 1;
    while (slot <= num_armies) : (slot +%= 1) {
        if (mem.readU8(ui_base +% types.BattleUiState.controllers_base_off +% slot) == 0) {
            mem.writeU8(ui_base +% types.BattleUiState.controllers_base_off +% slot, 2);
            var chosen: u8 = 0;
            while (true) {
                chosen = facade.records.pickRandomAllowedCoIdNative();
                var conflict = false;
                var k: u8 = 1;
                while (k <= num_armies) : (k +%= 1) {
                    if (k == slot) continue;
                    if (mem.readU8(ui_base +% types.BattleUiState.controllers_base_off +% k) != 0 and
                        mem.readU8(ui_base +% types.BattleUiState.co_ids_base_off +% k) == chosen)
                    {
                        conflict = true;
                        break;
                    }
                }
                if (!conflict) break;
            }
            mem.writeU8(ui_base +% types.BattleUiState.co_ids_base_off +% slot, chosen);
        }
    }
}


/// Fill empty army slots with AI controller and random non-duplicate COs (`0x080247DC`).
pub fn fillEmptyArmySlotsWithRandomAiCos() callconv(.c) void {
    if (!abi.enter(0x080247DC)) return;
        fillEmptyArmySlotsWithRandomAiCosNative();
        abi.retLr();
}


/// Award capture/turn score bonus (`10` if HQ, else `5`) via `noopArmyScoreHookNative` (`0x08024BB0`).
pub fn awardUnitCaptureOrTurnBonusNative(army_slot: u8, is_hq: u8) void {
    _ = army_slot;
    _ = is_hq;
    facade.records.noopArmyScoreHookNative();
}


/// Award capture bonus (`0x08024BB0`).
pub fn awardUnitCaptureOrTurnBonus() callconv(.c) void {
    if (!abi.enter(0x08024BB0)) return;
    if (comptime hal.config.is_native) {
        awardUnitCaptureOrTurnBonusNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], rt.r[0] << 24);
    abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
    abi.setRegNz(&rt.r[1], rt.r[1] << 24);
    rt.cpuSub(null, rt.r[1], 0x0, true);
    if (!rt.CPU_Z) {
        abi.fetches(5);
        abi.setRegNz(&rt.r[1], 0xA);
        if (!abi.call(facade.records.noopArmyScoreHook, 0x08024BCB)) return;
    } else {
        abi.fetches(5);
        abi.setRegNz(&rt.r[1], 0x5);
        if (!abi.call(facade.records.noopArmyScoreHook, 0x08024BC3)) return;
        abi.fetches(3);
    }
    abi.fetches(4);
    abi.popReturn();
}


/// Award par-days speed score bonus (`500 * 1.2^(par - day)` or `500 - 150*(day - par)`) via `noopArmyScoreHookNative` (`0x08024BD0`).
pub fn awardArmyParDaysBonusNative(army_slot: u8, map_id: i8) void {
    _ = army_slot;
    const info_entry = types.addr.tile_info_table +% @as(u32, @bitCast(@as(i32, map_id) *% @as(i32, types.tile_info_stride)));
    const par_days = mem.readU16(info_entry +% types.tile_info_par_days_off);
    const day = mem.readU16(types.addr.day_counter);

    var score: i32 = 500;
    if (day < par_days) {
        const diff: i32 = @as(i32, par_days) - @as(i32, day);
        var i: i16 = 0;
        while (i < diff) : (i += 1) {
            const d: f64 = @floatFromInt(@as(u32, @bitCast(score)));
            const factor: f64 = @bitCast(@as(u64, 0x3FF3_3333_3333_3333));
            const next_u32: u32 = @intFromFloat(d * factor);
            if (next_u32 > 9999) {
                score = 9999;
                break;
            }
            score = @bitCast(next_u32);
        }
    } else if (day > par_days) {
        const diff: i32 = @as(i32, day) - @as(i32, par_days);
        var i: i16 = 0;
        while (i < diff) {
            score -= 150;
            i += 1;
            if (i < diff and score <= 149) {
                score = 0;
                break;
            }
        }
    }
    facade.records.noopArmyScoreHookNative();
}


/// Award par-days bonus (`0x08024BD0`).
pub fn awardArmyParDaysBonus() callconv(.c) void {
    if (!abi.enter(0x08024BD0)) return;
        awardArmyParDaysBonusNative(@truncate(rt.r[0]), @truncate(@as(i32, @bitCast(rt.r[1]))));
        abi.retLr();
}


/// Advance active unit property capture progress, spawning capture animation if visible and completing capture at 20 (`0x08026178`).
pub fn commitActiveUnitCaptureActionNative() void {
    const active_ptr0 = mem.readU32(types.addr.active_unit_ptr);
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const co_off = co.armyCoTableOffsetNative(active_army);
    const cap_shift = mem.readI8(types.addr.co_data_table +% co_off.co_off +% co_off.active_off +% types.CoPower.capture_speed_shift_off);
    const inc = facade.records.computeCaptureIncrement(mem.readU8(active_ptr0 +% @offsetOf(types.UnitRecord, "hp_flags")) & 0x7F, cap_shift);

    facade.records.clearUnitMovedFlagsNative();
    facade.records.commitUnitMoveOriginNative();

    const ui_base = types.addr.battle_ui_state;
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    const ws = mem.cameraStateAddr();
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty))) +% tx;

    var check_vis = true;
    if (mem.readU8(ui_base +% types.BattleUiState.mode_flag_09_off) != 1) {
        if ((mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F) != 8) {
            check_vis = false;
        }
    }

    if (check_vis) {
        var should_spawn = mem.readU8(ui_base +% types.BattleUiState.fog_enabled_off) == 0;
        if (!should_spawn) {
            const cur_slot = mem.readU16(types.addr.active_cursor_state);
            const ea = mem.entitySlotAddr(mem.entityTableBase(), cur_slot);
            if ((mem.readU8(ea +% types.UnitEntity.flags_1c_off) & 2) != 0) {
                should_spawn = true;
            } else {
                const ws_vis = mem.cameraStateAddr();
                const cell_vis = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws_vis, ty))) +% tx;
                if (mem.readU8(types.MapWorkspace.tileAddrU8(ws_vis, types.MapWorkspace.fog_visibility_layer_off +% types.MapWorkspace.fog_layer_stride, cell_vis)) != 0) {
                    should_spawn = true;
                }
            }
        }
        if (should_spawn) {
            const ap = mem.readU32(types.addr.active_unit_ptr);
            const prev_pts: u16 = mem.readU8(ap +% @offsetOf(types.UnitRecord, "state_flags")) >> 3;
            const unit_off = ap -% mem.unitListBase();
            const owner_army: u16 = @truncate(types.UnitRecord.armySlotFromUnitOffset(unit_off) & 0xFF);
            battle.combat_flow.spawnPropertyCaptureAnimProcNative(
                mem.readU16(types.addr.unit_move_target),
                mem.readU16(types.addr.unit_move_target +% 2),
                prev_pts,
                prev_pts +% inc,
                owner_army,
            );
        }
    }

    const ap2 = mem.readU32(types.addr.active_unit_ptr);
    const old_state = mem.readU8(ap2 +% @offsetOf(types.UnitRecord, "state_flags"));
    var new_pts: u8 = inc +% (old_state >> 3);
    if (new_pts >= 20) new_pts = 20;
    mem.writeU8(ap2 +% @offsetOf(types.UnitRecord, "state_flags"), (old_state & 0x07) | (new_pts << 3));

    const ap3 = mem.readU32(types.addr.active_unit_ptr);
    if ((mem.readU8(ap3 +% @offsetOf(types.UnitRecord, "state_flags")) >> 3) >= 20) {
        const army_slot: u8 = @truncate(types.UnitRecord.armySlotFromUnitOffset(ap3 -% mem.unitListBase()));
        const ws2 = mem.cameraStateAddr();
        const tx2 = mem.readU16(types.addr.unit_move_target);
        const ty2 = mem.readU16(types.addr.unit_move_target +% 2);
        const cell2 = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws2, ty2))) +% tx2;
        const prop_owner = mem.readU8(types.MapWorkspace.tileAddrU8(ws2, types.MapWorkspace.fog_overlay_layer_off, cell2)) >> 5;
        awardUnitCaptureOrTurnBonusNative(army_slot, prop_owner);

        const ap4 = mem.readU32(types.addr.active_unit_ptr);
        mem.writeU8(ap4 +% @offsetOf(types.UnitRecord, "state_flags"), mem.readU8(ap4 +% @offsetOf(types.UnitRecord, "state_flags")) & 0x07);
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.unit_move_target)));
        rt.r[1] = @bitCast(@as(i32, mem.readI16(types.addr.unit_move_target +% 2)));
        _ = shared.callAbiPreservingLr(map.overlay.mapUpdatePropertyOwnershipAbi, 0x08026341);
    }
    turn.cycle.enterBattlePhase0xDNative();
}


/// Commit active unit property capture action (`0x08026178`).
pub fn commitActiveUnitCaptureAction() callconv(.c) void {
    if (!abi.enter(0x08026178)) return;
        commitActiveUnitCaptureActionNative();
        abi.retLr();
}


/// Return `true` if cursor tile is reachable (`ai_reach >= 0`) and either fog-hidden or occupied by an allied unit (`0x08029654`).
pub fn canSelectFreeTargetTileNative() bool {
    const ws = mem.cameraStateAddr();
    const tx = mem.readU16(types.addr.cursor_tile_x);
    const ty = mem.readU16(types.addr.cursor_tile_x +% 2);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty))) +% tx;
    if (mem.readI8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_reach_layer_off, cell)) < 0) return false;
    if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_visibility_layer_off, cell)) == 0) return true;
    const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
    if (occ == 0) return false;
    return facade.records.isUnitAlliedWithActiveArmyNative(occ);
}


/// Return `1` in `r0` if cursor tile is valid for free target selection (`0x08029654`).
pub fn canSelectFreeTargetTile() callconv(.c) void {
    if (!abi.enter(0x08029654)) return;
        rt.r[0] = @intFromBool(canSelectFreeTargetTileNative());
        abi.retLr();
}


/// Play foot unit unload SFX (`0x50`) when `unit_type` is Infantry (`1`) or Mech (`2`) (`0x08029B08`).
pub fn playFootUnitUnloadSfxNative(unit_type: u8) void {
    if (unit_type == 1 or unit_type == 2) {
        rt.r[0] = 0x50;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08029B1D);
    }
}


/// Play foot unit unload SFX (`0x50`) for `u8(r0)` (`0x08029B08`).
pub fn playFootUnitUnloadSfx() callconv(.c) void {
    if (!abi.enter(0x08029B08)) return;
        playFootUnitUnloadSfxNative(@truncate(rt.r[0]));
        abi.retLr();
}


/// Set active proc slot `state38 = 1` (`0x0802A314`).
pub fn markActiveProcStateDoneNative() void {
    const active_idx: i16 = mem.readI16(types.addr.active_proc_idx);
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, active_idx) *% @as(i32, types.proc_slot_stride)));
    mem.writeU16(slot_addr +% @offsetOf(types.ProcSlot, "state38"), 1);
}


/// Set active proc slot `state38 = 1` (`0x0802A314`).
pub fn markActiveProcStateDone() callconv(.c) void {
    if (!abi.enter(0x0802A314)) return;
    if (comptime hal.config.is_native) {
        markActiveProcStateDoneNative();
        abi.retLr();
        return;
    }
    abi.fetches(13);
    rt.r[2] = abi.read32(0x0802A32C);
    rt.r[0] = abi.read32(0x0802A330);
    abi.setRegNz(&rt.r[3], 0x0);
    rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
    abi.setRegNz(&rt.r[0], rt.r[1] << 1);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    abi.setRegNz(&rt.r[0], rt.r[0] << 5);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
    abi.setRegNz(&rt.r[1], 0x1);
    abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]);
}


/// Return `true` if tile `(x, y)` holds a unit belonging to the active army with supplier capability (`0x0802A688`).
pub fn hasActiveArmySupplierAtTileNative(x: i16, y: i16) bool {
    const ws = mem.cameraStateAddr();
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @bitCast(@as(i32, y))))) +% @as(u32, @bitCast(@as(i32, x)));
    const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
    const unit_list = mem.unitListBase();
    const uptr = mem.unitRecordAddr(unit_list, occ);
    const unit_base = types.UnitRecord.unitIndexFromOffset(uptr -% unit_list) & 0xC0;
    if (mem.readU16(types.addr.active_army_unit_base) != unit_base) return false;
    return facade.records.hasUnitCapabilityNative(uptr);
}


/// Return `1` in `r0` if `(i16(r0), i16(r1))` has an active-army supplier unit (`0x0802A688`).
pub fn hasActiveArmySupplierAtTile() callconv(.c) void {
    if (!abi.enter(0x0802A688)) return;
        rt.r[0] = @intFromBool(hasActiveArmySupplierAtTileNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
        ));
        abi.retLr();
}


/// Return `true` if `unit_ptr` is supply-eligible and adjacent to an active-army supplier unit (`0x0802A6FC`).
pub fn hasAdjacentActiveArmySupplierNative(unit_ptr: u32) bool {
    const unit_type = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "unit_type"));
    if (mem.readU8(types.addr.supply_eligible_table +% unit_type) == 0) return false;
    const tx = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
    const ty = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
    if (tx != 0 and hasActiveArmySupplierAtTileNative(@as(i16, tx) - 1, @as(i16, ty))) return true;
    if (ty != 0 and hasActiveArmySupplierAtTileNative(@as(i16, tx), @as(i16, ty) - 1)) return true;
    const ws = mem.cameraStateAddr();
    const width: i32 = @intCast(mem.readU16(ws +% types.CameraState.width_off));
    if (@as(i32, tx) < width - 1 and hasActiveArmySupplierAtTileNative(@as(i16, tx) + 1, @as(i16, ty))) return true;
    const height: i32 = @intCast(mem.readU16(ws +% types.CameraState.height_off));
    if (@as(i32, ty) < height - 1 and hasActiveArmySupplierAtTileNative(@as(i16, tx), @as(i16, ty) + 1)) return true;
    return false;
}


/// Return `1` in `r0` if `unit_ptr` (`r0`) has an adjacent active-army supplier (`0x0802A6FC`).
pub fn hasAdjacentActiveArmySupplier() callconv(.c) void {
    if (!abi.enter(0x0802A6FC)) return;
        rt.r[0] = @intFromBool(hasAdjacentActiveArmySupplierNative(rt.r[0]));
        abi.retLr();
}


/// Call `fn_ptr(unit_ptr)` and, if visible in fog layer 1 with non-zero delta, spawn supply tick popup and return `true` (`0x0802A834`).
pub fn applyResupplyFnAndNotifyNative(unit_ptr: u32, fn_ptr: u32) bool {
    const target_fn = dispatch.recompLookupFn(fn_ptr) orelse
        @panic("unit: indirect resupply fn missing from dispatch.bx_table");
    const ws = mem.cameraStateAddr();
    const tx = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
    const ty = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty))) +% tx;

    if (mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell) == 0) {
        rt.r[0] = unit_ptr;
        _ = shared.callAbiPreservingLr(target_fn, 0x0802A89B);
        return false;
    }

    rt.r[0] = unit_ptr;
    _ = shared.callAbiPreservingLr(target_fn, 0x0802A865);
    const delta = rt.r[0];
    if (delta == 0) return false;

    ui.hud.spawnFundsDeltaTickProcNative(tx, ty, delta, 0);
    return true;
}


/// Invoke `fn_ptr` (`r1`) on `unit_ptr` (`r0`) and spawn UI notify if visible and non-zero (`0x0802A834`).
pub fn applyResupplyFnAndNotify() callconv(.c) void {
    if (!abi.enter(0x0802A834)) return;
        rt.r[0] = @intFromBool(applyResupplyFnAndNotifyNative(rt.r[0], rt.r[1]));
        abi.retLr();
}


/// Destroy `unit_ptr` immediately if carried, or pan camera and spawn destroy animation proc (`0x0802AA3C`).
pub fn destroyUnitWithAnimNative(unit_ptr: u32) void {
    if (mem.readU8(unit_ptr) == 0) return;
    if ((mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "status")) & types.UnitRecord.status_carried_mask) != 0) {
        const unit_idx = types.UnitRecord.unitIndexFromOffset(unit_ptr -% mem.unitListBase());
        destroyUnitAndCargoNative(@truncate(unit_idx));
        map.cursor_fog.refreshMapFogAndDisplayNative();
        return;
    }
    ui.hud.focusCursorAndPanCameraNative(
        mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x")),
        mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y")),
    );
    rt.r[0] = types.addr.unit_destroy_anim_proc_def;
    rt.r[1] = 0;
    _ = shared.callAbiPreservingLr(proc.procSpawnRootAbi, 0x0802AA89);
    const slot_idx: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot_idx) *% @as(i32, types.proc_slot_stride)));
    mem.writeU32(slot_addr +% types.ProcSlot.data_18_off, unit_ptr);
}


/// Destroy `unit_ptr` (`r0`) with camera pan & animation (`0x0802AA3C`).
pub fn destroyUnitWithAnim() callconv(.c) void {
    if (!abi.enter(0x0802AA3C)) return;
        destroyUnitWithAnimNative(rt.r[0]);
        abi.retLr();
}


/// Step defeated-army unit destruction proc (`0x0828AA34`), destroying one unit at a time (`0x08028664`).
pub fn stepDefeatedArmyUnitDestroyProcNative(proc_ptr: u32) void {
    if (mem.readU16(proc_ptr +% types.ProcSlot.param_20_off) == 1) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08028677);
    }
    rt.r[0] = types.addr.unit_destroy_anim_proc_def;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x0802867D);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    var idx: i16 = mem.readI16(proc_ptr +% types.ProcSlot.param_22_off);
    while (idx <= 0x32) {
        const army_slot = mem.readI16(proc_ptr +% 0x1E);
        const base_idx: i32 = @as(i16, @bitCast(mem.readU16(types.addr.army_unit_base_idx_table +% @as(u32, @bitCast(@as(i32, army_slot))) *% 2)));
        const uptr = mem.unitListBase() +% @as(u32, @bitCast((base_idx +% @as(i32, idx)) *% @as(i32, types.unit_record_stride)));
        idx +%= 1;
        mem.writeU16(proc_ptr +% types.ProcSlot.param_22_off, @bitCast(idx));
        if (mem.readU8(uptr) != 0) {
            destroyUnitWithAnimNative(uptr);
            return;
        }
    }
    rt.r[0] = mem.readU8(types.addr.active_proc_idx);
    _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x080286E5);
}


/// Step defeated army unit destruction proc for `proc_ptr` (`r0`) (`0x08028664`).
pub fn stepDefeatedArmyUnitDestroyProc() callconv(.c) void {
    if (!abi.enter(0x08028664)) return;
        stepDefeatedArmyUnitDestroyProcNative(rt.r[0]);
        abi.retLr();
}


/// Commit cargo unload action, refreshing fog/ambush or finalizing transport wait (`0x08029B20`).
pub fn commitUnloadActionProcNative() void {
    if (mem.readI16(types.addr.battle_lock_b) != 0) return;
    const proc_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    rt.r[0] = @bitCast(proc_idx);
    _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x08029B37);

    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(proc_idx *% @as(i32, types.proc_slot_stride)));
    if (mem.readI16(slot_addr +% types.ProcSlot.param_24_off) == 0) {
        facade.records.unloadCargoSlotNative(mem.readI16(slot_addr +% types.ProcSlot.param_22_off));
    }

    mem.writeU8(types.addr.action_menu_done_flag, 1);
    _ = shared.callAbiPreservingLr(turn.phase_ui.turnDecrementRefLockAbi, 0x08029B5F);

    const cur_proc_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const cur_slot_addr = types.addr.proc_table +% @as(u32, @bitCast(cur_proc_idx *% @as(i32, types.proc_slot_stride)));
    if (mem.readI16(cur_slot_addr +% types.ProcSlot.param_24_off) == 0) {
        map.cursor_fog.refreshMapFogAndDisplayNative();
        if (menuCanUnloadCargoSlot0Native() == 0) {
            mem.writeU16(types.addr.cursor_tile_x, mem.readU16(types.addr.unit_move_target));
            mem.writeU16(types.addr.cursor_tile_x +% 2, mem.readU16(types.addr.unit_move_target +% 2));
            _ = shared.callAbiPreservingLr(battle.preview.openUnitActionMenu, 0x08029B91);
            mem.writeU16(types.addr.battle_substate, 5);
            return;
        }
    }

    mem.writeU16(types.addr.battle_substate, 0);
    facade.records.commitActiveUnitWaitActionNative();
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = mem.readU8(types.addr.selected_unit_idx);
        rt.r[1] = mem.readU8(types.addr.action_selected_dir_pair);
        rt.r[2] = mem.readU8(types.addr.action_selected_dir_pair +% 1);
        _ = shared.callAbiPreservingLr(facade.overlay.unitActionCommand7DispatchAbi, 0x08029BD7);
    }
}


/// Commit cargo unload action proc (`0x08029B20`).
pub fn commitUnloadActionProc() callconv(.c) void {
    if (!abi.enter(0x08029B20)) return;
        commitUnloadActionProcNative();
        abi.retLr();
}


/// Populate `unload_dir_idx` bitmask of adjacent suppliable targets around `unit_move_target` (`0x0802A084`).
pub fn initApcSupplyTargetsNative(proc_ptr: u32) void {
    mem.writeU16(types.addr.unload_dir_idx, 0);
    const target_x: i32 = @as(i16, @bitCast(mem.readU16(types.addr.unit_move_target)));
    const target_y: i32 = @as(i16, @bitCast(mem.readU16(types.addr.unit_move_target +% 2)));
    var dir: u32 = 0;
    while (dir <= 3) : (dir += 1) {
        const entry_addr = types.addr.apc_supply_targets_proc_def +% dir *% 6;
        const mask = mem.readU16(entry_addr);
        const dx: i32 = mem.readI16(entry_addr +% 2);
        const dy: i32 = mem.readI16(entry_addr +% 4);
        if (facade.records.canSupplyUnitAtTileNative(@truncate(target_x +% dx), @truncate(target_y +% dy))) {
            mem.writeU16(types.addr.unload_dir_idx, mem.readU16(types.addr.unload_dir_idx) | mask);
        }
    }
    mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, 0);
}


/// Initialize APC manual supply target direction bitmask for `proc_ptr` (`r0`) (`0x0802A084`).
pub fn initApcSupplyTargets() callconv(.c) void {
    if (!abi.enter(0x0802A084)) return;
        initApcSupplyTargetsNative(rt.r[0]);
        abi.retLr();
}


/// Step APC manual resupply proc across 4 adjacent directions, spawning supply popups then committing wait (`0x0802A140`).
pub fn stepApcManualSupplyProcNative(proc_ptr: u32) void {
    rt.r[0] = types.addr.funds_delta_tick_proc_def;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x0802A153);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    while (true) {
        const dir: i16 = mem.readI16(proc_ptr +% types.ProcSlot.timer_1e_off);
        if (dir > 3) break;
        const entry_addr = types.addr.apc_supply_targets_proc_def +% @as(u32, @bitCast(@as(i32, dir) *% 6));
        const mask = mem.readU16(entry_addr);
        if ((mask & mem.readU16(types.addr.unload_dir_idx)) != 0) {
            const ws = mem.cameraStateAddr();
            const base_x: i32 = @intCast(mem.readU16(types.addr.unit_move_target));
            const base_y: i32 = @intCast(mem.readU16(types.addr.unit_move_target +% 2));
            const dx: i32 = mem.readI16(entry_addr +% 2);
            const dy: i32 = mem.readI16(entry_addr +% 4);
            const tx: u32 = @bitCast(base_x +% dx);
            const ty: u32 = @bitCast(base_y +% dy);
            const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty))) +% tx;
            const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell));
            const target_uptr = mem.unitRecordAddr(mem.unitListBase(), occ);
            const ux = mem.readU8(target_uptr +% @offsetOf(types.UnitRecord, "tile_x"));
            const uy = mem.readU8(target_uptr +% @offsetOf(types.UnitRecord, "tile_y"));
            const ucell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, uy))) +% ux;
            const vis = mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% ucell);
            const in_viewport = vis != 0 and ui.hud.isTileInViewportNative(ux, uy);
            if (!in_viewport) {
                _ = facade.records.resupplyUnitAmmoNative(target_uptr, 0);
                _ = facade.records.resupplyUnitFuelNative(target_uptr, 0);
            } else {
                const resupplied = facade.records.resupplyUnitAmmoNative(target_uptr, 0) +% facade.records.resupplyUnitFuelNative(target_uptr, 0);
                if (resupplied != 0) {
                    ui.hud.spawnFundsDeltaTickProcNative(@truncate(tx), @truncate(ty), resupplied, 0);
                    mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, @as(u16, @bitCast(dir)) +% 1);
                    return;
                }
            }
        }
        mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, @as(u16, @bitCast(dir)) +% 1);
    }

    const param20 = mem.readI16(proc_ptr +% types.ProcSlot.param_20_off);
    if (param20 == 0) {
        mem.writeU16(types.addr.cursor_tile_x, mem.readU16(types.addr.unit_move_target));
        mem.writeU16(types.addr.cursor_tile_x +% 2, mem.readU16(types.addr.unit_move_target +% 2));
    }
    rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
    _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x0802A18B);
    facade.records.commitActiveUnitWaitActionNative();
    if (param20 == 0 and mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = 5;
        rt.r[1] = mem.readU8(types.addr.selected_unit_idx);
        rt.r[2] = 0;
        rt.r[3] = 0;
        _ = shared.callAbiPreservingLr(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802A1AF);
    }
    mem.writeU8(types.addr.action_menu_done_flag, 1);
    _ = shared.callAbiPreservingLr(turn.phase_ui.turnDecrementRefLockAbi, 0x0802A1B9);
}


/// Step APC manual resupply proc for `proc_ptr` (`r0`) (`0x0802A140`).
pub fn stepApcManualSupplyProc() callconv(.c) void {
    if (!abi.enter(0x0802A140)) return;
        stepApcManualSupplyProcNative(rt.r[0]);
        abi.retLr();
}


/// Step turn-start property repair and resupply proc over active army units (`0x0802A334`).
pub fn stepTurnStartPropertyRepairProcNative() void {
    rt.r[0] = types.addr.funds_delta_tick_proc_def;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x0802A347);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    const active_idx = mem.readI16(types.addr.active_proc_idx);
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, active_idx) *% @as(i32, types.proc_slot_stride)));
    var idx: u16 = mem.readU16(slot_addr +% @offsetOf(types.ProcSlot, "state38"));

    while (idx <= 0x32) : (idx +%= 1) {
        const u_idx = mem.readU16(types.addr.active_army_unit_base) +% idx;
        const uptr = mem.unitRecordAddr(mem.unitListBase(), u_idx);
        const utype = mem.readU8(uptr);
        if (utype == 0) continue;
        if ((mem.readU8(uptr +% @offsetOf(types.UnitRecord, "status")) & 0x9) != 0) continue;

        const ws = mem.cameraStateAddr();
        const tx = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_x"));
        const ty = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_y"));
        const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty))) +% tx;
        const fog_val = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
        if ((fog_val & 0xE0) != mem.readU16(types.addr.active_army_owner_mask)) continue;
        const terrain_id = fog_val & 0x1F;
        if (mem.readU8(types.UnitStats.entryAddr(utype) +% types.UnitStats.repair_terrain_mask_off +% terrain_id) == 0) continue;

        const active_army = mem.readU16(types.addr.active_cursor_state);
        const ent = mem.entitySlotAddr(mem.entityTableBase(), active_army);
        const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
        const co_off = types.CoPower.coOffset(mem.readU8(ent +% types.UnitEntity.co_id_off), co_enabled);
        const power_active_off = @as(u32, mem.readU8(ent +% types.UnitEntity.active_flag_off)) *% types.CoPower.power_active_stride;
        const mod_ptr = mem.readU32(types.addr.co_data_table +% types.CoPower.unit_mod_table_off +% co_off +% power_active_off +% @as(u32, utype) *% 4);
        const unit_heal_mod: i32 = mem.readI8(mod_ptr +% 0x4);
        const co_heal_bonus: i32 = mem.readU8(types.addr.co_data_table +% co_off +% power_active_off +% types.CoPower.heal_bonus_off);
        const heal_amount: u16 = @truncate(@as(u32, @bitCast(unit_heal_mod + co_heal_bonus + 2)));
        const pay_flag: u8 = @truncate(1 -% mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.neutral_hq_flag_off));

        if (mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell) == 0) {
            _ = facade.records.resupplyUnitAmmoNative(uptr, 0);
            _ = facade.records.resupplyUnitFuelNative(uptr, 0);
            _ = facade.records.repairUnitHpNative(uptr, heal_amount, pay_flag);
            continue;
        }

        const prev_gold = mem.readU32(ent +% @offsetOf(types.UnitEntity, "gold"));
        const supply_cost = facade.records.resupplyUnitAmmoNative(uptr, 0) +% facade.records.resupplyUnitFuelNative(uptr, 0);
        const repair_cost = facade.records.repairUnitHpNative(uptr, heal_amount, pay_flag);
        if (supply_cost == 0 and repair_cost == 0) continue;

        var apply_to_army: u8 = 0;
        var delta: u32 = supply_cost;
        if (repair_cost != 0) {
            apply_to_army = 1;
            mem.writeU32(ent +% @offsetOf(types.UnitEntity, "gold"), prev_gold);
            delta = repair_cost;
        }
        ui.hud.spawnFundsDeltaTickProcNative(tx, ty, delta, apply_to_army);

        const cur_idx = mem.readI16(types.addr.active_proc_idx);
        const cur_slot = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, cur_idx) *% @as(i32, types.proc_slot_stride)));
        mem.writeU16(cur_slot +% @offsetOf(types.ProcSlot, "state38"), idx +% 1);
        return;
    }

    if (idx == 0x33) {
        markActiveProcStateDoneNative();
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x0802A673);
    }
}


/// Step turn-start property repair proc (`0x0802A334`).
pub fn stepTurnStartPropertyRepairProc() callconv(.c) void {
    if (!abi.enter(0x0802A334)) return;
        stepTurnStartPropertyRepairProcNative();
        abi.retLr();
}


/// Step turn-start APC cargo/adjacent resupply proc over active army units (`0x0802A8A4`).
pub fn stepTurnStartApcResupplyProcNative() void {
    rt.r[0] = types.addr.funds_delta_tick_proc_def;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x0802A8AD);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    const active_idx = mem.readI16(types.addr.active_proc_idx);
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, active_idx) *% @as(i32, types.proc_slot_stride)));
    var idx: u16 = mem.readU16(slot_addr +% @offsetOf(types.ProcSlot, "state38"));

    while (idx <= 0x32) : (idx +%= 1) {
        const u_idx = mem.readU16(types.addr.active_army_unit_base) +% idx;
        const uptr = mem.unitRecordAddr(mem.unitListBase(), u_idx);
        const utype = mem.readU8(uptr);
        if (utype == 0 or (mem.readU8(uptr +% @offsetOf(types.UnitRecord, "status")) & 0x9) != 0) continue;

        if (utype == 0x16 and applyResupplyFnAndNotifyNative(uptr, 0x0802A7A5)) {
            const cur_idx = mem.readI16(types.addr.active_proc_idx);
            const cur_slot = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, cur_idx) *% @as(i32, types.proc_slot_stride)));
            mem.writeU16(cur_slot +% @offsetOf(types.ProcSlot, "state38"), idx +% 1);
            return;
        }
        if (hasAdjacentActiveArmySupplierNative(uptr) and applyResupplyFnAndNotifyNative(uptr, 0x0802A785)) {
            const cur_idx = mem.readI16(types.addr.active_proc_idx);
            const cur_slot = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, cur_idx) *% @as(i32, types.proc_slot_stride)));
            mem.writeU16(cur_slot +% @offsetOf(types.ProcSlot, "state38"), idx +% 1);
            return;
        }
    }

    if (idx == 0x33) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x0802A973);
    }
}


/// Step turn-start APC resupply proc (`0x0802A8A4`).
pub fn stepTurnStartApcResupplyProc() callconv(.c) void {
    if (!abi.enter(0x0802A8A4)) return;
        stepTurnStartApcResupplyProcNative();
        abi.retLr();
}


/// Save `unit_move_origin` (`0x0300_41DC`) 4-byte coordinates into `saved_unit_move_origin` (`0x0802D6F4`).
pub fn saveUnitMoveOriginNative() void {
    const src = types.addr.unit_move_origin;
    const dst = types.addr.saved_unit_move_origin;
    mem.writeU16(dst, mem.readU16(src));
    mem.writeU16(dst +% 2, mem.readU16(src +% 2));
}


/// Save `unit_move_origin` into `saved_unit_move_origin` (`0x0802D6F4`).
pub fn saveUnitMoveOrigin() callconv(.c) void {
    if (!abi.enter(0x0802D6F4)) return;
    if (comptime hal.config.is_native) {
        saveUnitMoveOriginNative();
        abi.retLr();
        return;
    }
    abi.fetches(9);
    rt.r[2] = abi.read32(0x0802D704);
    rt.r[1] = abi.read32(0x0802D708);
    rt.r[0] = abi.read16(rt.r[1] +% 0x0);
    abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
    rt.r[0] = abi.read16(rt.r[1] +% 0x2);
    abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]);
}


/// Restore `unit_move_origin` (`0x0300_41DC`) 4-byte coordinates from `saved_unit_move_origin` (`0x0802D70C`).
pub fn restoreUnitMoveOriginNative() void {
    const src = types.addr.saved_unit_move_origin;
    const dst = types.addr.unit_move_origin;
    mem.writeU16(dst, mem.readU16(src));
    mem.writeU16(dst +% 2, mem.readU16(src +% 2));
}


/// Restore `unit_move_origin` from `saved_unit_move_origin` (`0x0802D70C`).
pub fn restoreUnitMoveOrigin() callconv(.c) void {
    if (!abi.enter(0x0802D70C)) return;
    if (comptime hal.config.is_native) {
        restoreUnitMoveOriginNative();
        abi.retLr();
        return;
    }
    abi.fetches(9);
    rt.r[2] = abi.read32(0x0802D71C);
    rt.r[1] = abi.read32(0x0802D720);
    rt.r[0] = abi.read16(rt.r[1] +% 0x0);
    abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
    rt.r[0] = abi.read16(rt.r[1] +% 0x2);
    abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]);
}


/// Return `0` if active army has at least one unit in slots `1..50`, else `2` (`0x0802D9D4`).
pub fn menuHasActiveArmyUnitsNative() u8 {
    const unit_list = mem.unitListBase();
    const base: u32 = mem.readU16(types.addr.active_army_unit_base);
    var idx: u32 = 1;
    while (idx <= types.army_unit_slot_count) : (idx += 1) {
        if (mem.readU8(mem.unitRecordAddr(unit_list, base +% idx)) != 0) return 0;
    }
    return 2;
}


/// Menu predicate: active army has units (`0x0802D9D4`).
pub fn menuHasActiveArmyUnits() callconv(.c) void {
    if (!abi.enter(0x0802D9D4)) return;
        rt.r[0] = menuHasActiveArmyUnitsNative();
        abi.retLr();
}


/// Return `0` if active unit can join with unit at `unit_move_target`, else `1` (`0x0802DA6C`).
pub fn menuCanJoinAtTargetTileNative() u8 {
    const target_id = shared.unitIdAtMoveTarget();
    if (target_id == 0) return 1;
    const target_unit = mem.unitRecordAddr(mem.unitListBase(), target_id);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    return if (facade.records.canJoinUnitsNative(active_unit, target_unit)) 0 else 1;
}


/// Menu predicate: Join action at target tile (`0x0802DA6C`).
pub fn menuCanJoinAtTargetTile() callconv(.c) void {
    if (!abi.enter(0x0802DA6C)) return;
        rt.r[0] = menuCanJoinAtTargetTileNative();
        abi.retLr();
}


/// Return `0` if active unit can capture at `unit_move_target` (and is not joining or loading), else `1` (`0x0802DACC`).
pub fn menuCanCaptureAtTargetTileNative() u8 {
    if (menuCanJoinAtTargetTileNative() == 0) return 1;
    if (menuCanLoadAtTargetTileNative() == 0) return 1;
    map.terrain.fillReachabilityGridNative(0xFF);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, ty) << 2));
    mem.writeU8(row_ptr +% tx, 0);
    return if (facade.records.collectCaptureTargetsInRangeNative() != 0) 0 else 1;
}


/// Menu predicate: Capture action at target tile (`0x0802DACC`).
pub fn menuCanCaptureAtTargetTile() callconv(.c) void {
    if (!abi.enter(0x0802DACC)) return;
        rt.r[0] = menuCanCaptureAtTargetTileNative();
        abi.retLr();
}


/// Return `0` when `co_enabled != 0`, capture is available, and active army `co_id == 4` (Sami), else `1` (`0x0802DB18`).
pub fn menuCanCaptureSamiNative() u8 {
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) == 0) return 1;
    if (menuCanCaptureAtTargetTileNative() != 0) return 1;
    const army_slot = mem.readU16(types.addr.active_cursor_state);
    const co_id = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), army_slot) +% types.UnitEntity.co_id_off);
    return if (co_id == 4) 0 else 1;
}


/// Menu predicate: Sami Capture action (`0x0802DB18`).
pub fn menuCanCaptureSami() callconv(.c) void {
    if (!abi.enter(0x0802DB18)) return;
        rt.r[0] = menuCanCaptureSamiNative();
        abi.retLr();
}


/// Return `0` when capture is available and (`co_enabled == 0` or `co_id != 4`), else `1` (`0x0802DB58`).
pub fn menuCanCaptureNonSamiNative() u8 {
    if (menuCanCaptureAtTargetTileNative() != 0) return 1;
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) == 0) return 0;
    const army_slot = mem.readU16(types.addr.active_cursor_state);
    const co_id = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), army_slot) +% types.UnitEntity.co_id_off);
    return if (co_id == 4) 1 else 0;
}


/// Menu predicate: Non-Sami Capture action (`0x0802DB58`).
pub fn menuCanCaptureNonSami() callconv(.c) void {
    if (!abi.enter(0x0802DB58)) return;
        rt.r[0] = menuCanCaptureNonSamiNative();
        abi.retLr();
}


/// Return `0` if active unit can attack from `unit_move_target` (enabled Fire), else `1` (`0x0802DB98`).
pub fn menuCanDirectAttackFromTargetTileNative() u8 {
    const dir_sum: u32 = @as(u32, mem.readU8(types.addr.action_selected_dir_pair +% 1)) +%
        @as(u32, mem.readU8(types.addr.action_selected_dir_pair));
    if (dir_sum != 0) return 1;
    if (shared.unitIdAtMoveTarget() != 0) return 1;

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const min_range = mem.readU8(types.UnitStats.entryAddr(mem.readU8(active_unit)) +% types.UnitStats.min_range_off);
    if (mem.readU32(types.addr.unit_move_target) != mem.readU32(types.addr.unit_move_origin)) {
        if (min_range != 1) return 1;
    }
    if (min_range == 0) return 1;

    map.terrain.fillReachabilityGridNative(0xFF);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    pathfinding.markUnitAttackRangeRingNative(tx, ty, active_unit);
    return if (facade.records.collectAttackTargetsInRangeNative() == 0) 1 else 0;
}


/// Menu predicate: Fire action from target tile (`0x0802DB98`).
pub fn menuCanDirectAttackFromTargetTile() callconv(.c) void {
    if (!abi.enter(0x0802DB98)) return;
        rt.r[0] = menuCanDirectAttackFromTargetTileNative();
        abi.retLr();
}


/// Return `2` (greyed) for unmoved indirect unit (`min_range > 1`) on empty tile with no targets, else `1` (`0x0802DC3C`).
pub fn menuCanIndirectAttackFromOriginNative() u8 {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const min_range = mem.readU8(types.UnitStats.entryAddr(mem.readU8(active_unit)) +% types.UnitStats.min_range_off);
    if (min_range == 1) return 1;
    if (shared.unitIdAtMoveTarget() != 0) return 1;
    if (mem.readU32(types.addr.unit_move_target) != mem.readU32(types.addr.unit_move_origin)) return 1;
    if (min_range == 0) return 1;

    map.terrain.fillReachabilityGridNative(0xFF);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    pathfinding.markUnitAttackRangeRingNative(tx, ty, active_unit);
    return if (facade.records.collectAttackTargetsInRangeNative() == 0) 2 else 1;
}


/// Menu predicate: disabled indirect Fire from origin (`0x0802DC3C`).
pub fn menuCanIndirectAttackFromOrigin() callconv(.c) void {
    if (!abi.enter(0x0802DC3C)) return;
        rt.r[0] = menuCanIndirectAttackFromOriginNative();
        abi.retLr();
}


/// Return `0` for unmoved unit (`min_range != 1`) on empty tile when fog-hidden targets exist in range, else `1` (`0x0802DCC0`).
pub fn menuCanIndirectAttackFogTargetNative() u8 {
    if (shared.unitIdAtMoveTarget() != 0) return 1;
    if (mem.readU32(types.addr.unit_move_target) != mem.readU32(types.addr.unit_move_origin)) return 1;

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const min_range = mem.readU8(types.UnitStats.entryAddr(mem.readU8(active_unit)) +% types.UnitStats.min_range_off);
    if (min_range == 1) return 1;

    map.terrain.fillReachabilityGridNative(0xFF);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    pathfinding.markUnitAttackRangeRingNative(tx, ty, active_unit);
    return if (facade.records.collectFogHiddenTargetsInRangeNative() == 0) 1 else 0;
}


/// Menu predicate: indirect Fire on fog-hidden target (`0x0802DCC0`).
pub fn menuCanIndirectAttackFogTarget() callconv(.c) void {
    if (!abi.enter(0x0802DCC0)) return;
        rt.r[0] = menuCanIndirectAttackFogTargetNative();
        abi.retLr();
}


/// Return `0` if active unit can load into transport at `unit_move_target`, else `1` (`0x0802DD5C`).
pub fn menuCanLoadAtTargetTileNative() u8 {
    const tx = mem.readI16(types.addr.unit_move_target);
    const ty = mem.readI16(types.addr.unit_move_target +% 2);
    return if (map.terrain.canActiveUnitLoadAtTileNative(tx, ty) == 1) 0 else 1;
}


/// Menu predicate: Load action at target tile (`0x0802DD5C`).
pub fn menuCanLoadAtTargetTile() callconv(.c) void {
    if (!abi.enter(0x0802DD5C)) return;
        rt.r[0] = menuCanLoadAtTargetTileNative();
        abi.retLr();
}


/// Return `0` if active transport can unload cargo slot 0 at `unit_move_target`, else `1` (`0x0802DD84`).
pub fn menuCanUnloadCargoSlot0Native() u8 {
    if (menuCanLoadAtTargetTileNative() == 0) return 1;
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const tx = mem.readI16(types.addr.unit_move_target);
    const ty = mem.readI16(types.addr.unit_move_target +% 2);
    return if (map.terrain.canTransportUnloadSlot0Native(active_unit, tx, ty) == 1) 0 else 1;
}


/// Menu predicate: Unload cargo slot 0 (`0x0802DD84`).
pub fn menuCanUnloadCargoSlot0() callconv(.c) void {
    if (!abi.enter(0x0802DD84)) return;
        rt.r[0] = menuCanUnloadCargoSlot0Native();
        abi.retLr();
}


/// Return `0` if active transport can unload cargo slot 1 at `unit_move_target`, else `1` (`0x0802DDC0`).
pub fn menuCanUnloadCargoSlot1Native() u8 {
    if (menuCanLoadAtTargetTileNative() == 0) return 1;
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const tx = mem.readI16(types.addr.unit_move_target);
    const ty = mem.readI16(types.addr.unit_move_target +% 2);
    return if (map.terrain.canTransportUnloadSlot1Native(active_unit, tx, ty) == 1) 0 else 1;
}


/// Menu predicate: Unload cargo slot 1 (`0x0802DDC0`).
pub fn menuCanUnloadCargoSlot1() callconv(.c) void {
    if (!abi.enter(0x0802DDC0)) return;
        rt.r[0] = menuCanUnloadCargoSlot1Native();
        abi.retLr();
}


/// Return `0` if active unit can supply adjacent allies from `unit_move_target`, else `1` (`0x0802DDFC`).
pub fn menuCanSupplyFromTargetTileNative() u8 {
    if (menuCanJoinAtTargetTileNative() == 0) return 1;
    if (menuCanLoadAtTargetTileNative() == 0) return 1;
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    if (!facade.records.hasUnitCapabilityNative(active_unit)) return 1;

    map.terrain.fillReachabilityGridNative(0xFF);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    pathfinding.markOrthogonalNeighborsReachableNative(tx, ty);
    return if (facade.records.collectSupplyTargetsInRangeNative() != 0) 0 else 1;
}


/// Menu predicate: Supply action at target tile (`0x0802DDFC`).
pub fn menuCanSupplyFromTargetTile() callconv(.c) void {
    if (!abi.enter(0x0802DDFC)) return;
        rt.r[0] = menuCanSupplyFromTargetTileNative();
        abi.retLr();
}


/// Return `0` if active unit is a surfaced Submarine (`unit_type == 0x18`, not submerged, not joining/loading), else `1` (`0x0802DE4C`).
pub fn menuCanSubmergeSubmarineNative() u8 {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    if (mem.readU8(active_unit) != 0x18) return 1;
    if ((mem.readU8(active_unit +% @offsetOf(types.UnitRecord, "status")) & types.UnitRecord.status_submerged_mask) != 0) return 1;
    if (menuCanJoinAtTargetTileNative() == 0) return 1;
    if (menuCanLoadAtTargetTileNative() == 0) return 1;
    return 0;
}


/// Menu predicate: Submerge (Dive) action (`0x0802DE4C`).
pub fn menuCanSubmergeSubmarine() callconv(.c) void {
    if (!abi.enter(0x0802DE4C)) return;
        rt.r[0] = menuCanSubmergeSubmarineNative();
        abi.retLr();
}


/// Return `0` if active unit has submerged bit `0x20` set and is not joining or loading, else `1` (`0x0802DE88`).
pub fn menuCanSurfaceSubmarineNative() u8 {
    if (menuCanJoinAtTargetTileNative() == 0) return 1;
    if (menuCanLoadAtTargetTileNative() == 0) return 1;
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    return if ((mem.readU8(active_unit +% @offsetOf(types.UnitRecord, "status")) & types.UnitRecord.status_submerged_mask) != 0) 0 else 1;
}


/// Menu predicate: Surface (Rise) action (`0x0802DE88`).
pub fn menuCanSurfaceSubmarine() callconv(.c) void {
    if (!abi.enter(0x0802DE88)) return;
        rt.r[0] = menuCanSurfaceSubmarineNative();
        abi.retLr();
}


test "entity table stride matches unit palette offset math" {
    try std.testing.expectEqual(@as(u32, 0x68), facade.records.entity_stride);
    try std.testing.expectEqual(@as(u32, 5000), facade.records.clampArmyFunds(2000, 3000));
    try std.testing.expectEqual(types.max_army_funds, facade.records.clampArmyFunds(999_000, 999));
    try std.testing.expectEqual(types.max_army_funds, facade.records.clampArmyFunds(999_500, 1000));
    try std.testing.expectEqual(@as(usize, 256), types.unit_record_count);
    try std.testing.expectEqual(@as(u32, 0x0300_3570), types.addr.unit_active_count);
    try std.testing.expectEqual(@as(u32, 0x0300_4348), types.addr.army_alive_table);
}


test "unit native-signature helpers have typed non-register Zig signatures" {
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(facade.records.addArmyFundsNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 0), @typeInfo(@TypeOf(facade.records.clearAllUnitSlotsNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 0), @typeInfo(@TypeOf(facade.records.countAliveArmiesNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.countAliveArmiesNative)).@"fn".return_type.? == u8);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.hasUnitCapabilityNative)).@"fn".return_type.? == bool);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.createAndRegisterUnitNative)).@"fn".return_type.? == u32);
    try std.testing.expectEqual(@as(usize, 3), @typeInfo(@TypeOf(facade.records.createAndRegisterUnitNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(facade.records.canArmyTransportUnitNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.canArmyTransportUnitNative)).@"fn".return_type.? == bool);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(facade.records.canUnitLoadUnitNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.canUnitLoadUnitNative)).@"fn".return_type.? == bool);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(facade.records.canSupplyUnitAtTileNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.canSupplyUnitAtTileNative)).@"fn".return_type.? == bool);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(facade.records.canJoinUnitsNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.canJoinUnitsNative)).@"fn".return_type.? == bool);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(facade.records.canTransportCarryTypeNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.canTransportCarryTypeNative)).@"fn".return_type.? == bool);
    try std.testing.expectEqual(@as(usize, 1), @typeInfo(@TypeOf(facade.records.countArmyUnitsNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.countArmyUnitsNative)).@"fn".return_type.? == u32);
    try std.testing.expectEqual(@as(usize, 0), @typeInfo(@TypeOf(facade.records.resetActiveArmyUnitActedFlagsNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.resetActiveArmyUnitActedFlagsNative)).@"fn".return_type.? == void);
    try std.testing.expectEqual(@as(u8, 10), facade.records.computeCaptureIncrement(100, 0));
    try std.testing.expectEqual(@as(u8, 15), facade.records.computeCaptureIncrement(100, 7)); // Sami 1.5x
    try std.testing.expectEqual(@as(u8, 7), facade.records.computeCaptureIncrement(50, 7));
    try std.testing.expect(!facade.records.advanceCaptureProgress(10, 9).captured);
    try std.testing.expectEqual(@as(u8, 19), facade.records.advanceCaptureProgress(10, 9).pts);
    try std.testing.expect(facade.records.advanceCaptureProgress(10, 10).captured);
    try std.testing.expectEqual(@as(u8, 0), facade.records.advanceCaptureProgress(10, 10).pts);
    try std.testing.expect(@TypeOf(facade.records.spendArmyFundsNative) == fn (u16, u32) void);
    try std.testing.expect(@TypeOf(facade.records.consumeUnitFuelNative) == fn (u32, u8) void);
    try std.testing.expect(@TypeOf(facade.records.armyHasHqNative) == fn (u8) bool);
    try std.testing.expect(@TypeOf(facade.records.areArmiesHostileNative) == fn (u16, u16) bool);
    try std.testing.expect(@TypeOf(facade.records.isUnitAlliedWithActiveArmyNative) == fn (i16) bool);
    try std.testing.expect(@TypeOf(facade.records.areUnitsSameTeamNative) == fn (i16, i16) bool);
    try std.testing.expect(@TypeOf(facade.records.isUnitAlliedWithTileOwnerNative) == fn (u16, u8) bool);
    try std.testing.expect(@TypeOf(facade.records.resupplyUnitAmmoNative) == fn (u32, u8) u32);
    try std.testing.expect(@TypeOf(facade.records.resupplyUnitFuelNative) == fn (u32, u8) u32);
    try std.testing.expect(@TypeOf(facade.records.repairUnitHpNative) == fn (u32, u16, u8) u32);
    try std.testing.expect(@TypeOf(facade.records.resupplyTransportCargoNative) == fn (u32) u32);
    try std.testing.expect(@TypeOf(facade.records.isArmyAliveNative) == fn (u8) u8);
    try std.testing.expect(@TypeOf(facade.records.getArmyTeamRelationNative) == fn (u16, u16) u16);
    try std.testing.expect(@TypeOf(facade.records.hasOtherHumanTeammateNative) == fn (u16) u8);
    try std.testing.expect(@TypeOf(facade.records.hasMultipleHostileHumanTeamsNative) == fn (u32) u8);
    try std.testing.expect(@TypeOf(facade.records.findFirstHumanArmyNative) == fn () u8);
    try std.testing.expect(@TypeOf(facade.records.reviveAlliedDefeatedArmiesNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.clearArmyProductionFlagsNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.records.unloadCargoSlotNative) == fn (i16) void);
    try std.testing.expect(@TypeOf(facade.records.executeUnitJoinNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.rebuildArmyEnemyMasksNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.resetAllArmyEntitiesNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.hasAnyHumanArmyWithFlag40Native) == fn () u8);
    try std.testing.expect(@TypeOf(facade.records.noopUnitHookNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.consumeActiveUnitMoveFuelNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.spawnUnitAndRefreshMapNative) == fn (i16, i16, i16) u8);
    try std.testing.expect(@TypeOf(facade.records.copyArmyUnitSliceNative) == fn (u32, u32) void);
    try std.testing.expect(@TypeOf(facade.records.pickRandomAllowedCoIdNative) == fn () u8);
    try std.testing.expect(@TypeOf(facade.records.noopArmyScoreHookNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.beginActiveArmyTurnStateNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.initAllArmyEntitiesAndCountsNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.collectAttackTargetsInRangeNative) == fn () i32);
    try std.testing.expect(@TypeOf(facade.records.collectFogHiddenTargetsInRangeNative) == fn () i32);
    try std.testing.expect(@TypeOf(facade.records.collectCaptureTargetsInRangeNative) == fn () i32);
    try std.testing.expect(@TypeOf(facade.records.collectLoadableTransportsInRangeNative) == fn () i32);
    try std.testing.expect(@TypeOf(facade.records.collectSupplyTargetsInRangeNative) == fn () i32);
    try std.testing.expect(@TypeOf(facade.records.commitActiveUnitWaitActionNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.commitActiveUnitPostMoveFlagsNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.commitActiveUnitLoadActionNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.advanceTurnWeatherAndResetUnitsNative) == fn () void);
    try std.testing.expect(@TypeOf(destroyUnitAndCargoNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(purchaseAndSpawnUnitAtTileNative) == fn (i16, i16, i16) u32);
    try std.testing.expect(@TypeOf(reorderUnitsByArmyOrderNative) == fn (u8, u8, u8, u8) void);
    try std.testing.expect(@TypeOf(fillEmptyArmySlotsWithRandomAiCosNative) == fn () void);
    try std.testing.expect(@TypeOf(awardUnitCaptureOrTurnBonusNative) == fn (u8, u8) void);
    try std.testing.expect(@TypeOf(awardArmyParDaysBonusNative) == fn (u8, i8) void);
    try std.testing.expect(@TypeOf(commitActiveUnitCaptureActionNative) == fn () void);
    try std.testing.expect(@TypeOf(canSelectFreeTargetTileNative) == fn () bool);
    try std.testing.expect(@TypeOf(playFootUnitUnloadSfxNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(markActiveProcStateDoneNative) == fn () void);
    try std.testing.expect(@TypeOf(hasActiveArmySupplierAtTileNative) == fn (i16, i16) bool);
    try std.testing.expect(@TypeOf(hasAdjacentActiveArmySupplierNative) == fn (u32) bool);
    try std.testing.expect(@TypeOf(applyResupplyFnAndNotifyNative) == fn (u32, u32) bool);
    try std.testing.expect(@TypeOf(destroyUnitWithAnimNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stepDefeatedArmyUnitDestroyProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(commitUnloadActionProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initApcSupplyTargetsNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stepApcManualSupplyProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stepTurnStartPropertyRepairProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepTurnStartApcResupplyProcNative) == fn () void);
    try std.testing.expect(@TypeOf(saveUnitMoveOriginNative) == fn () void);
    try std.testing.expect(@TypeOf(restoreUnitMoveOriginNative) == fn () void);
    try std.testing.expect(@TypeOf(menuHasActiveArmyUnitsNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanJoinAtTargetTileNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanCaptureAtTargetTileNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanCaptureSamiNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanCaptureNonSamiNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanDirectAttackFromTargetTileNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanIndirectAttackFromOriginNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanIndirectAttackFogTargetNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanLoadAtTargetTileNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanUnloadCargoSlot0Native) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanUnloadCargoSlot1Native) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanSupplyFromTargetTileNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanSubmergeSubmarineNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanSurfaceSubmarineNative) == fn () u8);
}
