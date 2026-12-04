//! Lifted Advance Wars battle damage computation, combat overlays & turn phase helpers (`0x08022220..0x0802C4B4`).

const std = @import("std");
const state = @import("../state.zig");
const rt = @import("runtime");
const legacy_clusters = @import("../legacy_clusters.zig");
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
const cutscene = @import("../cutscene.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state_mod = @import("../state.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

const facade = @import("../battle.zig");
const shared = @import("shared.zig");


/// Spawn property capture animation proc and initialize capture state struct (`0x08027850`).
pub fn spawnPropertyCaptureAnimProcNative(tile_x: u16, tile_y: u16, prev_pts: u16, new_pts: u16, new_owner_army: u16) void {
    rt.r[0] = types.addr.capture_anim_proc_def;
    rt.r[1] = 0;
    _ = shared.callAbiPreservingLr(proc.procSpawnChildAbi, 0x08027881);

    const cap = mem.readU32(types.addr.capture_anim_state_ptr);
    mem.writeU16(cap +% 0xC, tile_x);
    mem.writeU16(cap +% 0xE, tile_y);
    mem.writeU8(cap +% 4, @truncate(20 -% prev_pts));
    mem.writeU8(cap +% 5, @truncate(20 -% new_pts));
    if (mem.readI8(cap +% 5) < 0) {
        mem.writeU8(cap +% 5, 0);
    }

    const ws = mem.cameraStateAddr();
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, tile_y))) +% tile_x;
    const prev_owner = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) >> 5;
    mem.writeU8(cap +% 6, prev_owner);
    mem.writeU8(cap +% 7, @truncate(new_owner_army));
}


/// Spawn property capture animation proc (5th arg `new_owner_army` on `[sp + 0x1C]`) (`0x08027850`).
pub fn spawnPropertyCaptureAnimProc() callconv(.c) void {
    if (!abi.enter(0x08027850)) return;
    if (comptime hal.config.is_native) {
        const new_owner_army: u16 = @truncate(abi.read32(rt.r[13] +% 0));
        spawnPropertyCaptureAnimProcNative(
            @truncate(rt.r[0]),
            @truncate(rt.r[1]),
            @truncate(rt.r[2]),
            @truncate(rt.r[3]),
            new_owner_army,
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[9] = rt.r[2];
            rt.r[0] = abi.read32(0x080278D4);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08027881)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(18);
            rt.r[6] = abi.read32(0x080278D8);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = rt.r[8];
            abi.write16(rt.r[1] +% 0xC, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0xE, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[0], 0x14);
            rt.cpuSub(&rt.r[4], rt.r[0], rt.r[4], true);
            abi.write8(rt.r[1] +% 0x4, @truncate(rt.r[4]));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x5);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(26);
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read32(0x080278DC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[4] = abi.read32(0x080278E0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            rt.r[2] = abi.read32(0x080278E4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 5);
            abi.write8(rt.r[3] +% 0x6, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[4] = rt.r[9];
            abi.write8(rt.r[0] +% 0x7, @truncate(rt.r[4]));
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[0]));
            continue :blk 2;
        },
        else => unreachable,
    }
}


/// Advance battle phase to `0xF` and trigger map-end script hook when in modes `0..1` (`0x08028400`).
pub fn finishBattleAndAdvancePhaseNative() void {
    const ui_state = types.addr.battle_ui_state;
    const game_mode = mem.readU8(ui_state +% types.BattleUiState.game_mode_off);
    if (game_mode <= 1) {
        const map_id = mem.readU8(ui_state +% types.BattleUiState.map_id_off);
        const script_ptr = mem.readU32(types.addr.tile_info_table +% 0xC +% @as(u32, map_id) *% types.tile_info_stride);
        if (script_ptr != 0) {
            rt.r[0] = script_ptr;
            _ = shared.callAbiPreservingLr(state.init.stateLookupTextResourceAbi, 0x08028427);
        }
    }
    mem.writeU16(types.addr.turn_phase, 0xF);
}


/// Finish battle and advance `turn_phase` to `0xF` (`0x08028400`).
pub fn finishBattleAndAdvancePhase() callconv(.c) void {
    if (!abi.enter(0x08028400)) return;
    if (comptime hal.config.is_native) {
        finishBattleAndAdvancePhaseNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[2] = abi.read32(0x08028430);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08028438);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08028434);
            rt.r[3] = abi.read8(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x08028427)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Record defeat day and defeat reason byte on `army_slot`'s entity (`0x08028714`).
pub fn markArmyDefeatedNative(army_slot: u16, reason: u8) void {
    const ent = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    mem.writeU16(ent +% types.UnitEntity.defeated_flag_off, mem.readU16(types.addr.day_counter));
    mem.writeU8(ent +% types.UnitEntity.flag12_off, reason);
}


/// Record defeat day and `u8(r1)` reason for `u16(r0)` (`0x08028714`).
pub fn markArmyDefeated() callconv(.c) void {
    if (!abi.enter(0x08028714)) return;
    if (comptime hal.config.is_native) {
        markArmyDefeatedNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(14);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
    rt.r[2] = abi.read32(0x0802872C);
    rt.r[3] = abi.read32(rt.r[2] +% 0x0);
    abi.setRegNz(&rt.r[2], 0x68);
    abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
    rt.r[2] = abi.read32(0x08028730);
    rt.r[2] = abi.read16(rt.r[2] +% 0x0);
    abi.write16(rt.r[0] +% 0x14, @truncate(rt.r[2]));
    abi.write8(rt.r[0] +% 0x12, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]);
}


/// Return `true` if `army_slot` is alive and not flagged as `defeat_vip_army_flag` (`0x0802877C`).
pub fn isArmyEligibleForDefeatCheckNative(army_slot: u16) bool {
    if (unit.records.isArmyAliveNative(@truncate(army_slot)) == 0) return false;
    return mem.readU8(types.addr.defeat_vip_army_flag) != army_slot;
}


/// Return `1` in `r0` if `u16(r0)` is eligible for defeat check (`0x0802877C`).
pub fn isArmyEligibleForDefeatCheck() callconv(.c) void {
    if (!abi.enter(0x0802877C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isArmyEligibleForDefeatCheckNative(@truncate(rt.r[0])));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(unit.records.isArmyAlive, 0x0802878B)) return;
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
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802879C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Return `true` if `army_slot` is alive and has either `defeated_flag != 0` or `defeat_check_2d == 0` (`0x080287A8`).
pub fn isArmyActiveNotDefeatedNative(army_slot: u16) bool {
    if (unit.records.isArmyAliveNative(@truncate(army_slot)) == 0) return false;
    const ent = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    if (mem.readU16(ent +% types.UnitEntity.defeated_flag_off) != 0) return true;
    return mem.readU8(ent +% types.UnitEntity.defeat_check_2d_off) == 0;
}


/// Return `1` in `r0` if `u16(r0)` is alive and active (`0x080287A8`).
pub fn isArmyActiveNotDefeated() callconv(.c) void {
    if (!abi.enter(0x080287A8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isArmyActiveNotDefeatedNative(@truncate(rt.r[0])));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(unit.records.isArmyAlive, 0x080287B7)) return;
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
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080287DC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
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


/// Return `true` if HQ capture victory rule is disabled or `army_slot` still owns its HQ tile (`0x080287E8`).
pub fn isArmyHqIntactNative(army_slot: u16) bool {
    const rules = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.victory_rules_mask_off);
    if ((rules & 2) == 0) return true;
    const slot_u8: u8 = @truncate(army_slot);
    if (unit.records.isArmyAliveNative(slot_u8) == 0) return false;
    if (!unit.records.armyHasHqNative(slot_u8)) return false;
    const expected_owner: i16 = @bitCast(mem.readU16(types.addr.army_tile_owner_mask_table +% @as(u32, army_slot) *% 2));
    const ws = mem.cameraStateAddr();
    const ent = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    const hq_x = mem.readU8(ent +% types.UnitEntity.hq_x_off);
    const hq_y = mem.readU8(ent +% types.UnitEntity.hq_y_off);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, hq_y))) +% hq_x;
    const owner_bits: u32 = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0xE0;
    return @as(i32, expected_owner) == @as(i32, @intCast(owner_bits));
}


/// Return `1` in `r0` if `u16(r0)` HQ is intact (`0x080287E8`).
pub fn isArmyHqIntact() callconv(.c) void {
    if (!abi.enter(0x080287E8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isArmyHqIntactNative(@truncate(rt.r[0])));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[1] = abi.read32(0x0802885C);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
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
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[2] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.records.isArmyAlive, 0x08028807)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.records.armyHasHq, 0x08028813)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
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
            abi.fetches(34);
            rt.r[1] = abi.read32(0x08028860);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[0] = abi.read32(0x08028864);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08028868);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2A, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[5] = abi.read32(0x0802886C);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x29, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x08028870);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xE0);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        else => unreachable,
    }
}


/// Return `true` if rout rule is off, no units were built yet (`units_built[1..24] == 0`), or `army_slot` has at least one active unit (`0x0802887C`).
pub fn hasArmyRemainingUnitsOrProductionNative(army_slot: u16) bool {
    const rules = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.victory_rules_mask_off);
    if ((rules & 1) == 0) return true;
    if (unit.records.isArmyAliveNative(@truncate(army_slot)) == 0) return false;
    const ent = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    var has_built = false;
    var i: u32 = 1;
    while (i <= 24) : (i += 1) {
        if (mem.readU8(ent +% types.UnitEntity.units_built_base_off +% i) != 0) {
            has_built = true;
            break;
        }
    }
    if (!has_built) return true;

    const unit_list = mem.unitListBase();
    const base_idx: i32 = @as(i16, @bitCast(mem.readU16(types.addr.army_unit_base_idx_table +% @as(u32, army_slot) *% 2)));
    var j: i32 = 1;
    while (j <= 50) : (j += 1) {
        const rec = unit_list +% @as(u32, @bitCast((base_idx +% j) *% @as(i32, types.unit_record_stride)));
        if (mem.readU8(rec) != 0) return true;
    }
    return false;
}


/// Return `1` in `r0` if `u16(r0)` has units remaining or no built-unit count (`0x0802887C`).
pub fn hasArmyRemainingUnitsOrProduction() callconv(.c) void {
    if (!abi.enter(0x0802887C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(hasArmyRemainingUnitsOrProductionNative(@truncate(rt.r[0])));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[1] = abi.read32(0x08028928);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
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
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(unit.records.isArmyAlive, 0x08028897)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[3] = abi.read32(0x0802892C);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        7 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[1], 0x18, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[5] = abi.read32(0x08028930);
            rt.r[1] = abi.read32(0x08028934);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        12 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x33, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        14 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[1], 0x32, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        else => unreachable,
    }
}


/// Trigger army defeat presentation, mark defeat reason, and advance turn phase if active or HQ-captured (`0x08028734`).
pub fn triggerArmyDefeatNative(army_slot: u16, reason: u16) void {
    rt.r[0] = army_slot;
    _ = shared.callAbiPreservingLr(unit.overlay.unitTileTargetProcSpawnAbi, 0x08028749);
    markArmyDefeatedNative(army_slot, @truncate(reason));
    if (mem.readU16(types.addr.active_cursor_state) == army_slot) {
        mem.writeU16(types.addr.turn_phase, 1);
        unit.records.resetActiveArmyUnitActedFlagsNative();
    }
    if (reason == 2) {
        turn.cycle.enterBattlePhase0xDNative();
    }
}


/// Trigger defeat sequence for `u16(r0)` with reason `u16(r1)` (`0x08028734`).
pub fn triggerArmyDefeat() callconv(.c) void {
    if (!abi.enter(0x08028734)) return;
    if (comptime hal.config.is_native) {
        triggerArmyDefeatNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.overlay.unitTileTargetProcSpawnAbi, 0x08028749)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], rt.r[5] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(markArmyDefeated, 0x08028753)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08028774);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08028778);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(unit.records.resetActiveArmyUnitActedFlags, 0x08028765)) return;
            continue :blk 3;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(turn.cycle.enterBattlePhase0xD, 0x0802876D)) return;
            continue :blk 6;
        },
        6 => {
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


/// Check if any army reached `rout_prop_target` properties and trigger victory rule `0x40` (`0x08028A40`).
pub fn checkPropertyCountVictoryNative() bool {
    const target = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.rout_prop_target_off);
    if (target == 0) return false;
    const entity_base = mem.entityTableBase();
    var slot: u32 = 1;
    while (slot <= 4) : (slot += 1) {
        const ent = mem.entitySlotAddr(entity_base, slot);
        if (mem.readU8(ent +% types.UnitEntity.zone_prop_count_10_off) >= target) {
            rt.r[0] = slot;
            rt.r[1] = 0x40;
            _ = shared.callAbiPreservingLr(state.init.stateCheckArmyVictoryAndAdvanceAbi, 0x08028A5D);
            return true;
        }
    }
    return false;
}


/// Return `1` in `r0` if an army won by property count (`0x08028A40`).
pub fn checkPropertyCountVictory() callconv(.c) void {
    if (!abi.enter(0x08028A40)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(checkPropertyCountVictoryNative());
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x08028A50);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[0] = abi.read32(0x08028A88);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x68);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x10);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!abi.call(state.init.stateCheckArmyVictoryAndAdvanceAbi, 0x08028A5D)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 7;
        },
        else => unreachable,
    }
}


/// Evaluate defeat conditions for all 4 armies and trigger defeat presentations (`0x08028940`).
pub fn evaluateAndTriggerArmyDefeatsNative() void {
    var slot: u16 = 1;
    while (slot <= 4) : (slot += 1) {
        if (unit.records.isArmyAliveNative(@truncate(slot)) == 0) continue;
        if (!isArmyEligibleForDefeatCheckNative(slot)) {
            triggerArmyDefeatNative(slot, 0x20);
        } else if (!isArmyActiveNotDefeatedNative(slot)) {
            triggerArmyDefeatNative(slot, 0x10);
        } else if (!hasArmyRemainingUnitsOrProductionNative(slot)) {
            triggerArmyDefeatNative(slot, 0x01);
        } else if (!isArmyHqIntactNative(slot)) {
            triggerArmyDefeatNative(slot, 0x02);
        }
    }
}


