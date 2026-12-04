const std = @import("std");
const rt = @import("runtime");
const game = @import("game");
const oracle = @import("../oracle_test.zig");

const types = game.types;
const co = game.co;
const map = game.map;
const pathfinding = game.pathfinding;
const unit = game.unit;
const battle = game.battle;
const math = game.math;
const turn = game.turn;
const state = game.state;
const ui = game.ui;
const ai = game.ai;

test "oracle 8E: CO terrain defense stars (all COs, powers, air/ground, cap)" {
    oracle.resetWram();
    const co_ids = [_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 };
    const unit_types = [_]u8{ 0, 2, 7, 16, 17 }; // Infantry, Recon, MdTank, Fighter(air), Bomber(air)
    const terrains = [_]i8{ 0, 1, 2, 3, 4, 5, 10, 14, 19 };

    for ([_]u8{ 0, 1 }) |co_enabled| {
        for (co_ids) |co_id| {
            for ([_]u8{ 0, 1 }) |active_flag| {
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_enabled);
                _ = oracle.seedEntity(1, co_id, active_flag, 0);
                for (unit_types) |utype| {
                    for (terrains) |tid| {
                        const native_res = co.getTerrainDefenseStarsNative(1, tid, utype);
                        const raw = oracle.runInterp(0x08022A58, .{
                            1,
                            @bitCast(@as(i32, tid)),
                            utype,
                            0,
                        });
                        const interp_res: i8 = @bitCast(@as(u8, @truncate(raw)));
                        try std.testing.expectEqual(interp_res, native_res);
                    }
                }
            }
        }
    }
}

test "oracle 8E: direct and indirect fire eligibility with CO range bonuses & ammo" {
    oracle.resetWram();
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    // Army 1 units start around slot 0..49 -> offset 2*12=24 gives army slot 1.
    // Army 2 units start at slot 64 -> offset 65*12=780 gives army slot 2.
    const unit_a = unit_list +% 24;
    const unit_b = unit_list +% 65 * 12;

    // Test Infantry(0 - secondary weapon), Tank(6 - direct), Artillery(10 - indirect), Rockets(11 - indirect), Battleship(14 - indirect)
    const test_types = [_]u8{ 0, 6, 10, 11, 14 };
    // Include CO 0 (Andy) and CO 2 (Grit, range modifier) with Power 0 and 1, co_enabled 0 and 1
    for ([_]u8{ 0, 1 }) |co_enabled| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_enabled);
        for ([_]u8{ 0, 2 }) |co_id| {
            for ([_]u8{ 0, 1 }) |power| {
                _ = oracle.seedEntity(1, co_id, power, 0);
                _ = oracle.seedEntity(2, co_id, power, 0);
                for ([_]u32{ unit_a, unit_b }) |uptr| {
                    for (test_types) |utype| {
                        for ([_]u16{ 0x0064, 0x0064 | (3 << 7) }) |hp_ammo| {
                            rt.bus_write8(uptr, utype);
                            rt.bus_write16(uptr +% 4, hp_ammo);

                            const nat_dir = co.canDirectUnitFireNative(uptr);
                            const int_dir = oracle.runInterp(0x08025714, .{ uptr, 0, 0, 0 }) != 0;
                            try std.testing.expectEqual(int_dir, nat_dir);

                            const nat_ind = co.canIndirectUnitFireNative(uptr);
                            const int_ind = oracle.runInterp(0x080257C8, .{ uptr, 0, 0, 0 }) != 0;
                            try std.testing.expectEqual(int_ind, nat_ind);
                        }
                    }
                }
            }
        }
    }
}

test "oracle 8E: loadCoTerrainMoveCosts across COs, CO power, weather, and unit types" {
    oracle.resetWram();
    const pf_buf = rt.bus_read32(types.addr.pathfinder_state_ptr);
    var nat_costs: [types.terrain_move_cost_count]u8 = undefined;
    var int_costs: [types.terrain_move_cost_count]u8 = undefined;

    for ([_]u8{ 0, 1 }) |co_enabled| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_enabled);
        for ([_]u8{ 0, 4, 5, 6 }) |co_id| {
            for ([_]u8{ 0, 1 }) |power| {
                _ = oracle.seedEntity(2, co_id, power, 0);
                rt.bus_write16(types.addr.active_army_slot_4870, 2);
                for ([_]u8{ 0, 1, 2 }) |weather| {
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, weather);
                    for ([_]u8{ 0, 1, 2, 6, 12, 16 }) |utype| {
                        @memset(&nat_costs, 0xAA);
                        oracle.writeBytes(pf_buf, &nat_costs);
                        pathfinding.loadCoTerrainMoveCostsNative(2, utype);
                        oracle.readBytes(pf_buf, &nat_costs);

                        @memset(&int_costs, 0x55);
                        oracle.writeBytes(pf_buf, &int_costs);
                        _ = oracle.runInterp(0x0801D098, .{ utype, 0, 0, 0 });
                        oracle.readBytes(pf_buf, &int_costs);

                        try std.testing.expectEqualSlices(u8, &int_costs, &nat_costs);
                    }
                }
            }
        }
    }
}

test "oracle 8E: army transport capability & unit loadability" {
    oracle.resetWram();
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);

    // canArmyTransportUnit (0x080254BC)
    for ([_]u8{ 0, 1 }) |enabled| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.transport_enabled_off, enabled);
        for ([_]u8{ 0, 2 }) |flags_1c| {
            _ = oracle.seedEntity(1, 0, 0, flags_1c);
            for ([_]u8{ 0, 4, 5, 13, 18 }) |utype| {
                const nat = unit.records.canArmyTransportUnitNative(utype, 1);
                const interp = oracle.runInterp(0x080254BC, .{ utype, 0, 1, 0 }) != 0;
                try std.testing.expectEqual(interp, nat);
            }
        }
    }

    // canUnitLoadUnit (0x08024594): APC(5 cap=1), Lander(13 cap=2), T-Copter(18 cap=1), Tank(6 non-transport)
    // Unit slots: 2 (army 0), 3 (army 0), 66 (army 1)
    const t_slots = [_]u32{ 2, 66 };
    const t_types = [_]u8{ 5, 13, 18, 6 };
    const c_types = [_]u8{ 0, 1, 6, 16 };
    for (t_slots) |t_idx| {
        const t_ptr = unit_list +% t_idx *% @as(u32, types.unit_record_stride);
        const c_ptr = unit_list +% 3 *% @as(u32, types.unit_record_stride);
        for (t_types) |t_type| {
            rt.bus_write8(t_ptr, t_type);
            for ([_]u8{ 0, 9 }) |cargo_a| {
                for ([_]u8{ 0, 10 }) |cargo_b| {
                    rt.bus_write8(t_ptr +% @offsetOf(types.UnitRecord, "cargo_a"), cargo_a);
                    rt.bus_write8(t_ptr +% @offsetOf(types.UnitRecord, "cargo_b"), cargo_b);
                    for (c_types) |c_type| {
                        rt.bus_write8(c_ptr, c_type);
                        const nat = unit.records.canUnitLoadUnitNative(t_idx, 3);
                        const interp = oracle.runInterp(0x08024594, .{ t_idx, 3, 0, 0 }) != 0;
                        try std.testing.expectEqual(interp, nat);
                    }
                }
            }
        }
    }
}

// ---------------------------------------------------------------------------
// Phase 8F — Map Row Table, Fog Visibility, Supply, Join, Carry & Turn Reset
// ---------------------------------------------------------------------------

test "oracle 8F: buildMapRowOffsetTable and initFogVisibilityLayer" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(10, 8);
    var nat_rows: [16]u8 = undefined;
    var int_rows: [16]u8 = undefined;
    oracle.readBytes(ws +% types.MapWorkspace.row_table_off, &nat_rows);
    @memset(&int_rows, 0xFF);
    oracle.writeBytes(ws +% types.MapWorkspace.row_table_off, &int_rows);
    _ = oracle.runInterp(0x0801F140, .{ 0, 0, 0, 0 });
    oracle.readBytes(ws +% types.MapWorkspace.row_table_off, &int_rows);
    try std.testing.expectEqualSlices(u8, &int_rows, &nat_rows);

    // Seed mixed fog terrains (Plain=1, Forest=4, Reef=0x13) and units (ground=0, air=0x10..0x14, none=0)
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    rt.bus_write8(unit_list +% 1 * 12, 0); // ground Infantry
    rt.bus_write8(unit_list +% 2 * 12, types.unit_type_air_min); // air Fighter
    rt.bus_write8(unit_list +% 3 * 12, types.unit_type_air_max); // air unit upper bound

    for (0..8) |y| {
        const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)));
        for (0..10) |x| {
            const cell: u32 = @as(u32, row) +% @as(u32, @intCast(x));
            const tid: u8 = switch ((x + y) % 4) {
                0 => 1, // plain
                1 => types.terrain_id_forest,
                2 => types.terrain_id_reef,
                else => 2, // mountain/other
            };
            const occ: u8 = switch (x % 4) {
                0 => 0,
                1 => 1,
                2 => 2,
                else => 3,
            };
            rt.bus_write8(ws +% types.MapWorkspace.fog_overlay_layer_off +% cell, tid);
            rt.bus_write8(ws +% types.MapWorkspace.unit_occupancy_layer_off +% cell, occ);
        }
    }

    const dst_buf: u32 = ws +% types.MapWorkspace.fog_visibility_layer_off;
    var nat_fog: [80]u8 = undefined;
    var int_fog: [80]u8 = undefined;

    @memset(&nat_fog, 0xCC);
    oracle.writeBytes(dst_buf, &nat_fog);
    map.terrain.initFogVisibilityLayerNative(dst_buf);
    oracle.readBytes(dst_buf, &nat_fog);

    @memset(&int_fog, 0x33);
    oracle.writeBytes(dst_buf, &int_fog);
    _ = oracle.runInterp(0x0801DF34, .{ dst_buf, 0, 0, 0 });
    oracle.readBytes(dst_buf, &int_fog);

    try std.testing.expectEqualSlices(u8, &int_fog, &nat_fog);
}

test "oracle 8F: canSupplyUnitAtTile, canJoinUnits, canTransportCarryType, countArmyUnits, resetActed" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(8, 8);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);

    // 1. canSupplyUnitAtTile (0x0802588C)
    rt.bus_write16(types.addr.active_army_unit_base, 0x40); // army 1 (indices 0x40..0x7F)
    const active_apc = unit_list +% 0x41 * 12;
    const ally_tank = unit_list +% 0x42 * 12;
    const enemy_tank = unit_list +% 0x02 * 12;
    rt.bus_write32(types.addr.active_unit_ptr, active_apc);

    rt.bus_write8(active_apc, 5);
    rt.bus_write8(enemy_tank, 6);
    rt.bus_write8(ally_tank, 6); // Tank: max_ammo=9, max_fuel=70

    const row2 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 2));
    rt.bus_write8(ws +% types.MapWorkspace.unit_occupancy_layer_off +% row2 +% 1, 0x41); // self APC
    rt.bus_write8(ws +% types.MapWorkspace.unit_occupancy_layer_off +% row2 +% 2, 0x02); // enemy
    rt.bus_write8(ws +% types.MapWorkspace.unit_occupancy_layer_off +% row2 +% 3, 0x42); // allied tank

    const supply_coords = [_][2]i16{
        .{ -1, 2 }, .{ 8, 2 }, .{ 2, -1 }, .{ 2, 8 }, // OOB
        .{ 0, 0 }, // empty
        .{ 1, 2 }, // self
        .{ 2, 2 }, // enemy
        .{ 3, 2 }, // allied tank
    };
    const stats_tank = types.UnitStats.entryAddr(6);
    const full_ammo = rt.bus_read8(stats_tank +% types.UnitStats.max_ammo_off);
    const full_fuel = rt.bus_read8(stats_tank +% types.UnitStats.max_fuel_off);
    for ([_]struct { ammo: u8, fuel: u8 }{
        .{ .ammo = full_ammo, .fuel = full_fuel },
        .{ .ammo = 0, .fuel = full_fuel },
        .{ .ammo = full_ammo, .fuel = 10 },
    }) |st| {
        rt.bus_write16(ally_tank +% 4, (@as(u16, st.ammo) << 7) | 0x64);
        rt.bus_write8(ally_tank +% 6, st.fuel);
        for (supply_coords) |pt| {
            const nat = unit.records.canSupplyUnitAtTileNative(pt[0], pt[1]);
            const interp = oracle.runInterp(0x0802588C, .{
                @bitCast(@as(i32, pt[0])),
                @bitCast(@as(i32, pt[1])),
                0,
                0,
            }) != 0;
            try std.testing.expectEqual(interp, nat);
        }
    }

    // 2. canJoinUnits (0x08024664)
    const join_a = unit_list +% 0x43 * 12;
    const join_b = unit_list +% 0x44 * 12;
    const join_enemy = unit_list +% 0x05 * 12;
    rt.bus_write8(join_a, 0);
    rt.bus_write8(join_b, 0);
    rt.bus_write8(join_enemy, 0);
    for ([_]u8{ 0, 1, 50, 90, 91, 100 }) |hp_b| {
        rt.bus_write8(join_b +% 4, hp_b);
        for ([_]u32{ join_b, join_enemy }) |other| {
            const nat = unit.records.canJoinUnitsNative(join_a, other);
            const interp = oracle.runInterp(0x08024664, .{ join_a, other, 0, 0 }) != 0;
            try std.testing.expectEqual(interp, nat);
        }
    }
    rt.bus_write8(join_b +% 4, 50);
    rt.bus_write8(join_b +% 7, 1); // carried unit blocks join
    try std.testing.expectEqual(oracle.runInterp(0x08024664, .{ join_a, join_b, 0, 0 }) != 0, unit.records.canJoinUnitsNative(join_a, join_b));

    // 3. canTransportCarryType (0x08024614)
    for ([_]u8{ 5, 13, 6 }) |t_type| {
        rt.bus_write8(active_apc, t_type);
        for ([_]u8{ 0, 1 }) |ca| {
            for ([_]u8{ 0, 1 }) |cb| {
                rt.bus_write8(active_apc +% 7, ca);
                rt.bus_write8(active_apc +% 8, cb);
                for ([_]u8{ 0, 6, 16 }) |c_type| {
                    const nat = unit.records.canTransportCarryTypeNative(active_apc, c_type);
                    const interp = oracle.runInterp(0x08024614, .{ active_apc, c_type, 0, 0 }) != 0;
                    try std.testing.expectEqual(interp, nat);
                }
            }
        }
    }

    // 4. countArmyUnits (0x080238D0)
    for ([_]u32{ 1, 2, 3, 4 }) |army_slot| {
        const base = unit_list +% (army_slot *% 768) +% 12 -% 768;
        for (0..army_slot * 5) |k| {
            rt.bus_write8(base +% @as(u32, @intCast(k)) *% 12, 1);
        }
        try std.testing.expectEqual(oracle.runInterp(0x080238D0, .{ army_slot, 0, 0, 0 }), unit.records.countArmyUnitsNative(army_slot));
    }

    // 5. resetActiveArmyUnitActedFlags (0x08024544)
    rt.bus_write16(types.addr.active_army_unit_base, 0x40);
    const slice_addr = unit_list +% 0x40 * 12;
    for (0..51) |i| {
        const p = slice_addr +% @as(u32, @intCast(i)) *% 12;
        rt.bus_write8(p, if (i % 3 == 0) 0 else 1);
        rt.bus_write8(p +% 1, if (i % 2 == 0) 0x09 else 0x05);
    }
    var snap_init: [51 * 12]u8 = undefined;
    var snap_nat: [51 * 12]u8 = undefined;
    var snap_int: [51 * 12]u8 = undefined;
    oracle.readBytes(slice_addr, &snap_init);

    unit.records.resetActiveArmyUnitActedFlagsNative();
    oracle.readBytes(slice_addr, &snap_nat);

    oracle.writeBytes(slice_addr, &snap_init);
    _ = oracle.runInterp(0x08024544, .{ 0, 0, 0, 0 });
    oracle.readBytes(slice_addr, &snap_int);
    try std.testing.expectEqualSlices(u8, &snap_int, &snap_nat);
}

// ---------------------------------------------------------------------------
// Phase 8D — Pathfinding & Reachability Cluster
// ---------------------------------------------------------------------------

test "oracle 8D: pathfinding reachability, path reversal, layer fills & tile info lookup" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(12, 10);
    const pf_buf = rt.bus_read32(types.addr.pathfinder_state_ptr);
    const grid_buf = ws +% types.MapWorkspace.fog_visibility_layer_off;

    // bindReachabilityGrid (0x0801D148)
    var nat_rows_buf: [48]u8 = undefined;
    var int_rows_buf: [48]u8 = undefined;
    pathfinding.bindReachabilityGridNative(grid_buf);
    oracle.readBytes(types.addr.reachability_rows, &nat_rows_buf);
    const nat_w = rt.bus_read8(pf_buf +% 0x20);
    const nat_h = rt.bus_read8(pf_buf +% 0x21);

    if (rt.iwram) |iw| @memset(iw[(types.addr.reachability_rows & 0x7FFF)..][0..48], 0);
    rt.bus_write8(pf_buf +% 0x20, 0);
    rt.bus_write8(pf_buf +% 0x21, 0);
    _ = oracle.runInterp(0x0801D148, .{ grid_buf, 0, 0, 0 });
    oracle.readBytes(types.addr.reachability_rows, &int_rows_buf);
    try std.testing.expectEqualSlices(u8, &int_rows_buf, &nat_rows_buf);
    try std.testing.expectEqual(rt.bus_read8(pf_buf +% 0x20), nat_w);
    try std.testing.expectEqual(rt.bus_read8(pf_buf +% 0x21), nat_h);

    // fillMapByteLayer (0x0801DEB8) & clearMapPathScratchLayer (0x0801D564)
    var nat_layer: [120]u8 = undefined;
    var int_layer: [120]u8 = undefined;
    pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
    oracle.readBytes(grid_buf, &nat_layer);
    pathfinding.fillMapByteLayerNative(grid_buf, 0x77);
    _ = oracle.runInterp(0x0801DEB8, .{ grid_buf, 0xFF, 0, 0 });
    oracle.readBytes(grid_buf, &int_layer);
    try std.testing.expectEqualSlices(u8, &int_layer, &nat_layer);

    const scratch_buf = ws +% types.MapWorkspace.path_scratch_layer_off;
    pathfinding.fillMapByteLayerNative(scratch_buf, 0x42);
    pathfinding.clearMapPathScratchLayerNative();
    oracle.readBytes(scratch_buf, &nat_layer);
    pathfinding.fillMapByteLayerNative(scratch_buf, 0x42);
    _ = oracle.runInterp(0x0801D564, .{ 0, 0, 0, 0 });
    oracle.readBytes(scratch_buf, &int_layer);
    try std.testing.expectEqualSlices(u8, &int_layer, &nat_layer);

    // markOrthogonalNeighborsReachable (0x0801DBCC)
    for ([_][2]i32{ .{ 0, 0 }, .{ 5, 5 }, .{ 11, 9 } }) |pt| {
        pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
        pathfinding.markOrthogonalNeighborsReachableNative(pt[0], pt[1]);
        oracle.readBytes(grid_buf, &nat_layer);

        pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
        _ = oracle.runInterp(0x0801DBCC, .{ @bitCast(pt[0]), @bitCast(pt[1]), 0, 0 });
        oracle.readBytes(grid_buf, &int_layer);
        try std.testing.expectEqualSlices(u8, &int_layer, &nat_layer);
    }

    // reversePathSteps (0x0801DE0C)
    const seq_addr: u32 = 0x0203_0000;
    const orig = [_]u8{ 0, 1, 2, 3, 0, 2 };
    var nat_path: [8]u8 = undefined;
    var int_path: [8]u8 = undefined;
    oracle.writeBytes(seq_addr, &orig);
    pathfinding.reversePathStepsNative(seq_addr, seq_addr + orig.len);
    oracle.readBytes(seq_addr, nat_path[0..7]);
    oracle.writeBytes(seq_addr, &orig);
    _ = oracle.runInterp(0x0801DE0C, .{ seq_addr, seq_addr + orig.len, 0, 0 });
    oracle.readBytes(seq_addr, int_path[0..7]);
    try std.testing.expectEqualSlices(u8, int_path[0..7], nat_path[0..7]);

    // findTileInfoIndex (0x0801DE88)
    const k0 = rt.bus_read32(types.addr.tile_info_table +% 4);
    const k10 = rt.bus_read32(types.addr.tile_info_table +% 10 * pathfinding.tile_info_stride +% 4);
    for ([_]u32{ k0, k10, 0xDEAD_BEEF }) |k| {
        const nat = pathfinding.findTileInfoIndexNative(k);
        const interp: u16 = @truncate(oracle.runInterp(0x0801DE88, .{ k, 0, 0, 0 }));
        try std.testing.expectEqual(interp, nat);
    }
}

// ---------------------------------------------------------------------------
// Phase 8B/8C — CO Meter, Combat Exchange, Map Cursor & Unit State Helpers
// ---------------------------------------------------------------------------

