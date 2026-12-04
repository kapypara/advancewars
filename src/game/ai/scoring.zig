//! Lifted Tactical AI core subsystems: force/reachability counters, target queues,
//! threat/aggression helpers, and production composition/tier selection.

const std = @import("std");
const rt = @import("runtime");
const abi = @import("../abi.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const dispatch = @import("../dispatch.zig");
const hal = @import("../hal.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const pathfinding = @import("../pathfinding.zig");
const types = @import("../types.zig");
const unit = @import("../unit.zig");

/// Pop and return the lowest-score `(< 0x7FFF)` 4-byte node `{ x: u8, y: u8, score: i16 }`
/// from `*addr.ai_node_list_ptr`, marking it `0x7FFF` (`0x0805EFC0`).
pub fn popLowestScoreAiNodeNative() u32 {
    var ptr = mem.readU32(types.addr.ai_node_list_ptr);
    var best_ptr: u32 = 0;
    var best_score: i16 = 0x7FFF;
    while (true) {
        const s: i16 = mem.readI16(ptr +% 2);
        if (s < 0) break;
        if (s < best_score) {
            best_ptr = ptr;
            best_score = s;
        }
        ptr +%= 4;
    }
    if (best_ptr != 0) mem.writeU16(best_ptr +% 2, 0x7FFF);
    return best_ptr;
}

/// Pop lowest-score AI node into `r0` (`0x0805EFC0`).
pub fn popLowestScoreAiNode() callconv(.c) void {
    if (!abi.enter(0x0805EFC0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = popLowestScoreAiNodeNative();
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    var ptr = mem.readU32(types.addr.ai_node_list_ptr);
    var best_ptr: u32 = 0;
    var best_score: i16 = 0x7FFF;
    while (true) {
        abi.fetches(7);
        const s: i16 = mem.readI16(ptr +% 2);
        if (s < 0) break;
        abi.fetches(6);
        if (s < best_score) {
            abi.fetches(4);
            best_ptr = ptr;
            best_score = mem.readI16(best_ptr +% 2);
        }
        abi.fetches(3);
        ptr +%= 4;
    }
    abi.fetches(4);
    if (best_ptr != 0) {
        abi.fetches(4);
        abi.write16(best_ptr +% 2, 0x7FFF);
    }
    abi.fetches(6);
    rt.r[1] = best_ptr;
    rt.r[2] = ptr;
    rt.r[3] = best_ptr;
    abi.setRegNz(&rt.r[0], best_ptr);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturnR1();
}

const ActiveCountKind = enum { unit_class, move_mask, unit_type };

fn countActiveArmyUnitsByFieldNative(comptime kind: ActiveCountKind, target: u32) u32 {
    const base_idx = mem.readU16(types.addr.active_army_unit_base);
    const list_base = mem.unitListBase();
    var count: u32 = 0;
    for (0..64) |i| {
        const idx = @as(u32, base_idx) +% @as(u32, @intCast(i));
        const u_type = mem.readU8(mem.unitRecordAddr(list_base, idx));
        const matched = switch (kind) {
            .unit_class => mem.readU8(types.UnitStats.entryAddr(u_type) +% types.UnitStats.unit_class_off) == target,
            .move_mask => (mem.readU8(types.UnitStats.entryAddr(u_type) +% types.UnitStats.move_domain_off) & target) != 0,
            .unit_type => u_type == target,
        };
        if (matched) count +%= 1;
    }
    return count;
}

fn countActiveArmyUnitsByFieldAbi(comptime kind: ActiveCountKind) void {
    abi.fetches(11);
    abi.pushLr();
    if (kind != .unit_type) abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const target = rt.r[0];
    const start_idx = mem.readU16(types.addr.active_army_unit_base);
    const end_idx = start_idx +% 0x40;
    var count: u32 = 0;
    if (start_idx < end_idx) {
        abi.fetches(10);
        const list_base = mem.unitListBase();
        var ptr = mem.unitRecordAddr(list_base, start_idx);
        var rem: u32 = 0x40;
        while (rem != 0) : (rem -= 1) {
            abi.fetches(switch (kind) {
                .unit_class => @as(u32, 10),
                .move_mask => 12,
                .unit_type => 5,
            });
            const u_type = mem.readU8(ptr);
            const matched = switch (kind) {
                .unit_class => mem.readU8(types.UnitStats.entryAddr(u_type) +% types.UnitStats.unit_class_off) == target,
                .move_mask => (mem.readU8(types.UnitStats.entryAddr(u_type) +% types.UnitStats.move_domain_off) & target) != 0,
                .unit_type => u_type == target,
            };
            if (matched) {
                abi.fetches(3);
                count +%= 1;
            }
            abi.fetches(6);
            ptr +%= @as(u32, types.unit_record_stride);
        }
        rt.r[1] = ptr;
        rt.r[2] = 0;
    } else {
        rt.r[2] = start_idx;
        rt.r[3] = end_idx;
    }
    abi.fetches(6);
    abi.setRegNz(&rt.r[0], count);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    if (kind != .unit_type) rt.r[6] = abi.popReg();
    abi.popReturnR1();
}

/// Count active-army unit slots whose `UnitStats.unit_class == class_id` (`0x0805F000`).
pub fn countActiveArmyUnitsByClassNative(class_id: u32) u32 {
    return countActiveArmyUnitsByFieldNative(.unit_class, class_id);
}

/// Count active-army unit slots matching `UnitStats.unit_class == r0` (`0x0805F000`).
pub fn countActiveArmyUnitsByClass() callconv(.c) void {
    if (!abi.enter(0x0805F000)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = countActiveArmyUnitsByClassNative(rt.r[0]);
        abi.retLr();
        return;
    }
    countActiveArmyUnitsByFieldAbi(.unit_class);
}

/// Count active-army unit slots whose `(UnitStats.move_domain & move_mask) != 0` (`0x0805F050`).
pub fn countActiveArmyUnitsByMoveMaskNative(move_mask: u32) u32 {
    return countActiveArmyUnitsByFieldNative(.move_mask, move_mask);
}

/// Count active-army unit slots matching `(UnitStats.move_domain & r0) != 0` (`0x0805F050`).
pub fn countActiveArmyUnitsByMoveMask() callconv(.c) void {
    if (!abi.enter(0x0805F050)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = countActiveArmyUnitsByMoveMaskNative(rt.r[0]);
        abi.retLr();
        return;
    }
    countActiveArmyUnitsByFieldAbi(.move_mask);
}

/// Count active-army unit slots whose `unit_type == target_type` (`0x0805F0A4`).
pub fn countActiveArmyUnitsByTypeNative(target_type: u32) u32 {
    return countActiveArmyUnitsByFieldNative(.unit_type, target_type);
}

/// Count active-army unit slots matching `unit_type == r0` (`0x0805F0A4`).
pub fn countActiveArmyUnitsByType() callconv(.c) void {
    if (!abi.enter(0x0805F0A4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = countActiveArmyUnitsByTypeNative(rt.r[0]);
        abi.retLr();
        return;
    }
    countActiveArmyUnitsByFieldAbi(.unit_type);
}

/// Count hostile army units matching `unit_type == target_type` using `entity[active_army].team_bit` (`0x0805F0E4`).
pub fn countEnemyUnitsByTypeNative(target_type: u32) u32 {
    const active = mem.readU16(types.addr.active_cursor_state);
    const enemy_mask = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), active) +% @offsetOf(types.UnitEntity, "team_bit"));
    const list_base = mem.unitListBase();
    var count: u32 = 0;
    for (0..4) |a| {
        if (((enemy_mask >> @intCast(a)) & 1) == 0) continue;
        const start_slot = a * 64;
        for (0..64) |i| {
            if (mem.readU8(mem.unitRecordAddr(list_base, start_slot + i)) == target_type) count +%= 1;
        }
    }
    return count;
}

/// Count hostile units of `unit_type == r0` into `r0` (`0x0805F0E4`).
pub fn countEnemyUnitsByType() callconv(.c) void {
    if (!abi.enter(0x0805F0E4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = countEnemyUnitsByTypeNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(16);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const target_type = rt.r[0];
    const active = mem.readU16(types.addr.active_cursor_state);
    const enemy_mask = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), active) +% @offsetOf(types.UnitEntity, "team_bit"));
    var count: u32 = 0;
    var a: u32 = 0;
    while (a < 4) : (a += 1) {
        abi.fetches(9);
        if (((@as(i32, enemy_mask) >> @intCast(a)) & 1) != 0) {
            abi.fetches(7);
            const start_idx = a << 6;
            const end_idx = start_idx +% 0x40;
            if (start_idx < end_idx) {
                abi.fetches(9);
                var ptr = mem.unitRecordAddr(mem.unitListBase(), start_idx);
                var rem: u32 = 0x40;
                while (rem != 0) : (rem -= 1) {
                    abi.fetches(5);
                    if (mem.readU8(ptr) == target_type) {
                        abi.fetches(3);
                        count +%= 1;
                    }
                    abi.fetches(6);
                    ptr +%= @as(u32, types.unit_record_stride);
                }
                rt.r[1] = ptr;
            }
        }
        abi.fetches(5);
    }
    abi.fetches(6);
    abi.setRegNz(&rt.r[0], count);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}

/// Pop lowest-score nodes until finding a zone group whose usage slot `<= limit`, increment and return group pointer (`0x0805F150`).
pub fn popNextAvailableAiTargetGroupNative(limit: i32, slot_off: u32) u32 {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const zone_base = mem.readU32(types.addr.ai_zone_table_ptr);
    while (true) {
        const node = popLowestScoreAiNodeNative();
        if (node == 0) return 0;
        const nx: u32 = mem.readU8(node);
        const ny: u32 = mem.readU8(node +% 1);
        const row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ny));
        const zone_id: i8 = @bitCast(mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_zone_layer_off, @as(u32, row) +% nx)));
        const grp = zone_base +% @as(u32, @bitCast(@as(i32, zone_id) << 3));
        const cnt_addr = grp +% 3 +% slot_off;
        const cnt = mem.readU8(cnt_addr);
        if (@as(i32, cnt) <= limit) {
            mem.writeU8(cnt_addr, cnt +% 1);
            return grp;
        }
    }
}

/// Pop next eligible AI target zone group (`limit = i32(r0)`, `slot_off = r1`) into `r0` (`0x0805F150`).
pub fn popNextAvailableAiTargetGroup() callconv(.c) void {
    if (!abi.enter(0x0805F150)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = popNextAvailableAiTargetGroupNative(@bitCast(rt.r[0]), rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(6);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const limit: i32 = @bitCast(rt.r[0]);
    const slot_off = rt.r[1];
    var res: u32 = 0;
    while (true) {
        abi.fetches(4);
        if (!abi.call(popLowestScoreAiNode, 0x0805F15D)) return;
        abi.fetches(5);
        const node = rt.r[0];
        if (node == 0) {
            abi.fetches(3);
            break;
        }
        abi.fetches(25);
        const ws = mem.readU32(types.addr.camera_state_ptr);
        const nx: u32 = mem.readU8(node);
        const ny: u32 = mem.readU8(node +% 1);
        const row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ny));
        const zone_id: i8 = @bitCast(mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_zone_layer_off, @as(u32, row) +% nx)));
        const grp = mem.readU32(types.addr.ai_zone_table_ptr) +% @as(u32, @bitCast(@as(i32, zone_id) << 3));
        const cnt_addr = grp +% 3 +% slot_off;
        const cnt = mem.readU8(cnt_addr);
        rt.r[1] = grp;
        rt.r[2] = cnt_addr;
        rt.r[3] = ny << 1;
        if (@as(i32, cnt) <= limit) {
            abi.fetches(6);
            abi.write8(cnt_addr, cnt +% 1);
            res = grp;
            break;
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}

/// Fill an entire `width x height` map byte grid at `grid_base` with `val` using workspace row offsets (`0x0805F1B0`).
pub fn fillAiMapByteGridNative(grid_base: u32, val: u8) void {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const width = mem.readU16(ws +% 0);
    const height = mem.readU16(ws +% 2);
    var y: u32 = 0;
    while (y < height) : (y += 1) {
        const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
        var x: u32 = 0;
        while (x < width) : (x += 1) {
            mem.writeU8(grid_base +% @as(u32, row_off) +% x, val);
        }
    }
}

/// Fill `width x height` AI grid at `r0` with byte `u8(r1)` (`0x0805F1B0`).
pub fn fillAiMapByteGrid() callconv(.c) void {
    if (!abi.enter(0x0805F1B0)) return;
    if (comptime hal.config.is_native) {
        fillAiMapByteGridNative(rt.r[0], @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(14);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const grid_base = rt.r[0];
    const val: u8 = @truncate(rt.r[1]);
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const h = mem.readU16(ws +% 2);
    if (h > 0) {
        abi.fetches(8);
        var row_ptrs: [40]u32 = undefined;
        var y: u32 = 0;
        while (y < h) : (y += 1) {
            abi.fetches(10);
            row_ptrs[y] = grid_base +% @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y)));
        }
        abi.fetches(8);
        const h2 = mem.readU16(mem.readU32(types.addr.camera_state_ptr) +% 2);
        if (h2 > 0) {
            abi.fetches(3);
            var ry: u32 = 0;
            while (ry < h2) : (ry += 1) {
                abi.fetches(10);
                const w = mem.readU16(mem.readU32(types.addr.camera_state_ptr) +% 0);
                if (w > 0) {
                    var x: u32 = 0;
                    while (x < w) : (x += 1) {
                        abi.fetches(15);
                        abi.write8(row_ptrs[ry] +% x, val);
                    }
                    abi.fetches(3);
                }
                abi.fetches(7);
                _ = mem.readU16(mem.readU32(types.addr.camera_state_ptr) +% 2);
            }
        }
    }
    abi.fetches(6);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Return effective movement allowance `min(UnitStats.move_range, fuel & 0x7F)` for `unit_ptr` (`0x0805F22C`).
pub fn getUnitEffectiveMoveRangeNative(unit_ptr: u32) u8 {
    const unit_type = mem.readU8(unit_ptr);
    const move_range = mem.readU8(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.move_range_off);
    const fuel: u8 = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "fuel")) & 0x7F;
    return if (move_range <= fuel) move_range else fuel;
}

/// Return `min(move_range, fuel & 0x7F)` in `r0` for unit `r0` (`0x0805F22C`).
pub fn getUnitEffectiveMoveRange() callconv(.c) void {
    if (!abi.enter(0x0805F22C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getUnitEffectiveMoveRangeNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(14);
    const unit_ptr = rt.r[0];
    const unit_type = mem.readU8(unit_ptr);
    const stats = types.UnitStats.entryAddr(unit_type);
    const move_range = mem.readU8(stats +% types.UnitStats.move_range_off);
    const fuel: u8 = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "fuel")) & 0x7F;
    const res = if (move_range <= fuel) move_range else fuel;
    abi.fetches(if (move_range <= fuel) @as(u32, 7) else 6);
    rt.r[1] = stats;
    rt.r[2] = types.addr.unit_stats_table;
    rt.r[3] = move_range;
    abi.setRegNz(&rt.r[0], res);
    abi.retLr();
}

const ReachableCountMode = enum { allied_role2_low, allied_role2_armed, enemy_role2, allied_inf, enemy_inf };

fn countReachableArmyGroupNative(comptime mode: ReachableCountMode) u32 {
    const active = mem.readU16(types.addr.active_cursor_state);
    const team_bit = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), active) +% @offsetOf(types.UnitEntity, "team_bit"));
    const list_base = mem.unitListBase();
    const want_enemy = (mode == .enemy_role2 or mode == .enemy_inf);
    var count: u32 = 0;
    for (0..4) |a| {
        const is_enemy = ((team_bit >> @intCast(a)) & 1) != 0;
        if (is_enemy != want_enemy) continue;
        const start_slot = a * 64;
        for (0..64) |i| {
            const up = mem.unitRecordAddr(list_base, start_slot + i);
            const u_type = mem.readU8(up);
            const type_ok = switch (mode) {
                .allied_role2_low => blk: {
                    if (u_type > 2) break :blk false;
                    if (mem.readU8(types.addr.ai_unit_role_table +% u_type) != 2) break :blk false;
                    break :blk mem.readU8(types.UnitStats.entryAddr(u_type) +% types.UnitStats.max_ammo_off) != 0;
                },
                .allied_role2_armed => blk: {
                    if (u_type == 0) break :blk false;
                    if (mem.readU8(types.addr.ai_unit_role_table +% u_type) != 2) break :blk false;
                    break :blk mem.readU8(types.UnitStats.entryAddr(u_type) +% types.UnitStats.max_ammo_off) != 0;
                },
                .enemy_role2 => (u_type != 0) and (mem.readU8(types.addr.ai_unit_role_table +% u_type) == 2),
                .allied_inf, .enemy_inf => (u_type -% 1) <= 1,
            };
            if (!type_ok) continue;
            const ux = mem.readU8(up +% @offsetOf(types.UnitRecord, "tile_x"));
            const uy = mem.readU8(up +% @offsetOf(types.UnitRecord, "tile_y"));
            const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, uy) << 2));
            const r_val: i8 = @bitCast(mem.readU8(row_ptr +% ux));
            if (r_val != -1) count +%= 1;
        }
    }
    return count;
}

fn countReachableArmyGroupAbi(comptime mode: ReachableCountMode) void {
    const is_inf = (mode == .allied_inf or mode == .enemy_inf);
    const has_3_saved_hi = (mode == .allied_role2_low or mode == .allied_role2_armed);
    abi.fetches(if (has_3_saved_hi) @as(u32, 19) else if (mode == .enemy_role2) 15 else 17);
    abi.pushLr();
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const active = mem.readU16(types.addr.active_cursor_state);
    const team_bit = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), active) +% @offsetOf(types.UnitEntity, "team_bit"));
    const want_enemy = (mode == .enemy_role2 or mode == .enemy_inf);
    var count: u32 = 0;
    var a: u32 = 0;
    while (a < 4) : (a += 1) {
        abi.fetches(9);
        const is_enemy = ((@as(i32, team_bit) >> @intCast(a)) & 1) != 0;
        if (is_enemy == want_enemy) {
            const start_idx = a << 6;
            const end_idx = start_idx +% 0x40;
            if (start_idx < end_idx) {
                abi.fetches(15);
                var ptr = mem.unitRecordAddr(mem.unitListBase(), start_idx);
                var rem: u32 = 0x40;
                while (rem != 0) : (rem -= 1) {
                    abi.fetches(5);
                    const u_type = mem.readU8(ptr);
                    var ok = false;
                    switch (mode) {
                        .allied_role2_low => {
                            if (u_type <= 2) {
                                abi.fetches(7);
                                if (mem.readU8(types.addr.ai_unit_role_table +% u_type) == 2) {
                                    abi.fetches(9);
                                    if (mem.readU8(types.UnitStats.entryAddr(u_type) +% types.UnitStats.max_ammo_off) != 0) ok = true;
                                }
                            }
                        },
                        .allied_role2_armed => {
                            if (u_type != 0) {
                                abi.fetches(7);
                                if (mem.readU8(types.addr.ai_unit_role_table +% u_type) == 2) {
                                    abi.fetches(9);
                                    if (mem.readU8(types.UnitStats.entryAddr(u_type) +% types.UnitStats.max_ammo_off) != 0) ok = true;
                                }
                            }
                        },
                        .enemy_role2 => {
                            if (u_type != 0) {
                                abi.fetches(7);
                                if (mem.readU8(types.addr.ai_unit_role_table +% u_type) == 2) ok = true;
                            }
                        },
                        .allied_inf, .enemy_inf => {
                            if ((u_type -% 1) <= 1) ok = true;
                        },
                    }
                    if (ok) {
                        abi.fetches(13);
                        const ux = mem.readU8(ptr +% @offsetOf(types.UnitRecord, "tile_x"));
                        const uy = mem.readU8(ptr +% @offsetOf(types.UnitRecord, "tile_y"));
                        const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, uy) << 2));
                        const r_val: i8 = @bitCast(mem.readU8(row_ptr +% ux));
                        if (r_val != -1) {
                            abi.fetches(3);
                            count +%= 1;
                        }
                    }
                    abi.fetches(6);
                    ptr +%= @as(u32, types.unit_record_stride);
                }
            }
        }
        abi.fetches(5);
    }
    _ = is_inf;
    abi.fetches(8);
    abi.setRegNz(&rt.r[0], count);
    rt.r[8] = saved_r8;
    if (mode != .allied_inf and mode != .enemy_inf) rt.r[9] = saved_r9;
    if (has_3_saved_hi) rt.r[10] = saved_r10;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}

/// Count reachable allied armed ground-role units with `unit_type <= 2` (`0x0805F250`).
pub fn countReachableAlliedRole2LowTypeNative() u32 {
    return countReachableArmyGroupNative(.allied_role2_low);
}
pub fn countReachableAlliedRole2LowType() callconv(.c) void {
    if (!abi.enter(0x0805F250)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = countReachableAlliedRole2LowTypeNative();
        abi.retLr();
        return;
    }
    countReachableArmyGroupAbi(.allied_role2_low);
}

/// Count reachable allied armed role-2 units (`unit_type != 0`, `max_ammo != 0`) (`0x0805F314`).
pub fn countReachableAlliedRole2ArmedNative() u32 {
    return countReachableArmyGroupNative(.allied_role2_armed);
}
pub fn countReachableAlliedRole2Armed() callconv(.c) void {
    if (!abi.enter(0x0805F314)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = countReachableAlliedRole2ArmedNative();
        abi.retLr();
        return;
    }
    countReachableArmyGroupAbi(.allied_role2_armed);
}

/// Count reachable enemy role-2 units (`0x0805F3D8`).
pub fn countReachableEnemyRole2Native() u32 {
    return countReachableArmyGroupNative(.enemy_role2);
}
pub fn countReachableEnemyRole2() callconv(.c) void {
    if (!abi.enter(0x0805F3D8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = countReachableEnemyRole2Native();
        abi.retLr();
        return;
    }
    countReachableArmyGroupAbi(.enemy_role2);
}

/// Count reachable allied Infantry/Mech units (`unit_type` 1 or 2) (`0x0805F484`).
pub fn countReachableAlliedInfantryNative() u32 {
    return countReachableArmyGroupNative(.allied_inf);
}
pub fn countReachableAlliedInfantry() callconv(.c) void {
    if (!abi.enter(0x0805F484)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = countReachableAlliedInfantryNative();
        abi.retLr();
        return;
    }
    countReachableArmyGroupAbi(.allied_inf);
}

/// Count reachable enemy Infantry/Mech units (`unit_type` 1 or 2) (`0x0805F520`).
pub fn countReachableEnemyInfantryNative() u32 {
    return countReachableArmyGroupNative(.enemy_inf);
}
pub fn countReachableEnemyInfantry() callconv(.c) void {
    if (!abi.enter(0x0805F520)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = countReachableEnemyInfantryNative();
        abi.retLr();
        return;
    }
    countReachableArmyGroupAbi(.enemy_inf);
}

/// Sum capture priority score over reachable tiles (`+30` for enemy/neutral HQ, `+1` for other capturable properties) (`0x0805F5BC`).
pub fn scoreReachableCapturablePropertiesNative() u32 {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const width = mem.readU16(ws +% 0);
    const height = mem.readU16(ws +% 2);
    const sel_idx: u16 = mem.readU8(types.addr.selected_unit_idx);
    var score: u32 = 0;
    var y: u32 = 0;
    while (y < height) : (y += 1) {
        const reach_row = mem.readU32(types.addr.reachability_rows +% (y << 2));
        const map_row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
        var x: u32 = 0;
        while (x < width) : (x += 1) {
            const reach_val: i8 = @bitCast(mem.readU8(reach_row +% x));
            if (reach_val < 0) continue;
            const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, map_row) +% x));
            const tid = tile_byte & 0x1F;
            if (mem.readU8(types.addr.ai_capture_terrain_table +% tid) == 0) continue;
            if (unit.records.isUnitAlliedWithTileOwnerNative(sel_idx, tile_byte)) continue;
            score +%= if (tid == 0x08) 0x1E else 1;
        }
    }
    return score;
}

/// Compute reachable capturable-property priority score in `r0` (`0x0805F5BC`).
pub fn scoreReachableCapturableProperties() callconv(.c) void {
    if (!abi.enter(0x0805F5BC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = scoreReachableCapturablePropertiesNative();
        abi.retLr();
        return;
    }
    abi.fetches(15);
    abi.pushLr();
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    rt.r[13] -%= 8;
    const ws0 = mem.readU32(types.addr.camera_state_ptr);
    const h0 = mem.readU16(ws0 +% 2);
    var score: u32 = 0;
    if (h0 > 0) {
        var y: u32 = 0;
        while (y < mem.readU16(mem.readU32(types.addr.camera_state_ptr) +% 2)) : (y += 1) {
            abi.fetches(9);
            const reach_row = mem.readU32(types.addr.reachability_rows +% (y << 2));
            var x: u32 = 0;
            while (x < mem.readU16(mem.readU32(types.addr.camera_state_ptr) +% 0)) : (x += 1) {
                abi.fetches(13);
                const reach_val: i8 = @bitCast(mem.readU8(reach_row +% x));
                if (reach_val >= 0) {
                    abi.fetches(21);
                    const ws_x = mem.readU32(types.addr.camera_state_ptr);
                    const row_x = mem.readU16(types.MapWorkspace.rowEntryAddr(ws_x, y));
                    const tile_addr = types.MapWorkspace.tileAddrU8(ws_x, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row_x) +% x);
                    const tile_byte = mem.readU8(tile_addr);
                    const tid = tile_byte & 0x1F;
                    if (mem.readU8(types.addr.ai_capture_terrain_table +% tid) != 0) {
                        abi.fetches(9);
                        rt.r[0] = mem.readU8(types.addr.selected_unit_idx);
                        rt.r[1] = tile_byte;
                        abi.write32(rt.r[13] +% 0, tile_addr);
                        abi.write32(rt.r[13] +% 4, score);
                        if (!abi.call(unit.records.isUnitAlliedWithTileOwner, 0x0805F633)) return;
                        abi.fetches(7);
                        if (@as(u8, @truncate(rt.r[0])) == 0) {
                            abi.fetches(15);
                            const tid2 = mem.readU8(tile_addr) & 0x1F;
                            if (tid2 == 0x08) {
                                abi.fetches(4);
                                score +%= 0x1E;
                            } else {
                                abi.fetches(3);
                                score +%= 1;
                            }
                        }
                    }
                }
                abi.fetches(6);
            }
            abi.fetches(8);
        }
    }
    abi.fetches(11);
    abi.setRegNz(&rt.r[0], score);
    rt.r[13] +%= 8;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}

/// Count reachable active-army role-2 units with `(flags9 & 7) == 1` (`0x0805F6A4`).
pub fn countReachableActiveRole2Flag1Native() u32 {
    const start_idx = mem.readU16(types.addr.active_army_unit_base);
    const list_base = mem.unitListBase();
    var count: u32 = 0;
    for (0..64) |i| {
        const up = mem.unitRecordAddr(list_base, @as(u32, start_idx) +% @as(u32, @intCast(i)));
        const u_type = mem.readU8(up);
        if (u_type == 0) continue;
        if (mem.readU8(types.addr.ai_unit_role_table +% u_type) != 2) continue;
        if ((mem.readU8(up +% @offsetOf(types.UnitRecord, "capture_pts")) & 7) != 1) continue;
        const ux = mem.readU8(up +% @offsetOf(types.UnitRecord, "tile_x"));
        const uy = mem.readU8(up +% @offsetOf(types.UnitRecord, "tile_y"));
        const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, uy) << 2));
        const r_val: i8 = @bitCast(mem.readU8(row_ptr +% ux));
        if (r_val != -1) count +%= 1;
    }
    return count;
}

/// Count reachable active-army role-2 `(flags9 & 7) == 1` units into `r0` (`0x0805F6A4`).
pub fn countReachableActiveRole2Flag1() callconv(.c) void {
    if (!abi.enter(0x0805F6A4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = countReachableActiveRole2Flag1Native();
        abi.retLr();
        return;
    }
    abi.fetches(10);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const start_idx = mem.readU16(types.addr.active_army_unit_base);
    const end_idx = start_idx +% 0x40;
    var count: u32 = 0;
    if (start_idx < end_idx) {
        abi.fetches(13);
        var ptr = mem.unitRecordAddr(mem.unitListBase(), start_idx);
        var rem: u32 = 0x40;
        while (rem != 0) : (rem -= 1) {
            abi.fetches(5);
            const u_type = mem.readU8(ptr);
            if (u_type != 0) {
                abi.fetches(7);
                if (mem.readU8(types.addr.ai_unit_role_table +% u_type) == 2) {
                    abi.fetches(7);
                    if ((mem.readU8(ptr +% @offsetOf(types.UnitRecord, "capture_pts")) & 7) == 1) {
                        abi.fetches(13);
                        const ux = mem.readU8(ptr +% @offsetOf(types.UnitRecord, "tile_x"));
                        const uy = mem.readU8(ptr +% @offsetOf(types.UnitRecord, "tile_y"));
                        const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, uy) << 2));
                        const r_val: i8 = @bitCast(mem.readU8(row_ptr +% ux));
                        if (r_val != -1) {
                            abi.fetches(3);
                            count +%= 1;
                        }
                    }
                }
            }
            abi.fetches(6);
            ptr +%= @as(u32, types.unit_record_stride);
        }
    }
    abi.fetches(6);
    abi.setRegNz(&rt.r[0], count);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}

/// Write `min(0x78, move_range * profile[+0x0E])` to `out_ptr` for domain-7 units when `ai_flags_50e4 & 2` (`0x0805FDDC`).
pub fn initAiAttackRangeCapNative(out_ptr: u32) void {
    mem.writeU8(out_ptr, 0x78);
    if ((mem.readU8(types.addr.ai_flags_50e4) & 2) == 0) return;
    const active_u = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
    const stats = types.UnitStats.entryAddr(active_u);
    if (mem.readU8(stats +% types.UnitStats.move_domain_off) != 7) return;
    const mr = mem.readU8(stats +% types.UnitStats.move_range_off);
    const mult = mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 0x0E);
    const prod: u8 = @truncate(mr *% mult);
    mem.writeU8(out_ptr, if (prod > 0x78) 0x78 else prod);
}

/// Write AI search range cap byte to `*r0` (`0x0805FDDC`).
pub fn initAiAttackRangeCap() callconv(.c) void {
    if (!abi.enter(0x0805FDDC)) return;
    if (comptime hal.config.is_native) {
        initAiAttackRangeCapNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(12);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const out_ptr = rt.r[0];
    abi.write8(out_ptr, 0x78);
    if ((mem.readU8(types.addr.ai_flags_50e4) & 2) != 0) {
        abi.fetches(17);
        const active_u = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
        const stats = types.UnitStats.entryAddr(active_u);
        if (mem.readU8(stats +% types.UnitStats.move_domain_off) == 7) {
            abi.fetches(14);
            const mr = mem.readU8(stats +% types.UnitStats.move_range_off);
            const mult = mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 0x0E);
            const prod: u8 = @truncate(mr *% mult);
            abi.write8(out_ptr, prod);
            if (prod > 0x78) {
                abi.fetches(3);
                abi.write8(out_ptr, 0x78);
            }
        }
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturn();
}

fn popLowestScoreTileEntryNative(list_ptr: u32) ?struct { x: u8, y: u8, score: i16 } {
    var ptr = list_ptr;
    var best_ptr: u32 = 0;
    var best_score: i16 = 0x7FFF;
    while (true) {
        const s: i16 = mem.readI16(ptr +% 2);
        if (s == -1) break;
        if (s <= best_score) {
            best_score = s;
            best_ptr = ptr;
        }
        ptr +%= 4;
    }
    if (best_score == 0x7FFF) return null;
    mem.writeU16(best_ptr +% 2, 0x7FFF);
    return .{
        .x = mem.readU8(best_ptr),
        .y = mem.readU8(best_ptr +% 1),
        .score = best_score,
    };
}

/// Scan `list_ptr` (`{ x: u8, y: u8, score: i16 }` terminated by `score == -1`) and pop min-score entry (`<= 0x7FFF`)
/// into `out_ptr` (`{ x: u16, y: u16 }` or `0x270F` if empty), returning min score (`0x08060A34`).
pub fn popLowestScoreTileIntoOutNative(list_ptr: u32, out_ptr: u32) i16 {
    const entry = popLowestScoreTileEntryNative(list_ptr) orelse {
        mem.writeU16(out_ptr, 0x270F);
        return 0x7FFF;
    };
    mem.writeU16(out_ptr, entry.x);
    mem.writeU16(out_ptr +% 2, entry.y);
    return entry.score;
}

/// Pop lowest-score `(x, y)` node from `r0` into `r1`, returning `i16` score in `r0` (`0x08060A34`).
pub fn popLowestScoreTileIntoOut() callconv(.c) void {
    if (!abi.enter(0x08060A34)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(@as(i32, popLowestScoreTileIntoOutNative(rt.r[0], rt.r[1])));
        abi.retLr();
        return;
    }
    abi.fetches(13);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const list_ptr = rt.r[0];
    const out_ptr = rt.r[1];
    const res = popLowestScoreTileIntoOutNative(list_ptr, out_ptr);
    abi.fetches(18);
    rt.r[1] = out_ptr;
    abi.setRegNz(&rt.r[0], @bitCast(@as(i32, res)));
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}

/// Restore weather backup scratch from `ai_scratch_50f0` and clear active-army acted flags (`0x08066B48`).
pub fn restoreAiTurnScratchAndResetActedNative() void {
    mem.writeU16(types.addr.turn_phase, 1);
    unit.records.resetActiveArmyUnitActedFlagsNative();
    mem.writeU16(types.addr.ai_state_51b0, 0);
    const scr = types.addr.ai_scratch_50f0;
    const wt = types.addr.weather_turn_state;
    mem.writeU8(types.addr.battle_ui_state +% 0x2E, mem.readU8(scr +% 6));
    mem.writeU8(wt +% 0, mem.readU8(scr +% 7));
    mem.writeU8(wt +% 1, mem.readU8(scr +% 0x0C));
    mem.writeU8(wt +% 2, mem.readU8(scr +% 0x0D));
    for (0..4) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(wt +% 4 +% off, mem.readU8(scr +% 0x0E +% off));
    }
}