/// Evaluate and trigger army defeats across slots `1..4` (`0x08028940`).
pub fn evaluateAndTriggerArmyDefeats() callconv(.c) void {
    if (!abi.enter(0x08028940)) return;
    if (comptime hal.config.is_native) {
        evaluateAndTriggerArmyDefeatsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(unit.records.isArmyAlive, 0x0802894D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[4] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.r[5] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(isArmyEligibleForDefeatCheck, 0x0802895D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!abi.call(triggerArmyDefeat, 0x0802896B)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(isArmyActiveNotDefeated, 0x08028973)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 4;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(triggerArmyDefeat, 0x08028981)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(hasArmyRemainingUnitsOrProduction, 0x08028989)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            continue :blk 4;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(triggerArmyDefeat, 0x08028997)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(isArmyHqIntact, 0x0802899F)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(3);
            continue :blk 4;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!abi.call(triggerArmyDefeat, 0x080289AD)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Evaluate defeat conditions for all 4 armies and silently mark defeated entities (`0x080289C0`).
pub fn evaluateAndMarkArmyDefeatsSilentNative() void {
    var slot: u16 = 1;
    while (slot <= 4) : (slot += 1) {
        if (unit.records.isArmyAliveNative(@truncate(slot)) == 0) continue;
        if (!isArmyEligibleForDefeatCheckNative(slot)) {
            markArmyDefeatedNative(slot, 0x20);
        } else if (!isArmyActiveNotDefeatedNative(slot)) {
            markArmyDefeatedNative(slot, 0x10);
        } else if (!hasArmyRemainingUnitsOrProductionNative(slot)) {
            markArmyDefeatedNative(slot, 0x01);
        } else if (!isArmyHqIntactNative(slot)) {
            markArmyDefeatedNative(slot, 0x02);
        }
    }
}


/// Silently evaluate and mark defeated armies across slots `1..4` (`0x080289C0`).
pub fn evaluateAndMarkArmyDefeatsSilent() callconv(.c) void {
    if (!abi.enter(0x080289C0)) return;
    if (comptime hal.config.is_native) {
        evaluateAndMarkArmyDefeatsSilentNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(unit.records.isArmyAlive, 0x080289CD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[4] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.r[5] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(isArmyEligibleForDefeatCheck, 0x080289DD)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!abi.call(markArmyDefeated, 0x080289EB)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(isArmyActiveNotDefeated, 0x080289F3)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 4;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(markArmyDefeated, 0x08028A01)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(hasArmyRemainingUnitsOrProduction, 0x08028A09)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            continue :blk 4;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(markArmyDefeated, 0x08028A17)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(isArmyHqIntact, 0x08028A1F)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(3);
            continue :blk 4;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!abi.call(markArmyDefeated, 0x08028A2D)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Return `true` iff a surviving army has zero surviving hostile armies (elimination victory reached) (`0x08028A8C`).
pub fn hasMultipleHostileSurvivingArmiesNative() bool {
    var surviving: [5]u8 = .{ 0, 0, 0, 0, 0 };
    var slot: u16 = 1;
    while (slot <= 4) : (slot += 1) {
        if (unit.records.isArmyAliveNative(@truncate(slot)) == 0) continue;
        if (!isArmyEligibleForDefeatCheckNative(slot)) continue;
        if (!isArmyActiveNotDefeatedNative(slot)) continue;
        if (!hasArmyRemainingUnitsOrProductionNative(slot)) continue;
        if (!isArmyHqIntactNative(slot)) continue;
        surviving[slot] = 1;
    }

    const entity_base = mem.entityTableBase();
    var a: usize = 1;
    while (a <= 4) : (a += 1) {
        if (surviving[a] == 0) continue;
        const team_a = mem.readU8(mem.entitySlotAddr(entity_base, @intCast(a)) +% types.UnitEntity.team_id_off);
        var hostile_count: u16 = 0;
        var b: usize = 1;
        while (b <= 4) : (b += 1) {
            if (a == b or surviving[b] == 0) continue;
            const team_b = mem.readU8(mem.entitySlotAddr(entity_base, @intCast(b)) +% types.UnitEntity.team_id_off);
            if (team_a != team_b) hostile_count +%= 1;
        }
        if (hostile_count == 0) return true;
    }
    return false;
}


/// Return `1` in `r0` if a surviving army has no surviving hostile teams (`0x08028A8C`).
pub fn hasMultipleHostileSurvivingArmies() callconv(.c) void {
    if (!abi.enter(0x08028A8C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(hasMultipleHostileSurvivingArmiesNative());
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[4], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 16));
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[6], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[5] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(unit.records.isArmyAlive, 0x08028AAB)) return;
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
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(isArmyEligibleForDefeatCheck, 0x08028AB9)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(isArmyActiveNotDefeated, 0x08028AC5)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[12] = rt.r[0];
            rt.r[7] = rt.r[12];
            abi.setRegNz(&rt.r[7], rt.r[7] *% rt.r[6]);
            continue :blk 13;
        },
        11 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(hasArmyRemainingUnitsOrProduction, 0x08028AD1)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[6], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 18;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(7);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 21;
        },
        18 => {
            abi.fetches(8);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        19 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(isArmyHqIntact, 0x08028ADD)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08028B60);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 17;
        },
        24 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 18;
        },
        25 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Return the first triggered defeat reason code (`1` = rout, `2` = HQ captured, `8` = unit lost limit, `0` = none) for `army_slot` (`0x08028BD0`).
pub fn getArmyDefeatReasonMaskNative(army_slot: u16) u8 {
    const rules = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.victory_rules_mask_off);
    const slot_s: i32 = @as(i16, @bitCast(army_slot));
    const entity_base = mem.entityTableBase();
    const ent = entity_base +% @as(u32, @bitCast(slot_s *% @as(i32, types.entity_stride)));

    if ((rules & 1) != 0) {
        var has_built = false;
        var i: u32 = 1;
        while (i <= 24) : (i += 1) {
            if (mem.readU8(ent +% types.UnitEntity.units_built_base_off +% i) != 0) {
                has_built = true;
                break;
            }
        }
        if (has_built) {
            const unit_list = mem.unitListBase();
            const base_idx: i32 = @as(i16, @bitCast(mem.readU16(types.addr.army_unit_base_idx_table +% @as(u32, @bitCast(slot_s)) *% 2)));
            var found_unit = false;
            var j: i32 = 1;
            while (j <= 50) : (j += 1) {
                const rec = unit_list +% @as(u32, @bitCast((base_idx +% j) *% @as(i32, types.unit_record_stride)));
                if (mem.readU8(rec) != 0) {
                    found_unit = true;
                    break;
                }
            }
            if (!found_unit) return 1;
        }
    }

    if ((rules & 2) != 0) {
        if (!unit.records.armyHasHqNative(@truncate(army_slot))) return 2;
        const expected_owner: i16 = @bitCast(mem.readU16(types.addr.army_tile_owner_mask_table +% @as(u32, @bitCast(slot_s)) *% 2));
        const ws = mem.cameraStateAddr();
        const hq_x = mem.readU8(ent +% types.UnitEntity.hq_x_off);
        const hq_y = mem.readU8(ent +% types.UnitEntity.hq_y_off);
        const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, hq_y))) +% hq_x;
        const owner_bits: u32 = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0xE0;
        if (@as(i32, expected_owner) != @as(i32, @intCast(owner_bits))) return 2;
    }

    if ((rules & 8) != 0) {
        var i: u32 = 1;
        while (i <= 24) : (i += 1) {
            if (mem.readU8(ent +% types.UnitEntity.units_lost_base_off +% i) != 0) return 8;
        }
    }

    return 0;
}


/// Return defeat reason code (`0`, `1`, `2`, `8`) in `r0` for `u16(r0)` (`0x08028BD0`).
pub fn getArmyDefeatReasonMask() callconv(.c) void {
    if (!abi.enter(0x08028BD0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getArmyDefeatReasonMaskNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[1] = abi.read32(0x08028BF8);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[2] = abi.read8(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[7] = abi.read8(rt.r[7] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[5], 0x1);
            abi.setRegNz(&rt.r[4], rt.r[6] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[4], 16));
            rt.r[3] = abi.read32(0x08028BFC);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(unit.records.armyHasHq, 0x08028C77)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08028D1C);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[5], 0x1);
            abi.setRegNz(&rt.r[4], rt.r[6] << 16);
            rt.r[3] = abi.read32(0x08028D20);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4F, true);
            continue :blk 13;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 14;
        },
        9 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[1], 0x18, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 15;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 16;
        },
        11 => {
            abi.fetches(35);
            rt.r[2] = abi.read32(0x08028CC4);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.r[0] = abi.read32(0x08028CC8);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08028CCC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2A, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[5] = abi.read32(0x08028CD0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x29, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x08028CD4);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xE0);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 14;
        },
        13 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        15 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 5;
        },
        16 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.r[2] = abi.read32(0x08028C5C);
            rt.r[1] = abi.read32(0x08028C60);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 15));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            continue :blk 19;
        },
        17 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x18, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 8;
        },
        18 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x8);
            continue :blk 14;
        },
        19 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x33, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 14;
        },
        else => unreachable,
    }
}


/// Update `defeat_vip_army_flag` when a VIP (`status & 0x40`) or last-remaining flagged (`status & 0x80`) unit is destroyed (`0x0802AB2C`).
pub fn updateUnitDestroyDefeatFlagNative(unit_ptr: u32) void {
    const unit_list = mem.unitListBase();
    const status = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "status"));
    if ((status & 0x40) != 0) {
        const army_slot = types.UnitRecord.armySlotFromUnitOffset(unit_ptr -% unit_list);
        mem.writeU8(types.addr.defeat_vip_army_flag, @truncate(army_slot));
    }
    if ((status & 0x80) != 0) {
        const base_idx: i32 = @as(i32, @bitCast(types.UnitRecord.unitIndexFromOffset(unit_ptr -% unit_list))) & 0xC0;
        var idx: i32 = base_idx + 1;
        const end_idx: i32 = base_idx + 51;
        while (idx < end_idx) : (idx += 1) {
            const rec = unit_list +% @as(u32, @bitCast(idx *% @as(i32, types.unit_record_stride)));
            if (mem.readU8(rec) == 0 or rec == unit_ptr) continue;
            if ((mem.readU8(rec +% @offsetOf(types.UnitRecord, "status")) & 0x80) != 0) return;
        }
        const army_slot = types.UnitRecord.armySlotFromUnitOffset(unit_ptr -% unit_list);
        mem.writeU8(types.addr.defeat_vip_army_flag, @truncate(army_slot));
    }
}


/// Update `defeat_vip_army_flag` when destroying `unit_ptr` (`r0`) (`0x0802AB2C`).
pub fn updateUnitDestroyDefeatFlag() callconv(.c) void {
    if (!abi.enter(0x0802AB2C)) return;
    if (comptime hal.config.is_native) {
        updateUnitDestroyDefeatFlagNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(18);
            rt.r[2] = abi.read32(0x0802ABE8);
            rt.r[0] = abi.read32(0x0802ABEC);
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
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(27);
            rt.r[2] = abi.read32(0x0802ABEC);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[12] = rt.r[1];
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x80);
            continue :blk 7;
        },
        6 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x0802ABE8);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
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
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        7 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        10 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 9;
        },
        else => unreachable,
    }
}


/// Resolve end-of-action/turn victory and army defeat checks (`0x08028B9C`).
pub fn resolveBattleVictoryAndDefeatChecksNative() void {
    if (hasMultipleHostileSurvivingArmiesNative()) {
        evaluateAndMarkArmyDefeatsSilentNative();
        unit.records.reviveAlliedDefeatedArmiesNative();
        finishBattleAndAdvancePhaseNative();
    } else if (checkPropertyCountVictoryNative()) {
        unit.records.reviveAlliedDefeatedArmiesNative();
    } else {
        evaluateAndTriggerArmyDefeatsNative();
    }
}


/// Check victory/defeat conditions and update turn phase (`0x08028B9C`).
pub fn resolveBattleVictoryAndDefeatChecks() callconv(.c) void {
    if (!abi.enter(0x08028B9C)) return;
    if (comptime hal.config.is_native) {
        resolveBattleVictoryAndDefeatChecksNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(hasMultipleHostileSurvivingArmies, 0x08028BA3)) return;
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
            if (!abi.call(checkPropertyCountVictory, 0x08028BBB)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(evaluateAndMarkArmyDefeatsSilent, 0x08028BAD)) return;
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
            if (!abi.call(unit.records.reviveAlliedDefeatedArmies, 0x08028BB1)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(unit.records.reviveAlliedDefeatedArmies, 0x08028BC5)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(evaluateAndTriggerArmyDefeats, 0x08028BCB)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(finishBattleAndAdvancePhase, 0x08028BB5)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(3);
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        11 => {
            abi.fetches(3);
            continue :blk 10;
        },
        else => unreachable,
    }
}