test "oracle 8B/8C: CO meters, funds, units, combat exchange, cursor, map tiles & turn phase" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(10, 10);

    // CO meter set/get/clear/use-count saturation
    _ = oracle.seedEntity(0, 1, 1, 0);
    co.setCoMeterNative(0, 12_345);
    try std.testing.expectEqual(oracle.runInterp(0x0801C000, .{ 0, 0, 0, 0 }), co.getCoMeterNative(0));
    _ = oracle.runInterp(0x0801BF50, .{ 1, 99_999, 0, 0 });
    try std.testing.expectEqual(@as(u32, 99_999), co.getCoMeterNative(1));
    co.clearCoActiveFlagNative(0);
    const ent0 = oracle.seedEntity(2, 0, 1, 0);
    _ = oracle.runInterp(0x0801BFE8, .{ 2, 0, 0, 0 });
    try std.testing.expectEqual(@as(u8, 0), rt.bus_read8(ent0 +% @offsetOf(types.UnitEntity, "active_flag")));

    rt.bus_write8(ent0 +% @offsetOf(types.UnitEntity, "counter25"), 0xFE);
    co.incrementCoUseCountNative(2);
    try std.testing.expectEqual(@as(u8, 0xFF), rt.bus_read8(ent0 +% @offsetOf(types.UnitEntity, "counter25")));
    co.incrementCoUseCountNative(2);
    try std.testing.expectEqual(@as(u8, 0xFF), rt.bus_read8(ent0 +% @offsetOf(types.UnitEntity, "counter25")));

    // addArmyFunds clamping (0x08024154)
    const ebase = rt.bus_read32(types.addr.entity_table_ptr);
    rt.bus_write32(ebase, 990_000);
    unit.records.addArmyFundsNative(0, 20_000);
    const nat_funds = rt.bus_read32(ebase);
    rt.bus_write32(ebase, 990_000);
    _ = oracle.runInterp(0x08024154, .{ 0, 20_000, 0, 0 });
    try std.testing.expectEqual(rt.bus_read32(ebase), nat_funds);

    // countAliveArmies (0x08024884)
    rt.bus_write8(types.addr.army_alive_table + 1, 1);
    rt.bus_write8(types.addr.army_alive_table + 3, 1);
    try std.testing.expectEqual(@as(u32, unit.records.countAliveArmiesNative()), oracle.runInterp(0x08024884, .{ 0, 0, 0, 0 }));

    // getUnitDescriptorEntry (0x08024CC0) & hasUnitCapability (0x08025874)
    try std.testing.expectEqual(oracle.runInterp(0x08024CC0, .{ 5, 0, 0, 0 }), unit.records.getUnitDescriptorEntryNative(5));
    const u_base = rt.bus_read32(types.addr.unit_list_ptr);
    rt.bus_write8(u_base, 0);
    try std.testing.expectEqual(oracle.runInterp(0x08025874, .{ u_base, 0, 0, 0 }) != 0, unit.records.hasUnitCapabilityNative(u_base));
    rt.bus_write8(u_base, 6);
    try std.testing.expectEqual(oracle.runInterp(0x08025874, .{ u_base, 0, 0, 0 }) != 0, unit.records.hasUnitCapabilityNative(u_base));

    // initUnitRecordSupply (0x080241DC) & createAndRegisterUnit (0x0802425C) & clearAllUnitSlots (0x080244FC)
    unit.records.clearAllUnitSlotsNative();
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    rt.bus_write16(types.addr.active_cursor_state, 0);
    const created_nat = unit.records.createAndRegisterUnitNative(4, 5, 6);
    var rec_nat: [types.unit_record_stride]u8 = undefined;
    oracle.readBytes(created_nat, &rec_nat);

    _ = oracle.runInterp(0x080244FC, .{ 0, 0, 0, 0 });
    const created_int = oracle.runInterp(0x0802425C, .{ 4, 5, 6, 0 });
    var rec_int: [types.unit_record_stride]u8 = undefined;
    oracle.readBytes(created_int, &rec_int);
    try std.testing.expectEqual(created_int, created_nat);
    try std.testing.expectEqualSlices(u8, &rec_int, &rec_nat);

    // snapshotArmyTeamIds (0x0803FB18)
    for (0..5) |i| {
        rt.bus_write8(ebase +% @as(u32, @intCast(i)) *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "army_id"), @intCast(i + 1));
    }
    var snap_a: [5]u8 = undefined;
    var snap_b: [5]u8 = undefined;
    unit.records.snapshotArmyTeamIdsNative();
    oracle.readBytes(types.addr.ai_army_team_snapshot, &snap_a);
    oracle.writeBytes(types.addr.ai_army_team_snapshot, &.{ 0, 0, 0, 0, 0 });
    _ = oracle.runInterp(0x0803FB18, .{ 0, 0, 0, 0 });
    oracle.readBytes(types.addr.ai_army_team_snapshot, &snap_b);
    try std.testing.expectEqualSlices(u8, &snap_b, &snap_a);

    // initUnitRecordSupply standalone for Infantry(0), Mech(1), Bazooka/etc(2,3) & full-50 allocArmyUnitSlot
    for ([_]i8{ 0, 1, 2, 3, 6 }) |utype| {
        var r_nat: [types.unit_record_stride]u8 = undefined;
        var r_int: [types.unit_record_stride]u8 = undefined;
        const slot_t = u_base +% 12 * 30;
        rt.bus_write8(slot_t +% @offsetOf(types.UnitRecord, "state_flags"), 0xFF);
        unit.records.initUnitRecordSupplyNative(slot_t, utype);
        oracle.readBytes(slot_t, &r_nat);
        rt.bus_write8(slot_t +% @offsetOf(types.UnitRecord, "state_flags"), 0xFF);
        _ = oracle.runInterp(0x080241DC, .{ slot_t, @bitCast(@as(i32, utype)), 0, 0 });
        oracle.readBytes(slot_t, &r_int);
        try std.testing.expectEqualSlices(u8, &r_int, &r_nat);
    }

    // clearUnitMovedFlags (0x08026020) & commitUnitMoveOrigin (0x08026048)
    rt.bus_write32(types.addr.unit_move_origin, 0x0003_0002);
    rt.bus_write32(types.addr.unit_move_target, 0x0004_0002);
    rt.bus_write32(types.addr.active_unit_ptr, u_base +% 12 * 5);
    rt.bus_write8(u_base +% 12 * 5 +% @offsetOf(types.UnitRecord, "state_flags"), 0xFF);
    unit.records.clearUnitMovedFlagsNative();
    const sf_nat = rt.bus_read8(u_base +% 12 * 5 +% @offsetOf(types.UnitRecord, "state_flags"));
    rt.bus_write8(u_base +% 12 * 5 +% @offsetOf(types.UnitRecord, "state_flags"), 0xFF);
    _ = oracle.runInterp(0x08026020, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read8(u_base +% 12 * 5 +% @offsetOf(types.UnitRecord, "state_flags")), sf_nat);

    unit.records.commitUnitMoveOriginNative();
    const orig_nat = rt.bus_read16(types.addr.unit_move_origin);
    rt.bus_write16(types.addr.unit_move_origin, 0);
    _ = oracle.runInterp(0x08026048, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read16(types.addr.unit_move_origin), orig_nat);

    // battle resolveCombatExchange (0x080234CC) & normalizeCombatRemainingHp (0x08023508)
    const atk_u = u_base +% 12 * 10;
    const def_u = u_base +% 12 * 11;
    rt.bus_write8(atk_u +% 4, 100);
    rt.bus_write8(def_u +% 4, 100);
    const atk_ctx: u32 = 0x0203_1000;
    const def_ctx: u32 = 0x0203_1040;
    rt.bus_write32(atk_ctx, atk_u);
    rt.bus_write16(atk_ctx +% @offsetOf(types.BattleSideCtx, "attack_power"), 55);
    rt.bus_write16(atk_ctx +% @offsetOf(types.BattleSideCtx, "defense_pct"), 10);
    rt.bus_write32(def_ctx, def_u);
    rt.bus_write16(def_ctx +% @offsetOf(types.BattleSideCtx, "defense_pct"), 20);
    rt.bus_write16(def_ctx +% @offsetOf(types.BattleSideCtx, "counter_power"), 40);

    var init_ctx: [0x60]u8 = undefined;
    oracle.readBytes(atk_ctx, &init_ctx);
    battle.damage.applyScaledDamageNative(def_ctx, atk_ctx);
    var nat_dmg_ctx: [0x60]u8 = undefined;
    oracle.readBytes(atk_ctx, &nat_dmg_ctx);
    oracle.writeBytes(atk_ctx, &init_ctx);
    _ = oracle.runInterp(0x080234A0, .{ def_ctx, atk_ctx, 0, 0 });
    var int_dmg_ctx: [0x60]u8 = undefined;
    oracle.readBytes(atk_ctx, &int_dmg_ctx);
    try std.testing.expectEqualSlices(u8, &int_dmg_ctx, &nat_dmg_ctx);

    oracle.writeBytes(atk_ctx, &init_ctx);
    battle.damage.resolveCombatExchangeNative(atk_ctx, def_ctx);
    battle.damage.normalizeCombatRemainingHpNative(atk_ctx, def_ctx);
    var nat_ctx: [0x60]u8 = undefined;
    oracle.readBytes(atk_ctx, &nat_ctx);

    oracle.writeBytes(atk_ctx, &init_ctx);
    _ = oracle.runInterp(0x080234CC, .{ atk_ctx, def_ctx, 0, 0 });
    _ = oracle.runInterp(0x08023508, .{ atk_ctx, def_ctx, 0, 0 });
    var int_ctx: [0x60]u8 = undefined;
    oracle.readBytes(atk_ctx, &int_ctx);
    try std.testing.expectEqualSlices(u8, &int_ctx, &nat_ctx);

    // Map cursor, occupancy & tile helpers + turn phase
    map.terrain.setMapCursorTileAndPixelNative(3, 4);
    try std.testing.expectEqual(@as(u16, 48), rt.bus_read16(types.addr.cursor_x_px));
    try std.testing.expectEqual(@as(u16, 64), rt.bus_read16(types.addr.cursor_y_px));
    map.terrain.saveMapCursorTileNative();
    map.terrain.setMapCursorPixelNative(99, 111);
    const px_nat = rt.bus_read32(types.addr.cursor_x_px);
    _ = oracle.runInterp(0x0802055C, .{ 99, 111, 0, 0 });
    try std.testing.expectEqual(rt.bus_read32(types.addr.cursor_x_px), px_nat);
    _ = oracle.runInterp(0x08020538, .{ 7, 8, 0, 0 });
    map.terrain.restoreMapCursorTileNative(types.addr.cursor_tile_x);
    try std.testing.expectEqual(@as(u16, 3), rt.bus_read16(types.addr.cursor_tile_x));
    try std.testing.expectEqual(@as(u16, 4), rt.bus_read16(types.addr.cursor_tile_y));
    map.terrain.syncMapCursorPixelFromTileNative();
    const sync_px_nat = rt.bus_read32(types.addr.cursor_x_px);
    rt.bus_write32(types.addr.cursor_x_px, 0);
    _ = oracle.runInterp(0x08020568, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read32(types.addr.cursor_x_px), sync_px_nat);

    rt.bus_write16(types.addr.unit_move_target, 2);
    rt.bus_write16(types.addr.unit_move_target +% 2, 3);
    const row3 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 3));
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, row3 + 2), 0);
    try std.testing.expectEqual(oracle.runInterp(0x0802DA30, .{ 0, 0, 0, 0 }) != 0, map.terrain.isMoveTargetTileOccupiedNative());
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, row3 + 2), 1);
    try std.testing.expectEqual(oracle.runInterp(0x0802DA30, .{ 0, 0, 0, 0 }) != 0, map.terrain.isMoveTargetTileOccupiedNative());

    map.terrain.setMapTerrainTileNative(2, 3, 0x0207);
    const t_nat = rt.bus_read16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, row3 + 2));
    _ = oracle.runInterp(0x08000D68, .{ 2, 3, 0x0207, 0 });
    const t_int = rt.bus_read16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, row3 + 2));
    try std.testing.expectEqual(t_int, t_nat);

    rt.bus_write16(types.addr.turn_phase, 4);
    turn.cycle.enterBattlePhase0xDNative();
    const pend_nat = rt.bus_read16(types.addr.pending_turn_phase);
    const cur_nat = rt.bus_read16(types.addr.turn_phase);
    rt.bus_write16(types.addr.turn_phase, 4);
    rt.bus_write16(types.addr.pending_turn_phase, 0);
    _ = oracle.runInterp(0x08028B80, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read16(types.addr.pending_turn_phase), pend_nat);
    try std.testing.expectEqual(rt.bus_read16(types.addr.turn_phase), cur_nat);
}

// ---------------------------------------------------------------------------
// Phase 9B — BFS Node Enqueue, Diamond Fills, Frontier Dilation & Attack Range
// ---------------------------------------------------------------------------

test "oracle 9B: BFS node enqueue, diamond fills, frontier dilation & unit attack-range rings" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(10, 8);
    const grid_buf = ws +% types.MapWorkspace.fog_visibility_layer_off;
    pathfinding.bindReachabilityGridNative(grid_buf);
    const pf = rt.bus_read32(types.addr.pathfinder_state_ptr);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);

    // 1. enqueueBfsNode (0x0801CF1C)
    for (0..20) |t| rt.bus_write8(pf +% @as(u32, @intCast(t)), @intCast((t % 3) + 1));
    for (0..80) |c| rt.bus_write8(ws +% types.MapWorkspace.fog_overlay_layer_off +% @as(u32, @intCast(c)), @intCast((c % 5) + 1));
    rt.bus_write8(pf +% types.PathfinderState.team_mask_table_off +% 0, 0x01);
    rt.bus_write8(pf +% types.PathfinderState.team_mask_table_off +% 1, 0x02);
    rt.bus_write8(pf +% types.PathfinderState.team_mask_table_off +% 2, 0x04);
    rt.bus_write8(pf +% types.PathfinderState.team_mask_table_off +% 3, 0x08);

    const cur_node_addr: u32 = 0x0203_2000;
    const queue_base_addr: u32 = 0x0203_2400;
    rt.bus_write32(types.addr.bfs_cur_node_ptr, cur_node_addr);

    const BfsCase = struct {
        cx: u8,
        cy: u8,
        cur_cost: u8,
        dst_old_cost: u8,
        dx: u8,
        dy: u8,
        max_move: i16,
        check_units: i16,
        occ: u8,
        active_mask: u8,
        q_count: u32,
    };
    const cases = [_]BfsCase{
        .{ .cx = 3, .cy = 4, .cur_cost = 1, .dst_old_cost = 0xFF, .dx = 1, .dy = 0, .max_move = 5, .check_units = 1, .occ = 0, .active_mask = 0x02, .q_count = 0 },
        .{ .cx = 3, .cy = 4, .cur_cost = 2, .dst_old_cost = 2, .dx = 1, .dy = 0, .max_move = 5, .check_units = 1, .occ = 0, .active_mask = 0x02, .q_count = 0 },
        .{ .cx = 3, .cy = 4, .cur_cost = 1, .dst_old_cost = 0xFF, .dx = 0, .dy = 1, .max_move = 5, .check_units = 1, .occ = 0x41, .active_mask = 0x02, .q_count = 0 },
        .{ .cx = 3, .cy = 4, .cur_cost = 1, .dst_old_cost = 0xFF, .dx = 0, .dy = 1, .max_move = 5, .check_units = 1, .occ = 0x01, .active_mask = 0x02, .q_count = 0 },
        .{ .cx = 3, .cy = 4, .cur_cost = 1, .dst_old_cost = 0xFF, .dx = 0, .dy = 1, .max_move = 5, .check_units = 0, .occ = 0x41, .active_mask = 0x02, .q_count = 0 },
        .{ .cx = 3, .cy = 4, .cur_cost = 4, .dst_old_cost = 0xFF, .dx = 1, .dy = 0, .max_move = 4, .check_units = 0, .occ = 0, .active_mask = 0x02, .q_count = 0 },
        .{ .cx = 9, .cy = 4, .cur_cost = 0, .dst_old_cost = 0xFF, .dx = 1, .dy = 0, .max_move = 6, .check_units = 0, .occ = 0, .active_mask = 0x02, .q_count = 0 },
        .{ .cx = 0, .cy = 0, .cur_cost = 0, .dst_old_cost = 0xFF, .dx = 0xFF, .dy = 0, .max_move = 6, .check_units = 0, .occ = 0, .active_mask = 0x02, .q_count = 0 },
        .{ .cx = 3, .cy = 4, .cur_cost = 0, .dst_old_cost = 0xFF, .dx = 1, .dy = 0, .max_move = 6, .check_units = 0, .occ = 0, .active_mask = 0x02, .q_count = 348 },
        .{ .cx = 3, .cy = 4, .cur_cost = 0, .dst_old_cost = 0xFF, .dx = 1, .dy = 0, .max_move = 6, .check_units = 0, .occ = 0, .active_mask = 0x02, .q_count = 349 },
    };

    for (cases, 0..) |c, idx| {
        const nx = c.cx +% c.dx;
        const ny = c.cy +% c.dy;
        const cell_idx: u32 = @as(u32, rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, ny))) +% nx;

        // Seed for Native
        pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
        rt.bus_write8(rt.bus_read32(types.addr.reachability_rows +% (@as(u32, c.cy) << 2)) +% c.cx, c.cur_cost);
        if (ny < 8 and nx < 10) {
            rt.bus_write8(rt.bus_read32(types.addr.reachability_rows +% (@as(u32, ny) << 2)) +% nx, c.dst_old_cost);
            rt.bus_write8(ws +% types.MapWorkspace.unit_layer_off +% cell_idx, c.occ);
        }
        rt.bus_write8(cur_node_addr, c.cx);
        rt.bus_write8(cur_node_addr +% 1, c.cy);
        rt.bus_write16(pf +% types.PathfinderState.max_move_off, @bitCast(c.max_move));
        rt.bus_write16(pf +% types.PathfinderState.check_units_off, @bitCast(c.check_units));
        rt.bus_write8(pf +% types.PathfinderState.active_team_mask_off, c.active_mask);
        rt.bus_write32(types.addr.bfs_queue_count, c.q_count);
        rt.bus_write32(types.addr.bfs_queue_tail_ptr, queue_base_addr);
        rt.bus_write32(queue_base_addr, 0);

        pathfinding.enqueueBfsNodeNative(@truncate(idx), c.dx, c.dy);
        const nat_cnt = rt.bus_read32(types.addr.bfs_queue_count);
        const nat_tail = rt.bus_read32(types.addr.bfs_queue_tail_ptr);
        const nat_entry = rt.bus_read32(queue_base_addr);
        var nat_grid: [80]u8 = undefined;
        oracle.readBytes(grid_buf, &nat_grid);

        // Seed identically for GBA Interpreter
        pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
        rt.bus_write8(rt.bus_read32(types.addr.reachability_rows +% (@as(u32, c.cy) << 2)) +% c.cx, c.cur_cost);
        if (ny < 8 and nx < 10) {
            rt.bus_write8(rt.bus_read32(types.addr.reachability_rows +% (@as(u32, ny) << 2)) +% nx, c.dst_old_cost);
        }
        rt.bus_write32(types.addr.bfs_queue_count, c.q_count);
        rt.bus_write32(types.addr.bfs_queue_tail_ptr, queue_base_addr);
        rt.bus_write32(queue_base_addr, 0);

        _ = oracle.runInterp(0x0801CF1C, .{ @as(u32, @truncate(idx & 0xFF)), c.dx, c.dy, 0 });
        var int_grid: [80]u8 = undefined;
        oracle.readBytes(grid_buf, &int_grid);

        try std.testing.expectEqual(rt.bus_read32(types.addr.bfs_queue_count), nat_cnt);
        try std.testing.expectEqual(rt.bus_read32(types.addr.bfs_queue_tail_ptr), nat_tail);
        try std.testing.expectEqual(rt.bus_read32(queue_base_addr), nat_entry);
        try std.testing.expectEqualSlices(u8, &int_grid, &nat_grid);
    }

    // 2. fillReachabilityDiamond (0x0801D1E8) & fillReachabilityDiamondSigned (0x0801D6C4)
    var nat_buf: [80]u8 = undefined;
    var int_buf: [80]u8 = undefined;
    for ([_][2]u16{ .{ 0, 0 }, .{ 5, 4 }, .{ 9, 7 } }) |pt| {
        for ([_]u16{ 0, 1, 3, 5 }) |rad| {
            pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
            pathfinding.fillReachabilityDiamondNative(pt[0], pt[1], rad, 7);
            oracle.readBytes(grid_buf, &nat_buf);

            pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
            _ = oracle.runInterp(0x0801D1E8, .{ pt[0], pt[1], rad, 7 });
            oracle.readBytes(grid_buf, &int_buf);
            try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);
        }
    }

    for ([_][2]i16{ .{ -1, 2 }, .{ 0, 0 }, .{ 5, 4 }, .{ 10, 8 } }) |pt| {
        for ([_]i16{ -1, 0, 2, 4 }) |rad| {
            pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
            pathfinding.fillReachabilityDiamondSignedNative(pt[0], pt[1], rad, 1);
            oracle.readBytes(grid_buf, &nat_buf);

            pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
            _ = oracle.runInterp(0x0801D6C4, .{
                @bitCast(@as(i32, pt[0])),
                @bitCast(@as(i32, pt[1])),
                @bitCast(@as(i32, rad)),
                1,
            });
            oracle.readBytes(grid_buf, &int_buf);
            try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);
        }
    }

    // 3. expandReachableFrontier (0x0801D2EC) & expandReachableFrontierByOne (0x0801D5F0)
    const init_island = struct {
        fn seed(g: u32) void {
            pathfinding.fillMapByteLayerNative(g, 0xFF);
            rt.bus_write8(rt.bus_read32(types.addr.reachability_rows +% (0 << 2)) +% 0, 0);
            rt.bus_write8(rt.bus_read32(types.addr.reachability_rows +% (4 << 2)) +% 4, 0);
            rt.bus_write8(rt.bus_read32(types.addr.reachability_rows +% (2 << 2)) +% 2, 2);
            rt.bus_write8(rt.bus_read32(types.addr.reachability_rows +% (7 << 2)) +% 9, 0);
        }
    }.seed;

    init_island(grid_buf);
    pathfinding.expandReachableFrontierNative(2);
    oracle.readBytes(grid_buf, &nat_buf);
    init_island(grid_buf);
    _ = oracle.runInterp(0x0801D2EC, .{ 2, 0, 0, 0 });
    oracle.readBytes(grid_buf, &int_buf);
    try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);

    init_island(grid_buf);
    pathfinding.expandReachableFrontierByOneNative();
    oracle.readBytes(grid_buf, &nat_buf);
    init_island(grid_buf);
    _ = oracle.runInterp(0x0801D5F0, .{ 0, 0, 0, 0 });
    oracle.readBytes(grid_buf, &int_buf);
    try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);

    // 4. markUnitAttackRangeSigned (0x0801D7B8) & markUnitAttackRangeRing (0x0801DAE0)
    const test_u = unit_list +% 2 * 12; // Army 1
    for ([_]u8{ 0, 1 }) |co_enabled| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_enabled);
        for ([_]u8{ 0, 2 }) |co_id| {
            for ([_]u8{ 0, 1 }) |power| {
                _ = oracle.seedEntity(1, co_id, power, 0);
                for ([_]u8{ 0, 10, 11 }) |utype| { // Infantry, Artillery, Rockets
                    rt.bus_write8(test_u, utype);
                    for ([_][2]i16{ .{ 4, 4 }, .{ 0, 1 } }) |pt| {
                        pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
                        pathfinding.markUnitAttackRangeSignedNative(pt[0], pt[1], test_u);
                        oracle.readBytes(grid_buf, &nat_buf);
                        pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
                        _ = oracle.runInterp(0x0801D7B8, .{
                            @bitCast(@as(i32, pt[0])),
                            @bitCast(@as(i32, pt[1])),
                            test_u,
                            0,
                        });
                        oracle.readBytes(grid_buf, &int_buf);
                        try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);

                        const ucx: u16 = @intCast(pt[0]);
                        const ucy: u16 = @intCast(pt[1]);
                        pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
                        pathfinding.markUnitAttackRangeRingNative(ucx, ucy, test_u);
                        oracle.readBytes(grid_buf, &nat_buf);
                        pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
                        _ = oracle.runInterp(0x0801DAE0, .{ ucx, ucy, test_u, 0 });
                        oracle.readBytes(grid_buf, &int_buf);
                        try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);
                    }
                }
            }
        }
    }
}