/// Restore AI turn scratch/weather and clear active unit acted flags (`0x08066B48`).
pub fn restoreAiTurnScratchAndResetActed() callconv(.c) void {
    if (!abi.enter(0x08066B48)) return;
    if (comptime hal.config.is_native) {
        restoreAiTurnScratchAndResetActedNative();
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.pushLr();
    abi.write16(types.addr.turn_phase, 1);
    if (!abi.call(unit.records.resetActiveArmyUnitActedFlags, 0x08066B55)) return;
    abi.fetches(20);
    abi.write16(types.addr.ai_state_51b0, 0);
    const scr = types.addr.ai_scratch_50f0;
    const wt = types.addr.weather_turn_state;
    abi.write8(types.addr.battle_ui_state +% 0x2E, mem.readU8(scr +% 6));
    abi.write8(wt +% 0, mem.readU8(scr +% 7));
    abi.write8(wt +% 1, mem.readU8(scr +% 0x0C));
    abi.write8(wt +% 2, mem.readU8(scr +% 0x0D));
    var i: u32 = 0;
    while (i <= 3) : (i += 1) {
        abi.fetches(9);
        abi.write8(wt +% 4 +% i, mem.readU8(scr +% 0x0E +% i));
    }
    abi.fetches(4);
    rt.r[1] = wt +% 8;
    rt.r[2] = scr +% 0x12;
    rt.r[3] = 4;
    abi.popReturn();
}

/// Update `i16` aggression score at `score_ptr` with `profile[+3] * day_counter` (0 if day <= 3, capped at `80`) (`0x08067650`).
pub fn addAiDayAggressionBonusNative(score_ptr: u32) void {
    const day = mem.readU16(types.addr.day_counter);
    if (day <= 3) {
        mem.writeU16(score_ptr, 0);
        return;
    }
    const mult = mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 3);
    const sum: i16 = @truncate(@as(i32, @bitCast(@as(u32, mem.readU16(score_ptr)) +% (@as(u32, mult) *% day))));
    mem.writeU16(score_ptr, @bitCast(if (sum > 0x50) @as(i16, 0x50) else sum));
}

/// Update `i16` score at `r0` using day counter and AI profile aggression multiplier (`0x08067650`).
pub fn addAiDayAggressionBonus() callconv(.c) void {
    if (!abi.enter(0x08067650)) return;
    if (comptime hal.config.is_native) {
        addAiDayAggressionBonusNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(7);
    const score_ptr = rt.r[0];
    const day = mem.readU16(types.addr.day_counter);
    var res: u32 = 0;
    if (day <= 3) {
        abi.fetches(7);
        abi.write16(score_ptr, 0);
    } else {
        abi.fetches(13);
        const mult = mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 3);
        const sum: i16 = @truncate(@as(i32, @bitCast(@as(u32, mem.readU16(score_ptr)) +% (@as(u32, mult) *% day))));
        if (sum > 0x50) {
            abi.fetches(6);
            res = 0x50;
            abi.write16(score_ptr, 0x50);
        } else {
            res = @bitCast(@as(i32, sum));
            abi.write16(score_ptr, @bitCast(sum));
        }
    }
    abi.fetches(3);
    rt.r[1] = score_ptr;
    rt.r[2] = day;
    abi.setRegNz(&rt.r[0], res);
    abi.retLr();
}

/// Count entries in `*addr.ai_build_queue_ptr` (`4` bytes each, terminated when `entry[0] > 0xFE`) matching `entry[2] == target_type` and `entry[3] != 0xFE` (`0x080677B0`).
pub fn countAiBuildQueueByTypeNative(target_type: u32) u32 {
    var ptr = mem.readU32(types.addr.ai_build_queue_ptr);
    if (mem.readU8(ptr) > 0xFE) return 0;
    var count: u32 = 0;
    while (true) {
        if (mem.readU8(ptr +% 2) == target_type and mem.readU8(ptr +% 3) != 0xFE) {
            count +%= 1;
        }
        ptr +%= 4;
        if (mem.readU8(ptr) > 0xFE) break;
    }
    return count;
}