/// Step the army defeat proc (`0x0828AA14`), transferring defeated army properties and clearing captures (`0x0802843C`).
pub fn stepArmyDefeatProcNative(proc_ptr: u32) void {
    const army_slot: i16 = mem.readI16(proc_ptr +% 0x1E);
    const slot_u32: u32 = @bitCast(@as(i32, army_slot));
    const entity_base = mem.entityTableBase();
    const ent = mem.entitySlotAddr(entity_base, slot_u32);
    const army_id = mem.readU8(ent +% @offsetOf(types.UnitEntity, "army_id"));
    rt.r[0] = mem.readU32(0x0828_AA00 +% @as(u32, army_id -% 1) *% 4);
    rt.r[1] = 0;
    rt.r[2] = 0;
    _ = shared.callAbiPreservingLr(ui.legacy_wrap_2.func_08018C1C, 0x0802846D);

    const reason = mem.readU16(proc_ptr +% 0x20);
    var old_hq_owner: u32 = 0;
    if (reason == 2) {
        const ws = mem.cameraStateAddr();
        const ent2 = mem.entitySlotAddr(mem.entityTableBase(), slot_u32);
        const hq_x: u32 = mem.readU8(ent2 +% types.UnitEntity.hq_x_off);
        const hq_y: u32 = mem.readU8(ent2 +% types.UnitEntity.hq_y_off);
        const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, hq_y))) +% (hq_x & 0x7F);
        const fog_addr = types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell);
        old_hq_owner = mem.readU8(fog_addr) >> 5;
        const new_owner_byte = mem.readU8(types.addr.army_tile_owner_mask_table +% slot_u32 *% 2);
        mem.writeU8(fog_addr, 0x8 | new_owner_byte);
        _ = map.cursor_fog.toggleCapturedPropertyTileNative(@truncate(hq_x & 0x7F), @truncate(hq_y), new_owner_byte);
        map.terrain.rebuildMapPropertyListsNative();
    }

    const expected_mask: i16 = @bitCast(mem.readU16(types.addr.army_tile_owner_mask_table +% slot_u32 *% 2));
    const transfer_owner_byte = mem.readU8(types.addr.army_tile_owner_mask_table +% old_hq_owner *% 2);
    var idx: u32 = 0;
    while (idx <= 0x5B) : (idx += 1) {
        const entry = types.addr.map_effect_overlay_list +% idx *% 4;
        const head = mem.readU8(entry);
        if (head == 0xFF) break;
        const owner_bits: u32 = head & 0xE0;
        const cur_slot: i16 = mem.readI16(proc_ptr +% 0x1E);
        const cur_mask: i16 = @bitCast(mem.readU16(types.addr.army_tile_owner_mask_table +% @as(u32, @bitCast(@as(i32, cur_slot))) *% 2));
        _ = expected_mask;
        if (@as(i32, @intCast(owner_bits)) != @as(i32, cur_mask)) continue;

        const px: u16 = mem.readU8(entry +% 1);
        const py: u16 = mem.readU8(entry +% 2);
        const ws = mem.cameraStateAddr();
        const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, py))) +% px;
        const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
        if (occ != 0) {
            const eb = mem.entityTableBase();
            const occ_team = mem.readU8(mem.entitySlotAddr(eb, (@as(u32, occ) >> 6) +% 1) +% types.UnitEntity.team_id_off);
            const hq_team = mem.readU8(mem.entitySlotAddr(eb, old_hq_owner) +% types.UnitEntity.team_id_off);
            if (occ_team == hq_team) {
                const uptr = mem.unitRecordAddr(mem.unitListBase(), occ);
                mem.writeU8(uptr +% @offsetOf(types.UnitRecord, "state_flags"), mem.readU8(uptr +% @offsetOf(types.UnitRecord, "state_flags")) & 7);
            }
        }
        const prop_type = mem.readU8(entry) & 0x1F;
        const fog_addr = types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell);
        if (prop_type == 8) {
            mem.writeU8(fog_addr, 0x6 | transfer_owner_byte);
            _ = map.cursor_fog.setCapturedPropertyTileIfHighGroupNative(px, py, 0);
            _ = map.cursor_fog.toggleCapturedPropertyTileNative(px, py, transfer_owner_byte);
        } else {
            mem.writeU8(fog_addr, prop_type | transfer_owner_byte);
            _ = map.cursor_fog.toggleCapturedPropertyTileNative(px, py, transfer_owner_byte);
        }
    }

    _ = shared.callAbiPreservingLr(unit.overlay.unitMapOverlayRefreshAbi, 0x0802863B);
    map.terrain.rebuildMapPropertyListsNative();
    map.terrain.recountAllArmyPropertiesNative();
    mem.writeU16(proc_ptr +% 0x22, 1);
}


/// Step army defeat proc for `proc_ptr` (`r0`) (`0x0802843C`).
pub fn stepArmyDefeatProc() callconv(.c) void {
    if (!abi.enter(0x0802843C)) return;
    if (comptime hal.config.is_native) {
        stepArmyDefeatProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read32(0x080284EC);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[3] = abi.read32(0x080284F0);
            rt.r[9] = rt.r[3];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[7], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08018C1C, 0x0802846D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[5] = rt.r[8];
            rt.r[5] = abi.read16(rt.r[5] +% 0x20);
            rt.cpuSub(null, rt.r[5], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[10] = rt.r[0];
            continue :blk 4;
        },
        3 => {
            abi.fetches(58);
            rt.r[0] = abi.read32(0x080284F4);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[5] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[7]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2A, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x080284F8);
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x29, true);
            abi.setRegNz(&rt.r[0], 0x7F);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.r[2] = abi.read32(0x080284FC);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[2], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 5);
            rt.r[10] = rt.r[3];
            rt.r[6] = abi.read32(0x08028500);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[6], true);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[5]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            rt.r[5] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.r[5] = rt.r[9];
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[7]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x29, true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2A, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            if (!abi.call(map.cursor_fog.toggleCapturedPropertyTile, 0x080284E5)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[2] = abi.read32(0x080285D8);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.r[9] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.rebuildMapPropertyLists, 0x080284E9)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x080285DC);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[1], true);
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            continue :blk 4;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0802863B)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[3], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0xE0);
            rt.r[5] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.r[0] = abi.read32(0x080285DC);
            rt.r[12] = rt.r[0];
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[5], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[12];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.r[12] = rt.r[3];
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.rebuildMapPropertyLists, 0x0802863F)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(17);
            rt.r[3] = abi.read32(0x080285E0);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[5] = abi.read8(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[5] = abi.read32(0x080285E4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x1);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[7], 0x5B, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.recountAllArmyProperties, 0x08028643)) return;
            continue :blk 18;
        },
        15 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[1], rt.r[4] >> 6);
            rt.r[0] = abi.read32(0x080285E8);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8E, true);
            rt.r[5] = rt.r[10];
            abi.setRegNz(&rt.r[5], rt.r[5] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(9);
            rt.r[4] = rt.r[12];
            rt.r[4] +%= rt.r[9];
            abi.setRegNz(&rt.r[5], 0x1F);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            rt.cpuSub(null, rt.r[5], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x08028660);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[9] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 22;
        },
        18 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[1] +% 0x22, @truncate(rt.r[0]));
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
        19 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x080285EC);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[2] = abi.read8(rt.r[1] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[0]));
            continue :blk 16;
        },
        20 => {
            abi.fetches(23);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[3] = abi.read8(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.r[5] = abi.read32(0x080285E4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[3] = abi.read32(0x080285F0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[5] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[5]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(map.cursor_fog.setCapturedPropertyTileIfHighGroup, 0x080285CB)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(22);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[3] = abi.read32(0x08028658);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[3] = abi.read32(0x0802865C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x2);
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            if (!abi.call(map.cursor_fog.toggleCapturedPropertyTile, 0x0802861D)) return;
            continue :blk 13;
        },
        22 => {
            abi.fetches(3);
            continue :blk 10;
        },
        23 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x2);
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            if (!abi.call(map.cursor_fog.toggleCapturedPropertyTile, 0x080285D5)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(3);
            continue :blk 13;
        },
        else => unreachable,
    }
}


/// Step the daily fuel crash proc (`0x0828AC28`), iterating active army units for out-of-fuel crashes (`0x0802AC10`).
pub fn stepDailyFuelCrashProcNative() void {
    rt.r[0] = types.addr.daily_fuel_crash_proc_def;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x0802AC1D);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    while (true) {
        const cur_idx = mem.readI16(types.addr.active_proc_idx);
        const cur_slot = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, cur_idx) *% @as(i32, types.proc_slot_stride)));
        const state38 = mem.readI16(cur_slot +% @offsetOf(types.ProcSlot, "state38"));
        if (state38 > 0x32) {
            rt.r[0] = mem.readU8(types.addr.active_proc_idx);
            _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x0802ACED);
            return;
        }
        const base: i32 = @intCast(mem.readU16(types.addr.active_army_unit_base));
        const u_idx: u32 = @bitCast(base +% @as(i32, state38));
        const u_ptr = mem.unitRecordAddr(mem.unitListBase(), u_idx);
        if (mem.readU8(u_ptr) != 0 and facade.damage.consumeUnitDailyFuelAndCheckCrashNative(u_ptr) != 0) {
            unit.records.noopUnitHookNative();
            rt.r[0] = u_ptr;
            _ = shared.callAbiPreservingLr(unit.overlay.unitFocusCursorAndSpawnSlotAbi, 0x0802ACBB);
            return;
        }
        mem.writeU16(cur_slot +% @offsetOf(types.ProcSlot, "state38"), @as(u16, @bitCast(state38)) +% 1);
    }
}


/// Step daily fuel crash proc (`0x0802AC10`).
pub fn stepDailyFuelCrashProc() callconv(.c) void {
    if (!abi.enter(0x0802AC10)) return;
    if (comptime hal.config.is_native) {
        stepDailyFuelCrashProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[0] = abi.read32(0x0802AC98);
            if (!proc.allocProcSlotCall(0x0802AC1D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(15);
            rt.r[3] = abi.read32(0x0802AC9C);
            rt.r[2] = abi.read32(0x0802ACA0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[4], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802ACA4);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            if (!proc.clearProcSlotCall(0x0802ACED)) return;
            continue :blk 2;
        },
        6 => {
            abi.fetches(22);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x38);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.r[0] = abi.read32(0x0802ACA8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[4] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(facade.damage.consumeUnitDailyFuelAndCheckCrash, 0x0802AC79)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x0802AC95)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.records.noopUnitHook, 0x0802ACB5)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.overlay.unitFocusCursorAndSpawnSlotAbi, 0x0802ACBB)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(3);
            continue :blk 2;
        },
        else => unreachable,
    }
}


/// Draw corner battle preview at left or right side based on cursor offset from camera (`0x0802C058`).
pub fn drawCornerBattlePreviewForCursorNative() void {
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const cursor_x: i32 = mem.readU16(types.addr.cursor_tile_x);
    const cursor_y: i32 = mem.readU16(types.addr.cursor_tile_y);
    const rel_x: i16 = @truncate((cursor_x << 4) -% mem.readI16(cam +% types.CameraState.cam_px_x_off));
    const rel_y: i16 = @truncate((cursor_y << 4) -% mem.readI16(cam +% types.CameraState.cam_px_y_off));
    const table_off: u32 = if (rel_y > 0x40 or rel_x > 0x7F) 0 else 2;
    const x_off = mem.readI16(types.addr.battle_preview_corner_x_table +% table_off);
    rt.r[0] = @bitCast(@as(i32, x_off));
    _ = shared.callAbiPreservingLr(facade.scene_ui.battleRenderPreviewRowsAndBadgesAbi, 0x0802C0A5);
}


/// Draw corner battle preview for cursor (`0x0802C058`).
pub fn drawCornerBattlePreviewForCursor() callconv(.c) void {
    if (!abi.enter(0x0802C058)) return;
    if (comptime hal.config.is_native) {
        drawCornerBattlePreviewForCursorNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            abi.pushLr();
            rt.r[2] = abi.read32(0x0802C08C);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.r[1] = abi.read32(0x0802C090);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[2] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[2] << 4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0802C0A8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x7F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            if (!abi.call(facade.scene_ui.battleRenderPreviewRowsAndBadgesAbi, 0x0802C0A5)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0802C094);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            continue :blk 3;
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


/// Draw an unsigned decimal integer right-to-left using HUD digit OAM table (`0x0802C0C4`).
pub fn drawHudDecimalDigitsNative(x: u16, y: u8, value: u32) void {
    var cur_x: u16 = x;
    var val: u32 = value;
    while (true) {
        const digit: u16 = @truncate(val % 10);
        rt.r[0] = @as(u32, cur_x) & 0x1FF;
        rt.r[1] = y;
        rt.r[2] = types.addr.hud_digit_oam_table;
        rt.r[3] = digit;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x0802C0F5);
        val /= 10;
        if (val == 0) break;
        cur_x -%= 7;
    }
}


/// Draw HUD decimal digits (`0x0802C0C4`).
pub fn drawHudDecimalDigits() callconv(.c) void {
    if (!abi.enter(0x0802C0C4)) return;
    if (comptime hal.config.is_native) {
        drawHudDecimalDigitsNative(@truncate(rt.r[0]), @truncate(rt.r[1]), rt.r[2]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], 0xFF);
            abi.setRegNz(&rt.r[7], rt.r[7] << 16);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[1]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0802C10C);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modUnsigned32Call(0x0802C0E5)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[7], 16));
            rt.r[2] = abi.read32(0x0802C110);
            if (!hw.drawDispatchCall(0x0802C0F5)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divUnsigned32Call(0x0802C0FD)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x7, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 1;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Draw an unsigned decimal integer right-to-left using alternate HUD digit tile offset `+0x10` (`0x0802C11C`).
pub fn drawHudAltDecimalDigitsNative(x: u16, y: u8, value: u32) void {
    var cur_x: u16 = x;
    var val: u32 = value;
    while (true) {
        const digit: u16 = @truncate(val % 10);
        rt.r[0] = @as(u32, cur_x) & 0x1FF;
        rt.r[1] = y;
        rt.r[2] = types.addr.hud_digit_oam_table;
        rt.r[3] = digit +% 0x10;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x0802C14F);
        val /= 10;
        if (val == 0) break;
        cur_x -%= 7;
    }
}


