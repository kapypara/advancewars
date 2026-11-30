//! Direct Native-vs-GBA-Interpreter differential oracle test suite (`zig build oracle-test`).
//! Seeds GBA WRAM directly on `game/aw.gba`, invokes each lifted `*Native` function side-by-side
//! against the real GBA Thumb/ARM interpreter at its ROM entrypoint, and verifies exact equality.

const std = @import("std");
const rt = @import("runtime");
const game = @import("game");

const types = game.types;
const co = game.co;
const map = game.map;
const pathfinding = game.pathfinding;
const unit = game.unit;
const battle = game.battle;
const turn = game.turn;

var oracle_initialized: bool = false;
var oracle_bx_depth: i32 = 0;

fn oracleCpuBx(target: u32) callconv(.c) void {
    rt.awre_run_iwram_function(target);
}

fn oracleRecompLookup(_: u32) u32 {
    return 0;
}

fn oracleRecompLookupFn(_: u32) ?*const fn () callconv(.c) void {
    return null;
}

fn ensureInit() void {
    if (oracle_initialized) return;
    rt.linkShardExports();
    rt.registerGameCallbacks(.{
        .bx_depth = &oracle_bx_depth,
        .cpu_bx = oracleCpuBx,
        .recomp_lookup = oracleRecompLookup,
        .recomp_lookup_fn = oracleRecompLookupFn,
    });
    _ = rt.dispParseArgs(&.{ "awre-oracle", "--headless" });
    if (!rt.gba_init_memory(0)) {
        @panic("oracle_test: gba_init_memory failed (missing embedded game/aw.gba)");
    }
    oracle_initialized = true;
}

fn resetWram() void {
    ensureInit();
    if (rt.ewram) |ptr| @memset(ptr[0..0x40000], 0);
    if (rt.iwram) |ptr| @memset(ptr[0..0x7800], 0);
    @memset(&rt.r, 0);
    rt.r[13] = 0x0300_7F00;
    rt.CPU_N = false;
    rt.CPU_Z = false;
    rt.CPU_C = false;
    rt.CPU_V = false;
}

fn runInterp(thumb_addr: u32, args: [4]u32) u32 {
    rt.r[0] = args[0];
    rt.r[1] = args[1];
    rt.r[2] = args[2];
    rt.r[3] = args[3];
    rt.r[13] = 0x0300_7F00;
    rt.awre_run_iwram_function(thumb_addr | 1);
    return rt.r[0];
}

fn readBytes(addr: u32, out: []u8) void {
    for (out, 0..) |*b, i| {
        b.* = rt.bus_read8(addr +% @as(u32, @intCast(i)));
    }
}

fn writeBytes(addr: u32, data: []const u8) void {
    for (data, 0..) |b, i| {
        rt.bus_write8(addr +% @as(u32, @intCast(i)), b);
    }
}

fn seedEntity(army_slot: u16, co_id: u8, active_flag: u8, flags_1c: u8) u32 {
    const base = rt.bus_read32(types.addr.entity_table_ptr);
    const addr = base +% @as(u32, army_slot) *% @as(u32, types.entity_stride);
    rt.bus_write8(addr +% @offsetOf(types.UnitEntity, "co_id"), co_id);
    rt.bus_write8(addr +% @offsetOf(types.UnitEntity, "active_flag"), active_flag);
    rt.bus_write8(addr +% @offsetOf(types.UnitEntity, "flags_1c"), flags_1c);
    return addr;
}

fn seedMapDimensions(width: u16, height: u16) u32 {
    const ws = rt.bus_read32(types.addr.camera_state_ptr);
    rt.bus_write16(ws, width);
    rt.bus_write16(ws +% 2, height);
    map.buildMapRowOffsetTableNative();
    return ws;
}

// ---------------------------------------------------------------------------
// Phase 8E — CO Power Effects, Terrain Defense, Attack Range & Transports
// ---------------------------------------------------------------------------