/// Count planned AI build-queue entries of type `r0` into `r0` (`0x080677B0`).
pub fn countAiBuildQueueByType() callconv(.c) void {
    if (!abi.enter(0x080677B0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = countAiBuildQueueByTypeNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(10);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const target_type = rt.r[0];
    const base = mem.readU32(types.addr.ai_build_queue_ptr);
    var count: u32 = 0;
    if (mem.readU8(base) > 0xFE) {
        abi.fetches(6);
    } else {
        abi.fetches(5);
        var ptr = base;
        while (true) {
            abi.fetches(5);
            if (mem.readU8(ptr +% 2) == target_type) {
                abi.fetches(5);
                if (mem.readU8(ptr +% 3) != 0xFE) {
                    abi.fetches(3);
                    count +%= 1;
                }
            }
            abi.fetches(8);
            ptr +%= 4;
            if (mem.readU8(ptr) > 0xFE) break;
        }
        abi.fetches(6);
    }
    abi.setRegNz(&rt.r[0], count);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturnR1();
}

/// Recompute `ai_ratio_table[u]` (`u = 1..24`) comparing actual unit share against target profile ratios (`0x080677EC`).
pub fn computeAiUnitCompositionRatiosNative() void {
    const profile = mem.readU32(types.addr.ai_profile_ptr);
    const total: i32 = @bitCast(mem.readU32(types.addr.ai_total_units));
    for (1..25) |u| {
        const off: u32 = @intCast((u - 1) * 12);
        const target = mem.readU8(profile +% off +% 0x1B);
        const out_addr = types.addr.ai_ratio_table +% @as(u32, @intCast(u * 2));
        if (target == 0) {
            mem.writeU16(out_addr, 0xFF);
        } else {
            const cnt: i32 = @intCast(countActiveArmyUnitsByTypeNative(@intCast(u)));
            const share_per_mille = @divTrunc(cnt *% 1000, total);
            const ratio = @divTrunc(share_per_mille *% 10, @as(i32, target));
            mem.writeU16(out_addr, @truncate(@as(u32, @bitCast(ratio))));
        }
    }
}

/// Populate `addr.ai_ratio_table` (`+2 .. +48`) from active unit counts vs profile target ratios (`0x080677EC`).
pub fn computeAiUnitCompositionRatios() callconv(.c) void {
    if (!abi.enter(0x080677EC)) return;
    if (comptime hal.config.is_native) {
        computeAiUnitCompositionRatiosNative();
        abi.retLr();
        return;
    }
    abi.fetches(7);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    var u: u32 = 1;
    while (u <= 24) : (u += 1) {
        abi.fetches(8);
        const off = (u -% 1) *% 12;
        const target = mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% off +% 0x1B);
        const out_addr = types.addr.ai_ratio_table +% (u *% 2);
        if (target == 0) {
            abi.fetches(5);
            abi.write16(out_addr, 0xFF);
        } else {
            abi.fetches(5);
            rt.r[0] = u;
            if (!abi.call(countActiveArmyUnitsByType, 0x08067817)) return;
            abi.fetches(12);
            const cnt: i32 = @bitCast(rt.r[0]);
            rt.r[0] = @bitCast(cnt *% 1000);
            rt.r[1] = mem.readU32(types.addr.ai_total_units);
            if (!math.divSigned32Call(0x0806782B)) return;
            abi.fetches(9);
            const per_mille: i32 = @bitCast(rt.r[0]);
            rt.r[0] = @bitCast(per_mille *% 10);
            rt.r[1] = target;
            if (!math.divSigned32Call(0x08067839)) return;
            abi.fetches(3);
            abi.write16(out_addr, @truncate(rt.r[0]));
        }
        abi.fetches(8);
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Roll AI production tier `0..7` for `unit_class` from `*addr.ai_profile_ptr` weights (`0x08067BD0`).
pub fn rollAiProductionTierNative(unit_class: u8) u8 {
    const roll = math.modUnsigned32(math.nextRngNative(), 100);
    const tbl = mem.readU32(types.addr.ai_profile_ptr) +% @as(u32, unit_class) *% 12 +% 0x14;
    if (mem.readU8(tbl) == 0xFF) {
        return if (mem.readU8(types.addr.ai_scratch_50f0 +% 6) > 2) 1 else 0;
    }
    for (0..7) |i| {
        const w = mem.readU8(tbl +% @as(u32, @intCast(i)));
        if (w != 0xFF and w > roll) return @intCast(i + 1);
    }
    return 1;
}

/// Roll AI production tier (`u8`) into `r0` for `u8(r0)` (`0x08067BD0`).
pub fn rollAiProductionTier() callconv(.c) void {
    if (!abi.enter(0x08067BD0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = rollAiProductionTierNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const uclass: u8 = @truncate(rt.r[0]);
    if (!abi.call(math.advanceRngAbi, 0x08067BDD)) return;
    abi.fetches(5);
    rt.r[1] = 100;
    if (!math.modUnsigned32Call(0x08067BE3)) return;
    abi.fetches(13);
    const roll: u8 = @truncate(rt.r[0]);
    const tbl = mem.readU32(types.addr.ai_profile_ptr) +% @as(u32, uclass) *% 12 +% 0x14;
    var res: u32 = 1;
    if (mem.readU8(tbl) == 0xFF) {
        abi.fetches(6);
        res = if (mem.readU8(types.addr.ai_scratch_50f0 +% 6) > 2) 1 else 0;
        abi.fetches(4);
    } else {
        abi.fetches(6);
        var i: u32 = 0;
        while (i <= 6) : (i += 1) {
            abi.fetches(5);
            const w = mem.readU8(tbl +% i);
            if (w != 0xFF) {
                abi.fetches(4);
                if (w > roll) {
                    abi.fetches(6);
                    res = (i +% 1) & 0xFF;
                    break;
                }
            }
            abi.fetches(6);
        } else {
            abi.fetches(3);
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturnR1();
}

/// Select the highest-scoring attack candidate from `*addr.ai_attack_candidates_ptr`, preferring normal entries over `0x8000`-flagged ones (`0x0805F778`).
pub fn selectBestAiAttackCandidateNative() u32 {
    var ptr = mem.readU32(types.addr.ai_attack_candidates_ptr);
    var best_normal_ptr: u32 = 0;
    var best_flagged_ptr: u32 = 0;
    var best_normal_score: i32 = 0;
    var best_flagged_score: i32 = 0;
    while (true) {
        const w = mem.readU16(ptr);
        if (w == 0) break;
        const score: i32 = @intCast(mem.readU16(ptr +% 2));
        if ((w & 0x8000) != 0) {
            if (score > best_flagged_score) {
                best_flagged_score = score;
                best_flagged_ptr = ptr;
                mem.writeU16(ptr, w & 0x00FF);
            }
        } else if (score > best_normal_score) {
            best_normal_score = score;
            best_normal_ptr = ptr;
        }
        ptr +%= 8;
    }
    return if (best_normal_ptr != 0) best_normal_ptr else best_flagged_ptr;
}

/// Select best attack candidate pointer into `r0` (`0x0805F778`).
pub fn selectBestAiAttackCandidate() callconv(.c) void {
    if (!abi.enter(0x0805F778)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = selectBestAiAttackCandidateNative();
        abi.retLr();
        return;
    }
    abi.fetches(12);
    abi.setRegNz(&rt.r[0], selectBestAiAttackCandidateNative());
    abi.retLr();
}

fn evalAdjacentAttackTileScore(x: i32, y: i32, threat_mask: u32) ?i32 {
    if (x < 0 or y < 0) return null;
    const map_ws = mem.cameraStateAddr();
    const map_w: i32 = @intCast(mem.readU16(map_ws));
    const map_h: i32 = @intCast(mem.readU16(map_ws +% 2));
    if (x >= map_w or y >= map_h) return null;

    const ux: u32 = @intCast(x);
    const uy: u32 = @intCast(y);
    const tile_off = @as(u32, mem.readU16(map_ws +% types.MapWorkspace.row_table_off +% (uy << 1))) +% ux;
    const occ = mem.readU8(map_ws +% types.MapWorkspace.unit_layer_off +% tile_off);
    const sel = mem.readU8(types.addr.selected_unit_idx);
    if (occ != 0 and occ != sel) return null;

    const reach = mem.readU8(mem.readU32(types.addr.reachability_rows +% (uy << 2)) +% ux);
    if (reach > 0x78) return null;

    var score: i32 = 0;
    const act_type = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
    if (mem.readU8(types.UnitStats.entryAddr(act_type) +% types.UnitStats.move_domain_off) != 0x10) {
        const tid = mem.readU8(map_ws +% types.MapWorkspace.fog_overlay_layer_off +% tile_off) & 0x1F;
        score = mem.readI8(types.addr.ai_terrain_defense_bonus_table +% tid);
    }
    const threat_byte = mem.readU8(map_ws +% types.MapWorkspace.ai_threat_layer_off +% tile_off);
    if ((threat_mask & threat_byte) == 0) score +%= 100;
    return score;
}

/// Evaluate candidate attack tile `(x, y)` against `threat_mask`, updating `best_score_ptr` and `out_pos_ptr` if `score >= *best_score_ptr` (`0x0805FBAC`).
pub fn scoreAdjacentAttackTileNative(x: i32, y: i32, threat_mask: u32, best_score_ptr: u32, out_pos_ptr: u32) void {
    const score = evalAdjacentAttackTileScore(x, y, threat_mask) orelse return;
    if (score >= mem.readI32(best_score_ptr)) {
        mem.writeU32(best_score_ptr, @bitCast(score));
        mem.writeU16(out_pos_ptr, @truncate(@as(u32, @intCast(x))));
        mem.writeU16(out_pos_ptr +% 2, @truncate(@as(u32, @intCast(y))));
    }
}

/// Evaluate attack tile `(i32(r0), i32(r1))` with `r2=threat_mask`, `r3=best_score_ptr`, `[sp]=out_pos_ptr` (`0x0805FBAC`).
pub fn scoreAdjacentAttackTile() callconv(.c) void {
    if (!abi.enter(0x0805FBAC)) return;
    const out_pos_ptr = mem.readU32(rt.r[13]);
    if (comptime hal.config.is_native) {
        scoreAdjacentAttackTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2], rt.r[3], out_pos_ptr);
        abi.retLr();
        return;
    }
    abi.fetches(17);
    scoreAdjacentAttackTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2], rt.r[3], out_pos_ptr);
    abi.retLr();
}

const AttackTileCandidate = struct {
    x: u16,
    y: u16,
    score: i32,
};

fn findBestAdjacentAttackTilePos(target_unit_idx: u16) ?AttackTileCandidate {
    const target_ptr = mem.unitRecordAddr(mem.unitListBase(), target_unit_idx);
    const tx: i32 = @intCast(mem.readU8(target_ptr +% @offsetOf(types.UnitRecord, "tile_x")));
    const ty: i32 = @intCast(mem.readU8(target_ptr +% @offsetOf(types.UnitRecord, "tile_y")));
    const act_type = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
    const threat_mask: u32 = mem.readU8(types.UnitStats.entryAddr(act_type) +% types.UnitStats.threat_mask_off);

    var best_score: i32 = 0;
    var best_pos: ?struct { x: u16, y: u16 } = null;
    const offsets = [_][2]i32{ .{ -1, 0 }, .{ 1, 0 }, .{ 0, -1 }, .{ 0, 1 } };
    for (offsets) |d| {
        const nx = tx + d[0];
        const ny = ty + d[1];
        const score = evalAdjacentAttackTileScore(nx, ny, threat_mask) orelse continue;
        if (score >= best_score) {
            best_score = score;
            best_pos = .{ .x = @intCast(nx), .y = @intCast(ny) };
        }
    }
    const found = best_pos orelse return null;
    return .{ .x = found.x, .y = found.y, .score = best_score };
}

/// Find best adjacent tile for `active_unit_ptr` to attack `target_unit_idx`, writing `{x, y}` or `0x270F` to `out_pos_ptr` (`0x0805FB08`).
pub fn findBestAdjacentAttackTileNative(target_unit_idx: u16, out_pos_ptr: u32) i32 {
    mem.writeU16(out_pos_ptr, 0x270F);
    const found = findBestAdjacentAttackTilePos(target_unit_idx) orelse return -1;
    mem.writeU16(out_pos_ptr, found.x);
    mem.writeU16(out_pos_ptr +% 2, found.y);
    return found.score;
}

/// Find best adjacent attack tile for `u16(r0)` into `r1`, returning score or `-1` in `r0` (`0x0805FB08`).
pub fn findBestAdjacentAttackTile() callconv(.c) void {
    if (!abi.enter(0x0805FB08)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(findBestAdjacentAttackTileNative(@truncate(rt.r[0]), rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(38);
    abi.setRegNz(&rt.r[0], @bitCast(findBestAdjacentAttackTileNative(@truncate(rt.r[0]), rt.r[1])));
    abi.retLr();
}

const CombatTradeResult = struct {
    accepted: bool,
    written: bool,
    score: i32,
};

fn computeAiCombatTradeScore() CombatTradeResult {
    const atk_ctx = types.addr.battle_ctx_attacker;
    const def_ctx = types.addr.battle_ctx_defender;
    const atk_unit = mem.readU32(atk_ctx);
    const def_unit = mem.readU32(def_ctx);

    var self_loss: i32 = mem.readI16(atk_ctx +% @offsetOf(types.BattleSideCtx, "dealt_damage"));
    if (mem.readI16(atk_ctx +% @offsetOf(types.BattleSideCtx, "remaining_hp")) == 0) {
        self_loss +%= 50;
    }
    const max_loss: i32 = @intCast(mem.readU8(mem.readU32(types.addr.ai_max_counter_loss_ptr)));
    if (self_loss >= max_loss) {
        return .{ .accepted = false, .written = false, .score = 0 };
    }

    var w: i32 = 1;
    const def_type = mem.readU8(def_unit);
    var used_capture_weight = false;
    if (def_type <= 2) {
        const map_ws = mem.cameraStateAddr();
        const def_x: u32 = mem.readU8(def_unit +% @offsetOf(types.UnitRecord, "tile_x"));
        const def_y: u32 = mem.readU8(def_unit +% @offsetOf(types.UnitRecord, "tile_y"));
        const tile_off = @as(u32, mem.readU16(map_ws +% types.MapWorkspace.row_table_off +% (def_y << 1))) +% def_x;
        if (mem.readI8(map_ws +% types.MapWorkspace.ai_zone_layer_off +% tile_off) != -1) {
            const occ = mem.readU8(map_ws +% types.MapWorkspace.unit_layer_off +% tile_off);
            const terrain_byte = mem.readU8(map_ws +% types.MapWorkspace.fog_overlay_layer_off +% tile_off);
            if (!unit.records.isUnitAlliedWithTileOwnerNative(occ, terrain_byte)) {
                used_capture_weight = true;
                const tid = terrain_byte & 0x1F;
                if (tid == 0x08) w = 0x20;
                if (tid == 0x0E or tid == 0x0A or tid == 0x0B) w <<= 3;
                const cap_prog: i32 = @intCast(mem.readU8(def_unit +% @offsetOf(types.UnitRecord, "state_flags")) >> 3);
                const hp_low: i32 = @intCast(mem.readU8(def_unit +% @offsetOf(types.UnitRecord, "hp_flags")) & 0x7F);
                const cap_val: i32 = if (hp_low == 0) cap_prog else cap_prog +% 1 +% bios.div(hp_low -% 1, 10);
                const mult: i32 = math.divSigned32(cap_val, 5) +% 1;
                w = w *% mult *% 100;
            }
        }
    }

    if (!used_capture_weight) {
        w = w *% 10;
        const def_stats = types.UnitStats.entryAddr(def_type);
        w = w *% (@as(i32, mem.readU8(def_stats +% types.UnitStats.cost_tier_off)) +% 9);
        if (mem.readU8(def_stats +% types.UnitStats.max_range_off) == 1) {
            w = w *% 10;
        } else {
            w = w *% 15;
        }
    }

    var def_loss: i32 = mem.readI16(def_ctx +% @offsetOf(types.BattleSideCtx, "dealt_damage"));
    if (mem.readI16(def_ctx +% @offsetOf(types.BattleSideCtx, "remaining_hp")) == 0 and def_loss <= 49) {
        def_loss = 50;
    }

    if (mem.readU8(types.UnitStats.entryAddr(def_type) +% types.UnitStats.unit_class_off) == 2) {
        if (mem.readU8(def_unit +% @offsetOf(types.UnitRecord, "cargo_b")) == 0) {
            w <<= 1;
        } else if (mem.readU8(def_unit +% @offsetOf(types.UnitRecord, "cargo_a")) == 0) {
            w >>= 3;
        }
    }

    const gain: i32 = def_loss *% (w >> 4);
    const atk_type = mem.readU8(atk_unit);
    const atk_tier: u32 = mem.readU8(types.UnitStats.entryAddr(atk_type) +% types.UnitStats.cost_tier_off);
    const atk_weight: i32 = mem.readI32(types.addr.ai_trade_cost_weights_table +% (atk_tier << 2));
    const net: i32 = gain -% (self_loss *% atk_weight);
    return .{ .accepted = net >= 0, .written = true, .score = net };
}

/// Evaluate simulated combat trade profitability, writing net score to `out_score_ptr` unless rejected by max-loss cap (`0x0805F948`).
pub fn evaluateAiCombatTradeNative(out_score_ptr: u32) i32 {
    const res = computeAiCombatTradeScore();
    if (res.written) mem.writeU32(out_score_ptr, @bitCast(res.score));
    return if (res.accepted) 0 else -1;
}

/// Evaluate combat trade into `*r0`, returning `0` or `-1` in `r0` (`0x0805F948`).
pub fn evaluateAiCombatTrade() callconv(.c) void {
    if (!abi.enter(0x0805F948)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(evaluateAiCombatTradeNative(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(27);
    abi.setRegNz(&rt.r[0], @bitCast(evaluateAiCombatTradeNative(rt.r[0])));
    abi.retLr();
}

/// Scan reachable tiles for valid attack targets and append 8-byte candidate records to `*addr.ai_attack_candidates_ptr` (`0x0805F7E0`).
pub fn collectAiAttackCandidatesNative(is_indirect: u32) i32 {
    const list_start = mem.readU32(types.addr.ai_attack_candidates_ptr);
    var out_ptr = list_start;
    const map_ws = mem.cameraStateAddr();
    const map_w: u32 = mem.readU16(map_ws);
    const map_h: u32 = mem.readU16(map_ws +% 2);
    const unit_list = mem.unitListBase();
    const active_army = mem.readU8(types.addr.active_cursor_state);
    const sel_id = mem.readU8(types.addr.selected_unit_idx);

    var y: u32 = 0;
    while (y < map_h) : (y += 1) {
        const reach_row = mem.readU32(types.addr.reachability_rows +% (y << 2));
        const row_off = mem.readU16(map_ws +% types.MapWorkspace.row_table_off +% (y << 1));
        var x: u32 = 0;
        while (x < map_w) : (x += 1) {
            if (mem.readI8(reach_row +% x) < 0) continue;
            const target_id = mem.readU8(map_ws +% types.MapWorkspace.unit_layer_off +% row_off +% x);
            if (target_id == 0) continue;
            if (unit.records.areUnitsSameTeamNative(@intCast(sel_id), @intCast(target_id))) continue;
            const target_type = mem.readU8(mem.unitRecordAddr(unit_list, target_id));
            if (target_type == 0x18 and map.terrain.isSubmergedUnitVisibleNative(target_id) == 0) continue;
            if (map.terrain.isTileVisibleInFogNative(active_army, @truncate(x), @truncate(y)) == 0) continue;

            var atk_x: u16 = 0;
            var atk_y: u16 = 0;
            if (is_indirect == 0) {
                const pos = findBestAdjacentAttackTilePos(target_id) orelse continue;
                atk_x = pos.x;
                atk_y = pos.y;
            } else {
                const u_ptr = mem.readU32(types.addr.active_unit_ptr);
                atk_x = mem.readU8(u_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
                atk_y = mem.readU8(u_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
            }

            battle.damage.simulateCombatAtNative(@intCast(sel_id), @intCast(target_id), atk_x, atk_y);
            if (mem.readI16(types.addr.battle_ctx_attacker +% @offsetOf(types.BattleSideCtx, "weapon_used")) == 0) continue;

            const trade = computeAiCombatTradeScore();
            const final_score: i32 = if (trade.accepted) trade.score else 0;
            mem.writeU16(out_ptr, target_id);
            mem.writeU16(out_ptr +% 2, @truncate(@as(u32, @bitCast(final_score))));
            mem.writeU16(out_ptr +% 4, atk_x);
            mem.writeU16(out_ptr +% 6, atk_y);
            out_ptr +%= 8;
        }
    }
    mem.writeU16(out_ptr, 0);
    return @as(i32, @bitCast(out_ptr -% mem.readU32(types.addr.ai_attack_candidates_ptr))) >> 3;
}

/// Collect AI attack candidates (`r0=is_indirect`), returning candidate count in `r0` (`0x0805F7E0`).
pub fn collectAiAttackCandidates() callconv(.c) void {
    if (!abi.enter(0x0805F7E0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(collectAiAttackCandidatesNative(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(12);
    abi.setRegNz(&rt.r[0], @bitCast(collectAiAttackCandidatesNative(rt.r[0])));
    abi.retLr();
}

/// Write `(x, y)` to `out_pos_ptr` if `(x, y)` is in-bounds, unoccupied (or self), reachable (`0..0x78`), and passable (`0x0805FD30`).
pub fn tryPickAdjacentPassableTileNative(x: i32, y: i32, out_pos_ptr: u32) void {
    if (x < 0 or y < 0) return;
    const map_ws = mem.cameraStateAddr();
    const map_w: i32 = @intCast(mem.readU16(map_ws));
    const map_h: i32 = @intCast(mem.readU16(map_ws +% 2));
    if (x >= map_w or y >= map_h) return;

    const ux: u32 = @intCast(x);
    const uy: u32 = @intCast(y);
    const tile_off = @as(u32, mem.readU16(map_ws +% types.MapWorkspace.row_table_off +% (uy << 1))) +% ux;
    const occ = mem.readU8(map_ws +% types.MapWorkspace.unit_layer_off +% tile_off);
    const sel = mem.readU8(types.addr.selected_unit_idx);
    if (occ != 0 and occ != sel) return;

    const reach = mem.readI8(mem.readU32(types.addr.reachability_rows +% (uy << 2)) +% ux);
    if (reach < 0 or reach == 0x79) return;

    const act_type = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
    const cost_tbl = mem.readU32(types.UnitStats.entryAddr(act_type) +% types.UnitStats.move_cost_table_ptr_off);
    const tid = mem.readU8(map_ws +% types.MapWorkspace.fog_overlay_layer_off +% tile_off) & 0x1F;
    if (mem.readU8(cost_tbl +% 0x1A +% tid) == 0) return;

    mem.writeU16(out_pos_ptr, @truncate(ux));
    mem.writeU16(out_pos_ptr +% 2, @truncate(uy));
}

/// Try picking adjacent passable tile `(i32(r0), i32(r1))` into `r2` (`0x0805FD30`).
pub fn tryPickAdjacentPassableTile() callconv(.c) void {
    if (!abi.enter(0x0805FD30)) return;
    if (comptime hal.config.is_native) {
        tryPickAdjacentPassableTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(8);
    tryPickAdjacentPassableTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2]);
    abi.retLr();
}

/// Find a reachable passable tile adjacent to `(x, y)` when `(x, y)` itself is passable for the active unit (`0x0805FC94`).
pub fn findAdjacentPassableTileNative(x: i32, y: i32, out_pos_ptr: u32) i32 {
    const act_type = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
    const cost_tbl = mem.readU32(types.UnitStats.entryAddr(act_type) +% types.UnitStats.move_cost_table_ptr_off);
    const map_ws = mem.cameraStateAddr();
    const ux: u32 = @bitCast(x);
    const uy: u32 = @bitCast(y);
    const tile_off = @as(u32, mem.readU16(map_ws +% types.MapWorkspace.row_table_off +% (uy << 1))) +% ux;
    const tid = mem.readU8(map_ws +% types.MapWorkspace.fog_overlay_layer_off +% tile_off) & 0x1F;
    if (mem.readU8(cost_tbl +% 0x1A +% tid) == 0) return -1;

    mem.writeU16(out_pos_ptr, 0x270F);
    const offsets = [_][2]i32{ .{ -1, 0 }, .{ 1, 0 }, .{ 0, -1 }, .{ 0, 1 } };
    for (offsets) |d| {
        tryPickAdjacentPassableTileNative(x + d[0], y + d[1], out_pos_ptr);
    }
    return if (mem.readU16(out_pos_ptr) == 0x270F) -1 else 0;
}

/// Find adjacent passable tile near `(i32(r0), i32(r1))` into `r2`, returning `0` or `-1` in `r0` (`0x0805FC94`).
pub fn findAdjacentPassableTile() callconv(.c) void {
    if (!abi.enter(0x0805FC94)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(findAdjacentPassableTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2]));
        abi.retLr();
        return;
    }
    abi.fetches(35);
    abi.setRegNz(&rt.r[0], @bitCast(findAdjacentPassableTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2])));
    abi.retLr();
}

/// Check `army_id` HQ reachability and update `*best_dist_ptr` and `*out_pos_ptr` if closer (`0x0805FF00`).
pub fn checkArmyHqDistanceNative(army_id: u8, best_dist_ptr: u32, out_pos_ptr: u32) void {
    if (unit.records.isArmyAliveNative(army_id) == 0) return;
    if (!unit.records.armyHasHqNative(army_id)) return;
    const army_entry = mem.entitySlotAddr(mem.entityTableBase(), army_id);
    const hq_x = mem.readU8(army_entry +% @as(u32, @offsetOf(types.UnitEntity, "hq_x")));
    const hq_y = mem.readU8(army_entry +% @as(u32, @offsetOf(types.UnitEntity, "hq_y")));
    const dist = mem.readI8(mem.readU32(types.addr.reachability_rows +% (@as(u32, hq_y) << 2)) +% hq_x);
    if (dist < 0) return;
    if (@as(i32, dist) < @as(i32, mem.readI16(best_dist_ptr))) {
        mem.writeI16(best_dist_ptr, @as(i16, dist));
        mem.writeU16(out_pos_ptr, hq_x);
        mem.writeU16(out_pos_ptr +% 2, hq_y);
    }
}

/// Check `u8(r0)` HQ distance against `r1` (`*i16`) and update `r2` (`*Pos`) (`0x0805FF00`).
pub fn checkArmyHqDistance() callconv(.c) void {
    if (!abi.enter(0x0805FF00)) return;
    if (comptime hal.config.is_native) {
        checkArmyHqDistanceNative(@truncate(rt.r[0]), rt.r[1], rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(16);
    checkArmyHqDistanceNative(@truncate(rt.r[0]), rt.r[1], rt.r[2]);
    abi.retLr();
}

/// Find the closest reachable enemy army HQ tile into `out_pos_ptr`, returning `0` if found or `-1` (`0x0805FE38`).
pub fn findNearestEnemyHqTileNative(out_pos_ptr: u32) i32 {
    var best_dist: i16 = 0x7FFF;
    const active_army: u32 = mem.readU16(types.addr.active_cursor_state);
    const enemy_mask = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), active_army) +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")));
    for (1..5) |army_idx| {
        const army_id: u8 = @intCast(army_idx);
        const bit: u8 = @as(u8, 1) << @intCast(army_idx - 1);
        if ((enemy_mask & bit) == 0) continue;
        if (unit.records.isArmyAliveNative(army_id) == 0) continue;
        if (!unit.records.armyHasHqNative(army_id)) continue;
        const army_entry = mem.entitySlotAddr(mem.entityTableBase(), army_id);
        const hq_x = mem.readU8(army_entry +% @as(u32, @offsetOf(types.UnitEntity, "hq_x")));
        const hq_y = mem.readU8(army_entry +% @as(u32, @offsetOf(types.UnitEntity, "hq_y")));
        const dist = mem.readI8(mem.readU32(types.addr.reachability_rows +% (@as(u32, hq_y) << 2)) +% hq_x);
        if (dist < 0) continue;
        if (@as(i32, dist) < @as(i32, best_dist)) {
            best_dist = @as(i16, dist);
            mem.writeU16(out_pos_ptr, hq_x);
            mem.writeU16(out_pos_ptr +% 2, hq_y);
        }
    }
    return if (best_dist == 0x7FFF) -1 else 0;
}

/// Find nearest reachable enemy HQ tile into `r0`, returning `0` or `-1` in `r0` (`0x0805FE38`).
pub fn findNearestEnemyHqTile() callconv(.c) void {
    if (!abi.enter(0x0805FE38)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(findNearestEnemyHqTileNative(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(26);
    abi.setRegNz(&rt.r[0], @bitCast(findNearestEnemyHqTileNative(rt.r[0])));
    abi.retLr();
}

/// Collect reachable non-allied capturable properties into `out_nodes_ptr`, returning entry count (`0x08060858`).
pub fn collectReachableCapturablePropertiesNative(out_nodes_ptr: u32) i32 {
    var out_ptr = out_nodes_ptr;
    const map_ws = mem.cameraStateAddr();
    const map_w: u32 = mem.readU16(map_ws);
    const map_h: u32 = mem.readU16(map_ws +% 2);
    const sel_id = mem.readU8(types.addr.selected_unit_idx);

    var y: u32 = 0;
    while (y < map_h) : (y += 1) {
        const reach_row = mem.readU32(types.addr.reachability_rows +% (y << 2));
        const row_off = mem.readU16(map_ws +% types.MapWorkspace.row_table_off +% (y << 1));
        var x: u32 = 0;
        while (x < map_w) : (x += 1) {
            const reach = mem.readI8(reach_row +% x);
            if (reach < 0) continue;
            const terrain_byte = mem.readU8(map_ws +% types.MapWorkspace.fog_overlay_layer_off +% row_off +% x);
            if (mem.readU8(types.addr.ai_capture_terrain_table +% (terrain_byte & 0x1F)) == 0) continue;
            if (unit.records.isUnitAlliedWithTileOwnerNative(sel_id, terrain_byte)) continue;
            mem.writeU8(out_ptr, @truncate(x));
            mem.writeU8(out_ptr +% 1, @truncate(y));
            mem.writeI16(out_ptr +% 2, @as(i16, reach));
            out_ptr +%= 4;
        }
    }
    mem.writeU16(out_ptr +% 2, 0xFFFF);
    return @as(i32, @bitCast(out_ptr -% out_nodes_ptr)) >> 2;
}

/// Collect reachable capturable property nodes into `r0`, returning count in `r0` (`0x08060858`).
pub fn collectReachableCapturableProperties() callconv(.c) void {
    if (!abi.enter(0x08060858)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(collectReachableCapturablePropertiesNative(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(15);
    abi.setRegNz(&rt.r[0], @bitCast(collectReachableCapturablePropertiesNative(rt.r[0])));
    abi.retLr();
}

/// Expand the reachability frontier for the active unit's min/max attack range (`0x08060938`).
pub fn expandReachabilityByActiveUnitRangeNative() void {
    const u_type = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
    const stats = types.UnitStats.entryAddr(u_type);
    const max_r = mem.readU8(stats +% types.UnitStats.max_range_off);
    const iters: u32 = if (max_r <= 1) mem.readU8(stats +% types.UnitStats.min_range_off) else max_r;
    var i: u32 = 0;
    while (i < iters) : (i += 1) {
        pathfinding.expandReachableFrontierNative(0x79 +% @as(u8, @truncate(i)));
    }
}

/// Expand reachability frontier for active unit's attack range (`0x08060938`).
pub fn expandReachabilityByActiveUnitRange() callconv(.c) void {
    if (!abi.enter(0x08060938)) return;
    if (comptime hal.config.is_native) {
        expandReachabilityByActiveUnitRangeNative();
        abi.retLr();
        return;
    }
    abi.fetches(14);
    expandReachabilityByActiveUnitRangeNative();
    abi.retLr();
}

/// Pop lowest-score targets from `node_list_ptr` until finding a zone whose `role_slot` count <= quota, then increment it and write `{x, y}` (`0x08060980`).
pub fn assignAiZoneTargetFromNodeListNative(total_units: i32, target_count: i32, role_slot: u8, node_list_ptr: u32, out_pos_ptr: u32) void {
    const cap = mem.readI32(types.addr.ai_zone_quota_cap);
    const denom = if (target_count > cap) cap else target_count;
    const quota = math.divSigned32(total_units, denom);
    const map_ws = mem.cameraStateAddr();
    const zone_table = mem.readU32(types.addr.ai_zone_table_ptr);

    while (popLowestScoreTileEntryNative(node_list_ptr)) |pos| {
        const tile_off = @as(u32, mem.readU16(map_ws +% types.MapWorkspace.row_table_off +% (@as(u32, pos.y) << 1))) +% pos.x;
        const zone_id: i32 = mem.readI8(map_ws +% types.MapWorkspace.ai_zone_layer_off +% tile_off);
        const slot_ptr = zone_table +% @as(u32, @bitCast(zone_id << 3)) +% 3 +% role_slot;
        const assigned = mem.readU8(slot_ptr);
        if (quota >= @as(i32, assigned)) {
            mem.writeU8(slot_ptr, assigned +% 1);
            mem.writeU16(out_pos_ptr, pos.x);
            mem.writeU16(out_pos_ptr +% 2, pos.y);
            return;
        }
    }
}

/// Assign AI zone target from `r3=node_list_ptr` into `[sp]=out_pos_ptr` (`0x08060980`).
pub fn assignAiZoneTargetFromNodeList() callconv(.c) void {
    if (!abi.enter(0x08060980)) return;
    const out_pos_ptr = mem.readU32(rt.r[13]);
    if (comptime hal.config.is_native) {
        assignAiZoneTargetFromNodeListNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), @truncate(rt.r[2]), rt.r[3], out_pos_ptr);
        abi.retLr();
        return;
    }
    abi.fetches(17);
    assignAiZoneTargetFromNodeListNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), @truncate(rt.r[2]), rt.r[3], out_pos_ptr);
    abi.retLr();
}

/// Map `val` into 1-based AI funds tier `1..5` via `addr.ai_funds_tier_thresholds` (`0x08060ED8`).
pub fn getAiFundsTierNative(val: u16) u8 {
    for (0..5) |i| {
        if (val <= mem.readU16(types.addr.ai_funds_tier_thresholds +% (@as(u32, @intCast(i)) << 1))) {
            return @intCast(i + 1);
        }
    }
    return 5;
}

/// Return 1-based AI funds tier for `u16(r0)` in `r0` (`0x08060ED8`).
pub fn getAiFundsTier() callconv(.c) void {
    if (!abi.enter(0x08060ED8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getAiFundsTierNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(11);
    abi.setRegNz(&rt.r[0], getAiFundsTierNative(@truncate(rt.r[0])));
    abi.retLr();
}

/// Collect reachable friendly repair/supply properties (or reefs when flagged in supply layer) into `out_nodes_ptr` (`0x08060F14`).
pub fn collectReachableFriendlyRepairOrSupplyTilesNative(out_nodes_ptr: u32) void {
    var out_ptr = out_nodes_ptr;
    const map_ws = mem.cameraStateAddr();
    const map_w: u32 = mem.readU16(map_ws);
    const map_h: u32 = mem.readU16(map_ws +% 2);
    const owner_mask = mem.readU16(types.addr.active_army_owner_mask);

    var y: u32 = 0;
    while (y < map_h) : (y += 1) {
        const reach_row = mem.readU32(types.addr.reachability_rows +% (y << 2));
        const row_off = mem.readU16(map_ws +% types.MapWorkspace.row_table_off +% (y << 1));
        var x: u32 = 0;
        while (x < map_w) : (x += 1) {
            const reach = mem.readI8(reach_row +% x);
            if (reach < 0) continue;
            const tile_off = @as(u32, row_off) +% x;
            const terrain_byte = mem.readU8(map_ws +% types.MapWorkspace.fog_overlay_layer_off +% tile_off);
            const tid = terrain_byte & 0x1F;
            const owned_prop = mem.readU8(types.addr.ai_capture_terrain_table +% tid) != 0 and @as(u16, terrain_byte & 0xE0) == owner_mask;
            if (!owned_prop and tid != 0x10) continue;
            if (mem.readU8(map_ws +% types.MapWorkspace.ai_supply_layer_off +% tile_off) == 0) continue;
            mem.writeU8(out_ptr, @truncate(x));
            mem.writeU8(out_ptr +% 1, @truncate(y));
            mem.writeI16(out_ptr +% 2, @as(i16, reach));
            out_ptr +%= 4;
        }
    }
    mem.writeU16(out_ptr +% 2, 0xFFFF);
}

/// Collect reachable friendly repair/supply tiles into `r0` (`0x08060F14`).
pub fn collectReachableFriendlyRepairOrSupplyTiles() callconv(.c) void {
    if (!abi.enter(0x08060F14)) return;
    if (comptime hal.config.is_native) {
        collectReachableFriendlyRepairOrSupplyTilesNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(15);
    collectReachableFriendlyRepairOrSupplyTilesNative(rt.r[0]);
    abi.retLr();
}

const ActiveArmyTileKind = enum { infantry, lander };

fn collectReachableActiveArmyUnitTilesNative(out_nodes_ptr: u32, comptime kind: ActiveArmyTileKind) void {
    var out_ptr = out_nodes_ptr;
    const map_ws = mem.cameraStateAddr();
    const map_w: u32 = mem.readU16(map_ws);
    const map_h: u32 = mem.readU16(map_ws +% 2);
    const active_base = mem.readU16(types.addr.active_army_unit_base);
    const unit_list = mem.unitListBase();

    var y: u32 = 0;
    while (y < map_h) : (y += 1) {
        const reach_row = mem.readU32(types.addr.reachability_rows +% (y << 2));
        const row_off = mem.readU16(map_ws +% types.MapWorkspace.row_table_off +% (y << 1));
        var x: u32 = 0;
        while (x < map_w) : (x += 1) {
            const reach = mem.readI8(reach_row +% x);
            if (reach < 0) continue;
            const u_id = mem.readU8(map_ws +% types.MapWorkspace.unit_layer_off +% row_off +% x);
            if (u_id == 0) continue;
            if (@as(u16, u_id & 0xC0) != active_base) continue;
            const u_type = mem.readU8(mem.unitRecordAddr(unit_list, u_id));
            const matched = switch (kind) {
                .infantry => u_type <= 2,
                .lander => u_type == 0x17,
            };
            if (!matched) continue;
            if (mem.readU8(types.addr.ai_unit_assigned_flags +% (u_id & 0x3F)) != 0) continue;
            mem.writeU8(out_ptr, @truncate(x));
            mem.writeU8(out_ptr +% 1, @truncate(y));
            mem.writeI16(out_ptr +% 2, @as(i16, reach));
            out_ptr +%= 4;
        }
    }
    mem.writeU16(out_ptr +% 2, 0xFFFF);
}

/// Collect reachable unassigned active-army infantry/mech tiles into `out_nodes_ptr` (`0x0806103C`).
pub fn collectReachableActiveArmyInfantryTilesNative(out_nodes_ptr: u32) void {
    collectReachableActiveArmyUnitTilesNative(out_nodes_ptr, .infantry);
}

/// Collect reachable unassigned active-army infantry/mech tiles into `r0` (`0x0806103C`).
pub fn collectReachableActiveArmyInfantryTiles() callconv(.c) void {
    if (!abi.enter(0x0806103C)) return;
    if (comptime hal.config.is_native) {
        collectReachableActiveArmyInfantryTilesNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(13);
    collectReachableActiveArmyInfantryTilesNative(rt.r[0]);
    abi.retLr();
}

/// Collect reachable unassigned active-army lander tiles into `out_nodes_ptr` (`0x0806112C`).
pub fn collectReachableActiveArmyLanderTilesNative(out_nodes_ptr: u32) void {
    collectReachableActiveArmyUnitTilesNative(out_nodes_ptr, .lander);
}

/// Collect reachable unassigned active-army lander tiles into `r0` (`0x0806112C`).
pub fn collectReachableActiveArmyLanderTiles() callconv(.c) void {
    if (!abi.enter(0x0806112C)) return;
    if (comptime hal.config.is_native) {
        collectReachableActiveArmyLanderTilesNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(13);
    collectReachableActiveArmyLanderTilesNative(rt.r[0]);
    abi.retLr();
}

/// Find highest-priority lowest-fuel reachable resupply target in the active army into `*out_unit_idx_ptr` (`-1` if none) (`0x08061710`).
pub fn findBestResupplyTargetUnitNative(out_unit_idx_ptr: u32) void {
    mem.writeU32(out_unit_idx_ptr, 0xFFFF_FFFF);
    const base_idx = mem.readU16(types.addr.active_army_unit_base);
    if (base_idx >= base_idx +% 0x40) return;

    var best_score: i16 = 0x7FFF;
    const unit_list = mem.unitListBase();
    const active_ptr = mem.readU32(types.addr.active_unit_ptr);
    for (0..64) |i| {
        const unit_idx = @as(u32, base_idx) +% @as(u32, @intCast(i));
        const u_ptr = mem.unitRecordAddr(unit_list, unit_idx);
        const u_type = mem.readU8(u_ptr);
        if (u_type == 0) continue;
        if (mem.readU8(types.addr.supply_eligible_table +% u_type) == 0) continue;
        if ((mem.readU8(u_ptr +% @offsetOf(types.UnitRecord, "status")) & types.UnitRecord.status_carried_mask) != 0) continue;
        if ((mem.readU8(u_ptr +% @offsetOf(types.UnitRecord, "capture_pts")) & 0x07) != 1) continue;
        if (u_ptr == active_ptr) continue;
        const ux = mem.readU8(u_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
        const uy = mem.readU8(u_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
        if (mem.readI8(mem.readU32(types.addr.reachability_rows +% (@as(u32, uy) << 2)) +% ux) < 0) continue;
        const prio: u32 = 5 -% mem.readU8(types.addr.ai_resupply_priority_table +% u_type);
        const hi: u32 = (prio << 20) >> 16;
        const fuel: u32 = mem.readU8(u_ptr +% @offsetOf(types.UnitRecord, "fuel")) & 0x7F;
        const score: i16 = @truncate(@as(i32, @bitCast(fuel +% hi)));
        if (score < best_score) {
            best_score = score;
            mem.writeU32(out_unit_idx_ptr, unit_idx);
        }
    }
}

/// Find best resupply target unit index into `*r0` (`0x08061710`).
pub fn findBestResupplyTargetUnit() callconv(.c) void {
    if (!abi.enter(0x08061710)) return;
    if (comptime hal.config.is_native) {
        findBestResupplyTargetUnitNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(20);
    findBestResupplyTargetUnitNative(rt.r[0]);
    abi.retLr();
}

/// Return `1` if `(x, y)` lies within the `5x5` neighborhood around any enemy army HQ (`0x080619F8`).
pub fn isTileNearEnemyHqNative(x: u16, y: u16) u8 {
    const active_army: u32 = mem.readU16(types.addr.active_cursor_state);
    const entity_tbl = mem.entityTableBase();
    const enemy_mask = mem.readU8(mem.entitySlotAddr(entity_tbl, active_army) +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")));
    for (0..4) |i| {
        if (((enemy_mask >> @as(u3, @intCast(i))) & 1) == 0) continue;
        const entry = mem.entitySlotAddr(entity_tbl, i + 1);
        const hx: u16 = mem.readU8(entry +% @as(u32, @offsetOf(types.UnitEntity, "hq_x")));
        const hy: u16 = mem.readU8(entry +% @as(u32, @offsetOf(types.UnitEntity, "hq_y")));
        const dx: u16 = x -% hx +% 2;
        const dy: u16 = y -% hy +% 2;
        if (dx <= 4 and dy <= 4) return 1;
    }
    return 0;
}

/// Return `1` in `r0` if `(u16(r0), u16(r1))` is near any enemy HQ (`0x080619F8`).
pub fn isTileNearEnemyHq() callconv(.c) void {
    if (!abi.enter(0x080619F8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isTileNearEnemyHqNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(18);
    abi.setRegNz(&rt.r[0], isTileNearEnemyHqNative(@truncate(rt.r[0]), @truncate(rt.r[1])));
    abi.retLr();
}

/// Return `1` if the active AI unit can legally stop on `(x, y)` given occupancy, production blocking, and HQ proximity (`0x080604D0`).
pub fn canActiveUnitStopOnTileNative(x: i16, y: i16) u8 {
    const map_ws = mem.cameraStateAddr();
    const uy: u32 = @bitCast(@as(i32, y));
    const ux: u32 = @bitCast(@as(i32, x));
    const tile_off = @as(u32, mem.readU16(map_ws +% types.MapWorkspace.row_table_off +% (uy << 1))) +% ux;
    const occ = mem.readU8(map_ws +% types.MapWorkspace.unit_layer_off +% tile_off);
    if (occ != 0 and occ != mem.readU8(types.addr.selected_unit_idx)) return 0;

    const tile_byte = mem.readU8(map_ws +% types.MapWorkspace.fog_overlay_layer_off +% tile_off);
    const tid = tile_byte & 0x1F;
    if (mem.readU8(types.addr.ai_capture_terrain_table +% tid) == 0) return 1;

    const owner_bits = tile_byte & 0xE0;
    if (@as(u16, owner_bits) == mem.readU16(types.addr.active_army_owner_mask)) {
        const prod_flag = mem.readU8(types.addr.ai_production_terrain_table +% tid);
        if (prod_flag == 0) return 1;
        if (prod_flag == mem.readU8(types.addr.ai_active_unit_role_50dc)) return 1;
        return if ((mem.readU8(types.addr.ai_flags_5008) & 0x02) != 0) 1 else 0;
    }
    if (owner_bits == 0) return 0;
    const act_type = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
    if (act_type <= 2) return 1;
    return isTileNearEnemyHqNative(@bitCast(x), @bitCast(y));
}

/// Return `1` in `r0` if active AI unit can stop on `(i16(r0), i16(r1))` (`0x080604D0`).
pub fn canActiveUnitStopOnTile() callconv(.c) void {
    if (!abi.enter(0x080604D0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = canActiveUnitStopOnTileNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1]))));
        abi.retLr();
        return;
    }
    abi.fetches(23);
    abi.setRegNz(&rt.r[0], canActiveUnitStopOnTileNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1])))));
    abi.retLr();
}

/// Cache the active unit's AI role in `addr.ai_active_unit_role_50dc` (clearing role 4 when flag9 low bits == 0) (`0x08061A64`).
pub fn updateAiActiveUnitRoleNative() void {
    const u_ptr = mem.readU32(types.addr.active_unit_ptr);
    const u_type = mem.readU8(u_ptr);
    const role = mem.readU8(types.addr.ai_unit_role_table +% u_type);
    if (role == 4 and (mem.readU8(u_ptr +% @as(u32, @offsetOf(types.UnitRecord, "capture_pts"))) & 0x07) == 0) {
        mem.writeU8(types.addr.ai_active_unit_role_50dc, 0);
    } else {
        mem.writeU8(types.addr.ai_active_unit_role_50dc, role);
    }
}

/// Update `addr.ai_active_unit_role_50dc` for active unit (`0x08061A64`).
pub fn updateAiActiveUnitRole() callconv(.c) void {
    if (!abi.enter(0x08061A64)) return;
    if (comptime hal.config.is_native) {
        updateAiActiveUnitRoleNative();
        abi.retLr();
        return;
    }
    abi.fetches(13);
    updateAiActiveUnitRoleNative();
    abi.retLr();
}

fn isShoreOrPortCandidate(x: i32, y: i32) bool {
    if (x < 0 or y < 0) return false;
    const map_ws = mem.cameraStateAddr();
    const map_w: i32 = @intCast(mem.readU16(map_ws));
    const map_h: i32 = @intCast(mem.readU16(map_ws +% 2));
    if (x >= map_w or y >= map_h) return false;

    const ux: u32 = @intCast(x);
    const uy: u32 = @intCast(y);
    const tile_off = @as(u32, mem.readU16(map_ws +% types.MapWorkspace.row_table_off +% (uy << 1))) +% ux;
    const occ = mem.readU8(map_ws +% types.MapWorkspace.unit_layer_off +% tile_off);
    if (occ != 0 and occ != mem.readU8(types.addr.selected_unit_idx)) return false;

    const reach = mem.readI8(mem.readU32(types.addr.reachability_rows +% (uy << 2)) +% ux);
    if (reach < 0 or reach == 0x78 or reach == 0x79) return false;

    const tid = mem.readU8(map_ws +% types.MapWorkspace.fog_overlay_layer_off +% tile_off) & 0x1F;
    return tid == 0x0D or tid == 0x0B;
}

/// Write `(x, y)` to `out_pos_ptr` if `(x, y)` is in-bounds, open/self-occupied, reachable (`!= 0x78, 0x79`), and shoal or port (`0x08061E14`).
pub fn tryPickAdjacentShoreOrPortTileNative(x: i32, y: i32, out_pos_ptr: u32) void {
    if (!isShoreOrPortCandidate(x, y)) return;
    mem.writeU16(out_pos_ptr, @truncate(@as(u32, @intCast(x))));
    mem.writeU16(out_pos_ptr +% 2, @truncate(@as(u32, @intCast(y))));
}

/// Try picking adjacent shore/port tile `(i32(r0), i32(r1))` into `r2` (`0x08061E14`).
pub fn tryPickAdjacentShoreOrPortTile() callconv(.c) void {
    if (!abi.enter(0x08061E14)) return;
    if (comptime hal.config.is_native) {
        tryPickAdjacentShoreOrPortTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(8);
    tryPickAdjacentShoreOrPortTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2]);
    abi.retLr();
}

/// Find a reachable shore or port tile adjacent to `(x, y)` into `out_pos_ptr`, returning `1` if found or `0` (`0x08061DC0`).
pub fn findAdjacentShoreOrPortTileNative(x: i32, y: i32, out_pos_ptr: u32) u8 {
    mem.writeU16(out_pos_ptr, 0x270F);
    const offsets = [_][2]i32{ .{ -1, 0 }, .{ 1, 0 }, .{ 0, -1 }, .{ 0, 1 } };
    for (offsets) |d| {
        tryPickAdjacentShoreOrPortTileNative(x + d[0], y + d[1], out_pos_ptr);
    }
    return if (mem.readU16(out_pos_ptr) == 0x270F) 0 else 1;
}

/// Find adjacent shore/port tile for `(i32(r0), i32(r1))` into `r2`, returning `1`/`0` in `r0` (`0x08061DC0`).
pub fn findAdjacentShoreOrPortTile() callconv(.c) void {
    if (!abi.enter(0x08061DC0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = findAdjacentShoreOrPortTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(15);
    abi.setRegNz(&rt.r[0], findAdjacentShoreOrPortTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2]));
    abi.retLr();
}

/// Collect reachable unassigned active-army units eligible for shore/port cargo pickup (`0x0806164C`).
pub fn collectReachableCargoPickupUnitsNative(out_nodes_ptr: u32) void {
    var out_ptr = out_nodes_ptr;
    const base_idx: u32 = mem.readU16(types.addr.active_army_unit_base);
    if (base_idx >= base_idx +% 0x40) {
        mem.writeU16(out_ptr +% 2, 0xFFFF);
        return;
    }
    const unit_list = mem.unitListBase();
    for (0..64) |i| {
        const idx = base_idx +% @as(u32, @intCast(i));
        const u_ptr = mem.unitRecordAddr(unit_list, idx);
        if (mem.readU8(u_ptr) == 0) continue;
        if ((mem.readU8(u_ptr +% @as(u32, @offsetOf(types.UnitRecord, "capture_pts"))) & 0x38) != 0x18) continue;
        if (mem.readU8(types.addr.ai_unit_assigned_flags +% (idx & 0x3F)) != 0) continue;
        const ux = mem.readU8(u_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
        const uy = mem.readU8(u_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
        const reach = mem.readI8(mem.readU32(types.addr.reachability_rows +% (@as(u32, uy) << 2)) +% ux);
        if (reach == -1) continue;
        var has_adj = false;
        const offsets = [_][2]i32{ .{ -1, 0 }, .{ 1, 0 }, .{ 0, -1 }, .{ 0, 1 } };
        for (offsets) |d| {
            if (isShoreOrPortCandidate(@as(i32, ux) + d[0], @as(i32, uy) + d[1])) {
                has_adj = true;
                break;
            }
        }
        if (!has_adj) continue;
        mem.writeU8(out_ptr, ux);
        mem.writeU8(out_ptr +% 1, uy);
        mem.writeI16(out_ptr +% 2, @as(i16, reach));
        out_ptr +%= 4;
    }
    mem.writeU16(out_ptr +% 2, 0xFFFF);
}

/// Collect reachable cargo pickup unit nodes into `r0` (`0x0806164C`).
pub fn collectReachableCargoPickupUnits() callconv(.c) void {
    if (!abi.enter(0x0806164C)) return;
    if (comptime hal.config.is_native) {
        collectReachableCargoPickupUnitsNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(13);
    collectReachableCargoPickupUnitsNative(rt.r[0]);
    abi.retLr();
}

/// Collect active-army landers with fewer than 2 cargo slots used (`capture_pts >> 6 <= 1`) into `out_nodes_ptr` (`0x08061808`).
pub fn collectActiveArmyAvailableLandersNative(out_nodes_ptr: u32) i32 {
    var out_ptr = out_nodes_ptr;
    const base_idx: u32 = mem.readU16(types.addr.active_army_unit_base);
    if (base_idx < base_idx +% 0x40) {
        const unit_list = mem.unitListBase();
        for (0..64) |i| {
            const u_ptr = mem.unitRecordAddr(unit_list, base_idx +% @as(u32, @intCast(i)));
            if (mem.readU8(u_ptr) != 0x17) continue;
            if ((mem.readU8(u_ptr +% @as(u32, @offsetOf(types.UnitRecord, "capture_pts"))) >> 6) > 1) continue;
            mem.writeU8(out_ptr, mem.readU8(u_ptr +% @offsetOf(types.UnitRecord, "tile_x")));
            mem.writeU8(out_ptr +% 1, mem.readU8(u_ptr +% @offsetOf(types.UnitRecord, "tile_y")));
            mem.writeU16(out_ptr +% 2, 0);
            out_ptr +%= 4;
        }
    }
    mem.writeU16(out_ptr +% 2, 0xFFFF);
    return @as(i32, @bitCast(out_ptr -% mem.readU32(types.addr.ai_node_list_ptr))) >> 2;
}

/// Collect active-army available landers into `r0`, returning count relative to `*ai_node_list_ptr` (`0x08061808`).
pub fn collectActiveArmyAvailableLanders() callconv(.c) void {
    if (!abi.enter(0x08061808)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(collectActiveArmyAvailableLandersNative(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(15);
    abi.setRegNz(&rt.r[0], @bitCast(collectActiveArmyAvailableLandersNative(rt.r[0])));
    abi.retLr();
}

fn isOpenNonPropertyCandidate(x: i32, y: i32) bool {
    if (x < 0 or y < 0) return false;
    const map_ws = mem.cameraStateAddr();
    const map_w: i32 = @intCast(mem.readU16(map_ws));
    const map_h: i32 = @intCast(mem.readU16(map_ws +% 2));
    if (x >= map_w or y >= map_h) return false;

    const ux: u32 = @intCast(x);
    const uy: u32 = @intCast(y);
    const tile_off = @as(u32, mem.readU16(map_ws +% types.MapWorkspace.row_table_off +% (uy << 1))) +% ux;
    if (mem.readU8(map_ws +% types.MapWorkspace.unit_layer_off +% tile_off) != 0) return false;
    if (mem.readI8(mem.readU32(types.addr.reachability_rows +% (uy << 2)) +% ux) < 0) return false;

    const tid = mem.readU8(map_ws +% types.MapWorkspace.fog_overlay_layer_off +% tile_off) & 0x1F;
    return tid != 0x0D and tid != 0x0B and mem.readU8(types.addr.ai_capture_terrain_table +% tid) == 0;
}

/// Write `(x, y)` to `out_pos_ptr` if `(x, y)` is in-bounds, empty, reachable, and non-shore/non-port/non-property (`0x08063210`).
pub fn tryPickAdjacentOpenNonPropertyTileNative(x: i32, y: i32, out_pos_ptr: u32) void {
    if (!isOpenNonPropertyCandidate(x, y)) return;
    mem.writeU16(out_pos_ptr, @truncate(@as(u32, @intCast(x))));
    mem.writeU16(out_pos_ptr +% 2, @truncate(@as(u32, @intCast(y))));
}

/// Try picking open non-property tile `(i32(r0), i32(r1))` into `r2` (`0x08063210`).
pub fn tryPickAdjacentOpenNonPropertyTile() callconv(.c) void {
    if (!abi.enter(0x08063210)) return;
    if (comptime hal.config.is_native) {
        tryPickAdjacentOpenNonPropertyTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(8);
    tryPickAdjacentOpenNonPropertyTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2]);
    abi.retLr();
}

/// Replace `*pos_ptr` `{x, y}` with an adjacent reachable open non-property tile if one exists, returning `1` or `0` (`0x0806198C`).
pub fn findAdjacentOpenNonPropertyTileNative(pos_ptr: u32) u8 {
    const cx: i32 = @intCast(mem.readU16(pos_ptr));
    const cy: i32 = @intCast(mem.readU16(pos_ptr +% 2));
    var best_x: u16 = 0x270F;
    var best_y: u16 = 0;
    const offsets = [_][2]i32{ .{ -1, 0 }, .{ 1, 0 }, .{ 0, -1 }, .{ 0, 1 } };
    for (offsets) |d| {
        const nx = cx + d[0];
        const ny = cy + d[1];
        if (isOpenNonPropertyCandidate(nx, ny)) {
            best_x = @truncate(@as(u32, @intCast(nx)));
            best_y = @truncate(@as(u32, @intCast(ny)));
        }
    }
    if (best_x == 0x270F) return 0;
    mem.writeU16(pos_ptr, best_x);
    mem.writeU16(pos_ptr +% 2, best_y);
    return 1;
}

/// Replace `*r0` `{x, y}` with adjacent open non-property tile if found, returning `1`/`0` in `r0` (`0x0806198C`).
pub fn findAdjacentOpenNonPropertyTile() callconv(.c) void {
    if (!abi.enter(0x0806198C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = findAdjacentOpenNonPropertyTileNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(18);
    abi.setRegNz(&rt.r[0], findAdjacentOpenNonPropertyTileNative(rt.r[0]));
    abi.retLr();
}

/// Return transport move domain category (`1` for domain `2`, `2` for domain `4`, else `0`) for `*addr.ai_prod_denom_5104` (`0x080625CC`).
pub fn getAiTransportMoveDomainCategoryNative() u8 {
    const u_type = mem.readU32(types.addr.ai_prod_denom_5104);
    const domain = mem.readU8(types.addr.unit_stats_table +% u_type *% types.unit_stats_stride +% types.UnitStats.move_domain_off);
    return if (domain == 2) 1 else if (domain == 4) 2 else 0;
}

/// Return AI transport move domain category (`0/1/2`) in `r0` (`0x080625CC`).
pub fn getAiTransportMoveDomainCategory() callconv(.c) void {
    if (!abi.enter(0x080625CC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getAiTransportMoveDomainCategoryNative();
        abi.retLr();
        return;
    }
    abi.fetches(12);
    abi.setRegNz(&rt.r[0], getAiTransportMoveDomainCategoryNative());
    abi.retLr();
}

/// Queue T-Copter (`0x14`) in `ai_scratch_50f0 + 6` when Airport available and active ratio is below profile threshold (`0x080670A0`).
pub fn evaluateAiTCopterNeedNative() void {
    if (countAiBuildQueueByTypeNative(4) == 0) return;
    const cnt: i32 = @bitCast(countActiveArmyUnitsByTypeNative(0x14));
    const denom = mem.readI32(types.addr.ai_prod_denom_5104);
    const pct: i32 = if (denom == 0) 100 else math.divSigned32(cnt *% 100, denom);
    if (pct < @as(i32, mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 4))) {
        mem.writeU8(types.addr.ai_scratch_50f0 +% 6, 0x14);
    }
}

/// Evaluate T-Copter production need (`0x080670A0`).
pub fn evaluateAiTCopterNeed() callconv(.c) void {
    if (!abi.enter(0x080670A0)) return;
    if (comptime hal.config.is_native) {
        evaluateAiTCopterNeedNative();
        abi.retLr();
        return;
    }
    abi.fetches(6);
    evaluateAiTCopterNeedNative();
    abi.retLr();
}

/// Queue APC (`0x07`) in `ai_scratch_50f0 + 6` when Base available and active ratio is below profile threshold (`0x080670EC`).
pub fn evaluateAiApcNeedNative() void {
    if (countAiBuildQueueByTypeNative(2) == 0) return;
    const cnt: i32 = @bitCast(countActiveArmyUnitsByTypeNative(0x07));
    const denom = mem.readI32(types.addr.ai_prod_denom_5104);
    const pct: i32 = if (denom == 0) 100 else math.divSigned32(cnt *% 100, denom);
    const prof = mem.readU32(types.addr.ai_profile_ptr);
    const thresh: i32 = if ((mem.readU8(types.addr.ai_flags_50e4) & 1) != 0) mem.readU8(prof +% 5) else mem.readU8(prof +% 6);
    if (pct < thresh) {
        mem.writeU8(types.addr.ai_scratch_50f0 +% 6, 0x07);
    }
}

/// Evaluate APC production need (`0x080670EC`).
pub fn evaluateAiApcNeed() callconv(.c) void {
    if (!abi.enter(0x080670EC)) return;
    if (comptime hal.config.is_native) {
        evaluateAiApcNeedNative();
        abi.retLr();
        return;
    }
    abi.fetches(6);
    evaluateAiApcNeedNative();
    abi.retLr();
}

/// Queue Lander (`0x17`) in `ai_scratch_50f0 + 6` when Port available and Lander-to-ground ratio is below threshold (`0x08067154`).
pub fn evaluateAiLanderNeedNative() void {
    if (countAiBuildQueueByTypeNative(6) == 0) return;
    const cnt: i32 = @bitCast(countActiveArmyUnitsByTypeNative(0x17));
    const ground: i32 = @bitCast(countActiveArmyUnitsByMoveMaskNative(0x07));
    const pct: i32 = if (ground == 0) 100 else math.divSigned32(cnt *% 100, ground);
    const prof = mem.readU32(types.addr.ai_profile_ptr);
    if (ground <= @as(i32, mem.readU8(prof +% 0x22))) return;
    if (pct < @as(i32, mem.readU8(prof +% 7))) {
        mem.writeU8(types.addr.ai_scratch_50f0 +% 6, 0x17);
    }
}

/// Evaluate Lander production need (`0x08067154`).
pub fn evaluateAiLanderNeed() callconv(.c) void {
    if (!abi.enter(0x08067154)) return;
    if (comptime hal.config.is_native) {
        evaluateAiLanderNeedNative();
        abi.retLr();
        return;
    }
    abi.fetches(6);
    evaluateAiLanderNeedNative();
    abi.retLr();
}

/// Evaluate T-Copter, APC, and Lander production needs into `ai_scratch_50f0 + 6` if nothing is queued yet (`0x08067064`).
pub fn evaluateAiTransportProductionNeedsNative() void {
    if (mem.readU8(types.addr.ai_scratch_50f0 +% 6) != 0) return;
    if ((mem.readU8(types.addr.ai_flags_50e4) & 1) != 0) evaluateAiTCopterNeedNative();
    evaluateAiApcNeedNative();
    if ((mem.readU8(types.addr.ai_flags_50e4) & 2) != 0) evaluateAiLanderNeedNative();
}

/// Evaluate AI transport production needs (`0x08067064`).
pub fn evaluateAiTransportProductionNeeds() callconv(.c) void {
    if (!abi.enter(0x08067064)) return;
    if (comptime hal.config.is_native) {
        evaluateAiTransportProductionNeedsNative();
        abi.retLr();
        return;
    }
    abi.fetches(7);
    evaluateAiTransportProductionNeedsNative();
    abi.retLr();
}

/// Queue Submarine (`0x18`) in `ai_scratch_50f0 + 6` if below target count and a Port is available (`0x080671AC`).
pub fn evaluateAiSubmarineNeedNative() void {
    if (mem.readU8(types.addr.ai_scratch_50f0 +% 6) != 0) return;
    const sub_cnt: i32 = @bitCast(countActiveArmyUnitsByTypeNative(0x18));
    if (mem.readI32(types.addr.ai_sub_target_count_5014) <= sub_cnt) return;
    if (countAiBuildQueueByTypeNative(6) == 0) return;
    mem.writeU8(types.addr.ai_scratch_50f0 +% 6, 0x18);
}

/// Evaluate Submarine production need (`0x080671AC`).
pub fn evaluateAiSubmarineNeed() callconv(.c) void {
    if (!abi.enter(0x080671AC)) return;
    if (comptime hal.config.is_native) {
        evaluateAiSubmarineNeedNative();
        abi.retLr();
        return;
    }
    abi.fetches(7);
    evaluateAiSubmarineNeedNative();
    abi.retLr();
}

/// Scan `*addr.ai_zone_table_ptr` for unoccupied owned production facilities and populate `*addr.ai_build_queue_ptr` (`0x08067684`).
pub fn buildAiProductionFacilityQueueNative() i32 {
    mem.writeU32(types.addr.ai_build_cursor_5004, 0);
    const zone_tbl = mem.readU32(types.addr.ai_zone_table_ptr);
    const build_q = mem.readU32(types.addr.ai_build_queue_ptr);
    const map_ws = mem.cameraStateAddr();
    var count: i32 = 0;
    var off: u32 = 0;
    while (mem.readU8(zone_tbl +% off) != 0xFF) : (off +%= 8) {
        const fx = mem.readU8(zone_tbl +% off +% 1);
        const fy = mem.readU8(zone_tbl +% off +% 2);
        if (map.terrain.isOwnedProductionFacilityAtTileNative(@intCast(fx), @intCast(fy)) != 1) continue;
        const tile_off = @as(u32, mem.readU16(map_ws +% types.MapWorkspace.row_table_off +% (@as(u32, fy) << 1))) +% fx;
        if (mem.readU8(map_ws +% types.MapWorkspace.unit_layer_off +% tile_off) != 0) continue;
        const tid = mem.readU8(map_ws +% types.MapWorkspace.fog_overlay_layer_off +% tile_off) & 0x1F;
        const fac_kind = mem.readU8(types.addr.ai_facility_queue_type_table +% tid);
        if (fac_kind == 0) continue;
        const dst = build_q +% @as(u32, @intCast(count)) * 4;
        mem.writeU8(dst +% 0, fx);
        mem.writeU8(dst +% 1, fy);
        mem.writeU8(dst +% 2, fac_kind);
        mem.writeU8(dst +% 3, 0x7F);
        count += 1;
    }
    mem.writeU8(build_q +% @as(u32, @intCast(count)) * 4, 0xFF);
    return count;
}

/// Build AI production facility queue and return entry count in `r0` (`0x08067684`).
pub fn buildAiProductionFacilityQueue() callconv(.c) void {
    if (!abi.enter(0x08067684)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(buildAiProductionFacilityQueueNative());
        abi.retLr();
        return;
    }
    abi.fetches(19);
    abi.setRegNz(&rt.r[0], @bitCast(buildAiProductionFacilityQueueNative()));
    abi.retLr();
}

fn calcCoAdjustedUnitCost(unit_type: u8, active_army: u32) u32 {
    const army_ptr = mem.entitySlotAddr(mem.entityTableBase(), active_army);
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    const co_id = mem.readU8(army_ptr +% @as(u32, @offsetOf(types.UnitEntity, "co_id")));
    const power_active: u32 = mem.readU8(army_ptr +% @as(u32, @offsetOf(types.UnitEntity, "active_flag")));
    const co_off = types.CoPower.coOffset(co_id, co_enabled);
    const base_cost: i32 = @intCast(mem.readU16(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.repair_cost_1hp_off));
    const mod_ptr = mem.readU32(types.addr.co_data_table +% co_off +% types.CoPower.unit_mod_table_off +% (power_active << 7) +% (@as(u32, unit_type) << 2));
    const cost_delta: i32 = mem.readI16(mod_ptr);
    const scale_pct: i32 = @intCast(mem.readU8(types.addr.co_data_table +% co_off +% (power_active << 7) +% types.CoPower.deploy_cost_scale_pct_off));
    return @bitCast(math.divSigned32((base_cost +% cost_delta) *% scale_pct, 100) *% 10);
}

/// Mark `ai_ratio_table[1..24]` as `0xFF` whenever the required facility is absent from build queue or adjusted unit cost exceeds army gold (`0x08067850`).
pub fn filterAiProductionRatiosByAffordabilityNative() void {
    const active_army: u32 = mem.readU16(types.addr.active_cursor_state);
    const army_ptr = mem.entitySlotAddr(mem.entityTableBase(), active_army);
    const army_gold = mem.readU32(army_ptr +% @as(u32, @offsetOf(types.UnitEntity, "gold")));

    for (1..25) |uidx| {
        const u: u32 = @intCast(uidx);
        const req_fac = mem.readU8(types.addr.ai_unit_role_table +% u);
        if (countAiBuildQueueByTypeNative(req_fac) == 0) {
            mem.writeU16(types.addr.ai_ratio_table +% (u << 1), 0xFF);
            continue;
        }
        const adj_cost = calcCoAdjustedUnitCost(@truncate(u), active_army);
        if (adj_cost > army_gold) {
            mem.writeU16(types.addr.ai_ratio_table +% (u << 1), 0xFF);
        }
    }
}

/// Filter `ai_ratio_table` entries by facility availability and army gold (`0x08067850`).
pub fn filterAiProductionRatiosByAffordability() callconv(.c) void {
    if (!abi.enter(0x08067850)) return;
    if (comptime hal.config.is_native) {
        filterAiProductionRatiosByAffordabilityNative();
        abi.retLr();
        return;
    }
    abi.fetches(11);
    filterAiProductionRatiosByAffordabilityNative();
    abi.retLr();
}

/// Select the lowest-ratio unit type `1..24` under `profile[+8]`, breaking ties by highest `profile[+0x1B]` target weight (`0x08067978`).
pub fn selectLowestRatioAiBuildUnitTypeNative() u8 {
    var min_ratio: i32 = 0xFF;
    var best_type: u8 = 0;
    for (1..25) |uidx| {
        const u: u32 = @intCast(uidx);
        const r: i32 = mem.readI16(types.addr.ai_ratio_table +% (u << 1));
        if (r < min_ratio) {
            min_ratio = r;
            best_type = @intCast(u);
        }
    }
    const prof = mem.readU32(types.addr.ai_profile_ptr);
    if (min_ratio > @as(i32, mem.readU8(prof +% 8))) return 0xFF;

    var tie_count: u8 = 0;
    for (1..25) |uidx| {
        const u: u32 = @intCast(uidx);
        if (@as(i32, mem.readI16(types.addr.ai_ratio_table +% (u << 1))) == min_ratio) {
            mem.writeU8(types.addr.ai_tie_buf_5110 +% tie_count, @intCast(u));
            tie_count +%= 1;
        }
    }
    if (tie_count <= 1) return mem.readU8(types.addr.ai_tie_buf_5110);

    var best_w: i32 = 0;
    for (0..tie_count) |i| {
        const cand = mem.readU8(types.addr.ai_tie_buf_5110 +% @as(u32, @intCast(i)));
        const w: i32 = mem.readU8(prof +% (@as(u32, cand -% 1) * 12) +% 0x1B);
        if (w > best_w) {
            best_w = w;
            best_type = cand;
        }
    }
    return best_type;
}

/// Return lowest-ratio AI build unit type or `0xFF` in `r0` (`0x08067978`).
pub fn selectLowestRatioAiBuildUnitType() callconv(.c) void {
    if (!abi.enter(0x08067978)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = selectLowestRatioAiBuildUnitTypeNative();
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.setRegNz(&rt.r[0], selectLowestRatioAiBuildUnitTypeNative());
    abi.retLr();
}

/// Compute composition ratios, filter by affordability/facilities, and store chosen build unit type in `ai_scratch_50f0 + 6` (`0x08067624`).
pub fn chooseAiCompositionBuildUnitNative() void {
    if (mem.readU8(types.addr.ai_scratch_50f0 +% 6) != 0) return;
    computeAiUnitCompositionRatiosNative();
    filterAiProductionRatiosByAffordabilityNative();
    const chosen = selectLowestRatioAiBuildUnitTypeNative();
    if (chosen != 0xFF) {
        mem.writeU8(types.addr.ai_scratch_50f0 +% 6, chosen);
    }
}

/// Choose AI composition build unit (`0x08067624`).
pub fn chooseAiCompositionBuildUnit() callconv(.c) void {
    if (!abi.enter(0x08067624)) return;
    if (comptime hal.config.is_native) {
        chooseAiCompositionBuildUnitNative();
        abi.retLr();
        return;
    }
    abi.fetches(7);
    chooseAiCompositionBuildUnitNative();
    abi.retLr();
}

/// Collect reachable friendly repair facilities matching `ai_unit_role_table[active_type]` into `out_ptr_in`,
/// skipping tiles occupied by another unit or by the active unit when status is 5 (`0x0806121C`).
pub fn collectReachableFriendlyRepairFacilitiesNative(out_ptr_in: u32) void {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const req_fac = mem.readU8(types.addr.ai_unit_role_table +% mem.readU8(active_unit));
    const ws = mem.cameraStateAddr();
    const w: i32 = @intCast(mem.readU16(ws));
    const h: i32 = @intCast(mem.readU16(ws +% 2));
    const owner_mask: u32 = mem.readU16(types.addr.active_army_owner_mask);
    const selected_idx: u8 = mem.readU8(types.addr.selected_unit_idx);
    const units_base = mem.readU32(types.addr.unit_list_ptr);
    var out_ptr = out_ptr_in;

    var y: i32 = 0;
    while (y < h) : (y += 1) {
        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2));
        const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)));
        var x: i32 = 0;
        while (x < w) : (x += 1) {
            const reach: i8 = mem.readI8(reach_row +% @as(u32, @intCast(x)));
            if (reach < 0) continue;
            const cell = @as(u32, row_off) +% @as(u32, @intCast(x));
            const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
            if (@as(u32, tile_byte & 0xE0) != owner_mask) continue;
            if (mem.readU8(types.addr.ai_facility_queue_type_table +% (tile_byte & 0x1F)) != req_fac) continue;
            const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
            if (occ != 0) {
                if (occ != selected_idx) continue;
                if (mem.readU8(units_base +% @as(u32, occ) *% @as(u32, types.unit_record_stride) +% 0xB) == 5) continue;
            }
            mem.writeU8(out_ptr, @intCast(x));
            mem.writeU8(out_ptr +% 1, @intCast(y));
            mem.writeU16(out_ptr +% 2, @bitCast(@as(i16, reach)));
            out_ptr +%= 4;
        }
    }
    mem.writeU16(out_ptr +% 2, 0xFFFF);
}

/// Collect reachable friendly repair facilities into `{ x: u8, y: u8, cost: i16 }` node list at `r0` (`0x0806121C`).
pub fn collectReachableFriendlyRepairFacilities() callconv(.c) void {
    if (!abi.enter(0x0806121C)) return;
    if (comptime hal.config.is_native) {
        collectReachableFriendlyRepairFacilitiesNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(18);
    collectReachableFriendlyRepairFacilitiesNative(rt.r[0]);
    abi.retLr();
}

/// Collect reachable friendly supply units (APC via `hasUnitCapability` + `supply_eligible_table`,
/// or non-carrying Cruiser `0x16` when active unit is a copter `0x13`/`0x14`) (`0x0806138C`).
pub fn collectReachableSupplyUnitsNative(out_ptr_in: u32) void {
    const active_type = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
    const is_copter = (active_type -% 0x13) <= 1;
    const base_idx: u32 = mem.readU16(types.addr.active_army_unit_base);
    const units_base = mem.readU32(types.addr.unit_list_ptr);
    var out_ptr = out_ptr_in;

    var slot: u32 = 0;
    while (slot < 0x40) : (slot += 1) {
        const idx = base_idx +% slot;
        const u_ptr = units_base +% idx *% @as(u32, types.unit_record_stride);
        const u_type = mem.readU8(u_ptr);
        if (u_type == 0) continue;
        if (unit.records.hasUnitCapabilityNative(u_ptr) and mem.readU8(types.addr.supply_eligible_table +% active_type) != 0) {
            const ux = mem.readU8(u_ptr +% 2);
            const uy = mem.readU8(u_ptr +% 3);
            const reach: i8 = mem.readI8(mem.readU32(types.addr.reachability_rows +% (@as(u32, uy) << 2)) +% ux);
            if (reach >= 0 and (mem.readU8(u_ptr +% 1) & 0x08) == 0) {
                mem.writeU8(out_ptr, ux);
                mem.writeU8(out_ptr +% 1, uy);
                mem.writeU16(out_ptr +% 2, @bitCast(@as(i16, reach)));
                out_ptr +%= 4;
            }
        } else if (is_copter and u_type == 0x16 and mem.readU8(u_ptr +% 8) == 0) {
            const ux = mem.readU8(u_ptr +% 2);
            const uy = mem.readU8(u_ptr +% 3);
            const reach: i8 = mem.readI8(mem.readU32(types.addr.reachability_rows +% (@as(u32, uy) << 2)) +% ux);
            if (reach >= 0) {
                mem.writeU8(out_ptr, ux);
                mem.writeU8(out_ptr +% 1, uy);
                mem.writeU16(out_ptr +% 2, @bitCast(@as(i16, reach)));
                out_ptr +%= 4;
            }
        }
    }
    mem.writeU16(out_ptr +% 2, 0xFFFF);
}

/// Collect reachable friendly supply/carrier units into node list at `r0` (`0x0806138C`).
pub fn collectReachableSupplyUnits() callconv(.c) void {
    if (!abi.enter(0x0806138C)) return;
    if (comptime hal.config.is_native) {
        collectReachableSupplyUnitsNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(17);
    collectReachableSupplyUnitsNative(rt.r[0]);
    abi.retLr();
}

/// Collect reachable open owned repair terrain tiles or friendly supply/carrier unit tiles into `out_ptr_in` (`0x080614A8`).
pub fn collectReachableFriendlyRepairOrCarrierTilesNative(out_ptr_in: u32) void {
    const active_type = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
    const req_domain = mem.readU8(types.addr.ai_repair_unit_domain_table +% active_type);
    const is_copter = (active_type -% 0x13) <= 1;
    const ws = mem.cameraStateAddr();
    const w: i32 = @intCast(mem.readU16(ws));
    const h: i32 = @intCast(mem.readU16(ws +% 2));
    const owner_mask: u32 = mem.readU16(types.addr.active_army_owner_mask);
    const army_base: u32 = mem.readU16(types.addr.active_army_unit_base);
    const units_base = mem.readU32(types.addr.unit_list_ptr);
    var out_ptr = out_ptr_in;

    var y: i32 = 0;
    while (y < h) : (y += 1) {
        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2));
        const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)));
        var x: i32 = 0;
        while (x < w) : (x += 1) {
            const reach: i8 = mem.readI8(reach_row +% @as(u32, @intCast(x)));
            if (reach < 0) continue;
            const cell = @as(u32, row_off) +% @as(u32, @intCast(x));
            const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
            if (occ == 0) {
                const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
                if (mem.readU8(types.addr.ai_repair_terrain_domain_table +% (tile_byte & 0x1F)) != req_domain) continue;
                if (@as(u32, tile_byte & 0xE0) != owner_mask) continue;
                mem.writeU8(out_ptr, @intCast(x));
                mem.writeU8(out_ptr +% 1, @intCast(y));
                mem.writeU16(out_ptr +% 2, @bitCast(@as(i16, reach)));
                out_ptr +%= 4;
            } else {
                if (@as(u32, occ & 0xC0) != army_base) continue;
                const u_ptr = units_base +% @as(u32, occ) *% @as(u32, types.unit_record_stride);
                if (!is_copter) {
                    if (unit.records.hasUnitCapabilityNative(u_ptr) and mem.readU8(types.addr.supply_eligible_table +% active_type) != 0) {
                        mem.writeU8(out_ptr, @intCast(x));
                        mem.writeU8(out_ptr +% 1, @intCast(y));
                        mem.writeU16(out_ptr +% 2, @bitCast(@as(i16, reach)));
                        out_ptr +%= 4;
                    }
                } else {
                    if (mem.readU8(u_ptr) == 0x16 and mem.readU8(u_ptr +% 7) == 0) {
                        mem.writeU8(out_ptr, @intCast(x));
                        mem.writeU8(out_ptr +% 1, @intCast(y));
                        mem.writeU16(out_ptr +% 2, @bitCast(@as(i16, reach)));
                        out_ptr +%= 4;
                    }
                }
            }
        }
    }
    mem.writeU16(out_ptr +% 2, 0xFFFF);
}

/// Collect reachable friendly repair/carrier tiles into node list at `r0` (`0x080614A8`).
pub fn collectReachableFriendlyRepairOrCarrierTiles() callconv(.c) void {
    if (!abi.enter(0x080614A8)) return;
    if (comptime hal.config.is_native) {
        collectReachableFriendlyRepairOrCarrierTilesNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(23);
    collectReachableFriendlyRepairOrCarrierTilesNative(rt.r[0]);
    abi.retLr();
}

const RouteTileCoords = struct {
    x: u8,
    y: u8,
};

fn findUnalliedTerrain8InRouteCoords(group_idx: u32) ?RouteTileCoords {
    const army_id: u32 = mem.readU16(types.addr.active_cursor_state);
    const base = types.addr.ai_strategic_route_table +% army_id *% 0xC00 +% group_idx *% 0x3E0 +% 0x60;
    const ws = mem.cameraStateAddr();
    const selected_idx: u16 = mem.readU8(types.addr.selected_unit_idx);

    var i: u32 = 0;
    while (i < 32) : (i += 1) {
        const ex = mem.readU8(base +% (i << 3));
        if (ex == 0xFF) return null;
        const ey = mem.readU8(base +% (i << 3) +% 1);
        const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ey))) +% ex;
        const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
        if ((tile_byte & 0x1F) == 0x08 and !unit.records.isUnitAlliedWithTileOwnerNative(selected_idx, tile_byte)) {
            return .{ .x = ex, .y = ey };
        }
    }
    return null;
}

/// Scan strategic route entries for `group_idx` to find the first unallied terrain-`0x08` tile,
/// writing `(x, y)` to `(out_x_ptr, out_y_ptr)` and returning `1` on match (`0x080625FC`).
pub fn findUnalliedTerrain8InStrategicRouteNative(group_idx: u32, out_x_ptr: u32, out_y_ptr: u32) u8 {
    if (findUnalliedTerrain8InRouteCoords(group_idx)) |coords| {
        mem.writeU32(out_x_ptr, coords.x);
        mem.writeU32(out_y_ptr, coords.y);
        return 1;
    }
    return 0;
}

/// Find unallied terrain-8 tile in strategic route `group_idx` (`0x080625FC`).
pub fn findUnalliedTerrain8InStrategicRoute() callconv(.c) void {
    if (!abi.enter(0x080625FC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = findUnalliedTerrain8InStrategicRouteNative(rt.r[0], rt.r[1], rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(27);
    abi.setRegNz(&rt.r[0], findUnalliedTerrain8InStrategicRouteNative(rt.r[0], rt.r[1], rt.r[2]));
    abi.retLr();
}

/// Advance along strategic route entries starting from `*slot_ptr`, advancing `slot_ptr` on `0xFE` markers
/// and `entry_idx` on allied tiles, returning `1` with `(out_x_ptr, out_y_ptr)` on first unallied tile (`0x080626E0`).
pub fn findNextUnalliedStrategicRouteTargetNative(group_ptr: u32, slot_ptr: u32, out_x_ptr: u32, out_y_ptr: u32) u8 {
    const init_army: u32 = mem.readU16(types.addr.active_cursor_state);
    const init_group = mem.readU32(group_ptr);
    var slot_idx: i32 = mem.readI32(slot_ptr);
    var entry_idx: u32 = mem.readU8(types.addr.ai_strategic_route_table +% init_army *% 0xC00 +% (init_group << 5) +% @as(u32, @bitCast(slot_idx)));
    if (entry_idx == 0xFF) return 0;

    const ws = mem.cameraStateAddr();
    const selected_idx: u16 = mem.readU8(types.addr.selected_unit_idx);
    while (entry_idx != 0xFF) {
        const g = mem.readU32(group_ptr);
        const a: u32 = mem.readU16(types.addr.active_cursor_state);
        const entry_addr = types.addr.ai_strategic_route_table +% a *% 0xC00 +% g *% 0x3E0 +% (entry_idx << 3) +% 0x60;
        const ex = mem.readU8(entry_addr);
        if (ex == 0xFE) {
            slot_idx = mem.readI32(slot_ptr) +% 1;
            mem.writeU32(slot_ptr, @bitCast(slot_idx));
            if (slot_idx > 31) return 0;
            entry_idx = mem.readU8(types.addr.ai_strategic_route_table +% a *% 0xC00 +% (g << 5) +% @as(u32, @bitCast(slot_idx)));
        } else {
            const ey = mem.readU8(entry_addr +% 1);
            const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ey))) +% ex;
            const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
            if (!unit.records.isUnitAlliedWithTileOwnerNative(selected_idx, tile_byte)) {
                mem.writeU32(out_x_ptr, ex);
                mem.writeU32(out_y_ptr, ey);
                return 1;
            }
            entry_idx +%= 1;
        }
    }
    return 0;
}

/// Find next unallied strategic route target (`0x080626E0`).
pub fn findNextUnalliedStrategicRouteTarget() callconv(.c) void {
    if (!abi.enter(0x080626E0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = findNextUnalliedStrategicRouteTargetNative(rt.r[0], rt.r[1], rt.r[2], rt.r[3]);
        abi.retLr();
        return;
    }
    abi.fetches(27);
    abi.setRegNz(&rt.r[0], findNextUnalliedStrategicRouteTargetNative(rt.r[0], rt.r[1], rt.r[2], rt.r[3]));
    abi.retLr();
}

/// Read the next valid `(x, y)` waypoint from strategic route `(*group_ptr, *slot_ptr)`, skipping `0xFE` markers (`0x080627C4`).
pub fn readStrategicRouteWaypointNative(group_ptr: u32, slot_ptr: u32, out_x_ptr: u32, out_y_ptr: u32) u8 {
    const group_idx = mem.readU32(group_ptr);
    var slot_idx: i32 = mem.readI32(slot_ptr);
    const army_id: u32 = mem.readU16(types.addr.active_cursor_state);
    var entry_idx: u32 = mem.readU8(types.addr.ai_strategic_route_table +% army_id *% 0xC00 +% (group_idx << 5) +% @as(u32, @bitCast(slot_idx)));
    while (entry_idx != 0xFF) {
        const entry_addr = types.addr.ai_strategic_route_table +% army_id *% 0xC00 +% group_idx *% 0x3E0 +% (entry_idx << 3) +% 0x60;
        const ex = mem.readU8(entry_addr);
        if (ex != 0xFE) {
            const ey = mem.readU8(entry_addr +% 1);
            mem.writeU32(out_x_ptr, ex);
            mem.writeU32(out_y_ptr, ey);
            return 1;
        }
        slot_idx = mem.readI32(slot_ptr) +% 1;
        mem.writeU32(slot_ptr, @bitCast(slot_idx));
        if (slot_idx > 31) return 0;
        entry_idx = mem.readU8(types.addr.ai_strategic_route_table +% army_id *% 0xC00 +% (group_idx << 5) +% @as(u32, @bitCast(slot_idx)));
    }
    return 0;
}

/// Read next valid strategic route waypoint (`0x080627C4`).
pub fn readStrategicRouteWaypoint() callconv(.c) void {
    if (!abi.enter(0x080627C4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = readStrategicRouteWaypointNative(rt.r[0], rt.r[1], rt.r[2], rt.r[3]);
        abi.retLr();
        return;
    }
    abi.fetches(27);
    abi.setRegNz(&rt.r[0], readStrategicRouteWaypointNative(rt.r[0], rt.r[1], rt.r[2], rt.r[3]));
    abi.retLr();
}

/// Search `*addr.ai_node_list_ptr` within the active unit's effective move range for a tile
/// adjacent to an infantry-passable open tile; otherwise fall back to `popLowestScoreTileIntoOutNative` (`0x08062A0C`).
pub fn findReachableLanderUnloadTileNative(out_tile_ptr: u32) u8 {
    var node_ptr = mem.readU32(types.addr.ai_node_list_ptr);
    const move_range: i32 = getUnitEffectiveMoveRangeNative(mem.readU32(types.addr.active_unit_ptr));
    mem.writeU16(out_tile_ptr, 0x270F);
    while (true) {
        const score: i32 = mem.readI16(node_ptr +% 2);
        if (score == -1) break;
        if (score <= move_range) {
            const nx: i32 = mem.readU8(node_ptr);
            const ny: i32 = mem.readU8(node_ptr +% 1);
            if (hasAdjacentInfantryPassableTileNative(nx, ny) == 1) {
                mem.writeU16(out_tile_ptr, @intCast(nx));
                mem.writeU16(out_tile_ptr +% 2, @intCast(ny));
                return 1;
            }
        }
        node_ptr +%= 4;
    }
    if (mem.readU16(out_tile_ptr) == 0x270F) {
        _ = popLowestScoreTileIntoOutNative(mem.readU32(types.addr.ai_node_list_ptr), out_tile_ptr);
    }
    return 0;
}

/// Find reachable lander unload tile into `out_tile_ptr` (`0x08062A0C`).
pub fn findReachableLanderUnloadTile() callconv(.c) void {
    if (!abi.enter(0x08062A0C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = findReachableLanderUnloadTileNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(10);
    abi.setRegNz(&rt.r[0], findReachableLanderUnloadTileNative(rt.r[0]));
    abi.retLr();
}

/// Collect all reachable map tiles where `MapWorkspace.ai_dropoff_layer_off` (`0x3C72`) is nonzero
/// into `*addr.ai_node_list_ptr` (`0x08062A90`).
pub fn collectReachableDropoffLayerTilesNative() void {
    var out_ptr = mem.readU32(types.addr.ai_node_list_ptr);
    const ws = mem.cameraStateAddr();
    const w: i32 = @intCast(mem.readU16(ws));
    const h: i32 = @intCast(mem.readU16(ws +% 2));

    var y: i32 = 0;
    while (y < h) : (y += 1) {
        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2));
        const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)));
        var x: i32 = 0;
        while (x < w) : (x += 1) {
            const reach: i8 = mem.readI8(reach_row +% @as(u32, @intCast(x)));
            if (reach < 0) continue;
            const cell = @as(u32, row_off) +% @as(u32, @intCast(x));
            if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_dropoff_layer_off, cell)) == 0) continue;
            mem.writeU8(out_ptr, @intCast(x));
            mem.writeU8(out_ptr +% 1, @intCast(y));
            mem.writeU16(out_ptr +% 2, @bitCast(@as(i16, reach)));
            out_ptr +%= 4;
        }
    }
    mem.writeU16(out_ptr +% 2, 0xFFFF);
}

/// Collect reachable dropoff-layer tiles into `*addr.ai_node_list_ptr` (`0x08062A90`).
pub fn collectReachableDropoffLayerTiles() callconv(.c) void {
    if (!abi.enter(0x08062A90)) return;
    if (comptime hal.config.is_native) {
        collectReachableDropoffLayerTilesNative();
        abi.retLr();
        return;
    }
    abi.fetches(17);
    collectReachableDropoffLayerTilesNative();
    abi.retLr();
}

/// Check if `(x, y)` is unoccupied and passable by a Lander (`0x0828_3A88 + 0x1A`),
/// then pick an orthogonal adjacent open tile passable by active unit's slot-0 cargo (`0x08062B4C`).
pub fn findCargoUnloadTileAtNative(x: i32, y: i32, out_tile_ptr: u32) u8 {
    const ws = mem.cameraStateAddr();
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @bitCast(y)))) +% @as(u32, @bitCast(x));
    if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell)) != 0) return 0;
    const lander_tbl = mem.readU32(types.UnitStats.entryAddr(23) +% types.UnitStats.move_cost_table_ptr_off);
    const terrain_id = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F;
    if (mem.readU8(lander_tbl +% 0x1A +% terrain_id) == 0) return 0;

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const cargo0_idx = mem.readU8(active_unit +% 7);
    const cargo0_type = mem.readU8(mem.readU32(types.addr.unit_list_ptr) +% @as(u32, cargo0_idx) *% @as(u32, types.unit_record_stride));

    mem.writeU16(out_tile_ptr, 0x270F);
    tryPickPassableTileForUnitTypeNative(x - 1, y, cargo0_type, out_tile_ptr);
    tryPickPassableTileForUnitTypeNative(x + 1, y, cargo0_type, out_tile_ptr);
    tryPickPassableTileForUnitTypeNative(x, y - 1, cargo0_type, out_tile_ptr);
    tryPickPassableTileForUnitTypeNative(x, y + 1, cargo0_type, out_tile_ptr);
    return if (mem.readU16(out_tile_ptr) == 0x270F) 0 else 1;
}

/// Find unload tile adjacent to `(r0, r1)` for active cargo-0 unit (`0x08062B4C`).
pub fn findCargoUnloadTileAt() callconv(.c) void {
    if (!abi.enter(0x08062B4C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = findCargoUnloadTileAtNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(22);
    abi.setRegNz(&rt.r[0], findCargoUnloadTileAtNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2]));
    abi.retLr();
}

/// If `(x, y)` is in map bounds, unoccupied, and passable for `unit_type`, write `(x, y)` to `out_tile_ptr` (`0x08062C10`).
pub fn tryPickPassableTileForUnitTypeNative(x: i32, y: i32, unit_type: u8, out_tile_ptr: u32) void {
    if (x < 0 or y < 0) return;
    const ws = mem.cameraStateAddr();
    if (x >= @as(i32, mem.readU16(ws)) or y >= @as(i32, mem.readU16(ws +% 2))) return;
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell)) != 0) return;
    const terrain_id = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F;
    if (mem.readI8(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.terrain_move_cost_off +% terrain_id) == -1) return;
    mem.writeU16(out_tile_ptr, @truncate(@as(u32, @bitCast(x))));
    mem.writeU16(out_tile_ptr +% 2, @truncate(@as(u32, @bitCast(y))));
}