/// Draw alternate HUD decimal digits (`0x0802C11C`).
pub fn drawHudAltDecimalDigits() callconv(.c) void {
    if (!abi.enter(0x0802C11C)) return;
    if (comptime hal.config.is_native) {
        drawHudAltDecimalDigitsNative(@truncate(rt.r[0]), @truncate(rt.r[1]), rt.r[2]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], 0xFF);
            abi.setRegNz(&rt.r[7], rt.r[7] << 16);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[1]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0802C164);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modUnsigned32Call(0x0802C13D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[7], 16));
            rt.r[2] = abi.read32(0x0802C168);
            if (!hw.drawDispatchCall(0x0802C14F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divUnsigned32Call(0x0802C157)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x7, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 1;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Fill one vertical 10x(2x2) tile strip of the battle curtain in `bg2_reach_tilemap_buf` (`0x0802C174`).
pub fn fillBattleCurtainTileStripNative(col_idx: u8, tile_idx: i16, pal_flag: i16) void {
    var clamped_tile: i16 = tile_idx;
    if (clamped_tile > 5) clamped_tile = 6;
    if (clamped_tile < 0) clamped_tile = 0;

    const pal_u16: u32 = @as(u16, @bitCast(pal_flag));
    const base_u32: u32 = @as(u16, @truncate(
        @as(u32, @bitCast(@as(i32, clamped_tile) << 2)) +% 0xFFFF_A272 +% (pal_u16 << 10),
    ));
    const tl: u16 = @truncate(base_u32 +% pal_u16);
    const tr: u16 = @truncate(base_u32 -% (pal_u16 -% 1));
    const bl: u16 = @truncate(base_u32 +% pal_u16 +% 2);
    const br: u16 = @truncate((base_u32 +% 1) -% pal_u16 +% 2);

    var dst: u32 = types.addr.bg2_reach_tilemap_buf +% (@as(u32, col_idx) << 2);
    var row: u8 = 0;
    while (row <= 9) : (row += 1) {
        mem.writeU16(dst +% 0x00, tl);
        mem.writeU16(dst +% 0x02, tr);
        mem.writeU16(dst +% 0x40, bl);
        mem.writeU16(dst +% 0x42, br);
        dst +%= 0x80;
    }
}


/// Fill battle curtain tile strip (`0x0802C174`).
pub fn fillBattleCurtainTileStrip() callconv(.c) void {
    if (!abi.enter(0x0802C174)) return;
    if (comptime hal.config.is_native) {
        fillBattleCurtainTileStripNative(
            @truncate(rt.r[0]),
            @truncate(@as(i32, @bitCast(rt.r[1]))),
            @truncate(@as(i32, @bitCast(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x5, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x6);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.r[0] = abi.read32(0x0802C1D8);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read32(0x0802C1DC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[5] << 10);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[5], true);
            rt.cpuSub(&rt.r[7], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x2, true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[2]));
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[7]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x80, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x9, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Initialize battle curtain open proc: zero BG scroll, enqueue tiles, clear 15 strips (`0x0802C1E0`).
pub fn initBattleCurtainOpenProcNative(proc_ptr: u32) void {
    mem.writeU16(types.addr.camera_scroll_y_off, 0);
    mem.writeU16(types.addr.camera_scroll_x_off, 0);
    rt.r[0] = types.addr.battle_curtain_tiles_rom;
    rt.r[1] = types.addr.vram_battle_curtain_dst;
    rt.r[2] = 0x380;
    _ = shared.callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x0802C1FB);
    var col: u8 = 0;
    while (col <= 0xE) : (col += 1) {
        fillBattleCurtainTileStripNative(col, 0, 1);
    }
    mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, 0);
}


/// Initialize battle curtain open proc (`0x0802C1E0`).
pub fn initBattleCurtainOpenProc() callconv(.c) void {
    if (!abi.enter(0x0802C1E0)) return;
    if (comptime hal.config.is_native) {
        initBattleCurtainOpenProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0802C21C);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0802C220);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0802C224);
            rt.r[1] = abi.read32(0x0802C228);
            abi.setRegNz(&rt.r[2], 0xE0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            if (!dma.enqueueOrCopyAbiCall(0x0802C1FB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(fillBattleCurtainTileStrip, 0x0802C207)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xE, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[5] +% 0x1E, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Initialize battle curtain close proc: enqueue tiles, fill 15 closed strips (`0x0802C22C`).
pub fn initBattleCurtainCloseProcNative(proc_ptr: u32) void {
    rt.r[0] = types.addr.battle_curtain_tiles_rom;
    rt.r[1] = types.addr.vram_battle_curtain_dst;
    rt.r[2] = 0x380;
    _ = shared.callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x0802C23D);
    var col: u8 = 0;
    while (col <= 0xE) : (col += 1) {
        fillBattleCurtainTileStripNative(col, 6, 0);
    }
    mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, 0);
}


/// Initialize battle curtain close proc (`0x0802C22C`).
pub fn initBattleCurtainCloseProc() callconv(.c) void {
    if (!abi.enter(0x0802C22C)) return;
    if (comptime hal.config.is_native) {
        initBattleCurtainCloseProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0802C25C);
            rt.r[1] = abi.read32(0x0802C260);
            abi.setRegNz(&rt.r[2], 0xE0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            if (!dma.enqueueOrCopyAbiCall(0x0802C23D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x6);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(fillBattleCurtainTileStrip, 0x0802C249)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xE, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[5] +% 0x1E, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Step battle curtain open animation until `timer_1e == 0x15` (`0x0802C264`).
pub fn stepBattleCurtainOpenProcNative(proc_ptr: u32) void {
    const timer = mem.readU16(proc_ptr +% types.ProcSlot.timer_1e_off);
    const timer_i16: i16 = @bitCast(timer);
    var t: i16 = timer_i16;
    var col: u8 = 0;
    if (@as(i32, col) < @as(i32, timer_i16)) {
        while (true) {
            fillBattleCurtainTileStripNative(col, t, 1);
            t -%= 1;
            col +%= 1;
            const limit: i16 = mem.readI16(proc_ptr +% types.ProcSlot.timer_1e_off);
            if (@as(i32, col) >= @as(i32, limit) or col > 0xE) break;
        }
    }
    _ = shared.callAbiPreservingLr(proc.bg0OffsetShadowSetAbi, 0x0802C2A1);
    const cur = mem.readU16(proc_ptr +% types.ProcSlot.timer_1e_off);
    if (cur == 0x15) {
        mem.writeU32(proc_ptr +% @offsetOf(types.ProcSlot, "on_idle"), 0);
    } else {
        mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, cur +% 1);
    }
}


/// Step battle curtain open proc (`0x0802C264`).
pub fn stepBattleCurtainOpenProc() callconv(.c) void {
    if (!abi.enter(0x0802C264)) return;
    if (comptime hal.config.is_native) {
        stepBattleCurtainOpenProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[6] = abi.read16(rt.r[5] +% 0x1E);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0802C2A1)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            rt.r[2] = abi.read32(0x0802C2AC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(fillBattleCurtainTileStrip, 0x0802C28B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[5] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x15, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0xE, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        8 => {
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


/// Step battle curtain close animation until `timer_1e == 0x15` (`0x0802C2BC`).
pub fn stepBattleCurtainCloseProcNative(proc_ptr: u32) void {
    const timer = mem.readU16(proc_ptr +% types.ProcSlot.timer_1e_off);
    const timer_i16: i16 = @bitCast(timer);
    var t: i16 = 6 -% timer_i16;
    var col: u8 = 0;
    if (@as(i32, col) <= @as(i32, timer_i16)) {
        while (true) {
            fillBattleCurtainTileStripNative(col, t, 0);
            t +%= 1;
            col +%= 1;
            const limit: i16 = mem.readI16(proc_ptr +% types.ProcSlot.timer_1e_off);
            if (@as(i32, col) > @as(i32, limit) or col > 0xE) break;
        }
    }
    _ = shared.callAbiPreservingLr(proc.bg0OffsetShadowSetAbi, 0x0802C303);
    const cur = mem.readU16(proc_ptr +% types.ProcSlot.timer_1e_off);
    if (cur == 0x15) {
        mem.writeU32(proc_ptr +% @offsetOf(types.ProcSlot, "on_idle"), 0);
    } else {
        mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, cur +% 1);
    }
}


/// Step battle curtain close proc (`0x0802C2BC`).
pub fn stepBattleCurtainCloseProc() callconv(.c) void {
    if (!abi.enter(0x0802C2BC)) return;
    if (comptime hal.config.is_native) {
        stepBattleCurtainCloseProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[1] = abi.read16(rt.r[5] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0802C303)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(fillBattleCurtainTileStrip, 0x0802C2ED)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[5] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x15, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0xE, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        8 => {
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


/// Spawn map battle outcome popup sprite at `unit_move_target` if visible (`0x0802C368`).
pub fn spawnMapBattleOutcomeSpriteNative(effect_id: u8) void {
    const cursor_army = mem.readU16(types.addr.active_cursor_state);
    const entity_addr = mem.entitySlotAddr(mem.entityTableBase(), cursor_army);
    const flags = mem.readU8(entity_addr +% types.UnitEntity.flags_1c_off);
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    if ((flags & 2) == 0) {
        const row = mem.readU16(types.MapWorkspace.rowEntryAddr(cam, ty));
        const vis = mem.readU8(types.MapWorkspace.fogLayerAddr(cam, 1) +% row +% tx);
        if (vis == 0) return;
    }

    const cam_tx: i32 = @as(i32, mem.readI16(cam +% types.CameraState.cam_px_x_off)) >> 4;
    const dx_u32: u32 = @as(u32, tx) -% @as(u32, @bitCast(cam_tx));
    if (dx_u32 > 0xE) return;

    const cam_ty: i32 = @as(i32, mem.readI16(cam +% types.CameraState.cam_px_y_off)) >> 4;
    const dy_i32: i32 = @as(i32, ty) -% cam_ty;
    if (dy_i32 < 0 or dy_i32 > 9) return;

    rt.r[13] -%= 0xC;
    defer rt.r[13] +%= 0xC;

    const sfx_id = mem.readI16(types.addr.map_battle_outcome_sfx_table +% (@as(u32, effect_id) << 1));
    rt.r[0] = @bitCast(@as(i32, sfx_id));
    _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0802C3DB);

    mem.writeU32(rt.r[13], 0);
    rt.r[0] = types.addr.map_battle_outcome_oam_meta;
    rt.r[1] = 0;
    rt.r[2] = mem.readU32(types.addr.map_battle_outcome_anim_ptrs +% (@as(u32, effect_id) << 2));
    rt.r[3] = 0;
    _ = shared.callAbiPreservingLr(proc.procEntitySlotSpawnAbi, 0x0802C3EF);
    const slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));

    const cam2 = mem.readU32(types.addr.camera_state_ptr);
    const tx2: i32 = mem.readU16(types.addr.unit_move_target);
    const ty2: i32 = mem.readU16(types.addr.unit_move_target +% 2);
    const px_x: i16 = @truncate((tx2 << 4) -% mem.readI16(cam2 +% types.CameraState.cam_px_x_off) +% 8);
    const px_y: i16 = @truncate((ty2 << 4) -% mem.readI16(cam2 +% types.CameraState.cam_px_y_off) +% 5);
    rt.r[0] = @bitCast(@as(i32, slot));
    rt.r[1] = @bitCast(@as(i32, px_x));
    rt.r[2] = @bitCast(@as(i32, px_y));
    rt.r[3] = @intCast(tx2);
    _ = shared.callAbiPreservingLr(sprite_anim.animSetProcSlotPosAbi, 0x0802C419);

    rt.r[0] = rt.r[13] +% 4;
    rt.r[1] = @bitCast(@as(i32, slot));
    _ = shared.callAbiPreservingLr(sprite_anim.animCopyVecPairToPtrAbi, 0x0802C421);

    const x_vec = mem.readU32(rt.r[13] +% 4);
    const y_vec = mem.readU32(rt.r[13] +% 8);
    const new_y = ((y_vec & 0xFFFF_0FFF) | 0x3000) & 0xFFFF_FC00 | 0x14D;
    rt.r[0] = @bitCast(@as(i32, slot));
    rt.r[1] = x_vec;
    rt.r[2] = new_y;
    _ = shared.callAbiPreservingLr(sprite_anim.animSetVecPairAbi, 0x0802C43F);

    rt.r[0] = mem.readU32(types.addr.map_battle_outcome_tiles_ptrs +% (@as(u32, effect_id) << 2));
    rt.r[1] = types.addr.vram_hud_terrain_dst;
    _ = shared.callAbiPreservingLr(hw.dispatchDmaCallbackAbi, 0x0802C44B);

    rt.r[0] = types.addr.map_battle_outcome_pal_rom;
    rt.r[1] = 0x98 << 2;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x0802C457);
}


/// Spawn map battle outcome sprite (`0x0802C368`).
pub fn spawnMapBattleOutcomeSprite() callconv(.c) void {
    if (!abi.enter(0x0802C368)) return;
    if (comptime hal.config.is_native) {
        spawnMapBattleOutcomeSpriteNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0xC;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[2] = abi.read32(0x0802C460);
            rt.r[0] = abi.read32(0x0802C464);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[7] = abi.read32(0x0802C468);
            rt.r[6] = abi.read32(0x0802C46C);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.r[3] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[6] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[3] = abi.read32(0x0802C470);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[3] = abi.read32(0x0802C474);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.r[1] = abi.read16(rt.r[6] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0802C478);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            if (!abi.call(sound.playSignedSfxAbi, 0x0802C3DB)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x0802C47C);
            rt.r[1] = abi.read32(0x0802C480);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(proc.procEntitySlotSpawnAbi, 0x0802C3EF)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(23);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            rt.r[3] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 4);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[6] = abi.read16(rt.r[6] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[6] << 4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x6);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x0802C419)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animCopyVecPairToPtrAbi, 0x0802C421)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            rt.r[0] = abi.read32(0x0802C484);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 6);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            rt.r[3] = abi.read32(0x0802C488);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.r[3] = abi.read32(0x0802C48C);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animSetVecPairAbi, 0x0802C43F)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0802C490);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(0x0802C494);
            if (!dma.copyVramCheckedCall(0x0802C44B)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0802C498);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0802C457)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Finalize combat mode summary based on `battle_ui_state.game_mode` (`0x0802C4C0`).
pub fn finalizeCombatModeSummaryNative() void {
    const ui_base = types.addr.battle_ui_state;
    const game_mode = mem.readU8(ui_base +% types.BattleUiState.game_mode_off);
    switch (game_mode) {
        0 => {
            const map_id = mem.readU8(ui_base +% types.BattleUiState.map_id_off);
            mem.writeU8(types.addr.result_summary_buf +% 0x1F, map_id -% 0x74);
            _ = shared.callAbiPreservingLr(ui.screens.uiSpawnProc3DB7CAbi, 0x0802C4EF);
        },
        1 => {
            _ = shared.callAbiPreservingLr(cutscene.cutsceneActorInitAbi, 0x0802C4F9);
            _ = shared.callAbiPreservingLr(ui.screens.uiSpawnProc3DB7CAbi, 0x0802C4EF);
        },
        2 => {
            _ = shared.callAbiPreservingLr(ui.screens.uiSpawnProc3DB7CAbi, 0x0802C4EF);
        },
        3 => {
            _ = shared.callAbiPreservingLr(ui.screens.uiSpawnProc3DB7CAbi, 0x0802C4FF);
        },
        else => {},
    }
}


/// Finalize combat mode summary (`0x0802C4C0`).
pub fn finalizeCombatModeSummary() callconv(.c) void {
    if (!abi.enter(0x0802C4C0)) return;
    if (comptime hal.config.is_native) {
        finalizeCombatModeSummaryNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[2] = abi.read32(0x0802C4D4);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(cutscene.cutsceneActorInitAbi, 0x0802C4F9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(ui.screens.uiSpawnProc3DB7CAbi, 0x0802C4EF)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(3);
            continue :blk 11;
        },
        8 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0802C4F0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x74, true);
            abi.write8(rt.r[1] +% 0x1F, @truncate(rt.r[0]));
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        12 => {
            abi.fetches(3);
            continue :blk 11;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(ui.screens.uiSpawnProc3DB7CAbi, 0x0802C4FF)) return;
            continue :blk 11;
        },
        else => unreachable,
    }
}