// ---------------------------------------------------------------------------
// Phase 9C — Full Combat Damage Formula, Luck & Outcome Lifting
// ---------------------------------------------------------------------------

test "oracle 9C: full combat damage formula, luck, simulation, counterattack & outcome" {
    oracle.resetWram();

    const ws = oracle.seedMapDimensions(10, 10);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);

    const atk_ctx = types.addr.battle_ctx_attacker;
    const def_ctx = types.addr.battle_ctx_defender;

    const writeUnit = struct {
        fn w(base: u32, idx: u32, utype: u8, status: u8, x: u8, y: u8, hp: u8, ammo: u8, fuel: u8, upper_flags: u16) u32 {
            const p: u32 = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(p +% 0, utype);
            rt.bus_write8(p +% 1, status);
            rt.bus_write8(p +% 2, x);
            rt.bus_write8(p +% 3, y);
            const word: u16 = (@as(u16, hp & 0x7F)) | ((@as(u16, ammo & 0x0F)) << 7) | (upper_flags & 0xF800);
            rt.bus_write16(p +% 4, word);
            rt.bus_write8(p +% 6, fuel);
            return p;
        }
    }.w;

    const setTerrain = struct {
        fn s(map_ws: u32, x: u32, y: u32, tid: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row) +% x), tid);
        }
    }.s;

    // 1. initBattleSideCtx (0x08022B6C) across Plains/Mountain/Woods/City/HQ/Sea, ground+air, CO power off/on
    _ = oracle.seedEntity(1, 0, 0, 0);
    _ = oracle.seedEntity(2, 1, 1, 0);
    const terrains = [_]u8{ 0x01, 0x03, 0x04, 0x06, 0x08, 0x0F };
    for (terrains, 0..) |tid, ti| {
        const tx: u8 = @intCast(ti + 1);
        setTerrain(ws, tx, 2, tid);
        for ([_]u8{ 1, 16 }) |utype| { // Infantry (ground), Fighter (air)
            for ([_]u8{ 0, 1 }) |power| {
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
                _ = oracle.seedEntity(1, 4, power, 0); // Kanbei (defense stars/boost checks)
                _ = writeUnit(unit_list, 3, utype, 0, tx, 2, 85, 7, 40, 0);

                var nat_ctx: [0x1A]u8 = undefined;
                var int_ctx: [0x1A]u8 = undefined;
                @memset(&nat_ctx, 0x5A);
                oracle.writeBytes(atk_ctx, &nat_ctx);
                battle.damage.initBattleSideCtxNative(atk_ctx, 3);
                oracle.readBytes(atk_ctx, &nat_ctx);

                @memset(&int_ctx, 0x5A);
                oracle.writeBytes(atk_ctx, &int_ctx);
                _ = oracle.runInterp(0x08022B6C, .{ atk_ctx, 3, 0, 0 });
                oracle.readBytes(atk_ctx, &int_ctx);
                try std.testing.expectEqualSlices(u8, &int_ctx, &nat_ctx);
            }
        }
    }

    // 2. computeWeaponBaseDamage (0x08022BFC)
    const runWeaponCmp = struct {
        fn cmp(
            a_ctx: u32,
            d_ctx: u32,
            a_uptr: u32,
            d_uptr: u32,
            dist: i16,
            is_atk: u8,
            init_ammo: u16,
        ) !void {
            const seed = struct {
                fn f(ac: u32, dc: u32, au: u32, du: u32, am: u16) void {
                    var zeros: [0x1A]u8 = @splat(0);
                    oracle.writeBytes(ac, &zeros);
                    oracle.writeBytes(dc, &zeros);
                    rt.bus_write32(ac, au);
                    rt.bus_write32(dc, du);
                    rt.bus_write16(ac +% 0x0A, am);
                }
            }.f;

            var nat: [0x1A]u8 = undefined;
            var int: [0x1A]u8 = undefined;
            seed(a_ctx, d_ctx, a_uptr, d_uptr, init_ammo);
            battle.damage.computeWeaponBaseDamageNative(a_ctx, d_ctx, dist, is_atk);
            oracle.readBytes(a_ctx, &nat);

            seed(a_ctx, d_ctx, a_uptr, d_uptr, init_ammo);
            _ = oracle.runInterp(0x08022BFC, .{
                a_ctx,
                d_ctx,
                @bitCast(@as(i32, dist)),
                is_atk,
            });
            oracle.readBytes(a_ctx, &int);
            try std.testing.expectEqualSlices(u8, &int, &nat);
        }
    }.cmp;

    // Dist=1 primary/secondary, out-of-ammo fallback, indirect is_attacker=0/1, Grit range bonus, submerged sub, all 12 COs x power x co_enabled
    for ([_]u8{ 0, 1 }) |co_en| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_en);
        var co_id: u8 = 0;
        while (co_id <= 11) : (co_id += 1) {
            for ([_]u8{ 0, 1 }) |pwr| {
                _ = oracle.seedEntity(1, co_id, pwr, 0);
                _ = oracle.seedEntity(2, (co_id + 3) % 12, pwr ^ 1, 0);

                // Direct: MdTank(3) w/ ammo vs Tank(5), Inf(1) vs Inf(1), Recon(6) vs B-Copter(19)
                const u_a1 = writeUnit(unit_list, 1, 3, 0, 1, 1, 100, 5, 50, 0);
                const u_d1 = writeUnit(unit_list, 65, 5, 0, 2, 1, 100, 9, 50, 0);
                try runWeaponCmp(atk_ctx, def_ctx, u_a1, u_d1, 1, 1, 5);
                try runWeaponCmp(atk_ctx, def_ctx, u_a1, u_d1, 1, 0, 5);

                // Out-of-ammo MdTank falls back to secondary weapon; Fighter(16) out of ammo has 0 secondary
                const u_noammo = writeUnit(unit_list, 2, 3, 0, 1, 1, 100, 0, 50, 0);
                try runWeaponCmp(atk_ctx, def_ctx, u_noammo, u_d1, 1, 1, 0);
                const u_ftr_noammo = writeUnit(unit_list, 4, 16, 0, 1, 1, 100, 0, 50, 0);
                const u_btr = writeUnit(unit_list, 66, 17, 0, 2, 1, 100, 9, 50, 0);
                try runWeaponCmp(atk_ctx, def_ctx, u_ftr_noammo, u_btr, 1, 1, 0);

                // Submerged Submarine target (status=0x20): Cruiser(22), Submarine(24), Tank(5)
                const u_sub = writeUnit(unit_list, 67, 24, types.UnitRecord.status_submerged_mask, 2, 1, 100, 6, 40, 0);
                const u_cruiser = writeUnit(unit_list, 5, 22, 0, 1, 1, 100, 9, 50, 0);
                const u_sub_atk = writeUnit(unit_list, 6, 24, 0, 1, 1, 100, 6, 40, 0);
                try runWeaponCmp(atk_ctx, def_ctx, u_cruiser, u_sub, 1, 1, 9);
                try runWeaponCmp(atk_ctx, def_ctx, u_sub_atk, u_sub, 1, 1, 6);
                try runWeaponCmp(atk_ctx, def_ctx, u_d1, u_sub, 1, 0, 9);

                // Indirect Artillery(10, rng 2-3), Rockets(11, rng 3-5), Battleship(21, rng 2-6)
                const u_art = writeUnit(unit_list, 7, 10, 0, 1, 1, 100, 9, 50, 0);
                const u_rkt = writeUnit(unit_list, 8, 11, 0, 1, 1, 100, 6, 50, 0);
                const u_bs = writeUnit(unit_list, 9, 21, 0, 1, 1, 100, 9, 50, 0);
                for ([_]i16{ 1, 2, 3, 5, 6, 7 }) |dist| {
                    try runWeaponCmp(atk_ctx, def_ctx, u_art, u_d1, dist, 1, 9);
                    try runWeaponCmp(atk_ctx, def_ctx, u_art, u_d1, dist, 0, 9);
                    try runWeaponCmp(atk_ctx, def_ctx, u_rkt, u_d1, dist, 1, 6);
                    try runWeaponCmp(atk_ctx, def_ctx, u_bs, u_d1, dist, 1, 9);
                }
            }
        }
    }

    // 3. computeSidePowerAndLuck (0x080232C8)
    for ([_]u8{ 0, 1 }) |co_en| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_en);
        for ([_]u8{ 0, 1 }) |fixed_luck| {
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fixed_luck_off, fixed_luck);
            for ([_]struct { co_id: u8, pwr: u8 }{
                .{ .co_id = 0, .pwr = 0 }, // Nell
                .{ .co_id = 0, .pwr = 1 }, // Nell COP (+50 luck!)
                .{ .co_id = 1, .pwr = 0 }, // Andy
                .{ .co_id = 7, .pwr = 0 }, // Sonja (+15/-15 luck -> clamp to 0 test)
            }) |co_case| {
                _ = oracle.seedEntity(1, co_case.co_id, co_case.pwr, 0);
                for ([_]u8{ 0, 1, 10, 11, 55, 91, 100 }) |hp| {
                    for ([_]i16{ 0, 5, 55, 120 }) |cpow| {
                        const u_p = writeUnit(unit_list, 1, 5, 0, 2, 2, hp, 9, 50, 0);
                        const seed_ctx = struct {
                            fn f(ctx: u32, u: u32, c: i16) void {
                                var init_bytes: [0x1A]u8 = @splat(0);
                                init_bytes[0x16] = 0x77; // verify max_attack_power untouched when atk==0
                                init_bytes[0x17] = 0x33;
                                oracle.writeBytes(ctx, &init_bytes);
                                rt.bus_write32(ctx, u);
                                rt.bus_write16(ctx +% 0x06, 20);
                                rt.bus_write16(ctx +% 0x10, @bitCast(c));
                            }
                        }.f;

                        var nat: [0x1A]u8 = undefined;
                        var int: [0x1A]u8 = undefined;

                        rt.bus_write32(types.addr.rng_seed, 0x1234_5678);
                        seed_ctx(atk_ctx, u_p, cpow);
                        battle.damage.computeSidePowerAndLuckNative(atk_ctx);
                        oracle.readBytes(atk_ctx, &nat);
                        const nat_rng = rt.bus_read32(types.addr.rng_seed);

                        rt.bus_write32(types.addr.rng_seed, 0x1234_5678);
                        seed_ctx(atk_ctx, u_p, cpow);
                        _ = oracle.runInterp(0x080232C8, .{ atk_ctx, 0, 0, 0 });
                        oracle.readBytes(atk_ctx, &int);
                        const int_rng = rt.bus_read32(types.addr.rng_seed);

                        try std.testing.expectEqualSlices(u8, &int, &nat);
                        try std.testing.expectEqual(int_rng, nat_rng);
                    }
                }
            }
        }
    }

    // 4. simulateCombat (0x08023550): direct battle, indirect battle, mutual KO clamping
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fixed_luck_off, 0);
    _ = oracle.seedEntity(1, 0, 1, 0);
    _ = oracle.seedEntity(2, 4, 0, 0);
    setTerrain(ws, 3, 4, 0x04); // Woods
    setTerrain(ws, 4, 4, 0x03); // Mountain
    setTerrain(ws, 6, 4, 0x06); // City
    const pos_ptr = ws +% 0x5600;
    rt.bus_write16(pos_ptr, 3);
    rt.bus_write16(pos_ptr +% 2, 4);

    const sim_cases = [_]struct {
        a_type: u8,
        a_x: u8,
        a_y: u8,
        a_hp: u8,
        a_ammo: u8,
        d_type: u8,
        d_x: u8,
        d_y: u8,
        d_hp: u8,
        d_ammo: u8,
    }{
        .{ .a_type = 5, .a_x = 1, .a_y = 1, .a_hp = 100, .a_ammo = 9, .d_type = 1, .d_x = 4, .d_y = 4, .d_hp = 80, .d_ammo = 0 }, // direct survival + counter
        .{ .a_type = 3, .a_x = 1, .a_y = 1, .a_hp = 100, .a_ammo = 8, .d_type = 1, .d_x = 4, .d_y = 4, .d_hp = 20, .d_ammo = 0 }, // defender KO
        .{ .a_type = 10, .a_x = 1, .a_y = 1, .a_hp = 90, .a_ammo = 9, .d_type = 5, .d_x = 6, .d_y = 4, .d_hp = 100, .d_ammo = 9 }, // indirect (no counter)
        .{ .a_type = 1, .a_x = 1, .a_y = 1, .a_hp = 1, .a_ammo = 0, .d_type = 3, .d_x = 4, .d_y = 4, .d_hp = 1, .d_ammo = 8 }, // near-KO edge
    };

    for (sim_cases) |sc| {
        const seed_sim = struct {
            fn f(base: u32, c: @TypeOf(sc), rng: u32) struct { a: u32, d: u32 } {
                rt.bus_write32(types.addr.rng_seed, rng);
                const a: u32 = base +% 2 *% @as(u32, types.unit_record_stride);
                const d: u32 = base +% 65 *% @as(u32, types.unit_record_stride);
                rt.bus_write8(a, c.a_type);
                rt.bus_write8(a +% 1, 0);
                rt.bus_write8(a +% 2, c.a_x);
                rt.bus_write8(a +% 3, c.a_y);
                rt.bus_write16(a +% 4, (@as(u16, c.a_hp & 0x7F)) | (@as(u16, c.a_ammo & 0x0F) << 7));
                rt.bus_write8(d, c.d_type);
                rt.bus_write8(d +% 1, 0);
                rt.bus_write8(d +% 2, c.d_x);
                rt.bus_write8(d +% 3, c.d_y);
                rt.bus_write16(d +% 4, (@as(u16, c.d_hp & 0x7F)) | (@as(u16, c.d_ammo & 0x0F) << 7));
                return .{ .a = a, .d = d };
            }
        }.f;

        var nat_a: [0x1A]u8 = undefined;
        var nat_d: [0x1A]u8 = undefined;
        var int_a: [0x1A]u8 = undefined;
        var int_d: [0x1A]u8 = undefined;

        const pt_n = seed_sim(unit_list, sc, 0x00AB_CDEF);
        battle.damage.simulateCombatNative(2, 65, pos_ptr);
        oracle.readBytes(atk_ctx, &nat_a);
        oracle.readBytes(def_ctx, &nat_d);
        const nat_rng = rt.bus_read32(types.addr.rng_seed);
        const nat_ax = rt.bus_read8(pt_n.a +% 2);
        const nat_ay = rt.bus_read8(pt_n.a +% 3);

        const pt_i = seed_sim(unit_list, sc, 0x00AB_CDEF);
        _ = oracle.runInterp(0x08023550, .{ 2, 65, pos_ptr, 0 });
        oracle.readBytes(atk_ctx, &int_a);
        oracle.readBytes(def_ctx, &int_d);
        const int_rng = rt.bus_read32(types.addr.rng_seed);
        const int_ax = rt.bus_read8(pt_i.a +% 2);
        const int_ay = rt.bus_read8(pt_i.a +% 3);

        try std.testing.expectEqualSlices(u8, &int_a, &nat_a);
        try std.testing.expectEqualSlices(u8, &int_d, &nat_d);
        try std.testing.expectEqual(int_rng, nat_rng);
        try std.testing.expectEqual(sc.a_x, nat_ax);
        try std.testing.expectEqual(sc.a_y, nat_ay);
        try std.testing.expectEqual(int_ax, nat_ax);
        try std.testing.expectEqual(int_ay, nat_ay);
    }

    // 5. updateCombatUnitBit7 (0x0802365C)
    for ([_]u8{ 0x00, 0x80, 0x55, 0xD5 }) |fuel_a| {
        for ([_]u8{ 0x00, 0x80, 0x2A, 0xAA }) |fuel_b| {
            for ([_]i16{ 0, 35, 100 }) |rem_a| {
                for ([_]i16{ 0, 11, 80 }) |rem_b| {
                    const ua = writeUnit(unit_list, 1, 5, 0, 1, 1, 95, 9, fuel_a, 0);
                    const ub = writeUnit(unit_list, 65, 5, 0, 2, 1, 85, 9, fuel_b, 0);
                    rt.bus_write32(atk_ctx, ua);
                    rt.bus_write32(def_ctx, ub);
                    rt.bus_write16(atk_ctx +% 0x08, @bitCast(rem_a));
                    rt.bus_write16(def_ctx +% 0x08, @bitCast(rem_b));
                    battle.damage.updateCombatUnitBit7Native(atk_ctx, def_ctx);
                    const n_fa = rt.bus_read8(ua +% 6);
                    const n_fb = rt.bus_read8(ub +% 6);

                    _ = writeUnit(unit_list, 1, 5, 0, 1, 1, 95, 9, fuel_a, 0);
                    _ = writeUnit(unit_list, 65, 5, 0, 2, 1, 85, 9, fuel_b, 0);
                    _ = oracle.runInterp(0x0802365C, .{ atk_ctx, def_ctx, 0, 0 });
                    const i_fa = rt.bus_read8(ua +% 6);
                    const i_fb = rt.bus_read8(ub +% 6);

                    try std.testing.expectEqual(i_fa, n_fa);
                    try std.testing.expectEqual(i_fb, n_fb);
                }
            }
        }
    }

    // 6. recordArmyCombatKill (0x08024B88)
    for ([_]struct { init_k: u16, init_m: u16 }{
        .{ .init_k = 0, .init_m = 5 },
        .{ .init_k = 5, .init_m = 5 },
        .{ .init_k = 2, .init_m = 0 },
    }) |kc| {
        const ea: u32 = entity_tbl +% 1 *% @as(u32, types.entity_stride);
        rt.bus_write16(ea +% @as(u32, @offsetOf(types.UnitEntity, "kill_count")), kc.init_k);
        rt.bus_write16(ea +% @as(u32, @offsetOf(types.UnitEntity, "max_kill_count")), kc.init_m);
        battle.damage.recordArmyCombatKillNative(1);
        const nk = rt.bus_read16(ea +% @as(u32, @offsetOf(types.UnitEntity, "kill_count")));
        const nm = rt.bus_read16(ea +% @as(u32, @offsetOf(types.UnitEntity, "max_kill_count")));

        rt.bus_write16(ea +% @as(u32, @offsetOf(types.UnitEntity, "kill_count")), kc.init_k);
        rt.bus_write16(ea +% @as(u32, @offsetOf(types.UnitEntity, "max_kill_count")), kc.init_m);
        _ = oracle.runInterp(0x08024B88, .{ 1, 0, 0, 0 });
        const ik = rt.bus_read16(ea +% @as(u32, @offsetOf(types.UnitEntity, "kill_count")));
        const im = rt.bus_read16(ea +% @as(u32, @offsetOf(types.UnitEntity, "max_kill_count")));

        try std.testing.expectEqual(ik, nk);
        try std.testing.expectEqual(im, nm);
    }

    // 7. applyCombatHpAmmoNative (0x08023734) for surviving units + remaining_hp==0 check
    for ([_]u16{ 0x0000, 0x0080, 0xA880, 0xF800 }) |preserve_flags| {
        const u_surv = writeUnit(unit_list, 1, 3, 0, 2, 2, 100, 9, 40, preserve_flags);
        rt.bus_write32(atk_ctx, u_surv);
        rt.bus_write16(atk_ctx +% 0x08, 43);
        rt.bus_write16(atk_ctx +% 0x0A, 4);
        const dead_surv = battle.damage.applyCombatHpAmmoNative(atk_ctx);
        const n_word = rt.bus_read16(u_surv +% 4);
        try std.testing.expect(!dead_surv);

        _ = writeUnit(unit_list, 1, 3, 0, 2, 2, 100, 9, 40, preserve_flags);
        _ = oracle.runInterp(0x08023734, .{ atk_ctx, 0, 0, 0 });
        const i_word = rt.bus_read16(u_surv +% 4);
        try std.testing.expectEqual(i_word, n_word);
    }

    const u_ko = writeUnit(unit_list, 1, 3, 0, 2, 2, 50, 5, 40, 0xA800);
    rt.bus_write32(atk_ctx, u_ko);
    rt.bus_write16(atk_ctx +% 0x08, 0);
    rt.bus_write16(atk_ctx +% 0x0A, 3);
    const dead_ko = battle.damage.applyCombatHpAmmoNative(atk_ctx);
    try std.testing.expect(dead_ko);
    try std.testing.expectEqual(@as(u8, 0), rt.bus_read8(u_ko +% 4) & 0x7F);
    try std.testing.expectEqual(@as(u16, 3), types.UnitRecord.primaryAmmo(rt.bus_read16(u_ko +% 4)));
    try std.testing.expectEqual(@as(u16, 0xA800), rt.bus_read16(u_ko +% 4) & 0xF800);
}

// ---------------------------------------------------------------------------
// Phase 9D — Capture, Property Income & Repair/Resupply Execution
// ---------------------------------------------------------------------------