/// Try pick passable tile `(r0, r1)` for `r2` into `r3` (`0x08062C10`).
pub fn tryPickPassableTileForUnitType() callconv(.c) void {
    if (!abi.enter(0x08062C10)) return;
    if (comptime hal.config.is_native) {
        tryPickPassableTileForUnitTypeNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), @truncate(rt.r[2]), rt.r[3]);
        abi.retLr();
        return;
    }
    abi.fetches(9);
    tryPickPassableTileForUnitTypeNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), @truncate(rt.r[2]), rt.r[3]);
    abi.retLr();
}

/// Return `1` if `(x, y)` is unoccupied and at least one orthogonal neighbor is passable for Infantry (`0x08062C90`).
pub fn hasAdjacentInfantryPassableTileNative(x: i32, y: i32) u8 {
    const ws = mem.cameraStateAddr();
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @bitCast(y)))) +% @as(u32, @bitCast(x));
    if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell)) != 0) return 0;
    const total: u32 = @as(u32, isTilePassableForInfantryNative(x - 1, y)) +
        @as(u32, isTilePassableForInfantryNative(x + 1, y)) +
        @as(u32, isTilePassableForInfantryNative(x, y - 1)) +
        @as(u32, isTilePassableForInfantryNative(x, y + 1));
    return if (total > 0) 1 else 0;
}

/// Check if `(r0, r1)` has an adjacent infantry-passable open tile (`0x08062C90`).
pub fn hasAdjacentInfantryPassableTile() callconv(.c) void {
    if (!abi.enter(0x08062C90)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = hasAdjacentInfantryPassableTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(20);
    abi.setRegNz(&rt.r[0], hasAdjacentInfantryPassableTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1])));
    abi.retLr();
}

/// Return `1` if `(x, y)` is in map bounds, unoccupied, and passable for Infantry (unit type `1`) (`0x08062CFC`).
pub fn isTilePassableForInfantryNative(x: i32, y: i32) u8 {
    if (x < 0 or y < 0) return 0;
    const ws = mem.cameraStateAddr();
    if (x >= @as(i32, mem.readU16(ws)) or y >= @as(i32, mem.readU16(ws +% 2))) return 0;
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell)) != 0) return 0;
    const terrain_id = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F;
    return if (mem.readI8(types.UnitStats.entryAddr(1) +% types.UnitStats.terrain_move_cost_off +% terrain_id) == -1) 0 else 1;
}

/// Return `1` in `r0` if `(r0, r1)` is passable for Infantry (`0x08062CFC`).
pub fn isTilePassableForInfantry() callconv(.c) void {
    if (!abi.enter(0x08062CFC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isTilePassableForInfantryNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(6);
    abi.setRegNz(&rt.r[0], isTilePassableForInfantryNative(@bitCast(rt.r[0]), @bitCast(rt.r[1])));
    abi.retLr();
}

fn canPickSecondCargoUnloadTile(x: i32, y: i32, unit_type: u8, dir_id: u32) bool {
    if (x < 0 or y < 0) return false;
    const ws = mem.cameraStateAddr();
    if (x >= @as(i32, mem.readU16(ws)) or y >= @as(i32, mem.readU16(ws +% 2))) return false;
    if (dir_id == mem.readU32(types.addr.ai_build_cursor_5004)) return false;
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell)) != 0) return false;
    const terrain_id = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F;
    return mem.readI8(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.terrain_move_cost_off +% terrain_id) != -1;
}

/// If `(x, y)` is in bounds, `dir_id != *addr.ai_build_cursor_5004`, unoccupied, and passable for `unit_type`,
/// write `(x, y)` to `out_tile_ptr` and return `1` (`0x08062E30`).
pub fn tryPickSecondCargoUnloadTileNative(x: i32, y: i32, unit_type: u8, dir_id: u32, out_tile_ptr: u32) u8 {
    if (!canPickSecondCargoUnloadTile(x, y, unit_type, dir_id)) return 0;
    mem.writeU16(out_tile_ptr, @truncate(@as(u32, @bitCast(x))));
    mem.writeU16(out_tile_ptr +% 2, @truncate(@as(u32, @bitCast(y))));
    return 1;
}

/// Try pick second cargo unload tile `(r0, r1, r2, r3, [sp+0])` (`0x08062E30`).
pub fn tryPickSecondCargoUnloadTile() callconv(.c) void {
    if (!abi.enter(0x08062E30)) return;
    if (comptime hal.config.is_native) {
        const out_tile_ptr = mem.readU32(rt.r[13]);
        rt.r[0] = tryPickSecondCargoUnloadTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), @truncate(rt.r[2]), rt.r[3], out_tile_ptr);
        abi.retLr();
        return;
    }
    abi.fetches(11);
    const out_tile_ptr = mem.readU32(rt.r[13]);
    abi.setRegNz(&rt.r[0], tryPickSecondCargoUnloadTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), @truncate(rt.r[2]), rt.r[3], out_tile_ptr));
    abi.retLr();
}

/// Scan active army's unit slots for reachable (`reach != -1`) empty T-Copters (`0x14`, `cargo0 == 0`),
/// writing the last matching `(ux, uy)` to `out_tile_ptr` (`0x08063188`).
pub fn findReachableEmptyTransportCopterTileNative(out_tile_ptr: u32) void {
    const base_idx: u32 = mem.readU16(types.addr.active_army_unit_base);
    const units_base = mem.readU32(types.addr.unit_list_ptr);
    var slot: u32 = 0;
    while (slot < 0x40) : (slot += 1) {
        const u_ptr = units_base +% (base_idx +% slot) *% @as(u32, types.unit_record_stride);
        if (mem.readU8(u_ptr) != 0x14) continue;
        if (mem.readU8(u_ptr +% 7) != 0) continue;
        const ux = mem.readU8(u_ptr +% 2);
        const uy = mem.readU8(u_ptr +% 3);
        const reach: i8 = mem.readI8(mem.readU32(types.addr.reachability_rows +% (@as(u32, uy) << 2)) +% ux);
        if (reach == -1) continue;
        mem.writeU16(out_tile_ptr, ux);
        mem.writeU16(out_tile_ptr +% 2, uy);
    }
}