/// Advance turn/link state after a unit action (`0x0802C574`).
pub fn advanceAfterUnitActionNative() void {
    rt.r[0] = mem.readU8(types.addr.active_cursor_state);
    _ = shared.callAbiPreservingLr(state_mod.init.stateEntityMarkByte2DAbi, 0x0802C57F);
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = 0x11;
        rt.r[1] = 0;
        rt.r[2] = 0;
        rt.r[3] = 0;
        _ = shared.callAbiPreservingLr(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802C595);
    }
}


/// Advance after unit action (`0x0802C574`).
pub fn advanceAfterUnitAction() callconv(.c) void {
    if (!abi.enter(0x0802C574)) return;
    if (comptime hal.config.is_native) {
        advanceAfterUnitActionNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0802C598);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(state_mod.init.stateEntityMarkByte2DAbi, 0x0802C57F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802C59C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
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
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x11);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802C595)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}


/// Copy `len` bytes from `src` to `dst` (`0x0802C5E0`).
pub fn copyBytesNative(src: u32, dst: u32, len: u32) void {
    var i: u32 = 0;
    while (i < len) : (i +%= 1) {
        mem.writeU8(dst +% i, mem.readU8(src +% i));
    }
}


/// Copy `len` bytes from `src` to `dst` (`0x0802C5E0`).
pub fn copyBytes() callconv(.c) void {
    if (!abi.enter(0x0802C5E0)) return;
    if (comptime hal.config.is_native) {
        copyBytesNative(rt.r[0], rt.r[1], rt.r[2]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Return true if `ptr` points to the combat menu root proc def `0x0828_B384` (`0x0802C680`).
pub fn isCombatMenuRootProcDefNative(ptr: u32) bool {
    return ptr == types.addr.combat_menu_root_proc_def;
}


/// Check if `r0 == combat_menu_root_proc_def` (`0x0802C680`).
pub fn isCombatMenuRootProcDef() callconv(.c) void {
    if (!abi.enter(0x0802C680)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isCombatMenuRootProcDefNative(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0802C68C);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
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


/// Step combat UI blend-in proc, enabling BG0 and clearing proc once `timer_1e > 0xB` (`0x0802C76C`).
pub fn stepCombatUiBlendInProcNative(proc_ptr: u32) void {
    const timer = mem.readU16(proc_ptr +% types.ProcSlot.timer_1e_off);
    const timer_i16: i16 = @bitCast(timer);
    mem.writeU16(types.addr.ui_blend_step_1e40, @truncate(@as(u32, @bitCast(@as(i32, timer_i16) >> 1))));
    if (timer_i16 <= 0xB) {
        mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, timer +% 1);
    } else {
        const dispcnt_hi = mem.readU8(types.addr.dispcnt_shadow +% 1);
        mem.writeU8(types.addr.dispcnt_shadow +% 1, dispcnt_hi | 1);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x0802C793);
    }
}


/// Step combat UI blend-in proc (`0x0802C76C`).
pub fn stepCombatUiBlendInProc() callconv(.c) void {
    if (!abi.enter(0x0802C76C)) return;
    if (comptime hal.config.is_native) {
        stepCombatUiBlendInProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0802C794);
            rt.r[3] = abi.read16(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[1], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 17));
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuSub(null, rt.r[2], 0xB, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0802C798);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0802C79C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0802C793)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Step camera pan & cursor input while waiting in combat preview (`0x0802C7AC`).
pub fn waitCombatCameraPanAndInputProcNative() void {
    _ = shared.callAbiPreservingLr(map.cursor_fog.stepCameraTargetTowardsGoal, 0x0802C7B3);
    _ = shared.callAbiPreservingLr(map.cursor_fog.stepAiDpadCursorRepeat, 0x0802C7B7);
    _ = shared.callAbiPreservingLr(map.cursor_fog.updateCameraFollowCursor, 0x0802C7BB);
    const cam = mem.readU32(types.addr.camera_state_ptr);
    if ((mem.readU16(cam +% types.CameraState.flags_10_off) & 0xF) != 0) return;
    if ((mem.readU32(types.addr.cursor_x_px) & 0x0007_0007) != 0) return;
    const input_ptr = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    if ((mem.readU16(input_ptr +% 4) & 0xB) == 0) return;
    rt.r[0] = 0x66;
    _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x0802C7E9);
    rt.r[0] = mem.readU8(types.addr.active_proc_idx);
    _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x0802C7F1);
}


/// Wait combat camera pan and input proc (`0x0802C7AC`).
pub fn waitCombatCameraPanAndInputProc() callconv(.c) void {
    if (!abi.enter(0x0802C7AC)) return;
    if (comptime hal.config.is_native) {
        waitCombatCameraPanAndInputProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(map.cursor_fog.stepCameraTargetTowardsGoal, 0x0802C7B3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.stepAiDpadCursorRepeat, 0x0802C7B7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.updateCameraFollowCursor, 0x0802C7BB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802C7F4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read16(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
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
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0802C7F8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0802C7FC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802C800);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xB);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0802C7E9)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802C804);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0802C7F1)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Step combat UI blend-out proc, clearing window shadows and proc once `timer_1e == 0` (`0x0802C828`).
pub fn stepCombatUiBlendOutProcNative(proc_ptr: u32) void {
    const timer = mem.readU16(proc_ptr +% types.ProcSlot.timer_1e_off);
    mem.writeU16(types.addr.ui_blend_step_1e40, timer);
    if (timer != 0) {
        mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, timer -% 1);
    } else {
        _ = shared.callAbiPreservingLr(hw.clearWindowShadows, 0x0802C83D);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x0802C845);
    }
}


/// Step combat UI blend-out proc (`0x0802C828`).
pub fn stepCombatUiBlendOutProc() callconv(.c) void {
    if (!abi.enter(0x0802C828)) return;
    if (comptime hal.config.is_native) {
        stepCombatUiBlendOutProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0802C848);
            rt.r[1] = abi.read16(rt.r[2] +% 0x1E);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(hw.clearWindowShadows, 0x0802C83D)) return;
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
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802C84C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0802C845)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Sync cursor tile if camera moved since preview opened, reset battle substate (`0x0802C858`).
pub fn syncCursorAfterCombatPreviewProcNative(proc_ptr: u32) void {
    const saved_cam = mem.readU32(proc_ptr +% types.ProcSlot.param_20_off);
    const cam = mem.readU32(types.addr.camera_state_ptr);
    if (saved_cam != mem.readU32(cam +% types.CameraState.cam_px_x_off)) {
        const cam_tx: i16 = @truncate((@as(i32, mem.readI16(cam +% types.CameraState.cam_px_x_off)) >> 4) +% 7);
        const cam_ty: i16 = @truncate((@as(i32, mem.readI16(cam +% types.CameraState.cam_px_y_off)) >> 4) +% 5);
        mem.writeU16(types.addr.cursor_tile_x, @bitCast(cam_tx));
        mem.writeU16(types.addr.cursor_tile_y, @bitCast(cam_ty));
    }
    rt.r[0] = 0;
    _ = shared.callAbiPreservingLr(proc.winDialogNoopReturnAbi, 0x0802C883);
    mem.writeU16(types.addr.battle_substate, 0);
}


/// Sync cursor after combat preview proc (`0x0802C858`).
pub fn syncCursorAfterCombatPreviewProc() callconv(.c) void {
    if (!abi.enter(0x0802C858)) return;
    if (comptime hal.config.is_native) {
        syncCursorAfterCombatPreviewProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[1] = abi.read32(rt.r[0] +% 0x20);
            rt.r[0] = abi.read32(0x0802C88C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(proc.winDialogNoopReturnAbi, 0x0802C883)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0802C890);
            rt.r[3] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 20));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read16(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 20));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5, true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0802C894);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Commit active unit wait action while preserving move origin, then notify replay/link if active (`0x0802C8F4`).
pub fn finalizeMapBattleActionProcNative() void {
    unit.actions.saveUnitMoveOriginNative();
    unit.records.commitActiveUnitWaitActionNative();
    unit.actions.restoreUnitMoveOriginNative();
    const cur_idx = mem.readI16(types.addr.active_proc_idx);
    const cur_slot = shared.procSlotAddrSigned(cur_idx);
    if (mem.readI16(cur_slot +% types.ProcSlot.timer_1e_off) != 0 and
        mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0)
    {
        rt.r[0] = 4;
        rt.r[1] = mem.readU8(types.addr.selected_unit_idx);
        rt.r[2] = mem.readU8(types.addr.unload_dir_idx);
        rt.r[3] = 0;
        _ = shared.callAbiPreservingLr(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802C935);
    }
}


/// Finalize map battle action proc (`0x0802C8F4`).
pub fn finalizeMapBattleActionProc() callconv(.c) void {
    if (!abi.enter(0x0802C8F4)) return;
    if (comptime hal.config.is_native) {
        finalizeMapBattleActionProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(unit.actions.saveUnitMoveOrigin, 0x0802C8FB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(unit.records.commitActiveUnitWaitAction, 0x0802C8FF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(unit.actions.restoreUnitMoveOrigin, 0x0802C903)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x0802C938);
            rt.r[0] = abi.read32(0x0802C93C);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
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
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802C940);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0802C944);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0802C948);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802C935)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Select directional map-battle attack animation table pointer from `unit_a` toward `unit_b` (`0x0802C94C`).
pub fn selectMapBattleAttackAnimPtrNative(unit_a: u32, unit_b: u32) u32 {
    const ax: i32 = mem.readU8(unit_a +% @offsetOf(types.UnitRecord, "tile_x"));
    const bx: i32 = mem.readU8(unit_b +% @offsetOf(types.UnitRecord, "tile_x"));
    const ay: i32 = mem.readU8(unit_a +% @offsetOf(types.UnitRecord, "tile_y"));
    const by: i32 = mem.readU8(unit_b +% @offsetOf(types.UnitRecord, "tile_y"));
    const abs_dx: i32 = if (ax - bx >= 0) ax - bx else bx - ax;
    const abs_dy: i32 = if (ay - by >= 0) ay - by else by - ay;
    if (abs_dx >= abs_dy) {
        return if (ax >= bx) types.addr.map_battle_attack_anim_right else types.addr.map_battle_attack_anim_left;
    }
    return if (ay >= by) types.addr.map_battle_attack_anim_down else types.addr.map_battle_attack_anim_up;
}


/// Select map battle attack animation pointer (`0x0802C94C`).
pub fn selectMapBattleAttackAnimPtr() callconv(.c) void {
    if (!abi.enter(0x0802C94C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = selectMapBattleAttackAnimPtrNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[3] = abi.read8(rt.r[4] +% 0x2);
            rt.r[0] = abi.read8(rt.r[5] +% 0x2);
            rt.cpuSub(&rt.r[2], rt.r[3], rt.r[0], true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x3);
            rt.r[0] = abi.read8(rt.r[5] +% 0x3);
            rt.cpuSub(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[3], true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[4] = abi.read8(rt.r[4] +% 0x3);
            rt.r[5] = abi.read8(rt.r[5] +% 0x3);
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (rt.CPU_C) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.r[4] = abi.read8(rt.r[4] +% 0x2);
            rt.r[5] = abi.read8(rt.r[5] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (!rt.CPU_C) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0802C980);
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0802C988);
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0802C998);
            continue :blk 12;
        },
        11 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0802C9A4);
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}