test "oracle 9D: capture/property income, HQ status, team alliances & repair/resupply" {
    oracle.resetWram();

    const ws = oracle.seedMapDimensions(8, 6);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);

    const writeUnit = struct {
        fn w(base: u32, idx: u32, utype: u8, hp: u8, ammo: u8, fuel: u8, upper_flags: u16) u32 {
            const p: u32 = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(p +% 0, utype);
            rt.bus_write8(p +% 1, 0);
            rt.bus_write8(p +% 2, 1);
            rt.bus_write8(p +% 3, 1);
            const word: u16 = (@as(u16, hp & 0x7F)) | ((@as(u16, ammo & 0x0F)) << 7) | (upper_flags & 0xF800);
            rt.bus_write16(p +% 4, word);
            rt.bus_write8(p +% 6, fuel);
            rt.bus_write8(p +% 7, 0);
            rt.bus_write8(p +% 8, 0);
            return p;
        }
    }.w;

    const entityPtr = struct {
        fn e(tbl: u32, slot: u32) u32 {
            return tbl +% slot *% @as(u32, types.entity_stride);
        }
    }.e;

    // 1. spendArmyFundsNative (0x08024128)
    for ([_]struct { gold: u32, spent: u32, cost: u32 }{
        .{ .gold = 10_000, .spent = 2_500, .cost = 3_000 },
        .{ .gold = 25_000, .spent = 995_000, .cost = 10_000 }, // saturate total_spent at 999,999
    }) |sc| {
        const ea = entityPtr(entity_tbl, 1);
        rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), sc.gold);
        rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")), sc.spent);
        unit.records.spendArmyFundsNative(1, sc.cost);
        const ng = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")));
        const ns = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")));

        rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), sc.gold);
        rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")), sc.spent);
        _ = oracle.runInterp(0x08024128, .{ 1, sc.cost, 0, 0 });
        const ig = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")));
        const is = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")));

        try std.testing.expectEqual(ig, ng);
        try std.testing.expectEqual(is, ns);
    }

    // 2. consumeUnitFuelNative (0x0802417C)
    for ([_]u8{ 0x00, 0x80 }) |bit7| {
        for ([_]u8{ 0, 5, 25, 70 }) |cur_fuel| {
            for ([_]u8{ 0, 5, 12, 99 }) |amt| {
                const u = writeUnit(unit_list, 1, 5, 100, 9, cur_fuel | bit7, 0);
                unit.records.consumeUnitFuelNative(u, amt);
                const nf = rt.bus_read8(u +% 6);

                _ = writeUnit(unit_list, 1, 5, 100, 9, cur_fuel | bit7, 0);
                _ = oracle.runInterp(0x0802417C, .{ u, amt, 0, 0 });
                const inf = rt.bus_read8(u +% 6);
                try std.testing.expectEqual(inf, nf);
            }
        }
    }

    // 3. armyHasHqNative (0x08025194)
    for ([_]u8{ 0x00, 0x04, 0x7F, 0x80, 0xFF }) |hqx| {
        const ea = entityPtr(entity_tbl, 2);
        rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "hq_x")), hqx);
        const nh = @intFromBool(unit.records.armyHasHqNative(2));
        const ih = oracle.runInterp(0x08025194, .{ 2, 0, 0, 0 });
        try std.testing.expectEqual(ih, nh);
    }

    // 4. Team alliances: areArmiesHostile, isUnitAlliedWithActiveArmy, areUnitsSameTeam, isUnitAlliedWithTileOwner
    const setupTeam = struct {
        fn s(tbl: u32, slot: u32, team_id: u8, ally_mask: u8, team_bit: u8) void {
            const ea = tbl +% slot *% @as(u32, types.entity_stride);
            rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "team_id")), team_id);
            rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "ally_mask")), ally_mask);
            rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")), team_bit);
        }
    }.s;
    setupTeam(entity_tbl, 1, 0, 0x05, 0x01); // Army 1 allied with Army 3 (team 0)
    setupTeam(entity_tbl, 2, 1, 0x0A, 0x02); // Army 2 allied with Army 4 (team 1)
    setupTeam(entity_tbl, 3, 0, 0x05, 0x04);
    setupTeam(entity_tbl, 4, 1, 0x0A, 0x08);
    rt.bus_write16(types.addr.active_cursor_state, 1);

    for ([_]u16{ 1, 2, 3, 4 }) |a| {
        for ([_]u16{ 1, 2, 3, 4 }) |b| {
            const n_h = @intFromBool(unit.records.areArmiesHostileNative(a, b));
            const i_h = oracle.runInterp(0x080253D4, .{ a, b, 0, 0 });
            try std.testing.expectEqual(i_h, n_h);
        }
    }

    const sample_units = [_]i16{ 0, 1, 63, 64, 128, 192 };
    for (sample_units) |ua| {
        try std.testing.expectEqual(
            oracle.runInterp(0x08025410, .{ @bitCast(@as(i32, ua)), 0, 0, 0 }),
            @intFromBool(unit.records.isUnitAlliedWithActiveArmyNative(ua)),
        );
        for (sample_units) |ub| {
            try std.testing.expectEqual(
                oracle.runInterp(0x0802544C, .{ @bitCast(@as(i32, ua)), @bitCast(@as(i32, ub)), 0, 0 }),
                @intFromBool(unit.records.areUnitsSameTeamNative(ua, ub)),
            );
        }
        for ([_]u8{ 0, 1, 2, 3, 4 }) |owner| {
            const tb: u8 = (owner << 5) | 0x06;
            try std.testing.expectEqual(
                oracle.runInterp(0x08025484, .{ @as(u16, @bitCast(ua)), tb, 0, 0 }),
                @intFromBool(unit.records.isUnitAlliedWithTileOwnerNative(@bitCast(ua), tb)),
            );
        }
    }

    // 5. getPropertyIncomeValueNative (0x08025138)
    for ([_]u32{ 1000, 2000 }) |fpp| {
        rt.bus_write32(types.addr.battle_ui_state +% types.BattleUiState.funds_per_property_off, fpp);
        var tid: u8 = 0;
        while (tid <= 25) : (tid += 1) {
            try std.testing.expectEqual(
                oracle.runInterp(0x08025138, .{ tid, 0, 0, 0 }),
                map.terrain.getPropertyIncomeValueNative(tid),
            );
        }
    }

    // 6. recountAllArmyPropertiesNative (0x080251BC)
    rt.bus_write32(types.addr.battle_ui_state +% types.BattleUiState.funds_per_property_off, 1000);
    const prop_layout = [_]struct { x: u32, y: u32, tile: u8 }{
        .{ .x = 0, .y = 0, .tile = (1 << 5) | 8 },  // Army 1 HQ
        .{ .x = 1, .y = 0, .tile = (1 << 5) | 6 },  // Army 1 City
        .{ .x = 2, .y = 0, .tile = (1 << 5) | 10 }, // Army 1 Base
        .{ .x = 3, .y = 0, .tile = (1 << 5) | 11 }, // Army 1 Airport
        .{ .x = 4, .y = 0, .tile = (1 << 5) | 14 }, // Army 1 Port
        .{ .x = 5, .y = 1, .tile = (2 << 5) | 6 },  // Army 2 City (no HQ -> bit7 set!)
        .{ .x = 6, .y = 1, .tile = (2 << 5) | 10 }, // Army 2 Base
        .{ .x = 7, .y = 2, .tile = (0 << 5) | 6 },  // Neutral City
        .{ .x = 1, .y = 2, .tile = (1 << 5) | 4 },  // Owner 1 + non-property Woods
    };
    const clearAndSeedMap = struct {
        fn c(map_ws: u32, props: []const @TypeOf(prop_layout[0])) void {
            var y: u32 = 0;
            while (y < 6) : (y += 1) {
                const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
                var x: u32 = 0;
                while (x < 8) : (x += 1) {
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row) +% x), 0x01);
                }
            }
            for (props) |p| {
                const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, p.y));
                rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row) +% p.x), p.tile);
            }
        }
    }.c;

    var nat_ents: [5 * types.entity_stride]u8 = undefined;
    var int_ents: [5 * types.entity_stride]u8 = undefined;

    clearAndSeedMap(ws, &prop_layout);
    map.terrain.recountAllArmyPropertiesNative();
    oracle.readBytes(entity_tbl, &nat_ents);

    clearAndSeedMap(ws, &prop_layout);
    _ = oracle.runInterp(0x080251BC, .{ 0, 0, 0, 0 });
    oracle.readBytes(entity_tbl, &int_ents);
    try std.testing.expectEqualSlices(u8, &int_ents, &nat_ents);
    try std.testing.expect(!unit.records.armyHasHqNative(2));
    try std.testing.expect(unit.records.armyHasHqNative(1));

    // 7. grantActiveArmyTurnIncomeNative (0x08025310)
    for ([_]u8{ 0, 1 }) |co_en| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_en);
        for ([_]u16{ 1, 2 }) |day| {
            rt.bus_write16(types.addr.day_counter, day);
            for ([_]struct { co_id: u8, init_gold: u32, daily_inc: u32 }{
                .{ .co_id = 1, .init_gold = 5_000, .daily_inc = 7_000 },
                .{ .co_id = 3, .init_gold = 995_000, .daily_inc = 10_000 }, // clamp near 999,999
                .{ .co_id = 4, .init_gold = 0, .daily_inc = 3_000 },
            }) |ic| {
                _ = oracle.seedEntity(1, ic.co_id, 0, 0);
                rt.bus_write16(types.addr.active_cursor_state, 1);
                const e1 = entityPtr(entity_tbl, 1);
                rt.bus_write32(e1 +% @as(u32, @offsetOf(types.UnitEntity, "daily_income")), ic.daily_inc);

                rt.bus_write32(e1 +% @as(u32, @offsetOf(types.UnitEntity, "gold")), ic.init_gold);
                map.terrain.grantActiveArmyTurnIncomeNative();
                const ng = rt.bus_read32(e1 +% @as(u32, @offsetOf(types.UnitEntity, "gold")));

                rt.bus_write32(e1 +% @as(u32, @offsetOf(types.UnitEntity, "gold")), ic.init_gold);
                _ = oracle.runInterp(0x08025310, .{ 0, 0, 0, 0 });
                const ig = rt.bus_read32(e1 +% @as(u32, @offsetOf(types.UnitEntity, "gold")));
                try std.testing.expectEqual(ig, ng);
            }
        }
    }

    // 8. resupplyUnitAmmoNative (0x08029C1C)
    rt.bus_write16(types.addr.active_cursor_state, 1);
    for ([_]u8{ 0, 1 }) |paid| {
        for ([_]u32{ 0, 50, 50_000 }) |gold| {
            for ([_]u8{ 0, 45, 100 }) |hp| {
                for ([_]u8{ 0, 3, 8 }) |cur_ammo| {
                    const ea = entityPtr(entity_tbl, 1);
                    rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), gold);
                    rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")), 0);
                    const u = writeUnit(unit_list, 1, 3, hp, cur_ammo, 20, 0xA800); // MdTank max_ammo=8
                    const nc = unit.records.resupplyUnitAmmoNative(u, paid);
                    const nw = rt.bus_read16(u +% 4);
                    const ng = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")));
                    const ns = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")));

                    rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), gold);
                    rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")), 0);
                    _ = writeUnit(unit_list, 1, 3, hp, cur_ammo, 20, 0xA800);
                    const ic = oracle.runInterp(0x08029C1C, .{ u, paid, 0, 0 });
                    const iw = rt.bus_read16(u +% 4);
                    const ig = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")));
                    const is = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")));

                    try std.testing.expectEqual(ic, nc);
                    try std.testing.expectEqual(iw, nw);
                    try std.testing.expectEqual(ig, ng);
                    try std.testing.expectEqual(is, ns);
                }
            }
        }
    }

    // 9. resupplyUnitFuelNative (0x08029CEC)
    for ([_]u8{ 0, 1 }) |paid| {
        for ([_]u32{ 0, 15, 5_000 }) |gold| {
            for ([_]u8{ 0, 55, 100 }) |hp| {
                for ([_]u8{ 45, 50 }) |cur_fuel| {
                    const ea = entityPtr(entity_tbl, 1);
                    rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), gold);
                    rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")), 0);
                    const u = writeUnit(unit_list, 1, 3, hp, 8, cur_fuel | 0x80, 0); // MdTank max_fuel=50
                    const nc = unit.records.resupplyUnitFuelNative(u, paid);
                    const nf = rt.bus_read8(u +% 6);
                    const ng = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")));

                    rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), gold);
                    rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")), 0);
                    _ = writeUnit(unit_list, 1, 3, hp, 8, cur_fuel | 0x80, 0);
                    const ic = oracle.runInterp(0x08029CEC, .{ u, paid, 0, 0 });
                    const inf = rt.bus_read8(u +% 6);
                    const ig = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")));

                    try std.testing.expectEqual(ic, nc);
                    try std.testing.expectEqual(inf, nf);
                    try std.testing.expectEqual(ig, ng);
                }
            }
        }
    }

    // 10. repairUnitHpNative (0x08029D9C)
    for ([_]u8{ 0, 1 }) |co_en| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_en);
        for ([_]u8{ 1, 4, 6 }) |co_id| { // Andy(100%), Kanbei(120%), etc.
            _ = oracle.seedEntity(1, co_id, 0, 0);
            for ([_]u8{ 0, 1 }) |paid| {
                for ([_]u32{ 0, 1000, 50_000 }) |gold| {
                    for ([_]u16{ 0, 1, 2 }) |steps| {
                        for ([_]u8{ 0, 63, 85, 95, 100 }) |hp| {
                            const ea = entityPtr(entity_tbl, 1);
                            rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), gold);
                            rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")), 0);
                            const u = writeUnit(unit_list, 1, 5, hp, 9, 40, 0x0080); // Tank
                            const nc = unit.records.repairUnitHpNative(u, steps, paid);
                            const nw = rt.bus_read8(u +% 4);
                            const ng = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")));

                            rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), gold);
                            rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")), 0);
                            _ = writeUnit(unit_list, 1, 5, hp, 9, 40, 0x0080);
                            const ic = oracle.runInterp(0x08029D9C, .{ u, steps, paid, 0 });
                            const iw = rt.bus_read8(u +% 4);
                            const ig = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")));

                            try std.testing.expectEqual(ic, nc);
                            try std.testing.expectEqual(iw, nw);
                            try std.testing.expectEqual(ig, ng);
                        }
                    }
                }
            }
        }
    }

    // 11. resupplyTransportCargoNative (0x0802A7A4)
    const setupCargo = struct {
        fn sc(base: u32, t_type: u8, c0: u8, c1: u8) u32 {
            const tr: u32 = base +% 10 *% @as(u32, types.unit_record_stride);
            rt.bus_write8(tr, t_type);
            rt.bus_write8(tr +% 7, c0);
            rt.bus_write8(tr +% 8, c1);
            if (c0 != 0) {
                const cu0: u32 = base +% @as(u32, c0) *% @as(u32, types.unit_record_stride);
                rt.bus_write8(cu0, 2); // Mech
                rt.bus_write16(cu0 +% 4, 80 | (1 << 7));
                rt.bus_write8(cu0 +% 6, 40);
            }
            if (c1 != 0) {
                const cu1: u32 = base +% @as(u32, c1) *% @as(u32, types.unit_record_stride);
                rt.bus_write8(cu1, 3); // MdTank
                rt.bus_write16(cu1 +% 4, 55 | (4 << 7));
                rt.bus_write8(cu1 +% 6, 30);
            }
            return tr;
        }
    }.sc;

    for ([_]struct { t_type: u8, c0: u8, c1: u8 }{
        .{ .t_type = 5, .c0 = 0, .c1 = 0 },   // Tank cap 0
        .{ .t_type = 7, .c0 = 0, .c1 = 0 },   // APC empty
        .{ .t_type = 7, .c0 = 1, .c1 = 0 },   // APC cap 1 w/ Mech
        .{ .t_type = 23, .c0 = 1, .c1 = 0 },  // Lander cap 2 w/ 1 slot
        .{ .t_type = 23, .c0 = 1, .c1 = 2 },  // Lander cap 2 w/ 2 slots
        .{ .t_type = 22, .c0 = 1, .c1 = 2 },  // Cruiser cap 2 w/ 2 slots
    }) |tc| {
        const u1_addr = unit_list +% 1 *% @as(u32, types.unit_record_stride);
        const u2_addr = unit_list +% 2 *% @as(u32, types.unit_record_stride);
        var nat_c1: [types.unit_record_stride]u8 = undefined;
        var nat_c2: [types.unit_record_stride]u8 = undefined;
        var int_c1: [types.unit_record_stride]u8 = undefined;
        var int_c2: [types.unit_record_stride]u8 = undefined;

        const tr_n = setupCargo(unit_list, tc.t_type, tc.c0, tc.c1);
        const nc = unit.records.resupplyTransportCargoNative(tr_n);
        oracle.readBytes(u1_addr, &nat_c1);
        oracle.readBytes(u2_addr, &nat_c2);

        const tr_i = setupCargo(unit_list, tc.t_type, tc.c0, tc.c1);
        const ic = oracle.runInterp(0x0802A7A4, .{ tr_i, 0, 0, 0 });
        oracle.readBytes(u1_addr, &int_c1);
        oracle.readBytes(u2_addr, &int_c2);

        try std.testing.expectEqual(ic, nc);
        try std.testing.expectEqualSlices(u8, &int_c1, &nat_c1);
        try std.testing.expectEqualSlices(u8, &int_c2, &nat_c2);
    }
}

// ---------------------------------------------------------------------------
// Phase 9E — Fog of War, Vision Propagation, Forest/Reef Stealth & Submarine Detection
// ---------------------------------------------------------------------------