/// Find reachable empty T-Copter tile into `out_tile_ptr` (`0x08063188`).
pub fn findReachableEmptyTransportCopterTile() callconv(.c) void {
    if (!abi.enter(0x08063188)) return;
    if (comptime hal.config.is_native) {
        findReachableEmptyTransportCopterTileNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(10);
    findReachableEmptyTransportCopterTileNative(rt.r[0]);
    abi.retLr();
}

/// Return `1` if `*addr.ai_turn_active_flag == 1`, else `0` (`0x08063890`).
pub fn isAiTurnModeActiveNative() u8 {
    return if (mem.readU8(types.addr.ai_turn_active_flag) == 1) 1 else 0;
}

/// Return `1` in `r0` if AI turn mode flag is active (`0x08063890`).
pub fn isAiTurnModeActive() callconv(.c) void {
    if (!abi.enter(0x08063890)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isAiTurnModeActiveNative();
        abi.retLr();
        return;
    }
    abi.fetches(6);
    abi.setRegNz(&rt.r[0], isAiTurnModeActiveNative());
    abi.retLr();
}

const MeteorScoreMode = enum { value, hp, weighted_value };

fn findBestMeteorTarget(army_id: u16, comptime mode: MeteorScoreMode) u32 {
    const entity_tbl = mem.entityTableBase();
    const units_base = mem.readU32(types.addr.unit_list_ptr);
    const ws = mem.cameraStateAddr();
    var best_score: i32 = 0;
    var best_unit: u32 = 0;

    const enemy_mask = mem.readU8(mem.entitySlotAddr(entity_tbl, army_id) +% @offsetOf(types.UnitEntity, "team_bit"));
    var slot: u32 = 0;
    while (slot < 4) : (slot += 1) {
        if (((@as(u32, enemy_mask) >> @as(u3, @intCast(slot))) & 1) == 0) continue;
        const base_idx = slot << 6;
        var off: u32 = 0;
        while (off < 0x40) : (off += 1) {
            const u_idx = base_idx +% off;
            const u_ptr = units_base +% u_idx *% @as(u32, types.unit_record_stride);
            if (mem.readU8(u_ptr) == 0) continue;

            map.terrain.fillReachabilityGridNative(0xFF);
            pathfinding.fillReachabilityDiamondNative(mem.readU8(u_ptr +% 2), mem.readU8(u_ptr +% 3), 2, 0);

            var score: i32 = 0;
            const w: i32 = @intCast(mem.readU16(ws));
            const h: i32 = @intCast(mem.readU16(ws +% 2));
            var y: i32 = 0;
            while (y < h) : (y += 1) {
                const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2));
                const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)));
                var x: i32 = 0;
                while (x < w) : (x += 1) {
                    if (mem.readI8(reach_row +% @as(u32, @intCast(x))) < 0) continue;
                    const cell = @as(u32, row_off) +% @as(u32, @intCast(x));
                    const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell));
                    if (occ == 0) continue;
                    const t_ptr = units_base +% @as(u32, occ) *% @as(u32, types.unit_record_stride);
                    const hp: u32 = mem.readU8(t_ptr +% 4) & 0x7F;
                    if (hp <= 10) continue;

                    const t_army: u16 = @intCast((@as(u32, occ) >> 6) +% 1);
                    const term: u32 = switch (mode) {
                        .hp => hp,
                        .value => blk: {
                            const cost_1hp: u32 = mem.readU16(types.UnitStats.entryAddr(mem.readU8(t_ptr)) +% types.UnitStats.repair_cost_1hp_off);
                            break :blk @as(u32, @as(u16, @truncate(cost_1hp / 10))) *% hp;
                        },
                        .weighted_value => blk: {
                            const t_type = mem.readU8(t_ptr);
                            const mult: u32 = if (mem.readU8(types.UnitStats.entryAddr(t_type) +% types.UnitStats.min_range_off) > 1) 2 else 1;
                            const cost_1hp: u32 = mem.readU16(types.UnitStats.entryAddr(t_type) +% types.UnitStats.repair_cost_1hp_off);
                            break :blk (@as(u32, @as(u16, @truncate(cost_1hp / 10))) *% hp) *% mult;
                        },
                    };
                    if (unit.records.areArmiesHostileNative(army_id, t_army)) {
                        score -%= @bitCast(term);
                    } else {
                        score +%= @bitCast(term);
                    }
                }
            }
            if (score > best_score) {
                best_score = score;
                best_unit = u_idx & 0xFF;
            }
        }
    }
    return best_unit;
}

/// Find best Meteor Strike target unit index for `army_id` maximizing net unit cost value (`0x0806339C`).
pub fn findBestMeteorTargetByValueNative(army_id: u16) u32 {
    return findBestMeteorTarget(army_id, .value);
}

/// Find best Meteor Strike target unit index (`r0 = u16`) by value (`0x0806339C`).
pub fn findBestMeteorTargetByValue() callconv(.c) void {
    if (!abi.enter(0x0806339C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = findBestMeteorTargetByValueNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(16);
    abi.setRegNz(&rt.r[0], findBestMeteorTargetByValueNative(@truncate(rt.r[0])));
    abi.retLr();
}

/// Find best Meteor Strike target unit index for `army_id` maximizing net HP impact (`0x0806354C`).
pub fn findBestMeteorTargetByHpNative(army_id: u16) u32 {
    return findBestMeteorTarget(army_id, .hp);
}

/// Find best Meteor Strike target unit index (`r0 = u16`) by HP (`0x0806354C`).
pub fn findBestMeteorTargetByHp() callconv(.c) void {
    if (!abi.enter(0x0806354C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = findBestMeteorTargetByHpNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(16);
    abi.setRegNz(&rt.r[0], findBestMeteorTargetByHpNative(@truncate(rt.r[0])));
    abi.retLr();
}

/// Find best Meteor Strike target unit index for `army_id` maximizing weighted value (`2x` indirects) (`0x080636B4`).
pub fn findBestMeteorTargetByWeightedValueNative(army_id: u16) u32 {
    return findBestMeteorTarget(army_id, .weighted_value);
}

/// Find best Meteor Strike target unit index (`r0 = u16`) by weighted value (`0x080636B4`).
pub fn findBestMeteorTargetByWeightedValue() callconv(.c) void {
    if (!abi.enter(0x080636B4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = findBestMeteorTargetByWeightedValueNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(16);
    abi.setRegNz(&rt.r[0], findBestMeteorTargetByWeightedValueNative(@truncate(rt.r[0])));
    abi.retLr();
}

/// Bubble-sort the zero-terminated unit index queue at `addr.ai_unit_queue_buf` by unit base movement range
/// using `addr.ai_tie_buf_5110` (`ascending == 0` sorts descending, non-zero sorts ascending) (`0x080641CC`).
pub fn sortAiUnitActionQueueByMoveRangeNative(ascending: u32) void {
    const units_base = mem.readU32(types.addr.unit_list_ptr);
    var count: u32 = 0;
    while (true) {
        const u_idx = mem.readU8(types.addr.ai_unit_queue_buf +% count);
        if (u_idx == 0) break;
        const u_type = mem.readU8(units_base +% @as(u32, u_idx) *% @as(u32, types.unit_record_stride));
        const move_range = mem.readU8(types.UnitStats.entryAddr(u_type) +% types.UnitStats.move_range_off);
        mem.writeU8(types.addr.ai_tie_buf_5110 +% count, move_range);
        count += 1;
    }
    if (count <= 1) return;

    const last_pair: i32 = @as(i32, @intCast(count)) - 2;
    var i: i32 = 0;
    while (i <= last_pair) : (i += 1) {
        var j: i32 = last_pair;
        while (j >= i) : (j -= 1) {
            const ju: u32 = @intCast(j);
            const k0 = mem.readU8(types.addr.ai_tie_buf_5110 +% ju);
            const k1 = mem.readU8(types.addr.ai_tie_buf_5110 +% ju +% 1);
            const should_swap = if (ascending == 0) (k0 < k1) else (k0 > k1);
            if (should_swap) {
                mem.writeU8(types.addr.ai_tie_buf_5110 +% ju, k1);
                mem.writeU8(types.addr.ai_tie_buf_5110 +% ju +% 1, k0);
                const q0 = mem.readU8(types.addr.ai_unit_queue_buf +% ju);
                const q1 = mem.readU8(types.addr.ai_unit_queue_buf +% ju +% 1);
                mem.writeU8(types.addr.ai_unit_queue_buf +% ju, q1);
                mem.writeU8(types.addr.ai_unit_queue_buf +% ju +% 1, q0);
            }
        }
    }
}

/// Sort AI unit action queue by move range (`r0 == 0` descending, else ascending) (`0x080641CC`).
pub fn sortAiUnitActionQueueByMoveRange() callconv(.c) void {
    if (!abi.enter(0x080641CC)) return;
    if (comptime hal.config.is_native) {
        sortAiUnitActionQueueByMoveRangeNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(15);
    sortAiUnitActionQueueByMoveRangeNative(rt.r[0]);
    abi.retLr();
}

const AiQueueFilter = union(enum) {
    unit_class: u8,
    unit_type: u8,
    fighter_or_bomber,
};

fn buildAiUnitActionPhaseQueue(comptime filter: AiQueueFilter, comptime sort_queue: bool, comptime handler_addr: u32) void {
    mem.writeU32(types.addr.ai_unit_queue_cursor, types.addr.ai_unit_queue_buf);
    const base_idx: u32 = mem.readU16(types.addr.active_army_unit_base);
    const units_base = mem.readU32(types.addr.unit_list_ptr);

    var idx: u32 = base_idx +% 1;
    const end_idx: u32 = base_idx +% 0x40;
    while (idx < end_idx) : (idx += 1) {
        const u_ptr = units_base +% idx *% @as(u32, types.unit_record_stride);
        const u_type = mem.readU8(u_ptr);
        if (u_type == 0) continue;
        if ((mem.readU8(u_ptr +% 1) & 1) != 0) continue;
        switch (filter) {
            .unit_class => |cls| if (mem.readU8(types.UnitStats.entryAddr(u_type) +% types.UnitStats.unit_class_off) != cls) continue,
            .unit_type => |ut| if (u_type != ut) continue,
            .fighter_or_bomber => if ((u_type -% 0x10) > 1) continue,
        }
        const cur = mem.readU32(types.addr.ai_unit_queue_cursor);
        mem.writeU8(cur, @truncate(idx));
        mem.writeU32(types.addr.ai_unit_queue_cursor, cur +% 1);
    }

    mem.writeU8(mem.readU32(types.addr.ai_unit_queue_cursor), 0);
    mem.writeU32(types.addr.ai_unit_queue_cursor, types.addr.ai_unit_queue_buf);
    if (sort_queue) {
        sortAiUnitActionQueueByMoveRangeNative(mem.readU32(types.addr.ai_queue_sort_order));
    }
    mem.writeU32(types.addr.ai_phase_handler_ptr, handler_addr);
    mem.writeU16(types.addr.ai_state_51b0, 2);
}

/// Queue active army unacted infantry (`unit_class == 1`), sort, and arm capture phase handler (`0x080638A4`).
pub fn queueAiPhaseInfantryCaptureNative() void {
    buildAiUnitActionPhaseQueue(.{ .unit_class = 1 }, true, 0x0806_46B1);
}

/// Queue AI phase: infantry capture (`0x080638A4`).
pub fn queueAiPhaseInfantryCapture() callconv(.c) void {
    if (!abi.enter(0x080638A4)) return;
    if (comptime hal.config.is_native) {
        queueAiPhaseInfantryCaptureNative();
        abi.retLr();
        return;
    }
    abi.fetches(21);
    queueAiPhaseInfantryCaptureNative();
    abi.retLr();
}

/// Queue active army unacted indirect artillery (`unit_class == 3`) and arm artillery hold handler (`0x08063964`).
pub fn queueAiPhaseArtilleryHoldNative() void {
    buildAiUnitActionPhaseQueue(.{ .unit_class = 3 }, false, 0x0806_4821);
}

/// Queue AI phase: artillery hold (`0x08063964`).
pub fn queueAiPhaseArtilleryHold() callconv(.c) void {
    if (!abi.enter(0x08063964)) return;
    if (comptime hal.config.is_native) {
        queueAiPhaseArtilleryHoldNative();
        abi.retLr();
        return;
    }
    abi.fetches(24);
    queueAiPhaseArtilleryHoldNative();
    abi.retLr();
}

/// Queue active army unacted transports (`unit_class == 4`), sort, and arm transport load handler (`0x08063A1C`).
pub fn queueAiPhaseTransportLoadNative() void {
    buildAiUnitActionPhaseQueue(.{ .unit_class = 4 }, true, 0x0806_48A9);
}

/// Queue AI phase: transport load (`0x08063A1C`).
pub fn queueAiPhaseTransportLoad() callconv(.c) void {
    if (!abi.enter(0x08063A1C)) return;
    if (comptime hal.config.is_native) {
        queueAiPhaseTransportLoadNative();
        abi.retLr();
        return;
    }
    abi.fetches(21);
    queueAiPhaseTransportLoadNative();
    abi.retLr();
}

/// Queue active army unacted Fighters/Bombers (`0x10..0x11`), sort, and arm combat handler (`0x08063ADC`).
pub fn queueAiPhaseAirFightersBombersNative() void {
    buildAiUnitActionPhaseQueue(.fighter_or_bomber, true, 0x0806_48ED);
}

/// Queue AI phase: fighters and bombers (`0x08063ADC`).
pub fn queueAiPhaseAirFightersBombers() callconv(.c) void {
    if (!abi.enter(0x08063ADC)) return;
    if (comptime hal.config.is_native) {
        queueAiPhaseAirFightersBombersNative();
        abi.retLr();
        return;
    }
    abi.fetches(20);
    queueAiPhaseAirFightersBombersNative();
    abi.retLr();
}

/// Queue active army unacted naval combat units (`unit_class == 5`), sort, and arm combat handler (`0x08063B8C`).
pub fn queueAiPhaseNavalCombatNative() void {
    buildAiUnitActionPhaseQueue(.{ .unit_class = 5 }, true, 0x0806_48ED);
}

/// Queue AI phase: naval combat (`0x08063B8C`).
pub fn queueAiPhaseNavalCombat() callconv(.c) void {
    if (!abi.enter(0x08063B8C)) return;
    if (comptime hal.config.is_native) {
        queueAiPhaseNavalCombatNative();
        abi.retLr();
        return;
    }
    abi.fetches(21);
    queueAiPhaseNavalCombatNative();
    abi.retLr();
}

/// Queue active army unacted direct-combat units (`unit_class == 2`), sort, and arm handler `0x08064981` (`0x08063CAC`).
pub fn queueAiPhaseDirectCombatANative() void {
    buildAiUnitActionPhaseQueue(.{ .unit_class = 2 }, true, 0x0806_4981);
}

/// Queue AI phase: direct combat A (`0x08063CAC`).
pub fn queueAiPhaseDirectCombatA() callconv(.c) void {
    if (!abi.enter(0x08063CAC)) return;
    if (comptime hal.config.is_native) {
        queueAiPhaseDirectCombatANative();
        abi.retLr();
        return;
    }
    abi.fetches(21);
    queueAiPhaseDirectCombatANative();
    abi.retLr();
}

/// Queue active army unacted infantry (`unit_class == 1`) and arm infantry advance handler (`0x08063D6C`).
pub fn queueAiPhaseInfantryAdvanceNative() void {
    buildAiUnitActionPhaseQueue(.{ .unit_class = 1 }, false, 0x0806_4C95);
}

/// Queue AI phase: infantry advance (`0x08063D6C`).
pub fn queueAiPhaseInfantryAdvance() callconv(.c) void {
    if (!abi.enter(0x08063D6C)) return;
    if (comptime hal.config.is_native) {
        queueAiPhaseInfantryAdvanceNative();
        abi.retLr();
        return;
    }
    abi.fetches(24);
    queueAiPhaseInfantryAdvanceNative();
    abi.retLr();
}

/// Queue active army unacted direct-combat units (`unit_class == 2`), sort, and arm handler `0x080649B1` (`0x08063E24`).
pub fn queueAiPhaseDirectCombatBNative() void {
    buildAiUnitActionPhaseQueue(.{ .unit_class = 2 }, true, 0x0806_49B1);
}

/// Queue AI phase: direct combat B (`0x08063E24`).
pub fn queueAiPhaseDirectCombatB() callconv(.c) void {
    if (!abi.enter(0x08063E24)) return;
    if (comptime hal.config.is_native) {
        queueAiPhaseDirectCombatBNative();
        abi.retLr();
        return;
    }
    abi.fetches(21);
    queueAiPhaseDirectCombatBNative();
    abi.retLr();
}

/// Queue active army unacted direct-combat units (`unit_class == 2`), sort, and arm handler `0x08064C59` (`0x08063EE4`).
pub fn queueAiPhaseDirectCombatCNative() void {
    buildAiUnitActionPhaseQueue(.{ .unit_class = 2 }, true, 0x0806_4C59);
}

/// Queue AI phase: direct combat C (`0x08063EE4`).
pub fn queueAiPhaseDirectCombatC() callconv(.c) void {
    if (!abi.enter(0x08063EE4)) return;
    if (comptime hal.config.is_native) {
        queueAiPhaseDirectCombatCNative();
        abi.retLr();
        return;
    }
    abi.fetches(21);
    queueAiPhaseDirectCombatCNative();
    abi.retLr();
}

/// Queue active army unacted transports (`unit_class == 4`), sort, and arm unload handler (`0x08063FA4`).
pub fn queueAiPhaseTransportUnloadNative() void {
    buildAiUnitActionPhaseQueue(.{ .unit_class = 4 }, true, 0x0806_4C89);
}

/// Queue AI phase: transport unload (`0x08063FA4`).
pub fn queueAiPhaseTransportUnload() callconv(.c) void {
    if (!abi.enter(0x08063FA4)) return;
    if (comptime hal.config.is_native) {
        queueAiPhaseTransportUnloadNative();
        abi.retLr();
        return;
    }
    abi.fetches(21);
    queueAiPhaseTransportUnloadNative();
    abi.retLr();
}

/// Queue active army unacted landers (`unit_class == 6`) and arm lander handler (`0x08064064`).
pub fn queueAiPhaseLandersNative() void {
    buildAiUnitActionPhaseQueue(.{ .unit_class = 6 }, false, 0x0806_4DF5);
}

/// Queue AI phase: landers (`0x08064064`).
pub fn queueAiPhaseLanders() callconv(.c) void {
    if (!abi.enter(0x08064064)) return;
    if (comptime hal.config.is_native) {
        queueAiPhaseLandersNative();
        abi.retLr();
        return;
    }
    abi.fetches(24);
    queueAiPhaseLandersNative();
    abi.retLr();
}

/// Queue active army unacted APCs (`unit_type == 7`) and arm supply handler (`0x0806411C`).
pub fn queueAiPhaseApcSupplyNative() void {
    buildAiUnitActionPhaseQueue(.{ .unit_type = 7 }, false, 0x0806_5035);
}

/// Queue AI phase: APC supply (`0x0806411C`).
pub fn queueAiPhaseApcSupply() callconv(.c) void {
    if (!abi.enter(0x0806411C)) return;
    if (comptime hal.config.is_native) {
        queueAiPhaseApcSupplyNative();
        abi.retLr();
        return;
    }
    abi.fetches(24);
    queueAiPhaseApcSupplyNative();
    abi.retLr();
}

fn calcCoScaledWeaponDamage(table_base: u32, atk_type: u8, def_type: u8, active_army: u32) i32 {
    const base = mem.readU8(table_base +% (@as(u32, atk_type) -% 1) *% 24 +% (@as(u32, def_type) -% 1));
    if (base == 0) return 0;

    const entity_ptr = mem.entitySlotAddr(mem.entityTableBase(), active_army);
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    const co_id = mem.readU8(entity_ptr +% @as(u32, @offsetOf(types.UnitEntity, "co_id")));
    const pwr: u32 = mem.readU8(entity_ptr +% @as(u32, @offsetOf(types.UnitEntity, "active_flag")));
    const co_off = types.CoPower.coOffset(co_id, co_enabled);

    const mod_ptr = mem.readU32(types.addr.co_data_table +% co_off +% types.CoPower.unit_mod_table_off +% (pwr << 7) +% (@as(u32, atk_type) << 2));
    const unit_atk: i32 = @intCast(mem.readU8(mod_ptr +% types.CoPower.mod_attack_pct_off));
    const d1 = math.divSigned32(@as(i32, base) *% unit_atk, 100);
    const global_atk: i32 = @intCast(mem.readU8(types.addr.co_data_table +% co_off +% (pwr << 7) +% types.CoPower.global_attack_off));
    return math.divSigned32(d1 *% global_atk, 100);
}

/// Collect visible, strictly reachable (`reach > 0`) enemy units whose CO-scaled best weapon damage
/// exceeds `0x1387 / funds_tier_scale` into `out_ptr_in`, terminated by `0xFFFF` at `+2` (`0x08060A90`).
pub fn collectReachableHighDamageTargetsNative(out_ptr_in: u32) void {
    const active_army: u32 = (@as(u32, mem.readU8(types.addr.selected_unit_idx)) >> 6) +% 1;
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const atk_type = mem.readU8(active_unit);
    const funds_tier = getAiFundsTierNative(mem.readU8(active_unit +% 6) >> 7);
    const mult: u32 = mem.readU8(types.addr.ai_funds_tier_dmg_scale_table +% funds_tier);

    const cur_army: u16 = mem.readU16(types.addr.active_cursor_state);
    const enemy_mask = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), cur_army) +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")));
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const stride: u32 = @as(u32, types.unit_record_stride);

    var out_ptr = out_ptr_in;
    for (0..4) |slot| {
        if (((enemy_mask >> @intCast(slot)) & 1) == 0) continue;
        const start_idx: u32 = @as(u32, @intCast(slot)) << 6;
        for (start_idx..start_idx + 64) |uidx| {
            const u_idx: u32 = @intCast(uidx);
            const u_ptr = unit_list +% u_idx *% stride;
            const def_type = mem.readU8(u_ptr);
            if (def_type == 0) continue;

            const ux = mem.readU8(u_ptr +% 2);
            const uy = mem.readU8(u_ptr +% 3);
            const reach: i8 = mem.readI8(mem.readU32(types.addr.reachability_rows +% @as(u32, uy) *% 4) +% ux);
            if (reach <= 0) continue;

            if (def_type == 0x18 and map.terrain.isSubmergedUnitVisibleNative(@truncate(u_idx)) == 0) continue;
            if (map.terrain.isTileVisibleInFogNative(@truncate(cur_army), ux, uy) == 0) continue;

            const p_dmg = calcCoScaledWeaponDamage(types.addr.primary_damage_table, atk_type, def_type, active_army);
            const s_dmg = calcCoScaledWeaponDamage(types.addr.secondary_damage_table, atk_type, def_type, active_army);
            const best_i32 = @max(p_dmg, s_dmg);
            const best_dmg: u32 = @as(u16, @truncate(@as(u32, @bitCast(best_i32))));
            if (((mult *% best_dmg) & 0xFFFF) > 0x1387) {
                mem.writeU8(out_ptr, ux);
                mem.writeU8(out_ptr +% 1, uy);
                mem.writeU16(out_ptr +% 2, @bitCast(@as(i16, reach)));
                out_ptr +%= 4;
            }
        }
    }
    mem.writeU16(out_ptr +% 2, 0xFFFF);
}

/// Collect reachable high-damage enemy targets into `r0` (`0x08060A90`).
pub fn collectReachableHighDamageTargets() callconv(.c) void {
    if (!abi.enter(0x08060A90)) return;
    if (comptime hal.config.is_native) {
        collectReachableHighDamageTargetsNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(19);
    collectReachableHighDamageTargetsNative(rt.r[0]);
    abi.retLr();
}

/// Zero all 64 bytes of `addr.ai_unit_assigned_flags` (`0x08061DA0`).
pub fn clearAiUnitAssignedFlagsNative() void {
    for (0..64) |i| {
        mem.writeU8(types.addr.ai_unit_assigned_flags +% @as(u32, @intCast(i)), 0);
    }
}

/// Clear per-unit AI assigned flags (`0x08061DA0`).
pub fn clearAiUnitAssignedFlags() callconv(.c) void {
    if (!abi.enter(0x08061DA0)) return;
    if (comptime hal.config.is_native) {
        clearAiUnitAssignedFlagsNative();
        abi.retLr();
        return;
    }
    abi.fetches(6);
    clearAiUnitAssignedFlagsNative();
    abi.retLr();
}

/// Write `(x, y)` (`u16` pair) to `out_tile_ptr` if an unallied terrain-`0x08` exists
/// in the strategic route for the active transport domain category (`0x08062ECC`).
pub fn pickTileIfUnalliedTerrain8InRouteNative(x: u32, y: u32, out_tile_ptr: u32) void {
    const cat = getAiTransportMoveDomainCategoryNative();
    if (findUnalliedTerrain8InRouteCoords(cat) != null) {
        mem.writeU16(out_tile_ptr, @truncate(x));
        mem.writeU16(out_tile_ptr +% 2, @truncate(y));
    }
}

/// Select `(r0, r1)` into `r2` when an unallied terrain-8 route target exists (`0x08062ECC`).
pub fn pickTileIfUnalliedTerrain8InRoute() callconv(.c) void {
    if (!abi.enter(0x08062ECC)) return;
    if (comptime hal.config.is_native) {
        pickTileIfUnalliedTerrain8InRouteNative(rt.r[0], rt.r[1], rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(9);
    pickTileIfUnalliedTerrain8InRouteNative(rt.r[0], rt.r[1], rt.r[2]);
    abi.retLr();
}

/// If `addr.ai_co_power_counter > 15`, reset it to `1` and return `1`; else return `0` (`0x080632AC`).
pub fn consumeAiCoPowerDelayFlagNative() u8 {
    if (mem.readU32(types.addr.ai_co_power_counter) > 15) {
        mem.writeU32(types.addr.ai_co_power_counter, 1);
        return 1;
    }
    return 0;
}

/// Consume AI CO Power delay counter (`0x080632AC`).
pub fn consumeAiCoPowerDelayFlag() callconv(.c) void {
    if (!abi.enter(0x080632AC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = consumeAiCoPowerDelayFlagNative();
        abi.retLr();
        return;
    }
    abi.fetches(6);
    abi.setRegNz(&rt.r[0], consumeAiCoPowerDelayFlagNative());
    abi.retLr();
}

/// Return `1` when `ai_co_power_counter <= 1` and any active-army unit slot `1..63` has `HP <= 90` (`0x080632C4`).
pub fn shouldAiUseHealCoPowerNative() u8 {
    if (mem.readU32(types.addr.ai_co_power_counter) > 1) return 0;

    const base_idx: u32 = mem.readU16(types.addr.active_army_unit_base);
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const stride: u32 = @as(u32, types.unit_record_stride);

    var count: u32 = 0;
    for (base_idx + 1..base_idx + 64) |idx| {
        const u_ptr = unit_list +% @as(u32, @intCast(idx)) *% stride;
        if (mem.readU8(u_ptr) == 0) continue;
        if ((mem.readU8(u_ptr +% 4) & 0x7F) <= 0x5A) {
            count += 1;
        }
    }
    return if (count != 0) 1 else 0;
}

/// Check whether AI should trigger healing CO Power (`0x080632C4`).
pub fn shouldAiUseHealCoPower() callconv(.c) void {
    if (!abi.enter(0x080632C4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = shouldAiUseHealCoPowerNative();
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.setRegNz(&rt.r[0], shouldAiUseHealCoPowerNative());
    abi.retLr();
}

/// Return `1` when `ai_co_power_counter <= 1` and weather is clear or already matching weather mode 2..3 (`0x08063324`).
pub fn shouldAiUseWeatherCoPowerNative() u8 {
    if (mem.readU32(types.addr.ai_co_power_counter) > 1) return 0;
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off) != 1) return 1;
    const mode = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_mode_off);
    return if ((mode -% 2) <= 1) 1 else 0;
}

/// Check whether AI should trigger weather CO Power (`0x08063324`).
pub fn shouldAiUseWeatherCoPower() callconv(.c) void {
    if (!abi.enter(0x08063324)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = shouldAiUseWeatherCoPowerNative();
        abi.retLr();
        return;
    }
    abi.fetches(6);
    abi.setRegNz(&rt.r[0], shouldAiUseWeatherCoPowerNative());
    abi.retLr();
}

/// Randomly select one of the three Meteor Strike targeting heuristics (`% 3`) for `army_id` (`0x08063358`).
pub fn selectRandomMeteorTargetUnitNative(army_id: u16) u8 {
    const r = math.nextRngNative() % 3;
    return @truncate(switch (r) {
        0 => findBestMeteorTargetByValueNative(army_id),
        1 => findBestMeteorTargetByHpNative(army_id),
        else => findBestMeteorTargetByWeightedValueNative(army_id),
    });
}

/// Randomly select Meteor target unit index for `r0` (`u16`) (`0x08063358`).
pub fn selectRandomMeteorTargetUnit() callconv(.c) void {
    if (!abi.enter(0x08063358)) return;
    const army_id: u16 = @truncate(rt.r[0]);
    if (comptime hal.config.is_native) {
        rt.r[0] = selectRandomMeteorTargetUnitNative(army_id);
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.setRegNz(&rt.r[0], selectRandomMeteorTargetUnitNative(army_id));
    abi.retLr();
}

/// Scan active-army units (`0..63`) for an eligible reachable transport for `active_unit`,
/// writing its `(x, y)` `u16` pair into `out_tile_ptr` or updating transport priority bits (`0x08066664`).
pub fn findReachableTransportToLoadActiveUnitNative(out_tile_ptr: u32) void {
    const base_idx: u32 = mem.readU16(types.addr.active_army_unit_base);
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const stride: u32 = @as(u32, types.unit_record_stride);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const active_type = mem.readU8(active_unit);
    const ws = mem.cameraStateAddr();

    for (base_idx..base_idx + 64) |idx| {
        const u_ptr = unit_list +% @as(u32, @intCast(idx)) *% stride;
        const u_type = mem.readU8(u_ptr);
        if (u_type == 0) continue;
        if ((mem.readU8(u_ptr +% 1) & 8) != 0) continue;

        const ux = mem.readU8(u_ptr +% 2);
        const uy = mem.readU8(u_ptr +% 3);
        const reach: i8 = mem.readI8(mem.readU32(types.addr.reachability_rows +% @as(u32, uy) *% 4) +% ux);
        if (reach < 0) continue;

        const transport_tbl = mem.readU32(types.UnitStats.entryAddr(u_type) +% types.UnitStats.transport_table_ptr_off);
        if (mem.readU8(transport_tbl +% 1 +% active_type) == 0) continue;

        const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, uy))) +% ux;
        const terrain_id = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F;
        if (mem.readU8(transport_tbl +% 0x1A +% terrain_id) == 0) continue;

        if (u_type == 0x07 or u_type == 0x14) {
            const c9 = mem.readU8(u_ptr +% 9);
            if ((c9 & 0xC0) == 0 and mem.readU8(u_ptr +% 7) == 0) {
                mem.writeU16(out_tile_ptr, ux);
                mem.writeU16(out_tile_ptr +% 2, uy);
                return;
            }
            mem.writeU8(u_ptr +% 9, (c9 & 0x3F) | 0x40);
        } else if (u_type == 0x17) {
            if ((mem.readU8(active_unit +% 9) & 0x38) != 0x18) continue;
            const c9 = mem.readU8(u_ptr +% 9);
            if ((c9 & 0xC0) != 0x80 and mem.readU8(u_ptr +% 8) == 0) {
                mem.writeU16(out_tile_ptr, ux);
                mem.writeU16(out_tile_ptr +% 2, uy);
                return;
            }
            mem.writeU8(u_ptr +% 9, (c9 & 0x3F) | 0x80);
        }
    }
}

/// Find a reachable transport to load active unit, writing target tile to `r1` (`0x08066664`).
pub fn findReachableTransportToLoadActiveUnit() callconv(.c) void {
    if (!abi.enter(0x08066664)) return;
    if (comptime hal.config.is_native) {
        findReachableTransportToLoadActiveUnitNative(rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(14);
    findReachableTransportToLoadActiveUnitNative(rt.r[1]);
    abi.retLr();
}

/// Finish the current AI unit action substate (`ai_state_51b0 = 2`, `ai_action_substate_5010 = 0`) (`0x08066D4C`).
pub fn finishAiUnitActionSubstateNative() void {
    mem.writeU16(types.addr.ai_state_51b0, 2);
    mem.writeU16(types.addr.ai_action_substate_5010, 0);
}

/// Finish AI unit action substate (`0x08066D4C`).
pub fn finishAiUnitActionSubstate() callconv(.c) void {
    if (!abi.enter(0x08066D4C)) return;
    if (comptime hal.config.is_native) {
        finishAiUnitActionSubstateNative();
        abi.retLr();
        return;
    }
    abi.fetches(9);
    finishAiUnitActionSubstateNative();
    abi.retLr();
}

/// Find the closest reachable unoccupied tile to `(x_ptr, y_ptr)` for `active_unit`
/// by flooding target-distance then unit-reachability layers (`0x0805EE9C`).
pub fn findClosestReachableTileToTargetNative(x_ptr: u32, y_ptr: u32) void {
    const ws = mem.cameraStateAddr();
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const tx: u8 = @truncate(@as(u16, @bitCast(mem.readI16(x_ptr))));
    const ty: u8 = @truncate(@as(u16, @bitCast(mem.readI16(y_ptr))));

    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_target_dist_layer_off);
    pathfinding.computeReachableTilesNative(tx, ty, mem.readU8(active_unit), 0x78, 0);
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
    pathfinding.computeUnitReachableTilesNative(active_unit);

    const width_s: i16 = @bitCast(mem.readU16(ws));
    const height_s: i16 = @bitCast(mem.readU16(ws +% 2));
    var best_dist: i32 = 0x7FFF;
    var best_x: u16 = 0;
    var best_y: u16 = 0;

    if (width_s > 0 and height_s > 0) {
        const width: u32 = @intCast(width_s);
        const height: u32 = @intCast(height_s);
        for (0..height) |yy| {
            const y: u32 = @intCast(yy);
            const row_ptr = mem.readU32(types.addr.reachability_rows +% (y << 2));
            const row_base: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
            for (0..width) |xx| {
                const x: u32 = @intCast(xx);
                const reach: i8 = mem.readI8(row_ptr +% x);
                if (reach < 0) continue;
                const cell = row_base +% x;
                if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell)) != 0) continue;
                const dist: i32 = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_target_dist_layer_off, cell));
                if (dist <= best_dist) {
                    best_dist = dist;
                    best_x = @truncate(x);
                    best_y = @truncate(y);
                }
            }
        }
    }
    mem.writeU16(x_ptr, best_x);
    mem.writeU16(y_ptr, best_y);
}

/// Find closest reachable unoccupied tile to `(*r0, *r1)`, writing result back (`0x0805EE9C`).
pub fn findClosestReachableTileToTarget() callconv(.c) void {
    if (!abi.enter(0x0805EE9C)) return;
    if (comptime hal.config.is_native) {
        findClosestReachableTileToTargetNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(16);
    findClosestReachableTileToTargetNative(rt.r[0], rt.r[1]);
    abi.retLr();
}

/// Compute minimum Lander (`0x17`) approach distance to Shoal (`0x0D`) / Port (`0x0B`) tiles
/// from `-1`-terminated `{ x, y, sentinel: i16 }` entries into `ai_dropoff_layer_off` (`0x08061880`).
pub fn buildLanderDropoffDistanceLayerNative(node_list_ptr: u32) void {
    const ws = mem.cameraStateAddr();
    fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_dropoff_layer_off, 0x7F);
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);

    const width_s: i16 = @bitCast(mem.readU16(ws));
    const height_s: i16 = @bitCast(mem.readU16(ws +% 2));

    var ptr = node_list_ptr;
    while (mem.readI16(ptr +% 2) != -1) : (ptr +%= 4) {
        pathfinding.computeReachableTilesNative(mem.readU8(ptr), mem.readU8(ptr +% 1), 0x17, 0x78, 0xFFFF);
        if (width_s <= 0 or height_s <= 0) continue;
        const width: u32 = @intCast(width_s);
        const height: u32 = @intCast(height_s);
        for (0..height) |yy| {
            const y: u32 = @intCast(yy);
            const row_ptr = mem.readU32(types.addr.reachability_rows +% (y << 2));
            const row_base: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
            for (0..width) |xx| {
                const x: u32 = @intCast(xx);
                const reach: i8 = mem.readI8(row_ptr +% x);
                if (reach < 0) continue;
                const cell = row_base +% x;
                const tid = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F;
                if (tid != 0x0D and tid != 0x0B) continue;
                const dst_addr = types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_dropoff_layer_off, cell);
                if (@as(i32, reach) < @as(i32, mem.readU8(dst_addr))) {
                    mem.writeU8(dst_addr, @bitCast(reach));
                }
            }
        }
    }
}

