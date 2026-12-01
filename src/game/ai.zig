//! Lifted Tactical AI core subsystems: force/reachability counters, target queues,
//! threat/aggression helpers, and production composition/tier selection.

const std = @import("std");
const rt = @import("runtime");
const abi = @import("abi.zig");
const hal = @import("hal.zig");
const math = @import("math.zig");
const mem = @import("mem.zig");
const types = @import("types.zig");
const unit = @import("unit.zig");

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
            if (unit.isUnitAlliedWithTileOwnerNative(sel_idx, tile_byte)) continue;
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
                        if (!abi.call(unit.isUnitAlliedWithTileOwner, 0x0805F633)) return;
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

/// Scan `list_ptr` (`{ x: u8, y: u8, score: i16 }` terminated by `score == -1`) and pop min-score entry (`<= 0x7FFF`)
/// into `out_ptr` (`{ x: u16, y: u16 }` or `0x270F` if empty), returning min score (`0x08060A34`).
pub fn popLowestScoreTileIntoOutNative(list_ptr: u32, out_ptr: u32) i16 {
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
    if (best_score == 0x7FFF) {
        mem.writeU16(out_ptr, 0x270F);
        return 0x7FFF;
    }
    mem.writeU16(best_ptr +% 2, 0x7FFF);
    mem.writeU16(out_ptr, mem.readU8(best_ptr));
    mem.writeU16(out_ptr +% 2, mem.readU8(best_ptr +% 1));
    return best_score;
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
    unit.resetActiveArmyUnitActedFlagsNative();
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
    if (!abi.call(unit.resetActiveArmyUnitActedFlags, 0x08066B55)) return;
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
    if (!abi.call(math.func_08010A84, 0x08067BDD)) return;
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
}