test "oracle 9E: Fog of War, vision propagation, forest/reef stealth & submarine detection" {
    oracle.resetWram();

    const ws = oracle.seedMapDimensions(10, 10);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);

    const entityPtr = struct {
        fn p(tbl: u32, slot: u16) u32 {
            return tbl +% @as(u32, slot) *% @as(u32, types.entity_stride);
        }
    }.p;

    const setupEntityFull = struct {
        fn s(tbl: u32, slot: u16, ctrl: u8, defeated: u16, team: u8, co_id: u8, active_pwr: u8) void {
            const ea = tbl +% @as(u32, slot) *% @as(u32, types.entity_stride);
            rt.bus_write8(ea +% @offsetOf(types.UnitEntity, "controller_type"), ctrl);
            rt.bus_write16(ea +% @offsetOf(types.UnitEntity, "defeated_flag"), defeated);
            rt.bus_write8(ea +% @offsetOf(types.UnitEntity, "team_id"), team);
            rt.bus_write8(ea +% @offsetOf(types.UnitEntity, "co_id"), co_id);
            rt.bus_write8(ea +% @offsetOf(types.UnitEntity, "active_flag"), active_pwr);
        }
    }.s;

    const setTile = struct {
        fn t(map_ws: u32, x: u32, y: u32, fog_overlay_byte: u8, vis: u8, occ_vis: u8, occ_hidden: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            const cell = @as(u32, row) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), fog_overlay_byte);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_visibility_layer_off, cell), vis);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, cell), occ_vis);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_occupancy_layer_off, cell), occ_hidden);
        }
    }.t;

    const writeUnit = struct {
        fn w(base: u32, idx: u32, utype: u8, status: u8, x: u8, y: u8) u32 {
            const u = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(u +% 0, utype);
            rt.bus_write8(u +% 1, status);
            rt.bus_write8(u +% 2, x);
            rt.bus_write8(u +% 3, y);
            return u;
        }
    }.w;

    // 1. isArmyAlive (0x08024CD0) & getArmyTeamRelation (0x0801E038)
    setupEntityFull(entity_tbl, 1, 1, 0, 1, 0, 0);
    setupEntityFull(entity_tbl, 2, 2, 0, 1, 1, 0);
    setupEntityFull(entity_tbl, 3, 2, 1, 2, 2, 0);
    setupEntityFull(entity_tbl, 4, 0, 0, 2, 3, 0);
    for ([_]u8{ 0, 1, 2, 3, 4 }) |a| {
        const na = unit.records.isArmyAliveNative(a);
        const ia: u8 = @truncate(oracle.runInterp(0x08024CD0, .{ a, 0, 0, 0 }));
        try std.testing.expectEqual(ia, na);
        for ([_]u16{ 1, 2, 3, 4 }) |b| {
            const nr = unit.records.getArmyTeamRelationNative(a, b);
            const ir: u16 = @truncate(oracle.runInterp(0x0801E038, .{ a, b, 0, 0 }));
            try std.testing.expectEqual(ir, nr);
        }
    }

    // 2. hasOtherHumanTeammate (0x0801E07C), hasMultipleHostileHumanTeams (0x0801E0E4), updateArmyFogViewerMasks (0x0801E188)
    const configs = [_][4]struct { ctrl: u8, def: u16, team: u8 }{
        // Single human vs single CPU
        .{ .{ .ctrl = 1, .def = 0, .team = 1 }, .{ .ctrl = 2, .def = 0, .team = 2 }, .{ .ctrl = 0, .def = 0, .team = 0 }, .{ .ctrl = 0, .def = 0, .team = 0 } },
        // Co-op 2 humans on team 1 vs 2 CPUs on team 2
        .{ .{ .ctrl = 1, .def = 0, .team = 1 }, .{ .ctrl = 1, .def = 0, .team = 1 }, .{ .ctrl = 2, .def = 0, .team = 2 }, .{ .ctrl = 2, .def = 0, .team = 2 } },
        // 3 hostile teams with 2 humans + 1 CPU (CPU active triggers fallback/multi-hostile check)
        .{ .{ .ctrl = 1, .def = 0, .team = 1 }, .{ .ctrl = 1, .def = 0, .team = 2 }, .{ .ctrl = 2, .def = 0, .team = 3 }, .{ .ctrl = 1, .def = 1, .team = 4 } },
        // All CPUs (neither human -> secondary fallback bit 2 set on active)
        .{ .{ .ctrl = 2, .def = 0, .team = 1 }, .{ .ctrl = 2, .def = 0, .team = 2 }, .{ .ctrl = 2, .def = 0, .team = 3 }, .{ .ctrl = 0, .def = 0, .team = 0 } },
    };
    for (configs) |cfg| {
        for (cfg, 0..) |c, i| {
            setupEntityFull(entity_tbl, @intCast(i + 1), c.ctrl, c.def, c.team, 0, 0);
        }
        for ([_]u16{ 1, 2, 3, 4 }) |active| {
            rt.bus_write16(types.addr.active_cursor_state, active);

            const nh = unit.records.hasOtherHumanTeammateNative(active);
            const ih: u8 = @truncate(oracle.runInterp(0x0801E07C, .{ active, 0, 0, 0 }));
            try std.testing.expectEqual(ih, nh);

            const nm = unit.records.hasMultipleHostileHumanTeamsNative(active);
            const im: u8 = @truncate(oracle.runInterp(0x0801E0E4, .{ active, 0, 0, 0 }));
            try std.testing.expectEqual(im, nm);

            var nat_masks: [5]u8 = undefined;
            var int_masks: [5]u8 = undefined;
            map.terrain.updateArmyFogViewerMasksNative();
            for (0..5) |s| nat_masks[s] = rt.bus_read8(entityPtr(entity_tbl, @intCast(s)) +% @offsetOf(types.UnitEntity, "flags_1c"));
            const np = rt.bus_read16(types.addr.fog_layer_primary_idx);
            const ns = rt.bus_read16(types.addr.fog_layer_secondary_idx);

            _ = oracle.runInterp(0x0801E188, .{ 0, 0, 0, 0 });
            for (0..5) |s| int_masks[s] = rt.bus_read8(entityPtr(entity_tbl, @intCast(s)) +% @offsetOf(types.UnitEntity, "flags_1c"));
            const ip = rt.bus_read16(types.addr.fog_layer_primary_idx);
            const is = rt.bus_read16(types.addr.fog_layer_secondary_idx);

            try std.testing.expectEqualSlices(u8, &int_masks, &nat_masks);
            try std.testing.expectEqual(ip, np);
            try std.testing.expectEqual(is, ns);
        }
    }

    // 3. markFogShroudedDiamondOnReachGrid (0x0801E378) & markUnitFogAttackRange (0x0801E5F8)
    const reach_buf = ws +% 0x5600;
    for (0..10) |y| {
        rt.bus_write32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2), reach_buf +% @as(u32, @intCast(y)) * 10);
    }
    for (0..10) |y| {
        for (0..10) |x| {
            const vis: u8 = if (((x +% y) & 1) == 0) 0 else 1;
            setTile(ws, @intCast(x), @intCast(y), 0x01, vis, 0, 0);
        }
    }
    var nat_reach: [100]u8 = undefined;
    var int_reach: [100]u8 = undefined;
    pathfinding.fillMapByteLayerNative(reach_buf, 0xFF);
    map.terrain.markFogShroudedDiamondOnReachGridNative(4, 4, 3, 2);
    oracle.readBytes(reach_buf, &nat_reach);
    pathfinding.fillMapByteLayerNative(reach_buf, 0xFF);
    _ = oracle.runInterp(0x0801E378, .{ 4, 4, 3, 2 });
    oracle.readBytes(reach_buf, &int_reach);
    try std.testing.expectEqualSlices(u8, &int_reach, &nat_reach);

    // markUnitFogAttackRange across direct Tank(5), indirect Rockets(11) w/ Grit(CO 2) power on/off
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
    for ([_]u8{ 5, 11 }) |utype| {
        for ([_]u8{ 0, 1 }) |pwr| {
            setupEntityFull(entity_tbl, 1, 1, 0, 1, 2, pwr);
            const u = writeUnit(unit_list, 1, utype, 0, 1, 2);
            pathfinding.fillMapByteLayerNative(reach_buf, 0xFF);
            map.terrain.markUnitFogAttackRangeNative(1, 2, u);
            oracle.readBytes(reach_buf, &nat_reach);

            pathfinding.fillMapByteLayerNative(reach_buf, 0xFF);
            _ = oracle.runInterp(0x0801E5F8, .{ 1, 2, u, 0 });
            oracle.readBytes(reach_buf, &int_reach);
            try std.testing.expectEqualSlices(u8, &int_reach, &nat_reach);
        }
    }

    // 4. isAlliedSpotterAtTile (0x08023D54), isTileVisibleInFog (0x0801E7D8), isSubmergedUnitVisible (0x08023DD0)
    setupEntityFull(entity_tbl, 1, 1, 0, 1, 7, 0); // Sonja
    setupEntityFull(entity_tbl, 2, 1, 0, 2, 0, 0); // Enemy Andy
    setupEntityFull(entity_tbl, 3, 1, 0, 1, 1, 0); // Allied Max
    rt.bus_write16(types.addr.active_cursor_state, 1);
    _ = writeUnit(unit_list, 2, 1, 0, 4, 4); // Army 1 visible spotter
    _ = writeUnit(unit_list, 3, 1, types.UnitRecord.status_spotted_mask, 4, 5); // Army 1 stealth-spotted
    _ = writeUnit(unit_list, 4, 1, 0, 4, 6); // Army 1 unspotted cloaked
    _ = writeUnit(unit_list, 130, 16, 0, 2, 2); // Army 3 air Fighter overhead
    _ = writeUnit(unit_list, 66, 24, types.UnitRecord.status_submerged_mask, 6, 6); // Enemy submerged Sub
    _ = writeUnit(unit_list, 67, 24, 0, 7, 6); // Enemy surfaced Sub
    _ = writeUnit(unit_list, 5, 24, types.UnitRecord.status_submerged_mask, 8, 6); // Allied submerged Sub
    _ = writeUnit(unit_list, 68, 24, types.UnitRecord.status_submerged_mask, 5, 4); // Enemy submerged Sub adjacent to spotter (4,4)

    setTile(ws, 4, 4, 0x01, 1, 2, 2);
    setTile(ws, 4, 5, 0x04, 1, 0, 3);
    setTile(ws, 4, 6, 0x04, 1, 0, 4);
    setTile(ws, 2, 2, 0x04, 1, 130, 130); // Air unit over Forest
    setTile(ws, 5, 5, 0x04, 1, 0, 0);     // Empty Forest next to spotted (4,5)
    setTile(ws, 7, 7, 0x13, 1, 0, 0);     // Isolated Reef
    setTile(ws, 6, 6, 0x2F, 1, 66, 66);   // Owned(1) port? bit 0x20 == army 1 port tile!
    setTile(ws, 8, 8, 0x0F, 0, 0, 0);     // Fogged sea

    for ([_]u8{ 0, 1 }) |fog_on| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, fog_on);
        for ([_]u8{ 0, 1 }) |pwr| { // Sonja power 1 pierces hiding!
            setupEntityFull(entity_tbl, 1, 1, 0, 1, 7, pwr);
            for ([_][2]i16{ .{ 4, 4 }, .{ 4, 5 }, .{ 4, 6 }, .{ 2, 2 }, .{ 5, 5 }, .{ 7, 7 }, .{ 8, 8 } }) |pt| {
                const ns = map.terrain.isAlliedSpotterAtTileNative(pt[0], pt[1]);
                const is: u8 = @truncate(oracle.runInterp(0x08023D54, .{ @bitCast(@as(i32, pt[0])), @bitCast(@as(i32, pt[1])), 0, 0 }));
                try std.testing.expectEqual(is, ns);

                const nv = map.terrain.isTileVisibleInFogNative(1, @intCast(pt[0]), @intCast(pt[1]));
                const iv: u8 = @truncate(oracle.runInterp(0x0801E7D8, .{ 1, @intCast(pt[0]), @intCast(pt[1]), 0 }));
                try std.testing.expectEqual(iv, nv);
            }
        }
    }

    // Also test non-piercing port tile vs neutral sea tile for isSubmergedUnitVisible
    setTile(ws, 6, 6, 0x0F, 1, 66, 66); // Neutral sea
    _ = writeUnit(unit_list, 69, 24, types.UnitRecord.status_submerged_mask, 6, 7);
    setTile(ws, 6, 7, 0x29, 1, 69, 69); // Army 1 (0x20) owned Port (0x09)
    for ([_]u16{ 0, 5, 66, 67, 68, 69 }) |uidx| {
        const nsub = map.terrain.isSubmergedUnitVisibleNative(uidx);
        const isub: u8 = @truncate(oracle.runInterp(0x08023DD0, .{ uidx, 0, 0, 0 }));
        try std.testing.expectEqual(isub, nsub);
    }

    // 5. addVisionDiamondToFogLayer (0x0801E948), applyArmyVisionDiamond (0x0801EB68),
    //    applyUnitVision (0x0801EC90), rebuildArmyFogVision (0x0801EE60), rebuildAllFogLayers (0x0801EF60)
    rt.bus_write16(types.addr.fog_layer_primary_idx, 0);
    rt.bus_write16(types.addr.fog_layer_secondary_idx, 1);
    const p_buf = types.MapWorkspace.fogLayerAddr(ws, 0);
    const s_buf = types.MapWorkspace.fogLayerAddr(ws, 1);

    // Clear all unit slots & set deterministic terrain grid with Forest(4), Mountain(3), Reef(0x13), and owned properties
    @memset(@as([*]u8, @ptrFromInt(@intFromPtr(rt.ewram.?) + (unit_list - 0x0200_0000)))[0 .. 256 * types.unit_record_stride], 0);
    for (0..10) |y| {
        for (0..10) |x| {
            var ov: u8 = 0x01; // Plains
            if (x == 3 and y == 3) ov = 0x03; // Mountain
            if (x == 5 and y == 3) ov = 0x04; // Forest
            if (x == 3 and y == 6) ov = 0x13; // Reef
            if (x == 1 and y == 1) ov = 0x26; // Army 1 City
            if (x == 8 and y == 8) ov = 0x47; // Army 2 Base
            setTile(ws, @intCast(x), @intCast(y), ov, 1, 0, 0);
        }
    }
    // Overhead air unit on Forest tile (5, 3) -> visible through fog diamond!
    _ = writeUnit(unit_list, 10, 16, 0, 5, 3);
    setTile(ws, 5, 3, 0x04, 1, 10, 10);

    var nat_fog: [2 * 0x508]u8 = undefined;
    var int_fog: [2 * 0x508]u8 = undefined;

    // Test addVisionDiamondToFogLayerNative radius=0 and radius=3 with delta +1 & -1 (0xFF), Sonja pwr 0 & 1
    for ([_]u8{ 0, 1 }) |pwr| {
        setupEntityFull(entity_tbl, 1, 1, 0, 1, 7, pwr);
        for ([_]i16{ 0, 3 }) |rad| {
            for ([_]u8{ 1, 0xFF }) |delta| {
                pathfinding.fillMapByteLayerNative(p_buf, 0);
                map.terrain.addVisionDiamondToFogLayerNative(3, 3, rad, p_buf, delta, 1);
                oracle.readBytes(p_buf, nat_fog[0..100]);

                pathfinding.fillMapByteLayerNative(p_buf, 0);
                _ = oracle.runInterpStack(
                    0x0801E948,
                    .{ 3, 3, @bitCast(@as(i32, rad)), p_buf },
                    &.{ delta, 1 },
                );
                oracle.readBytes(p_buf, int_fog[0..100]);
                try std.testing.expectEqualSlices(u8, int_fog[0..100], nat_fog[0..100]);
            }
        }
    }

    // Test applyArmyVisionDiamondNative across flags_1c = 0, 1, 2, 3
    for ([_]u8{ 0, 1, 2, 3 }) |vmask| {
        rt.bus_write8(entityPtr(entity_tbl, 1) +% @offsetOf(types.UnitEntity, "flags_1c"), vmask);
        pathfinding.fillMapByteLayerNative(p_buf, 0);
        pathfinding.fillMapByteLayerNative(s_buf, 0);
        map.terrain.applyArmyVisionDiamondNative(4, 4, 2, 1, 1);
        oracle.readBytes(p_buf, nat_fog[0..100]);
        oracle.readBytes(s_buf, nat_fog[0x508 .. 0x508 + 100]);

        pathfinding.fillMapByteLayerNative(p_buf, 0);
        pathfinding.fillMapByteLayerNative(s_buf, 0);
        _ = oracle.runInterpStack(0x0801EB68, .{ 4, 4, 2, 1 }, &.{1});
        oracle.readBytes(p_buf, int_fog[0..100]);
        oracle.readBytes(s_buf, int_fog[0x508 .. 0x508 + 100]);
        try std.testing.expectEqualSlices(u8, int_fog[0..100], nat_fog[0..100]);
        try std.testing.expectEqualSlices(u8, int_fog[0x508 .. 0x508 + 100], nat_fog[0x508 .. 0x508 + 100]);
    }

    // Test applyUnitVisionNative across Clear/Rain(weather=2), Infantry on Mountain, Artillery, hidden unit, Sonja
    _ = writeUnit(unit_list, 1, 1, 0, 3, 3); // Infantry on Mountain (+3)
    _ = writeUnit(unit_list, 2, 10, 0, 2, 5); // Artillery base_v=1
    _ = writeUnit(unit_list, 3, 1, types.UnitRecord.status_hidden_mask, 4, 4); // Hidden (skipped!)
    _ = writeUnit(unit_list, 65, 6, 0, 7, 7); // Army 2 Recon base_v=5
    rt.bus_write8(entityPtr(entity_tbl, 1) +% @offsetOf(types.UnitEntity, "flags_1c"), 1);
    rt.bus_write8(entityPtr(entity_tbl, 2) +% @offsetOf(types.UnitEntity, "flags_1c"), 2);
    for ([_]u8{ 0, 2 }) |weather| { // 0=Clear, 2=Rain
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, weather);
        for ([_]u8{ 1, 2, 3, 65 }) |uidx| {
            pathfinding.fillMapByteLayerNative(p_buf, 0);
            pathfinding.fillMapByteLayerNative(s_buf, 0);
            map.terrain.applyUnitVisionNative(uidx, 1);
            oracle.readBytes(p_buf, nat_fog[0..100]);
            oracle.readBytes(s_buf, nat_fog[0x508 .. 0x508 + 100]);

            pathfinding.fillMapByteLayerNative(p_buf, 0);
            pathfinding.fillMapByteLayerNative(s_buf, 0);
            _ = oracle.runInterp(0x0801EC90, .{ uidx, 1, 0, 0 });
            oracle.readBytes(p_buf, int_fog[0..100]);
            oracle.readBytes(s_buf, int_fog[0x508 .. 0x508 + 100]);
            try std.testing.expectEqualSlices(u8, int_fog[0..100], nat_fog[0..100]);
            try std.testing.expectEqualSlices(u8, int_fog[0x508 .. 0x508 + 100], nat_fog[0x508 .. 0x508 + 100]);
        }
    }

    // Test rebuildArmyFogVisionNative (0x0801EE60) & rebuildAllFogLayersNative (0x0801EF60)
    // Put a unit in slot 50 of Army 1 (index 50) to verify 0..=50 loop bound!
    _ = writeUnit(unit_list, 50, 6, 0, 9, 1);
    setupEntityFull(entity_tbl, 1, 1, 0, 1, 7, 0);
    setupEntityFull(entity_tbl, 2, 2, 0, 2, 0, 0);
    setupEntityFull(entity_tbl, 3, 0, 0, 3, 0, 0);
    setupEntityFull(entity_tbl, 4, 0, 0, 4, 0, 0);
    rt.bus_write8(entityPtr(entity_tbl, 1) +% @offsetOf(types.UnitEntity, "flags_1c"), 1);
    rt.bus_write8(entityPtr(entity_tbl, 2) +% @offsetOf(types.UnitEntity, "flags_1c"), 2);

    pathfinding.fillMapByteLayerNative(p_buf, 0);
    pathfinding.fillMapByteLayerNative(s_buf, 0);
    map.terrain.rebuildArmyFogVisionNative(1);
    oracle.readBytes(p_buf, nat_fog[0..100]);
    pathfinding.fillMapByteLayerNative(p_buf, 0);
    pathfinding.fillMapByteLayerNative(s_buf, 0);
    _ = oracle.runInterp(0x0801EE60, .{ 1, 0, 0, 0 });
    oracle.readBytes(p_buf, int_fog[0..100]);
    try std.testing.expectEqualSlices(u8, int_fog[0..100], nat_fog[0..100]);

    // Test rebuildAllFogLayers across fog OFF/ON and active = Human(1) / CPU(2)
    for ([_]u8{ 0, 1 }) |fog_on| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, fog_on);
        for ([_]u16{ 1, 2 }) |active| {
            rt.bus_write16(types.addr.active_cursor_state, active);
            map.terrain.updateArmyFogViewerMasksNative();

            map.terrain.rebuildAllFogLayersNative();
            oracle.readBytes(p_buf, nat_fog[0..100]);
            oracle.readBytes(s_buf, nat_fog[0x508 .. 0x508 + 100]);

            _ = oracle.runInterp(0x0801EF60, .{ 0, 0, 0, 0 });
            oracle.readBytes(p_buf, int_fog[0..100]);
            oracle.readBytes(s_buf, int_fog[0x508 .. 0x508 + 100]);

            try std.testing.expectEqualSlices(u8, int_fog[0..100], nat_fog[0..100]);
            try std.testing.expectEqualSlices(u8, int_fog[0x508 .. 0x508 + 100], nat_fog[0x508 .. 0x508 + 100]);
        }
    }
}

// ---------------------------------------------------------------------------
// Phase 9F — Unit Action Execution & CO Powers
// ---------------------------------------------------------------------------