/// Build Lander dropoff distance layer from node list `r0` (`0x08061880`).
pub fn buildLanderDropoffDistanceLayer() callconv(.c) void {
    if (!abi.enter(0x08061880)) return;
    if (comptime hal.config.is_native) {
        buildLanderDropoffDistanceLayerNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(16);
    buildLanderDropoffDistanceLayerNative(rt.r[0]);
    abi.retLr();
}

/// Flood Infantry range from `(x, y)` using AI profile cap and select `(x, y)` if
/// reachable armed role-2 allies are fewer than reachable allied Infantry (`0x08062EF8`).
pub fn pickTileIfFewerAlliedRole2ThanInfantryNative(x: u32, y: u32, out_tile_ptr: u32) void {
    const max_mp: i16 = mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 0x0F);
    pathfinding.computeReachableTilesNative(@truncate(x), @truncate(y), 1, max_mp, 0);
    if (@as(i32, @bitCast(countReachableAlliedRole2ArmedNative())) < @as(i32, @bitCast(countReachableAlliedInfantryNative()))) {
        mem.writeU16(out_tile_ptr, @truncate(x));
        mem.writeU16(out_tile_ptr +% 2, @truncate(y));
    }
}

/// Select `(r0, r1)` into `r2` when reachable role-2 allies < reachable allied Infantry (`0x08062EF8`).
pub fn pickTileIfFewerAlliedRole2ThanInfantry() callconv(.c) void {
    if (!abi.enter(0x08062EF8)) return;
    if (comptime hal.config.is_native) {
        pickTileIfFewerAlliedRole2ThanInfantryNative(rt.r[0], rt.r[1], rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(19);
    pickTileIfFewerAlliedRole2ThanInfantryNative(rt.r[0], rt.r[1], rt.r[2]);
    abi.retLr();
}

/// Flood `ai_prod_denom_5104` range from `(x, y)` using AI profile cap and select `(x, y)` if
/// reachable armed role-2 allies are fewer than `scoreReachableCapturableProperties() + 5` (`0x08062F3C`).
pub fn pickTileIfRole2BelowCaptureScorePlus5Native(x: u32, y: u32, out_tile_ptr: u32) void {
    const u_type: u8 = @truncate(mem.readU32(types.addr.ai_prod_denom_5104));
    const max_mp: i16 = mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 0x0F);
    pathfinding.computeReachableTilesNative(@truncate(x), @truncate(y), u_type, max_mp, 0);
    if (@as(i32, @bitCast(countReachableAlliedRole2ArmedNative())) < @as(i32, @bitCast(scoreReachableCapturablePropertiesNative() +% 5))) {
        mem.writeU16(out_tile_ptr, @truncate(x));
        mem.writeU16(out_tile_ptr +% 2, @truncate(y));
    }
}

/// Select `(r0, r1)` into `r2` when reachable role-2 allies < capture score + 5 (`0x08062F3C`).
pub fn pickTileIfRole2BelowCaptureScorePlus5() callconv(.c) void {
    if (!abi.enter(0x08062F3C)) return;
    if (comptime hal.config.is_native) {
        pickTileIfRole2BelowCaptureScorePlus5Native(rt.r[0], rt.r[1], rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(20);
    pickTileIfRole2BelowCaptureScorePlus5Native(rt.r[0], rt.r[1], rt.r[2]);
    abi.retLr();
}

/// Flood `ai_prod_denom_5104` range from `(x, y)` using AI profile cap and select `(x, y)` if
/// reachable allied Infantry are fewer than `scoreReachableCapturableProperties() + 2` (`0x08062FD8`).
pub fn pickTileIfInfantryBelowCaptureScorePlus2Native(x: u32, y: u32, out_tile_ptr: u32) void {
    const u_type: u8 = @truncate(mem.readU32(types.addr.ai_prod_denom_5104));
    const max_mp: i16 = mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 0x0F);
    pathfinding.computeReachableTilesNative(@truncate(x), @truncate(y), u_type, max_mp, 0);
    if (@as(i32, @bitCast(countReachableAlliedInfantryNative())) < @as(i32, @bitCast(scoreReachableCapturablePropertiesNative() +% 2))) {
        mem.writeU16(out_tile_ptr, @truncate(x));
        mem.writeU16(out_tile_ptr +% 2, @truncate(y));
    }
}

/// Select `(r0, r1)` into `r2` when reachable allied Infantry < capture score + 2 (`0x08062FD8`).
pub fn pickTileIfInfantryBelowCaptureScorePlus2() callconv(.c) void {
    if (!abi.enter(0x08062FD8)) return;
    if (comptime hal.config.is_native) {
        pickTileIfInfantryBelowCaptureScorePlus2Native(rt.r[0], rt.r[1], rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(20);
    pickTileIfInfantryBelowCaptureScorePlus2Native(rt.r[0], rt.r[1], rt.r[2]);
    abi.retLr();
}

/// Flood `ai_prod_denom_5104` range from `(x, y)` using AI profile cap and select `(x, y)` if
/// reachable enemy role-2 units are non-zero and allied low-type role-2 units are `< enemy + 5` (`0x08062F88`).
pub fn pickTileIfAlliedRole2LowBelowEnemyPlus5Native(x: u32, y: u32, out_tile_ptr: u32) void {
    const u_type: u8 = @truncate(mem.readU32(types.addr.ai_prod_denom_5104));
    const max_mp: i16 = mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 0x0F);
    pathfinding.computeReachableTilesNative(@truncate(x), @truncate(y), u_type, max_mp, 0);
    const enemy_r2 = countReachableEnemyRole2Native();
    if (enemy_r2 == 0) return;
    if (@as(i32, @bitCast(countReachableAlliedRole2LowTypeNative())) < @as(i32, @bitCast(enemy_r2 +% 5))) {
        mem.writeU16(out_tile_ptr, @truncate(x));
        mem.writeU16(out_tile_ptr +% 2, @truncate(y));
    }
}

/// Select `(r0, r1)` into `r2` when reachable allied low-type role-2 units < enemy role-2 + 5 (`0x08062F88`).
pub fn pickTileIfAlliedRole2LowBelowEnemyPlus5() callconv(.c) void {
    if (!abi.enter(0x08062F88)) return;
    if (comptime hal.config.is_native) {
        pickTileIfAlliedRole2LowBelowEnemyPlus5Native(rt.r[0], rt.r[1], rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(20);
    pickTileIfAlliedRole2LowBelowEnemyPlus5Native(rt.r[0], rt.r[1], rt.r[2]);
    abi.retLr();
}

/// Dispatch cargo unload strategy evaluation for `active_unit`'s second cargo slot at `(x, y)` (`0x08063024`).
pub fn evaluateCargoUnloadTileStrategyNative(x: u32, y: u32, out_tile_ptr: u32) void {
    const default_strat = [_]u8{
        0, 8, 8, 0, 0, 0, 0, 8,
        0, 9, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0,
        0,
    };
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const cargo2_idx: u32 = mem.readU8(active_unit +% 8);
    const cargo2_ptr = mem.readU32(types.addr.unit_list_ptr) +% cargo2_idx *% @as(u32, types.unit_record_stride);
    const cargo2_type = mem.readU8(cargo2_ptr);
    mem.writeU32(types.addr.ai_prod_denom_5104, cargo2_type);
    if (mem.readU8(active_unit +% 0xB) > 7) mem.writeU8(active_unit +% 0xB, 1);

    const raw_strat = mem.readU8(cargo2_ptr +% 0xB);
    const strat_idx: u8 = if (raw_strat != 0)
        raw_strat
    else if (cargo2_type < default_strat.len)
        default_strat[cargo2_type]
    else
        0;

    switch (strat_idx) {
        0, 9 => {},
        1, 7 => pickTileIfUnalliedTerrain8InRouteNative(x, y, out_tile_ptr),
        2 => pickTileIfFewerAlliedRole2ThanInfantryNative(x, y, out_tile_ptr),
        3, 5 => pickTileIfRole2BelowCaptureScorePlus5Native(x, y, out_tile_ptr),
        4, 6 => pickTileIfAlliedRole2LowBelowEnemyPlus5Native(x, y, out_tile_ptr),
        8 => pickTileIfInfantryBelowCaptureScorePlus2Native(x, y, out_tile_ptr),
        else => {},
    }
}

/// Evaluate second-cargo unload strategy for `(r0, r1)` into `r2` (`0x08063024`).
pub fn evaluateCargoUnloadTileStrategy() callconv(.c) void {
    if (!abi.enter(0x08063024)) return;
    if (comptime hal.config.is_native) {
        evaluateCargoUnloadTileStrategyNative(rt.r[0], rt.r[1], rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(13);
    evaluateCargoUnloadTileStrategyNative(rt.r[0], rt.r[1], rt.r[2]);
    abi.retLr();
}

/// Probe orthogonal neighbors around `(x, y)` for `active_unit`'s second cargo (`+8`),
/// and evaluate unload strategy for the picked neighbor into `out_tile_ptr`, returning `1` on match (`0x08062D6C`).
pub fn tryEvaluateSecondCargoUnloadAtTileNative(x: i32, y: i32, out_tile_ptr: u32) u8 {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const cargo2_idx: u32 = mem.readU8(active_unit +% 8);
    if (cargo2_idx == 0) return 0;

    const cargo2_ptr = mem.readU32(types.addr.unit_list_ptr) +% cargo2_idx *% @as(u32, types.unit_record_stride);
    const cargo2_type = mem.readU8(cargo2_ptr);
    const probes = [_]struct { px: i32, py: i32, dir: u32 }{
        .{ .px = x -% 1, .py = y, .dir = 4 },
        .{ .px = x +% 1, .py = y, .dir = 2 },
        .{ .px = x, .py = y -% 1, .dir = 1 },
        .{ .px = x, .py = y +% 1, .dir = 3 },
    };

    var any = false;
    var picked_x: u32 = 0;
    var picked_y: u32 = 0;
    for (probes) |pr| {
        if (canPickSecondCargoUnloadTile(pr.px, pr.py, cargo2_type, pr.dir)) {
            any = true;
            picked_x = @as(u16, @truncate(@as(u32, @bitCast(pr.px))));
            picked_y = @as(u16, @truncate(@as(u32, @bitCast(pr.py))));
        }
    }
    if (!any) return 0;

    mem.writeU16(out_tile_ptr, 0x270F);
    evaluateCargoUnloadTileStrategyNative(picked_x, picked_y, out_tile_ptr);
    return if (mem.readU16(out_tile_ptr) == 0x270F) 0 else 1;
}

/// Evaluate second cargo unload around `(r0, r1)` into `r2`, returning bool in `r0` (`0x08062D6C`).
pub fn tryEvaluateSecondCargoUnloadAtTile() callconv(.c) void {
    if (!abi.enter(0x08062D6C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = tryEvaluateSecondCargoUnloadAtTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(16);
    abi.setRegNz(&rt.r[0], tryEvaluateSecondCargoUnloadAtTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), rt.r[2]));
    abi.retLr();
}

/// Find the nearest unassigned Infantry (`u_type <= 2`) meeting `ai_pickup_role_matrix[mode_idx]`
/// and pick the closest empty transport-accessible tile to it into `out_tile_ptr` (`0x08061AB0`).
pub fn findNearestInfantryPickupTileForTransportNative(mode_idx: u32, out_tile_ptr: u32) void {
    const ws = mem.cameraStateAddr();
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
    _ = getUnitEffectiveMoveRangeNative(mem.readU32(types.addr.active_unit_ptr));

    var best_unit_dist: i16 = 0x7FFF;
    const base_idx: u32 = mem.readU16(types.addr.active_army_unit_base);
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const stride: u32 = @as(u32, types.unit_record_stride);
    const width_s: i16 = @bitCast(mem.readU16(ws));
    const height_s: i16 = @bitCast(mem.readU16(ws +% 2));

    for (base_idx..base_idx + 64) |uidx| {
        const u_idx: u32 = @intCast(uidx);
        const u_ptr = unit_list +% u_idx *% stride;
        const u_type = mem.readU8(u_ptr);
        if (u_type > 2) continue;
        if (mem.readU8(types.addr.ai_unit_assigned_flags +% (u_idx & 0x3F)) != 0) continue;

        const role: u32 = (mem.readU8(u_ptr +% 9) >> 3) & 7;
        if (mem.readU8(types.addr.ai_pickup_role_matrix +% (mode_idx << 2) +% role) == 0) continue;

        const ux = mem.readU8(u_ptr +% 2);
        const uy = mem.readU8(u_ptr +% 3);
        const u_cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, uy))) +% ux;
        const u_dist: i8 = mem.readI8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_target_dist_layer_off, u_cell));
        if (@as(i32, u_dist) > @as(i32, best_unit_dist)) continue;

        const u_move: i16 = mem.readU8(types.UnitStats.entryAddr(u_type) +% types.UnitStats.move_range_off);
        pathfinding.computeReachableTilesNative(ux, uy, 1, u_move, 0xFFFF);

        var best_tile_dist: i16 = 0x7FFF;
        var best_tile_x: u16 = 0x270F;
        var best_tile_y: u16 = 0;

        if (width_s > 0 and height_s > 0) {
            const width: u32 = @intCast(width_s);
            const height: u32 = @intCast(height_s);
            const active_type = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
            const transport_tbl = mem.readU32(types.UnitStats.entryAddr(active_type) +% types.UnitStats.transport_table_ptr_off);
            const sel_idx: u16 = mem.readU8(types.addr.selected_unit_idx);

            for (0..height) |yy| {
                const y: u32 = @intCast(yy);
                const row_ptr = mem.readU32(types.addr.reachability_rows +% (y << 2));
                const row_base: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
                for (0..width) |xx| {
                    const x: u32 = @intCast(xx);
                    const reach: i8 = mem.readI8(row_ptr +% x);
                    if (reach < 0) continue;

                    const cell = row_base +% x;
                    const td: i8 = mem.readI8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_target_dist_layer_off, cell));
                    if (@as(i32, td) > @as(i32, best_tile_dist)) continue;
                    if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell)) != 0) continue;

                    const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
                    const tid = tile_byte & 0x1F;
                    if (mem.readU8(transport_tbl +% 0x1A +% tid) == 0) continue;
                    if (unit.records.isUnitAlliedWithTileOwnerNative(sel_idx, tile_byte) and mem.readU8(types.addr.ai_production_terrain_table +% tid) != 0) continue;

                    best_tile_x = @truncate(x);
                    best_tile_y = @truncate(y);
                    best_tile_dist = td;
                }
            }
        }

        if (best_tile_x != 0x270F) {
            mem.writeU16(out_tile_ptr, best_tile_x);
            mem.writeU16(out_tile_ptr +% 2, best_tile_y);
            const b_cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, best_tile_y))) +% best_tile_x;
            best_unit_dist = mem.readI8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_target_dist_layer_off, b_cell));
        }
    }

    const out_x = mem.readU16(out_tile_ptr);
    if (out_x != 0x270F) {
        const out_y = mem.readU16(out_tile_ptr +% 2);
        const o_cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, out_y))) +% out_x;
        const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, o_cell)) & 0x3F;
        const flag_addr = types.addr.ai_unit_assigned_flags +% occ;
        mem.writeU8(flag_addr, mem.readU8(flag_addr) +% 1);
    }
}

/// Find nearest infantry pickup tile for transport (`r0 = mode_idx`, `r1 = out_tile_ptr`) (`0x08061AB0`).
pub fn findNearestInfantryPickupTileForTransport() callconv(.c) void {
    if (!abi.enter(0x08061AB0)) return;
    if (comptime hal.config.is_native) {
        findNearestInfantryPickupTileForTransportNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(17);
    findNearestInfantryPickupTileForTransportNative(rt.r[0], rt.r[1]);
    abi.retLr();
}

/// Score each unoccupied matching production facility in `ai_build_queue_ptr` by minimum distance
/// to objective `mode` (`0..4`), writing best target into `out_tile_ptr` and facility score `+3` (`0x08067D70`).
pub fn scoreAiProductionFacilitiesByObjectiveNative(skip_val: u8, mode: u8, out_tile_ptr: u32) u8 {
    if (mem.readU32(types.addr.ai_build_cursor_5004) == skip_val) return 1;

    const node_buf_base = mem.readU32(types.addr.ai_node_list_ptr);
    const queue_base = mem.readU32(types.addr.ai_build_queue_ptr);
    const ws = mem.cameraStateAddr();
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const stride: u32 = @as(u32, types.unit_record_stride);
    const active_u_type = mem.readU8(types.addr.ai_scratch_50f0 +% 6);
    const req_fac = mem.readU8(types.addr.ai_unit_role_table +% active_u_type);
    const owner_mask: u32 = mem.readU16(types.addr.active_army_owner_mask);
    const army_base: u32 = mem.readU16(types.addr.active_army_unit_base);
    const width_s: i16 = @bitCast(mem.readU16(ws));
    const height_s: i16 = @bitCast(mem.readU16(ws +% 2));

    var fi: u32 = 0;
    while (true) : (fi += 1) {
        const fac_ptr = queue_base +% (fi << 2);
        const fx = mem.readU8(fac_ptr);
        if (fx == 0xFF) break;
        if (mem.readU8(fac_ptr +% 2) != req_fac) continue;

        const fy = mem.readU8(fac_ptr +% 1);
        const f_cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, fy))) +% fx;
        if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, f_cell)) != 0) continue;

        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        pathfinding.computeReachableTilesNative(fx, fy, if (mode == 4) 0x14 else active_u_type, 0x78, 0);

        var node_ptr = node_buf_base;
        if (width_s > 0 and height_s > 0) {
            const width: u32 = @intCast(width_s);
            const height: u32 = @intCast(height_s);
            for (0..height) |yy| {
                const y: u32 = @intCast(yy);
                const row_ptr = mem.readU32(types.addr.reachability_rows +% (y << 2));
                const row_base: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
                for (0..width) |xx| {
                    const x: u32 = @intCast(xx);
                    const reach: i8 = mem.readI8(row_ptr +% x);
                    if (reach < 0) continue;

                    const cell = row_base +% x;
                    const matched = switch (mode) {
                        0 => blk: {
                            const tile = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
                            break :blk mem.readU8(types.addr.ai_capture_terrain_table +% (tile & 0x1F)) == 1 and (tile & 0xE0) != owner_mask;
                        },
                        1 => blk: {
                            const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
                            if (occ == 0 or (occ & 0xC0) != army_base) break :blk false;
                            const u = unit_list +% @as(u32, occ) *% stride;
                            break :blk mem.readU8(u) == 0x14 and mem.readU8(u +% 7) == 0;
                        },
                        2 => blk: {
                            const tid = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F;
                            break :blk tid == 0x0D or tid == 0x0B;
                        },
                        3 => blk: {
                            const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
                            if (occ == 0 or (occ & 0xC0) != army_base) break :blk false;
                            const u = unit_list +% @as(u32, occ) *% stride;
                            break :blk mem.readU8(u) <= 2 and (mem.readU8(u +% 1) & 8) == 0;
                        },
                        4 => blk: {
                            const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
                            if (occ == 0 or (occ & 0xC0) != army_base) break :blk false;
                            const u = unit_list +% @as(u32, occ) *% stride;
                            break :blk mem.readU8(types.addr.ai_ground_transportable_table +% mem.readU8(u)) != 0 and (mem.readU8(u +% 1) & 8) == 0;
                        },
                        else => false,
                    };
                    if (matched) {
                        mem.writeU8(node_ptr, @truncate(x));
                        mem.writeU8(node_ptr +% 1, @truncate(y));
                        mem.writeU16(node_ptr +% 2, @bitCast(@as(i16, reach)));
                        node_ptr +%= 4;
                    }
                }
            }
        }
        mem.writeU16(node_ptr +% 2, 0xFFFF);
        const best_score = popLowestScoreTileIntoOutNative(node_buf_base, out_tile_ptr);
        if (best_score == 0x7FFF) return 0;
        mem.writeU8(fac_ptr +% 3, @truncate(@as(u16, @bitCast(best_score))));
    }
    return 1;
}

/// Score AI production facilities by objective `(r0 = skip_val, r1 = mode, r2 = out_tile_ptr)` (`0x08067D70`).
pub fn scoreAiProductionFacilitiesByObjective() callconv(.c) void {
    if (!abi.enter(0x08067D70)) return;
    const skip_val: u8 = @truncate(rt.r[0]);
    const mode: u8 = @truncate(rt.r[1]);
    if (comptime hal.config.is_native) {
        rt.r[0] = scoreAiProductionFacilitiesByObjectiveNative(skip_val, mode, rt.r[2]);
        abi.retLr();
        return;
    }
    abi.fetches(22);
    abi.setRegNz(&rt.r[0], scoreAiProductionFacilitiesByObjectiveNative(skip_val, mode, rt.r[2]));
    abi.retLr();
}

/// Count total owned properties (`cities + bases + airports + ports + 1`) for `army_id` (`0x08068824`).
pub fn countArmyTotalPropertiesNative(army_id: u8) u32 {
    const entity_ptr = mem.entitySlotAddr(mem.entityTableBase(), army_id);
    return @as(u32, mem.readU8(entity_ptr +% 0x0C)) +%
        mem.readU8(entity_ptr +% 0x0D) +%
        mem.readU8(entity_ptr +% 0x0E) +%
        mem.readU8(entity_ptr +% 0x0F) +%
        1;
}

/// Count total owned properties for `army_id` (`0x08068824`).
pub fn countArmyTotalProperties() callconv(.c) void {
    if (!abi.enter(0x08068824)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = countArmyTotalPropertiesNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(18);
    abi.setRegNz(&rt.r[0], countArmyTotalPropertiesNative(@truncate(rt.r[0])));
    abi.retLr();
}

/// Select the lowest-score (`< 0xFE`) matching facility from the AI build queue into `out_xy_ptr`, marking it `0xFE` (`0x080680D0`).
pub fn selectBestScoredAiProductionFacilityNative(out_xy_ptr: u32) u8 {
    mem.writeU16(out_xy_ptr, 0x270F);
    const queue_base = mem.readU32(types.addr.ai_build_queue_ptr);
    const prod_unit = mem.readU8(types.addr.ai_scratch_50f0 +% 6);
    const req_fac = mem.readU8(types.addr.ai_unit_role_table +% prod_unit);

    var best_score: u8 = 0xFE;
    var best_idx: u32 = 0;
    var idx: u32 = 0;
    while (mem.readU8(queue_base +% (idx << 2)) != 0xFF) : (idx +%= 1) {
        const entry = queue_base +% (idx << 2);
        const score = mem.readU8(entry +% 3);
        if (score >= best_score) continue;
        if (req_fac != mem.readU8(entry +% 2)) continue;
        mem.writeU16(out_xy_ptr, mem.readU8(entry));
        mem.writeU16(out_xy_ptr +% 2, mem.readU8(entry +% 1));
        best_score = score;
        best_idx = idx;
    }
    if (mem.readU16(out_xy_ptr) == 0x270F) return 0;
    mem.writeU8(queue_base +% (best_idx << 2) +% 3, 0xFE);
    return 1;
}

/// Select the lowest-score matching AI production facility (`0x080680D0`).
pub fn selectBestScoredAiProductionFacility() callconv(.c) void {
    if (!abi.enter(0x080680D0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = selectBestScoredAiProductionFacilityNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(18);
    abi.setRegNz(&rt.r[0], selectBestScoredAiProductionFacilityNative(rt.r[0]));
    abi.retLr();
}

/// Select a production facility matching `ai_scratch_50f0[+6]`, preferring objective-scored facilities unless `role == 5` (`0x08067C38`).
pub fn pickAiProductionFacilityForSelectedUnitNative(out_xy_ptr: u32) u8 {
    mem.writeU16(out_xy_ptr, 0x270F);
    const role = mem.readU8(types.addr.ai_scratch_50f0 +% 7);
    if (role != 5) {
        const unit_type = mem.readU8(types.addr.ai_scratch_50f0 +% 6);
        const move_domain = mem.readU8(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.move_domain_off);
        if (unit_type == 0x14 and scoreAiProductionFacilitiesByObjectiveNative(move_domain, 3, out_xy_ptr) == 1) {
            return selectBestScoredAiProductionFacilityNative(out_xy_ptr);
        }
        if (mem.readU8(types.addr.ai_scratch_50f0 +% 6) == 0x17 and scoreAiProductionFacilitiesByObjectiveNative(move_domain, 4, out_xy_ptr) == 1) {
            return selectBestScoredAiProductionFacilityNative(out_xy_ptr);
        }
        if (scoreAiProductionFacilitiesByObjectiveNative(move_domain, 0, out_xy_ptr) == 1) {
            return selectBestScoredAiProductionFacilityNative(out_xy_ptr);
        }
        if (mem.readU8(types.addr.ai_scratch_50f0 +% 6) <= 2 and scoreAiProductionFacilitiesByObjectiveNative(0x10, 1, out_xy_ptr) == 1) {
            return selectBestScoredAiProductionFacilityNative(out_xy_ptr);
        }
        const req_fac_check = mem.readU8(types.addr.ai_unit_role_table +% mem.readU8(types.addr.ai_scratch_50f0 +% 6));
        if (req_fac_check != 2 and scoreAiProductionFacilitiesByObjectiveNative(move_domain, 2, out_xy_ptr) == 1) {
            return selectBestScoredAiProductionFacilityNative(out_xy_ptr);
        }
    }

    const queue_base = mem.readU32(types.addr.ai_build_queue_ptr);
    const req_fac = mem.readU8(types.addr.ai_unit_role_table +% mem.readU8(types.addr.ai_scratch_50f0 +% 6));
    var idx: u32 = 0;
    var picked_idx: u32 = 0;
    while (mem.readU8(queue_base +% (idx << 2)) != 0xFF) : (idx +%= 1) {
        const entry = queue_base +% (idx << 2);
        if (mem.readU8(entry +% 3) > 0xFD) continue;
        if (req_fac == mem.readU8(entry +% 2)) {
            mem.writeU16(out_xy_ptr, mem.readU8(entry));
            mem.writeU16(out_xy_ptr +% 2, mem.readU8(entry +% 1));
            picked_idx = idx;
            break;
        }
    }
    if (mem.readU16(out_xy_ptr) == 0x270F) return 0;
    mem.writeU8(queue_base +% (picked_idx << 2) +% 3, 0xFE);
    return 1;
}

/// Select a production facility for the chosen unit (`0x08067C38`).
pub fn pickAiProductionFacilityForSelectedUnit() callconv(.c) void {
    if (!abi.enter(0x08067C38)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = pickAiProductionFacilityForSelectedUnitNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(14);
    abi.setRegNz(&rt.r[0], pickAiProductionFacilityForSelectedUnitNative(rt.r[0]));
    abi.retLr();
}

/// Compute net enemy HP threat per unit type in `ai_ratio_table[1..=24]`, subtracting CO-scaled allied counter-damage (`0x08069748`).
pub fn computeAiEnemyThreatTotalsNative() void {
    for (0..25) |i| {
        mem.writeU16(types.addr.ai_ratio_table +% (@as(u32, @intCast(i)) << 1), 0);
    }
    var allied_hp: [25]u16 = @splat(0);

    const active_army: u32 = mem.readU16(types.addr.active_cursor_state);
    const enemy_mask = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), active_army) +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")));
    const unit_list = mem.readU32(types.addr.unit_list_ptr);

    for (0..4) |slot| {
        const is_enemy = ((enemy_mask >> @intCast(slot)) & 1) != 0;
        const start_idx: u32 = @as(u32, @intCast(slot)) << 6;
        for (start_idx..start_idx + 64) |uidx| {
            const u_ptr = unit_list +% @as(u32, @intCast(uidx)) *% @as(u32, types.unit_record_stride);
            const u_type = mem.readU8(u_ptr);
            if (u_type == 0) continue;
            const hp: u16 = mem.readU8(u_ptr +% 4) & 0x7F;
            if (is_enemy) {
                const cell = types.addr.ai_ratio_table +% (@as(u32, u_type) << 1);
                mem.writeU16(cell, mem.readU16(cell) +% hp);
            } else if (u_type < 25) {
                allied_hp[u_type] +%= hp;
            }
        }
    }

    for (1..25) |def_i| {
        const def_type: u8 = @intCast(def_i);
        const cell = types.addr.ai_ratio_table +% (@as(u32, def_type) << 1);
        if (mem.readU16(cell) == 0) continue;
        for (1..25) |atk_i| {
            const atk_type: u8 = @intCast(atk_i);
            var threat: i32 = mem.readI16(cell);
            const base_dmg = mem.readU8(types.addr.primary_damage_table +% (@as(u32, atk_type) -% 1) *% 24 +% (@as(u32, def_type) -% 1));
            if (base_dmg != 0) {
                const scaled_dmg = calcCoScaledWeaponDamage(types.addr.primary_damage_table, atk_type, def_type, active_army);
                const ally_hp: i32 = @intCast(allied_hp[atk_type]);
                threat -%= scaled_dmg *% ally_hp;
            }
            mem.writeU16(cell, @truncate(@as(u32, @bitCast(threat))));
        }
    }
}

/// Compute net enemy HP threat per unit type in `ai_ratio_table` (`0x08069748`).
pub fn computeAiEnemyThreatTotals() callconv(.c) void {
    if (!abi.enter(0x08069748)) return;
    if (comptime hal.config.is_native) {
        computeAiEnemyThreatTotalsNative();
        abi.retLr();
        return;
    }
    abi.fetches(12);
    computeAiEnemyThreatTotalsNative();
    abi.retLr();
}

/// Decide whether AI needs Infantry/Mech (`1`/`2`) based on counts/ratios/property density and roll RNG vs `mech_chance` (`0x08066FCC`).
pub fn evaluateAiInfantryNeedNative(mech_chance: i16) void {
    if (countAiBuildQueueByTypeNative(2) == 0) return;

    const total_units: i32 = @bitCast(mem.readU32(types.addr.ai_total_units));
    const inf_count: i32 = @bitCast(mem.readU32(types.addr.ai_prod_denom_5104));
    const ratio: i32 = if (total_units != 0) math.divSigned32(inf_count *% 100, total_units) else 0;
    const profile_ptr = mem.readU32(types.addr.ai_profile_ptr);
    const need_low_count = inf_count < @as(i32, mem.readU8(profile_ptr));
    const need_low_ratio = ratio <= @as(i32, mem.readU8(profile_ptr +% 2));

    if (!need_low_count and !need_low_ratio) {
        const prop_total: i32 = @bitCast(countArmyTotalPropertiesNative(0));
        if (prop_total == 0) return;
        const prop_ratio = math.divSigned32(inf_count *% 100, prop_total);
        if (prop_ratio > @as(i32, mem.readU8(profile_ptr +% 1))) return;
    }

    const roll: u32 = math.nextRngNative() % 100;
    const chance_u32: u32 = @bitCast(@as(i32, mech_chance));
    const unit_type: u8 = if (roll >= chance_u32) 1 else 2;
    mem.writeU8(types.addr.ai_scratch_50f0 +% 6, unit_type);
}

/// Evaluate Infantry/Mech production need into `ai_scratch_50f0[+6]` (`0x08066FCC`).
pub fn evaluateAiInfantryNeed() callconv(.c) void {
    if (!abi.enter(0x08066FCC)) return;
    const mech_chance: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    if (comptime hal.config.is_native) {
        evaluateAiInfantryNeedNative(mech_chance);
        abi.retLr();
        return;
    }
    abi.fetches(9);
    evaluateAiInfantryNeedNative(mech_chance);
    abi.retLr();
}

/// Pick the strongest affordable counter-unit against the highest net enemy threat when no unit is selected (`0x080671E0`).
pub fn evaluateAiCounterUnitProductionNative() void {
    if (mem.readU8(types.addr.ai_scratch_50f0 +% 6) != 0) return;

    const total_units: i32 = @bitCast(mem.readU32(types.addr.ai_total_units));
    const air_pct: i32 = if (total_units == 0)
        100
    else
        math.divSigned32(@as(i32, @bitCast(countActiveArmyUnitsByClassNative(4))) *% 100, total_units);

    computeAiEnemyThreatTotalsNative();

    const active_army: u32 = mem.readU16(types.addr.active_cursor_state);
    const army_gold = mem.readU32(mem.entitySlotAddr(mem.entityTableBase(), active_army) +% @as(u32, @offsetOf(types.UnitEntity, "gold")));
    const profile_ptr = mem.readU32(types.addr.ai_profile_ptr);

    while (true) {
        var best_threat: i16 = 0;
        var target_type: u8 = 0;
        for (1..25) |ti| {
            const th = mem.readI16(types.addr.ai_ratio_table +% (@as(u32, @intCast(ti)) << 1));
            if (best_threat < th) {
                best_threat = th;
                target_type = @intCast(ti);
            }
        }
        if (target_type == 0) return;

        const min_dmg: i32 = if (@as(i32, best_threat) > 100)
            40
        else
            @as(u8, @truncate(@as(u32, @bitCast(math.divSigned32(@as(i32, best_threat), 3)))));

        var scores: [24]u8 = @splat(0);
        for (0..24) |i| {
            if (mem.readU8(profile_ptr +% @as(u32, @intCast(i)) *% 12 +% 0x1B) == 0) {
                scores[i] = 0;
                continue;
            }
            const cand: u8 = @intCast(i + 1);
            const base = mem.readU8(types.addr.primary_damage_table +% (@as(u32, cand) -% 1) *% 24 +% (@as(u32, target_type) -% 1));
            if (base == 0) {
                scores[i] = 0;
                continue;
            }
            const scaled = calcCoScaledWeaponDamage(types.addr.primary_damage_table, cand, target_type, active_army);
            scores[i] = if (scaled >= min_dmg) @truncate(@as(u32, @bitCast(scaled))) else 0;
        }

        while (true) {
            var best_score: i16 = 0;
            var best_cand: u8 = 0;
            for (1..25) |ci| {
                const sc: i32 = @intCast(scores[ci - 1]);
                if (@as(i32, best_score) < sc) {
                    best_score = @intCast(sc);
                    best_cand = @intCast(ci);
                }
            }
            if (best_cand == 0) {
                mem.writeU16(types.addr.ai_ratio_table +% (@as(u32, target_type) << 1), 0);
                break;
            }
            scores[best_cand - 1] = 0;

            const stats_addr = types.UnitStats.entryAddr(best_cand);
            const move_domain = mem.readU8(stats_addr +% types.UnitStats.move_domain_off);
            const req_fac: u8 = if (move_domain == 0x10) 4 else if (move_domain == 0x20) 6 else 2;
            const adj_cost: u32 = calcCoAdjustedUnitCost(best_cand, active_army) & 0xFFFF;
            if (countAiBuildQueueByTypeNative(req_fac) == 0) continue;
            if (adj_cost > army_gold) continue;

            const unit_class = mem.readU8(stats_addr +% types.UnitStats.unit_class_off);
            if (unit_class == 4 and air_pct > @as(i32, mem.readU8(profile_ptr +% 0x21))) {
                mem.writeU16(types.addr.ai_ratio_table +% (@as(u32, target_type) << 1), 0);
                break;
            }

            const spend_pct: u32 = if (army_gold != 0) (adj_cost *% 100) / army_gold else 0;
            if (spend_pct > mem.readU8(profile_ptr +% 0x23)) {
                mem.writeU16(types.addr.ai_ratio_table +% (@as(u32, target_type) << 1), 0);
                break;
            }

            mem.writeU8(types.addr.ai_scratch_50f0 +% 6, best_cand);
            return;
        }
    }
}

/// Evaluate counter-unit production against net enemy threats (`0x080671E0`).
pub fn evaluateAiCounterUnitProduction() callconv(.c) void {
    if (!abi.enter(0x080671E0)) return;
    if (comptime hal.config.is_native) {
        evaluateAiCounterUnitProductionNative();
        abi.retLr();
        return;
    }
    abi.fetches(14);
    evaluateAiCounterUnitProductionNative();
    abi.retLr();
}

/// Check whether `unit_a` and `unit_b` are within maximum mutual threat range (`0x08069134`).
pub fn isUnitWithinEnemyThreatDistanceNative(unit_a_ptr: u32, unit_b_ptr: u32) u8 {
    const dx: i32 = @as(i32, mem.readU8(unit_a_ptr +% 2)) - @as(i32, mem.readU8(unit_b_ptr +% 2));
    const dy: i32 = @as(i32, mem.readU8(unit_a_ptr +% 3)) - @as(i32, mem.readU8(unit_b_ptr +% 3));
    const dist: i32 = (if (dx < 0) -dx else dx) + (if (dy < 0) -dy else dy);
    const b_type = mem.readU8(unit_b_ptr);
    const b_max_range = mem.readU8(types.UnitStats.entryAddr(b_type) +% types.UnitStats.max_range_off);
    const limit: i32 = if (b_max_range == 1)
        @as(i32, getUnitEffectiveMoveRangeNative(unit_a_ptr)) +% @as(i32, getUnitEffectiveMoveRangeNative(unit_b_ptr)) +% 1
    else
        @as(i32, getUnitEffectiveMoveRangeNative(unit_a_ptr)) +% @as(i32, b_max_range);
    return if (dist > limit) 0 else 1;
}

/// Return whether `r0` and `r1` are within enemy threat distance (`0x08069134`).
pub fn isUnitWithinEnemyThreatDistance() callconv(.c) void {
    if (!abi.enter(0x08069134)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isUnitWithinEnemyThreatDistanceNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(10);
    abi.setRegNz(&rt.r[0], isUnitWithinEnemyThreatDistanceNative(rt.r[0], rt.r[1]));
    abi.retLr();
}

/// Stamp threat masks for visible units in `enemy_army_id` matching `target_threat_mask` onto `ws.ai_threat_layer_off` (`0x08068F68`).
pub fn stampArmyEnemyThreatOnDangerLayerNative(enemy_army_id: u16, target_threat_mask: u8) void {
    mem.writeU16(types.addr.active_army_slot_4870, enemy_army_id);
    const start_idx: u32 = (@as(u32, enemy_army_id) -% 1) << 6;
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const ws = mem.cameraStateAddr();
    const map_w: usize = @intCast(mem.readU16(ws));
    const map_h: usize = @intCast(mem.readU16(ws +% 2));

    for (start_idx..start_idx + 64) |uidx| {
        const u_idx: u32 = @intCast(uidx);
        const u_ptr = unit_list +% u_idx *% @as(u32, types.unit_record_stride);
        const u_type = mem.readU8(u_ptr);
        if (u_type == 0) continue;

        const stats = types.UnitStats.entryAddr(u_type);
        const atk_mask = mem.readU8(stats +% types.UnitStats.attack_target_mask_off);
        if ((atk_mask & target_threat_mask) == 0) continue;
        if ((mem.readU8(u_ptr +% 1) & 0x08) != 0) continue;
        if (isUnitWithinEnemyThreatDistanceNative(active_unit, u_ptr) == 0) continue;
        if (u_type == 0x18 and map.terrain.isSubmergedUnitVisibleNative(@truncate(u_idx)) == 0) continue;

        const ux = mem.readU8(u_ptr +% 2);
        const uy = mem.readU8(u_ptr +% 3);
        if (map.terrain.isTileVisibleInFogNative(mem.readU8(types.addr.active_army_slot_4870), ux, uy) == 0) continue;

        const max_range = mem.readU8(stats +% types.UnitStats.max_range_off);
        if (max_range == 1) {
            const move_range: i16 = mem.readU8(stats +% types.UnitStats.move_range_off);
            pathfinding.computeReachableTilesNative(ux, uy, u_type, move_range, 0xFFFF);
            pathfinding.expandReachableFrontierNative(0x79);
        } else {
            pathfinding.computeReachableTilesNative(ux, uy, 0x10, max_range, 0);
        }

        for (0..map_h) |yi| {
            const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(yi)) << 2));
            const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
            for (0..map_w) |xi| {
                if (mem.readI8(reach_row +% @as(u32, @intCast(xi))) >= 0) {
                    const cell = types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, row_off +% @as(u32, @intCast(xi)));
                    mem.writeU8(cell, mem.readU8(cell) | atk_mask);
                }
            }
        }
    }
}