/// Initialize map-battle HP drain proc fields and spawn map unit attack animations (`0x0802C9A8`).
pub fn initMapBattleHpDrainProcNative() void {
    const cur_idx = mem.readI16(types.addr.active_proc_idx);
    const cur_proc = shared.procSlotAddrSigned(cur_idx);
    const left_slot = mem.readU8(types.addr.combat_left_slot);
    const right_slot = mem.readU8(types.addr.combat_right_slot);
    const sum_base = types.addr.combat_side_summary_buf;

    mem.writeU16(cur_proc +% types.ProcSlot.timer_1e_off, shared.visualHpU16(mem.readU16(sum_base +% (@as(u32, left_slot) << 4) +% 0xA)));
    mem.writeU16(cur_proc +% types.ProcSlot.param_20_off, shared.visualHpU16(mem.readU16(sum_base +% (@as(u32, right_slot) << 4) +% 0xA)));
    mem.writeU16(cur_proc +% types.ProcSlot.param_22_off, shared.visualHpU16(mem.readU16(sum_base +% (@as(u32, left_slot) << 4) +% 0xC)));
    mem.writeU16(cur_proc +% types.ProcSlot.param_24_off, shared.visualHpU16(mem.readU16(sum_base +% (@as(u32, right_slot) << 4) +% 0xC)));
    mem.writeU16(cur_proc +% @offsetOf(types.ProcSlot, "state38"), 0x1E);

    const unit_list = mem.unitListBase();
    const left_unit_idx = mem.readU32(cur_proc +% 0x28 +% (@as(u32, left_slot) << 2));
    const right_unit_idx = mem.readU32(cur_proc +% 0x28 +% (@as(u32, right_slot) << 2));
    const left_unit = unit_list +% left_unit_idx *% @as(u32, types.unit_record_stride);
    const right_unit = unit_list +% right_unit_idx *% @as(u32, types.unit_record_stride);

    rt.r[0] = types.addr.map_battle_unit_anim_proc_def;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x0802CB1D);
    const anim_proc_idx: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    mem.writeU32(cur_proc +% 0x28 +% ((@as(u32, left_slot) +% 2) << 2), @bitCast(@as(i32, anim_proc_idx)));

    rt.r[0] = right_unit;
    _ = shared.callAbiPreservingLr(turn.missions.bindUnitToAnimSlot, 0x0802CB3F);
    const anim_obj_idx: i16 = @truncate(@as(i32, @bitCast(rt.r[0])));
    mem.writeU32(cur_proc +% 0x28 +% ((@as(u32, right_slot) +% 2) << 2), @bitCast(@as(i32, anim_obj_idx)));

    _ = shared.callAbiPreservingLr(map.cursor_fog.refreshMapFogAndDisplay, 0x0802CB61);

    const left_anim_arg = mem.readI16(cur_proc +% 0x28 +% ((@as(u32, left_slot) +% 2) << 2));
    const left_anim_ptr = selectMapBattleAttackAnimPtrNative(left_unit, right_unit);
    rt.r[0] = @bitCast(@as(i32, left_anim_arg));
    rt.r[1] = left_anim_ptr;
    _ = shared.callAbiPreservingLr(turn.missions.bindBattleUnitAnimSlot, 0x0802CB89);

    const right_anim_arg = mem.readI16(cur_proc +% 0x28 +% ((@as(u32, right_slot) +% 2) << 2));
    const right_anim_ptr = selectMapBattleAttackAnimPtrNative(right_unit, left_unit);
    rt.r[0] = @bitCast(@as(i32, right_anim_arg));
    rt.r[1] = right_anim_ptr;
    _ = shared.callAbiPreservingLr(turn.missions.bindBattleUnitAnimSlot, 0x0802CBB5);
}


/// Initialize map battle HP drain proc (`0x0802C9A8`).
pub fn initMapBattleHpDrainProc() callconv(.c) void {
    if (!abi.enter(0x0802C9A8)) return;
    if (comptime hal.config.is_native) {
        initMapBattleHpDrainProcNative();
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
            rt.r[2] = abi.read32(0x0802C9E4);
            rt.r[0] = abi.read32(0x0802C9E8);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(0x0802C9EC);
            rt.r[1] = abi.read32(0x0802C9F0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x0802C9DF)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(20);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0802CA28);
            rt.r[0] = abi.read32(0x0802CA2C);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(0x0802CA30);
            rt.r[1] = abi.read32(0x0802CA34);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x0802CA25)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(20);
            abi.write16(rt.r[4] +% 0x20, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0802CA6C);
            rt.r[0] = abi.read32(0x0802CA70);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(0x0802CA74);
            rt.r[1] = abi.read32(0x0802CA78);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x0802CA69)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(20);
            abi.write16(rt.r[4] +% 0x22, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0802CAB0);
            rt.r[0] = abi.read32(0x0802CAB4);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(0x0802CAB8);
            rt.r[1] = abi.read32(0x0802CABC);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x0802CAAD)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 16;
        },
        15 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 16;
        },
        16 => {
            abi.fetches(47);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[0]));
            rt.r[6] = abi.read32(0x0802CBC4);
            rt.r[5] = abi.read32(0x0802CBC8);
            rt.r[9] = rt.r[5];
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[1]));
            rt.r[3] = abi.read32(0x0802CBCC);
            rt.r[4] = abi.read32(0x0802CBD0);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.r[3] = abi.read32(rt.r[3] +% 0x0);
            rt.r[8] = rt.r[3];
            rt.r[5] +%= rt.r[8];
            rt.r[3] = abi.read32(0x0802CBD4);
            rt.r[10] = rt.r[3];
            rt.r[7] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[8] +%= rt.r[0];
            rt.r[0] = abi.read32(0x0802CBD8);
            if (!proc.allocProcSlotCall(0x0802CB1D)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(19);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[1] +% rt.r[7]));
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[8];
            if (!abi.call(turn.missions.bindUnitToAnimSlot, 0x0802CB3F)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(19);
            rt.r[1] = rt.r[10];
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x0802CB61)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(18);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[1] +% rt.r[7]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            if (!abi.call(selectMapBattleAttackAnimPtr, 0x0802CB81)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(turn.missions.bindBattleUnitAnimSlot, 0x0802CB89)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(20);
            rt.r[0] = rt.r[10];
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[3] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(selectMapBattleAttackAnimPtr, 0x0802CBAD)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(turn.missions.bindBattleUnitAnimSlot, 0x0802CBB5)) return;
            continue :blk 23;
        },
        23 => {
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
        else => unreachable,
    }
}


/// Step map-battle visual HP drain proc (`0x0802CD38`).
pub fn stepMapBattleHpDrainProcNative() void {
    _ = shared.callAbiPreservingLr(unit.overlay.unitQueueBattlePairMarkersAbi, 0x0802CD3F);
    const cur_idx = mem.readI16(types.addr.active_proc_idx);
    const cur_proc = shared.procSlotAddrSigned(cur_idx);
    const next_state: i16 = mem.readI16(cur_proc +% @offsetOf(types.ProcSlot, "state38")) -% 1;
    mem.writeU16(cur_proc +% @offsetOf(types.ProcSlot, "state38"), @bitCast(next_state));
    if (next_state != -1) return;

    mem.writeU16(cur_proc +% @offsetOf(types.ProcSlot, "state38"), 0xA);
    const left_cur = mem.readU16(cur_proc +% types.ProcSlot.timer_1e_off);
    const left_target = mem.readU16(cur_proc +% types.ProcSlot.param_22_off);
    if (left_cur != left_target) {
        mem.writeU16(cur_proc +% types.ProcSlot.timer_1e_off, left_cur -% 1);
    }
    const right_cur = mem.readU16(cur_proc +% types.ProcSlot.param_20_off);
    const right_target = mem.readU16(cur_proc +% types.ProcSlot.param_24_off);
    if (right_cur != right_target) {
        mem.writeU16(cur_proc +% types.ProcSlot.param_20_off, right_cur -% 1);
    }
    if (mem.readU16(cur_proc +% types.ProcSlot.timer_1e_off) == mem.readU16(cur_proc +% types.ProcSlot.param_22_off) and
        mem.readU16(cur_proc +% types.ProcSlot.param_20_off) == mem.readU16(cur_proc +% types.ProcSlot.param_24_off))
    {
        mem.writeU16(cur_proc +% @offsetOf(types.ProcSlot, "state38"), 0x1E);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x0802CDC7);
    }
}