test "oracle 8E: CO terrain defense stars (all COs, powers, air/ground, cap)" {
    resetWram();
    const co_ids = [_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 };
    const unit_types = [_]u8{ 0, 2, 7, 16, 17 }; // Infantry, Recon, MdTank, Fighter(air), Bomber(air)
    const terrains = [_]i8{ 0, 1, 2, 3, 4, 5, 10, 14, 19 };

    for ([_]u8{ 0, 1 }) |co_enabled| {
        for (co_ids) |co_id| {
            for ([_]u8{ 0, 1 }) |active_flag| {
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_enabled);
                _ = seedEntity(1, co_id, active_flag, 0);
                for (unit_types) |utype| {
                    for (terrains) |tid| {
                        const native_res = co.getTerrainDefenseStarsNative(1, tid, utype);
                        const raw = runInterp(0x08022A58, .{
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
    resetWram();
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
                _ = seedEntity(1, co_id, power, 0);
                _ = seedEntity(2, co_id, power, 0);
                for ([_]u32{ unit_a, unit_b }) |uptr| {
                    for (test_types) |utype| {
                        for ([_]u16{ 0x0064, 0x0064 | (3 << 7) }) |hp_ammo| {
                            rt.bus_write8(uptr, utype);
                            rt.bus_write16(uptr +% 4, hp_ammo);

                            const nat_dir = co.canDirectUnitFireNative(uptr);
                            const int_dir = runInterp(0x08025714, .{ uptr, 0, 0, 0 }) != 0;
                            try std.testing.expectEqual(int_dir, nat_dir);

                            const nat_ind = co.canIndirectUnitFireNative(uptr);
                            const int_ind = runInterp(0x080257C8, .{ uptr, 0, 0, 0 }) != 0;
                            try std.testing.expectEqual(int_ind, nat_ind);
                        }
                    }
                }
            }
        }
    }
}

test "oracle 8E: loadCoTerrainMoveCosts across COs, CO power, weather, and unit types" {
    resetWram();
    const pf_buf = rt.bus_read32(types.addr.pathfinder_state_ptr);
    var nat_costs: [types.terrain_move_cost_count]u8 = undefined;
    var int_costs: [types.terrain_move_cost_count]u8 = undefined;

    for ([_]u8{ 0, 1 }) |co_enabled| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_enabled);
        for ([_]u8{ 0, 4, 5, 6 }) |co_id| {
            for ([_]u8{ 0, 1 }) |power| {
                _ = seedEntity(2, co_id, power, 0);
                rt.bus_write16(types.addr.active_army_slot_4870, 2);
                for ([_]u8{ 0, 1, 2 }) |weather| {
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, weather);
                    for ([_]u8{ 0, 1, 2, 6, 12, 16 }) |utype| {
                        @memset(&nat_costs, 0xAA);
                        writeBytes(pf_buf, &nat_costs);
                        pathfinding.loadCoTerrainMoveCostsNative(2, utype);
                        readBytes(pf_buf, &nat_costs);

                        @memset(&int_costs, 0x55);
                        writeBytes(pf_buf, &int_costs);
                        _ = runInterp(0x0801D098, .{ utype, 0, 0, 0 });
                        readBytes(pf_buf, &int_costs);

                        try std.testing.expectEqualSlices(u8, &int_costs, &nat_costs);
                    }
                }
            }
        }
    }
}