test "oracle 9F: CO powers, army status, unload/load/capture/prod predicates, unload & join" {
    oracle.resetWram();

    const ws = oracle.seedMapDimensions(10, 10);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);

    const setTile = struct {
        fn s(map_ws: u32, x: u16, y: u16, ov: u8, u_occ: u8, occ: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            const cell = @as(u32, row) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, cell), u_occ);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_occupancy_layer_off, cell), occ);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), ov);
        }
    }.s;

    const entityPtr = struct {
        fn e(tbl: u32, slot: u32) u32 {
            return tbl +% slot *% @as(u32, types.entity_stride);
        }
    }.e;

    const writeFullUnit = struct {
        fn w(base: u32, idx: u32, utype: u8, status: u8, x: u8, y: u8, hp: u8, ammo: u8, state_f: u8, fuel: u8, cargo0: u8, cargo1: u8) u32 {
            const p: u32 = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(p +% 0, utype);
            rt.bus_write8(p +% 1, status);
            rt.bus_write8(p +% 2, x);
            rt.bus_write8(p +% 3, y);
            const word: u16 = (@as(u16, hp & 0x7F)) | ((@as(u16, ammo & 0x0F)) << 7) | ((@as(u16, state_f) & 0xF8) << 8);
            rt.bus_write16(p +% 4, word);
            rt.bus_write8(p +% 5, state_f);
            rt.bus_write8(p +% 6, fuel);
            rt.bus_write8(p +% 7, cargo0);
            rt.bus_write8(p +% 8, cargo1);
            return p;
        }
    }.w;

    const seedEntity9F = struct {
        fn s(tbl: u32, slot: u32, ctrl: u8, co_id: u8, active: u8, meter: i32, used: u8, c25: u8, team_id: u8, ally_mask: u8, team_bit: u8) u32 {
            const ea = tbl +% slot *% @as(u32, types.entity_stride);
            rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), 12_345);
            rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "controller_type")), ctrl);
            rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "co_id")), co_id);
            rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "active_flag")), active);
            rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "funds")), @bitCast(meter));
            rt.bus_write8(ea +% types.UnitEntity.co_power_used_off, used);
            rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "counter25")), c25);
            rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "team_id")), team_id);
            rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "ally_mask")), ally_mask);
            rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")), team_bit);
            rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "hq_x")), 1);
            return ea;
        }
    }.s;

    // 1. addCoPowerMeter (0x0801BF68) & tryActivateCoPower (0x0801C0A4)
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
    for ([_]u8{ 0, 1 }) |pwr_on| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_powers_enabled_off, pwr_on);
        for ([_]u8{ 0, 1 }) |active| {
            for ([_]i32{ -10, 0, 45_000, 100_000 }) |init_m| {
                const ea = seedEntity9F(entity_tbl, 1, 1, 0, active, init_m, 0, 2, 0, 1, 1);
                co.addCoPowerMeterNative(1, 25_000);
                const nm: i32 = @bitCast(rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "funds"))));

                _ = seedEntity9F(entity_tbl, 1, 1, 0, active, init_m, 0, 2, 0, 1, 1);
                _ = oracle.runInterp(0x0801BF68, .{ 1, 25_000, 0, 0 });
                const im: i32 = @bitCast(rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "funds"))));
                try std.testing.expectEqual(im, nm);
            }
        }
    }

    for ([_]u8{ 0, 1 }) |used| {
        for ([_]i32{ 0, 49_999, 50_000, 120_000 }) |meter| {
            const ea = seedEntity9F(entity_tbl, 1, 1, 0, 0, meter, used, 0, 0, 1, 1);
            const nret = co.tryActivateCoPowerNative(1);
            const nused = rt.bus_read8(ea +% types.UnitEntity.co_power_used_off);

            _ = seedEntity9F(entity_tbl, 1, 1, 0, 0, meter, used, 0, 0, 1, 1);
            const iret: u8 = @truncate(oracle.runInterp(0x0801C0A4, .{ 1, 0, 0, 0 }));
            const iused = rt.bus_read8(ea +% types.UnitEntity.co_power_used_off);
            try std.testing.expectEqual(iret, nret);
            try std.testing.expectEqual(iused, nused);
        }
    }

    // 2. applyCoPowerHealUnit (0x0801C264) across Andy (co_id=0) & Nell (co_id=11) with CoPower off/on
    rt.bus_write16(types.addr.active_cursor_state, 1);
    for ([_]u8{ 0, 1 }) |co_en| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_en);
        for ([_]u8{ 0, 1 }) |active| {
            const ea = seedEntity9F(entity_tbl, 1, 1, 0, active, 0, 0, 0, 0, 1, 1);
            const uh = writeFullUnit(unit_list, 1, 3, 0, 2, 2, 43, 4, 0, 20, 0, 0);
            rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), 500);
            co.applyCoPowerHealUnitNative(uh);
            const n_hp = rt.bus_read16(uh +% 4);
            const n_gold = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")));

            _ = seedEntity9F(entity_tbl, 1, 1, 0, active, 0, 0, 0, 0, 1, 1);
            _ = writeFullUnit(unit_list, 1, 3, 0, 2, 2, 43, 4, 0, 20, 0, 0);
            rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), 500);
            _ = oracle.runInterp(0x0801C264, .{ uh, 0, 0, 0 });
            const i_hp = rt.bus_read16(uh +% 4);
            const i_gold = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")));
            try std.testing.expectEqual(i_hp, n_hp);
            try std.testing.expectEqual(i_gold, n_gold);
            try std.testing.expectEqual(@as(u32, 500), n_gold);
        }
    }

    // 3. findFirstHumanArmy (0x08025540), reviveAlliedDefeatedArmies (0x08025564), clearArmyProductionFlags (0x080255C4)
    const ctrl_cases = [_][4]u8{
        .{ 2, 2, 2, 0 },
        .{ 2, 1, 2, 0 },
        .{ 1, 2, 1, 0 },
        .{ 0, 0, 2, 1 },
    };
    for (ctrl_cases) |cc| {
        for (0..4) |idx| {
            _ = seedEntity9F(entity_tbl, @intCast(idx + 1), cc[idx], 0, 0, 0, 0, 0, 0, 1, 1);
        }
        try std.testing.expectEqual(
            @as(u8, @truncate(oracle.runInterp(0x08025540, .{ 0, 0, 0, 0 }))),
            unit.records.findFirstHumanArmyNative(),
        );
    }

    // reviveAlliedDefeatedArmies: Army 1 alive (team 0), Army 3 defeated (team 0), Army 2 dead (team 1), Army 4 defeated (team 1)
    const setupRevive = struct {
        fn s(tbl: u32) void {
            const configs = [_]struct { slot: u32, ctrl: u8, team: u8, ally: u8, tbit: u8, hqx: u8, def: u16 }{
                .{ .slot = 1, .ctrl = 1, .team = 0, .ally = 0x5, .tbit = 0x1, .hqx = 1, .def = 0 },
                .{ .slot = 2, .ctrl = 2, .team = 1, .ally = 0xA, .tbit = 0x2, .hqx = 0xFF, .def = 1 },
                .{ .slot = 3, .ctrl = 2, .team = 0, .ally = 0x5, .tbit = 0x4, .hqx = 0xFF, .def = 1 },
                .{ .slot = 4, .ctrl = 2, .team = 1, .ally = 0xA, .tbit = 0x8, .hqx = 0xFF, .def = 1 },
            };
            for (configs) |c| {
                const ea = tbl +% c.slot *% @as(u32, types.entity_stride);
                rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "controller_type")), c.ctrl);
                rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "team_id")), c.team);
                rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "ally_mask")), c.ally);
                rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")), c.tbit);
                rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "hq_x")), c.hqx);
                rt.bus_write16(ea +% types.UnitEntity.defeated_flag_off, c.def);
            }
        }
    }.s;
    setupRevive(entity_tbl);
    rt.bus_write8(types.addr.army_alive_table +% 1, 1);
    rt.bus_write8(types.addr.army_alive_table +% 2, 0);
    rt.bus_write8(types.addr.army_alive_table +% 3, 0);
    rt.bus_write8(types.addr.army_alive_table +% 4, 0);
    unit.records.reviveAlliedDefeatedArmiesNative();
    var nat_rev: [4]u16 = undefined;
    for (0..4) |i| nat_rev[i] = rt.bus_read16(entityPtr(entity_tbl, @intCast(i + 1)) +% types.UnitEntity.defeated_flag_off);

    setupRevive(entity_tbl);
    _ = oracle.runInterp(0x08025564, .{ 0, 0, 0, 0 });
    for (0..4) |i| {
        const irev = rt.bus_read16(entityPtr(entity_tbl, @intCast(i + 1)) +% types.UnitEntity.defeated_flag_off);
        try std.testing.expectEqual(irev, nat_rev[i]);
    }
    try std.testing.expectEqual(@as(u16, 0), nat_rev[2]); // Army 3 revived
    try std.testing.expectEqual(@as(u16, 1), nat_rev[3]); // Army 4 remains defeated

    // clearArmyProductionFlags (0x080255C4)
    for (0..0x20) |k| rt.bus_write8(entityPtr(entity_tbl, 1) +% types.UnitEntity.prod_flags_base_off +% @as(u32, @intCast(k)), 0xAA);
    unit.records.clearArmyProductionFlagsNative(1);
    var nat_pf: [0x20]u8 = undefined;
    oracle.readBytes(entityPtr(entity_tbl, 1) +% types.UnitEntity.prod_flags_base_off, &nat_pf);

    for (0..0x20) |k| rt.bus_write8(entityPtr(entity_tbl, 1) +% types.UnitEntity.prod_flags_base_off +% @as(u32, @intCast(k)), 0xAA);
    _ = oracle.runInterp(0x080255C4, .{ 1, 0, 0, 0 });
    var int_pf: [0x20]u8 = undefined;
    oracle.readBytes(entityPtr(entity_tbl, 1) +% types.UnitEntity.prod_flags_base_off, &int_pf);
    try std.testing.expectEqualSlices(u8, &int_pf, &nat_pf);

    // 4. Unload / Load / Capture / Production predicates (0x080255EC, 0x0802566C, 0x08025944, 0x080259C4, 0x08025A34, 0x08025AA4, 0x08025B68, 0x08025C18)
    for (0..10) |y| {
        for (0..10) |x| setTile(ws, @intCast(x), @intCast(y), 0x01, 0, 0);
    }
    setTile(ws, 0, 0, 0x01, 0, 0);          // Plains (empty)
    setTile(ws, 1, 0, 0x0F, 0, 0);          // Sea (impassable for Infantry, ok for Lander)
    setTile(ws, 2, 0, 0x06, 2, 2);          // Neutral City occupied by unit 2
    setTile(ws, 1, 1, 0x2F, 0, 0);          // Sea/Shore tile near transport
    setTile(ws, 2, 1, (2 << 5) | 0x0A, 0, 0); // Army 2 Base
    setTile(ws, 3, 1, (1 << 5) | 0x0B, 0, 0); // Army 1 Airport
    setTile(ws, 4, 1, (1 << 5) | 0x0E, 0, 0); // Army 1 Port
    setTile(ws, 5, 1, (1 << 5) | 0x06, 0, 0); // Army 1 City

    // APC (type 12) at (1,2) with Infantry (type 1, slot 2) and Mech (type 2, slot 3); Lander (type 20) at (3,3) on Shoal (0x10)
    const inf2 = writeFullUnit(unit_list, 2, 1, 0, 2, 0, 80, 9, 0, 99, 0, 0);
    _ = writeFullUnit(unit_list, 3, 2, 0, 2, 0, 70, 3, 0, 70, 0, 0);
    const apc4 = writeFullUnit(unit_list, 4, 12, 0x10, 2, 2, 100, 0, 0, 70, 2, 3);
    const lnd5 = writeFullUnit(unit_list, 5, 20, 0x10, 4, 4, 100, 0, 0, 99, 2, 0);
    _ = seedEntity9F(entity_tbl, 1, 1, 0, 0, 0, 0, 0, 0, 0x1, 0x1);
    _ = seedEntity9F(entity_tbl, 2, 2, 0, 0, 0, 0, 0, 1, 0x2, 0x2);

    // Test canUnloadCargoAtTileNative & getCargoUnloadDirectionMaskNative around bounds/occupied/sea/plains
    for ([_][3]i32{ .{ -1, 0, 1 }, .{ 0, -1, 1 }, .{ 10, 0, 1 }, .{ 0, 10, 1 }, .{ 0, 0, 1 }, .{ 1, 0, 1 }, .{ 2, 0, 1 }, .{ 1, 0, 20 } }) |c| {
        const nu = map.terrain.canUnloadCargoAtTileNative(@intCast(c[0]), @intCast(c[1]), @intCast(c[2]));
        const iu: u8 = @truncate(oracle.runInterp(0x080255EC, .{ @bitCast(c[0]), @bitCast(c[1]), @intCast(c[2]), 0 }));
        try std.testing.expectEqual(iu, nu);
    }
    for ([_][3]i32{ .{ 0, 0, 0 }, .{ 0, 0, 2 }, .{ 2, 1, 2 }, .{ 1, 1, 2 }, .{ 9, 9, 3 } }) |m| {
        const nm = map.terrain.getCargoUnloadDirectionMaskNative(@intCast(m[0]), @intCast(m[1]), @intCast(m[2]));
        const im: u8 = @truncate(oracle.runInterp(0x0802566C, .{ @bitCast(m[0]), @bitCast(m[1]), @intCast(m[2]), 0 }));
        try std.testing.expectEqual(im, nm);
    }

    // canTransportUnloadAnyCargo / Slot0 / Slot1 on APC (Plains (2,2), Sea (1,1)) & Lander (Shoal 0x10 vs Sea 0x0F)
    setTile(ws, 4, 4, 0x10, 0, 0); // Shoal
    setTile(ws, 5, 5, 0x0F, 0, 0); // Deep sea (Lander cannot unload on deep sea!)
    for ([_]struct { ptr: u32, x: i16, y: i16 }{
        .{ .ptr = apc4, .x = 2, .y = 2 },
        .{ .ptr = apc4, .x = 1, .y = 1 },
        .{ .ptr = lnd5, .x = 4, .y = 4 },
        .{ .ptr = lnd5, .x = 5, .y = 5 },
    }) |tc| {
        try std.testing.expectEqual(
            @as(u8, @truncate(oracle.runInterp(0x08025944, .{ tc.ptr, @bitCast(@as(i32, tc.x)), @bitCast(@as(i32, tc.y)), 0 }))),
            map.terrain.canTransportUnloadAnyCargoNative(tc.ptr, tc.x, tc.y),
        );
        try std.testing.expectEqual(
            @as(u8, @truncate(oracle.runInterp(0x080259C4, .{ tc.ptr, @bitCast(@as(i32, tc.x)), @bitCast(@as(i32, tc.y)), 0 }))),
            map.terrain.canTransportUnloadSlot0Native(tc.ptr, tc.x, tc.y),
        );
        try std.testing.expectEqual(
            @as(u8, @truncate(oracle.runInterp(0x08025A34, .{ tc.ptr, @bitCast(@as(i32, tc.x)), @bitCast(@as(i32, tc.y)), 0 }))),
            map.terrain.canTransportUnloadSlot1Native(tc.ptr, tc.x, tc.y),
        );
    }

    // canActiveUnitLoadAtTile (0x08025AA4)
    rt.bus_write8(types.addr.selected_unit_idx, 2);
    rt.bus_write32(types.addr.active_unit_ptr, inf2);
    setTile(ws, 2, 2, 0x01, 4, 4); // Army 1 APC (can load Inf)
    setTile(ws, 4, 4, 0x10, 5, 5); // Army 1 Lander on Shoal
    setTile(ws, 5, 5, 0x0F, 5, 5); // Lander index at (5,5) on deep Sea
    const enemy_apc = writeFullUnit(unit_list, 65, 12, 0, 6, 6, 100, 0, 0, 70, 0, 0);
    _ = enemy_apc;
    setTile(ws, 6, 6, 0x01, 65, 65);
    for ([_][2]i16{ .{ 0, 0 }, .{ 2, 2 }, .{ 4, 4 }, .{ 5, 5 }, .{ 6, 6 } }) |pt| {
        const nl = map.terrain.canActiveUnitLoadAtTileNative(pt[0], pt[1]);
        const il: u8 = @truncate(oracle.runInterp(0x08025AA4, .{ @bitCast(@as(i32, pt[0])), @bitCast(@as(i32, pt[1])), 0, 0 }));
        try std.testing.expectEqual(il, nl);
    }

    // canActiveUnitCaptureTile (0x08025B68) & isOwnedProductionFacilityAtTile (0x08025C18)
    rt.bus_write16(types.addr.active_army_owner_mask, 0x20); // Army 1 mask (1 << 5)
    for ([_]u8{ 0x01, 0x06, 0x08, 0x0A, 0x0B, 0x0E, 0x11, 0x12, 0x13 }) |tid| {
        for ([_]u8{ 0x00, 0x20, 0x40 }) |owner| {
            setTile(ws, 7, 7, owner | tid, 0, 0);
            try std.testing.expectEqual(
                @as(u8, @truncate(oracle.runInterp(0x08025B68, .{ 7, 7, 0, 0 }))),
                map.terrain.canActiveUnitCaptureTileNative(7, 7),
            );
            try std.testing.expectEqual(
                @as(u8, @truncate(oracle.runInterp(0x08025C18, .{ 7, 7, 0, 0 }))),
                map.terrain.isOwnedProductionFacilityAtTileNative(7, 7),
            );
        }
    }

    // 5. unloadCargoSlot (0x08026400) — slot 0 compacts slot 1, slot 1 clears carried, empty transport clears bit 0x10
    rt.bus_write32(types.addr.active_unit_ptr, apc4);
    rt.bus_write16(types.addr.unit_move_target, 3);
    rt.bus_write16(types.addr.unit_move_target +% 2, 4);
    for ([_]i16{ 0, 1 }) |slot_i| {
        for (0..4) |dir| {
            rt.bus_write16(types.addr.unload_dir_idx, @intCast(dir));
            _ = writeFullUnit(unit_list, 2, 1, 0x0A, 2, 2, 80, 9, 0, 99, 0, 0);
            _ = writeFullUnit(unit_list, 3, 2, 0x0A, 2, 2, 70, 3, 0, 70, 0, 0);
            _ = writeFullUnit(unit_list, 4, 12, 0x10, 3, 4, 100, 0, 0, 70, 2, 3);
            unit.records.unloadCargoSlotNative(slot_i);
            var n_units: [16 * types.unit_record_stride]u8 = undefined;
            oracle.readBytes(unit_list, &n_units);

            _ = writeFullUnit(unit_list, 2, 1, 0x0A, 2, 2, 80, 9, 0, 99, 0, 0);
            _ = writeFullUnit(unit_list, 3, 2, 0x0A, 2, 2, 70, 3, 0, 70, 0, 0);
            _ = writeFullUnit(unit_list, 4, 12, 0x10, 3, 4, 100, 0, 0, 70, 2, 3);
            _ = oracle.runInterp(0x08026400, .{ @bitCast(@as(i32, slot_i)), 0, 0, 0 });
            var i_units: [16 * types.unit_record_stride]u8 = undefined;
            oracle.readBytes(unit_list, &i_units);
            try std.testing.expectEqualSlices(u8, &i_units, &n_units);
        }
    }

    // Single cargo unload clears 0x10 flag on transport
    rt.bus_write16(types.addr.unload_dir_idx, 1);
    _ = writeFullUnit(unit_list, 2, 1, 0x08, 2, 2, 80, 9, 0, 99, 0, 0);
    _ = writeFullUnit(unit_list, 4, 12, 0x10, 3, 4, 100, 0, 0, 70, 2, 0);
    unit.records.unloadCargoSlotNative(0);
    try std.testing.expectEqual(@as(u8, 0), rt.bus_read8(apc4 +% 1) & 0x10);
    try std.testing.expectEqual(@as(u8, 4), rt.bus_read8(inf2 +% 2));

    // 6. executeUnitJoin (0x0802649C) — HP <= 10 & HP > 10 with refund, fuel burn/cap, ammo cap, sub bit7 merge
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write16(types.addr.unit_move_target, 5);
    rt.bus_write16(types.addr.unit_move_target +% 2, 6);
    for ([_]struct { skip_f: u8, hp_a: u8, hp_t: u8, fuel_a: u8, fuel_t: u8 }{
        .{ .skip_f = 0, .hp_a = 35, .hp_t = 42, .fuel_a = 10, .fuel_t = 12 },        // HP <= 10 + fuel burn
        .{ .skip_f = 1, .hp_a = 80, .hp_t = 65, .fuel_a = 0x80 | 55, .fuel_t = 40 }, // HP > 10 refund + submerged bit7 merge + fuel clamp
        .{ .skip_f = 0, .hp_a = 0, .hp_t = 50, .fuel_a = 20, .fuel_t = 0x80 | 5 },   // target bit7 inherited
    }) |jc| {
        const setupJoin = struct {
            fn s(tbl: u32, ubase: u32, map_ws: u32, skip_f: u8, hp_a: u8, hp_t: u8, fuel_a: u8, fuel_t: u8) u32 {
                const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, 6));
                rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_occupancy_layer_off, @as(u32, row) +% 5), 6);
                const ea = tbl +% 1 *% @as(u32, types.entity_stride);
                rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), 2_000);
                rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "co_id")), 0);
                rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "active_flag")), 0);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, skip_f);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, 0);
                rt.bus_write8(types.addr.move_fuel_cost, 3);
                rt.bus_write16(types.addr.unit_move_origin, 0);
                rt.bus_write16(types.addr.unit_move_origin +% 2, 0);
                const p: u32 = ubase +% 6 *% @as(u32, types.unit_record_stride);
                const pa: u32 = ubase +% 7 *% @as(u32, types.unit_record_stride);
                // Submarine (type 24): max_ammo=6, max_fuel=60
                rt.bus_write8(p +% 0, 24);
                rt.bus_write8(p +% 1, 0);
                rt.bus_write16(p +% 4, (@as(u16, hp_t & 0x7F)) | (4 << 7) | (0x5 << 11));
                rt.bus_write8(p +% 6, fuel_t);
                rt.bus_write8(pa +% 0, 24);
                rt.bus_write8(pa +% 1, 0);
                rt.bus_write16(pa +% 4, (@as(u16, hp_a & 0x7F)) | (4 << 7) | (0x3 << 11));
                rt.bus_write8(pa +% 6, fuel_a);
                rt.bus_write32(types.addr.active_unit_ptr, pa);
                return pa;
            }
        }.s;

        const pa_nat = setupJoin(entity_tbl, unit_list, ws, jc.skip_f, jc.hp_a, jc.hp_t, jc.fuel_a, jc.fuel_t);
        unit.records.executeUnitJoinNative();
        var n_act: [types.unit_record_stride]u8 = undefined;
        oracle.readBytes(pa_nat, &n_act);
        const n_t0 = rt.bus_read8(unit_list +% 6 *% @as(u32, types.unit_record_stride));
        const n_gold = rt.bus_read32(entityPtr(entity_tbl, 1) +% @as(u32, @offsetOf(types.UnitEntity, "gold")));
        const n_ox = rt.bus_read16(types.addr.unit_move_origin);
        const n_oy = rt.bus_read16(types.addr.unit_move_origin +% 2);
        const n_fc = rt.bus_read8(types.addr.move_fuel_cost);

        _ = setupJoin(entity_tbl, unit_list, ws, jc.skip_f, jc.hp_a, jc.hp_t, jc.fuel_a, jc.fuel_t);
        _ = oracle.runInterp(0x0802649C, .{ 0, 0, 0, 0 });
        var i_act: [types.unit_record_stride]u8 = undefined;
        oracle.readBytes(pa_nat, &i_act);
        const i_t0 = rt.bus_read8(unit_list +% 6 *% @as(u32, types.unit_record_stride));
        const i_gold = rt.bus_read32(entityPtr(entity_tbl, 1) +% @as(u32, @offsetOf(types.UnitEntity, "gold")));
        const i_ox = rt.bus_read16(types.addr.unit_move_origin);
        const i_oy = rt.bus_read16(types.addr.unit_move_origin +% 2);
        const i_fc = rt.bus_read8(types.addr.move_fuel_cost);

        try std.testing.expectEqualSlices(u8, &i_act, &n_act);
        try std.testing.expectEqual(i_t0, n_t0);
        try std.testing.expectEqual(i_gold, n_gold);
        try std.testing.expectEqual(i_ox, n_ox);
        try std.testing.expectEqual(i_oy, n_oy);
        try std.testing.expectEqual(i_fc, n_fc);
    }
}

// ---------------------------------------------------------------------------
// Phase 9G — Turn Cycle, S-Rank Scoring, Random Weather & Special Mission Rules
// ---------------------------------------------------------------------------