/// Step map battle HP drain proc (`0x0802CD38`).
pub fn stepMapBattleHpDrainProc() callconv(.c) void {
    if (!abi.enter(0x0802CD38)) return;
    if (comptime hal.config.is_native) {
        stepMapBattleHpDrainProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            if (!abi.call(unit.overlay.unitQueueBattlePairMarkersAbi, 0x0802CD3F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(0x0802CDCC);
            rt.r[3] = abi.read32(0x0802CDD0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x38);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x1E);
            rt.r[4] = abi.read16(rt.r[1] +% 0x22);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x20);
            rt.r[4] = abi.read16(rt.r[1] +% 0x24);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x1E);
            rt.r[2] = abi.read16(rt.r[1] +% 0x22);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[4] = abi.read16(rt.r[1] +% 0x20);
            rt.r[5] = abi.read16(rt.r[1] +% 0x24);
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.write16(rt.r[1] +% 0x38, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            if (!proc.clearProcSlotCall(0x0802CDC7)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Finish map battle proc: release unit anim, reveal vision, commit wait/combat outcome, advance turn (`0x0802CDD4`).
pub fn finishMapBattleProcNative() void {
    _ = shared.callAbiPreservingLr(unit.overlay.unitQueueBattlePairMarkersAbi, 0x0802CDDB);
    const cur_idx = mem.readI16(types.addr.active_proc_idx);
    const cur_proc = shared.procSlotAddrSigned(cur_idx);
    const next_state: i16 = mem.readI16(cur_proc +% @offsetOf(types.ProcSlot, "state38")) -% 1;
    mem.writeU16(cur_proc +% @offsetOf(types.ProcSlot, "state38"), @bitCast(next_state));
    if (next_state != -1) return;

    const right_slot = mem.readU8(types.addr.combat_right_slot);
    const anim_arg = mem.readI16(cur_proc +% 0x28 +% ((@as(u32, right_slot) +% 2) << 2));
    rt.r[0] = @bitCast(@as(i32, anim_arg));
    _ = shared.callAbiPreservingLr(turn.missions.releaseUnitAnimSlotAndUnlock, 0x0802CE1D);

    const right_slot2 = mem.readU8(types.addr.combat_right_slot);
    rt.r[0] = mem.readU8(cur_proc +% 0x28 +% (@as(u32, right_slot2) << 2));
    _ = shared.callAbiPreservingLr(map.cursor_fog.revealUnitAndAddVision, 0x0802CE35);

    _ = shared.callAbiPreservingLr(unit.records.commitActiveUnitWaitAction, 0x0802CE39);
    _ = shared.callAbiPreservingLr(facade.damage.commitCombatOutcome, 0x0802CE3D);
    _ = shared.callAbiPreservingLr(map.cursor_fog.refreshMapFogAndDisplay, 0x0802CE41);

    mem.writeU8(types.addr.action_menu_done_flag, 1);
    _ = shared.callAbiPreservingLr(turn.phase_ui.turnDecrementRefLockAbi, 0x0802CE4B);

    rt.r[0] = mem.readU8(types.addr.active_proc_idx);
    _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x0802CE51);
}


/// Finish map battle proc (`0x0802CDD4`).
pub fn finishMapBattleProc() callconv(.c) void {
    if (!abi.enter(0x0802CDD4)) return;
    if (comptime hal.config.is_native) {
        finishMapBattleProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            if (!abi.call(unit.overlay.unitQueueBattlePairMarkersAbi, 0x0802CDDB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(19);
            rt.r[4] = abi.read32(0x0802CE58);
            rt.r[6] = abi.read32(0x0802CE5C);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x38);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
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
            abi.fetches(18);
            rt.r[5] = abi.read32(0x0802CE60);
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x28, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(turn.missions.releaseUnitAnimSlotAndUnlock, 0x0802CE1D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 2);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(map.cursor_fog.revealUnitAndAddVision, 0x0802CE35)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(unit.records.commitActiveUnitWaitAction, 0x0802CE39)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(facade.damage.commitCombatOutcome, 0x0802CE3D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x0802CE41)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0802CE64);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(turn.phase_ui.turnDecrementRefLockAbi, 0x0802CE4B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            if (!proc.clearProcSlotCall(0x0802CE51)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}


/// Return `1` if `unit_a` is ordered right-side (`tile_x` greater, or tied `tile_x` with higher army `hq_x`), else `0` (`0x0802CE68`).
pub fn isUnitOrderedBeforeInBattleSceneNative(unit_a: u32, unit_b: u32) u8 {
    const ax = mem.readU8(unit_a +% @offsetOf(types.UnitRecord, "tile_x"));
    const bx = mem.readU8(unit_b +% @offsetOf(types.UnitRecord, "tile_x"));
    if (ax > bx) return 1;
    if (ax < bx) return 0;

    const unit_list = mem.unitListBase();
    const entity_base = mem.entityTableBase();
    const slot_a = types.UnitRecord.armySlotFromUnitOffset(unit_a -% unit_list);
    const slot_b = types.UnitRecord.armySlotFromUnitOffset(unit_b -% unit_list);
    const hq_x_a = mem.readU8(mem.entitySlotAddr(entity_base, slot_a) +% types.UnitEntity.hq_x_off);
    const hq_x_b = mem.readU8(mem.entitySlotAddr(entity_base, slot_b) +% types.UnitEntity.hq_x_off);
    return @intFromBool(hq_x_a > hq_x_b);
}


/// Compare battle scene side ordering for `(unit_a, unit_b)` (`0x0802CE68`).
pub fn isUnitOrderedBeforeInBattleScene() callconv(.c) void {
    if (!abi.enter(0x0802CE68)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isUnitOrderedBeforeInBattleSceneNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x2);
            rt.r[0] = abi.read8(rt.r[6] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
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
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(40);
            rt.r[0] = abi.read32(0x0802CECC);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[3], true);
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
            rt.r[1] = abi.read32(0x0802CED0);
            rt.r[5] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x68);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[4]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x91, true);
            rt.cpuSub(&rt.r[3], rt.r[6], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x91, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Launch combat resolution: silo/ammo wait (`target_unit_idx == 0`) or full combat sim + CO meter + battle proc (`0x0802CF04`).
pub fn launchCombatResolutionNative(target_unit_idx: u8, proc_timer: u8) void {
    const unit_list = mem.unitListBase();
    const target_ptr = mem.unitRecordAddr(unit_list, target_unit_idx);
    const active_ptr = mem.readU32(types.addr.active_unit_ptr);
    const atk_army: u8 = @truncate(types.UnitRecord.armySlotFromUnitOffset(active_ptr -% unit_list));
    const def_army: u8 = @truncate(types.UnitRecord.armySlotFromUnitOffset(target_ptr -% unit_list));

    if (target_unit_idx == 0) {
        const hp_state = mem.readU16(active_ptr +% @offsetOf(types.UnitRecord, "hp_flags"));
        const new_ammo = (types.UnitRecord.primaryAmmo(hp_state) -% 1) & 0xF;
        mem.writeU16(active_ptr +% @offsetOf(types.UnitRecord, "hp_flags"), (hp_state & 0xF87F) | (@as(u16, new_ammo) << 7));
        mem.writeU8(types.addr.action_menu_done_flag, 1);
        unit.records.commitActiveUnitWaitActionNative();
        return;
    }

    mem.writeU32(types.addr.action_cmd_packet_buf +% 8, mem.readU32(types.addr.rng_seed));
    const sel_idx = mem.readU8(types.addr.selected_unit_idx);
    facade.damage.simulateCombatNative(@as(i16, sel_idx), @as(i16, target_unit_idx), types.addr.unit_move_target);

    const left_slot = isUnitOrderedBeforeInBattleSceneNative(mem.readU32(types.addr.active_unit_ptr), target_ptr);
    const right_slot: u8 = 1 -% left_slot;
    mem.writeU8(types.addr.combat_left_slot, left_slot);
    mem.writeU8(types.addr.combat_right_slot, right_slot);
    mem.writeU16(types.addr.combat_side_active_flag, left_slot);

    const entity_base = mem.entityTableBase();
    const atk_ent = mem.entitySlotAddr(entity_base, atk_army);
    const def_ent = mem.entitySlotAddr(entity_base, def_army);
    const sum_base = types.addr.combat_side_summary_buf;
    const left_buf = sum_base +% (@as(u32, left_slot) << 4);
    const right_buf = sum_base +% (@as(u32, right_slot) << 4);
    const atk_ctx = types.addr.battle_ctx_attacker;
    const def_ctx = types.addr.battle_ctx_defender;
    const cur_active_ptr = mem.readU32(types.addr.active_unit_ptr);

    mem.writeU16(left_buf +% 0x00, mem.readU8(atk_ent +% @offsetOf(types.UnitEntity, "army_id")) -% 1);
    mem.writeU16(right_buf +% 0x00, mem.readU8(def_ent +% @offsetOf(types.UnitEntity, "army_id")) -% 1);

    mem.writeU16(left_buf +% 0x02, mem.readU8(types.addr.combat_scene_unit_gfx_table +% mem.readU8(cur_active_ptr)));
    mem.writeU16(right_buf +% 0x02, mem.readU8(types.addr.combat_scene_unit_gfx_table +% mem.readU8(target_ptr)));

    const atk_wep = mem.readI16(atk_ctx +% @offsetOf(types.BattleSideCtx, "weapon_used"));
    const def_wep = mem.readI16(def_ctx +% @offsetOf(types.BattleSideCtx, "weapon_used"));
    mem.writeU16(left_buf +% 0x04, mem.readU8(@bitCast(@as(i32, @bitCast(types.addr.combat_scene_weapon_gfx_table)) +% atk_wep)));
    mem.writeU16(right_buf +% 0x04, mem.readU8(@bitCast(@as(i32, @bitCast(types.addr.combat_scene_weapon_gfx_table)) +% def_wep)));

    mem.writeU16(left_buf +% 0x06, mem.readU16(atk_ctx +% @offsetOf(types.BattleSideCtx, "terrain_id")));
    mem.writeU16(right_buf +% 0x06, mem.readU16(def_ctx +% @offsetOf(types.BattleSideCtx, "terrain_id")));

    mem.writeU16(left_buf +% 0x08, mem.readU8(atk_ent +% types.UnitEntity.co_id_off));
    mem.writeU16(right_buf +% 0x08, mem.readU8(def_ent +% types.UnitEntity.co_id_off));

    mem.writeU16(left_buf +% 0x0A, mem.readU8(cur_active_ptr +% @offsetOf(types.UnitRecord, "hp_flags")) & 0x7F);
    mem.writeU16(right_buf +% 0x0A, mem.readU8(target_ptr +% @offsetOf(types.UnitRecord, "hp_flags")) & 0x7F);

    mem.writeU16(left_buf +% 0x0C, mem.readU16(atk_ctx +% @offsetOf(types.BattleSideCtx, "remaining_hp")));
    mem.writeU16(right_buf +% 0x0C, mem.readU16(def_ctx +% @offsetOf(types.BattleSideCtx, "remaining_hp")));

    mem.writeU16(left_buf +% 0x0E, mem.readU16(atk_ctx +% @offsetOf(types.BattleSideCtx, "terrain_stars")));
    mem.writeU16(right_buf +% 0x0E, mem.readU16(def_ctx +% @offsetOf(types.BattleSideCtx, "terrain_stars")));

    mem.writeU32(types.addr.combat_side_unit_ptrs +% (@as(u32, left_slot) << 2), cur_active_ptr);
    mem.writeU32(types.addr.combat_side_unit_ptrs +% (@as(u32, right_slot) << 2), target_ptr);

    mem.writeU16(types.addr.combat_scene_weather, mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off));

    const def_cost = shared.computeUnitCoAdjustedCost(target_ptr, def_army);
    const atk_cost = shared.computeUnitCoAdjustedCost(cur_active_ptr, atk_army);
    const atk_lost = shared.computeCombatHpLostVisual(cur_active_ptr, mem.readI16(atk_ctx +% @offsetOf(types.BattleSideCtx, "remaining_hp")));
    const def_lost = shared.computeCombatHpLostVisual(target_ptr, mem.readI16(def_ctx +% @offsetOf(types.BattleSideCtx, "remaining_hp")));

    const atk_own = atk_cost *% atk_lost;
    const def_dealt_raw = def_cost *% def_lost;
    const def_dealt_quarter: i32 = (if (def_dealt_raw < 0) def_dealt_raw +% 3 else def_dealt_raw) >> 2;
    co.addCoPowerMeterNative(atk_army, atk_own +% def_dealt_quarter);

    const def_own = def_cost *% def_lost;
    const atk_dealt_raw = atk_cost *% atk_lost;
    const atk_dealt_quarter: i32 = (if (atk_dealt_raw < 0) atk_dealt_raw +% 3 else atk_dealt_raw) >> 2;
    co.addCoPowerMeterNative(def_army, def_own +% atk_dealt_quarter);

    var anim_mode = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.mode_flag_09_off);
    if (anim_mode == 3) {
        const cursor_army = mem.readU16(types.addr.active_cursor_state);
        const ctrl = mem.readU8(mem.entitySlotAddr(entity_base, cursor_army) +% @offsetOf(types.UnitEntity, "controller_type"));
        anim_mode = if (ctrl == 1) 2 else 0;
    }

    _ = shared.callAbiPreservingLr(facade.scene_ui.battleCommitDisplayWindowRegsAbi, if (anim_mode == 0) 0x0802D605 else 0x0802D5CF);
    rt.r[0] = if (anim_mode == 0) types.addr.map_battle_proc_def else types.addr.anim_battle_proc_def;
    rt.r[1] = 0;
    _ = shared.callAbiPreservingLr(proc.procSpawnRootAbi, if (anim_mode == 0) 0x0802D60D else 0x0802D5D7);
    const spawned_idx: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    const spawned_slot = shared.procSlotAddrSigned(spawned_idx);
    mem.writeU16(spawned_slot +% types.ProcSlot.timer_1e_off, proc_timer);
    _ = shared.callAbiPreservingLr(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802D625);
}


/// Launch combat resolution (`0x0802CF04`).
pub fn launchCombatResolution() callconv(.c) void {
    if (!abi.enter(0x0802CF04)) return;
    if (comptime hal.config.is_native) {
        launchCombatResolutionNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(56);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0802CF94);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[4] = abi.read32(0x0802CF98);
            rt.r[8] = rt.r[4];
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[4], rt.r[2], true);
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
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[6] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(&rt.r[2], rt.r[6], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0802D184);
            rt.r[0] = abi.read32(0x0802D188);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(0x0802D18C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0802D190);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(facade.scene_ui.battleSimulateCombatPairBAbi, 0x0802CFB9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(18);
            rt.r[2] = abi.read16(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[2] << 21);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 28);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.r[0] = abi.read32(0x0802CF9C);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[4] +% 0x4, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0802CFA0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(unit.records.commitActiveUnitWaitAction, 0x0802CF91)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[5] = abi.read32(0x0802D194);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(isUnitOrderedBeforeInBattleScene, 0x0802CFC5)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(217);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(0x0802D198);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0802D19C);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x0802D1A0);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read32(0x0802D1A4);
            rt.r[7] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x68);
            rt.r[10] = rt.r[6];
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x0802D198);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[6] = abi.read32(rt.r[13] +% 0xC);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[9] = rt.r[2];
            rt.r[1] = abi.read32(0x0802D1A8);
            rt.r[2] = rt.r[8];
            rt.r[6] = abi.read32(rt.r[2] +% 0x0);
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0802D198);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[8] = rt.r[1];
            rt.r[3] = abi.read32(0x0802D1AC);
            rt.r[1] = abi.read32(0x0802D1B0);
            rt.r[12] = rt.r[1];
            abi.setRegNz(&rt.r[0], 0x18);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0802D198);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.r[8] = rt.r[1];
            rt.r[8] +%= rt.r[2];
            rt.r[2] = abi.read32(0x0802D1B4);
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[1], 0x18);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[8];
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x6, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = rt.r[12];
            rt.r[1] = abi.read16(rt.r[3] +% 0x4);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0802D198);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = rt.r[9];
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[0] << 4);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[8] = rt.r[1];
            rt.r[3] +%= rt.r[8];
            rt.r[0] = abi.read32(0x0802D1B8);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[6], rt.r[2], true);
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
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0802D198);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[0] << 4);
            rt.r[3] +%= rt.r[8];
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(&rt.r[2], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xA, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[3] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0802D198);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            rt.r[2] = abi.read8(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = rt.r[12];
            rt.r[1] = abi.read16(rt.r[3] +% 0x8);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0802D198);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = rt.r[9];
            rt.r[1] = abi.read16(rt.r[2] +% 0x8);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xE, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = rt.r[12];
            rt.r[1] = abi.read16(rt.r[2] +% 0x6);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = abi.read32(0x0802D198);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[4] = rt.r[9];
            rt.r[1] = abi.read16(rt.r[4] +% 0x6);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0802D1BC);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[6]);
            rt.r[6] = abi.read32(0x0802D198);
            rt.r[6] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[1] = abi.read32(0x0802D1C0);
            rt.r[0] = abi.read32(0x0802D1C4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read8(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(10);
            rt.r[13] +%= 0x14;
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
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x0802D17F)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x1, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(25);
            rt.r[2] = abi.read32(0x0802D208);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x18);
            rt.r[5] = abi.read32(0x0802D20C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(0x0802D210);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[3] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[3] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0802D214);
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
            abi.fetches(23);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[0], true);
            rt.r[4] = abi.read32(0x0802D258);
            rt.r[0] = abi.read32(0x0802D25C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[0] << 7);
            rt.r[0] = abi.read32(0x0802D260);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 16;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 16;
        },
        16 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x0802D279)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(10);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x0802D298);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x0802D295)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 21;
        },
        20 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x1, true);
            continue :blk 21;
        },
        21 => {
            abi.fetches(26);
            rt.r[2] = abi.read32(0x0802D2DC);
            rt.r[0] = abi.read32(0x0802D2E0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x18);
            rt.r[7] = abi.read32(0x0802D2E4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(0x0802D2E8);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[3] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0802D2EC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 24;
        },
        23 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 24;
        },
        24 => {
            abi.fetches(23);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[0], true);
            rt.r[4] = abi.read32(0x0802D330);
            rt.r[0] = abi.read32(0x0802D334);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[0] << 7);
            rt.r[0] = abi.read32(0x0802D338);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 27;
        },
        26 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 27;
        },
        27 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x0802D351)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0802D36C);
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x0802D365)) return;
            continue :blk 31;
        },
        30 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[5]);
            continue :blk 32;
        },
        31 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            continue :blk 32;
        },
        32 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0802D390);
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x0802D385)) return;
            continue :blk 35;
        },
        34 => {
            abi.fetches(4);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            continue :blk 36;
        },
        35 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x1, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            continue :blk 36;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        37 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 38;
        },
        38 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            if (!abi.call(co.addCoPowerMeter, 0x0802D3A9)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802D3C8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        40 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x0802D3C3)) return;
            continue :blk 42;
        },
        41 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[9] = rt.r[4];
            continue :blk 43;
        },
        42 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[9] = rt.r[0];
            continue :blk 43;
        },
        43 => {
            abi.fetches(26);
            rt.r[2] = abi.read32(0x0802D410);
            rt.r[0] = abi.read32(0x0802D414);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x18);
            rt.r[5] = abi.read32(0x0802D418);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(0x0802D41C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[6] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[3] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0802D420);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        44 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            continue :blk 46;
        },
        45 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[6], 0x92);
            abi.setRegNz(&rt.r[6], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[6], true);
            continue :blk 46;
        },
        46 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[0], true);
            rt.r[4] = abi.read32(0x0802D464);
            rt.r[0] = abi.read32(0x0802D468);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[6] << 7);
            rt.r[0] = abi.read32(0x0802D46C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        47 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 49;
        },
        48 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 49;
        },
        49 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x0802D485)) return;
            continue :blk 50;
        },
        50 => {
            abi.fetches(9);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read8(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        51 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x0802D49F)) return;
            continue :blk 53;
        },
        52 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 54;
        },
        53 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x1, true);
            continue :blk 54;
        },
        54 => {
            abi.fetches(28);
            rt.r[2] = abi.read32(0x0802D4E8);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[6] = abi.read16(rt.r[0] +% 0x18);
            rt.r[4] = abi.read32(0x0802D4EC);
            rt.r[8] = rt.r[4];
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[3] = abi.read32(0x0802D4F0);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[4] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0802D4F4);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.r[10] = rt.r[0];
            rt.r[7] = rt.r[8];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        55 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            continue :blk 57;
        },
        56 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x92);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            continue :blk 57;
        },
        57 => {
            abi.fetches(21);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[3] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[3], rt.r[6] << 7);
            rt.r[6] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[6] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        58 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            continue :blk 60;
        },
        59 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            continue :blk 60;
        },
        60 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x0802D549)) return;
            continue :blk 61;
        },
        61 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0802D564);
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 63;
            }
            continue :blk 62;
        },
        62 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x0802D55D)) return;
            continue :blk 64;
        },
        63 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[5]);
            continue :blk 65;
        },
        64 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            continue :blk 65;
        },
        65 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0802D58C);
            abi.setRegNz(&rt.r[6], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[6]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        66 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x0802D57D)) return;
            continue :blk 68;
        },
        67 => {
            abi.fetches(5);
            rt.r[6] = abi.read32(rt.r[13] +% 0x10);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            continue :blk 69;
        },
        68 => {
            abi.fetches(9);
            rt.r[1] = rt.r[9];
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            continue :blk 69;
        },
        69 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 71;
            }
            continue :blk 70;
        },
        70 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 71;
        },
        71 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            if (!abi.call(co.addCoPowerMeter, 0x0802D5A7)) return;
            continue :blk 72;
        },
        72 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802D5EC);
            rt.r[1] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 74;
            }
            continue :blk 73;
        },
        73 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0802D5F0);
            rt.r[0] = abi.read32(0x0802D5F4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 74;
            }
            continue :blk 75;
        },
        74 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 77;
            }
            continue :blk 76;
        },
        75 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x2);
            continue :blk 74;
        },
        76 => {
            abi.fetches(4);
            if (!abi.call(facade.scene_ui.battleCommitDisplayWindowRegsAbi, 0x0802D5CF)) return;
            continue :blk 78;
        },
        77 => {
            abi.fetches(4);
            if (!abi.call(facade.scene_ui.battleCommitDisplayWindowRegsAbi, 0x0802D605)) return;
            continue :blk 79;
        },
        78 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802D5F8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.procSpawnRootAbi, 0x0802D5D7)) return;
            continue :blk 80;
        },
        79 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802D634);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.procSpawnRootAbi, 0x0802D60D)) return;
            continue :blk 81;
        },
        80 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.r[2] = abi.read32(0x0802D5FC);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 82;
        },
        81 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.r[2] = abi.read32(0x0802D638);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = rt.r[13];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[2]));
            continue :blk 82;
        },
        82 => {
            abi.fetches(4);
            if (!abi.call(state_mod.init.stateIncrTurnSubCounterAAbi, 0x0802D625)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
}


/// Wait for combat/target/CO-power procs to finish, then resume action or open next menu (`0x0802D63C`).
pub fn waitCombatAndResumeActionProcNative() void {
    rt.r[0] = types.addr.attack_target_cursor_proc_def;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x0802D645);
    const s0: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (s0 != -1) return;

    rt.r[0] = types.addr.free_target_cursor_proc_def;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x0802D657);
    const s1: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (s1 != s0) return;

    rt.r[0] = types.addr.co_power_wait_proc_def;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x0802D665);
    const s2: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (s2 != s1) return;

    const dir = mem.readI16(types.addr.unload_dir_idx);
    if (dir < 0) {
        _ = shared.callAbiPreservingLr(turn.phase_ui.turnDecrementRefLockAbi, 0x0802D67D);
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
        _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x0802D687);
        facade.preview.openUnitActionMenuNative();
    } else {
        rt.r[0] = @as(u8, @truncate(@as(u16, @bitCast(dir))));
        _ = shared.callAbiPreservingLr(ui.legacy_wrap_2.func_08026140, 0x0802D6A9);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x0802D6B1);
    }
}