test "oracle 8E: army transport capability & unit loadability" {
    resetWram();
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);

    // canArmyTransportUnit (0x080254BC)
    for ([_]u8{ 0, 1 }) |enabled| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.transport_enabled_off, enabled);
        for ([_]u8{ 0, 2 }) |flags_1c| {
            _ = seedEntity(1, 0, 0, flags_1c);
            for ([_]u8{ 0, 4, 5, 13, 18 }) |utype| {
                const nat = unit.canArmyTransportUnitNative(utype, 1);
                const interp = runInterp(0x080254BC, .{ utype, 0, 1, 0 }) != 0;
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
                        const nat = unit.canUnitLoadUnitNative(t_idx, 3);
                        const interp = runInterp(0x08024594, .{ t_idx, 3, 0, 0 }) != 0;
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
    resetWram();
    const ws = seedMapDimensions(10, 8);
    var nat_rows: [16]u8 = undefined;
    var int_rows: [16]u8 = undefined;
    readBytes(ws +% types.MapWorkspace.row_table_off, &nat_rows);
    @memset(&int_rows, 0xFF);
    writeBytes(ws +% types.MapWorkspace.row_table_off, &int_rows);
    _ = runInterp(0x0801F140, .{ 0, 0, 0, 0 });
    readBytes(ws +% types.MapWorkspace.row_table_off, &int_rows);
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
    writeBytes(dst_buf, &nat_fog);
    map.initFogVisibilityLayerNative(dst_buf);
    readBytes(dst_buf, &nat_fog);

    @memset(&int_fog, 0x33);
    writeBytes(dst_buf, &int_fog);
    _ = runInterp(0x0801DF34, .{ dst_buf, 0, 0, 0 });
    readBytes(dst_buf, &int_fog);

    try std.testing.expectEqualSlices(u8, &int_fog, &nat_fog);
}

test "oracle 8F: canSupplyUnitAtTile, canJoinUnits, canTransportCarryType, countArmyUnits, resetActed" {
    resetWram();
    const ws = seedMapDimensions(8, 8);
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
            const nat = unit.canSupplyUnitAtTileNative(pt[0], pt[1]);
            const interp = runInterp(0x0802588C, .{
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
            const nat = unit.canJoinUnitsNative(join_a, other);
            const interp = runInterp(0x08024664, .{ join_a, other, 0, 0 }) != 0;
            try std.testing.expectEqual(interp, nat);
        }
    }
    rt.bus_write8(join_b +% 4, 50);
    rt.bus_write8(join_b +% 7, 1); // carried unit blocks join
    try std.testing.expectEqual(runInterp(0x08024664, .{ join_a, join_b, 0, 0 }) != 0, unit.canJoinUnitsNative(join_a, join_b));

    // 3. canTransportCarryType (0x08024614)
    for ([_]u8{ 5, 13, 6 }) |t_type| {
        rt.bus_write8(active_apc, t_type);
        for ([_]u8{ 0, 1 }) |ca| {
            for ([_]u8{ 0, 1 }) |cb| {
                rt.bus_write8(active_apc +% 7, ca);
                rt.bus_write8(active_apc +% 8, cb);
                for ([_]u8{ 0, 6, 16 }) |c_type| {
                    const nat = unit.canTransportCarryTypeNative(active_apc, c_type);
                    const interp = runInterp(0x08024614, .{ active_apc, c_type, 0, 0 }) != 0;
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
        try std.testing.expectEqual(runInterp(0x080238D0, .{ army_slot, 0, 0, 0 }), unit.countArmyUnitsNative(army_slot));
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
    readBytes(slice_addr, &snap_init);

    unit.resetActiveArmyUnitActedFlagsNative();
    readBytes(slice_addr, &snap_nat);

    writeBytes(slice_addr, &snap_init);
    _ = runInterp(0x08024544, .{ 0, 0, 0, 0 });
    readBytes(slice_addr, &snap_int);
    try std.testing.expectEqualSlices(u8, &snap_int, &snap_nat);
}

// ---------------------------------------------------------------------------
// Phase 8D — Pathfinding & Reachability Cluster
// ---------------------------------------------------------------------------

test "oracle 8D: pathfinding reachability, path reversal, layer fills & tile info lookup" {
    resetWram();
    const ws = seedMapDimensions(12, 10);
    const pf_buf = rt.bus_read32(types.addr.pathfinder_state_ptr);
    const grid_buf = ws +% types.MapWorkspace.fog_visibility_layer_off;

    // bindReachabilityGrid (0x0801D148)
    var nat_rows_buf: [48]u8 = undefined;
    var int_rows_buf: [48]u8 = undefined;
    pathfinding.bindReachabilityGridNative(grid_buf);
    readBytes(types.addr.reachability_rows, &nat_rows_buf);
    const nat_w = rt.bus_read8(pf_buf +% 0x20);
    const nat_h = rt.bus_read8(pf_buf +% 0x21);

    if (rt.iwram) |iw| @memset(iw[(types.addr.reachability_rows & 0x7FFF)..][0..48], 0);
    rt.bus_write8(pf_buf +% 0x20, 0);
    rt.bus_write8(pf_buf +% 0x21, 0);
    _ = runInterp(0x0801D148, .{ grid_buf, 0, 0, 0 });
    readBytes(types.addr.reachability_rows, &int_rows_buf);
    try std.testing.expectEqualSlices(u8, &int_rows_buf, &nat_rows_buf);
    try std.testing.expectEqual(rt.bus_read8(pf_buf +% 0x20), nat_w);
    try std.testing.expectEqual(rt.bus_read8(pf_buf +% 0x21), nat_h);

    // fillMapByteLayer (0x0801DEB8) & clearMapPathScratchLayer (0x0801D564)
    var nat_layer: [120]u8 = undefined;
    var int_layer: [120]u8 = undefined;
    pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
    readBytes(grid_buf, &nat_layer);
    pathfinding.fillMapByteLayerNative(grid_buf, 0x77);
    _ = runInterp(0x0801DEB8, .{ grid_buf, 0xFF, 0, 0 });
    readBytes(grid_buf, &int_layer);
    try std.testing.expectEqualSlices(u8, &int_layer, &nat_layer);

    const scratch_buf = ws +% types.MapWorkspace.path_scratch_layer_off;
    pathfinding.fillMapByteLayerNative(scratch_buf, 0x42);
    pathfinding.clearMapPathScratchLayerNative();
    readBytes(scratch_buf, &nat_layer);
    pathfinding.fillMapByteLayerNative(scratch_buf, 0x42);
    _ = runInterp(0x0801D564, .{ 0, 0, 0, 0 });
    readBytes(scratch_buf, &int_layer);
    try std.testing.expectEqualSlices(u8, &int_layer, &nat_layer);

    // markOrthogonalNeighborsReachable (0x0801DBCC)
    for ([_][2]i32{ .{ 0, 0 }, .{ 5, 5 }, .{ 11, 9 } }) |pt| {
        pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
        pathfinding.markOrthogonalNeighborsReachableNative(pt[0], pt[1]);
        readBytes(grid_buf, &nat_layer);

        pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
        _ = runInterp(0x0801DBCC, .{ @bitCast(pt[0]), @bitCast(pt[1]), 0, 0 });
        readBytes(grid_buf, &int_layer);
        try std.testing.expectEqualSlices(u8, &int_layer, &nat_layer);
    }

    // reversePathSteps (0x0801DE0C)
    const seq_addr: u32 = 0x0203_0000;
    const orig = [_]u8{ 0, 1, 2, 3, 0, 2 };
    var nat_path: [8]u8 = undefined;
    var int_path: [8]u8 = undefined;
    writeBytes(seq_addr, &orig);
    pathfinding.reversePathStepsNative(seq_addr, seq_addr + orig.len);
    readBytes(seq_addr, nat_path[0..7]);
    writeBytes(seq_addr, &orig);
    _ = runInterp(0x0801DE0C, .{ seq_addr, seq_addr + orig.len, 0, 0 });
    readBytes(seq_addr, int_path[0..7]);
    try std.testing.expectEqualSlices(u8, int_path[0..7], nat_path[0..7]);

    // findTileInfoIndex (0x0801DE88)
    const k0 = rt.bus_read32(types.addr.tile_info_table +% 4);
    const k10 = rt.bus_read32(types.addr.tile_info_table +% 10 * pathfinding.tile_info_stride +% 4);
    for ([_]u32{ k0, k10, 0xDEAD_BEEF }) |k| {
        const nat = pathfinding.findTileInfoIndexNative(k);
        const interp: u16 = @truncate(runInterp(0x0801DE88, .{ k, 0, 0, 0 }));
        try std.testing.expectEqual(interp, nat);
    }
}

// ---------------------------------------------------------------------------
// Phase 8B/8C — CO Meter, Combat Exchange, Map Cursor & Unit State Helpers
// ---------------------------------------------------------------------------

test "oracle 8B/8C: CO meters, funds, units, combat exchange, cursor, map tiles & turn phase" {
    resetWram();
    const ws = seedMapDimensions(10, 10);

    // CO meter set/get/clear/use-count saturation
    _ = seedEntity(0, 1, 1, 0);
    co.setCoMeterNative(0, 12_345);
    try std.testing.expectEqual(runInterp(0x0801C000, .{ 0, 0, 0, 0 }), co.getCoMeterNative(0));
    _ = runInterp(0x0801BF50, .{ 1, 99_999, 0, 0 });
    try std.testing.expectEqual(@as(u32, 99_999), co.getCoMeterNative(1));
    co.clearCoActiveFlagNative(0);
    const ent0 = seedEntity(2, 0, 1, 0);
    _ = runInterp(0x0801BFE8, .{ 2, 0, 0, 0 });
    try std.testing.expectEqual(@as(u8, 0), rt.bus_read8(ent0 +% @offsetOf(types.UnitEntity, "active_flag")));

    rt.bus_write8(ent0 +% @offsetOf(types.UnitEntity, "counter25"), 0xFE);
    co.incrementCoUseCountNative(2);
    try std.testing.expectEqual(@as(u8, 0xFF), rt.bus_read8(ent0 +% @offsetOf(types.UnitEntity, "counter25")));
    co.incrementCoUseCountNative(2);
    try std.testing.expectEqual(@as(u8, 0xFF), rt.bus_read8(ent0 +% @offsetOf(types.UnitEntity, "counter25")));

    // addArmyFunds clamping (0x08024154)
    const ebase = rt.bus_read32(types.addr.entity_table_ptr);
    rt.bus_write32(ebase, 990_000);
    unit.addArmyFundsNative(0, 20_000);
    const nat_funds = rt.bus_read32(ebase);
    rt.bus_write32(ebase, 990_000);
    _ = runInterp(0x08024154, .{ 0, 20_000, 0, 0 });
    try std.testing.expectEqual(rt.bus_read32(ebase), nat_funds);

    // countAliveArmies (0x08024884)
    rt.bus_write8(types.addr.army_alive_table + 1, 1);
    rt.bus_write8(types.addr.army_alive_table + 3, 1);
    try std.testing.expectEqual(@as(u32, unit.countAliveArmiesNative()), runInterp(0x08024884, .{ 0, 0, 0, 0 }));

    // getUnitDescriptorEntry (0x08024CC0) & hasUnitCapability (0x08025874)
    try std.testing.expectEqual(runInterp(0x08024CC0, .{ 5, 0, 0, 0 }), unit.getUnitDescriptorEntryNative(5));
    const u_base = rt.bus_read32(types.addr.unit_list_ptr);
    rt.bus_write8(u_base, 0);
    try std.testing.expectEqual(runInterp(0x08025874, .{ u_base, 0, 0, 0 }) != 0, unit.hasUnitCapabilityNative(u_base));
    rt.bus_write8(u_base, 6);
    try std.testing.expectEqual(runInterp(0x08025874, .{ u_base, 0, 0, 0 }) != 0, unit.hasUnitCapabilityNative(u_base));

    // initUnitRecordSupply (0x080241DC) & createAndRegisterUnit (0x0802425C) & clearAllUnitSlots (0x080244FC)
    unit.clearAllUnitSlotsNative();
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    rt.bus_write16(types.addr.active_cursor_state, 0);
    const created_nat = unit.createAndRegisterUnitNative(4, 5, 6);
    var rec_nat: [types.unit_record_stride]u8 = undefined;
    readBytes(created_nat, &rec_nat);

    _ = runInterp(0x080244FC, .{ 0, 0, 0, 0 });
    const created_int = runInterp(0x0802425C, .{ 4, 5, 6, 0 });
    var rec_int: [types.unit_record_stride]u8 = undefined;
    readBytes(created_int, &rec_int);
    try std.testing.expectEqual(created_int, created_nat);
    try std.testing.expectEqualSlices(u8, &rec_int, &rec_nat);

    // snapshotArmyTeamIds (0x0803FB18)
    for (0..5) |i| {
        rt.bus_write8(ebase +% @as(u32, @intCast(i)) *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "army_id"), @intCast(i + 1));
    }
    var snap_a: [5]u8 = undefined;
    var snap_b: [5]u8 = undefined;
    unit.snapshotArmyTeamIdsNative();
    readBytes(types.addr.ai_army_team_snapshot, &snap_a);
    writeBytes(types.addr.ai_army_team_snapshot, &.{ 0, 0, 0, 0, 0 });
    _ = runInterp(0x0803FB18, .{ 0, 0, 0, 0 });
    readBytes(types.addr.ai_army_team_snapshot, &snap_b);
    try std.testing.expectEqualSlices(u8, &snap_b, &snap_a);

    // initUnitRecordSupply standalone for Infantry(0), Mech(1), Bazooka/etc(2,3) & full-50 allocArmyUnitSlot
    for ([_]i8{ 0, 1, 2, 3, 6 }) |utype| {
        var r_nat: [types.unit_record_stride]u8 = undefined;
        var r_int: [types.unit_record_stride]u8 = undefined;
        const slot_t = u_base +% 12 * 30;
        rt.bus_write8(slot_t +% @offsetOf(types.UnitRecord, "state_flags"), 0xFF);
        unit.initUnitRecordSupplyNative(slot_t, utype);
        readBytes(slot_t, &r_nat);
        rt.bus_write8(slot_t +% @offsetOf(types.UnitRecord, "state_flags"), 0xFF);
        _ = runInterp(0x080241DC, .{ slot_t, @bitCast(@as(i32, utype)), 0, 0 });
        readBytes(slot_t, &r_int);
        try std.testing.expectEqualSlices(u8, &r_int, &r_nat);
    }

    // clearUnitMovedFlags (0x08026020) & commitUnitMoveOrigin (0x08026048)
    rt.bus_write32(types.addr.unit_move_origin, 0x0003_0002);
    rt.bus_write32(types.addr.unit_move_target, 0x0004_0002);
    rt.bus_write32(types.addr.active_unit_ptr, u_base +% 12 * 5);
    rt.bus_write8(u_base +% 12 * 5 +% @offsetOf(types.UnitRecord, "state_flags"), 0xFF);
    unit.clearUnitMovedFlagsNative();
    const sf_nat = rt.bus_read8(u_base +% 12 * 5 +% @offsetOf(types.UnitRecord, "state_flags"));
    rt.bus_write8(u_base +% 12 * 5 +% @offsetOf(types.UnitRecord, "state_flags"), 0xFF);
    _ = runInterp(0x08026020, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read8(u_base +% 12 * 5 +% @offsetOf(types.UnitRecord, "state_flags")), sf_nat);

    unit.commitUnitMoveOriginNative();
    const orig_nat = rt.bus_read16(types.addr.unit_move_origin);
    rt.bus_write16(types.addr.unit_move_origin, 0);
    _ = runInterp(0x08026048, .{ 0, 0, 0, 0 });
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
    readBytes(atk_ctx, &init_ctx);
    battle.applyScaledDamageNative(def_ctx, atk_ctx);
    var nat_dmg_ctx: [0x60]u8 = undefined;
    readBytes(atk_ctx, &nat_dmg_ctx);
    writeBytes(atk_ctx, &init_ctx);
    _ = runInterp(0x080234A0, .{ def_ctx, atk_ctx, 0, 0 });
    var int_dmg_ctx: [0x60]u8 = undefined;
    readBytes(atk_ctx, &int_dmg_ctx);
    try std.testing.expectEqualSlices(u8, &int_dmg_ctx, &nat_dmg_ctx);

    writeBytes(atk_ctx, &init_ctx);
    battle.resolveCombatExchangeNative(atk_ctx, def_ctx);
    battle.normalizeCombatRemainingHpNative(atk_ctx, def_ctx);
    var nat_ctx: [0x60]u8 = undefined;
    readBytes(atk_ctx, &nat_ctx);

    writeBytes(atk_ctx, &init_ctx);
    _ = runInterp(0x080234CC, .{ atk_ctx, def_ctx, 0, 0 });
    _ = runInterp(0x08023508, .{ atk_ctx, def_ctx, 0, 0 });
    var int_ctx: [0x60]u8 = undefined;
    readBytes(atk_ctx, &int_ctx);
    try std.testing.expectEqualSlices(u8, &int_ctx, &nat_ctx);

    // Map cursor, occupancy & tile helpers + turn phase
    map.setMapCursorTileAndPixelNative(3, 4);
    try std.testing.expectEqual(@as(u16, 48), rt.bus_read16(types.addr.cursor_x_px));
    try std.testing.expectEqual(@as(u16, 64), rt.bus_read16(types.addr.cursor_y_px));
    map.saveMapCursorTileNative();
    map.setMapCursorPixelNative(99, 111);
    const px_nat = rt.bus_read32(types.addr.cursor_x_px);
    _ = runInterp(0x0802055C, .{ 99, 111, 0, 0 });
    try std.testing.expectEqual(rt.bus_read32(types.addr.cursor_x_px), px_nat);
    _ = runInterp(0x08020538, .{ 7, 8, 0, 0 });
    map.restoreMapCursorTileNative(types.addr.cursor_tile_x);
    try std.testing.expectEqual(@as(u16, 3), rt.bus_read16(types.addr.cursor_tile_x));
    try std.testing.expectEqual(@as(u16, 4), rt.bus_read16(types.addr.cursor_tile_y));
    map.syncMapCursorPixelFromTileNative();
    const sync_px_nat = rt.bus_read32(types.addr.cursor_x_px);
    rt.bus_write32(types.addr.cursor_x_px, 0);
    _ = runInterp(0x08020568, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read32(types.addr.cursor_x_px), sync_px_nat);

    rt.bus_write16(types.addr.unit_move_target, 2);
    rt.bus_write16(types.addr.unit_move_target +% 2, 3);
    const row3 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 3));
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, row3 + 2), 0);
    try std.testing.expectEqual(runInterp(0x0802DA30, .{ 0, 0, 0, 0 }) != 0, map.isMoveTargetTileOccupiedNative());
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, row3 + 2), 1);
    try std.testing.expectEqual(runInterp(0x0802DA30, .{ 0, 0, 0, 0 }) != 0, map.isMoveTargetTileOccupiedNative());

    map.setMapTerrainTileNative(2, 3, 0x0207);
    const t_nat = rt.bus_read16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, row3 + 2));
    _ = runInterp(0x08000D68, .{ 2, 3, 0x0207, 0 });
    const t_int = rt.bus_read16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, row3 + 2));
    try std.testing.expectEqual(t_int, t_nat);

    rt.bus_write16(types.addr.turn_phase, 4);
    turn.enterBattlePhase0xDNative();
    const pend_nat = rt.bus_read16(types.addr.pending_turn_phase);
    const cur_nat = rt.bus_read16(types.addr.turn_phase);
    rt.bus_write16(types.addr.turn_phase, 4);
    rt.bus_write16(types.addr.pending_turn_phase, 0);
    _ = runInterp(0x08028B80, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read16(types.addr.pending_turn_phase), pend_nat);
    try std.testing.expectEqual(rt.bus_read16(types.addr.turn_phase), cur_nat);
}