/// Stamp enemy army threats onto AI danger layer (`0x08068F68`).
pub fn stampArmyEnemyThreatOnDangerLayer() callconv(.c) void {
    if (!abi.enter(0x08068F68)) return;
    const enemy_army_id: u16 = @truncate(rt.r[0]);
    const target_mask: u8 = @truncate(rt.r[1]);
    if (comptime hal.config.is_native) {
        stampArmyEnemyThreatOnDangerLayerNative(enemy_army_id, target_mask);
        abi.retLr();
        return;
    }
    abi.fetches(23);
    stampArmyEnemyThreatOnDangerLayerNative(enemy_army_id, target_mask);
    abi.retLr();
}

/// Rebuild AI enemy danger map in `ws.ai_threat_layer_off` for `active_unit` if not cached (`0x08068E78`).
pub fn rebuildAiEnemyDangerMapNative() void {
    const saved_army: u16 = mem.readU16(types.addr.active_army_slot_4870);
    const flags = mem.readU8(types.addr.ai_flags_5008);
    if ((flags & 1) != 0) return;

    mem.writeU8(types.addr.ai_flags_5008, flags | 1);
    const ws = mem.cameraStateAddr();
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
    fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_threat_layer_off, 0);

    const act_type = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
    const threat_mask = mem.readU8(types.UnitStats.entryAddr(act_type) +% types.UnitStats.threat_mask_off);
    const enemy_mask = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), saved_army) +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")));
    for (0..4) |slot| {
        if (((enemy_mask >> @intCast(slot)) & 1) != 0) {
            stampArmyEnemyThreatOnDangerLayerNative(@intCast(slot + 1), threat_mask);
        }
    }
    mem.writeU16(types.addr.active_army_slot_4870, saved_army);
}

/// Rebuild AI enemy danger map if needed (`0x08068E78`).
pub fn rebuildAiEnemyDangerMap() callconv(.c) void {
    if (!abi.enter(0x08068E78)) return;
    if (comptime hal.config.is_native) {
        rebuildAiEnemyDangerMapNative();
        abi.retLr();
        return;
    }
    abi.fetches(18);
    rebuildAiEnemyDangerMapNative();
    abi.retLr();
}

/// Flood range-3 infantry influence from unallied zone properties onto `ws.ai_supply_layer_off` (`0x080685D0`).
pub fn buildAiUnalliedPropertyInfluenceLayerNative() void {
    const ws = mem.cameraStateAddr();
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
    fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_supply_layer_off, 0);

    const zone_tbl = mem.readU32(types.addr.ai_zone_table_ptr);
    const active_unit_base_u16: u16 = mem.readU16(types.addr.active_army_unit_base);
    const active_unit_base: i16 = @bitCast(active_unit_base_u16);
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const map_w: usize = @intCast(mem.readU16(ws));
    const map_h: usize = @intCast(mem.readU16(ws +% 2));

    var idx: u32 = 0;
    while (mem.readU8(zone_tbl +% (idx << 3)) != 0xFF) : (idx +%= 1) {
        const entry = zone_tbl +% (idx << 3);
        const px: u8 = mem.readU8(entry +% 1);
        const py: u8 = mem.readU8(entry +% 2);
        const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, py))) +% px;
        const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
        if ((tile_byte & 0x1F) == 0x13) continue;
        if (unit.records.isUnitAlliedWithTileOwnerNative(active_unit_base_u16, tile_byte)) continue;

        const u_id = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
        if (u_id != 0 and unit.records.areUnitsSameTeamNative(active_unit_base, @intCast(u_id))) {
            const u_type = mem.readU8(unit_list +% @as(u32, u_id) *% @as(u32, types.unit_record_stride));
            if (u_type <= 2) continue;
        }

        pathfinding.computeReachableTilesNative(px, py, 1, 3, 0);
        for (0..map_h) |yi| {
            const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(yi)) << 2));
            const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
            for (0..map_w) |xi| {
                if (mem.readI8(reach_row +% @as(u32, @intCast(xi))) >= 0) {
                    const out_cell = types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_supply_layer_off, row_off +% @as(u32, @intCast(xi)));
                    mem.writeU8(out_cell, mem.readU8(out_cell) +% 1);
                }
            }
        }
    }
}

/// Build AI unallied property influence layer (`0x080685D0`).
pub fn buildAiUnalliedPropertyInfluenceLayer() callconv(.c) void {
    if (!abi.enter(0x080685D0)) return;
    if (comptime hal.config.is_native) {
        buildAiUnalliedPropertyInfluenceLayerNative();
        abi.retLr();
        return;
    }
    abi.fetches(14);
    buildAiUnalliedPropertyInfluenceLayerNative();
    abi.retLr();
}

/// Zero all 3x32 strategic route header bytes for `active_cursor_state` (`0x08068AE0`).
pub fn clearAiStrategicRouteHeadersNative() void {
    const active_army: u32 = mem.readU16(types.addr.active_cursor_state);
    const army_base = types.addr.ai_strategic_route_table +% ((active_army *% 3) << 10);
    for (0..3) |domain| {
        for (0..32) |i| {
            mem.writeU8(army_base +% (@as(u32, @intCast(domain)) << 5) +% @as(u32, @intCast(i)), 0);
        }
    }
}

/// Clear AI strategic route headers for active army (`0x08068AE0`).
pub fn clearAiStrategicRouteHeaders() callconv(.c) void {
    if (!abi.enter(0x08068AE0)) return;
    if (comptime hal.config.is_native) {
        clearAiStrategicRouteHeadersNative();
        abi.retLr();
        return;
    }
    abi.fetches(8);
    clearAiStrategicRouteHeadersNative();
    abi.retLr();
}

/// Collect zone table entries (excluding terrain `0x13`) scored by Manhattan distance to active HQ into `ai_node_list_ptr` (`0x08068D44`).
pub fn collectAiZoneNodesByHqDistanceNative() void {
    const active_army: u32 = mem.readU16(types.addr.active_cursor_state);
    const entity_ptr = mem.entitySlotAddr(mem.entityTableBase(), active_army);
    const hq_x: i32 = @intCast(mem.readU8(entity_ptr +% 0x29));
    const hq_y: i32 = @intCast(mem.readU8(entity_ptr +% 0x2A));

    var out_ptr = mem.readU32(types.addr.ai_node_list_ptr);
    const zone_tbl = mem.readU32(types.addr.ai_zone_table_ptr);
    var idx: u32 = 0;
    while (mem.readU8(zone_tbl +% (idx << 3)) != 0xFF) : (idx +%= 1) {
        const entry = zone_tbl +% (idx << 3);
        if (mem.readU8(entry) == 0x13) continue;
        const px: u8 = mem.readU8(entry +% 1);
        const py: u8 = mem.readU8(entry +% 2);
        const dx: i32 = @as(i32, px) - hq_x;
        const dy: i32 = @as(i32, py) - hq_y;
        const dist: i32 = (if (dx < 0) -dx else dx) + (if (dy < 0) -dy else dy);
        mem.writeU8(out_ptr, px);
        mem.writeU8(out_ptr +% 1, py);
        mem.writeU16(out_ptr +% 2, @truncate(@as(u32, @bitCast(dist))));
        out_ptr +%= 4;
    }
    mem.writeU16(out_ptr +% 2, 0xFFFF);
}

/// Collect AI zone nodes scored by HQ Manhattan distance (`0x08068D44`).
pub fn collectAiZoneNodesByHqDistance() callconv(.c) void {
    if (!abi.enter(0x08068D44)) return;
    if (comptime hal.config.is_native) {
        collectAiZoneNodesByHqDistanceNative();
        abi.retLr();
        return;
    }
    abi.fetches(23);
    collectAiZoneNodesByHqDistanceNative();
    abi.retLr();
}

fn popClosestUnvisitedAiZoneNodeCoords() ?struct { x: u8, y: u8 } {
    const ws = mem.cameraStateAddr();
    var ptr = mem.readU32(types.addr.ai_node_list_ptr);
    var best_score: i16 = 0x7FFF;
    var best_ptr: u32 = 0;
    while (mem.readI16(ptr +% 2) != -1) : (ptr +%= 4) {
        const px: u8 = mem.readU8(ptr);
        const py: u8 = mem.readU8(ptr +% 1);
        const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, py))) +% px;
        if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, cell)) != 0) {
            mem.writeU16(ptr +% 2, 0x7FFF);
        } else {
            const sc: i16 = mem.readI16(ptr +% 2);
            if (sc < best_score) {
                best_score = sc;
                best_ptr = ptr;
            }
        }
    }
    if (best_score == 0x7FFF) return null;
    mem.writeU16(best_ptr +% 2, 0x7FFF);
    return .{ .x = mem.readU8(best_ptr), .y = mem.readU8(best_ptr +% 1) };
}

/// Pop the lowest-score unvisited zone node in `ai_node_list_ptr` into `out_x_ptr`/`out_y_ptr`, returning `1` on hit (`0x08068DD0`).
pub fn popClosestUnvisitedAiZoneNodeNative(out_x_ptr: u32, out_y_ptr: u32) u8 {
    const pt = popClosestUnvisitedAiZoneNodeCoords() orelse return 0;
    mem.writeU32(out_x_ptr, pt.x);
    mem.writeU32(out_y_ptr, pt.y);
    return 1;
}

/// Pop closest unvisited AI zone node (`0x08068DD0`).
pub fn popClosestUnvisitedAiZoneNode() callconv(.c) void {
    if (!abi.enter(0x08068DD0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = popClosestUnvisitedAiZoneNodeNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(18);
    abi.setRegNz(&rt.r[0], popClosestUnvisitedAiZoneNodeNative(rt.r[0], rt.r[1]));
    abi.retLr();
}

/// Partition capturable map properties into connected strategic-route components for `domain_idx` using `probe_unit_type` (`0x08068B1C`).
pub fn buildAiStrategicRoutesForDomainNative(domain_idx: u32, probe_unit_type: u32) void {
    const ws = mem.cameraStateAddr();
    fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_threat_layer_off, 0);
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
    collectAiZoneNodesByHqDistanceNative();

    const active_army: u32 = mem.readU16(types.addr.active_cursor_state);
    const army_route_base = types.addr.ai_strategic_route_table +% ((active_army *% 3) << 10);
    const hdr_base = army_route_base +% (domain_idx << 5);
    const wp_base = army_route_base +% 0x60 +% (domain_idx *% 0x3E0);
    const map_w: usize = @intCast(mem.readU16(ws));
    const map_h: usize = @intCast(mem.readU16(ws +% 2));

    var group_idx: u32 = 0;
    var wp_idx: u32 = 0;
    while (popClosestUnvisitedAiZoneNodeCoords()) |seed| {
        pathfinding.computeReachableTilesNative(seed.x, seed.y, @truncate(probe_unit_type), 0x78, 0);
        wp_idx = mem.readU8(hdr_base +% group_idx);
        group_idx +%= 1;

        scan: for (0..map_h) |yi| {
            const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(yi)) << 2));
            const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
            for (0..map_w) |xi| {
                if (mem.readI8(reach_row +% @as(u32, @intCast(xi))) < 0) continue;
                const cell = row_off +% @as(u32, @intCast(xi));
                const tid = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F;
                if (mem.readU8(types.addr.ai_capture_terrain_table +% tid) == 0) continue;
                const vis_cell = types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, cell);
                if (mem.readU8(vis_cell) != 0) continue;

                const wp_addr = wp_base +% (wp_idx << 3);
                mem.writeU8(wp_addr, @intCast(xi));
                mem.writeU8(wp_addr +% 1, @intCast(yi));
                mem.writeU32(wp_addr +% 4, types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_zone_layer_off, cell));
                mem.writeU8(vis_cell, 0xFF);
                wp_idx +%= 1;
                if (wp_idx > 0x7A) break :scan;
            }
        }
        mem.writeU8(wp_base +% (wp_idx << 3), 0xFE);
        if (group_idx > 0x1E) break;
        mem.writeU8(hdr_base +% group_idx, @truncate(wp_idx +% 1));
    }

    mem.writeU8(wp_base +% (wp_idx << 3), 0xFF);
    mem.writeU8(hdr_base +% group_idx, 0xFF);
}

/// Build AI strategic routes for domain `r0` using probe unit `r1` (`0x08068B1C`).
pub fn buildAiStrategicRoutesForDomain() callconv(.c) void {
    if (!abi.enter(0x08068B1C)) return;
    if (comptime hal.config.is_native) {
        buildAiStrategicRoutesForDomainNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(18);
    buildAiStrategicRoutesForDomainNative(rt.r[0], rt.r[1]);
    abi.retLr();
}

/// Copy `0x130` (304) AI profile bytes sequentially from `src` to `dst` (`0x080684C4`).
pub fn copyAiProfileBytesNative(dst: u32, src: u32) void {
    for (0..0x130) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(dst +% off, mem.readU8(src +% off));
    }
}

/// Copy `0x130` AI profile bytes from `r1` to `r0` (`0x080684C4`).
pub fn copyAiProfileBytes() callconv(.c) void {
    if (!abi.enter(0x080684C4)) return;
    if (comptime hal.config.is_native) {
        copyAiProfileBytesNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(12);
    copyAiProfileBytesNative(rt.r[0], rt.r[1]);
    abi.retLr();
}

/// Blend base AI profile with CO-specific overlay bytes (`+0x10..+0x130` wrapping add) (`0x080683B0`).
pub fn blendAiProfileWithCoOverlayNative(dst: u32, base_profile_id: u8, overlay_row: u8, army_id: u16) void {
    const base_ptr = types.addr.ai_profile_table +% @as(u32, base_profile_id) *% 0x130;
    const co_id = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), army_id) +% @as(u32, @offsetOf(types.UnitEntity, "co_id")));
    const overlay_idx = mem.readU8(types.addr.ai_co_profile_map +% @as(u32, overlay_row) *% 12 +% @as(u32, co_id));
    const overlay_ptr = types.addr.ai_profile_table +% @as(u32, overlay_idx) *% 0x130;

    for (0..16) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(dst +% off, mem.readU8(base_ptr +% off));
    }
    for (16..0x130) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(dst +% off, mem.readU8(base_ptr +% off) +% mem.readU8(overlay_ptr +% off));
    }
}

/// Blend AI profile with CO overlay into `r0` (`0x080683B0`).
pub fn blendAiProfileWithCoOverlay() callconv(.c) void {
    if (!abi.enter(0x080683B0)) return;
    if (comptime hal.config.is_native) {
        blendAiProfileWithCoOverlayNative(rt.r[0], @truncate(rt.r[1]), @truncate(rt.r[2]), @truncate(rt.r[3]));
        abi.retLr();
        return;
    }
    abi.fetches(20);
    blendAiProfileWithCoOverlayNative(rt.r[0], @truncate(rt.r[1]), @truncate(rt.r[2]), @truncate(rt.r[3]));
    abi.retLr();
}

/// Load and blend active AI profile buffers for `army_id` from map metadata and CO (`0x0806826C`).
pub fn loadActiveArmyAiProfileNative(army_id: u16) void {
    const map_id = mem.readU8(types.addr.battle_ui_state +% 2);
    if (map_id <= 0xA3) {
        const entry = types.addr.tile_info_table +% @as(u32, map_id) *% 60;
        const base_profile = mem.readU8(entry +% 0x22);
        const overlay_row = mem.readU8(entry +% 0x23);
        if (base_profile == 0xFF) {
            const co_id = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), army_id) +% @as(u32, @offsetOf(types.UnitEntity, "co_id")));
            const prof_idx = mem.readU8(types.addr.ai_co_profile_map +% @as(u32, overlay_row) *% 12 +% @as(u32, co_id));
            copyAiProfileBytesNative(types.addr.ai_profile_base_buf, types.addr.ai_profile_table +% @as(u32, prof_idx) *% 0x130);
        } else {
            blendAiProfileWithCoOverlayNative(types.addr.ai_profile_base_buf, base_profile, overlay_row, army_id);
        }
    } else {
        const flags = mem.readU8(types.addr.ai_flags_50e4);
        const overlay_row: u8 = if (flags <= 3) mem.readU8(types.addr.ai_custom_map_profile_row_table +% @as(u32, flags)) else 4;
        const co_id = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), army_id) +% @as(u32, @offsetOf(types.UnitEntity, "co_id")));
        const prof_idx = mem.readU8(types.addr.ai_co_profile_map +% @as(u32, overlay_row) *% 12 +% @as(u32, co_id));
        copyAiProfileBytesNative(types.addr.ai_profile_base_buf, types.addr.ai_profile_table +% @as(u32, prof_idx) *% 0x130);
    }
    copyAiProfileBytesNative(types.addr.ai_profile_active_buf, types.addr.ai_profile_base_buf);
}

/// Load AI profile for army `r0` (`0x0806826C`).
pub fn loadActiveArmyAiProfile() callconv(.c) void {
    if (!abi.enter(0x0806826C)) return;
    if (comptime hal.config.is_native) {
        loadActiveArmyAiProfileNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(20);
    loadActiveArmyAiProfileNative(@truncate(rt.r[0]));
    abi.retLr();
}

/// Zero dynamic bytes `+3..+5` across 92 entries in `*ai_zone_table_ptr` (`0x08068760`).
pub fn clearAiZoneTableDynamicFieldsNative() void {
    var ptr = mem.readU32(types.addr.ai_zone_table_ptr);
    for (0..92) |_| {
        mem.writeU8(ptr +% 3, 0);
        mem.writeU8(ptr +% 4, 0);
        mem.writeU8(ptr +% 5, 0);
        ptr +%= 8;
    }
}

/// Clear AI zone table dynamic fields (`0x08068760`).
pub fn clearAiZoneTableDynamicFields() callconv(.c) void {
    if (!abi.enter(0x08068760)) return;
    if (comptime hal.config.is_native) {
        clearAiZoneTableDynamicFieldsNative();
        abi.retLr();
        return;
    }
    abi.fetches(12);
    clearAiZoneTableDynamicFieldsNative();
    abi.retLr();
}

/// Sum property counts across enemy armies bitmask and store in `ai_zone_quota_cap` (`0x0806877C`).
pub fn countEnemyArmiesTotalPropertiesNative() void {
    mem.writeU32(types.addr.ai_zone_quota_cap, 0);
    const active_army: u32 = mem.readU16(types.addr.active_cursor_state);
    const enemy_mask = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), active_army) +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")));
    var total: u32 = 0;
    for (0..4) |slot| {
        if (((enemy_mask >> @intCast(slot)) & 1) != 0) {
            total +%= countArmyTotalPropertiesNative(@intCast(slot + 1));
        }
    }
    mem.writeU32(types.addr.ai_zone_quota_cap, total);
}

/// Count enemy properties into `ai_zone_quota_cap` (`0x0806877C`).
pub fn countEnemyArmiesTotalProperties() callconv(.c) void {
    if (!abi.enter(0x0806877C)) return;
    if (comptime hal.config.is_native) {
        countEnemyArmiesTotalPropertiesNative();
        abi.retLr();
        return;
    }
    abi.fetches(16);
    countEnemyArmiesTotalPropertiesNative();
    abi.retLr();
}

/// Evaluate whether unit `unit_ptr` needs repair (role 2) or resupply (role 1) (`0x08068848`).
pub fn evaluateAiUnitSupplyOrRepairRoleNative(unit_ptr: u32) void {
    const prof_ptr = mem.readU32(types.addr.ai_max_counter_loss_ptr);
    const hp: u8 = mem.readU8(unit_ptr +% 4) & 0x7F;
    if (hp < mem.readU8(prof_ptr +% 3)) {
        mem.writeU8(unit_ptr +% 9, (mem.readU8(unit_ptr +% 9) & 0xF8) | 2);
        return;
    }
    const u_type = mem.readU8(unit_ptr);
    const stats = types.UnitStats.entryAddr(u_type);
    if (mem.readU8(stats +% types.UnitStats.max_ammo_off) != 0 and (mem.readU16(unit_ptr +% 4) & 0x0780) == 0) {
        mem.writeU8(unit_ptr +% 9, (mem.readU8(unit_ptr +% 9) & 0xF8) | 1);
        return;
    }
    const fuel: i32 = @intCast(mem.readU8(unit_ptr +% 6) & 0x7F);
    const max_fuel: i32 = @intCast(mem.readU8(stats +% types.UnitStats.max_fuel_off));
    const fuel_pct: u8 = @truncate(@as(u32, @bitCast(math.divSigned32(fuel *% 100, max_fuel))));
    if (fuel_pct < mem.readU8(prof_ptr +% 2)) {
        mem.writeU8(unit_ptr +% 9, (mem.readU8(unit_ptr +% 9) & 0xF8) | 1);
    }
}

/// Evaluate AI supply/repair role for unit `r0` (`0x08068848`).
pub fn evaluateAiUnitSupplyOrRepairRole() callconv(.c) void {
    if (!abi.enter(0x08068848)) return;
    if (comptime hal.config.is_native) {
        evaluateAiUnitSupplyOrRepairRoleNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(18);
    evaluateAiUnitSupplyOrRepairRoleNative(rt.r[0]);
    abi.retLr();
}

/// Clear AI resupply role if unit fuel exceeds `max_fuel - 5` (`0x080688CC`).
pub fn clearAiUnitResupplyRoleIfFueledNative(unit_ptr: u32) void {
    const u_type = mem.readU8(unit_ptr);
    const max_fuel: i32 = @intCast(mem.readU8(types.UnitStats.entryAddr(u_type) +% types.UnitStats.max_fuel_off));
    const fuel: i32 = @intCast(mem.readU8(unit_ptr +% 6) & 0x7F);
    if (fuel > max_fuel - 5) {
        mem.writeU8(unit_ptr +% 9, mem.readU8(unit_ptr +% 9) & 0xF8);
    }
}

/// Clear AI resupply role if unit `r0` is fueled (`0x080688CC`).
pub fn clearAiUnitResupplyRoleIfFueled() callconv(.c) void {
    if (!abi.enter(0x080688CC)) return;
    if (comptime hal.config.is_native) {
        clearAiUnitResupplyRoleIfFueledNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(12);
    clearAiUnitResupplyRoleIfFueledNative(rt.r[0]);
    abi.retLr();
}

/// Clear AI repair role if unit HP exceeds `0x5B` (`91`) (`0x080688F8`).
pub fn clearAiUnitRepairRoleIfHealthyNative(unit_ptr: u32) void {
    if ((mem.readU8(unit_ptr +% 4) & 0x7F) > 0x5B) {
        mem.writeU8(unit_ptr +% 9, mem.readU8(unit_ptr +% 9) & 0xF8);
    }
}

/// Clear AI repair role if unit `r0` is healthy (`0x080688F8`).
pub fn clearAiUnitRepairRoleIfHealthy() callconv(.c) void {
    if (!abi.enter(0x080688F8)) return;
    if (comptime hal.config.is_native) {
        clearAiUnitRepairRoleIfHealthyNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(10);
    clearAiUnitRepairRoleIfHealthyNative(rt.r[0]);
    abi.retLr();
}

/// Maintain AI unit supply/repair roles across all 64 slots of the active army (`0x08068910`).
pub fn updateActiveArmyAiUnitRolesNative() void {
    const base: u32 = mem.readU16(types.addr.active_army_unit_base);
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const ai_prof = mem.readU32(types.addr.ai_profile_ptr);
    for (base..base + 64) |u_idx| {
        const u_ptr = unit_list +% @as(u32, @intCast(u_idx)) *% @as(u32, types.unit_record_stride);
        const u_type = mem.readU8(u_ptr);
        if (u_type == 0) continue;

        mem.writeU32(types.addr.ai_max_counter_loss_ptr, ai_prof +% (@as(u32, u_type) *% 12 +% 4));
        var role = mem.readU8(u_ptr +% 9) & 7;
        if (role > 2) {
            mem.writeU8(u_ptr +% 9, mem.readU8(u_ptr +% 9) & 0xF8);
            role = 0;
        }
        switch (role) {
            0 => evaluateAiUnitSupplyOrRepairRoleNative(u_ptr),
            1 => clearAiUnitResupplyRoleIfFueledNative(u_ptr),
            2 => clearAiUnitRepairRoleIfHealthyNative(u_ptr),
            else => unreachable,
        }
    }
}

/// Update active army AI unit roles (`0x08068910`).
pub fn updateActiveArmyAiUnitRoles() callconv(.c) void {
    if (!abi.enter(0x08068910)) return;
    if (comptime hal.config.is_native) {
        updateActiveArmyAiUnitRolesNative();
        abi.retLr();
        return;
    }
    abi.fetches(20);
    updateActiveArmyAiUnitRolesNative();
    abi.retLr();
}

/// Scan the map and set terrain domain bits (`0x01`/`0x02`/`0x04`) in `ai_flags_50e4` (`0x080689A8`).
pub fn computeAiMapTerrainDomainFlagsNative() void {
    const domain_bits = [5]u8{ 0, 0, 1, 2, 4 };
    mem.writeU8(types.addr.ai_flags_50e4, 0);
    const ws = mem.cameraStateAddr();
    const map_w: usize = @intCast(mem.readU16(ws));
    const map_h: usize = @intCast(mem.readU16(ws +% 2));
    for (0..map_h) |y| {
        const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)));
        for (0..map_w) |x| {
            const tid = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, row_off +% @as(u32, @intCast(x)))) & 0x1F;
            const idx = mem.readU8(types.addr.ai_facility_queue_type_table +% @as(u32, tid)) >> 1;
            mem.writeU8(types.addr.ai_flags_50e4, mem.readU8(types.addr.ai_flags_50e4) | domain_bits[idx]);
        }
    }
}

/// Compute map terrain domain flags in `ai_flags_50e4` (`0x080689A8`).
pub fn computeAiMapTerrainDomainFlags() callconv(.c) void {
    if (!abi.enter(0x080689A8)) return;
    if (comptime hal.config.is_native) {
        computeAiMapTerrainDomainFlagsNative();
        abi.retLr();
        return;
    }
    abi.fetches(20);
    computeAiMapTerrainDomainFlagsNative();
    abi.retLr();
}

/// Rebuild AI unallied property influence layer and clear per-unit assigned flags (`0x08068A54`).
pub fn prepareAiTurnPropertyInfluenceAndFlagsNative() void {
    buildAiUnalliedPropertyInfluenceLayerNative();
    clearAiUnitAssignedFlagsNative();
}

/// Prepare AI property influence and assigned flags (`0x08068A54`).
pub fn prepareAiTurnPropertyInfluenceAndFlags() callconv(.c) void {
    if (!abi.enter(0x08068A54)) return;
    if (comptime hal.config.is_native) {
        prepareAiTurnPropertyInfluenceAndFlagsNative();
        abi.retLr();
        return;
    }
    abi.fetches(10);
    prepareAiTurnPropertyInfluenceAndFlagsNative();
    abi.retLr();
}

/// Zero the `10 * 12 * 0x2C` (`0x14A0` bytes) AI battle sector grid at `0x0202_743C` (`0x080691A4`).
pub fn clearAiBattleSectorGridNative() void {
    for (0..0x14A0) |i| {
        mem.writeU8(types.addr.ai_battle_sector_grid +% @as(u32, @intCast(i)), 0);
    }
}

/// Clear the AI battle sector grid (`0x080691A4`).
pub fn clearAiBattleSectorGrid() callconv(.c) void {
    if (!abi.enter(0x080691A4)) return;
    if (comptime hal.config.is_native) {
        clearAiBattleSectorGridNative();
        abi.retLr();
        return;
    }
    abi.fetches(18);
    clearAiBattleSectorGridNative();
    abi.retLr();
}

/// Build strategic route components across domains `(0,1)`, `(1,6)`, and `(2,5)` for active army (`0x08068ABC`).
pub fn buildAiStrategicRoutesForActiveArmyNative() void {
    clearAiStrategicRouteHeadersNative();
    buildAiStrategicRoutesForDomainNative(0, 1);
    buildAiStrategicRoutesForDomainNative(1, 6);
    buildAiStrategicRoutesForDomainNative(2, 5);
}

/// Build strategic routes for active army (`0x08068ABC`).
pub fn buildAiStrategicRoutesForActiveArmy() callconv(.c) void {
    if (!abi.enter(0x08068ABC)) return;
    if (comptime hal.config.is_native) {
        buildAiStrategicRoutesForActiveArmyNative();
        abi.retLr();
        return;
    }
    abi.fetches(12);
    buildAiStrategicRoutesForActiveArmyNative();
    abi.retLr();
}

/// Rebuild strategic routes for every living army with an HQ when `ai_flags_50e4 & 2` is set (`0x08068A64`).
pub fn rebuildAllArmiesAiStrategicRoutesNative() void {
    const saved_army = mem.readU16(types.addr.active_cursor_state);
    if ((mem.readU8(types.addr.ai_flags_50e4) & 2) == 0) return;

    for (1..5) |army| {
        mem.writeU16(types.addr.active_cursor_state, @intCast(army));
        mem.writeU16(types.addr.active_army_slot_4870, @intCast(army));
        if (unit.records.isArmyAliveNative(@intCast(army)) != 0 and unit.records.armyHasHqNative(@intCast(army))) {
            buildAiStrategicRoutesForActiveArmyNative();
        }
    }
    mem.writeU16(types.addr.active_cursor_state, saved_army);
    mem.writeU16(types.addr.active_army_slot_4870, saved_army);
}

/// Rebuild strategic routes for all armies (`0x08068A64`).
pub fn rebuildAllArmiesAiStrategicRoutes() callconv(.c) void {
    if (!abi.enter(0x08068A64)) return;
    if (comptime hal.config.is_native) {
        rebuildAllArmiesAiStrategicRoutesNative();
        abi.retLr();
        return;
    }
    abi.fetches(16);
    rebuildAllArmiesAiStrategicRoutesNative();
    abi.retLr();
}