/// Wait combat and resume action proc (`0x0802D63C`).
pub fn waitCombatAndResumeActionProc() callconv(.c) void {
    if (!abi.enter(0x0802D63C)) return;
    if (comptime hal.config.is_native) {
        waitCombatAndResumeActionProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x0802D68C);
            if (!proc.allocProcSlotCall(0x0802D645)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0802D690);
            if (!proc.allocProcSlotCall(0x0802D657)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0802D694);
            if (!proc.allocProcSlotCall(0x0802D665)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0802D698);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(turn.phase_ui.turnDecrementRefLockAbi, 0x0802D67D)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(ui.legacy_wrap_2.func_08026140, 0x0802D6A9)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802D69C);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(proc.procSlotReleaseAbi, 0x0802D687)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802D6B8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0802D6B1)) return;
            continue :blk 3;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(facade.preview.openUnitActionMenu, 0x0802D68B)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Return `0` when neither map-battle (`0x0828_B504`) nor anim-battle (`0x0828_B48C`) proc is active, else `1` (`0x0802D6BC`).
pub fn isNoCombatAnimationProcActiveNative() u8 {
    rt.r[0] = types.addr.map_battle_proc_def;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x0802D6C5);
    const slot_a: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (slot_a != -1) return 1;

    rt.r[0] = types.addr.anim_battle_proc_def;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x0802D6D7);
    const slot_b: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    return if (slot_b != slot_a) 1 else 0;
}


/// Check if combat animation proc is active (`0x0802D6BC`).
pub fn isNoCombatAnimationProcActive() callconv(.c) void {
    if (!abi.enter(0x0802D6BC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isNoCombatAnimationProcActiveNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x0802D6E4);
            if (!proc.allocProcSlotCall(0x0802D6C5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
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
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0802D6E8);
            if (!proc.allocProcSlotCall(0x0802D6D7)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Return `0` when `battle_ui_state.game_mode == 3`, else `1` (`0x0802D768`).
pub fn menuIsNotMode3Native() u8 {
    return if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.game_mode_off) == 3) 0 else 1;
}


/// Menu predicate: `game_mode != 3` (`0x0802D768`).
pub fn menuIsNotMode3() callconv(.c) void {
    if (!abi.enter(0x0802D768)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuIsNotMode3Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802D774);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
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


/// Return `1` when `tile_info_table[map_id].u16_1E <= 1`, else `0` (`0x0802D77C`).
pub fn menuIsPredeployedOrNoShopMapNative() u8 {
    return if (shared.readCurrentMapParam1E() <= 1) 1 else 0;
}


/// Menu predicate: `tile_info[map_id].u16_1E <= 1` (`0x0802D77C`).
pub fn menuIsPredeployedOrNoShopMap() callconv(.c) void {
    if (!abi.enter(0x0802D77C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuIsPredeployedOrNoShopMapNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0802D794);
            rt.r[1] = abi.read32(0x0802D798);
            rt.r[3] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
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


/// Return `0` when `battle_ui_state.skip_fuel == 0`, else `1` (`0x0802D7A0`).
pub fn menuIsSkipFuelEnabledNative() u8 {
    return if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) == 0) 0 else 1;
}


/// Menu predicate: `skip_fuel != 0` (`0x0802D7A0`).
pub fn menuIsSkipFuelEnabled() callconv(.c) void {
    if (!abi.enter(0x0802D7A0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuIsSkipFuelEnabledNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802D7B0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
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


/// Return `0` when `battle_ui_state.skip_fuel == 0`, else `1` (`0x0802D7B8`).
pub fn menuIsSkipFuelGuardNative() u8 {
    return if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) == 0) 0 else 1;
}


/// Menu predicate guard: `skip_fuel != 0` (`0x0802D7B8`).
pub fn menuIsSkipFuelGuard() callconv(.c) void {
    if (!abi.enter(0x0802D7B8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuIsSkipFuelGuardNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802D7C8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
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


/// Return `1` when `battle_ui_state.map_id == 0x74`, else `0` (`0x0802D7D0`).
pub fn menuIsMapId0x74Native() u8 {
    return if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off) == 0x74) 1 else 0;
}


/// Menu predicate: `map_id == 0x74` (`0x0802D7D0`).
pub fn menuIsMapId0x74() callconv(.c) void {
    if (!abi.enter(0x0802D7D0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuIsMapId0x74Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802D7DC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x74, true);
            if (rt.CPU_Z) {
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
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


/// Return `1` when `tile_info_table[map_id].u16_1E == 0`, else `0` (`0x0802D7E4`).
pub fn menuIsMapParam1EZeroNative() u8 {
    return if (shared.readCurrentMapParam1E() == 0) 1 else 0;
}


/// Menu predicate: `tile_info[map_id].u16_1E == 0` (`0x0802D7E4`).
pub fn menuIsMapParam1EZero() callconv(.c) void {
    if (!abi.enter(0x0802D7E4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuIsMapParam1EZeroNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0802D7FC);
            rt.r[1] = abi.read32(0x0802D800);
            rt.r[3] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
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
            abi.fetches(3);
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


/// Return `1` when `map_id == 0x74` or `skip_fuel != 0`, else `0` (`0x0802D808`).
pub fn menuCanShowSaveOrSuspendNative() u8 {
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off) == 0x74) return 1;
    return if (menuIsSkipFuelEnabledNative() == 0) 0 else 1;
}


/// Menu predicate: hide save/suspend on map `0x74` or `skip_fuel != 0` (`0x0802D808`).
pub fn menuCanShowSaveOrSuspend() callconv(.c) void {
    if (!abi.enter(0x0802D808)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanShowSaveOrSuspendNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0802D820);
            rt.r[0] = abi.read8(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x74, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(menuIsSkipFuelEnabled, 0x0802D817)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Return `1` when `skip_fuel == 1`, `tile_info[map_id].u16_1E == 0`, or `mode_flag_09 == 0`, else `0` (`0x0802D82C`).
pub fn menuCanShowAnimOption0Native() u8 {
    if (menuIsSkipFuelEnabledNative() == 1) return 1;
    if (menuIsMapParam1EZeroNative() != 0) return 1;
    return if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.mode_flag_09_off) == 0) 1 else 0;
}


/// Menu predicate: anim option 0 visibility (`0x0802D82C`).
pub fn menuCanShowAnimOption0() callconv(.c) void {
    if (!abi.enter(0x0802D82C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanShowAnimOption0Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(menuIsSkipFuelEnabled, 0x0802D833)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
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
            if (!abi.call(menuIsMapParam1EZero, 0x0802D83F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802D850);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Return `0` only when `skip_fuel != 1`, `tile_info[map_id].u16_1E != 0`, and `mode_flag_09 == 0`, else `1` (`0x0802D85C`).
pub fn menuCanSelectAnimMode0Native() u8 {
    return shared.canSelectAnimMode(0);
}


/// Menu predicate: anim mode 0 selected (`0x0802D85C`).
pub fn menuCanSelectAnimMode0() callconv(.c) void {
    if (!abi.enter(0x0802D85C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanSelectAnimMode0Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(menuIsSkipFuelEnabled, 0x0802D863)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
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
            if (!abi.call(menuIsMapParam1EZero, 0x0802D86F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802D880);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Return `0` only when `skip_fuel != 1`, `tile_info[map_id].u16_1E != 0`, and `mode_flag_09 == 1`, else `1` (`0x0802D88C`).
pub fn menuCanSelectAnimMode1Native() u8 {
    return shared.canSelectAnimMode(1);
}


/// Menu predicate: anim mode 1 selected (`0x0802D88C`).
pub fn menuCanSelectAnimMode1() callconv(.c) void {
    if (!abi.enter(0x0802D88C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanSelectAnimMode1Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(menuIsSkipFuelEnabled, 0x0802D893)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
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
            if (!abi.call(menuIsMapParam1EZero, 0x0802D89F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802D8B0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Return `0` only when `skip_fuel != 1`, `tile_info[map_id].u16_1E != 0`, and `mode_flag_09 == 2`, else `1` (`0x0802D8BC`).
pub fn menuCanSelectAnimMode2Native() u8 {
    return shared.canSelectAnimMode(2);
}


/// Menu predicate: anim mode 2 selected (`0x0802D8BC`).
pub fn menuCanSelectAnimMode2() callconv(.c) void {
    if (!abi.enter(0x0802D8BC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanSelectAnimMode2Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(menuIsSkipFuelEnabled, 0x0802D8C3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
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
            if (!abi.call(menuIsMapParam1EZero, 0x0802D8CF)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802D8E0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Return `0` only when `skip_fuel != 1`, `tile_info[map_id].u16_1E != 0`, and `mode_flag_09 == 3`, else `1` (`0x0802D8EC`).
pub fn menuCanSelectAnimMode3Native() u8 {
    return shared.canSelectAnimMode(3);
}


/// Menu predicate: anim mode 3 selected (`0x0802D8EC`).
pub fn menuCanSelectAnimMode3() callconv(.c) void {
    if (!abi.enter(0x0802D8EC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanSelectAnimMode3Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(menuIsSkipFuelEnabled, 0x0802D8F3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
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
            if (!abi.call(menuIsMapParam1EZero, 0x0802D8FF)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802D910);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}