test "oracle 9G: turn cycle, S-rank scoring, weather state machine & mission day rules" {
    oracle.resetWram();

    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);
    const entityPtr = struct {
        fn e(tbl: u32, slot: u32) u32 {
            return tbl +% slot *% @as(u32, types.entity_stride);
        }
    }.e;

    // 1. rollPercentChance (0x08010A9C)
    for ([_]u32{ 0x1234_5678, 0x0000_0001, 0xDEAD_BEEF, 0xFFFF_0000 }) |seed| {
        for ([_]u16{ 0, 25, 50, 100 }) |pct| {
            rt.bus_write32(types.addr.rng_seed, seed);
            const nc = math.rollPercentChanceNative(pct);
            const ns = rt.bus_read32(types.addr.rng_seed);

            rt.bus_write32(types.addr.rng_seed, seed);
            const ic: u8 = @truncate(oracle.runInterp(0x08010A9C, .{ pct, 0, 0, 0 }));
            const is_val = rt.bus_read32(types.addr.rng_seed);
            try std.testing.expectEqual(ic, nc);
            try std.testing.expectEqual(is_val, ns);
        }
    }

    // 2. resetAllArmyEntities (0x08025080), rebuildArmyEnemyMasks (0x08025000), hasAnyHumanArmyWithFlag40 (0x08025508)
    for (0..5) |s| {
        const ea = entityPtr(entity_tbl, @intCast(s));
        rt.bus_write32(ea +% @offsetOf(types.UnitEntity, "gold"), 0x1234_5678);
        rt.bus_write8(ea +% types.UnitEntity.units_built_base_off +% 5, 9);
        rt.bus_write8(ea +% types.UnitEntity.units_lost_base_off +% 5, 4);
    }
    unit.records.resetAllArmyEntitiesNative();
    var nat_rst: [5 * types.entity_stride]u8 = undefined;
    oracle.readBytes(entity_tbl, &nat_rst);

    for (0..5) |s| {
        const ea = entityPtr(entity_tbl, @intCast(s));
        rt.bus_write32(ea +% @offsetOf(types.UnitEntity, "gold"), 0x1234_5678);
        rt.bus_write8(ea +% types.UnitEntity.units_built_base_off +% 5, 9);
        rt.bus_write8(ea +% types.UnitEntity.units_lost_base_off +% 5, 4);
    }
    _ = oracle.runInterp(0x08025080, .{ 0, 0, 0, 0 });
    var int_rst: [5 * types.entity_stride]u8 = undefined;
    oracle.readBytes(entity_tbl, &int_rst);
    try std.testing.expectEqualSlices(u8, &int_rst, &nat_rst);

    // rebuildArmyEnemyMasks: Army 1 (ctrl=1, team=0), Army 2 (ctrl=2, team=0), Army 3 (ctrl=2, team=1), Army 4 (ctrl=0, team=2)
    const setupMasks = struct {
        fn s(tbl: u32) void {
            const cfgs = [_][3]u8{ .{ 1, 0, 0 }, .{ 2, 0, 0 }, .{ 2, 1, 0 }, .{ 0, 2, 0 } };
            for (cfgs, 0..) |c, idx| {
                const ea = tbl +% @as(u32, @intCast(idx + 1)) *% @as(u32, types.entity_stride);
                rt.bus_write8(ea +% @offsetOf(types.UnitEntity, "controller_type"), c[0]);
                rt.bus_write8(ea +% @offsetOf(types.UnitEntity, "team_id"), c[1]);
                rt.bus_write8(ea +% @offsetOf(types.UnitEntity, "team_bit"), c[2]);
            }
        }
    }.s;
    setupMasks(entity_tbl);
    unit.records.rebuildArmyEnemyMasksNative();
    var nat_tb: [4]u8 = undefined;
    for (0..4) |i| nat_tb[i] = rt.bus_read8(entityPtr(entity_tbl, @intCast(i + 1)) +% @offsetOf(types.UnitEntity, "team_bit"));

    setupMasks(entity_tbl);
    _ = oracle.runInterp(0x08025000, .{ 0, 0, 0, 0 });
    for (0..4) |i| {
        try std.testing.expectEqual(
            rt.bus_read8(entityPtr(entity_tbl, @intCast(i + 1)) +% @offsetOf(types.UnitEntity, "team_bit")),
            nat_tb[i],
        );
    }

    // hasAnyHumanArmyWithFlag40
    for ([_][4]u8{ .{ 0x00, 0x00, 0x00, 0x00 }, .{ 0x00, 0x00, 0x40, 0x00 }, .{ 0x00, 0x40, 0x00, 0x40 } }) |f12| {
        for (0..4) |i| {
            rt.bus_write8(entityPtr(entity_tbl, @intCast(i + 1)) +% types.UnitEntity.flag12_off, f12[i]);
        }
        try std.testing.expectEqual(
            @as(u8, @truncate(oracle.runInterp(0x08025508, .{ 0, 0, 0, 0 }))),
            unit.records.hasAnyHumanArmyWithFlag40Native(),
        );
    }

    // 3. Day counter & turn advancement (0x08016938, 0x08024CF8, 0x08024D20, 0x08024D58, 0x08034CE4)
    for ([_]u16{ 1, 998, 999 }) |d| {
        rt.bus_write16(types.addr.day_counter, d);
        turn.cycle.incrementDayCounterNative();
        const nd = rt.bus_read16(types.addr.day_counter);

        rt.bus_write16(types.addr.day_counter, d);
        _ = oracle.runInterp(0x08016938, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read16(types.addr.day_counter), nd);
    }

    // Armies 1 & 3 alive (2 & 4 dead)
    rt.bus_write8(types.addr.army_alive_table +% 1, 1);
    rt.bus_write8(types.addr.army_alive_table +% 2, 0);
    rt.bus_write8(types.addr.army_alive_table +% 3, 1);
    rt.bus_write8(types.addr.army_alive_table +% 4, 0);
    for ([_]u16{ 1, 2, 3, 4 }) |cur| {
        try std.testing.expectEqual(
            @as(u16, @truncate(oracle.runInterp(0x08024CF8, .{ cur, 0, 0, 0 }))),
            turn.cycle.findNextAliveArmyNative(cur),
        );
        rt.bus_write16(types.addr.active_cursor_state, cur);
        try std.testing.expectEqual(
            @as(u8, @truncate(oracle.runInterp(0x08024D20, .{ cur, 0, 0, 0 }))),
            turn.cycle.willNextTurnAdvanceDayNative(),
        );

        rt.bus_write16(types.addr.active_cursor_state, cur);
        rt.bus_write16(types.addr.day_counter, 5);
        turn.cycle.advanceActiveArmyAndDayNative();
        const n_ac = rt.bus_read16(types.addr.active_cursor_state);
        const n_dc = rt.bus_read16(types.addr.day_counter);

        rt.bus_write16(types.addr.active_cursor_state, cur);
        rt.bus_write16(types.addr.day_counter, 5);
        _ = oracle.runInterp(0x08024D58, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read16(types.addr.active_cursor_state), n_ac);
        try std.testing.expectEqual(rt.bus_read16(types.addr.day_counter), n_dc);
    }

    // hasMultipleHumanTeamsAlive (0x08034CE4)
    for ([_]u8{ 0, 1 }) |skip_f| {
        for ([_]u8{ 0, 1 }) |fog_on| {
            for ([_]u8{ 1, 3 }) |mode| {
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, skip_f);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, fog_on);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.game_mode_off, mode);
                rt.bus_write8(entityPtr(entity_tbl, 1) +% @offsetOf(types.UnitEntity, "controller_type"), 1);
                rt.bus_write8(entityPtr(entity_tbl, 1) +% @offsetOf(types.UnitEntity, "team_id"), 0);
                rt.bus_write8(entityPtr(entity_tbl, 3) +% @offsetOf(types.UnitEntity, "controller_type"), 1);
                for ([_]u8{ 0, 1 }) |t3| {
                    rt.bus_write8(entityPtr(entity_tbl, 3) +% @offsetOf(types.UnitEntity, "team_id"), t3);
                    try std.testing.expectEqual(
                        @as(u8, @truncate(oracle.runInterp(0x08034CE4, .{ 0, 0, 0, 0 }))),
                        turn.cycle.hasMultipleHumanTeamsAliveNative(),
                    );
                }
            }
        }
    }

    // 4. S-Rank Scoring & Grades (0x080248E8, 0x08024970, 0x08024A48, 0x080248AC, 0x080397B8, 0x08024AE0, 0x08024B50)
    // Test Speed, Power, Technique across Campaign (normal + Adv), VS, map 0x81, dead army
    rt.bus_write8(types.addr.army_alive_table +% 1, 1);
    rt.bus_write8(types.addr.army_alive_table +% 2, 1);
    rt.bus_write8(types.addr.army_alive_table +% 3, 0);
    rt.bus_write8(entityPtr(entity_tbl, 1) +% @offsetOf(types.UnitEntity, "controller_type"), 1);
    rt.bus_write8(entityPtr(entity_tbl, 1) +% @offsetOf(types.UnitEntity, "team_id"), 0);
    rt.bus_write8(entityPtr(entity_tbl, 2) +% @offsetOf(types.UnitEntity, "controller_type"), 2);
    rt.bus_write8(entityPtr(entity_tbl, 2) +% @offsetOf(types.UnitEntity, "team_id"), 1);
    rt.bus_write16(entityPtr(entity_tbl, 1) +% @offsetOf(types.UnitEntity, "max_kill_count"), 3);
    for (1..25) |u| {
        rt.bus_write8(entityPtr(entity_tbl, 1) +% types.UnitEntity.units_built_base_off +% @as(u32, @intCast(u)), if (u == 1) 10 else 0);
        rt.bus_write8(entityPtr(entity_tbl, 1) +% types.UnitEntity.units_lost_base_off +% @as(u32, @intCast(u)), if (u == 1) 2 else 0);
        rt.bus_write8(entityPtr(entity_tbl, 2) +% types.UnitEntity.units_built_base_off +% @as(u32, @intCast(u)), if (u == 1) 20 else 0);
    }

    for ([_]u8{ 0, 1 }) |adv| {
        rt.bus_write8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off, adv);
        for ([_]u8{ 1, 3 }) |mode| {
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.game_mode_off, mode);
            for ([_]u8{ 0x00, 0x81, 0x82 }) |mid| {
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off, mid);
                for ([_]u16{ 1, 5, 14, 30, 80 }) |day| {
                    rt.bus_write16(types.addr.day_counter, day);
                    for ([_]u8{ 1, 2, 3 }) |army| {
                        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x080248E8, .{ army, 0, 0, 0 }))), turn.cycle.calcSpeedScoreNative(army));
                        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x08024970, .{ army, 0, 0, 0 }))), turn.cycle.calcPowerScoreNative(army));
                        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x08024A48, .{ army, 0, 0, 0 }))), turn.cycle.calcTechniqueScoreNative(army));
                    }
                }
            }
        }
    }

    // scoreToRankGrade (0x080397B8), calcWeightedRankScore (0x080248AC), computeAllArmyScores (0x08024AE0), addBonusScoreCapped (0x08024B50)
    for ([_]u8{ 0, 1 }) |mode| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.game_mode_off, mode);
        for ([_]i16{ -10, 0, 249, 250, 449, 450, 649, 650, 849, 850, 949, 950, 999 }) |sc| {
            try std.testing.expectEqual(
                @as(u8, @truncate(oracle.runInterp(0x080397B8, .{ @bitCast(@as(i32, sc)), 0, 0, 0 }))),
                turn.cycle.scoreToRankGradeNative(sc),
            );
        }
    }

    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.game_mode_off, 1);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off, 0x00);
    rt.bus_write8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off, 0);
    rt.bus_write16(types.addr.day_counter, 6);
    rt.bus_write16(entityPtr(entity_tbl, 1) +% types.UnitEntity.total_score_off, 50);
    rt.bus_write16(entityPtr(entity_tbl, 2) +% types.UnitEntity.total_score_off, 0);
    turn.cycle.computeAllArmyScoresNative();
    var n_sc: [4 * types.entity_stride]u8 = undefined;
    oracle.readBytes(entityPtr(entity_tbl, 1), &n_sc);

    rt.bus_write16(entityPtr(entity_tbl, 1) +% types.UnitEntity.total_score_off, 50);
    rt.bus_write16(entityPtr(entity_tbl, 2) +% types.UnitEntity.total_score_off, 0);
    _ = oracle.runInterp(0x08024AE0, .{ 0, 0, 0, 0 });
    var i_sc: [4 * types.entity_stride]u8 = undefined;
    oracle.readBytes(entityPtr(entity_tbl, 1), &i_sc);
    try std.testing.expectEqualSlices(u8, &i_sc, &n_sc);
    try std.testing.expectEqual(
        oracle.runInterp(0x080248AC, .{ 1, 0, 0, 0 }),
        turn.cycle.calcWeightedRankScoreNative(1),
    );

    for ([_]struct { init: u16, add: u16 }{ .{ .init = 100, .add = 250 }, .{ .init = 900, .add = 200 } }) |bc| {
        rt.bus_write16(entityPtr(entity_tbl, 1) +% types.UnitEntity.bonus_score_off, bc.init);
        turn.cycle.addBonusScoreCappedNative(1, bc.add);
        const nb = rt.bus_read16(entityPtr(entity_tbl, 1) +% types.UnitEntity.bonus_score_off);

        rt.bus_write16(entityPtr(entity_tbl, 1) +% types.UnitEntity.bonus_score_off, bc.init);
        _ = oracle.runInterp(0x08024B50, .{ 1, bc.add, 0, 0 });
        try std.testing.expectEqual(rt.bus_read16(entityPtr(entity_tbl, 1) +% types.UnitEntity.bonus_score_off), nb);
    }

    // 5. Random weather state machine (0x080352EC, 0x08035348, 0x08035388, 0x080353D4)
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write8(types.addr.army_alive_table +% 1, 1);
    rt.bus_write8(types.addr.army_alive_table +% 2, 0);
    rt.bus_write8(types.addr.army_alive_table +% 3, 1);
    rt.bus_write8(types.addr.army_alive_table +% 4, 0);
    for (0..8) |k| rt.bus_write8(types.addr.weather_turn_state +% @as(u32, @intCast(k)), @intCast(k + 1));
    turn.cycle.resetWeatherTurnStateNative();
    var nat_wt: [8]u8 = undefined;
    oracle.readBytes(types.addr.weather_turn_state, &nat_wt);
    for (0..8) |k| rt.bus_write8(types.addr.weather_turn_state +% @as(u32, @intCast(k)), @intCast(k + 1));
    _ = oracle.runInterp(0x08035348, .{ 0, 0, 0, 0 });
    var int_wt: [8]u8 = undefined;
    oracle.readBytes(types.addr.weather_turn_state, &int_wt);
    try std.testing.expectEqualSlices(u8, &int_wt, &nat_wt);

    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.base_weather_off, 0);
    rt.bus_write8(types.addr.weather_turn_state +% 1, 30); // snow pct
    rt.bus_write8(types.addr.weather_turn_state +% 2, 40); // rain pct
    for ([_]u8{ 0, 1, 2, 3 }) |cur_w| {
        for ([_]u8{ 1, 2, 3 }) |wmode| {
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, cur_w);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_mode_off, wmode);
            rt.bus_write8(types.addr.weather_turn_state +% 4, 0);
            rt.bus_write8(types.addr.weather_turn_state +% 6, 1);
            rt.bus_write32(types.addr.rng_seed, 0x0042_1337);
            const nw = turn.cycle.stepRandomWeatherNative();
            var ns_wt: [8]u8 = undefined;
            oracle.readBytes(types.addr.weather_turn_state, &ns_wt);

            rt.bus_write8(types.addr.weather_turn_state +% 4, 0);
            rt.bus_write8(types.addr.weather_turn_state +% 6, 1);
            rt.bus_write32(types.addr.rng_seed, 0x0042_1337);
            const iw: u8 = @truncate(oracle.runInterp(0x080353D4, .{ 0, 0, 0, 0 }));
            var is_wt: [8]u8 = undefined;
            oracle.readBytes(types.addr.weather_turn_state, &is_wt);
            try std.testing.expectEqual(iw, nw);
            try std.testing.expectEqualSlices(u8, &is_wt, &ns_wt);
        }
    }

    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, 1);
    for ([_]u8{ 0, 1, 2 }) |nw_arg| {
        rt.bus_write8(types.addr.weather_turn_state +% 4, 5);
        turn.cycle.syncRandomWeatherStartNative(nw_arg);
        const nt4 = rt.bus_read8(types.addr.weather_turn_state +% 4);
        rt.bus_write8(types.addr.weather_turn_state +% 4, 5);
        _ = oracle.runInterp(0x08035388, .{ nw_arg, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read8(types.addr.weather_turn_state +% 4), nt4);
    }

    // 6. All 10 special mission day predicates (0x08037254..0x08037B0C)
    for ([_]u8{ 0, 1 }) |adv| {
        rt.bus_write8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off, adv);
        for ([_]u16{ 1, 2, 3, 4, 8, 9, 10, 11, 12, 14, 15, 16, 17 }) |day| {
            rt.bus_write16(types.addr.day_counter, day);

            const checkRet = struct {
                fn c(addr: u32, nat_fn: *const fn () u8) !void {
                    rt.bus_write32(types.addr.battle_cmd_flag, 0);
                    const nr = nat_fn();
                    const nf = rt.bus_read32(types.addr.battle_cmd_flag);
                    rt.bus_write32(types.addr.battle_cmd_flag, 0);
                    const ir: u8 = @truncate(oracle.runInterp(addr, .{ 0, 0, 0, 0 }));
                    const inf = rt.bus_read32(types.addr.battle_cmd_flag);
                    try std.testing.expectEqual(ir, nr);
                    try std.testing.expectEqual(inf, nf);
                }
            }.c;
            const checkFlag = struct {
                fn c(addr: u32, nat_fn: *const fn () void) !void {
                    rt.bus_write32(types.addr.battle_cmd_flag, 0);
                    nat_fn();
                    const nf = rt.bus_read32(types.addr.battle_cmd_flag);
                    rt.bus_write32(types.addr.battle_cmd_flag, 0);
                    _ = oracle.runInterp(addr, .{ 0, 0, 0, 0 });
                    const inf = rt.bus_read32(types.addr.battle_cmd_flag);
                    try std.testing.expectEqual(inf, nf);
                }
            }.c;

            try checkRet(0x08037254, &turn.cycle.checkMissionDayLe4Native);
            try checkRet(0x08037270, &turn.cycle.checkMissionDayLe10Native);
            try checkRet(0x0803728C, &turn.cycle.checkMissionDayGt9Native);
            try checkFlag(0x080372A8, &turn.cycle.triggerMissionDayEq2Native);
            try checkFlag(0x080372C0, &turn.cycle.triggerMissionDayEq3Native);
            try checkFlag(0x080372D8, &turn.cycle.triggerMissionDayLe10Native);
            try checkFlag(0x080372F0, &turn.cycle.triggerMissionDayGt9Native);
            try checkFlag(0x08037A2C, &turn.cycle.triggerMissionDayLe8Native);
            try checkFlag(0x08037A8C, &turn.cycle.triggerCampaignDayLimit10or14Native);
            try checkFlag(0x08037B0C, &turn.cycle.triggerCampaignDayLimit12or16Native);
        }
    }
}

// ---------------------------------------------------------------------------
// Phase 9H.1 — Tactical AI Foundation, Reachability Counters & Production
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Phase 10A — Differential Verification: Full Combat Simulation, CO Power, Math
// ---------------------------------------------------------------------------

test "oracle 10A: full combat simulation, CO power cost/ready, and math edge cases" {
    oracle.resetWram();

    const ws = oracle.seedMapDimensions(10, 10);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const atk_ctx = types.addr.battle_ctx_attacker;
    const def_ctx = types.addr.battle_ctx_defender;
    const atk_pos_ptr: u32 = 0x0203_3000;

    // 1. simulateCombatNative (0x08023550) -> exercises simulateCombatAtNative, computeScaledDamage,
    //    computeCounterAttackPower, clampCombatRemainingHp, visualHp across COs, terrains, weather & HP.
    const setTerrain = struct {
        fn s(map_ws: u32, x: u32, y: u32, tid: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row) +% x), tid);
        }
    }.s;
    const writeUnit = struct {
        fn w(base: u32, idx: u32, utype: u8, status: u8, x: u8, y: u8, hp: u8, ammo: u8, fuel: u8) void {
            const p: u32 = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(p +% 0, utype);
            rt.bus_write8(p +% 1, status);
            rt.bus_write8(p +% 2, x);
            rt.bus_write8(p +% 3, y);
            const word: u16 = (@as(u16, hp & 0x7F)) | ((@as(u16, ammo & 0x0F)) << 7);
            rt.bus_write16(p +% 4, word);
            rt.bus_write8(p +% 6, fuel);
        }
    }.w;

    const CombatCase = struct {
        atk_co: u8,
        atk_pwr: u8,
        def_co: u8,
        def_pwr: u8,
        atk_type: u8,
        atk_hp: u8,
        atk_ammo: u8,
        atk_t: u8,
        def_type: u8,
        def_hp: u8,
        def_ammo: u8,
        def_t: u8,
        ax: u16,
        ay: u16,
        dx: u8,
        dy: u8,
        co_en: u8,
        fixed_luck: u8,
    };

    const combat_cases = [_]CombatCase{
        // Direct Tank vs MdTank on Woods vs City (Andy vs Kanbei w/ COP)
        .{ .atk_co = 1, .atk_pwr = 0, .def_co = 4, .def_pwr = 1, .atk_type = 5, .atk_hp = 100, .atk_ammo = 9, .atk_t = 0x04, .def_type = 3, .def_hp = 85, .def_ammo = 5, .def_t = 0x06, .ax = 3, .ay = 4, .dx = 4, .dy = 4, .co_en = 1, .fixed_luck = 0 },
        // Nell COP (+50 luck) Infantry vs Mech on Mountain vs HQ
        .{ .atk_co = 0, .atk_pwr = 1, .def_co = 3, .def_pwr = 0, .atk_type = 1, .atk_hp = 55, .atk_ammo = 9, .atk_t = 0x03, .def_type = 2, .def_hp = 10, .def_ammo = 3, .def_t = 0x08, .ax = 2, .ay = 2, .dx = 2, .dy = 3, .co_en = 1, .fixed_luck = 0 },
        // Sonja luck clamping + out-of-ammo Tank vs Anti-Air on Plains
        .{ .atk_co = 7, .atk_pwr = 0, .def_co = 2, .def_pwr = 1, .atk_type = 5, .atk_hp = 71, .atk_ammo = 0, .atk_t = 0x01, .def_type = 7, .def_hp = 100, .def_ammo = 9, .def_t = 0x01, .ax = 5, .ay = 5, .dx = 5, .dy = 6, .co_en = 1, .fixed_luck = 1 },
        // Max COP direct attack vs Grit indirect Artillery (dist 2 -> no counterattack)
        .{ .atk_co = 2, .atk_pwr = 1, .def_co = 5, .def_pwr = 0, .atk_type = 3, .atk_hp = 100, .atk_ammo = 8, .atk_t = 0x01, .def_type = 10, .def_hp = 100, .def_ammo = 9, .def_t = 0x04, .ax = 1, .ay = 1, .dx = 3, .dy = 1, .co_en = 1, .fixed_luck = 0 },
        // Eagle Air (Fighter vs B-Copter) with co_en = 0
        .{ .atk_co = 8, .atk_pwr = 1, .def_co = 9, .def_pwr = 1, .atk_type = 16, .atk_hp = 90, .atk_ammo = 9, .atk_t = 0x0F, .def_type = 19, .def_hp = 60, .def_ammo = 6, .def_t = 0x0F, .ax = 6, .ay = 6, .dx = 7, .dy = 6, .co_en = 0, .fixed_luck = 0 },
        // Sturm (CO 11) vs Drake (CO 10) Battleship vs Cruiser on Sea
        .{ .atk_co = 11, .atk_pwr = 0, .def_co = 10, .def_pwr = 1, .atk_type = 21, .atk_hp = 100, .atk_ammo = 9, .atk_t = 0x0F, .def_type = 22, .def_hp = 100, .def_ammo = 9, .def_t = 0x0F, .ax = 2, .ay = 7, .dx = 5, .dy = 7, .co_en = 1, .fixed_luck = 0 },
    };

    for (combat_cases) |tc| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, tc.co_en);
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fixed_luck_off, tc.fixed_luck);
        _ = oracle.seedEntity(1, tc.atk_co, tc.atk_pwr, 0);
        _ = oracle.seedEntity(2, tc.def_co, tc.def_pwr, 0);
        setTerrain(ws, tc.ax, tc.ay, tc.atk_t);
        setTerrain(ws, tc.dx, tc.dy, tc.def_t);
        writeUnit(unit_list, 1, tc.atk_type, 0, @truncate(tc.ax), @truncate(tc.ay), tc.atk_hp, tc.atk_ammo, 50);
        writeUnit(unit_list, 65, tc.def_type, 0, tc.dx, tc.dy, tc.def_hp, tc.def_ammo, 50);
        rt.bus_write16(atk_pos_ptr, tc.ax);
        rt.bus_write16(atk_pos_ptr +% 2, tc.ay);

        var nat_a: [0x1A]u8 = undefined;
        var nat_d: [0x1A]u8 = undefined;
        var int_a: [0x1A]u8 = undefined;
        var int_d: [0x1A]u8 = undefined;

        rt.bus_write32(types.addr.rng_seed, 0xCAFE_BABE);
        battle.damage.simulateCombatNative(1, 65, atk_pos_ptr);
        oracle.readBytes(atk_ctx, &nat_a);
        oracle.readBytes(def_ctx, &nat_d);
        const nat_rng = rt.bus_read32(types.addr.rng_seed);

        rt.bus_write32(types.addr.rng_seed, 0xCAFE_BABE);
        _ = oracle.runInterp(0x08023550, .{ 1, 65, atk_pos_ptr, 0 });
        oracle.readBytes(atk_ctx, &int_a);
        oracle.readBytes(def_ctx, &int_d);
        const int_rng = rt.bus_read32(types.addr.rng_seed);

        try std.testing.expectEqualSlices(u8, &int_a, &nat_a);
        try std.testing.expectEqualSlices(u8, &int_d, &nat_d);
        try std.testing.expectEqual(int_rng, nat_rng);
    }

    // 2. co.getCoPowerCostNative (0x0801C018) & co.isCoPowerReadyNative (0x0801C07C)
    const ent_tbl = game.mem.entityTableBase();
    for ([_]u8{ 0, 1, 2, 4, 7, 10, 11 }) |co_id| {
        for ([_]u8{ 0, 1, 5, 9, 10, 14 }) |uses| {
            const slot = game.mem.entitySlotAddr(ent_tbl, 1);
            rt.bus_write8(slot +% @offsetOf(types.UnitEntity, "co_id"), co_id);
            rt.bus_write8(slot +% @offsetOf(types.UnitEntity, "counter25"), uses);

            const nat_cost = co.getCoPowerCostNative(1);
            const int_cost: i32 = @bitCast(oracle.runInterp(0x0801C018, .{ 1, 0, 0, 0 }));
            try std.testing.expectEqual(int_cost, nat_cost);

            const threshold: u32 = @intCast(@max(nat_cost, 1));
            for ([_]u32{ threshold - 1, threshold, threshold + 1 }) |meter| {
                rt.bus_write32(slot +% @offsetOf(types.UnitEntity, "funds"), meter);
                const nat_ready = co.isCoPowerReadyNative(1);
                const int_ready: u8 = @truncate(oracle.runInterp(0x0801C07C, .{ 1, 0, 0, 0 }));
                try std.testing.expectEqual(int_ready, nat_ready);
            }
        }
    }

    // 3. math.divSigned32 (0x0807B488), modUnsigned32 (0x0807B6AC), modSigned32 (0x0807B564), mulMat3Vec3Q12 (0x0806CF50)
    const div_cases = [_][2]i32{
        .{ 0, 1 }, .{ 100, 7 }, .{ -100, 7 }, .{ 100, -7 }, .{ -100, -7 }, .{ -1, 10 }, .{ 0x7FFF_0000, 13 },
    };
    for (div_cases) |dc| {
        const nat_q = math.divSigned32(dc[0], dc[1]);
        const int_q: i32 = @bitCast(oracle.runInterp(0x0807B488, .{ @bitCast(dc[0]), @bitCast(dc[1]), 0, 0 }));
        try std.testing.expectEqual(int_q, nat_q);

        const nat_r = math.modSigned32(dc[0], dc[1]);
        const int_r: i32 = @bitCast(oracle.runInterp(0x0807B564, .{ @bitCast(dc[0]), @bitCast(dc[1]), 0, 0 }));
        try std.testing.expectEqual(int_r, nat_r);
    }

    for ([_][2]u32{ .{ 0, 1 }, .{ 12345, 7 }, .{ 0xFFFF_FFF0, 17 }, .{ 999, 1000 } }) |uc| {
        const nat_m = math.modUnsigned32(uc[0], uc[1]);
        const int_m = oracle.runInterp(0x0807B6AC, .{ uc[0], uc[1], 0, 0 });
        try std.testing.expectEqual(int_m, nat_m);
    }

    const mat_in_addr: u32 = 0x0203_3100;
    const mat_mat_addr: u32 = 0x0203_3120;
    const mat_nat_out: u32 = 0x0203_3160;
    const mat_int_out: u32 = 0x0203_3180;
    const vec = [3]u32{ 0x0000_1000, @bitCast(@as(i32, -0x0000_0800)), 0x0000_2400 };
    const mat = [9]u32{
        0x0000_1000, 0x0000_0400, @bitCast(@as(i32, -0x0000_0200)),
        0x0000_0000, 0x0000_1000, 0x0000_0800,
        @bitCast(@as(i32, -0x0000_0400)), 0x0000_0200, 0x0000_1000,
    };
    const nat_vec = math.mulMat3Vec3Q12(vec, mat);
    for (vec, 0..) |v, i| rt.bus_write32(mat_in_addr +% @as(u32, @intCast(i * 4)), v);
    for (mat, 0..) |m_val, i| rt.bus_write32(mat_mat_addr +% @as(u32, @intCast(i * 4)), m_val);
    _ = oracle.runInterp(0x0806CF50, .{ mat_in_addr, mat_mat_addr, mat_int_out, 0 });
    for (nat_vec, 0..) |nv, i| {
        rt.bus_write32(mat_nat_out +% @as(u32, @intCast(i * 4)), nv);
        try std.testing.expectEqual(rt.bus_read32(mat_int_out +% @as(u32, @intCast(i * 4))), nv);
    }
}