// ---------------------------------------------------------------------------
// Phase 9B — BFS Node Enqueue, Diamond Fills, Frontier Dilation & Attack Range
// ---------------------------------------------------------------------------

test "oracle 9B: BFS node enqueue, diamond fills, frontier dilation & unit attack-range rings" {
    resetWram();
    const ws = seedMapDimensions(10, 8);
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
        readBytes(grid_buf, &nat_grid);

        // Seed identically for GBA Interpreter
        pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
        rt.bus_write8(rt.bus_read32(types.addr.reachability_rows +% (@as(u32, c.cy) << 2)) +% c.cx, c.cur_cost);
        if (ny < 8 and nx < 10) {
            rt.bus_write8(rt.bus_read32(types.addr.reachability_rows +% (@as(u32, ny) << 2)) +% nx, c.dst_old_cost);
        }
        rt.bus_write32(types.addr.bfs_queue_count, c.q_count);
        rt.bus_write32(types.addr.bfs_queue_tail_ptr, queue_base_addr);
        rt.bus_write32(queue_base_addr, 0);

        _ = runInterp(0x0801CF1C, .{ @as(u32, @truncate(idx & 0xFF)), c.dx, c.dy, 0 });
        var int_grid: [80]u8 = undefined;
        readBytes(grid_buf, &int_grid);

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
            readBytes(grid_buf, &nat_buf);

            pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
            _ = runInterp(0x0801D1E8, .{ pt[0], pt[1], rad, 7 });
            readBytes(grid_buf, &int_buf);
            try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);
        }
    }

    for ([_][2]i16{ .{ -1, 2 }, .{ 0, 0 }, .{ 5, 4 }, .{ 10, 8 } }) |pt| {
        for ([_]i16{ -1, 0, 2, 4 }) |rad| {
            pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
            pathfinding.fillReachabilityDiamondSignedNative(pt[0], pt[1], rad, 1);
            readBytes(grid_buf, &nat_buf);

            pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
            _ = runInterp(0x0801D6C4, .{
                @bitCast(@as(i32, pt[0])),
                @bitCast(@as(i32, pt[1])),
                @bitCast(@as(i32, rad)),
                1,
            });
            readBytes(grid_buf, &int_buf);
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
    readBytes(grid_buf, &nat_buf);
    init_island(grid_buf);
    _ = runInterp(0x0801D2EC, .{ 2, 0, 0, 0 });
    readBytes(grid_buf, &int_buf);
    try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);

    init_island(grid_buf);
    pathfinding.expandReachableFrontierByOneNative();
    readBytes(grid_buf, &nat_buf);
    init_island(grid_buf);
    _ = runInterp(0x0801D5F0, .{ 0, 0, 0, 0 });
    readBytes(grid_buf, &int_buf);
    try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);

    // 4. markUnitAttackRangeSigned (0x0801D7B8) & markUnitAttackRangeRing (0x0801DAE0)
    const test_u = unit_list +% 2 * 12; // Army 1
    for ([_]u8{ 0, 1 }) |co_enabled| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_enabled);
        for ([_]u8{ 0, 2 }) |co_id| {
            for ([_]u8{ 0, 1 }) |power| {
                _ = seedEntity(1, co_id, power, 0);
                for ([_]u8{ 0, 10, 11 }) |utype| { // Infantry, Artillery, Rockets
                    rt.bus_write8(test_u, utype);
                    for ([_][2]i16{ .{ 4, 4 }, .{ 0, 1 } }) |pt| {
                        pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
                        pathfinding.markUnitAttackRangeSignedNative(pt[0], pt[1], test_u);
                        readBytes(grid_buf, &nat_buf);
                        pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
                        _ = runInterp(0x0801D7B8, .{
                            @bitCast(@as(i32, pt[0])),
                            @bitCast(@as(i32, pt[1])),
                            test_u,
                            0,
                        });
                        readBytes(grid_buf, &int_buf);
                        try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);

                        const ucx: u16 = @intCast(pt[0]);
                        const ucy: u16 = @intCast(pt[1]);
                        pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
                        pathfinding.markUnitAttackRangeRingNative(ucx, ucy, test_u);
                        readBytes(grid_buf, &nat_buf);
                        pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
                        _ = runInterp(0x0801DAE0, .{ ucx, ucy, test_u, 0 });
                        readBytes(grid_buf, &int_buf);
                        try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);
                    }
                }
            }
        }
    }
}