/// Initialize per-turn AI state: zone table, enemy property count, domain flags, CO profile, influence, sector grid, and unit roles (`0x08068368`).
pub fn initAiTurnStateNative() void {
    clearAiZoneTableDynamicFieldsNative();
    countEnemyArmiesTotalPropertiesNative();
    computeAiMapTerrainDomainFlagsNative();
    loadActiveArmyAiProfileNative(mem.readU16(types.addr.active_cursor_state));
    prepareAiTurnPropertyInfluenceAndFlagsNative();
    clearAiBattleSectorGridNative();
    updateActiveArmyAiUnitRolesNative();
    mem.writeU16(types.addr.ai_state_51b0, 1);
    mem.writeU32(types.addr.ai_co_power_counter, 0);
    mem.writeU8(types.addr.ai_turn_flag_48c4, 0);
}

/// Initialize AI turn state (`0x08068368`).
pub fn initAiTurnState() callconv(.c) void {
    if (!abi.enter(0x08068368)) return;
    if (comptime hal.config.is_native) {
        initAiTurnStateNative();
        abi.retLr();
        return;
    }
    abi.fetches(20);
    initAiTurnStateNative();
    abi.retLr();
}

inline fn addAiSectorThreatCell(gx: u32, gy: u32, field_off: u32, delta: u32) void {
    const cell_addr = types.addr.ai_battle_sector_grid +% gy *% 0x210 +% gx *% 0x2C +% field_off;
    mem.writeU32(cell_addr, mem.readU32(cell_addr) +% delta);
}

/// Accumulate weighted unit threat values into the `10x12` AI battle sector grid (`mode`: 0=enemies only, 1=allies only, 2=both) (`0x080691FC`).
pub fn accumulateAiSectorUnitThreatNative(mode: u8) void {
    const active_army: u32 = mem.readU16(types.addr.active_cursor_state);
    const active_ent = mem.entitySlotAddr(mem.entityTableBase(), active_army);
    const enemy_mask = mem.readU8(active_ent +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")));
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const pwr: u32 = mem.readU8(active_ent +% @as(u32, @offsetOf(types.UnitEntity, "active_flag")));
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    const co_id = mem.readU8(active_ent +% @as(u32, @offsetOf(types.UnitEntity, "co_id")));
    const co_off = types.CoPower.coOffset(co_id, co_enabled);
    const global_atk: i32 = @intCast(mem.readU8(types.addr.co_data_table +% co_off +% (pwr << 7) +% types.CoPower.global_attack_off));

    for (0..4) |slot| {
        const is_enemy: u32 = (@as(u32, enemy_mask) >> @intCast(slot)) & 1;
        if ((mode == 1 and is_enemy == 1) or (mode == 0 and is_enemy == 0)) continue;

        const base_idx: usize = slot << 6;
        for (base_idx..base_idx + 64) |uidx| {
            const u_ptr = unit_list +% @as(u32, @intCast(uidx)) *% @as(u32, types.unit_record_stride);
            const u_type = mem.readU8(u_ptr);
            if (u_type == 0) continue;

            const u_stats = types.UnitStats.entryAddr(u_type);
            const move_dom = mem.readU8(u_stats +% types.UnitStats.move_domain_off);
            const bucket: u32 = switch (move_dom) {
                1 => 0,
                2 => 1,
                4 => 2,
                16 => 3,
                32 => 4,
                else => continue,
            };
            const min_range = mem.readU8(u_stats +% types.UnitStats.min_range_off);
            const hp: i32 = @intCast(mem.readU8(u_ptr +% 4) & 0x7F);
            const sx: u32 = mem.readU8(u_ptr +% 2) >> 2;
            const sy: u32 = mem.readU8(u_ptr +% 3) >> 2;
            const field_off: u32 = (is_enemy *% 5 +% bucket) << 2;

            for (1..25) |target_idx| {
                const target_type: u32 = @intCast(target_idx);
                const base_dmg = mem.readU8(types.addr.primary_damage_table +% ((target_type -% 1) *% 24 +% @as(u32, u_type) -% 1));
                if (base_dmg == 0) continue;

                const unit_mod_ptr = mem.readU32(types.addr.co_data_table +% 0x40 +% co_off +% (pwr << 7) +% (target_type << 2));
                const unit_atk: i32 = @intCast(mem.readU8(unit_mod_ptr +% types.CoPower.mod_attack_pct_off));
                const d1 = math.divSigned32(unit_atk *% @as(i32, base_dmg), 100);
                const d2 = math.divSigned32(global_atk *% d1, 100);
                const val: u32 = @bitCast(hp *% d2);

                const center_delta = if (min_range == 1) val else (val >> 2);
                const adj_delta = if (min_range == 1) (val >> 1) else val;
                addAiSectorThreatCell(sx, sy, field_off, center_delta);
                if (sy > 0) addAiSectorThreatCell(sx, sy - 1, field_off, adj_delta);
                if (sy <= 8) addAiSectorThreatCell(sx, sy + 1, field_off, adj_delta);
                if (sx > 0) addAiSectorThreatCell(sx - 1, sy, field_off, adj_delta);
                if (sx <= 10) addAiSectorThreatCell(sx + 1, sy, field_off, adj_delta);
            }
        }
    }
}

/// Accumulate AI battle sector unit threat for mode `u8(r0)` (`0x080691FC`).
pub fn accumulateAiSectorUnitThreat() callconv(.c) void {
    if (!abi.enter(0x080691FC)) return;
    if (comptime hal.config.is_native) {
        accumulateAiSectorUnitThreatNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(24);
    accumulateAiSectorUnitThreatNative(@truncate(rt.r[0]));
    abi.retLr();
}

/// Count capturable properties per `4x4` tile sector across the `10x12` AI sector grid and score ownership dominance (`0x0806959C`).
pub fn scoreAiBattleSectorPropertiesNative() void {
    const ws = mem.cameraStateAddr();
    const active_unit_base = mem.readU16(types.addr.active_army_unit_base);

    for (0..10) |sy_idx| {
        const sy: u32 = @intCast(sy_idx);
        for (0..12) |sx_idx| {
            const sx: u32 = @intCast(sx_idx);
            const sector_addr = types.addr.ai_battle_sector_grid +% sy *% 0x210 +% sx *% 0x2C;
            var allied_cnt: i32 = 0;
            var enemy_cnt: i32 = 0;

            const ty_start = sy << 2;
            const tx_start = sx << 2;
            for (ty_start..ty_start + 4) |ty| {
                const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(ty)));
                for (tx_start..tx_start + 4) |tx| {
                    const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, row_off +% @as(u32, @intCast(tx))));
                    if (mem.readU8(types.addr.ai_capture_terrain_table +% @as(u32, tile_byte & 0x1F)) == 0) continue;

                    mem.writeU16(sector_addr +% 0x2A, mem.readU16(sector_addr +% 0x2A) +% 1);
                    if (unit.records.isUnitAlliedWithTileOwnerNative(active_unit_base, tile_byte)) {
                        allied_cnt +%= 1;
                    } else if ((tile_byte & 0xE0) != 0) {
                        enemy_cnt +%= 1;
                    }
                }
            }

            const total: i32 = mem.readI16(sector_addr +% 0x2A);
            if (total != 0 and (allied_cnt +% enemy_cnt) != 0) {
                if (allied_cnt > enemy_cnt) {
                    const pct = math.divSigned32(allied_cnt *% 100, total);
                    mem.writeU16(sector_addr +% 0x28, @truncate(@as(u32, @bitCast(math.divSigned32(pct, 6) -% 1))));
                } else {
                    const pct = math.divSigned32(enemy_cnt *% 100, total);
                    mem.writeU16(sector_addr +% 0x28, @as(u16, @truncate(@as(u32, @bitCast(math.divSigned32(pct, 6) -% 1)))) | 0x8000);
                }
            }
        }
    }
}

/// Score AI battle sector properties (`0x0806959C`).
pub fn scoreAiBattleSectorProperties() callconv(.c) void {
    if (!abi.enter(0x0806959C)) return;
    if (comptime hal.config.is_native) {
        scoreAiBattleSectorPropertiesNative();
        abi.retLr();
        return;
    }
    abi.fetches(24);
    scoreAiBattleSectorPropertiesNative();
    abi.retLr();
}

/// Rebuild the AI battle sector grid by scoring properties then accumulating unit threat for `mode` (`0x08069730`).
pub fn rebuildAiBattleSectorGridNative(mode: u8) void {
    scoreAiBattleSectorPropertiesNative();
    accumulateAiSectorUnitThreatNative(mode);
}

/// Rebuild AI battle sector grid for mode `u8(r0)` (`0x08069730`).
pub fn rebuildAiBattleSectorGrid() callconv(.c) void {
    if (!abi.enter(0x08069730)) return;
    if (comptime hal.config.is_native) {
        rebuildAiBattleSectorGridNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(10);
    rebuildAiBattleSectorGridNative(@truncate(rt.r[0]));
    abi.retLr();
}

/// Populate the active unit's attackable tile grid; returns `1` for indirect attack rings and `0` for direct units (`0x0805F71C`).
pub fn buildActiveUnitAttackableGridNative() u8 {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const u_type = mem.readU8(active_unit);
    const stats = types.UnitStats.entryAddr(u_type);
    if (mem.readU8(stats +% types.UnitStats.max_range_off) == 1) {
        if ((mem.readU8(stats +% types.UnitStats.min_range_off) | mem.readU8(stats +% types.UnitStats.has_secondary_weapon_off)) == 0) {
            return 0;
        }
        pathfinding.computeUnitReachableTilesNative(active_unit);
        pathfinding.expandReachableFrontierNative(0x79);
        return 0;
    }
    map.terrain.fillReachabilityGridNative(0xFF);
    pathfinding.markUnitAttackRangeRingNative(mem.readU8(active_unit +% 2), mem.readU8(active_unit +% 3), active_unit);
    return 1;
}

/// Build active unit attackable grid (`0x0805F71C`).
pub fn buildActiveUnitAttackableGrid() callconv(.c) void {
    if (!abi.enter(0x0805F71C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = buildActiveUnitAttackableGridNative();
        abi.retLr();
        return;
    }
    abi.fetches(14);
    abi.setRegNz(&rt.r[0], buildActiveUnitAttackableGridNative());
    abi.retLr();
}

pub fn aiLongjmp(jmp_buf: u32, val: u32) void {
    var addr = jmp_buf;
    inline for (4..15, 0..) |reg, idx| {
        rt.r[reg] = if (idx == 0) rt.bus_read32(addr) else rt.bus_read32s(addr);
        addr +%= 4;
    }
    rt.r[0] = if (val == 0) 1 else val;
    rt.updateNz(rt.r[0]);
    rt.updateNz(rt.r[14] & 1);
    if (rt.CPU_Z) {
        rt.r[15] = rt.r[14];
    }
    abi.retLr();
}

/// Commit an AI unit action at `(dest_x, dest_y)`, reconstructing path, updating `ai_scratch_50f0`, and diving/surfacing submarines on wait (`0x080644D8`).
pub fn commitAiUnitActionNative(dest_x: u16, dest_y: u16, action_id: u8, param_a: u8, param_b: u8) void {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    var action: u8 = action_id;
    if (mem.readU8(active_unit) == 0x18 and action == 2) {
        const ws = mem.cameraStateAddr();
        map.terrain.fillReachabilityGridNative(0xFF);
        pathfinding.fillReachabilityDiamondNative(dest_x, dest_y, 6, 0);
        const map_w: usize = @intCast(mem.readU16(ws));
        const map_h: usize = @intCast(mem.readU16(ws +% 2));
        const sel_idx: i16 = @intCast(mem.readU8(types.addr.selected_unit_idx));
        var enemy_near: u32 = 0;
        for (0..map_h) |y| {
            const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2));
            const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)));
            for (0..map_w) |x| {
                if (mem.readI8(reach_row +% @as(u32, @intCast(x))) < 0) continue;
                const u_id = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, row_off +% @as(u32, @intCast(x))));
                if (u_id != 0 and !unit.records.areUnitsSameTeamNative(sel_idx, @intCast(u_id))) {
                    enemy_near +%= 1;
                }
            }
        }
        const sub_flag = (mem.readU8(active_unit +% 1) & 0x20) != 0;
        if (sub_flag) {
            action = 0x0B;
        } else if (enemy_near != 0) {
            action = 0x0A;
        }
    }

    pathfinding.computeUnitReachableTilesNative(active_unit);
    const dx_i32: i32 = @as(i16, @bitCast(dest_x));
    const dy_i32: i32 = @as(i16, @bitCast(dest_y));
    pathfinding.reconstructShortestPathNative(dx_i32, dy_i32, types.addr.path_step_buf);
    pathfinding.packPathDirectionsToNibblesNative(types.addr.path_step_buf, types.addr.ai_scratch_50f0 +% 0x0C);

    if (mem.readU8(active_unit +% 2) == @as(u8, @truncate(dest_x)) and mem.readU8(active_unit +% 3) == @as(u8, @truncate(dest_y)) and action == 2) {
        return;
    }

    const scratch = types.addr.ai_scratch_50f0;
    mem.writeU8(scratch +% 0, action);
    mem.writeU8(scratch +% 1, mem.readU8(types.addr.selected_unit_idx));
    mem.writeU8(scratch +% 2, @truncate(dest_x));
    mem.writeU8(scratch +% 3, @truncate(dest_y));
    mem.writeU8(scratch +% 4, @truncate(mem.readU16(types.addr.unit_move_origin)));
    mem.writeU8(scratch +% 5, @truncate(mem.readU16(types.addr.unit_move_origin +% 2)));
    mem.writeU8(scratch +% 6, param_a);
    mem.writeU8(scratch +% 7, param_b);
    mem.writeU32(scratch +% 8, mem.readU32(types.addr.rng_seed));
    mem.writeU8(scratch +% 0x12, (mem.readU8(active_unit +% 6) & 0x7F) -% mem.readU8(types.addr.move_fuel_cost));
    mem.writeU8(scratch +% 0x13, 1);

    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        if (dispatch.recompLookupFn(0x0806447D)) |f| {
            _ = abi.call(f, 0x08064687);
        }
    }
}

/// Commit AI unit action from GBA ABI registers `r0..r3` + stack `param_b` and `longjmp` (`0x080644D8`).
pub fn commitAiUnitAction() callconv(.c) void {
    if (!abi.enter(0x080644D8)) return;
    const param_b: u8 = mem.readU8(rt.r[13]);
    if (comptime hal.config.is_native) {
        commitAiUnitActionNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]), @truncate(rt.r[3]), param_b);
        aiLongjmp(types.addr.ai_jmp_buf, 1);
        return;
    }
    abi.fetches(24);
    commitAiUnitActionNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]), @truncate(rt.r[3]), param_b);
    aiLongjmp(types.addr.ai_jmp_buf, 1);
}

/// Pick best-cover reachable stop tile if active unit cannot stop on its current tile, commit Wait, then unwind (`0x08066248`).
pub fn pickBestCoverStopTileAndWaitNative() void {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    if (canActiveUnitStopOnTileNative(@intCast(mem.readU8(active_unit +% 2)), @intCast(mem.readU8(active_unit +% 3))) != 0) return;

    pathfinding.computeUnitReachableTilesNative(active_unit);
    const ws = mem.cameraStateAddr();
    const map_w: usize = @intCast(mem.readU16(ws));
    const map_h: usize = @intCast(mem.readU16(ws +% 2));
    const move_dom = mem.readU8(types.UnitStats.entryAddr(mem.readU8(active_unit)) +% types.UnitStats.move_domain_off);

    var best_x: i32 = -1;
    var best_y: i32 = 0;
    var best_score: i32 = 0;
    for (0..map_h) |y| {
        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2));
        const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)));
        for (0..map_w) |x| {
            const cost: i32 = mem.readI8(reach_row +% @as(u32, @intCast(x)));
            if (cost < 0) continue;
            const score: i32 = if (move_dom == 0x10)
                (20 - cost)
            else blk: {
                const tid = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, row_off +% @as(u32, @intCast(x)))) & 0x1F;
                const def: i32 = mem.readI8(types.addr.ai_terrain_defense_bonus_table +% @as(u32, tid));
                break :blk def - (cost - 20);
            };
            if (score <= best_score) continue;
            if (canActiveUnitStopOnTileNative(@intCast(x), @intCast(y)) == 0) continue;
            best_x = @intCast(x);
            best_y = @intCast(y);
            best_score = score;
        }
    }
    if (best_x != -1) {
        commitAiUnitActionNative(@intCast(best_x), @intCast(best_y), 2, 0, 0);
    }
}

/// Pick best-cover stop tile and Wait, always exiting via `longjmp` (`0x08066248`).
pub fn pickBestCoverStopTileAndWait() callconv(.c) void {
    if (!abi.enter(0x08066248)) return;
    if (comptime hal.config.is_native) {
        pickBestCoverStopTileAndWaitNative();
        aiLongjmp(types.addr.ai_jmp_buf, 1);
        return;
    }
    abi.fetches(20);
    pickBestCoverStopTileAndWaitNative();
    aiLongjmp(types.addr.ai_jmp_buf, 1);
}

/// If active unit stands in enemy threat range, retreat to the closest safe stop tile (or highest-cover tile if allowed), returning `true` if committed (`0x0806636C`).
pub fn retreatFromDangerOrPickCoverNative() bool {
    rebuildAiEnemyDangerMapNative();
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const u_type = mem.readU8(active_unit);
    const u_stats = types.UnitStats.entryAddr(u_type);
    const threat_mask = mem.readU8(u_stats +% types.UnitStats.threat_mask_off);
    const ws = mem.cameraStateAddr();
    const ux = mem.readU8(active_unit +% 2);
    const uy = mem.readU8(active_unit +% 3);
    const cur_cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, uy))) +% ux;
    if ((threat_mask & mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, cur_cell))) == 0) {
        return false;
    }

    pathfinding.computeUnitReachableTilesNative(active_unit);
    const map_w: usize = @intCast(mem.readU16(ws));
    const map_h: usize = @intCast(mem.readU16(ws +% 2));

    var best_cost: i32 = 0x7FFF;
    var best_x: i32 = -1;
    var best_y: i32 = 0;
    for (0..map_h) |y| {
        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2));
        const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)));
        for (0..map_w) |x| {
            const cost: i32 = mem.readI8(reach_row +% @as(u32, @intCast(x)));
            if (cost < 0) continue;
            if ((threat_mask & mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, row_off +% @as(u32, @intCast(x))))) != 0) continue;
            if (cost > best_cost) continue;
            if (canActiveUnitStopOnTileNative(@intCast(x), @intCast(y)) == 0) continue;
            best_cost = cost;
            best_x = @intCast(x);
            best_y = @intCast(y);
        }
    }
    if (best_x != -1) {
        commitAiUnitActionNative(@intCast(best_x), @intCast(best_y), 2, 0, 0);
        return true;
    }

    if ((mem.readU8(types.addr.ai_flags_5008) & 2) != 0) return false;
    const move_dom = mem.readU8(u_stats +% types.UnitStats.move_domain_off);
    var best_cover: i32 = 0;
    best_x = -1;
    best_y = 0;
    for (0..map_h) |y| {
        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2));
        const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)));
        for (0..map_w) |x| {
            const cost: i32 = mem.readI8(reach_row +% @as(u32, @intCast(x)));
            if (cost < 0) continue;
            const cover: i32 = if (move_dom == 0x10)
                0
            else blk: {
                const tid = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, row_off +% @as(u32, @intCast(x)))) & 0x1F;
                break :blk mem.readI8(types.addr.ai_terrain_defense_bonus_table +% @as(u32, tid));
            };
            if (cover < best_cover) continue;
            if (canActiveUnitStopOnTileNative(@intCast(x), @intCast(y)) == 0) continue;
            best_cover = cover;
            best_x = @intCast(x);
            best_y = @intCast(y);
        }
    }
    if (best_x != -1) {
        commitAiUnitActionNative(@intCast(best_x), @intCast(best_y), 2, 0, 0);
        return true;
    }
    return false;
}

/// Retreat from danger or pick cover tile, `longjmp`ing on committed action (`0x0806636C`).
pub fn retreatFromDangerOrPickCover() callconv(.c) void {
    if (!abi.enter(0x0806636C)) return;
    if (comptime hal.config.is_native) {
        if (retreatFromDangerOrPickCoverNative()) {
            aiLongjmp(types.addr.ai_jmp_buf, 1);
            return;
        }
        abi.retLr();
        return;
    }
    abi.fetches(24);
    if (retreatFromDangerOrPickCoverNative()) {
        aiLongjmp(types.addr.ai_jmp_buf, 1);
        return;
    }
    abi.retLr();
}

test "ai native-signature helpers preserve exact Zig types" {
    try std.testing.expect(@TypeOf(popLowestScoreAiNodeNative) == fn () u32);
    try std.testing.expect(@TypeOf(countActiveArmyUnitsByClassNative) == fn (u32) u32);
    try std.testing.expect(@TypeOf(countActiveArmyUnitsByMoveMaskNative) == fn (u32) u32);
    try std.testing.expect(@TypeOf(countActiveArmyUnitsByTypeNative) == fn (u32) u32);
    try std.testing.expect(@TypeOf(countEnemyUnitsByTypeNative) == fn (u32) u32);
    try std.testing.expect(@TypeOf(popNextAvailableAiTargetGroupNative) == fn (i32, u32) u32);
    try std.testing.expect(@TypeOf(fillAiMapByteGridNative) == fn (u32, u8) void);
    try std.testing.expect(@TypeOf(getUnitEffectiveMoveRangeNative) == fn (u32) u8);
    try std.testing.expect(@TypeOf(countReachableAlliedRole2LowTypeNative) == fn () u32);
    try std.testing.expect(@TypeOf(countReachableAlliedRole2ArmedNative) == fn () u32);
    try std.testing.expect(@TypeOf(countReachableEnemyRole2Native) == fn () u32);
    try std.testing.expect(@TypeOf(countReachableAlliedInfantryNative) == fn () u32);
    try std.testing.expect(@TypeOf(countReachableEnemyInfantryNative) == fn () u32);
    try std.testing.expect(@TypeOf(scoreReachableCapturablePropertiesNative) == fn () u32);
    try std.testing.expect(@TypeOf(countReachableActiveRole2Flag1Native) == fn () u32);
    try std.testing.expect(@TypeOf(initAiAttackRangeCapNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(popLowestScoreTileIntoOutNative) == fn (u32, u32) i16);
    try std.testing.expect(@TypeOf(restoreAiTurnScratchAndResetActedNative) == fn () void);
    try std.testing.expect(@TypeOf(addAiDayAggressionBonusNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(countAiBuildQueueByTypeNative) == fn (u32) u32);
    try std.testing.expect(@TypeOf(computeAiUnitCompositionRatiosNative) == fn () void);
    try std.testing.expect(@TypeOf(rollAiProductionTierNative) == fn (u8) u8);
    try std.testing.expect(@TypeOf(selectBestAiAttackCandidateNative) == fn () u32);
    try std.testing.expect(@TypeOf(scoreAdjacentAttackTileNative) == fn (i32, i32, u32, u32, u32) void);
    try std.testing.expect(@TypeOf(findBestAdjacentAttackTileNative) == fn (u16, u32) i32);
    try std.testing.expect(@TypeOf(evaluateAiCombatTradeNative) == fn (u32) i32);
    try std.testing.expect(@TypeOf(collectAiAttackCandidatesNative) == fn (u32) i32);
    try std.testing.expect(@TypeOf(tryPickAdjacentPassableTileNative) == fn (i32, i32, u32) void);
    try std.testing.expect(@TypeOf(findAdjacentPassableTileNative) == fn (i32, i32, u32) i32);
    try std.testing.expect(@TypeOf(checkArmyHqDistanceNative) == fn (u8, u32, u32) void);
    try std.testing.expect(@TypeOf(findNearestEnemyHqTileNative) == fn (u32) i32);
    try std.testing.expect(@TypeOf(collectReachableCapturablePropertiesNative) == fn (u32) i32);
    try std.testing.expect(@TypeOf(expandReachabilityByActiveUnitRangeNative) == fn () void);
    try std.testing.expect(@TypeOf(assignAiZoneTargetFromNodeListNative) == fn (i32, i32, u8, u32, u32) void);
    try std.testing.expect(@TypeOf(getAiFundsTierNative) == fn (u16) u8);
    try std.testing.expect(@TypeOf(collectReachableFriendlyRepairOrSupplyTilesNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(collectReachableActiveArmyInfantryTilesNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(collectReachableActiveArmyLanderTilesNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(findBestResupplyTargetUnitNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(isTileNearEnemyHqNative) == fn (u16, u16) u8);
    try std.testing.expect(@TypeOf(canActiveUnitStopOnTileNative) == fn (i16, i16) u8);
    try std.testing.expect(@TypeOf(updateAiActiveUnitRoleNative) == fn () void);
    try std.testing.expect(@TypeOf(tryPickAdjacentShoreOrPortTileNative) == fn (i32, i32, u32) void);
    try std.testing.expect(@TypeOf(findAdjacentShoreOrPortTileNative) == fn (i32, i32, u32) u8);
    try std.testing.expect(@TypeOf(collectReachableCargoPickupUnitsNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(collectActiveArmyAvailableLandersNative) == fn (u32) i32);
    try std.testing.expect(@TypeOf(tryPickAdjacentOpenNonPropertyTileNative) == fn (i32, i32, u32) void);
    try std.testing.expect(@TypeOf(findAdjacentOpenNonPropertyTileNative) == fn (u32) u8);
    try std.testing.expect(@TypeOf(getAiTransportMoveDomainCategoryNative) == fn () u8);
    try std.testing.expect(@TypeOf(evaluateAiTCopterNeedNative) == fn () void);
    try std.testing.expect(@TypeOf(evaluateAiApcNeedNative) == fn () void);
    try std.testing.expect(@TypeOf(evaluateAiLanderNeedNative) == fn () void);
    try std.testing.expect(@TypeOf(evaluateAiTransportProductionNeedsNative) == fn () void);
    try std.testing.expect(@TypeOf(evaluateAiSubmarineNeedNative) == fn () void);
    try std.testing.expect(@TypeOf(buildAiProductionFacilityQueueNative) == fn () i32);
    try std.testing.expect(@TypeOf(filterAiProductionRatiosByAffordabilityNative) == fn () void);
    try std.testing.expect(@TypeOf(selectLowestRatioAiBuildUnitTypeNative) == fn () u8);
    try std.testing.expect(@TypeOf(chooseAiCompositionBuildUnitNative) == fn () void);
    try std.testing.expect(@TypeOf(collectReachableFriendlyRepairFacilitiesNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(collectReachableSupplyUnitsNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(collectReachableFriendlyRepairOrCarrierTilesNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(findUnalliedTerrain8InStrategicRouteNative) == fn (u32, u32, u32) u8);
    try std.testing.expect(@TypeOf(findNextUnalliedStrategicRouteTargetNative) == fn (u32, u32, u32, u32) u8);
    try std.testing.expect(@TypeOf(readStrategicRouteWaypointNative) == fn (u32, u32, u32, u32) u8);
    try std.testing.expect(@TypeOf(findReachableLanderUnloadTileNative) == fn (u32) u8);
    try std.testing.expect(@TypeOf(collectReachableDropoffLayerTilesNative) == fn () void);
    try std.testing.expect(@TypeOf(findCargoUnloadTileAtNative) == fn (i32, i32, u32) u8);
    try std.testing.expect(@TypeOf(tryPickPassableTileForUnitTypeNative) == fn (i32, i32, u8, u32) void);
    try std.testing.expect(@TypeOf(hasAdjacentInfantryPassableTileNative) == fn (i32, i32) u8);
    try std.testing.expect(@TypeOf(isTilePassableForInfantryNative) == fn (i32, i32) u8);
    try std.testing.expect(@TypeOf(tryPickSecondCargoUnloadTileNative) == fn (i32, i32, u8, u32, u32) u8);
    try std.testing.expect(@TypeOf(findReachableEmptyTransportCopterTileNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(isAiTurnModeActiveNative) == fn () u8);
    try std.testing.expect(@TypeOf(findBestMeteorTargetByValueNative) == fn (u16) u32);
    try std.testing.expect(@TypeOf(findBestMeteorTargetByHpNative) == fn (u16) u32);
    try std.testing.expect(@TypeOf(findBestMeteorTargetByWeightedValueNative) == fn (u16) u32);
    try std.testing.expect(@TypeOf(sortAiUnitActionQueueByMoveRangeNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(queueAiPhaseInfantryCaptureNative) == fn () void);
    try std.testing.expect(@TypeOf(queueAiPhaseArtilleryHoldNative) == fn () void);
    try std.testing.expect(@TypeOf(queueAiPhaseTransportLoadNative) == fn () void);
    try std.testing.expect(@TypeOf(queueAiPhaseAirFightersBombersNative) == fn () void);
    try std.testing.expect(@TypeOf(queueAiPhaseNavalCombatNative) == fn () void);
    try std.testing.expect(@TypeOf(queueAiPhaseDirectCombatANative) == fn () void);
    try std.testing.expect(@TypeOf(queueAiPhaseInfantryAdvanceNative) == fn () void);
    try std.testing.expect(@TypeOf(queueAiPhaseDirectCombatBNative) == fn () void);
    try std.testing.expect(@TypeOf(queueAiPhaseDirectCombatCNative) == fn () void);
    try std.testing.expect(@TypeOf(queueAiPhaseTransportUnloadNative) == fn () void);
    try std.testing.expect(@TypeOf(queueAiPhaseLandersNative) == fn () void);
    try std.testing.expect(@TypeOf(queueAiPhaseApcSupplyNative) == fn () void);
    try std.testing.expect(@TypeOf(collectReachableHighDamageTargetsNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(clearAiUnitAssignedFlagsNative) == fn () void);
    try std.testing.expect(@TypeOf(pickTileIfUnalliedTerrain8InRouteNative) == fn (u32, u32, u32) void);
    try std.testing.expect(@TypeOf(consumeAiCoPowerDelayFlagNative) == fn () u8);
    try std.testing.expect(@TypeOf(shouldAiUseHealCoPowerNative) == fn () u8);
    try std.testing.expect(@TypeOf(shouldAiUseWeatherCoPowerNative) == fn () u8);
    try std.testing.expect(@TypeOf(selectRandomMeteorTargetUnitNative) == fn (u16) u8);
    try std.testing.expect(@TypeOf(findReachableTransportToLoadActiveUnitNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(finishAiUnitActionSubstateNative) == fn () void);
    try std.testing.expect(@TypeOf(findClosestReachableTileToTargetNative) == fn (u32, u32) void);
    try std.testing.expect(@TypeOf(buildLanderDropoffDistanceLayerNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(pickTileIfFewerAlliedRole2ThanInfantryNative) == fn (u32, u32, u32) void);
    try std.testing.expect(@TypeOf(pickTileIfRole2BelowCaptureScorePlus5Native) == fn (u32, u32, u32) void);
    try std.testing.expect(@TypeOf(pickTileIfInfantryBelowCaptureScorePlus2Native) == fn (u32, u32, u32) void);
    try std.testing.expect(@TypeOf(pickTileIfAlliedRole2LowBelowEnemyPlus5Native) == fn (u32, u32, u32) void);
    try std.testing.expect(@TypeOf(evaluateCargoUnloadTileStrategyNative) == fn (u32, u32, u32) void);
    try std.testing.expect(@TypeOf(tryEvaluateSecondCargoUnloadAtTileNative) == fn (i32, i32, u32) u8);
    try std.testing.expect(@TypeOf(findNearestInfantryPickupTileForTransportNative) == fn (u32, u32) void);
    try std.testing.expect(@TypeOf(scoreAiProductionFacilitiesByObjectiveNative) == fn (u8, u8, u32) u8);
    try std.testing.expect(@TypeOf(countArmyTotalPropertiesNative) == fn (u8) u32);
    try std.testing.expect(@TypeOf(selectBestScoredAiProductionFacilityNative) == fn (u32) u8);
    try std.testing.expect(@TypeOf(pickAiProductionFacilityForSelectedUnitNative) == fn (u32) u8);
    try std.testing.expect(@TypeOf(computeAiEnemyThreatTotalsNative) == fn () void);
    try std.testing.expect(@TypeOf(evaluateAiInfantryNeedNative) == fn (i16) void);
    try std.testing.expect(@TypeOf(evaluateAiCounterUnitProductionNative) == fn () void);
    try std.testing.expect(@TypeOf(isUnitWithinEnemyThreatDistanceNative) == fn (u32, u32) u8);
    try std.testing.expect(@TypeOf(stampArmyEnemyThreatOnDangerLayerNative) == fn (u16, u8) void);
    try std.testing.expect(@TypeOf(rebuildAiEnemyDangerMapNative) == fn () void);
    try std.testing.expect(@TypeOf(buildAiUnalliedPropertyInfluenceLayerNative) == fn () void);
    try std.testing.expect(@TypeOf(clearAiStrategicRouteHeadersNative) == fn () void);
    try std.testing.expect(@TypeOf(collectAiZoneNodesByHqDistanceNative) == fn () void);
    try std.testing.expect(@TypeOf(popClosestUnvisitedAiZoneNodeNative) == fn (u32, u32) u8);
    try std.testing.expect(@TypeOf(buildAiStrategicRoutesForDomainNative) == fn (u32, u32) void);
    try std.testing.expect(@TypeOf(copyAiProfileBytesNative) == fn (u32, u32) void);
    try std.testing.expect(@TypeOf(blendAiProfileWithCoOverlayNative) == fn (u32, u8, u8, u16) void);
    try std.testing.expect(@TypeOf(loadActiveArmyAiProfileNative) == fn (u16) void);
    try std.testing.expect(@TypeOf(clearAiZoneTableDynamicFieldsNative) == fn () void);
    try std.testing.expect(@TypeOf(countEnemyArmiesTotalPropertiesNative) == fn () void);
    try std.testing.expect(@TypeOf(evaluateAiUnitSupplyOrRepairRoleNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(clearAiUnitResupplyRoleIfFueledNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(clearAiUnitRepairRoleIfHealthyNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(updateActiveArmyAiUnitRolesNative) == fn () void);
    try std.testing.expect(@TypeOf(computeAiMapTerrainDomainFlagsNative) == fn () void);
    try std.testing.expect(@TypeOf(prepareAiTurnPropertyInfluenceAndFlagsNative) == fn () void);
    try std.testing.expect(@TypeOf(clearAiBattleSectorGridNative) == fn () void);
    try std.testing.expect(@TypeOf(buildAiStrategicRoutesForActiveArmyNative) == fn () void);
    try std.testing.expect(@TypeOf(rebuildAllArmiesAiStrategicRoutesNative) == fn () void);
    try std.testing.expect(@TypeOf(initAiTurnStateNative) == fn () void);
    try std.testing.expect(@TypeOf(accumulateAiSectorUnitThreatNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(scoreAiBattleSectorPropertiesNative) == fn () void);
    try std.testing.expect(@TypeOf(rebuildAiBattleSectorGridNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(buildActiveUnitAttackableGridNative) == fn () u8);
    try std.testing.expect(@TypeOf(commitAiUnitActionNative) == fn (u16, u16, u8, u8, u8) void);
    try std.testing.expect(@TypeOf(pickBestCoverStopTileAndWaitNative) == fn () void);
    try std.testing.expect(@TypeOf(retreatFromDangerOrPickCoverNative) == fn () bool);
}