test "oracle 10B: Rain weather BFS, detour shortest path, and hidden-unit Fog blocking" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(8, 8);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    _ = oracle.seedEntity(1, 0, 0, 0);
    _ = oracle.seedEntity(2, 0, 0, 0);
    rt.bus_write16(types.addr.active_army_slot_4870, 1);

    // Clear all unit records
    for (0..128) |idx| {
        rt.bus_write8(unit_list +% @as(u32, @intCast(idx)) *% @as(u32, types.unit_record_stride), 0);
    }

    const H = struct {
        fn cell(map_ws: u32, x: u16, y: u16) u32 {
            return @as(u32, rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y))) +% @as(u32, x);
        }
    };

    // Build an 8x8 obstacle course: Mountains(3) & Rivers(5) & Forests(4) forcing a detour from (1,1) to (5,3)
    for (0..8) |yy| {
        for (0..8) |xx| {
            const cell = H.cell(ws, @intCast(xx), @intCast(yy));
            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell), 0x01); // Plains
            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_visibility_layer_off, cell), 1); // Visible
            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell), 0);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell), 0);
        }
    }
    const obstacles = [_][3]u8{
        .{ 3, 0, 0x03 }, // Mountain
        .{ 3, 1, 0x03 }, // Mountain
        .{ 3, 2, 0x03 }, // Mountain
        .{ 2, 2, 0x04 }, // Forest
        .{ 4, 2, 0x05 }, // River
        .{ 4, 3, 0x04 }, // Forest
    };
    for (obstacles) |ob| {
        const cell = H.cell(ws, ob[0], ob[1]);
        rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell), ob[2]);
    }

    // Place enemy Recon(5) in Fog-hidden Forest(2,2) (vision=0) and visible enemy Tank(6) at (3,4) (vision=1)
    const hidden_cell = H.cell(ws, 2, 2);
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_visibility_layer_off, hidden_cell), 0);
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, hidden_cell), 64);
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, hidden_cell), 64);
    const u_hidden = unit_list +% 64 *% @as(u32, types.unit_record_stride);
    rt.bus_write8(u_hidden +% @offsetOf(types.UnitRecord, "unit_type"), 5);
    rt.bus_write8(u_hidden +% @offsetOf(types.UnitRecord, "tile_x"), 2);
    rt.bus_write8(u_hidden +% @offsetOf(types.UnitRecord, "tile_y"), 2);
    rt.bus_write8(u_hidden +% @offsetOf(types.UnitRecord, "hp_flags"), 100);

    const vis_cell = H.cell(ws, 3, 4);
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, vis_cell), 65);
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, vis_cell), 65);
    const u_vis = unit_list +% 65 *% @as(u32, types.unit_record_stride);
    rt.bus_write8(u_vis +% @offsetOf(types.UnitRecord, "unit_type"), 6);
    rt.bus_write8(u_vis +% @offsetOf(types.UnitRecord, "tile_x"), 3);
    rt.bus_write8(u_vis +% @offsetOf(types.UnitRecord, "tile_y"), 4);
    rt.bus_write8(u_vis +% @offsetOf(types.UnitRecord, "hp_flags"), 100);

    // Verify computeReachableTilesNative across Clear(0), Rain(1), Snow(2) with Fog ON & OFF
    const reach_layer = ws +% types.MapWorkspace.ai_reach_layer_off;
    for ([_]u8{ 0, 1 }) |fog_on| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, fog_on);
        for ([_]u8{ 0, 1, 2 }) |weather| {
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, weather);
            for ([_]u8{ 1, 6 }) |utype| { // Infantry(1) & Tank(6)
                pathfinding.bindReachabilityGridNative(reach_layer);
                pathfinding.computeReachableTilesNative(1, 1, utype, 6, 1);
                var nat_grid: [64]u8 = undefined;
                for (0..8) |yy| {
                    for (0..8) |xx| {
                        const cell = H.cell(ws, @intCast(xx), @intCast(yy));
                        nat_grid[yy * 8 + xx] = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_reach_layer_off, cell));
                    }
                }

                pathfinding.bindReachabilityGridNative(reach_layer);
                pathfinding.fillMapByteLayerNative(reach_layer, 0xAA);
                _ = oracle.runInterpStack(0x0801CD00, .{ 1, 1, utype, 6 }, &.{1});
                for (0..8) |yy| {
                    for (0..8) |xx| {
                        const cell = H.cell(ws, @intCast(xx), @intCast(yy));
                        const int_v = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_reach_layer_off, cell));
                        try std.testing.expectEqual(int_v, nat_grid[yy * 8 + xx]);
                    }
                }
            }
        }
    }

    // Verify reconstructShortestPathNative (0x0801DC38) on the Clear-weather Infantry detour to (5,3)
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, 0);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, 0);
    pathfinding.bindReachabilityGridNative(reach_layer);
    pathfinding.computeReachableTilesNative(1, 1, 1, 8, 1);

    const buf_fill: [32]u8 = @splat(0xEE);
    oracle.writeBytes(types.addr.path_step_buf, &buf_fill);
    rt.bus_write32(types.addr.rng_seed, 0x1234_5678);
    pathfinding.reconstructShortestPathNative(5, 3, types.addr.path_step_buf);
    var nat_steps: [32]u8 = undefined;
    oracle.readBytes(types.addr.path_step_buf, &nat_steps);

    oracle.writeBytes(types.addr.path_step_buf, &buf_fill);
    rt.bus_write32(types.addr.rng_seed, 0x1234_5678);
    _ = oracle.runInterp(0x0801DC38, .{ 5, 3, types.addr.path_step_buf, 0 });
    var int_steps: [32]u8 = undefined;
    oracle.readBytes(types.addr.path_step_buf, &int_steps);
    try std.testing.expectEqualSlices(u8, &int_steps, &nat_steps);
}

test "oracle 10C: commitActiveUnitPostMoveFlags and consumeActiveUnitMoveFuel" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(8, 8);
    _ = ws;
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    for (0..128) |idx| {
        rt.bus_write8(unit_list +% @as(u32, @intCast(idx)) *% @as(u32, types.unit_record_stride), 0);
    }

    const unit_ptr = unit_list +% @as(u32, types.unit_record_stride);
    for ([_]u8{ 0, types.UnitRecord.status_carried_mask }) |init_status| {
        for ([_]u8{ 0, 1 }) |fog_flag| {
            // Test commitActiveUnitPostMoveFlagsNative (0x080260CC)
            oracle.resetWram();
            _ = oracle.seedMapDimensions(8, 8);
            rt.bus_write32(types.addr.active_unit_ptr, unit_ptr);
            rt.bus_write8(unit_ptr +% @offsetOf(types.UnitRecord, "unit_type"), 1);
            rt.bus_write8(unit_ptr +% @offsetOf(types.UnitRecord, "status"), init_status);
            rt.bus_write8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"), 2);
            rt.bus_write8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"), 3);
            rt.bus_write8(unit_ptr +% @offsetOf(types.UnitRecord, "fuel"), 40);
            rt.bus_write16(types.addr.unit_move_target, 5);
            rt.bus_write16(types.addr.unit_move_target +% 2, 6);
            rt.bus_write8(types.addr.move_fuel_cost, 7);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, fog_flag);
            unit.records.commitActiveUnitPostMoveFlagsNative();
            const nat_x = rt.bus_read8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
            const nat_y = rt.bus_read8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
            const nat_st = rt.bus_read8(unit_ptr +% @offsetOf(types.UnitRecord, "status"));

            oracle.resetWram();
            _ = oracle.seedMapDimensions(8, 8);
            rt.bus_write32(types.addr.active_unit_ptr, unit_ptr);
            rt.bus_write8(unit_ptr +% @offsetOf(types.UnitRecord, "unit_type"), 1);
            rt.bus_write8(unit_ptr +% @offsetOf(types.UnitRecord, "status"), init_status);
            rt.bus_write8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"), 2);
            rt.bus_write8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"), 3);
            rt.bus_write8(unit_ptr +% @offsetOf(types.UnitRecord, "fuel"), 40);
            rt.bus_write16(types.addr.unit_move_target, 5);
            rt.bus_write16(types.addr.unit_move_target +% 2, 6);
            rt.bus_write8(types.addr.move_fuel_cost, 7);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, fog_flag);
            _ = oracle.runInterp(0x080260CC, .{ 0, 0, 0, 0 });
            try std.testing.expectEqual(rt.bus_read8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x")), nat_x);
            try std.testing.expectEqual(rt.bus_read8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y")), nat_y);
            try std.testing.expectEqual(rt.bus_read8(unit_ptr +% @offsetOf(types.UnitRecord, "status")), nat_st);

            // Test consumeActiveUnitMoveFuelNative (0x080241B0)
            oracle.resetWram();
            _ = oracle.seedMapDimensions(8, 8);
            rt.bus_write32(types.addr.active_unit_ptr, unit_ptr);
            rt.bus_write8(unit_ptr +% @offsetOf(types.UnitRecord, "fuel"), 40);
            rt.bus_write8(types.addr.move_fuel_cost, 7);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, fog_flag);
            unit.records.consumeActiveUnitMoveFuelNative();
            const nat_fuel = rt.bus_read8(unit_ptr +% @offsetOf(types.UnitRecord, "fuel"));

            oracle.resetWram();
            _ = oracle.seedMapDimensions(8, 8);
            rt.bus_write32(types.addr.active_unit_ptr, unit_ptr);
            rt.bus_write8(unit_ptr +% @offsetOf(types.UnitRecord, "fuel"), 40);
            rt.bus_write8(types.addr.move_fuel_cost, 7);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, fog_flag);
            _ = oracle.runInterp(0x080241B0, .{ 0, 0, 0, 0 });
            try std.testing.expectEqual(rt.bus_read8(unit_ptr +% @offsetOf(types.UnitRecord, "fuel")), nat_fuel);
        }
    }
}

test "oracle 10E: campaign unlocks/minimap, DMA copy, and CRT memory/string ops" {
    oracle.resetWram();

    // 1. campaign.minimap.isMapAvailableForModeNative (0x08038DB8) & populateAvailableMapsForModeNative (0x08038E10)
    for ([_]u8{ 0, 1 }) |flag32| {
        for ([_]u8{ 2, 3, 4 }) |mode| {
            oracle.resetWram();
            _ = oracle.seedEntity(1, 0, 0, 0);
            _ = oracle.seedEntity(2, 0, 0, 0);
            rt.bus_write8(types.addr.battle_ui_state +% 0x32, flag32);
            rt.bus_write8(types.addr.battle_ui_state +% 1, mode);
            for ([_]u16{ 0, 5, 0xA7, 0xAF }) |map_id| {
                const nat = game.campaign.minimap.isMapAvailableForModeNative(map_id, 2);
                const int = @as(u8, @truncate(oracle.runInterp(0x08038DB8, .{ map_id, 2, 0, 0 })));
                try std.testing.expectEqual(int, nat);
            }

            const nat_pop = game.campaign.minimap.populateAvailableMapsForModeNative(0);
            var nat_list: [52]u8 = undefined;
            oracle.readBytes(0x0201_F8F0, &nat_list);

            oracle.resetWram();
            _ = oracle.seedEntity(1, 0, 0, 0);
            _ = oracle.seedEntity(2, 0, 0, 0);
            rt.bus_write8(types.addr.battle_ui_state +% 0x32, flag32);
            rt.bus_write8(types.addr.battle_ui_state +% 1, mode);
            const int_pop = @as(u8, @truncate(oracle.runInterp(0x08038E10, .{ 0, 0, 0, 0 })));
            var int_list: [52]u8 = undefined;
            oracle.readBytes(0x0201_F8F0, &int_list);
            try std.testing.expectEqual(int_pop, nat_pop);
            try std.testing.expectEqualSlices(u8, &int_list, &nat_list);
        }
    }

    // 2. campaign.minimap.countMapTerrainTotalsNative (0x08039668)
    oracle.resetWram();
    const pb: u32 = 0x0203_3000;
    const lut: u32 = 0x0203_3200;
    rt.bus_write32(types.addr.tile_info_proc_ptr, pb);
    rt.bus_write32(types.addr.terrain_tile_lut_ptr, lut);
    rt.bus_write16(pb +% 0, 4); // width
    rt.bus_write16(pb +% 2, 2); // height
    // Tile IDs 0..7 map to terrain types: 6(Base), 0xA(City), 0xB(Port), 0xE(Airport), 1(Plains), 6, 0xA, 0xB
    const ttypes = [_]u8{ 6, 0xA, 0xB, 0xE, 1, 6, 0xA, 0xB };
    for (ttypes, 0..) |tt, i| {
        rt.bus_write16(pb +% 4 +% @as(u32, @intCast(i * 2)), @intCast(i));
        rt.bus_write8(lut +% @as(u32, @intCast(i)), tt);
    }
    game.campaign.minimap.countMapTerrainTotalsNative();
    const nat_counts = rt.bus_read32(0x0201_F8EC);
    rt.bus_write32(0x0201_F8EC, 0xDEAD_BEEF);
    _ = oracle.runInterp(0x08039668, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read32(0x0201_F8EC), nat_counts);

    // 3. dma.cpuCopy16 (0x0800FD94), dma.cpuFastCopy32 (0x0800FDCC), dma.cpuCopyAuto (0x0800FDA4)
    const src_addr: u32 = 0x0203_3400;
    const dst_nat: u32 = 0x0203_3500;
    const dst_int: u32 = 0x0203_3600;
    for (0..64) |i| rt.bus_write8(src_addr +% @as(u32, @intCast(i)), @truncate(i * 3 + 7));

    for ([_]struct { fn_ptr: u32, kind: u8, len: u32 }{
        .{ .fn_ptr = 0x0800FD94, .kind = 0, .len = 24 },
        .{ .fn_ptr = 0x0800FDCC, .kind = 1, .len = 64 },
        .{ .fn_ptr = 0x0800FDA4, .kind = 2, .len = 32 },
        .{ .fn_ptr = 0x0800FDA4, .kind = 2, .len = 20 },
    }) |tc| {
        for (0..64) |i| {
            rt.bus_write8(dst_nat +% @as(u32, @intCast(i)), 0xCC);
            rt.bus_write8(dst_int +% @as(u32, @intCast(i)), 0xCC);
        }
        switch (tc.kind) {
            0 => game.dma.cpuCopy16(src_addr, dst_nat, tc.len),
            1 => game.dma.cpuFastCopy32(src_addr, dst_nat, tc.len),
            else => game.dma.cpuCopyAuto(src_addr, dst_nat, tc.len),
        }
        _ = oracle.runInterp(tc.fn_ptr, .{ src_addr, dst_int, tc.len, 0 });
        for (0..64) |i| {
            try std.testing.expectEqual(
                rt.bus_read8(dst_int +% @as(u32, @intCast(i))),
                rt.bus_read8(dst_nat +% @as(u32, @intCast(i))),
            );
        }
    }

    // 4. crt: cStrcpyNative (0x0807A830), cStrcmpNative (0x0807A84C), cStrlenNative (0x0807A868), cMemsetNative (0x0807A87C), cMemcpyNative (0x0807A8A0)
    const str_a: u32 = 0x0203_3700;
    const str_b: u32 = 0x0203_3720;
    const str_c: u32 = 0x0203_3740;
    oracle.writeBytes(str_a, "ADVANCE_WARS\x00");
    _ = game.crt.cStrcpyNative(str_b, str_a);
    _ = oracle.runInterp(0x0807A830, .{ str_c, str_a, 0, 0 });
    for (0..16) |i| {
        try std.testing.expectEqual(rt.bus_read8(str_c +% @as(u32, @intCast(i))), rt.bus_read8(str_b +% @as(u32, @intCast(i))));
    }
    try std.testing.expectEqual(oracle.runInterp(0x0807A868, .{ str_a, 0, 0, 0 }), game.crt.cStrlenNative(str_a));
    try std.testing.expectEqual(@as(i32, @bitCast(oracle.runInterp(0x0807A84C, .{ str_a, str_b, 0, 0 }))), game.crt.cStrcmpNative(str_a, str_b));
    rt.bus_write8(str_b +% 3, 'Z');
    try std.testing.expectEqual(@as(i32, @bitCast(oracle.runInterp(0x0807A84C, .{ str_a, str_b, 0, 0 }))), game.crt.cStrcmpNative(str_a, str_b));

    _ = game.crt.cMemsetNative(dst_nat, 0x5A, 19);
    _ = oracle.runInterp(0x0807A87C, .{ dst_int, 0x5A, 19, 0 });
    _ = game.crt.cMemcpyNative(dst_nat +% 32, src_addr, 17);
    _ = oracle.runInterp(0x0807A8A0, .{ dst_int +% 32, src_addr, 17, 0 });
    for (0..64) |i| {
        try std.testing.expectEqual(rt.bus_read8(dst_int +% @as(u32, @intCast(i))), rt.bus_read8(dst_nat +% @as(u32, @intCast(i))));
    }
}




