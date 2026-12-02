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
const math = game.math;
const turn = game.turn;
const ai = game.ai;

var oracle_initialized: bool = false;
var oracle_bx_depth: i32 = 0;

fn oracleCpuBx(target: u32) callconv(.c) void {
    rt.run_rom_function(target);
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

pub fn resetWram() void {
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

pub fn runInterp(thumb_addr: u32, args: [4]u32) u32 {
    rt.r[0] = args[0];
    rt.r[1] = args[1];
    rt.r[2] = args[2];
    rt.r[3] = args[3];
    rt.r[13] = 0x0300_7F00;
    rt.run_rom_function(thumb_addr | 1);
    return rt.r[0];
}

pub fn runInterpStack(thumb_addr: u32, args: [4]u32, stack_args: []const u32) u32 {
    rt.r[0] = args[0];
    rt.r[1] = args[1];
    rt.r[2] = args[2];
    rt.r[3] = args[3];
    const sp = 0x0300_7F00 -% @as(u32, @intCast(stack_args.len * 4));
    for (stack_args, 0..) |v, i| {
        rt.bus_write32(sp +% @as(u32, @intCast(i * 4)), v);
    }
    rt.r[13] = sp;
    rt.run_rom_function(thumb_addr | 1);
    return rt.r[0];
}

pub fn readBytes(addr: u32, out: []u8) void {
    for (out, 0..) |*b, i| {
        b.* = rt.bus_read8(addr +% @as(u32, @intCast(i)));
    }
}

pub fn writeBytes(addr: u32, data: []const u8) void {
    for (data, 0..) |b, i| {
        rt.bus_write8(addr +% @as(u32, @intCast(i)), b);
    }
}

pub fn seedEntity(army_slot: u16, co_id: u8, active_flag: u8, flags_1c: u8) u32 {
    const base = rt.bus_read32(types.addr.entity_table_ptr);
    const addr = base +% @as(u32, army_slot) *% @as(u32, types.entity_stride);
    rt.bus_write8(addr +% @offsetOf(types.UnitEntity, "co_id"), co_id);
    rt.bus_write8(addr +% @offsetOf(types.UnitEntity, "active_flag"), active_flag);
    rt.bus_write8(addr +% @offsetOf(types.UnitEntity, "flags_1c"), flags_1c);
    return addr;
}

pub fn seedMapDimensions(width: u16, height: u16) u32 {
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

// ---------------------------------------------------------------------------
// Phase 9C — Full Combat Damage Formula, Luck & Outcome Lifting
// ---------------------------------------------------------------------------

test "oracle 9C: full combat damage formula, luck, simulation, counterattack & outcome" {
    resetWram();

    const ws = seedMapDimensions(10, 10);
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
    _ = seedEntity(1, 0, 0, 0);
    _ = seedEntity(2, 1, 1, 0);
    const terrains = [_]u8{ 0x01, 0x03, 0x04, 0x06, 0x08, 0x0F };
    for (terrains, 0..) |tid, ti| {
        const tx: u8 = @intCast(ti + 1);
        setTerrain(ws, tx, 2, tid);
        for ([_]u8{ 1, 16 }) |utype| { // Infantry (ground), Fighter (air)
            for ([_]u8{ 0, 1 }) |power| {
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
                _ = seedEntity(1, 4, power, 0); // Kanbei (defense stars/boost checks)
                _ = writeUnit(unit_list, 3, utype, 0, tx, 2, 85, 7, 40, 0);

                var nat_ctx: [0x1A]u8 = undefined;
                var int_ctx: [0x1A]u8 = undefined;
                @memset(&nat_ctx, 0x5A);
                writeBytes(atk_ctx, &nat_ctx);
                battle.initBattleSideCtxNative(atk_ctx, 3);
                readBytes(atk_ctx, &nat_ctx);

                @memset(&int_ctx, 0x5A);
                writeBytes(atk_ctx, &int_ctx);
                _ = runInterp(0x08022B6C, .{ atk_ctx, 3, 0, 0 });
                readBytes(atk_ctx, &int_ctx);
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
                    writeBytes(ac, &zeros);
                    writeBytes(dc, &zeros);
                    rt.bus_write32(ac, au);
                    rt.bus_write32(dc, du);
                    rt.bus_write16(ac +% 0x0A, am);
                }
            }.f;

            var nat: [0x1A]u8 = undefined;
            var int: [0x1A]u8 = undefined;
            seed(a_ctx, d_ctx, a_uptr, d_uptr, init_ammo);
            battle.computeWeaponBaseDamageNative(a_ctx, d_ctx, dist, is_atk);
            readBytes(a_ctx, &nat);

            seed(a_ctx, d_ctx, a_uptr, d_uptr, init_ammo);
            _ = runInterp(0x08022BFC, .{
                a_ctx,
                d_ctx,
                @bitCast(@as(i32, dist)),
                is_atk,
            });
            readBytes(a_ctx, &int);
            try std.testing.expectEqualSlices(u8, &int, &nat);
        }
    }.cmp;

    // Dist=1 primary/secondary, out-of-ammo fallback, indirect is_attacker=0/1, Grit range bonus, submerged sub, all 12 COs x power x co_enabled
    for ([_]u8{ 0, 1 }) |co_en| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_en);
        var co_id: u8 = 0;
        while (co_id <= 11) : (co_id += 1) {
            for ([_]u8{ 0, 1 }) |pwr| {
                _ = seedEntity(1, co_id, pwr, 0);
                _ = seedEntity(2, (co_id + 3) % 12, pwr ^ 1, 0);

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
                _ = seedEntity(1, co_case.co_id, co_case.pwr, 0);
                for ([_]u8{ 0, 1, 10, 11, 55, 91, 100 }) |hp| {
                    for ([_]i16{ 0, 5, 55, 120 }) |cpow| {
                        const u_p = writeUnit(unit_list, 1, 5, 0, 2, 2, hp, 9, 50, 0);
                        const seed_ctx = struct {
                            fn f(ctx: u32, u: u32, c: i16) void {
                                var init_bytes: [0x1A]u8 = @splat(0);
                                init_bytes[0x16] = 0x77; // verify max_attack_power untouched when atk==0
                                init_bytes[0x17] = 0x33;
                                writeBytes(ctx, &init_bytes);
                                rt.bus_write32(ctx, u);
                                rt.bus_write16(ctx +% 0x06, 20);
                                rt.bus_write16(ctx +% 0x10, @bitCast(c));
                            }
                        }.f;

                        var nat: [0x1A]u8 = undefined;
                        var int: [0x1A]u8 = undefined;

                        rt.bus_write32(types.addr.rng_seed, 0x1234_5678);
                        seed_ctx(atk_ctx, u_p, cpow);
                        battle.computeSidePowerAndLuckNative(atk_ctx);
                        readBytes(atk_ctx, &nat);
                        const nat_rng = rt.bus_read32(types.addr.rng_seed);

                        rt.bus_write32(types.addr.rng_seed, 0x1234_5678);
                        seed_ctx(atk_ctx, u_p, cpow);
                        _ = runInterp(0x080232C8, .{ atk_ctx, 0, 0, 0 });
                        readBytes(atk_ctx, &int);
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
    _ = seedEntity(1, 0, 1, 0);
    _ = seedEntity(2, 4, 0, 0);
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
        battle.simulateCombatNative(2, 65, pos_ptr);
        readBytes(atk_ctx, &nat_a);
        readBytes(def_ctx, &nat_d);
        const nat_rng = rt.bus_read32(types.addr.rng_seed);
        const nat_ax = rt.bus_read8(pt_n.a +% 2);
        const nat_ay = rt.bus_read8(pt_n.a +% 3);

        const pt_i = seed_sim(unit_list, sc, 0x00AB_CDEF);
        _ = runInterp(0x08023550, .{ 2, 65, pos_ptr, 0 });
        readBytes(atk_ctx, &int_a);
        readBytes(def_ctx, &int_d);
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
                    battle.updateCombatUnitBit7Native(atk_ctx, def_ctx);
                    const n_fa = rt.bus_read8(ua +% 6);
                    const n_fb = rt.bus_read8(ub +% 6);

                    _ = writeUnit(unit_list, 1, 5, 0, 1, 1, 95, 9, fuel_a, 0);
                    _ = writeUnit(unit_list, 65, 5, 0, 2, 1, 85, 9, fuel_b, 0);
                    _ = runInterp(0x0802365C, .{ atk_ctx, def_ctx, 0, 0 });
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
        battle.recordArmyCombatKillNative(1);
        const nk = rt.bus_read16(ea +% @as(u32, @offsetOf(types.UnitEntity, "kill_count")));
        const nm = rt.bus_read16(ea +% @as(u32, @offsetOf(types.UnitEntity, "max_kill_count")));

        rt.bus_write16(ea +% @as(u32, @offsetOf(types.UnitEntity, "kill_count")), kc.init_k);
        rt.bus_write16(ea +% @as(u32, @offsetOf(types.UnitEntity, "max_kill_count")), kc.init_m);
        _ = runInterp(0x08024B88, .{ 1, 0, 0, 0 });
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
        const dead_surv = battle.applyCombatHpAmmoNative(atk_ctx);
        const n_word = rt.bus_read16(u_surv +% 4);
        try std.testing.expect(!dead_surv);

        _ = writeUnit(unit_list, 1, 3, 0, 2, 2, 100, 9, 40, preserve_flags);
        _ = runInterp(0x08023734, .{ atk_ctx, 0, 0, 0 });
        const i_word = rt.bus_read16(u_surv +% 4);
        try std.testing.expectEqual(i_word, n_word);
    }

    const u_ko = writeUnit(unit_list, 1, 3, 0, 2, 2, 50, 5, 40, 0xA800);
    rt.bus_write32(atk_ctx, u_ko);
    rt.bus_write16(atk_ctx +% 0x08, 0);
    rt.bus_write16(atk_ctx +% 0x0A, 3);
    const dead_ko = battle.applyCombatHpAmmoNative(atk_ctx);
    try std.testing.expect(dead_ko);
    try std.testing.expectEqual(@as(u8, 0), rt.bus_read8(u_ko +% 4) & 0x7F);
    try std.testing.expectEqual(@as(u16, 3), types.UnitRecord.primaryAmmo(rt.bus_read16(u_ko +% 4)));
    try std.testing.expectEqual(@as(u16, 0xA800), rt.bus_read16(u_ko +% 4) & 0xF800);
}

// ---------------------------------------------------------------------------
// Phase 9D — Capture, Property Income & Repair/Resupply Execution
// ---------------------------------------------------------------------------

test "oracle 9D: capture/property income, HQ status, team alliances & repair/resupply" {
    resetWram();

    const ws = seedMapDimensions(8, 6);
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
        unit.spendArmyFundsNative(1, sc.cost);
        const ng = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")));
        const ns = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")));

        rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), sc.gold);
        rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")), sc.spent);
        _ = runInterp(0x08024128, .{ 1, sc.cost, 0, 0 });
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
                unit.consumeUnitFuelNative(u, amt);
                const nf = rt.bus_read8(u +% 6);

                _ = writeUnit(unit_list, 1, 5, 100, 9, cur_fuel | bit7, 0);
                _ = runInterp(0x0802417C, .{ u, amt, 0, 0 });
                const inf = rt.bus_read8(u +% 6);
                try std.testing.expectEqual(inf, nf);
            }
        }
    }

    // 3. armyHasHqNative (0x08025194)
    for ([_]u8{ 0x00, 0x04, 0x7F, 0x80, 0xFF }) |hqx| {
        const ea = entityPtr(entity_tbl, 2);
        rt.bus_write8(ea +% @as(u32, @offsetOf(types.UnitEntity, "hq_x")), hqx);
        const nh = @intFromBool(unit.armyHasHqNative(2));
        const ih = runInterp(0x08025194, .{ 2, 0, 0, 0 });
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
            const n_h = @intFromBool(unit.areArmiesHostileNative(a, b));
            const i_h = runInterp(0x080253D4, .{ a, b, 0, 0 });
            try std.testing.expectEqual(i_h, n_h);
        }
    }

    const sample_units = [_]i16{ 0, 1, 63, 64, 128, 192 };
    for (sample_units) |ua| {
        try std.testing.expectEqual(
            runInterp(0x08025410, .{ @bitCast(@as(i32, ua)), 0, 0, 0 }),
            @intFromBool(unit.isUnitAlliedWithActiveArmyNative(ua)),
        );
        for (sample_units) |ub| {
            try std.testing.expectEqual(
                runInterp(0x0802544C, .{ @bitCast(@as(i32, ua)), @bitCast(@as(i32, ub)), 0, 0 }),
                @intFromBool(unit.areUnitsSameTeamNative(ua, ub)),
            );
        }
        for ([_]u8{ 0, 1, 2, 3, 4 }) |owner| {
            const tb: u8 = (owner << 5) | 0x06;
            try std.testing.expectEqual(
                runInterp(0x08025484, .{ @as(u16, @bitCast(ua)), tb, 0, 0 }),
                @intFromBool(unit.isUnitAlliedWithTileOwnerNative(@bitCast(ua), tb)),
            );
        }
    }

    // 5. getPropertyIncomeValueNative (0x08025138)
    for ([_]u32{ 1000, 2000 }) |fpp| {
        rt.bus_write32(types.addr.battle_ui_state +% types.BattleUiState.funds_per_property_off, fpp);
        var tid: u8 = 0;
        while (tid <= 25) : (tid += 1) {
            try std.testing.expectEqual(
                runInterp(0x08025138, .{ tid, 0, 0, 0 }),
                map.getPropertyIncomeValueNative(tid),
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
    map.recountAllArmyPropertiesNative();
    readBytes(entity_tbl, &nat_ents);

    clearAndSeedMap(ws, &prop_layout);
    _ = runInterp(0x080251BC, .{ 0, 0, 0, 0 });
    readBytes(entity_tbl, &int_ents);
    try std.testing.expectEqualSlices(u8, &int_ents, &nat_ents);
    try std.testing.expect(!unit.armyHasHqNative(2));
    try std.testing.expect(unit.armyHasHqNative(1));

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
                _ = seedEntity(1, ic.co_id, 0, 0);
                rt.bus_write16(types.addr.active_cursor_state, 1);
                const e1 = entityPtr(entity_tbl, 1);
                rt.bus_write32(e1 +% @as(u32, @offsetOf(types.UnitEntity, "daily_income")), ic.daily_inc);

                rt.bus_write32(e1 +% @as(u32, @offsetOf(types.UnitEntity, "gold")), ic.init_gold);
                map.grantActiveArmyTurnIncomeNative();
                const ng = rt.bus_read32(e1 +% @as(u32, @offsetOf(types.UnitEntity, "gold")));

                rt.bus_write32(e1 +% @as(u32, @offsetOf(types.UnitEntity, "gold")), ic.init_gold);
                _ = runInterp(0x08025310, .{ 0, 0, 0, 0 });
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
                    const nc = unit.resupplyUnitAmmoNative(u, paid);
                    const nw = rt.bus_read16(u +% 4);
                    const ng = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")));
                    const ns = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")));

                    rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), gold);
                    rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")), 0);
                    _ = writeUnit(unit_list, 1, 3, hp, cur_ammo, 20, 0xA800);
                    const ic = runInterp(0x08029C1C, .{ u, paid, 0, 0 });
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
                    const nc = unit.resupplyUnitFuelNative(u, paid);
                    const nf = rt.bus_read8(u +% 6);
                    const ng = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")));

                    rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), gold);
                    rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")), 0);
                    _ = writeUnit(unit_list, 1, 3, hp, 8, cur_fuel | 0x80, 0);
                    const ic = runInterp(0x08029CEC, .{ u, paid, 0, 0 });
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
            _ = seedEntity(1, co_id, 0, 0);
            for ([_]u8{ 0, 1 }) |paid| {
                for ([_]u32{ 0, 1000, 50_000 }) |gold| {
                    for ([_]u16{ 0, 1, 2 }) |steps| {
                        for ([_]u8{ 0, 63, 85, 95, 100 }) |hp| {
                            const ea = entityPtr(entity_tbl, 1);
                            rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), gold);
                            rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")), 0);
                            const u = writeUnit(unit_list, 1, 5, hp, 9, 40, 0x0080); // Tank
                            const nc = unit.repairUnitHpNative(u, steps, paid);
                            const nw = rt.bus_read8(u +% 4);
                            const ng = rt.bus_read32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")));

                            rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "gold")), gold);
                            rt.bus_write32(ea +% @as(u32, @offsetOf(types.UnitEntity, "total_spent")), 0);
                            _ = writeUnit(unit_list, 1, 5, hp, 9, 40, 0x0080);
                            const ic = runInterp(0x08029D9C, .{ u, steps, paid, 0 });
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
        const nc = unit.resupplyTransportCargoNative(tr_n);
        readBytes(u1_addr, &nat_c1);
        readBytes(u2_addr, &nat_c2);

        const tr_i = setupCargo(unit_list, tc.t_type, tc.c0, tc.c1);
        const ic = runInterp(0x0802A7A4, .{ tr_i, 0, 0, 0 });
        readBytes(u1_addr, &int_c1);
        readBytes(u2_addr, &int_c2);

        try std.testing.expectEqual(ic, nc);
        try std.testing.expectEqualSlices(u8, &int_c1, &nat_c1);
        try std.testing.expectEqualSlices(u8, &int_c2, &nat_c2);
    }
}

// ---------------------------------------------------------------------------
// Phase 9E — Fog of War, Vision Propagation, Forest/Reef Stealth & Submarine Detection
// ---------------------------------------------------------------------------

test "oracle 9E: Fog of War, vision propagation, forest/reef stealth & submarine detection" {
    resetWram();

    const ws = seedMapDimensions(10, 10);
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
        const na = unit.isArmyAliveNative(a);
        const ia: u8 = @truncate(runInterp(0x08024CD0, .{ a, 0, 0, 0 }));
        try std.testing.expectEqual(ia, na);
        for ([_]u16{ 1, 2, 3, 4 }) |b| {
            const nr = unit.getArmyTeamRelationNative(a, b);
            const ir: u16 = @truncate(runInterp(0x0801E038, .{ a, b, 0, 0 }));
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

            const nh = unit.hasOtherHumanTeammateNative(active);
            const ih: u8 = @truncate(runInterp(0x0801E07C, .{ active, 0, 0, 0 }));
            try std.testing.expectEqual(ih, nh);

            const nm = unit.hasMultipleHostileHumanTeamsNative(active);
            const im: u8 = @truncate(runInterp(0x0801E0E4, .{ active, 0, 0, 0 }));
            try std.testing.expectEqual(im, nm);

            var nat_masks: [5]u8 = undefined;
            var int_masks: [5]u8 = undefined;
            map.updateArmyFogViewerMasksNative();
            for (0..5) |s| nat_masks[s] = rt.bus_read8(entityPtr(entity_tbl, @intCast(s)) +% @offsetOf(types.UnitEntity, "flags_1c"));
            const np = rt.bus_read16(types.addr.fog_layer_primary_idx);
            const ns = rt.bus_read16(types.addr.fog_layer_secondary_idx);

            _ = runInterp(0x0801E188, .{ 0, 0, 0, 0 });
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
    map.markFogShroudedDiamondOnReachGridNative(4, 4, 3, 2);
    readBytes(reach_buf, &nat_reach);
    pathfinding.fillMapByteLayerNative(reach_buf, 0xFF);
    _ = runInterp(0x0801E378, .{ 4, 4, 3, 2 });
    readBytes(reach_buf, &int_reach);
    try std.testing.expectEqualSlices(u8, &int_reach, &nat_reach);

    // markUnitFogAttackRange across direct Tank(5), indirect Rockets(11) w/ Grit(CO 2) power on/off
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
    for ([_]u8{ 5, 11 }) |utype| {
        for ([_]u8{ 0, 1 }) |pwr| {
            setupEntityFull(entity_tbl, 1, 1, 0, 1, 2, pwr);
            const u = writeUnit(unit_list, 1, utype, 0, 1, 2);
            pathfinding.fillMapByteLayerNative(reach_buf, 0xFF);
            map.markUnitFogAttackRangeNative(1, 2, u);
            readBytes(reach_buf, &nat_reach);

            pathfinding.fillMapByteLayerNative(reach_buf, 0xFF);
            _ = runInterp(0x0801E5F8, .{ 1, 2, u, 0 });
            readBytes(reach_buf, &int_reach);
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
                const ns = map.isAlliedSpotterAtTileNative(pt[0], pt[1]);
                const is: u8 = @truncate(runInterp(0x08023D54, .{ @bitCast(@as(i32, pt[0])), @bitCast(@as(i32, pt[1])), 0, 0 }));
                try std.testing.expectEqual(is, ns);

                const nv = map.isTileVisibleInFogNative(1, @intCast(pt[0]), @intCast(pt[1]));
                const iv: u8 = @truncate(runInterp(0x0801E7D8, .{ 1, @intCast(pt[0]), @intCast(pt[1]), 0 }));
                try std.testing.expectEqual(iv, nv);
            }
        }
    }

    // Also test non-piercing port tile vs neutral sea tile for isSubmergedUnitVisible
    setTile(ws, 6, 6, 0x0F, 1, 66, 66); // Neutral sea
    _ = writeUnit(unit_list, 69, 24, types.UnitRecord.status_submerged_mask, 6, 7);
    setTile(ws, 6, 7, 0x29, 1, 69, 69); // Army 1 (0x20) owned Port (0x09)
    for ([_]u16{ 0, 5, 66, 67, 68, 69 }) |uidx| {
        const nsub = map.isSubmergedUnitVisibleNative(uidx);
        const isub: u8 = @truncate(runInterp(0x08023DD0, .{ uidx, 0, 0, 0 }));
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
                map.addVisionDiamondToFogLayerNative(3, 3, rad, p_buf, delta, 1);
                readBytes(p_buf, nat_fog[0..100]);

                pathfinding.fillMapByteLayerNative(p_buf, 0);
                _ = runInterpStack(
                    0x0801E948,
                    .{ 3, 3, @bitCast(@as(i32, rad)), p_buf },
                    &.{ delta, 1 },
                );
                readBytes(p_buf, int_fog[0..100]);
                try std.testing.expectEqualSlices(u8, int_fog[0..100], nat_fog[0..100]);
            }
        }
    }

    // Test applyArmyVisionDiamondNative across flags_1c = 0, 1, 2, 3
    for ([_]u8{ 0, 1, 2, 3 }) |vmask| {
        rt.bus_write8(entityPtr(entity_tbl, 1) +% @offsetOf(types.UnitEntity, "flags_1c"), vmask);
        pathfinding.fillMapByteLayerNative(p_buf, 0);
        pathfinding.fillMapByteLayerNative(s_buf, 0);
        map.applyArmyVisionDiamondNative(4, 4, 2, 1, 1);
        readBytes(p_buf, nat_fog[0..100]);
        readBytes(s_buf, nat_fog[0x508 .. 0x508 + 100]);

        pathfinding.fillMapByteLayerNative(p_buf, 0);
        pathfinding.fillMapByteLayerNative(s_buf, 0);
        _ = runInterpStack(0x0801EB68, .{ 4, 4, 2, 1 }, &.{1});
        readBytes(p_buf, int_fog[0..100]);
        readBytes(s_buf, int_fog[0x508 .. 0x508 + 100]);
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
            map.applyUnitVisionNative(uidx, 1);
            readBytes(p_buf, nat_fog[0..100]);
            readBytes(s_buf, nat_fog[0x508 .. 0x508 + 100]);

            pathfinding.fillMapByteLayerNative(p_buf, 0);
            pathfinding.fillMapByteLayerNative(s_buf, 0);
            _ = runInterp(0x0801EC90, .{ uidx, 1, 0, 0 });
            readBytes(p_buf, int_fog[0..100]);
            readBytes(s_buf, int_fog[0x508 .. 0x508 + 100]);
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
    map.rebuildArmyFogVisionNative(1);
    readBytes(p_buf, nat_fog[0..100]);
    pathfinding.fillMapByteLayerNative(p_buf, 0);
    pathfinding.fillMapByteLayerNative(s_buf, 0);
    _ = runInterp(0x0801EE60, .{ 1, 0, 0, 0 });
    readBytes(p_buf, int_fog[0..100]);
    try std.testing.expectEqualSlices(u8, int_fog[0..100], nat_fog[0..100]);

    // Test rebuildAllFogLayers across fog OFF/ON and active = Human(1) / CPU(2)
    for ([_]u8{ 0, 1 }) |fog_on| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, fog_on);
        for ([_]u16{ 1, 2 }) |active| {
            rt.bus_write16(types.addr.active_cursor_state, active);
            map.updateArmyFogViewerMasksNative();

            map.rebuildAllFogLayersNative();
            readBytes(p_buf, nat_fog[0..100]);
            readBytes(s_buf, nat_fog[0x508 .. 0x508 + 100]);

            _ = runInterp(0x0801EF60, .{ 0, 0, 0, 0 });
            readBytes(p_buf, int_fog[0..100]);
            readBytes(s_buf, int_fog[0x508 .. 0x508 + 100]);

            try std.testing.expectEqualSlices(u8, int_fog[0..100], nat_fog[0..100]);
            try std.testing.expectEqualSlices(u8, int_fog[0x508 .. 0x508 + 100], nat_fog[0x508 .. 0x508 + 100]);
        }
    }
}

// ---------------------------------------------------------------------------
// Phase 9F — Unit Action Execution & CO Powers
// ---------------------------------------------------------------------------

test "oracle 9F: CO powers, army status, unload/load/capture/prod predicates, unload & join" {
    resetWram();

    const ws = seedMapDimensions(10, 10);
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
                _ = runInterp(0x0801BF68, .{ 1, 25_000, 0, 0 });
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
            const iret: u8 = @truncate(runInterp(0x0801C0A4, .{ 1, 0, 0, 0 }));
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
            _ = runInterp(0x0801C264, .{ uh, 0, 0, 0 });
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
            @as(u8, @truncate(runInterp(0x08025540, .{ 0, 0, 0, 0 }))),
            unit.findFirstHumanArmyNative(),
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
    unit.reviveAlliedDefeatedArmiesNative();
    var nat_rev: [4]u16 = undefined;
    for (0..4) |i| nat_rev[i] = rt.bus_read16(entityPtr(entity_tbl, @intCast(i + 1)) +% types.UnitEntity.defeated_flag_off);

    setupRevive(entity_tbl);
    _ = runInterp(0x08025564, .{ 0, 0, 0, 0 });
    for (0..4) |i| {
        const irev = rt.bus_read16(entityPtr(entity_tbl, @intCast(i + 1)) +% types.UnitEntity.defeated_flag_off);
        try std.testing.expectEqual(irev, nat_rev[i]);
    }
    try std.testing.expectEqual(@as(u16, 0), nat_rev[2]); // Army 3 revived
    try std.testing.expectEqual(@as(u16, 1), nat_rev[3]); // Army 4 remains defeated

    // clearArmyProductionFlags (0x080255C4)
    for (0..0x20) |k| rt.bus_write8(entityPtr(entity_tbl, 1) +% types.UnitEntity.prod_flags_base_off +% @as(u32, @intCast(k)), 0xAA);
    unit.clearArmyProductionFlagsNative(1);
    var nat_pf: [0x20]u8 = undefined;
    readBytes(entityPtr(entity_tbl, 1) +% types.UnitEntity.prod_flags_base_off, &nat_pf);

    for (0..0x20) |k| rt.bus_write8(entityPtr(entity_tbl, 1) +% types.UnitEntity.prod_flags_base_off +% @as(u32, @intCast(k)), 0xAA);
    _ = runInterp(0x080255C4, .{ 1, 0, 0, 0 });
    var int_pf: [0x20]u8 = undefined;
    readBytes(entityPtr(entity_tbl, 1) +% types.UnitEntity.prod_flags_base_off, &int_pf);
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
        const nu = map.canUnloadCargoAtTileNative(@intCast(c[0]), @intCast(c[1]), @intCast(c[2]));
        const iu: u8 = @truncate(runInterp(0x080255EC, .{ @bitCast(c[0]), @bitCast(c[1]), @intCast(c[2]), 0 }));
        try std.testing.expectEqual(iu, nu);
    }
    for ([_][3]i32{ .{ 0, 0, 0 }, .{ 0, 0, 2 }, .{ 2, 1, 2 }, .{ 1, 1, 2 }, .{ 9, 9, 3 } }) |m| {
        const nm = map.getCargoUnloadDirectionMaskNative(@intCast(m[0]), @intCast(m[1]), @intCast(m[2]));
        const im: u8 = @truncate(runInterp(0x0802566C, .{ @bitCast(m[0]), @bitCast(m[1]), @intCast(m[2]), 0 }));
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
            @as(u8, @truncate(runInterp(0x08025944, .{ tc.ptr, @bitCast(@as(i32, tc.x)), @bitCast(@as(i32, tc.y)), 0 }))),
            map.canTransportUnloadAnyCargoNative(tc.ptr, tc.x, tc.y),
        );
        try std.testing.expectEqual(
            @as(u8, @truncate(runInterp(0x080259C4, .{ tc.ptr, @bitCast(@as(i32, tc.x)), @bitCast(@as(i32, tc.y)), 0 }))),
            map.canTransportUnloadSlot0Native(tc.ptr, tc.x, tc.y),
        );
        try std.testing.expectEqual(
            @as(u8, @truncate(runInterp(0x08025A34, .{ tc.ptr, @bitCast(@as(i32, tc.x)), @bitCast(@as(i32, tc.y)), 0 }))),
            map.canTransportUnloadSlot1Native(tc.ptr, tc.x, tc.y),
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
        const nl = map.canActiveUnitLoadAtTileNative(pt[0], pt[1]);
        const il: u8 = @truncate(runInterp(0x08025AA4, .{ @bitCast(@as(i32, pt[0])), @bitCast(@as(i32, pt[1])), 0, 0 }));
        try std.testing.expectEqual(il, nl);
    }

    // canActiveUnitCaptureTile (0x08025B68) & isOwnedProductionFacilityAtTile (0x08025C18)
    rt.bus_write16(types.addr.active_army_owner_mask, 0x20); // Army 1 mask (1 << 5)
    for ([_]u8{ 0x01, 0x06, 0x08, 0x0A, 0x0B, 0x0E, 0x11, 0x12, 0x13 }) |tid| {
        for ([_]u8{ 0x00, 0x20, 0x40 }) |owner| {
            setTile(ws, 7, 7, owner | tid, 0, 0);
            try std.testing.expectEqual(
                @as(u8, @truncate(runInterp(0x08025B68, .{ 7, 7, 0, 0 }))),
                map.canActiveUnitCaptureTileNative(7, 7),
            );
            try std.testing.expectEqual(
                @as(u8, @truncate(runInterp(0x08025C18, .{ 7, 7, 0, 0 }))),
                map.isOwnedProductionFacilityAtTileNative(7, 7),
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
            unit.unloadCargoSlotNative(slot_i);
            var n_units: [16 * types.unit_record_stride]u8 = undefined;
            readBytes(unit_list, &n_units);

            _ = writeFullUnit(unit_list, 2, 1, 0x0A, 2, 2, 80, 9, 0, 99, 0, 0);
            _ = writeFullUnit(unit_list, 3, 2, 0x0A, 2, 2, 70, 3, 0, 70, 0, 0);
            _ = writeFullUnit(unit_list, 4, 12, 0x10, 3, 4, 100, 0, 0, 70, 2, 3);
            _ = runInterp(0x08026400, .{ @bitCast(@as(i32, slot_i)), 0, 0, 0 });
            var i_units: [16 * types.unit_record_stride]u8 = undefined;
            readBytes(unit_list, &i_units);
            try std.testing.expectEqualSlices(u8, &i_units, &n_units);
        }
    }

    // Single cargo unload clears 0x10 flag on transport
    rt.bus_write16(types.addr.unload_dir_idx, 1);
    _ = writeFullUnit(unit_list, 2, 1, 0x08, 2, 2, 80, 9, 0, 99, 0, 0);
    _ = writeFullUnit(unit_list, 4, 12, 0x10, 3, 4, 100, 0, 0, 70, 2, 0);
    unit.unloadCargoSlotNative(0);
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
        unit.executeUnitJoinNative();
        var n_act: [types.unit_record_stride]u8 = undefined;
        readBytes(pa_nat, &n_act);
        const n_t0 = rt.bus_read8(unit_list +% 6 *% @as(u32, types.unit_record_stride));
        const n_gold = rt.bus_read32(entityPtr(entity_tbl, 1) +% @as(u32, @offsetOf(types.UnitEntity, "gold")));
        const n_ox = rt.bus_read16(types.addr.unit_move_origin);
        const n_oy = rt.bus_read16(types.addr.unit_move_origin +% 2);
        const n_fc = rt.bus_read8(types.addr.move_fuel_cost);

        _ = setupJoin(entity_tbl, unit_list, ws, jc.skip_f, jc.hp_a, jc.hp_t, jc.fuel_a, jc.fuel_t);
        _ = runInterp(0x0802649C, .{ 0, 0, 0, 0 });
        var i_act: [types.unit_record_stride]u8 = undefined;
        readBytes(pa_nat, &i_act);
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
    resetWram();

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
            const ic: u8 = @truncate(runInterp(0x08010A9C, .{ pct, 0, 0, 0 }));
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
    unit.resetAllArmyEntitiesNative();
    var nat_rst: [5 * types.entity_stride]u8 = undefined;
    readBytes(entity_tbl, &nat_rst);

    for (0..5) |s| {
        const ea = entityPtr(entity_tbl, @intCast(s));
        rt.bus_write32(ea +% @offsetOf(types.UnitEntity, "gold"), 0x1234_5678);
        rt.bus_write8(ea +% types.UnitEntity.units_built_base_off +% 5, 9);
        rt.bus_write8(ea +% types.UnitEntity.units_lost_base_off +% 5, 4);
    }
    _ = runInterp(0x08025080, .{ 0, 0, 0, 0 });
    var int_rst: [5 * types.entity_stride]u8 = undefined;
    readBytes(entity_tbl, &int_rst);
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
    unit.rebuildArmyEnemyMasksNative();
    var nat_tb: [4]u8 = undefined;
    for (0..4) |i| nat_tb[i] = rt.bus_read8(entityPtr(entity_tbl, @intCast(i + 1)) +% @offsetOf(types.UnitEntity, "team_bit"));

    setupMasks(entity_tbl);
    _ = runInterp(0x08025000, .{ 0, 0, 0, 0 });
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
            @as(u8, @truncate(runInterp(0x08025508, .{ 0, 0, 0, 0 }))),
            unit.hasAnyHumanArmyWithFlag40Native(),
        );
    }

    // 3. Day counter & turn advancement (0x08016938, 0x08024CF8, 0x08024D20, 0x08024D58, 0x08034CE4)
    for ([_]u16{ 1, 998, 999 }) |d| {
        rt.bus_write16(types.addr.day_counter, d);
        turn.incrementDayCounterNative();
        const nd = rt.bus_read16(types.addr.day_counter);

        rt.bus_write16(types.addr.day_counter, d);
        _ = runInterp(0x08016938, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read16(types.addr.day_counter), nd);
    }

    // Armies 1 & 3 alive (2 & 4 dead)
    rt.bus_write8(types.addr.army_alive_table +% 1, 1);
    rt.bus_write8(types.addr.army_alive_table +% 2, 0);
    rt.bus_write8(types.addr.army_alive_table +% 3, 1);
    rt.bus_write8(types.addr.army_alive_table +% 4, 0);
    for ([_]u16{ 1, 2, 3, 4 }) |cur| {
        try std.testing.expectEqual(
            @as(u16, @truncate(runInterp(0x08024CF8, .{ cur, 0, 0, 0 }))),
            turn.findNextAliveArmyNative(cur),
        );
        rt.bus_write16(types.addr.active_cursor_state, cur);
        try std.testing.expectEqual(
            @as(u8, @truncate(runInterp(0x08024D20, .{ cur, 0, 0, 0 }))),
            turn.willNextTurnAdvanceDayNative(),
        );

        rt.bus_write16(types.addr.active_cursor_state, cur);
        rt.bus_write16(types.addr.day_counter, 5);
        turn.advanceActiveArmyAndDayNative();
        const n_ac = rt.bus_read16(types.addr.active_cursor_state);
        const n_dc = rt.bus_read16(types.addr.day_counter);

        rt.bus_write16(types.addr.active_cursor_state, cur);
        rt.bus_write16(types.addr.day_counter, 5);
        _ = runInterp(0x08024D58, .{ 0, 0, 0, 0 });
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
                        @as(u8, @truncate(runInterp(0x08034CE4, .{ 0, 0, 0, 0 }))),
                        turn.hasMultipleHumanTeamsAliveNative(),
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
                        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x080248E8, .{ army, 0, 0, 0 }))), turn.calcSpeedScoreNative(army));
                        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x08024970, .{ army, 0, 0, 0 }))), turn.calcPowerScoreNative(army));
                        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x08024A48, .{ army, 0, 0, 0 }))), turn.calcTechniqueScoreNative(army));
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
                @as(u8, @truncate(runInterp(0x080397B8, .{ @bitCast(@as(i32, sc)), 0, 0, 0 }))),
                turn.scoreToRankGradeNative(sc),
            );
        }
    }

    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.game_mode_off, 1);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off, 0x00);
    rt.bus_write8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off, 0);
    rt.bus_write16(types.addr.day_counter, 6);
    rt.bus_write16(entityPtr(entity_tbl, 1) +% types.UnitEntity.total_score_off, 50);
    rt.bus_write16(entityPtr(entity_tbl, 2) +% types.UnitEntity.total_score_off, 0);
    turn.computeAllArmyScoresNative();
    var n_sc: [4 * types.entity_stride]u8 = undefined;
    readBytes(entityPtr(entity_tbl, 1), &n_sc);

    rt.bus_write16(entityPtr(entity_tbl, 1) +% types.UnitEntity.total_score_off, 50);
    rt.bus_write16(entityPtr(entity_tbl, 2) +% types.UnitEntity.total_score_off, 0);
    _ = runInterp(0x08024AE0, .{ 0, 0, 0, 0 });
    var i_sc: [4 * types.entity_stride]u8 = undefined;
    readBytes(entityPtr(entity_tbl, 1), &i_sc);
    try std.testing.expectEqualSlices(u8, &i_sc, &n_sc);
    try std.testing.expectEqual(
        runInterp(0x080248AC, .{ 1, 0, 0, 0 }),
        turn.calcWeightedRankScoreNative(1),
    );

    for ([_]struct { init: u16, add: u16 }{ .{ .init = 100, .add = 250 }, .{ .init = 900, .add = 200 } }) |bc| {
        rt.bus_write16(entityPtr(entity_tbl, 1) +% types.UnitEntity.bonus_score_off, bc.init);
        turn.addBonusScoreCappedNative(1, bc.add);
        const nb = rt.bus_read16(entityPtr(entity_tbl, 1) +% types.UnitEntity.bonus_score_off);

        rt.bus_write16(entityPtr(entity_tbl, 1) +% types.UnitEntity.bonus_score_off, bc.init);
        _ = runInterp(0x08024B50, .{ 1, bc.add, 0, 0 });
        try std.testing.expectEqual(rt.bus_read16(entityPtr(entity_tbl, 1) +% types.UnitEntity.bonus_score_off), nb);
    }

    // 5. Random weather state machine (0x080352EC, 0x08035348, 0x08035388, 0x080353D4)
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write8(types.addr.army_alive_table +% 1, 1);
    rt.bus_write8(types.addr.army_alive_table +% 2, 0);
    rt.bus_write8(types.addr.army_alive_table +% 3, 1);
    rt.bus_write8(types.addr.army_alive_table +% 4, 0);
    for (0..8) |k| rt.bus_write8(types.addr.weather_turn_state +% @as(u32, @intCast(k)), @intCast(k + 1));
    turn.resetWeatherTurnStateNative();
    var nat_wt: [8]u8 = undefined;
    readBytes(types.addr.weather_turn_state, &nat_wt);
    for (0..8) |k| rt.bus_write8(types.addr.weather_turn_state +% @as(u32, @intCast(k)), @intCast(k + 1));
    _ = runInterp(0x08035348, .{ 0, 0, 0, 0 });
    var int_wt: [8]u8 = undefined;
    readBytes(types.addr.weather_turn_state, &int_wt);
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
            const nw = turn.stepRandomWeatherNative();
            var ns_wt: [8]u8 = undefined;
            readBytes(types.addr.weather_turn_state, &ns_wt);

            rt.bus_write8(types.addr.weather_turn_state +% 4, 0);
            rt.bus_write8(types.addr.weather_turn_state +% 6, 1);
            rt.bus_write32(types.addr.rng_seed, 0x0042_1337);
            const iw: u8 = @truncate(runInterp(0x080353D4, .{ 0, 0, 0, 0 }));
            var is_wt: [8]u8 = undefined;
            readBytes(types.addr.weather_turn_state, &is_wt);
            try std.testing.expectEqual(iw, nw);
            try std.testing.expectEqualSlices(u8, &is_wt, &ns_wt);
        }
    }

    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, 1);
    for ([_]u8{ 0, 1, 2 }) |nw_arg| {
        rt.bus_write8(types.addr.weather_turn_state +% 4, 5);
        turn.syncRandomWeatherStartNative(nw_arg);
        const nt4 = rt.bus_read8(types.addr.weather_turn_state +% 4);
        rt.bus_write8(types.addr.weather_turn_state +% 4, 5);
        _ = runInterp(0x08035388, .{ nw_arg, 0, 0, 0 });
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
                    const ir: u8 = @truncate(runInterp(addr, .{ 0, 0, 0, 0 }));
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
                    _ = runInterp(addr, .{ 0, 0, 0, 0 });
                    const inf = rt.bus_read32(types.addr.battle_cmd_flag);
                    try std.testing.expectEqual(inf, nf);
                }
            }.c;

            try checkRet(0x08037254, &turn.checkMissionDayLe4Native);
            try checkRet(0x08037270, &turn.checkMissionDayLe10Native);
            try checkRet(0x0803728C, &turn.checkMissionDayGt9Native);
            try checkFlag(0x080372A8, &turn.triggerMissionDayEq2Native);
            try checkFlag(0x080372C0, &turn.triggerMissionDayEq3Native);
            try checkFlag(0x080372D8, &turn.triggerMissionDayLe10Native);
            try checkFlag(0x080372F0, &turn.triggerMissionDayGt9Native);
            try checkFlag(0x08037A2C, &turn.triggerMissionDayLe8Native);
            try checkFlag(0x08037A8C, &turn.triggerCampaignDayLimit10or14Native);
            try checkFlag(0x08037B0C, &turn.triggerCampaignDayLimit12or16Native);
        }
    }
}

// ---------------------------------------------------------------------------
// Phase 9H.1 — Tactical AI Foundation, Reachability Counters & Production
// ---------------------------------------------------------------------------

test "oracle 9H.1: tactical AI foundation, force counters, target queues & production" {
    resetWram();

    const ws = seedMapDimensions(8, 8);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);
    const zone_tbl = rt.bus_read32(types.addr.ai_zone_table_ptr);
    const ai_profile = rt.bus_read32(types.addr.ai_profile_ptr);
    const ai_build_q = rt.bus_read32(types.addr.ai_build_queue_ptr);

    const writeAiUnit = struct {
        fn w(base: u32, idx: u32, utype: u8, status: u8, x: u8, y: u8, fuel: u8, c9: u8) u32 {
            const p = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(p +% 0, utype);
            rt.bus_write8(p +% 1, status);
            rt.bus_write8(p +% 2, x);
            rt.bus_write8(p +% 3, y);
            rt.bus_write8(p +% 6, fuel);
            rt.bus_write8(p +% 9, c9);
            return p;
        }
    }.w;

    const setTileMap = struct {
        fn t(map_ws: u32, x: u16, y: u16, ov: u8, zone: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            const cell = @as(u32, row) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), ov);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.ai_zone_layer_off, cell), zone);
        }
    }.t;

    // 1. popLowestScoreAiNode (0x0805EFC0) & popNextAvailableAiTargetGroup (0x0805F150) & popLowestScoreTileIntoOut (0x08060A34)
    const node_list = ws +% 0x5200;
    const setupNodes = struct {
        fn s(addr: u32) void {
            // { x, y, score(i16) }, terminated with score < 0
            const entries = [_][3]i32{ .{ 1, 2, 50 }, .{ 3, 1, 10 }, .{ 4, 5, 25 }, .{ 0, 0, -1 } };
            for (entries, 0..) |e, i| {
                const ep = addr +% @as(u32, @intCast(i * 4));
                rt.bus_write8(ep +% 0, @intCast(e[0]));
                rt.bus_write8(ep +% 1, @intCast(e[1]));
                rt.bus_write16(ep +% 2, @bitCast(@as(i16, @intCast(e[2]))));
            }
        }
    }.s;

    rt.bus_write32(types.addr.ai_node_list_ptr, node_list);
    setupNodes(node_list);
    const n_node = ai.popLowestScoreAiNodeNative();
    const n_mark = rt.bus_read16(node_list +% 4 +% 2);
    setupNodes(node_list);
    const i_node = runInterp(0x0805EFC0, .{ 0, 0, 0, 0 });
    const i_mark = rt.bus_read16(node_list +% 4 +% 2);
    try std.testing.expectEqual(i_node, n_node);
    try std.testing.expectEqual(i_mark, n_mark);

    setTileMap(ws, 3, 1, 0x01, 2); // full group
    setTileMap(ws, 4, 5, 0x01, 3); // available group
    setTileMap(ws, 1, 2, 0x01, 1);
    const setupZones = struct {
        fn s(ztbl: u32) void {
            rt.bus_write8(ztbl +% 2 * 8 +% 3, 5); // exceeds limit=1
            rt.bus_write8(ztbl +% 3 * 8 +% 3, 1); // == limit -> selected!
            rt.bus_write8(ztbl +% 1 * 8 +% 3, 0);
        }
    }.s;
    setupNodes(node_list);
    setupZones(zone_tbl);
    const n_grp = ai.popNextAvailableAiTargetGroupNative(1, 0);
    const n_gcnt = rt.bus_read8(zone_tbl +% 3 * 8 +% 3);
    setupNodes(node_list);
    setupZones(zone_tbl);
    const i_grp = runInterp(0x0805F150, .{ 1, 0, 0, 0 });
    const i_gcnt = rt.bus_read8(zone_tbl +% 3 * 8 +% 3);
    try std.testing.expectEqual(i_grp, n_grp);
    try std.testing.expectEqual(i_gcnt, n_gcnt);

    const out_pt = ws +% 0x5280;
    for ([_]i32{ 0, 1, 2, 3 }) |_| {
        // Test sequential pops until empty (0x270F)
        setupNodes(node_list);
        for (0..4) |_| {
            rt.bus_write32(out_pt, 0);
            const ns = ai.popLowestScoreTileIntoOutNative(node_list, out_pt);
            const no = rt.bus_read32(out_pt);
            _ = ns;
            _ = no;
        }
        var n_buf: [20]u8 = undefined;
        readBytes(node_list, &n_buf);
        const nf_out = rt.bus_read32(out_pt);

        setupNodes(node_list);
        for (0..4) |_| {
            rt.bus_write32(out_pt, 0);
            _ = runInterp(0x08060A34, .{ node_list, out_pt, 0, 0 });
        }
        var i_buf: [20]u8 = undefined;
        readBytes(node_list, &i_buf);
        const if_out = rt.bus_read32(out_pt);
        try std.testing.expectEqualSlices(u8, &i_buf, &n_buf);
        try std.testing.expectEqual(if_out, nf_out);
    }

    // Single exact comparison of popLowestScoreTileIntoOut return value & out_pt
    setupNodes(node_list);
    const np_sc = ai.popLowestScoreTileIntoOutNative(node_list, out_pt);
    const np_out = rt.bus_read32(out_pt);
    setupNodes(node_list);
    const ip_sc: i16 = @bitCast(@as(u16, @truncate(runInterp(0x08060A34, .{ node_list, out_pt, 0, 0 }))));
    const ip_out = rt.bus_read32(out_pt);
    try std.testing.expectEqual(ip_sc, np_sc);
    try std.testing.expectEqual(ip_out, np_out);

    // 2. fillAiMapByteGrid (0x0805F1B0) & getUnitEffectiveMoveRange (0x0805F22C)
    const grid_base = ws +% 0x3000;
    ai.fillAiMapByteGridNative(grid_base, 0x5A);
    var nat_grid: [64]u8 = undefined;
    readBytes(grid_base, &nat_grid);
    ai.fillAiMapByteGridNative(grid_base, 0x00);
    _ = runInterp(0x0805F1B0, .{ grid_base, 0x5A, 0, 0 });
    var int_grid: [64]u8 = undefined;
    readBytes(grid_base, &int_grid);
    try std.testing.expectEqualSlices(u8, &int_grid, &nat_grid);

    const u_mv = writeAiUnit(unit_list, 5, 6, 0, 1, 1, 2, 0); // Tank (move=6) with fuel=2
    const u_mv2 = writeAiUnit(unit_list, 6, 6, 0, 2, 2, 0x80 | 40, 0); // Tank with bit7 submerged/flag & fuel=40
    for ([_]u32{ u_mv, u_mv2 }) |up| {
        try std.testing.expectEqual(
            @as(u8, @truncate(runInterp(0x0805F22C, .{ up, 0, 0, 0 }))),
            ai.getUnitEffectiveMoveRangeNative(up),
        );
    }

    // 3. Force & reachability counters (0x0805F000, 0x0805F050, 0x0805F0A4, 0x0805F0E4, 0x0805F250..0x0805F6A4)
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    rt.bus_write8(types.addr.selected_unit_idx, 1);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_bit"), 0b0100); // Army 3 (a=2) is enemy
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_id"), 0);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "ally_mask"), 1);

    const reach_buf = ws +% 0x5600;
    for (0..8) |y| {
        rt.bus_write32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2), reach_buf +% @as(u32, @intCast(y)) * 8);
    }
    pathfinding.fillMapByteLayerNative(reach_buf, 0xFF);
    for (0..8) |x| rt.bus_write8(reach_buf +% 8 * 2 +% @as(u32, @intCast(x)), 3); // row y=2 reachable!

    // Army 1 (idx 0..63): Infantry(1), Tank(6), Mech(2), Fighter(16), APC(12), Artillery(10)
    _ = writeAiUnit(unit_list, 1, 1, 0, 1, 2, 99, 1); // Inf reachable, flag1
    _ = writeAiUnit(unit_list, 2, 6, 0, 2, 2, 50, 1); // Tank reachable, flag1
    _ = writeAiUnit(unit_list, 3, 2, 0, 2, 5, 70, 0); // Mech unreachable (y=5)
    _ = writeAiUnit(unit_list, 4, 16, 0, 3, 2, 99, 0); // Fighter (role 4) reachable
    _ = writeAiUnit(unit_list, 5, 12, 0, 4, 2, 70, 0); // APC (role 8, max_ammo=0) reachable
    _ = writeAiUnit(unit_list, 6, 10, 0, 5, 2, 50, 2); // Artillery reachable, flag2
    // Enemy Army 3 (idx 128..191): Inf(1) at (1,2), Tank(6) at (3,2)
    _ = writeAiUnit(unit_list, 129, 1, 0, 1, 2, 99, 0);
    _ = writeAiUnit(unit_list, 130, 6, 0, 3, 2, 50, 0);

    for ([_]u32{ 0, 1, 2, 4 }) |cid| {
        try std.testing.expectEqual(runInterp(0x0805F000, .{ cid, 0, 0, 0 }), ai.countActiveArmyUnitsByClassNative(cid));
    }
    for ([_]u32{ 0x01, 0x02, 0x10 }) |mm| {
        try std.testing.expectEqual(runInterp(0x0805F050, .{ mm, 0, 0, 0 }), ai.countActiveArmyUnitsByMoveMaskNative(mm));
    }
    for ([_]u32{ 1, 6, 12, 16 }) |ut| {
        try std.testing.expectEqual(runInterp(0x0805F0A4, .{ ut, 0, 0, 0 }), ai.countActiveArmyUnitsByTypeNative(ut));
        try std.testing.expectEqual(runInterp(0x0805F0E4, .{ ut, 0, 0, 0 }), ai.countEnemyUnitsByTypeNative(ut));
    }

    try std.testing.expectEqual(runInterp(0x0805F250, .{ 0, 0, 0, 0 }), ai.countReachableAlliedRole2LowTypeNative());
    try std.testing.expectEqual(runInterp(0x0805F314, .{ 0, 0, 0, 0 }), ai.countReachableAlliedRole2ArmedNative());
    try std.testing.expectEqual(runInterp(0x0805F3D8, .{ 0, 0, 0, 0 }), ai.countReachableEnemyRole2Native());
    try std.testing.expectEqual(runInterp(0x0805F484, .{ 0, 0, 0, 0 }), ai.countReachableAlliedInfantryNative());
    try std.testing.expectEqual(runInterp(0x0805F520, .{ 0, 0, 0, 0 }), ai.countReachableEnemyInfantryNative());
    try std.testing.expectEqual(runInterp(0x0805F6A4, .{ 0, 0, 0, 0 }), ai.countReachableActiveRole2Flag1Native());

    // Capturable properties along reachable row y=2: neutral City (6) at (1,2), enemy HQ (2<<5|8) at (2,2), allied City (1<<5|6) at (3,2)
    setTileMap(ws, 1, 2, 0x06, 0);
    setTileMap(ws, 2, 2, (2 << 5) | 0x08, 0);
    setTileMap(ws, 3, 2, (1 << 5) | 0x06, 0);
    try std.testing.expectEqual(runInterp(0x0805F5BC, .{ 0, 0, 0, 0 }), ai.scoreReachableCapturablePropertiesNative());

    // 4. initAiAttackRangeCap (0x0805FDDC), restoreAiTurnScratchAndResetActed (0x08066B48), addAiDayAggressionBonus (0x08067650)
    const cap_out = ws +% 0x5290;
    const inf_d7 = writeAiUnit(unit_list, 10, 1, 0, 0, 0, 99, 0); // type 1: move_domain=1 != 7
    const apc_d7 = writeAiUnit(unit_list, 11, 21, 0, 0, 0, 99, 0); // Cruiser(21)/Carrier(22): check Cruiser(21) move_domain=0x20, wait test type with move_domain==7 if any or flag off/on
    rt.bus_write8(ai_profile +% 0x0E, 10);
    rt.bus_write8(ai_profile +% 0x03, 5);
    for ([_]u8{ 0, 2 }) |fl| {
        rt.bus_write8(types.addr.ai_flags_50e4, fl);
        for ([_]u32{ inf_d7, apc_d7 }) |up| {
            rt.bus_write32(types.addr.active_unit_ptr, up);
            ai.initAiAttackRangeCapNative(cap_out);
            const nv = rt.bus_read8(cap_out);
            _ = runInterp(0x0805FDDC, .{ cap_out, 0, 0, 0 });
            try std.testing.expectEqual(rt.bus_read8(cap_out), nv);
        }
    }

    // restoreAiTurnScratchAndResetActed
    const scr = types.addr.ai_scratch_50f0;
    rt.bus_write8(scr +% 6, 2);
    rt.bus_write8(scr +% 7, 15);
    rt.bus_write8(scr +% 0x0C, 20);
    rt.bus_write8(scr +% 0x0D, 35);
    for (0..4) |k| rt.bus_write8(scr +% 0x0E +% @as(u32, @intCast(k)), @intCast(k + 1));
    rt.bus_write8(unit_list +% 1 *% @as(u32, types.unit_record_stride) +% 1, 0x01); // acted bit set
    ai.restoreAiTurnScratchAndResetActedNative();
    var nat_wt: [8]u8 = undefined;
    readBytes(types.addr.weather_turn_state, &nat_wt);
    const n_acted = rt.bus_read8(unit_list +% 1 *% @as(u32, types.unit_record_stride) +% 1);

    rt.bus_write8(unit_list +% 1 *% @as(u32, types.unit_record_stride) +% 1, 0x01);
    rt.bus_write32(types.addr.weather_turn_state, 0);
    rt.bus_write32(types.addr.weather_turn_state +% 4, 0);
    _ = runInterp(0x08066B48, .{ 0, 0, 0, 0 });
    var int_wt: [8]u8 = undefined;
    readBytes(types.addr.weather_turn_state, &int_wt);
    try std.testing.expectEqualSlices(u8, &int_wt, &nat_wt);
    try std.testing.expectEqual(rt.bus_read8(unit_list +% 1 *% @as(u32, types.unit_record_stride) +% 1), n_acted);

    // addAiDayAggressionBonus
    for ([_]u16{ 2, 5, 25 }) |day| {
        rt.bus_write16(types.addr.day_counter, day);
        rt.bus_write16(cap_out, 12);
        ai.addAiDayAggressionBonusNative(cap_out);
        const nb = rt.bus_read16(cap_out);
        rt.bus_write16(cap_out, 12);
        _ = runInterp(0x08067650, .{ cap_out, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read16(cap_out), nb);
    }

    // 5. Build queue, composition ratios & production tier (0x080677B0, 0x080677EC, 0x08067BD0)
    const bq_entries = [_][4]u8{
        .{ 1, 1, 6, 1 }, // Tank active
        .{ 2, 2, 6, 0xFE }, // excluded (+3 == 0xFE)
        .{ 3, 3, 1, 0 }, // Inf active
        .{ 4, 4, 6, 2 }, // Tank active
        .{ 0xFF, 0, 0, 0 }, // terminator (> 0xFE)
    };
    for (bq_entries, 0..) |e, i| {
        for (0..4) |b| rt.bus_write8(ai_build_q +% @as(u32, @intCast(i * 4 + b)), e[b]);
    }
    for ([_]u32{ 1, 6, 10 }) |bt| {
        try std.testing.expectEqual(
            runInterp(0x080677B0, .{ bt, 0, 0, 0 }),
            ai.countAiBuildQueueByTypeNative(bt),
        );
    }

    // Composition ratios
    rt.bus_write32(types.addr.ai_total_units, 10);
    for (1..25) |u| {
        const off: u32 = @intCast((u - 1) * 12);
        rt.bus_write8(ai_profile +% off +% 0x1B, if (u == 1) 40 else if (u == 6) 20 else 0);
    }
    for (0..50) |k| rt.bus_write8(types.addr.ai_ratio_table +% @as(u32, @intCast(k)), 0xAA);
    ai.computeAiUnitCompositionRatiosNative();
    var nat_rat: [50]u8 = undefined;
    readBytes(types.addr.ai_ratio_table, &nat_rat);
    for (0..50) |k| rt.bus_write8(types.addr.ai_ratio_table +% @as(u32, @intCast(k)), 0xAA);
    _ = runInterp(0x080677EC, .{ 0, 0, 0, 0 });
    var int_rat: [50]u8 = undefined;
    readBytes(types.addr.ai_ratio_table, &int_rat);
    try std.testing.expectEqualSlices(u8, &int_rat, &nat_rat);

    // Production tier rolls: class 0 has [0]=0xFF (weather fallback), class 1 has weighted thresholds
    rt.bus_write8(ai_profile +% 0x14, 0xFF);
    const w1 = [_]u8{ 20, 45, 70, 90, 0xFF, 0xFF, 0xFF };
    for (w1, 0..) |wv, i| rt.bus_write8(ai_profile +% 12 +% 0x14 +% @as(u32, @intCast(i)), wv);
    for ([_]u8{ 0, 3 }) |wx| {
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, wx);
        for ([_]u8{ 0, 1 }) |uc| {
            rt.bus_write32(types.addr.rng_seed, 0x0011_2233);
            const nt = ai.rollAiProductionTierNative(uc);
            rt.bus_write32(types.addr.rng_seed, 0x0011_2233);
            const it: u8 = @truncate(runInterp(0x08067BD0, .{ uc, 0, 0, 0 }));
            try std.testing.expectEqual(it, nt);
        }
    }
}

// ---------------------------------------------------------------------------
// Phase 9H.2 — AI Combat Simulation, Threat Scoring & Positioning Evaluators
// ---------------------------------------------------------------------------

test "oracle 9H.2: AI combat evaluation, threat scoring & tile evaluators" {
    resetWram();

    const ws = seedMapDimensions(8, 8);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);
    const zone_tbl = rt.bus_read32(types.addr.ai_zone_table_ptr);
    const cand_buf = ws +% 0x5000;
    const node_buf = ws +% 0x5300;
    const out_pt = ws +% 0x5500;
    const score_pt = ws +% 0x5520;
    const reach_buf = ws +% 0x5600;
    const max_loss_slot = ws +% 0x5540;

    rt.bus_write32(types.addr.ai_attack_candidates_ptr, cand_buf);
    rt.bus_write32(types.addr.ai_max_counter_loss_ptr, max_loss_slot);
    for (0..8) |y| {
        rt.bus_write32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2), reach_buf +% @as(u32, @intCast(y)) * 8);
    }

    const writeFullUnit = struct {
        fn w(base: u32, idx: u32, utype: u8, status: u8, x: u8, y: u8, hp_val: u8, st_flags: u8, fuel: u8, cargo_a: u8, cargo_b: u8, c9: u8) u32 {
            const p = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(p +% 0, utype);
            rt.bus_write8(p +% 1, status);
            rt.bus_write8(p +% 2, x);
            rt.bus_write8(p +% 3, y);
            rt.bus_write8(p +% 4, hp_val);
            rt.bus_write8(p +% 5, st_flags);
            rt.bus_write8(p +% 6, fuel);
            rt.bus_write8(p +% 7, cargo_a);
            rt.bus_write8(p +% 8, cargo_b);
            rt.bus_write8(p +% 9, c9);
            return p;
        }
    }.w;

    const setMapCell = struct {
        fn s(map_ws: u32, x: u16, y: u16, occ: u8, terr: u8, zone: u8, threat: u8, sup: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            const cell = @as(u32, row) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, cell), occ);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_occupancy_layer_off, cell), occ);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), terr);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.ai_zone_layer_off, cell), zone);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.ai_threat_layer_off, cell), threat);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.ai_supply_layer_off, cell), sup);
        }
    }.s;

    // 1. selectBestAiAttackCandidate (0x0805F778)
    const seedCandidates = struct {
        fn s(buf: u32, items: []const [4]u16) void {
            for (items, 0..) |it, i| {
                const p = buf +% @as(u32, @intCast(i * 8));
                rt.bus_write16(p +% 0, it[0]);
                rt.bus_write16(p +% 2, it[1]);
                rt.bus_write16(p +% 4, it[2]);
                rt.bus_write16(p +% 6, it[3]);
            }
            rt.bus_write16(buf +% @as(u32, @intCast(items.len * 8)), 0);
        }
    }.s;

    const mixed_cands = [_][4]u16{
        .{ 0x8010, 50, 1, 2 },
        .{ 0x8011, 200, 2, 2 },
        .{ 0x8012, 120, 3, 2 }, // <= 200 so bit 15 NOT cleared!
        .{ 0x0013, 80, 4, 2 },
        .{ 0x0014, 150, 5, 2 },
    };
    seedCandidates(cand_buf, &mixed_cands);
    const n_best_cand = ai.selectBestAiAttackCandidateNative();
    var nat_cands: [48]u8 = undefined;
    readBytes(cand_buf, &nat_cands);
    seedCandidates(cand_buf, &mixed_cands);
    const i_best_cand = runInterp(0x0805F778, .{ 0, 0, 0, 0 });
    var int_cands: [48]u8 = undefined;
    readBytes(cand_buf, &int_cands);
    try std.testing.expectEqual(i_best_cand, n_best_cand);
    try std.testing.expectEqualSlices(u8, &int_cands, &nat_cands);

    const flagged_only = [_][4]u16{ .{ 0x8002, 40, 1, 1 }, .{ 0x8003, 95, 2, 1 } };
    seedCandidates(cand_buf, &flagged_only);
    const nf_cand = ai.selectBestAiAttackCandidateNative();
    seedCandidates(cand_buf, &flagged_only);
    const if_cand = runInterp(0x0805F778, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(if_cand, nf_cand);

    seedCandidates(cand_buf, &.{});
    try std.testing.expectEqual(runInterp(0x0805F778, .{ 0, 0, 0, 0 }), ai.selectBestAiAttackCandidateNative());

    // 2. scoreAdjacentAttackTile (0x0805FBAC) & findBestAdjacentAttackTile (0x0805FB08)
    // Clear map grid cleanly first
    for (0..8) |y| {
        for (0..8) |x| {
            setMapCell(ws, @intCast(x), @intCast(y), 0, 1, 0, 0, 0);
            rt.bus_write8(reach_buf +% @as(u32, @intCast(y)) * 8 +% @as(u32, @intCast(x)), 0xFF);
        }
    }
    const tank_u = writeFullUnit(unit_list, 1, 6, 0, 3, 3, 100, 0x48, 50, 0, 0, 1); // Army 1 Tank (move_domain=1, threat_mask from stats)
    const fighter_u = writeFullUnit(unit_list, 2, 16, 0, 1, 1, 100, 0x48, 80, 0, 0, 1); // Army 1 Fighter (move_domain=0x10)
    const enemy_inf = writeFullUnit(unit_list, 129, 1, 0, 4, 3, 100, 0x00, 99, 0, 0, 0); // Target at (4,3)
    _ = enemy_inf;

    rt.bus_write8(types.addr.selected_unit_idx, 1);
    rt.bus_write32(types.addr.active_unit_ptr, tank_u);
    setMapCell(ws, 3, 3, 1, 0x04, 0, 0x00, 0); // self on forest (terrain 4 -> bonus 20), safe
    setMapCell(ws, 5, 3, 0, 0x06, 0, 0xFF, 0); // right on city (terrain 6 -> bonus 30), threatened!
    setMapCell(ws, 4, 2, 0, 0x01, 0, 0x00, 0); // up on plain (bonus 10), safe -> 110
    setMapCell(ws, 4, 4, 0, 0x04, 0, 0x00, 0); // down on forest (bonus 20), safe -> 120
    rt.bus_write8(reach_buf +% 3 * 8 + 3, 0);
    rt.bus_write8(reach_buf +% 3 * 8 + 5, 2);
    rt.bus_write8(reach_buf +% 2 * 8 + 4, 2);
    rt.bus_write8(reach_buf +% 4 * 8 + 4, 0x78);

    // Direct 5-arg stack call for scoreAdjacentAttackTileNative vs runInterp(0x0805FBAC)
    for ([_][3]i32{ .{ -1, 3, 0x01 }, .{ 3, 3, 0x01 }, .{ 5, 3, 0x01 }, .{ 4, 2, 0x01 }, .{ 4, 4, 0x01 } }) |tc| {
        rt.bus_write32(score_pt, 50);
        rt.bus_write32(out_pt, 0x270F);
        ai.scoreAdjacentAttackTileNative(tc[0], tc[1], @intCast(tc[2]), score_pt, out_pt);
        const ns = rt.bus_read32(score_pt);
        const np = rt.bus_read32(out_pt);

        rt.bus_write32(score_pt, 50);
        rt.bus_write32(out_pt, 0x270F);
        _ = runInterpStack(0x0805FBAC, .{ @bitCast(tc[0]), @bitCast(tc[1]), @intCast(tc[2]), score_pt }, &.{out_pt});
        try std.testing.expectEqual(rt.bus_read32(score_pt), ns);
        try std.testing.expectEqual(rt.bus_read32(out_pt), np);
    }

    // Compare findBestAdjacentAttackTileNative for both Tank (ground) and Fighter (air move_domain=0x10)
    for ([_]u32{ tank_u, fighter_u }) |au| {
        rt.bus_write32(types.addr.active_unit_ptr, au);
        rt.bus_write32(out_pt, 0);
        const ns = ai.findBestAdjacentAttackTileNative(129, out_pt);
        const np = rt.bus_read32(out_pt);
        rt.bus_write32(out_pt, 0);
        const is: i32 = @bitCast(runInterp(0x0805FB08, .{ 129, out_pt, 0, 0 }));
        const ip = rt.bus_read32(out_pt);
        try std.testing.expectEqual(is, ns);
        try std.testing.expectEqual(ip, np);
    }

    // No valid adjacent tile case
    rt.bus_write32(types.addr.active_unit_ptr, tank_u);
    const enemy_far = writeFullUnit(unit_list, 130, 1, 0, 0, 0, 100, 0, 99, 0, 0, 0);
    _ = enemy_far;
    rt.bus_write32(out_pt, 0);
    const nf_adj = ai.findBestAdjacentAttackTileNative(130, out_pt);
    const nfp_adj = rt.bus_read32(out_pt);
    rt.bus_write32(out_pt, 0);
    const if_adj: i32 = @bitCast(runInterp(0x0805FB08, .{ 130, out_pt, 0, 0 }));
    const ifp_adj = rt.bus_read32(out_pt);
    try std.testing.expectEqual(if_adj, nf_adj);
    try std.testing.expectEqual(ifp_adj, nfp_adj);

    // 3. tryPickAdjacentPassableTile (0x0805FD30) & findAdjacentPassableTile (0x0805FC94)
    setMapCell(ws, 6, 3, 0, 0x01, 0, 0, 0); // Plain center
    rt.bus_write8(reach_buf +% 3 * 8 + 5, 0x79); // (5,3) marked 0x79 -> excluded
    rt.bus_write8(reach_buf +% 3 * 8 + 7, 4); // (7,3) reachable & passable
    setMapCell(ws, 7, 3, 0, 0x04, 0, 0, 0);
    setMapCell(ws, 6, 2, 0, 0x0B, 0, 0, 0); // River (impassable for Tank)
    setMapCell(ws, 6, 4, 2, 0x01, 0, 0, 0); // Occupied by unit 2

    rt.bus_write32(out_pt, 0xAAAA_BBBB);
    ai.tryPickAdjacentPassableTileNative(7, 3, out_pt);
    const np_pass = rt.bus_read32(out_pt);
    rt.bus_write32(out_pt, 0xAAAA_BBBB);
    _ = runInterp(0x0805FD30, .{ 7, 3, out_pt, 0 });
    try std.testing.expectEqual(rt.bus_read32(out_pt), np_pass);

    for ([_][2]i32{ .{ 6, 3 }, .{ 6, 2 }, .{ 0, 0 } }) |xy| {
        rt.bus_write32(out_pt, 0);
        const nr = ai.findAdjacentPassableTileNative(xy[0], xy[1], out_pt);
        const npo = rt.bus_read32(out_pt);
        rt.bus_write32(out_pt, 0);
        const ir: i32 = @bitCast(runInterp(0x0805FC94, .{ @bitCast(xy[0]), @bitCast(xy[1]), out_pt, 0 }));
        const ipo = rt.bus_read32(out_pt);
        try std.testing.expectEqual(ir, nr);
        try std.testing.expectEqual(ipo, npo);
    }

    // 4. evaluateAiCombatTrade (0x0805F948)
    // Set up entity 1 (Army 1, CO Andy) vs entity 3 (Army 3, CO Olaf)
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "army_id"), 1);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "co_id"), 1);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_id"), 0);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "ally_mask"), 1);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_bit"), 0b0100);
    rt.bus_write8(entity_tbl +% 3 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "army_id"), 3);
    rt.bus_write8(entity_tbl +% 3 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "co_id"), 5);
    rt.bus_write8(entity_tbl +% 3 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_id"), 1);
    rt.bus_write8(entity_tbl +% 3 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "ally_mask"), 4);

    const capt_inf = writeFullUnit(unit_list, 131, 1, 0, 2, 4, 85, 0x05 << 3, 99, 0, 0, 0);
    setMapCell(ws, 2, 4, 131, (3 << 5) | 0x08, 1, 0, 0); // Capturing enemy HQ in zone 1! (wait: occ army 3 == tile army 3? test both allied & enemy tile!)
    const capt_enemy_city = writeFullUnit(unit_list, 132, 2, 0, 3, 4, 100, 0x0A << 3, 70, 0, 0, 0);
    setMapCell(ws, 3, 4, 132, (0 << 5) | 0x0A, 1, 0, 0); // Neutral Base (0x0A) being captured by Mech 132
    const lander_u = writeFullUnit(unit_list, 133, 23, 0, 5, 5, 100, 0, 99, 1, 2, 0); // Lander (class=2, both cargo set)
    const apc_empty = writeFullUnit(unit_list, 134, 12, 0, 5, 6, 100, 0, 70, 0, 0, 0); // APC empty (cargo_b==0)
    const apc_half = writeFullUnit(unit_list, 135, 12, 0, 5, 7, 100, 0, 70, 0, 1, 0); // APC cargo_b!=0, cargo_a==0

    const trade_cases = [_]struct { atk_u: u32, def_u: u32, atk_loss: i16, atk_rem: i16, def_loss: i16, def_rem: i16, max_loss: u8 }{
        .{ .atk_u = tank_u, .def_u = capt_inf, .atk_loss = 20, .atk_rem = 80, .def_loss = 40, .def_rem = 45, .max_loss = 100 },
        .{ .atk_u = tank_u, .def_u = capt_enemy_city, .atk_loss = 15, .atk_rem = 85, .def_loss = 30, .def_rem = 0, .max_loss = 100 },
        .{ .atk_u = tank_u, .def_u = capt_enemy_city, .atk_loss = 60, .atk_rem = 0, .def_loss = 20, .def_rem = 80, .max_loss = 100 }, // atk killed +50 >= max_loss
        .{ .atk_u = tank_u, .def_u = lander_u, .atk_loss = 0, .atk_rem = 100, .def_loss = 50, .def_rem = 50, .max_loss = 100 },
        .{ .atk_u = tank_u, .def_u = apc_empty, .atk_loss = 10, .atk_rem = 90, .def_loss = 20, .def_rem = 80, .max_loss = 100 },
        .{ .atk_u = tank_u, .def_u = apc_half, .atk_loss = 40, .atk_rem = 60, .def_loss = 10, .def_rem = 90, .max_loss = 100 }, // likely negative trade
    };
    for (trade_cases) |tc| {
        rt.bus_write8(max_loss_slot, tc.max_loss);
        rt.bus_write32(types.addr.battle_ctx_attacker +% 0x00, tc.atk_u);
        rt.bus_write16(types.addr.battle_ctx_attacker +% 0x08, @bitCast(tc.atk_rem));
        rt.bus_write16(types.addr.battle_ctx_attacker +% 0x12, @bitCast(tc.atk_loss));
        rt.bus_write32(types.addr.battle_ctx_defender +% 0x00, tc.def_u);
        rt.bus_write16(types.addr.battle_ctx_defender +% 0x08, @bitCast(tc.def_rem));
        rt.bus_write16(types.addr.battle_ctx_defender +% 0x12, @bitCast(tc.def_loss));

        rt.bus_write32(score_pt, 0x1234_5678);
        const nr = ai.evaluateAiCombatTradeNative(score_pt);
        const ns = rt.bus_read32(score_pt);

        rt.bus_write32(score_pt, 0x1234_5678);
        const ir: i32 = @bitCast(runInterp(0x0805F948, .{ score_pt, 0, 0, 0 }));
        const is = rt.bus_read32(score_pt);
        try std.testing.expectEqual(ir, nr);
        try std.testing.expectEqual(is, ns);
    }

    // 5. collectAiAttackCandidates (0x0805F7E0) — direct (0) and indirect (1)
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, 0);
    rt.bus_write8(types.addr.active_cursor_state +% 4, 0b0001);
    rt.bus_write8(max_loss_slot, 100);
    rt.bus_write8(reach_buf +% 4 * 8 + 3, 2); // Mech 132 at (3,4) in reachability
    rt.bus_write8(reach_buf +% 3 * 8 + 4, 3); // enemy_inf 129 at (4,3) in reachability
    rt.bus_write8(reach_buf +% 3 * 8 + 2, 1); // (2,3) adjacent passable
    setMapCell(ws, 4, 3, 129, 0x01, 0, 0, 0);
    for ([_]u32{ 0, 1 }) |ind| {
        const arty_u = writeFullUnit(unit_list, 3, 10, 0, 1, 3, 100, 0x48, 50, 0, 0, 0);
        if (ind == 0) {
            rt.bus_write8(types.addr.selected_unit_idx, 1);
            rt.bus_write32(types.addr.active_unit_ptr, tank_u);
        } else {
            rt.bus_write8(types.addr.selected_unit_idx, 3);
            rt.bus_write32(types.addr.active_unit_ptr, arty_u);
        }
        rt.bus_write32(types.addr.rng_seed, 0x0000_BEEF);
        seedCandidates(cand_buf, &.{ .{ 9, 9, 9, 9 }, .{ 9, 9, 9, 9 }, .{ 9, 9, 9, 9 }, .{ 9, 9, 9, 9 } });
        const nc = ai.collectAiAttackCandidatesNative(ind);
        var nat_cb: [64]u8 = undefined;
        readBytes(cand_buf, &nat_cb);

        rt.bus_write32(types.addr.rng_seed, 0x0000_BEEF);
        seedCandidates(cand_buf, &.{ .{ 9, 9, 9, 9 }, .{ 9, 9, 9, 9 }, .{ 9, 9, 9, 9 }, .{ 9, 9, 9, 9 } });
        const ic: i32 = @bitCast(runInterp(0x0805F7E0, .{ ind, 0, 0, 0 }));
        var int_cb: [64]u8 = undefined;
        readBytes(cand_buf, &int_cb);
        try std.testing.expectEqual(ic, nc);
        try std.testing.expectEqualSlices(u8, &int_cb, &nat_cb);
    }

    // 6. checkArmyHqDistance (0x0805FF00) & findNearestEnemyHqTile (0x0805FE38)
    rt.bus_write8(types.addr.army_alive_table +% 1, 1);
    rt.bus_write8(types.addr.army_alive_table +% 2, 1);
    rt.bus_write8(types.addr.army_alive_table +% 3, 1);
    rt.bus_write8(types.addr.army_alive_table +% 4, 0); // dead
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_bit"), 0b1110); // armies 2, 3, 4 enemies
    rt.bus_write8(entity_tbl +% 2 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "hq_x"), 5);
    rt.bus_write8(entity_tbl +% 2 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "hq_y"), 1);
    rt.bus_write8(entity_tbl +% 3 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "hq_x"), 2);
    rt.bus_write8(entity_tbl +% 3 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "hq_y"), 6);
    setMapCell(ws, 5, 1, 0, (2 << 5) | 0x08, 0, 0, 0);
    setMapCell(ws, 2, 6, 0, (3 << 5) | 0x08, 0, 0, 0);
    rt.bus_write8(reach_buf +% 1 * 8 + 5, 7);
    rt.bus_write8(reach_buf +% 6 * 8 + 2, 3);

    rt.bus_write16(score_pt, 10);
    rt.bus_write32(out_pt, 0);
    ai.checkArmyHqDistanceNative(3, score_pt, out_pt);
    const nhd = rt.bus_read16(score_pt);
    const nhp = rt.bus_read32(out_pt);
    rt.bus_write16(score_pt, 10);
    rt.bus_write32(out_pt, 0);
    _ = runInterp(0x0805FF00, .{ 3, score_pt, out_pt, 0 });
    try std.testing.expectEqual(rt.bus_read16(score_pt), nhd);
    try std.testing.expectEqual(rt.bus_read32(out_pt), nhp);

    rt.bus_write32(out_pt, 0);
    const nhq = ai.findNearestEnemyHqTileNative(out_pt);
    const nhqp = rt.bus_read32(out_pt);
    rt.bus_write32(out_pt, 0);
    const ihq: i32 = @bitCast(runInterp(0x0805FE38, .{ out_pt, 0, 0, 0 }));
    try std.testing.expectEqual(ihq, nhq);
    try std.testing.expectEqual(rt.bus_read32(out_pt), nhqp);

    rt.bus_write8(reach_buf +% 1 * 8 + 5, 0xFF);
    rt.bus_write8(reach_buf +% 6 * 8 + 2, 0xFF);
    try std.testing.expectEqual(@as(i32, @bitCast(runInterp(0x0805FE38, .{ out_pt, 0, 0, 0 }))), ai.findNearestEnemyHqTileNative(out_pt));

    // 7. Tile collectors: collectReachableCapturableProperties (0x08060858),
    //    collectReachableFriendlyRepairOrSupplyTiles (0x08060F14),
    //    collectReachableActiveArmyInfantryTiles (0x0806103C),
    //    collectReachableActiveArmyLanderTiles (0x0806112C)
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    rt.bus_write16(types.addr.active_army_owner_mask, 1 << 5);
    rt.bus_write8(types.addr.selected_unit_idx, 1);
    rt.bus_write8(types.addr.ai_unit_assigned_flags +% 4, 0);
    rt.bus_write8(types.addr.ai_unit_assigned_flags +% 5, 1); // assigned -> excluded
    rt.bus_write8(types.addr.ai_unit_assigned_flags +% 6, 0);
    _ = writeFullUnit(unit_list, 4, 1, 0, 1, 5, 100, 0, 99, 0, 0, 0); // unassigned infantry at (1,5)
    _ = writeFullUnit(unit_list, 5, 2, 0, 2, 5, 100, 0, 70, 0, 0, 0); // assigned mech at (2,5)
    _ = writeFullUnit(unit_list, 6, 23, 0, 3, 5, 100, 0, 99, 0, 0, 0); // unassigned lander at (3,5)
    setMapCell(ws, 1, 5, 4, (1 << 5) | 0x06, 1, 0, 1); // friendly city with supply_layer=1
    setMapCell(ws, 2, 5, 5, (0 << 5) | 0x06, 2, 0, 1); // neutral city
    setMapCell(ws, 3, 5, 6, 0x10, 1, 0, 1); // reef/sea? tid=0x10 with supply_layer=1
    rt.bus_write8(reach_buf +% 5 * 8 + 1, 2);
    rt.bus_write8(reach_buf +% 5 * 8 + 2, 4);
    rt.bus_write8(reach_buf +% 5 * 8 + 3, 6);

    rt.bus_write8(reach_buf +% 1 * 8 + 5, 5); // enemy HQ (5,1) reachable again
    const ncap = ai.collectReachableCapturablePropertiesNative(node_buf);
    var nat_nodes: [48]u8 = undefined;
    readBytes(node_buf, &nat_nodes);
    const icap: i32 = @bitCast(runInterp(0x08060858, .{ node_buf, 0, 0, 0 }));
    var int_nodes: [48]u8 = undefined;
    readBytes(node_buf, &int_nodes);
    try std.testing.expectEqual(icap, ncap);
    try std.testing.expectEqualSlices(u8, &int_nodes, &nat_nodes);

    for ([_]struct { addr: u32, func: *const fn (u32) void }{
        .{ .addr = 0x08060F14, .func = &ai.collectReachableFriendlyRepairOrSupplyTilesNative },
        .{ .addr = 0x0806103C, .func = &ai.collectReachableActiveArmyInfantryTilesNative },
        .{ .addr = 0x0806112C, .func = &ai.collectReachableActiveArmyLanderTilesNative },
    }) |tc| {
        for (0..48) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xCC);
        tc.func(node_buf);
        readBytes(node_buf, &nat_nodes);
        for (0..48) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xCC);
        _ = runInterp(tc.addr, .{ node_buf, 0, 0, 0 });
        readBytes(node_buf, &int_nodes);
        try std.testing.expectEqualSlices(u8, &int_nodes, &nat_nodes);
    }

    // 8. expandReachabilityByActiveUnitRange (0x08060938) & assignAiZoneTargetFromNodeList (0x08060980)
    const exp_buf = reach_buf;
    for ([_]u32{ tank_u, writeFullUnit(unit_list, 7, 10, 0, 2, 2, 100, 0, 50, 0, 0, 0) }) |au| {
        rt.bus_write32(types.addr.active_unit_ptr, au);
        pathfinding.fillMapByteLayerNative(exp_buf, 0xFF);
        rt.bus_write8(exp_buf +% 4 * 8 + 4, 0x78);
        ai.expandReachabilityByActiveUnitRangeNative();
        var nat_exp: [64]u8 = undefined;
        readBytes(exp_buf, &nat_exp);

        pathfinding.fillMapByteLayerNative(exp_buf, 0xFF);
        rt.bus_write8(exp_buf +% 4 * 8 + 4, 0x78);
        _ = runInterp(0x08060938, .{ 0, 0, 0, 0 });
        var int_exp: [64]u8 = undefined;
        readBytes(exp_buf, &int_exp);
        try std.testing.expectEqualSlices(u8, &int_exp, &nat_exp);
    }

    rt.bus_write32(types.addr.ai_zone_quota_cap, 3);
    const seedZoneNodes = struct {
        fn s(buf: u32, ztbl: u32) void {
            const entries = [_][3]i32{ .{ 1, 5, 10 }, .{ 2, 5, 20 }, .{ 0, 0, -1 } };
            for (entries, 0..) |e, i| {
                const ep = buf +% @as(u32, @intCast(i * 4));
                rt.bus_write8(ep +% 0, @intCast(e[0]));
                rt.bus_write8(ep +% 1, @intCast(e[1]));
                rt.bus_write16(ep +% 2, @bitCast(@as(i16, @intCast(e[2]))));
            }
            rt.bus_write8(ztbl +% 1 * 8 +% 3, 5); // zone 1 full (5 > quota)
            rt.bus_write8(ztbl +% 2 * 8 +% 3, 1); // zone 2 available
        }
    }.s;
    seedZoneNodes(node_buf, zone_tbl);
    rt.bus_write32(out_pt, 0x9999_8888);
    ai.assignAiZoneTargetFromNodeListNative(6, 5, 0, node_buf, out_pt);
    const n_zout = rt.bus_read32(out_pt);
    const n_zslot = rt.bus_read8(zone_tbl +% 2 * 8 +% 3);

    seedZoneNodes(node_buf, zone_tbl);
    rt.bus_write32(out_pt, 0x9999_8888);
    _ = runInterpStack(0x08060980, .{ 6, 5, 0, node_buf }, &.{out_pt});
    try std.testing.expectEqual(rt.bus_read32(out_pt), n_zout);
    try std.testing.expectEqual(rt.bus_read8(zone_tbl +% 2 * 8 +% 3), n_zslot);

    // 9. getAiFundsTier (0x08060ED8) & findBestResupplyTargetUnit (0x08061710)
    for ([_]u16{ 0, 499, 500, 501, 1000, 1001, 2000, 2001, 4000, 4001, 65535 }) |v| {
        try std.testing.expectEqual(
            @as(u8, @truncate(runInterp(0x08060ED8, .{ v, 0, 0, 0 }))),
            ai.getAiFundsTierNative(v),
        );
    }

    rt.bus_write16(types.addr.active_army_unit_base, 0);
    rt.bus_write32(types.addr.active_unit_ptr, tank_u);
    pathfinding.fillMapByteLayerNative(reach_buf, 0xFF);
    rt.bus_write8(reach_buf +% 2 * 8 + 1, 1);
    rt.bus_write8(reach_buf +% 2 * 8 + 2, 1);
    rt.bus_write8(reach_buf +% 2 * 8 + 3, 1);
    _ = writeFullUnit(unit_list, 10, 16, 0, 1, 2, 100, 0, 15, 0, 0, 1); // Fighter (prio 5) fuel 15 -> wins!
    _ = writeFullUnit(unit_list, 11, 6, 0, 2, 2, 100, 0, 10, 0, 0, 1); // Tank (prio 0) fuel 10
    _ = writeFullUnit(unit_list, 12, 16, 0x08, 3, 2, 100, 0, 1, 0, 0, 1); // Carried -> skipped

    rt.bus_write32(score_pt, 0);
    ai.findBestResupplyTargetUnitNative(score_pt);
    const n_resup = rt.bus_read32(score_pt);
    rt.bus_write32(score_pt, 0);
    _ = runInterp(0x08061710, .{ score_pt, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read32(score_pt), n_resup);
}

// ---------------------------------------------------------------------------
// Phase 9H.3 — AI Production Strategy, Facility Queue & Tile Evaluators
// ---------------------------------------------------------------------------

test "oracle 9H.3: AI production strategy, facility queue & transport/tile evaluators" {
    resetWram();

    const ws = seedMapDimensions(8, 8);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);
    const zone_tbl = rt.bus_read32(types.addr.ai_zone_table_ptr);
    const ai_profile = rt.bus_read32(types.addr.ai_profile_ptr);
    const ai_build_q = rt.bus_read32(types.addr.ai_build_queue_ptr);
    const node_buf = ws +% 0x5200;
    const out_pt = ws +% 0x5400;
    const reach_buf = ws +% 0x5600;

    rt.bus_write32(types.addr.ai_node_list_ptr, node_buf);
    for (0..8) |y| {
        rt.bus_write32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2), reach_buf +% @as(u32, @intCast(y)) * 8);
    }

    const writeU = struct {
        fn w(base: u32, idx: u32, utype: u8, x: u8, y: u8, c9: u8) u32 {
            const p = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(p +% 0, utype);
            rt.bus_write8(p +% 2, x);
            rt.bus_write8(p +% 3, y);
            rt.bus_write8(p +% 9, c9);
            return p;
        }
    }.w;

    const setTile = struct {
        fn s(map_ws: u32, x: u16, y: u16, occ: u8, terr: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            const cell = @as(u32, row) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, cell), occ);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), terr);
        }
    }.s;

    // 1. isTileNearEnemyHq (0x080619F8) & canActiveUnitStopOnTile (0x080604D0) & updateAiActiveUnitRole (0x08061A64)
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write16(types.addr.active_army_owner_mask, 1 << 5);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_bit"), 0b0010); // Army 2 enemy
    rt.bus_write8(entity_tbl +% 2 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "hq_x"), 4);
    rt.bus_write8(entity_tbl +% 2 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "hq_y"), 4);

    for ([_][2]u16{ .{ 4, 4 }, .{ 2, 2 }, .{ 6, 6 }, .{ 1, 4 }, .{ 4, 7 } }) |pt| {
        try std.testing.expectEqual(
            @as(u8, @truncate(runInterp(0x080619F8, .{ pt[0], pt[1], 0, 0 }))),
            ai.isTileNearEnemyHqNative(pt[0], pt[1]),
        );
    }

    const tank_u = writeU(unit_list, 1, 6, 1, 1, 1);
    const inf_u = writeU(unit_list, 2, 1, 1, 2, 1);
    const ftr_u = writeU(unit_list, 3, 16, 1, 3, 0); // role 4, c9&7 == 0
    const ftr_u2 = writeU(unit_list, 4, 16, 1, 4, 1); // role 4, c9&7 == 1
    for ([_]u32{ tank_u, ftr_u, ftr_u2 }) |up| {
        rt.bus_write32(types.addr.active_unit_ptr, up);
        rt.bus_write8(types.addr.ai_active_unit_role_50dc, 0xAA);
        ai.updateAiActiveUnitRoleNative();
        const nr = rt.bus_read8(types.addr.ai_active_unit_role_50dc);
        rt.bus_write8(types.addr.ai_active_unit_role_50dc, 0xAA);
        _ = runInterp(0x08061A64, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read8(types.addr.ai_active_unit_role_50dc), nr);
    }

    setTile(ws, 0, 0, 2, 0x01); // occupied by unit 2
    setTile(ws, 1, 1, 1, 0x01); // occupied by self (selected=1) on plain
    setTile(ws, 2, 1, 0, (1 << 5) | 0x06); // friendly city (prod_flag=0)
    setTile(ws, 3, 1, 0, (1 << 5) | 0x0E); // friendly base/airport (prod_flag=1)
    setTile(ws, 4, 1, 0, (0 << 5) | 0x06); // neutral city
    setTile(ws, 5, 4, 0, (2 << 5) | 0x06); // enemy city near HQ (4,4)
    setTile(ws, 0, 7, 0, (2 << 5) | 0x06); // enemy city far from HQ
    rt.bus_write8(types.addr.selected_unit_idx, 1);
    for ([_]u32{ tank_u, inf_u }) |up| {
        rt.bus_write32(types.addr.active_unit_ptr, up);
        for ([_]u8{ 0, 1 }) |role| {
            rt.bus_write8(types.addr.ai_active_unit_role_50dc, role);
            for ([_]u8{ 0, 2 }) |fl| {
                rt.bus_write8(types.addr.ai_flags_5008, fl);
                for ([_][2]i16{ .{ 0, 0 }, .{ 1, 1 }, .{ 2, 1 }, .{ 3, 1 }, .{ 4, 1 }, .{ 5, 4 }, .{ 0, 7 } }) |pt| {
                    try std.testing.expectEqual(
                        @as(u8, @truncate(runInterp(0x080604D0, .{ @bitCast(@as(i32, pt[0])), @bitCast(@as(i32, pt[1])), 0, 0 }))),
                        ai.canActiveUnitStopOnTileNative(pt[0], pt[1]),
                    );
                }
            }
        }
    }

    // 2. Shore/port pickers & collectors (0x08061E14, 0x08061DC0, 0x0806164C, 0x08061808)
    for (0..8) |y| {
        for (0..8) |x| {
            setTile(ws, @intCast(x), @intCast(y), 0, 0x01);
            rt.bus_write8(reach_buf +% @as(u32, @intCast(y)) * 8 +% @as(u32, @intCast(x)), 0xFF);
        }
    }
    setTile(ws, 2, 3, 0, 0x0D); // shoal
    setTile(ws, 4, 3, 0, 0x0B); // port
    rt.bus_write8(reach_buf +% 3 * 8 + 2, 0x78); // excluded by != 0x78
    rt.bus_write8(reach_buf +% 3 * 8 + 4, 3); // valid port!
    rt.bus_write32(out_pt, 0xAAAA_BBBB);
    ai.tryPickAdjacentShoreOrPortTileNative(4, 3, out_pt);
    const n_sp = rt.bus_read32(out_pt);
    rt.bus_write32(out_pt, 0xAAAA_BBBB);
    _ = runInterp(0x08061E14, .{ 4, 3, out_pt, 0 });
    try std.testing.expectEqual(rt.bus_read32(out_pt), n_sp);

    for ([_][2]i32{ .{ 3, 3 }, .{ 0, 0 } }) |xy| {
        rt.bus_write32(out_pt, 0);
        const nr = ai.findAdjacentShoreOrPortTileNative(xy[0], xy[1], out_pt);
        const np = rt.bus_read32(out_pt);
        rt.bus_write32(out_pt, 0);
        const ir: u8 = @truncate(runInterp(0x08061DC0, .{ @bitCast(xy[0]), @bitCast(xy[1]), out_pt, 0 }));
        try std.testing.expectEqual(ir, nr);
        try std.testing.expectEqual(rt.bus_read32(out_pt), np);
    }

    rt.bus_write16(types.addr.active_army_unit_base, 0);
    _ = writeU(unit_list, 5, 1, 3, 3, 0x18); // Inf eligible, adjacent port (4,3)
    _ = writeU(unit_list, 6, 1, 6, 6, 0x18); // Inf no adjacent shore/port
    _ = writeU(unit_list, 7, 23, 1, 6, 0x00); // Lander cargo=0 (<2)
    _ = writeU(unit_list, 8, 23, 2, 6, 0x80); // Lander cargo=2 (>1)
    rt.bus_write8(reach_buf +% 3 * 8 + 3, 2);
    rt.bus_write8(reach_buf +% 6 * 8 + 6, 4);
    rt.bus_write8(types.addr.ai_unit_assigned_flags +% 5, 0);
    for (0..24) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xCC);
    ai.collectReachableCargoPickupUnitsNative(node_buf);
    var n_pick: [24]u8 = undefined;
    readBytes(node_buf, &n_pick);
    for (0..24) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xCC);
    _ = runInterp(0x0806164C, .{ node_buf, 0, 0, 0 });
    var i_pick: [24]u8 = undefined;
    readBytes(node_buf, &i_pick);
    try std.testing.expectEqualSlices(u8, &i_pick, &n_pick);

    for (0..24) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xCC);
    const nlnd = ai.collectActiveArmyAvailableLandersNative(node_buf);
    var n_lnd: [24]u8 = undefined;
    readBytes(node_buf, &n_lnd);
    for (0..24) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xCC);
    const ilnd: i32 = @bitCast(runInterp(0x08061808, .{ node_buf, 0, 0, 0 }));
    var i_lnd: [24]u8 = undefined;
    readBytes(node_buf, &i_lnd);
    try std.testing.expectEqual(ilnd, nlnd);
    try std.testing.expectEqualSlices(u8, &i_lnd, &n_lnd);

    // 3. Open non-property pickers (0x08063210, 0x0806198C) & transport domain category (0x080625CC)
    setTile(ws, 5, 3, 0, 0x01); // open plain
    rt.bus_write8(reach_buf +% 3 * 8 + 5, 2);
    rt.bus_write32(out_pt, 0x5555_6666);
    ai.tryPickAdjacentOpenNonPropertyTileNative(5, 3, out_pt);
    const n_onp = rt.bus_read32(out_pt);
    rt.bus_write32(out_pt, 0x5555_6666);
    _ = runInterp(0x08063210, .{ 5, 3, out_pt, 0 });
    try std.testing.expectEqual(rt.bus_read32(out_pt), n_onp);

    rt.bus_write32(out_pt, (3 << 16) | 4); // (4,3) -> has (5,3)
    const nof = ai.findAdjacentOpenNonPropertyTileNative(out_pt);
    const nofp = rt.bus_read32(out_pt);
    rt.bus_write32(out_pt, (3 << 16) | 4);
    const iof: u8 = @truncate(runInterp(0x0806198C, .{ out_pt, 0, 0, 0 }));
    try std.testing.expectEqual(iof, nof);
    try std.testing.expectEqual(rt.bus_read32(out_pt), nofp);

    for ([_]u32{ 1, 6, 16 }) |ut| { // 1=inf (dom 1), 6=tank (dom 2?), 16=ftr (dom 0x10)
        rt.bus_write32(types.addr.ai_prod_denom_5104, ut);
        try std.testing.expectEqual(
            @as(u8, @truncate(runInterp(0x080625CC, .{ 0, 0, 0, 0 }))),
            ai.getAiTransportMoveDomainCategoryNative(),
        );
    }

    // 4. Facility queue builder (0x08067684)
    setTile(ws, 1, 2, 0, (1 << 5) | 0x0E); // owned empty base/airport (tid=0x0E -> queue_type=2)
    setTile(ws, 2, 2, 1, (1 << 5) | 0x0A); // owned occupied -> skipped
    setTile(ws, 3, 2, 0, (1 << 5) | 0x0A); // owned empty -> included (queue_type=4)
    setTile(ws, 4, 2, 0, (2 << 5) | 0x0A); // enemy -> skipped
    rt.bus_write8(zone_tbl +% 0 * 8 + 0, 1);
    rt.bus_write8(zone_tbl +% 0 * 8 + 1, 1);
    rt.bus_write8(zone_tbl +% 0 * 8 + 2, 2);
    rt.bus_write8(zone_tbl +% 1 * 8 + 0, 2);
    rt.bus_write8(zone_tbl +% 1 * 8 + 1, 2);
    rt.bus_write8(zone_tbl +% 1 * 8 + 2, 2);
    rt.bus_write8(zone_tbl +% 2 * 8 + 0, 3);
    rt.bus_write8(zone_tbl +% 2 * 8 + 1, 3);
    rt.bus_write8(zone_tbl +% 2 * 8 + 2, 2);
    rt.bus_write8(zone_tbl +% 3 * 8 + 0, 4);
    rt.bus_write8(zone_tbl +% 3 * 8 + 1, 4);
    rt.bus_write8(zone_tbl +% 3 * 8 + 2, 2);
    rt.bus_write8(zone_tbl +% 4 * 8 + 0, 0xFF);

    rt.bus_write32(types.addr.ai_build_cursor_5004, 99);
    const n_bq = ai.buildAiProductionFacilityQueueNative();
    var nat_bq: [24]u8 = undefined;
    readBytes(ai_build_q, &nat_bq);
    const n_cur = rt.bus_read32(types.addr.ai_build_cursor_5004);
    rt.bus_write32(types.addr.ai_build_cursor_5004, 99);
    const i_bq: i32 = @bitCast(runInterp(0x08067684, .{ 0, 0, 0, 0 }));
    var int_bq: [24]u8 = undefined;
    readBytes(ai_build_q, &int_bq);
    try std.testing.expectEqual(i_bq, n_bq);
    try std.testing.expectEqual(rt.bus_read32(types.addr.ai_build_cursor_5004), n_cur);
    try std.testing.expectEqualSlices(u8, &int_bq, &nat_bq);

    // Add a Port too (tid=0x0B -> queue_type=6) for transport/sub evaluators
    setTile(ws, 5, 2, 0, (1 << 5) | 0x0B);
    rt.bus_write8(zone_tbl +% 4 * 8 + 0, 5);
    rt.bus_write8(zone_tbl +% 4 * 8 + 1, 5);
    rt.bus_write8(zone_tbl +% 4 * 8 + 2, 2);
    rt.bus_write8(zone_tbl +% 5 * 8 + 0, 0xFF);
    _ = ai.buildAiProductionFacilityQueueNative();

    // 5. Transport & sub production evaluators (0x080670A0, 0x080670EC, 0x08067154, 0x08067064, 0x080671AC)
    rt.bus_write8(ai_profile +% 4, 25); // T-Copter thresh
    rt.bus_write8(ai_profile +% 5, 20); // APC thresh (flags&1)
    rt.bus_write8(ai_profile +% 6, 30); // APC thresh (!flags&1)
    rt.bus_write8(ai_profile +% 7, 20); // Lander thresh
    rt.bus_write8(ai_profile +% 0x22, 1); // Min ground units for lander
    rt.bus_write32(types.addr.ai_prod_denom_5104, 10);
    rt.bus_write32(types.addr.ai_sub_target_count_5014, 2);

    for ([_]struct { addr: u32, func: *const fn () void }{
        .{ .addr = 0x080670A0, .func = &ai.evaluateAiTCopterNeedNative },
        .{ .addr = 0x080670EC, .func = &ai.evaluateAiApcNeedNative },
        .{ .addr = 0x08067154, .func = &ai.evaluateAiLanderNeedNative },
        .{ .addr = 0x08067064, .func = &ai.evaluateAiTransportProductionNeedsNative },
        .{ .addr = 0x080671AC, .func = &ai.evaluateAiSubmarineNeedNative },
    }) |tc| {
        for ([_]u8{ 0, 3 }) |fl| {
            rt.bus_write8(types.addr.ai_flags_50e4, fl);
            rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 0);
            tc.func();
            const nv = rt.bus_read8(types.addr.ai_scratch_50f0 +% 6);
            rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 0);
            _ = runInterp(tc.addr, .{ 0, 0, 0, 0 });
            try std.testing.expectEqual(rt.bus_read8(types.addr.ai_scratch_50f0 +% 6), nv);
        }
    }

    // 6. Affordability filter, ratio tie-breaker & composition selector (0x08067850, 0x08067978, 0x08067624)
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "co_id"), 1);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "active_flag"), 0);
    rt.bus_write32(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "gold"), 5000);
    rt.bus_write32(types.addr.ai_total_units, 10);
    rt.bus_write8(ai_profile +% 8, 50); // max ratio
    for (1..25) |u| {
        const off: u32 = @intCast((u - 1) * 12);
        rt.bus_write8(ai_profile +% off +% 0x1B, if (u == 1) 40 else if (u == 6) 60 else 10);
    }

    rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 0);
    ai.chooseAiCompositionBuildUnitNative();
    const n_chosen = rt.bus_read8(types.addr.ai_scratch_50f0 +% 6);
    var nat_rat: [50]u8 = undefined;
    readBytes(types.addr.ai_ratio_table, &nat_rat);

    rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 0);
    _ = runInterp(0x08067624, .{ 0, 0, 0, 0 });
    var int_rat: [50]u8 = undefined;
    readBytes(types.addr.ai_ratio_table, &int_rat);
    try std.testing.expectEqual(rt.bus_read8(types.addr.ai_scratch_50f0 +% 6), n_chosen);
    try std.testing.expectEqualSlices(u8, &int_rat, &nat_rat);

    // Explicitly test tie-breaker + max ratio rejection (0xFF)
    for (1..25) |u| rt.bus_write16(types.addr.ai_ratio_table +% (@as(u32, @intCast(u)) << 1), 10);
    rt.bus_write16(types.addr.ai_ratio_table +% (1 << 1), 5);
    rt.bus_write16(types.addr.ai_ratio_table +% (6 << 1), 5);
    try std.testing.expectEqual(
        @as(u8, @truncate(runInterp(0x08067978, .{ 0, 0, 0, 0 }))),
        ai.selectLowestRatioAiBuildUnitTypeNative(),
    );
    for (1..25) |u| rt.bus_write16(types.addr.ai_ratio_table +% (@as(u32, @intCast(u)) << 1), 120);
    try std.testing.expectEqual(
        @as(u8, @truncate(runInterp(0x08067978, .{ 0, 0, 0, 0 }))),
        ai.selectLowestRatioAiBuildUnitTypeNative(),
    );
}

test "oracle 9H.4: AI routes, repair/carrier collectors & unload passability" {
    resetWram();

    const ws = seedMapDimensions(8, 8);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);
    const node_buf = ws +% 0x5200;
    const out_pt = ws +% 0x5400;
    const out_y = ws +% 0x5404;
    const grp_ptr = ws +% 0x5408;
    const slot_ptr = ws +% 0x540C;
    const reach_buf = ws +% 0x5600;

    rt.bus_write32(types.addr.ai_node_list_ptr, node_buf);
    for (0..8) |y| {
        rt.bus_write32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2), reach_buf +% @as(u32, @intCast(y)) * 8);
    }

    const writeU = struct {
        fn w(base: u32, idx: u32, utype: u8, st1: u8, x: u8, y: u8, c7: u8, c8: u8, cb: u8) u32 {
            const p = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(p +% 0, utype);
            rt.bus_write8(p +% 1, st1);
            rt.bus_write8(p +% 2, x);
            rt.bus_write8(p +% 3, y);
            rt.bus_write8(p +% 7, c7);
            rt.bus_write8(p +% 8, c8);
            rt.bus_write8(p +% 0xB, cb);
            return p;
        }
    }.w;

    const setTile = struct {
        fn s(map_ws: u32, x: u16, y: u16, occ: u8, terr: u8, drop: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            const cell = @as(u32, row) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, cell), occ);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), terr);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.ai_dropoff_layer_off, cell), drop);
        }
    }.s;

    // Clear map & reachability grid
    for (0..8) |y| {
        for (0..8) |x| {
            setTile(ws, @intCast(x), @intCast(y), 0, 0x01, 0);
            rt.bus_write8(reach_buf +% @as(u32, @intCast(y)) * 8 +% @as(u32, @intCast(x)), 0xFF);
        }
    }

    // Army 1 = player (team 1, owner mask 1<<5), Army 2 = enemy (team 2, owner mask 2<<5)
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write16(types.addr.active_army_owner_mask, 1 << 5);
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_id"), 1);
    rt.bus_write8(entity_tbl +% 2 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_id"), 2);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_bit"), 0b0010);
    rt.bus_write8(entity_tbl +% 2 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_bit"), 0b0001);

    // 1. collectReachableFriendlyRepairFacilities (0x0806121C)
    // Tank (type 6 -> role 2 -> factory tid 0x0A) vs Fighter (type 16 -> airport tid 0x0E)
    const tank_u = writeU(unit_list, 1, 6, 0, 1, 1, 0, 0, 0);
    const tank_status5 = writeU(unit_list, 2, 6, 0, 2, 1, 0, 0, 5);
    _ = writeU(unit_list, 3, 1, 0, 3, 1, 0, 0, 0); // other unit
    setTile(ws, 0, 1, 0, (1 << 5) | 0x0A, 0); // open friendly factory
    setTile(ws, 1, 1, 1, (1 << 5) | 0x0A, 0); // self-occupied non-status-5
    setTile(ws, 2, 1, 2, (1 << 5) | 0x0A, 0); // self-occupied status-5 (excluded)
    setTile(ws, 3, 1, 3, (1 << 5) | 0x0A, 0); // other unit occupied (excluded)
    setTile(ws, 4, 1, 0, (1 << 5) | 0x0E, 0); // friendly airport (wrong facility)
    setTile(ws, 5, 1, 0, (2 << 5) | 0x0A, 0); // enemy factory (excluded)
    for (0..6) |x| rt.bus_write8(reach_buf +% 1 * 8 +% @as(u32, @intCast(x)), @intCast(x + 1));

    for ([_]struct { idx: u8, ptr: u32 }{
        .{ .idx = 1, .ptr = tank_u },
        .{ .idx = 2, .ptr = tank_status5 },
    }) |tc| {
        rt.bus_write8(types.addr.selected_unit_idx, tc.idx);
        rt.bus_write32(types.addr.active_unit_ptr, tc.ptr);
        for (0..32) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xAA);
        ai.collectReachableFriendlyRepairFacilitiesNative(node_buf);
        var nat_b: [32]u8 = undefined;
        readBytes(node_buf, &nat_b);

        for (0..32) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xAA);
        _ = runInterp(0x0806121C, .{ node_buf, 0, 0, 0 });
        var int_b: [32]u8 = undefined;
        readBytes(node_buf, &int_b);
        try std.testing.expectEqualSlices(u8, &int_b, &nat_b);
    }

    // 2. collectReachableSupplyUnits (0x0806138C) & collectReachableFriendlyRepairOrCarrierTiles (0x080614A8)
    _ = writeU(unit_list, 4, 7, 0, 1, 2, 0, 0, 0); // APC visible, reachable
    _ = writeU(unit_list, 5, 7, 0x08, 2, 2, 0, 0, 0); // APC flag & 8 (excluded)
    _ = writeU(unit_list, 6, 22, 0, 3, 2, 0, 0, 0); // Cruiser c7=0, c8=0 (empty)
    _ = writeU(unit_list, 7, 22, 0, 4, 2, 9, 0, 0); // Cruiser c7=9, c8=0
    _ = writeU(unit_list, 8, 22, 0, 5, 2, 9, 10, 0); // Cruiser c7=9, c8=10 (full)
    const copter_u = writeU(unit_list, 9, 19, 0, 0, 2, 0, 0, 0); // B-Copter (0x13)
    const tcpt_u = writeU(unit_list, 10, 20, 0, 0, 3, 0, 0, 0); // T-Copter (0x14)
    const air_ftr = writeU(unit_list, 11, 16, 0, 0, 4, 0, 0, 0); // Fighter (0x10)

    setTile(ws, 1, 2, 4, 0x01, 0);
    setTile(ws, 2, 2, 5, 0x01, 0);
    setTile(ws, 3, 2, 6, 0x10, 0); // sea + Cruiser
    setTile(ws, 4, 2, 7, 0x10, 0);
    setTile(ws, 5, 2, 8, 0x10, 0);
    setTile(ws, 6, 2, 0, (1 << 5) | 0x06, 0); // open friendly city
    setTile(ws, 7, 2, 0, (1 << 5) | 0x0E, 0); // open friendly airport
    for (1..8) |x| rt.bus_write8(reach_buf +% 2 * 8 +% @as(u32, @intCast(x)), @intCast(x));

    for ([_]u32{ tank_u, copter_u, tcpt_u, air_ftr }) |up| {
        rt.bus_write32(types.addr.active_unit_ptr, up);
        for (0..40) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xAA);
        ai.collectReachableSupplyUnitsNative(node_buf);
        var nat_su: [40]u8 = undefined;
        readBytes(node_buf, &nat_su);
        for (0..40) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xAA);
        _ = runInterp(0x0806138C, .{ node_buf, 0, 0, 0 });
        var int_su: [40]u8 = undefined;
        readBytes(node_buf, &int_su);
        try std.testing.expectEqualSlices(u8, &int_su, &nat_su);

        for (0..40) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xAA);
        ai.collectReachableFriendlyRepairOrCarrierTilesNative(node_buf);
        var nat_rc: [40]u8 = undefined;
        readBytes(node_buf, &nat_rc);
        for (0..40) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xAA);
        _ = runInterp(0x080614A8, .{ node_buf, 0, 0, 0 });
        var int_rc: [40]u8 = undefined;
        readBytes(node_buf, &int_rc);
        try std.testing.expectEqualSlices(u8, &int_rc, &nat_rc);
    }

    // 3. Strategic Route Table: 0x080625FC, 0x080626E0, 0x080627C4
    // Army 1 -> +0xC00, Group 0 (+0x00 slots, +0x60 entries), Group 1 (+0x20 slots, +0x60+0x3E0 entries)
    const route_base1 = types.addr.ai_strategic_route_table +% 1 *% 0xC00;
    // Group 0 entries: (1,0) plain enemy, (2,0) allied tid=8, (3,0) enemy tid=8, 0xFF end
    setTile(ws, 1, 0, 0, (2 << 5) | 0x01, 0);
    setTile(ws, 2, 0, 0, (1 << 5) | 0x08, 0);
    setTile(ws, 3, 0, 0, (2 << 5) | 0x08, 0);
    rt.bus_write8(route_base1 +% 0x60 +% 0 * 8 + 0, 1);
    rt.bus_write8(route_base1 +% 0x60 +% 0 * 8 + 1, 0);
    rt.bus_write8(route_base1 +% 0x60 +% 1 * 8 + 0, 2);
    rt.bus_write8(route_base1 +% 0x60 +% 1 * 8 + 1, 0);
    rt.bus_write8(route_base1 +% 0x60 +% 2 * 8 + 0, 3);
    rt.bus_write8(route_base1 +% 0x60 +% 2 * 8 + 1, 0);
    rt.bus_write8(route_base1 +% 0x60 +% 3 * 8 + 0, 0xFF);
    // Group 2 empty (immediate 0xFF)
    rt.bus_write8(route_base1 +% 2 *% 0x3E0 +% 0x60, 0xFF);

    rt.bus_write8(types.addr.selected_unit_idx, 1);
    for ([_]u32{ 0, 2 }) |g| {
        rt.bus_write32(out_pt, 0xDEAD);
        rt.bus_write32(out_y, 0xBEEF);
        const nr = ai.findUnalliedTerrain8InStrategicRouteNative(g, out_pt, out_y);
        const nx = rt.bus_read32(out_pt);
        const ny = rt.bus_read32(out_y);
        rt.bus_write32(out_pt, 0xDEAD);
        rt.bus_write32(out_y, 0xBEEF);
        const ir: u8 = @truncate(runInterp(0x080625FC, .{ g, out_pt, out_y, 0 }));
        try std.testing.expectEqual(ir, nr);
        try std.testing.expectEqual(rt.bus_read32(out_pt), nx);
        try std.testing.expectEqual(rt.bus_read32(out_y), ny);
    }

    // Group 1 slots: slot 0 -> entry 0 (0xFE separator), slot 1 -> entry 1 ((2,0) allied -> skipped -> entry 2 -> (3,0) enemy!), slot 2 -> 0xFF
    rt.bus_write8(route_base1 +% (1 << 5) +% 0, 0);
    rt.bus_write8(route_base1 +% (1 << 5) +% 1, 1);
    rt.bus_write8(route_base1 +% (1 << 5) +% 2, 0xFF);
    const g1_entries = route_base1 +% 1 *% 0x3E0 +% 0x60;
    rt.bus_write8(g1_entries +% 0 * 8 + 0, 0xFE);
    rt.bus_write8(g1_entries +% 1 * 8 + 0, 2);
    rt.bus_write8(g1_entries +% 1 * 8 + 1, 0);
    rt.bus_write8(g1_entries +% 2 * 8 + 0, 3);
    rt.bus_write8(g1_entries +% 2 * 8 + 1, 0);
    rt.bus_write8(g1_entries +% 3 * 8 + 0, 0xFE);

    for ([_]u32{ 0, 2 }) |start_slot| {
        rt.bus_write32(grp_ptr, 1);
        rt.bus_write32(slot_ptr, start_slot);
        rt.bus_write32(out_pt, 0);
        rt.bus_write32(out_y, 0);
        const nr1 = ai.findNextUnalliedStrategicRouteTargetNative(grp_ptr, slot_ptr, out_pt, out_y);
        const ns1 = rt.bus_read32(slot_ptr);
        const nx1 = rt.bus_read32(out_pt);
        const ny1 = rt.bus_read32(out_y);
        rt.bus_write32(slot_ptr, start_slot);
        rt.bus_write32(out_pt, 0);
        rt.bus_write32(out_y, 0);
        const ir1: u8 = @truncate(runInterp(0x080626E0, .{ grp_ptr, slot_ptr, out_pt, out_y }));
        try std.testing.expectEqual(ir1, nr1);
        try std.testing.expectEqual(rt.bus_read32(slot_ptr), ns1);
        try std.testing.expectEqual(rt.bus_read32(out_pt), nx1);
        try std.testing.expectEqual(rt.bus_read32(out_y), ny1);

        rt.bus_write32(slot_ptr, start_slot);
        rt.bus_write32(out_pt, 0);
        rt.bus_write32(out_y, 0);
        const nr2 = ai.readStrategicRouteWaypointNative(grp_ptr, slot_ptr, out_pt, out_y);
        const ns2 = rt.bus_read32(slot_ptr);
        const nx2 = rt.bus_read32(out_pt);
        const ny2 = rt.bus_read32(out_y);
        rt.bus_write32(slot_ptr, start_slot);
        rt.bus_write32(out_pt, 0);
        rt.bus_write32(out_y, 0);
        const ir2: u8 = @truncate(runInterp(0x080627C4, .{ grp_ptr, slot_ptr, out_pt, out_y }));
        try std.testing.expectEqual(ir2, nr2);
        try std.testing.expectEqual(rt.bus_read32(slot_ptr), ns2);
        try std.testing.expectEqual(rt.bus_read32(out_pt), nx2);
        try std.testing.expectEqual(rt.bus_read32(out_y), ny2);
    }

    // 4. Dropoff collection (0x08062A90) & Lander unload finder (0x08062A0C) & Infantry passability (0x08062C90, 0x08062CFC)
    setTile(ws, 0, 5, 0, 0x10, 1); // sea dropoff, neighbors plain (1,5) passable!
    setTile(ws, 1, 5, 0, 0x01, 0); // plain
    setTile(ws, 7, 7, 0, 0x10, 1); // sea dropoff surrounded by sea (not infantry-passable)
    setTile(ws, 6, 7, 0, 0x10, 0);
    setTile(ws, 7, 6, 0, 0x10, 0);
    rt.bus_write8(reach_buf +% 5 * 8 + 0, 4);
    rt.bus_write8(reach_buf +% 7 * 8 + 7, 1);

    for (0..24) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xCC);
    ai.collectReachableDropoffLayerTilesNative();
    var n_drp: [24]u8 = undefined;
    readBytes(node_buf, &n_drp);
    for (0..24) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xCC);
    _ = runInterp(0x08062A90, .{ 0, 0, 0, 0 });
    var i_drp: [24]u8 = undefined;
    readBytes(node_buf, &i_drp);
    try std.testing.expectEqualSlices(u8, &i_drp, &n_drp);

    const lander_u = writeU(unit_list, 12, 23, 0, 0, 5, 3, 0, 0); // Lander carrying unit 3 (Infantry)
    rt.bus_write8(lander_u +% @offsetOf(types.UnitRecord, "fuel"), 99);
    rt.bus_write32(types.addr.active_unit_ptr, lander_u);
    // Test matching tile (0,5) within move range, and fallback when only far/non-infantry-adj node exists
    const seedNodes1 = struct {
        fn f(nb: u32) void {
            rt.bus_write8(nb +% 0, 7);
            rt.bus_write8(nb +% 1, 7);
            rt.bus_write16(nb +% 2, 1);
            rt.bus_write8(nb +% 4, 0);
            rt.bus_write8(nb +% 5, 5);
            rt.bus_write16(nb +% 6, 4);
            rt.bus_write16(nb +% 10, 0xFFFF);
        }
    }.f;
    seedNodes1(node_buf);
    rt.bus_write32(out_pt, 0);
    const n_lu1 = ai.findReachableLanderUnloadTileNative(out_pt);
    const n_lup1 = rt.bus_read32(out_pt);
    seedNodes1(node_buf);
    rt.bus_write32(out_pt, 0);
    const i_lu1: u8 = @truncate(runInterp(0x08062A0C, .{ out_pt, 0, 0, 0 }));
    try std.testing.expectEqual(@as(u8, 1), n_lu1);
    try std.testing.expectEqual(i_lu1, n_lu1);
    try std.testing.expectEqual(rt.bus_read32(out_pt), n_lup1);

    // Force fallback branch (only out-of-range node (0,5) with score 99)
    rt.bus_write8(node_buf +% 0, 0);
    rt.bus_write8(node_buf +% 1, 5);
    rt.bus_write16(node_buf +% 2, 99);
    rt.bus_write16(node_buf +% 6, 0xFFFF);
    rt.bus_write32(out_pt, 0);
    const n_lu2 = ai.findReachableLanderUnloadTileNative(out_pt);
    const n_lup2 = rt.bus_read32(out_pt);
    rt.bus_write8(node_buf +% 0, 0);
    rt.bus_write8(node_buf +% 1, 5);
    rt.bus_write16(node_buf +% 2, 99);
    rt.bus_write16(node_buf +% 6, 0xFFFF);
    rt.bus_write32(out_pt, 0);
    const i_lu2: u8 = @truncate(runInterp(0x08062A0C, .{ out_pt, 0, 0, 0 }));
    try std.testing.expectEqual(i_lu2, n_lu2);
    try std.testing.expectEqual(rt.bus_read32(out_pt), n_lup2);

    // 5. findCargoUnloadTileAt (0x08062B4C), tryPickPassableTileForUnitType (0x08062C10), tryPickSecondCargoUnloadTile (0x08062E30)
    // (0,5) is open sea? Wait: for Lander cargo unload, shoal/port (0x0D/0x0B) vs sea (0x10)
    setTile(ws, 2, 5, 0, 0x0D, 0); // shoal, open, neighbor (1,5) is plain
    for ([_][2]i32{ .{ 0, 5 }, .{ 2, 5 }, .{ 1, 2 } }) |xy| {
        rt.bus_write32(out_pt, 0x1111);
        const nc = ai.findCargoUnloadTileAtNative(xy[0], xy[1], out_pt);
        const ncp = rt.bus_read32(out_pt);
        rt.bus_write32(out_pt, 0x1111);
        const ic: u8 = @truncate(runInterp(0x08062B4C, .{ @bitCast(xy[0]), @bitCast(xy[1]), out_pt, 0 }));
        try std.testing.expectEqual(ic, nc);
        try std.testing.expectEqual(rt.bus_read32(out_pt), ncp);
    }

    for ([_][3]i32{ .{ -1, 0, 1 }, .{ 1, 5, 1 }, .{ 7, 7, 1 }, .{ 1, 2, 1 } }) |tc| {
        rt.bus_write32(out_pt, 0x7777);
        ai.tryPickPassableTileForUnitTypeNative(tc[0], tc[1], @intCast(tc[2]), out_pt);
        const npk = rt.bus_read32(out_pt);
        rt.bus_write32(out_pt, 0x7777);
        _ = runInterp(0x08062C10, .{ @bitCast(tc[0]), @bitCast(tc[1]), @intCast(tc[2]), out_pt });
        try std.testing.expectEqual(rt.bus_read32(out_pt), npk);

        try std.testing.expectEqual(
            @as(u8, @truncate(runInterp(0x08062CFC, .{ @bitCast(tc[0]), @bitCast(tc[1]), 0, 0 }))),
            ai.isTilePassableForInfantryNative(tc[0], tc[1]),
        );
    }
    try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x08062C90, .{ 2, 5, 0, 0 }))), ai.hasAdjacentInfantryPassableTileNative(2, 5));
    try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x08062C90, .{ 7, 7, 0, 0 }))), ai.hasAdjacentInfantryPassableTileNative(7, 7));

    rt.bus_write32(types.addr.ai_build_cursor_5004, 2);
    for ([_]struct { x: i32, y: i32, dir: u32 }{
        .{ .x = -1, .y = 0, .dir = 1 },
        .{ .x = 1, .y = 5, .dir = 2 }, // excluded dir_id
        .{ .x = 1, .y = 5, .dir = 3 }, // valid
        .{ .x = 7, .y = 7, .dir = 1 }, // impassable for Infantry
    }) |tc| {
        rt.bus_write32(out_pt, 0x8888);
        const nr = ai.tryPickSecondCargoUnloadTileNative(tc.x, tc.y, 1, tc.dir, out_pt);
        const np = rt.bus_read32(out_pt);
        rt.bus_write32(out_pt, 0x8888);
        const ir: u8 = @truncate(runInterpStack(0x08062E30, .{ @bitCast(tc.x), @bitCast(tc.y), 1, tc.dir }, &.{out_pt}));
        try std.testing.expectEqual(ir, nr);
        try std.testing.expectEqual(rt.bus_read32(out_pt), np);
    }

    // 6. findReachableEmptyTransportCopterTile (0x08063188) & isAiTurnModeActive (0x08063890)
    _ = writeU(unit_list, 13, 20, 0, 4, 4, 3, 0, 0); // T-Copter loaded (cargo0=3)
    _ = writeU(unit_list, 14, 20, 0, 5, 4, 0, 0, 0); // T-Copter empty, unreachable (-1)
    _ = writeU(unit_list, 15, 20, 0, 6, 4, 0, 0, 0); // T-Copter empty, reachable!
    rt.bus_write8(reach_buf +% 4 * 8 + 4, 2);
    rt.bus_write8(reach_buf +% 4 * 8 + 5, 0xFF);
    rt.bus_write8(reach_buf +% 4 * 8 + 6, 3);
    rt.bus_write32(out_pt, 0x9999);
    ai.findReachableEmptyTransportCopterTileNative(out_pt);
    const n_tc = rt.bus_read32(out_pt);
    rt.bus_write32(out_pt, 0x9999);
    _ = runInterp(0x08063188, .{ out_pt, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read32(out_pt), n_tc);

    for ([_]u8{ 0, 1, 2 }) |v| {
        rt.bus_write8(types.addr.ai_turn_active_flag, v);
        try std.testing.expectEqual(
            @as(u8, @truncate(runInterp(0x08063890, .{ 0, 0, 0, 0 }))),
            ai.isAiTurnModeActiveNative(),
        );
    }
}

test "oracle 9H.5: AI Meteor targets, queue sorter & action-phase queue builders" {
    resetWram();

    const ws = seedMapDimensions(8, 8);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);
    const reach_buf = ws +% 0x5600;

    for (0..8) |y| {
        rt.bus_write32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2), reach_buf +% @as(u32, @intCast(y)) * 8);
    }

    const clearOccupancy = struct {
        fn c(map_ws: u32) void {
            for (0..8) |y| {
                const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, @intCast(y)));
                for (0..8) |x| {
                    const cell = @as(u32, row) +% @as(u32, @intCast(x));
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_occupancy_layer_off, cell), 0);
                }
            }
        }
    }.c;

    const placeUnit = struct {
        fn p(map_ws: u32, base: u32, idx: u32, utype: u8, st1: u8, x: u8, y: u8, hp: u8) void {
            const u = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(u +% 0, utype);
            rt.bus_write8(u +% 1, st1);
            rt.bus_write8(u +% 2, x);
            rt.bus_write8(u +% 3, y);
            rt.bus_write8(u +% 4, hp);
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            const cell = @as(u32, row) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_occupancy_layer_off, cell), @truncate(idx));
        }
    }.p;

    // 1. Meteor Strike evaluators (0x0806339C, 0x0806354C, 0x080636B4)
    // Army 1 allied w/ Army 1, hostile to Army 2:
    //   entity[1].ally_mask = 0b0001 (0=friendly vs team_bit 0b0010, non-zero=hostile vs Army 2 team_bit 0b0001? wait:
    //   check unit.areArmiesHostileNative: (mask_a & bit_b) == 0 -> hostile when 0! Wait: let's match 0x0806339C:
    //   In game: ally_mask has your team bits, team_bit has ENEMY bits! Wait: unit.zig says:
    //   mask_a = ally_mask (+0x27), bit_b = team_bit (+0x28), areArmiesHostile = (mask_a & bit_b) == 0!
    //   AND 0x0806339C iterates bit `slot` in entity[army_id].team_bit (+0x28) as enemy army indices!
    //   So for Army 1 hostile to Army 2 (slot 1 -> bit 1 = 0b0010):
    //   Army 1: ally_mask = 0b0001 (hostile to Army 2's team_bit=0b0010? Wait: 0b0001 & 0b0010 == 0 -> hostile=TRUE,
    //           while 0b0001 & 0b0001 == 1 -> friendly=FALSE!).Wait: entity[1].team_bit MUST have bit 1 set so loop visits slot 1 (Army 2 units 64..127),
    //   so set entity[1].ally_mask = 0b0010 (friendly bits if needed) -> for t_army=1 set entity[1].team_bit = 0b0010, for t_army=2 set entity[2].team_bit = 0b0001 ->
    //   then (entity[1].ally_mask & entity[1].team_bit) = 2 != 0 -> NOT hostile; (entity[1].ally_mask & entity[2].team_bit) = 0 -> HOSTILE!)
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "ally_mask"), 0b0010);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_bit"), 0b0010);
    rt.bus_write8(entity_tbl +% 2 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "ally_mask"), 0b0001);
    rt.bus_write8(entity_tbl +% 2 *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_bit"), 0b0001);

    // No units yet -> all 3 return 0
    clearOccupancy(ws);
    try std.testing.expectEqual(runInterp(0x0806339C, .{ 1, 0, 0, 0 }), ai.findBestMeteorTargetByValueNative(1));
    try std.testing.expectEqual(runInterp(0x0806354C, .{ 1, 0, 0, 0 }), ai.findBestMeteorTargetByHpNative(1));
    try std.testing.expectEqual(runInterp(0x080636B4, .{ 1, 0, 0, 0 }), ai.findBestMeteorTargetByWeightedValueNative(1));

    // Cluster A (enemy slot 1, idx 64..127): 2x Infantry(1) hp=100 + 1x Rockets(11, indirect 2x!) hp=80 near (1,1)
    placeUnit(ws, unit_list, 64, 1, 0, 1, 1, 100);
    placeUnit(ws, unit_list, 65, 1, 0, 2, 1, 100);
    placeUnit(ws, unit_list, 66, 11, 0, 1, 2, 80);
    // Cluster B (enemy slot 1): Md.Tank(5) hp=90 + low-hp Inf(1) hp=10 (skipped <= 10) + friendly Tank(6) hp=50 at (6,6)
    placeUnit(ws, unit_list, 67, 5, 0, 5, 5, 90);
    placeUnit(ws, unit_list, 68, 1, 0, 6, 5, 10);
    placeUnit(ws, unit_list, 2, 6, 0, 6, 6, 50);

    try std.testing.expectEqual(runInterp(0x0806339C, .{ 1, 0, 0, 0 }), ai.findBestMeteorTargetByValueNative(1));
    try std.testing.expectEqual(runInterp(0x0806354C, .{ 1, 0, 0, 0 }), ai.findBestMeteorTargetByHpNative(1));
    try std.testing.expectEqual(runInterp(0x080636B4, .{ 1, 0, 0, 0 }), ai.findBestMeteorTargetByWeightedValueNative(1));

    // 2. Action-phase queue sorter (0x080641CC)
    // Seed unit types 1..15 with distinct move ranges
    clearOccupancy(ws);
    placeUnit(ws, unit_list, 1, 1, 0, 0, 0, 100);  // Inf (move 3)
    placeUnit(ws, unit_list, 2, 6, 0, 1, 0, 100);  // Tank (move 6)
    placeUnit(ws, unit_list, 3, 4, 0, 2, 0, 100);  // Recon (move 8)
    placeUnit(ws, unit_list, 4, 16, 0, 3, 0, 100); // Fighter (move 9)
    placeUnit(ws, unit_list, 5, 23, 0, 4, 0, 100); // Lander (move 6)

    for ([_]struct { q: []const u8, asc: u32 }{
        .{ .q = &.{}, .asc = 0 },
        .{ .q = &.{1}, .asc = 1 },
        .{ .q = &.{ 1, 2, 3, 4, 5 }, .asc = 0 },
        .{ .q = &.{ 4, 3, 5, 1, 2 }, .asc = 1 },
    }) |tc| {
        const seedQ = struct {
            fn f(items: []const u8) void {
                for (0..16) |k| {
                    rt.bus_write8(types.addr.ai_unit_queue_buf +% @as(u32, @intCast(k)), 0);
                    rt.bus_write8(types.addr.ai_tie_buf_5110 +% @as(u32, @intCast(k)), 0xAA);
                }
                for (items, 0..) |it, k| {
                    rt.bus_write8(types.addr.ai_unit_queue_buf +% @as(u32, @intCast(k)), it);
                }
            }
        }.f;

        seedQ(tc.q);
        ai.sortAiUnitActionQueueByMoveRangeNative(tc.asc);
        var nat_q: [16]u8 = undefined;
        var nat_t: [16]u8 = undefined;
        readBytes(types.addr.ai_unit_queue_buf, &nat_q);
        readBytes(types.addr.ai_tie_buf_5110, &nat_t);

        seedQ(tc.q);
        _ = runInterp(0x080641CC, .{ tc.asc, 0, 0, 0 });
        var int_q: [16]u8 = undefined;
        var int_t: [16]u8 = undefined;
        readBytes(types.addr.ai_unit_queue_buf, &int_q);
        readBytes(types.addr.ai_tie_buf_5110, &int_t);

        try std.testing.expectEqualSlices(u8, &int_q, &nat_q);
        try std.testing.expectEqualSlices(u8, &int_t, &nat_t);
    }

    // 3. All 12 action-phase queue builders (0x080638A4..0x0806411C)
    // Clear unit slots 0..63 then populate active army (base_idx = 0, slot 0 ignored, 1..63 scanned)
    for (0..64) |idx| {
        rt.bus_write8(unit_list +% @as(u32, @intCast(idx)) *% @as(u32, types.unit_record_stride), 0);
    }
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    placeUnit(ws, unit_list, 0, 1, 0, 0, 0, 100);  // slot 0 -> intentionally skipped
    placeUnit(ws, unit_list, 1, 1, 0, 0, 0, 100);  // Infantry (class 1)
    placeUnit(ws, unit_list, 2, 2, 1, 0, 0, 100);  // Mech (class 1), acted (&1) -> skipped
    placeUnit(ws, unit_list, 3, 2, 0, 0, 0, 100);  // Mech (class 1)
    placeUnit(ws, unit_list, 4, 6, 0, 0, 0, 100);  // Tank (class 2)
    placeUnit(ws, unit_list, 5, 4, 0, 0, 0, 100);  // Recon (class 2)
    placeUnit(ws, unit_list, 6, 8, 0, 0, 0, 100);  // Artillery (class 3)
    placeUnit(ws, unit_list, 7, 20, 0, 0, 0, 100); // T-Copter (class 4)
    placeUnit(ws, unit_list, 8, 16, 0, 0, 0, 100); // Fighter (0x10)
    placeUnit(ws, unit_list, 9, 17, 0, 0, 0, 100); // Bomber (0x11)
    placeUnit(ws, unit_list, 10, 22, 0, 0, 0, 100); // Cruiser (class 5)
    placeUnit(ws, unit_list, 11, 23, 0, 0, 0, 100); // Lander (class 6)
    placeUnit(ws, unit_list, 12, 7, 0, 0, 0, 100); // APC (type 7)
    placeUnit(ws, unit_list, 13, 19, 0, 0, 0, 100); // B-Copter (not fighter/bomber)

    const builders = [_]struct { addr: u32, func: *const fn () void }{
        .{ .addr = 0x080638A4, .func = &ai.queueAiPhaseInfantryCaptureNative },
        .{ .addr = 0x08063964, .func = &ai.queueAiPhaseArtilleryHoldNative },
        .{ .addr = 0x08063A1C, .func = &ai.queueAiPhaseTransportLoadNative },
        .{ .addr = 0x08063ADC, .func = &ai.queueAiPhaseAirFightersBombersNative },
        .{ .addr = 0x08063B8C, .func = &ai.queueAiPhaseNavalCombatNative },
        .{ .addr = 0x08063CAC, .func = &ai.queueAiPhaseDirectCombatANative },
        .{ .addr = 0x08063D6C, .func = &ai.queueAiPhaseInfantryAdvanceNative },
        .{ .addr = 0x08063E24, .func = &ai.queueAiPhaseDirectCombatBNative },
        .{ .addr = 0x08063EE4, .func = &ai.queueAiPhaseDirectCombatCNative },
        .{ .addr = 0x08063FA4, .func = &ai.queueAiPhaseTransportUnloadNative },
        .{ .addr = 0x08064064, .func = &ai.queueAiPhaseLandersNative },
        .{ .addr = 0x0806411C, .func = &ai.queueAiPhaseApcSupplyNative },
    };

    for (builders) |b| {
        for ([_]u32{ 0, 1 }) |sort_ord| {
            rt.bus_write32(types.addr.ai_queue_sort_order, sort_ord);
            for (0..32) |k| rt.bus_write8(types.addr.ai_unit_queue_buf +% @as(u32, @intCast(k)), 0xCC);
            rt.bus_write32(types.addr.ai_phase_handler_ptr, 0);
            rt.bus_write16(types.addr.ai_state_51b0, 0);
            b.func();
            var nat_qb: [32]u8 = undefined;
            readBytes(types.addr.ai_unit_queue_buf, &nat_qb);
            const nat_cur = rt.bus_read32(types.addr.ai_unit_queue_cursor);
            const nat_hdl = rt.bus_read32(types.addr.ai_phase_handler_ptr);
            const nat_st = rt.bus_read16(types.addr.ai_state_51b0);

            for (0..32) |k| rt.bus_write8(types.addr.ai_unit_queue_buf +% @as(u32, @intCast(k)), 0xCC);
            rt.bus_write32(types.addr.ai_phase_handler_ptr, 0);
            rt.bus_write16(types.addr.ai_state_51b0, 0);
            _ = runInterp(b.addr, .{ 0, 0, 0, 0 });
            var int_qb: [32]u8 = undefined;
            readBytes(types.addr.ai_unit_queue_buf, &int_qb);
            const int_cur = rt.bus_read32(types.addr.ai_unit_queue_cursor);
            const int_hdl = rt.bus_read32(types.addr.ai_phase_handler_ptr);
            const int_st = rt.bus_read16(types.addr.ai_state_51b0);

            try std.testing.expectEqualSlices(u8, &int_qb, &nat_qb);
            try std.testing.expectEqual(int_cur, nat_cur);
            try std.testing.expectEqual(int_hdl, nat_hdl);
            try std.testing.expectEqual(int_st, nat_st);
        }
    }
}

test "oracle 9H.6: AI target filters, CO power gates, and transport loader match interpreter" {
    resetWram();

    const ws = seedMapDimensions(8, 8);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const reach_buf = ws +% 0x5600;
    for (0..8) |y| {
        rt.bus_write32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2), reach_buf +% @as(u32, @intCast(y)) * 8);
    }

    const writeUFull = struct {
        fn w(base: u32, idx: u32, utype: u8, st1: u8, x: u8, y: u8, hp: u8, fuel: u8, c7: u8, c8: u8, c9: u8) u32 {
            const u = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(u +% 0, utype);
            rt.bus_write8(u +% 1, st1);
            rt.bus_write8(u +% 2, x);
            rt.bus_write8(u +% 3, y);
            rt.bus_write8(u +% 4, hp);
            rt.bus_write8(u +% 6, fuel);
            rt.bus_write8(u +% 7, c7);
            rt.bus_write8(u +% 8, c8);
            rt.bus_write8(u +% 9, c9);
            return u;
        }
    }.w;

    const clearMap = struct {
        fn c(map_ws: u32, rbuf: u32) void {
            for (0..64) |k| rt.bus_write8(rbuf +% @as(u32, @intCast(k)), 0);
            for (0..8) |y| {
                const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, @intCast(y)));
                for (0..8) |x| {
                    const cell = @as(u32, row) +% @as(u32, @intCast(x));
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), 0x01); // Plains
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_occupancy_layer_off, cell), 0);
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_visibility_layer_off, cell), 0);
                }
            }
        }
    }.c;

    // 1. collectReachableHighDamageTargets (0x08060A90)
    clearMap(ws, reach_buf);
    for (0..128) |idx| rt.bus_write8(unit_list +% @as(u32, @intCast(idx)) *% @as(u32, types.unit_record_stride), 0);

    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write8(types.addr.selected_unit_idx, 1); // army = (1>>6)+1 = 1
    rt.bus_write32(types.addr.ai_build_cursor_5004, 1);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
    const e1 = seedEntity(1, 1, 1, 0); // CO 1 (Max), active_flag=1
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0010); // enemy slot 1 (64..127)
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "ally_mask"), 0b0010);
    rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "gold"), 10000);
    const e2 = seedEntity(2, 0, 0, 0);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0001);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "ally_mask"), 0b0001);

    // Active attacker: Tank(6) at (0,0), fuel bit7 = 1
    const active_tank = writeUFull(unit_list, 1, 6, 0, 0, 0, 100, 0x80, 0, 0, 0);
    rt.bus_write32(types.addr.active_unit_ptr, active_tank);
    // Enemy targets:
    // idx 64: Infantry(1) at (1,1), reach=2 -> high damage, visible
    _ = writeUFull(unit_list, 64, 1, 0, 1, 1, 100, 50, 0, 0, 0);
    rt.bus_write8(reach_buf +% 1 * 8 + 1, 2);
    // idx 65: Infantry(1) at (2,1), reach=0 -> excluded (must be strictly > 0)
    _ = writeUFull(unit_list, 65, 1, 0, 2, 1, 100, 50, 0, 0, 0);
    rt.bus_write8(reach_buf +% 1 * 8 + 2, 0);
    // idx 66: Infantry(1) at (3,1), reach=-1 -> excluded
    _ = writeUFull(unit_list, 66, 1, 0, 3, 1, 100, 50, 0, 0, 0);
    rt.bus_write8(reach_buf +% 1 * 8 + 3, 0xFF);
    // idx 67: Submarine(0x18) at (4,1), submerged unspotted -> excluded
    _ = writeUFull(unit_list, 67, 0x18, types.UnitRecord.status_submerged_mask, 4, 1, 100, 50, 0, 0, 0);
    rt.bus_write8(reach_buf +% 1 * 8 + 4, 3);
    // idx 68: Recon(4) at (5,1), reach=4 -> high damage, included when fog off; fog-hidden when fog on
    _ = writeUFull(unit_list, 68, 4, 0, 5, 1, 100, 50, 0, 0, 0);
    rt.bus_write8(reach_buf +% 1 * 8 + 5, 4);
    // idx 69: Neo/MdTank(5) at (6,1), reach=5 -> lower damage
    _ = writeUFull(unit_list, 69, 5, 0, 6, 1, 100, 50, 0, 0, 0);
    rt.bus_write8(reach_buf +% 1 * 8 + 6, 5);

    const out_buf: u32 = 0x0203_9000;
    for ([_]u8{ 0, 1 }) |fog_on| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, fog_on);
        if (fog_on == 1) {
            // Reveal only (1,1) in fog vision layer for army 1 (`bit (army_id - 1)` = 1)
            const row1 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 1));
            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_visibility_layer_off, @as(u32, row1) +% 1), 1);
        }
        for (0..32) |k| rt.bus_write8(out_buf +% @as(u32, @intCast(k)), 0xDD);
        ai.collectReachableHighDamageTargetsNative(out_buf);
        var nat_res: [32]u8 = undefined;
        readBytes(out_buf, &nat_res);

        for (0..32) |k| rt.bus_write8(out_buf +% @as(u32, @intCast(k)), 0xDD);
        _ = runInterp(0x08060A90, .{ out_buf, 0, 0, 0 });
        var int_res: [32]u8 = undefined;
        readBytes(out_buf, &int_res);

        try std.testing.expectEqualSlices(u8, &int_res, &nat_res);
    }
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, 0);

    // 2. clearAiUnitAssignedFlags (0x08061DA0)
    for (0..64) |k| rt.bus_write8(types.addr.ai_unit_assigned_flags +% @as(u32, @intCast(k)), @truncate(0xA0 +% k));
    ai.clearAiUnitAssignedFlagsNative();
    var nat_flags: [64]u8 = undefined;
    readBytes(types.addr.ai_unit_assigned_flags, &nat_flags);
    for (0..64) |k| rt.bus_write8(types.addr.ai_unit_assigned_flags +% @as(u32, @intCast(k)), @truncate(0xA0 +% k));
    _ = runInterp(0x08061DA0, .{ 0, 0, 0, 0 });
    var int_flags: [64]u8 = undefined;
    readBytes(types.addr.ai_unit_assigned_flags, &int_flags);
    try std.testing.expectEqualSlices(u8, &int_flags, &nat_flags);

    // 3. pickTileIfUnalliedTerrain8InRoute (0x08062ECC)
    const active_inf = writeUFull(unit_list, 1, 1, 0, 0, 0, 100, 99, 0, 0, 0); // Infantry -> cat 0
    rt.bus_write32(types.addr.active_unit_ptr, active_inf);
    const route_base = types.addr.ai_strategic_route_table +% 1 *% 0xC00 +% 0 *% 0x3E0 +% 0x60;
    const out_tile: u32 = 0x0203_9100;
    // Empty route (`0xFF`)
    rt.bus_write8(route_base, 0xFF);
    rt.bus_write32(out_tile, 0xCAFE_BABE);
    ai.pickTileIfUnalliedTerrain8InRouteNative(7, 5, out_tile);
    const nat_empty_tile = rt.bus_read32(out_tile);
    rt.bus_write32(out_tile, 0xCAFE_BABE);
    _ = runInterp(0x08062ECC, .{ 7, 5, out_tile, 0 });
    try std.testing.expectEqual(rt.bus_read32(out_tile), nat_empty_tile);
    // Unallied terrain-8 tile in route at (3, 4)
    const row4 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 4));
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row4) +% 3), 0x08);
    rt.bus_write8(route_base +% 0, 3);
    rt.bus_write8(route_base +% 1, 4);
    rt.bus_write8(route_base +% 8, 0xFF);
    rt.bus_write32(out_tile, 0xCAFE_BABE);
    ai.pickTileIfUnalliedTerrain8InRouteNative(7, 5, out_tile);
    const nat_found_tile = rt.bus_read32(out_tile);
    rt.bus_write32(out_tile, 0xCAFE_BABE);
    _ = runInterp(0x08062ECC, .{ 7, 5, out_tile, 0 });
    try std.testing.expectEqual(rt.bus_read32(out_tile), nat_found_tile);

    // 4. consumeAiCoPowerDelayFlag (0x080632AC)
    for ([_]u32{ 0, 15, 16, 42 }) |cnt| {
        rt.bus_write32(types.addr.ai_co_power_counter, cnt);
        const nr = ai.consumeAiCoPowerDelayFlagNative();
        const nc = rt.bus_read32(types.addr.ai_co_power_counter);
        rt.bus_write32(types.addr.ai_co_power_counter, cnt);
        const ir: u8 = @truncate(runInterp(0x080632AC, .{ 0, 0, 0, 0 }));
        const ic = rt.bus_read32(types.addr.ai_co_power_counter);
        try std.testing.expectEqual(ir, nr);
        try std.testing.expectEqual(ic, nc);
    }

    // 5. shouldAiUseHealCoPower (0x080632C4)
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    for (0..64) |idx| rt.bus_write8(unit_list +% @as(u32, @intCast(idx)) *% @as(u32, types.unit_record_stride), 0);
    _ = writeUFull(unit_list, 0, 1, 0, 0, 0, 50, 99, 0, 0, 0); // slot 0 low HP -> skipped!
    _ = writeUFull(unit_list, 1, 1, 0, 1, 0, 100, 99, 0, 0, 0); // slot 1 full HP (100)
    rt.bus_write32(types.addr.ai_co_power_counter, 2);
    try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x080632C4, .{ 0, 0, 0, 0 }))), ai.shouldAiUseHealCoPowerNative());
    rt.bus_write32(types.addr.ai_co_power_counter, 1);
    try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x080632C4, .{ 0, 0, 0, 0 }))), ai.shouldAiUseHealCoPowerNative());
    _ = writeUFull(unit_list, 2, 6, 0, 2, 0, 0x5A, 99, 0, 0, 0); // HP=90 (0x5A) -> triggers heal
    try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x080632C4, .{ 0, 0, 0, 0 }))), ai.shouldAiUseHealCoPowerNative());

    // 6. shouldAiUseWeatherCoPower (0x08063324)
    for ([_]u32{ 1, 2 }) |cnt| {
        rt.bus_write32(types.addr.ai_co_power_counter, cnt);
        for ([_]u8{ 0, 1 }) |w| {
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, w);
            for ([_]u8{ 0, 1, 2, 3, 4 }) |wm| {
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_mode_off, wm);
                try std.testing.expectEqual(
                    @as(u8, @truncate(runInterp(0x08063324, .{ 0, 0, 0, 0 }))),
                    ai.shouldAiUseWeatherCoPowerNative(),
                );
            }
        }
    }

    // 7. selectRandomMeteorTargetUnit (0x08063358) across mod 0, 1, 2
    _ = writeUFull(unit_list, 64, 1, 0, 1, 1, 100, 99, 0, 0, 0);
    _ = writeUFull(unit_list, 65, 11, 0, 1, 2, 80, 99, 0, 0, 0);
    _ = writeUFull(unit_list, 66, 5, 0, 5, 5, 90, 99, 0, 0, 0);
    var seen_mod = [_]bool{ false, false, false };
    var probe: u32 = 1;
    while (!(seen_mod[0] and seen_mod[1] and seen_mod[2])) : (probe +%= 17) {
        rt.bus_write32(types.addr.rng_seed, probe);
        const mod3 = math.nextRngNative() % 3;
        if (seen_mod[mod3]) continue;
        seen_mod[mod3] = true;

        rt.bus_write32(types.addr.rng_seed, probe);
        const nat_u = ai.selectRandomMeteorTargetUnitNative(1);
        const nat_rng = rt.bus_read32(types.addr.rng_seed);

        rt.bus_write32(types.addr.rng_seed, probe);
        const int_u: u8 = @truncate(runInterp(0x08063358, .{ 1, 0, 0, 0 }));
        const int_rng = rt.bus_read32(types.addr.rng_seed);

        try std.testing.expectEqual(int_u, nat_u);
        try std.testing.expectEqual(int_rng, nat_rng);
    }

    // 8. findReachableTransportToLoadActiveUnit (0x08066664, r1 = out_tile_ptr!)
    clearMap(ws, reach_buf);
    for (0..64) |idx| rt.bus_write8(unit_list +% @as(u32, @intCast(idx)) *% @as(u32, types.unit_record_stride), 0);
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    const inf_loader = writeUFull(unit_list, 0, 1, 0, 0, 0, 100, 99, 0, 0, 0x18); // role bits = 0x18 (Lander eligible)
    rt.bus_write32(types.addr.active_unit_ptr, inf_loader);
    rt.bus_write8(reach_buf +% 0 * 8 + 1, 2); // (1,0) reachable
    rt.bus_write8(reach_buf +% 0 * 8 + 2, 3); // (2,0) reachable
    rt.bus_write8(reach_buf +% 0 * 8 + 3, 4); // (3,0) reachable

    const seedTransports = struct {
        fn s(base: u32, mode: u8) void {
            // slot 1: APC(7) at (1,0): mode 0 = empty/unused; mode 1 = already c9=0x40
            const apc_c9: u8 = if (mode == 0) 0x00 else 0x40;
            const apc_c7: u8 = if (mode == 2) 5 else 0;
            _ = writeUFull(base, 1, 7, 0, 1, 0, 100, 99, apc_c7, 0, apc_c9);
            // slot 2: Lander(0x17) at (2,0) (plains or shoal)
            _ = writeUFull(base, 2, 0x17, 0, 2, 0, 100, 99, 0, if (mode == 2) @as(u8, 6) else 0, 0x05);
            // slot 3: T-Copter(0x14) at (3,0)
            _ = writeUFull(base, 3, 0x14, 0, 3, 0, 100, 99, 0, 0, 0x02);
        }
    }.s;

    // Make (2,0) Shoal (0x10) so Lander is terrain-valid there
    const row0 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 0));
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row0) +% 2), 0x10);

    for ([_]u8{ 0, 1, 2 }) |mode| {
        seedTransports(unit_list, mode);
        rt.bus_write32(out_tile, 0xDEAD_BEEF);
        ai.findReachableTransportToLoadActiveUnitNative(out_tile);
        const nat_t = rt.bus_read32(out_tile);
        const nat_c9_1 = rt.bus_read8(unit_list +% 1 * 12 + 9);
        const nat_c9_2 = rt.bus_read8(unit_list +% 2 * 12 + 9);
        const nat_c9_3 = rt.bus_read8(unit_list +% 3 * 12 + 9);

        seedTransports(unit_list, mode);
        rt.bus_write32(out_tile, 0xDEAD_BEEF);
        _ = runInterp(0x08066664, .{ 0, out_tile, 0, 0 });
        try std.testing.expectEqual(rt.bus_read32(out_tile), nat_t);
        try std.testing.expectEqual(rt.bus_read8(unit_list +% 1 * 12 + 9), nat_c9_1);
        try std.testing.expectEqual(rt.bus_read8(unit_list +% 2 * 12 + 9), nat_c9_2);
        try std.testing.expectEqual(rt.bus_read8(unit_list +% 3 * 12 + 9), nat_c9_3);
    }

    // 9. finishAiUnitActionSubstate (0x08066D4C)
    rt.bus_write16(types.addr.ai_state_51b0, 9);
    rt.bus_write16(types.addr.ai_action_substate_5010, 7);
    ai.finishAiUnitActionSubstateNative();
    const nat_51b0 = rt.bus_read16(types.addr.ai_state_51b0);
    const nat_5010 = rt.bus_read16(types.addr.ai_action_substate_5010);

    rt.bus_write16(types.addr.ai_state_51b0, 9);
    rt.bus_write16(types.addr.ai_action_substate_5010, 7);
    _ = runInterp(0x08066D4C, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read16(types.addr.ai_state_51b0), nat_51b0);
    try std.testing.expectEqual(rt.bus_read16(types.addr.ai_action_substate_5010), nat_5010);
}

test "oracle 9H.7: BFS flood-fill, unit reachability & BFS-powered AI planners match interpreter" {
    resetWram();

    const ws = seedMapDimensions(8, 8);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
    rt.bus_write16(types.addr.active_army_slot_4870, 1);
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write8(types.addr.selected_unit_idx, 1);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);

    const e1 = seedEntity(1, 3, 1, 0); // Sonja / Max / CO 3 with active_flag=1
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0010);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "ally_mask"), 0b0010);
    const e2 = seedEntity(2, 0, 0, 0);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0001);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "ally_mask"), 0b0001);

    const setTerrain = struct {
        fn s(map_ws: u32, x: u32, y: u32, tid: u8) void {
            const cell = @as(u32, rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y))) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), tid);
        }
    }.s;

    const clearMapLayers = struct {
        fn c(map_ws: u32, default_tid: u8) void {
            for (0..8) |yy| {
                const y: u32 = @intCast(yy);
                const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
                for (0..8) |xx| {
                    const cell = @as(u32, row) +% @as(u32, @intCast(xx));
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), default_tid);
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, cell), 0);
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_occupancy_layer_off, cell), 0);
                }
            }
        }
    }.c;

    const placeU = struct {
        fn p(map_ws: u32, base: u32, idx: u32, utype: u8, st1: u8, x: u8, y: u8, hp: u8, fuel: u8) u32 {
            const u = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(u +% 0, utype);
            rt.bus_write8(u +% 1, st1);
            rt.bus_write8(u +% 2, x);
            rt.bus_write8(u +% 3, y);
            rt.bus_write8(u +% 4, hp);
            rt.bus_write8(u +% 6, fuel);
            const cell = @as(u32, rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y))) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, cell), @truncate(idx));
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_occupancy_layer_off, cell), @truncate(idx));
            return u;
        }
    }.p;

    const readReachGrid = struct {
        fn r(map_ws: u32, layer_off: u32, out: *[64]u8) void {
            for (0..8) |yy| {
                const y: u32 = @intCast(yy);
                const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
                for (0..8) |xx| {
                    const x: u32 = @intCast(xx);
                    out[yy * 8 + xx] = rt.bus_read8(types.MapWorkspace.tileAddrU8(map_ws, layer_off, @as(u32, row) +% x));
                }
            }
        }
    }.r;

    // 1. computeReachableTiles (0x0801CD00): mixed terrain, snow/clear weather, check_units 0 vs 1
    clearMapLayers(ws, 0x01); // Plains
    setTerrain(ws, 2, 1, 0x04); // Forest
    setTerrain(ws, 3, 1, 0x03); // Mountain
    setTerrain(ws, 2, 2, 0x05); // River
    setTerrain(ws, 1, 3, 0x0F); // Sea (impassable to land units)
    setTerrain(ws, 4, 2, 0x0D); // Shoal
    setTerrain(ws, 5, 2, 0x0B); // Port
    // Friendly unit at (1,2), enemy unit at (2,0)
    for (0..128) |idx| rt.bus_write8(unit_list +% @as(u32, @intCast(idx)) *% @as(u32, types.unit_record_stride), 0);
    _ = placeU(ws, unit_list, 2, 1, 0, 1, 2, 100, 99);
    _ = placeU(ws, unit_list, 64, 6, 0, 2, 0, 100, 99);

    for ([_]u8{ 0, 2 }) |weather| { // Clear (0) vs Snow (2)
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, weather);
        for ([_]u8{ 1, 6 }) |utype| { // Infantry (1) vs Tank (6)
            for ([_]u16{ 0, 1 }) |check_units| {
                pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
                pathfinding.computeReachableTilesNative(1, 1, utype, 5, check_units);
                var nat_grid: [64]u8 = undefined;
                readReachGrid(ws, types.MapWorkspace.ai_reach_layer_off, &nat_grid);

                pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
                ai.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_reach_layer_off, 0xAA);
                _ = runInterpStack(0x0801CD00, .{ 1, 1, utype, 5 }, &.{check_units});
                var int_grid: [64]u8 = undefined;
                readReachGrid(ws, types.MapWorkspace.ai_reach_layer_off, &int_grid);

                try std.testing.expectEqualSlices(u8, &int_grid, &nat_grid);
            }
        }
    }
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, 0);

    // 2. computeUnitReachableTiles (0x0801D968) & computeUnitUnlimitedReachableTiles (0x0801DAB8)
    _ = seedEntity(1, 1, 1, 0); // Max (co_id=1) power 1 (+move on direct!)
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0010);
    // Low-fuel Tank (fuel=2 < move) vs full-fuel Tank (fuel=50, CO move bonus applies)
    const u_low_fuel = placeU(ws, unit_list, 1, 6, 0, 1, 1, 100, 2);
    const u_full_fuel = placeU(ws, unit_list, 3, 6, 0, 4, 4, 100, 50);

    for ([_]u32{ u_low_fuel, u_full_fuel }) |uptr| {
        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        pathfinding.computeUnitReachableTilesNative(uptr);
        var nat_u: [64]u8 = undefined;
        readReachGrid(ws, types.MapWorkspace.ai_reach_layer_off, &nat_u);

        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        ai.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_reach_layer_off, 0xAA);
        _ = runInterp(0x0801D968, .{ uptr, 0, 0, 0 });
        var int_u: [64]u8 = undefined;
        readReachGrid(ws, types.MapWorkspace.ai_reach_layer_off, &int_u);
        try std.testing.expectEqualSlices(u8, &int_u, &nat_u);

        // Unlimited reach (0x0801DAB8)
        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        pathfinding.computeUnitUnlimitedReachableTilesNative(uptr);
        readReachGrid(ws, types.MapWorkspace.ai_reach_layer_off, &nat_u);

        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        ai.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_reach_layer_off, 0xAA);
        _ = runInterp(0x0801DAB8, .{ uptr, 0, 0, 0 });
        readReachGrid(ws, types.MapWorkspace.ai_reach_layer_off, &int_u);
        try std.testing.expectEqualSlices(u8, &int_u, &nat_u);
    }

    // 3. findClosestReachableTileToTarget (0x0805EE9C)
    clearMapLayers(ws, 0x01);
    for (0..128) |idx| rt.bus_write8(unit_list +% @as(u32, @intCast(idx)) *% @as(u32, types.unit_record_stride), 0);
    const tank_active = placeU(ws, unit_list, 1, 6, 0, 1, 1, 100, 99);
    rt.bus_write32(types.addr.active_unit_ptr, tank_active);
    // Occupy (3,3) so tie/neighbor selection picks another unoccupied closest tile
    _ = placeU(ws, unit_list, 2, 1, 0, 3, 3, 100, 99);
    const tx_ptr: u32 = 0x0203_9200;
    const ty_ptr: u32 = 0x0203_9204;

    rt.bus_write16(tx_ptr, 6);
    rt.bus_write16(ty_ptr, 6);
    ai.findClosestReachableTileToTargetNative(tx_ptr, ty_ptr);
    const nat_tx = rt.bus_read16(tx_ptr);
    const nat_ty = rt.bus_read16(ty_ptr);
    var nat_r: [64]u8 = undefined;
    var nat_d: [64]u8 = undefined;
    readReachGrid(ws, types.MapWorkspace.ai_reach_layer_off, &nat_r);
    readReachGrid(ws, types.MapWorkspace.ai_target_dist_layer_off, &nat_d);

    rt.bus_write16(tx_ptr, 6);
    rt.bus_write16(ty_ptr, 6);
    ai.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_reach_layer_off, 0xAA);
    ai.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_target_dist_layer_off, 0xAA);
    _ = runInterp(0x0805EE9C, .{ tx_ptr, ty_ptr, 0, 0 });
    var int_r: [64]u8 = undefined;
    var int_d: [64]u8 = undefined;
    readReachGrid(ws, types.MapWorkspace.ai_reach_layer_off, &int_r);
    readReachGrid(ws, types.MapWorkspace.ai_target_dist_layer_off, &int_d);
    try std.testing.expectEqual(rt.bus_read16(tx_ptr), nat_tx);
    try std.testing.expectEqual(rt.bus_read16(ty_ptr), nat_ty);
    try std.testing.expectEqualSlices(u8, &int_r, &nat_r);
    try std.testing.expectEqualSlices(u8, &int_d, &nat_d);

    // 4. buildLanderDropoffDistanceLayer (0x08061880)
    clearMapLayers(ws, 0x07); // Real Sea (`0x07`, move cost 1 for Lander)
    setTerrain(ws, 2, 1, 0x0D); // Shoal
    setTerrain(ws, 5, 4, 0x0B); // Port
    setTerrain(ws, 0, 0, 0x01); // Plains (impassable to Lander)
    for (0..128) |idx| rt.bus_write8(unit_list +% @as(u32, @intCast(idx)) *% @as(u32, types.unit_record_stride), 0);
    _ = placeU(ws, unit_list, 64, 0x16, 0, 4, 4, 100, 99); // Enemy ship blocking (4,4)
    const node_list: u32 = 0x0203_9300;
    rt.bus_write8(node_list +% 0, 1);
    rt.bus_write8(node_list +% 1, 1);
    rt.bus_write16(node_list +% 2, 0);
    rt.bus_write8(node_list +% 4, 6);
    rt.bus_write8(node_list +% 5, 6);
    rt.bus_write16(node_list +% 6, 0);
    rt.bus_write16(node_list +% 10, 0xFFFF); // -1 terminator

    ai.buildLanderDropoffDistanceLayerNative(node_list);
    var nat_drop: [64]u8 = undefined;
    readReachGrid(ws, types.MapWorkspace.ai_dropoff_layer_off, &nat_drop);

    ai.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_reach_layer_off, 0xAA);
    ai.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_dropoff_layer_off, 0xAA);
    _ = runInterp(0x08061880, .{ node_list, 0, 0, 0 });
    var int_drop: [64]u8 = undefined;
    readReachGrid(ws, types.MapWorkspace.ai_dropoff_layer_off, &int_drop);
    try std.testing.expectEqualSlices(u8, &int_drop, &nat_drop);

    // 5. pickTileIfFewerAlliedRole2ThanInfantry (0x08062EF8),
    //    pickTileIfRole2BelowCaptureScorePlus5 (0x08062F3C),
    //    pickTileIfInfantryBelowCaptureScorePlus2 (0x08062FD8)
    // Wait: save/restore ai_profile_ptr in RAM? It's a ROM constant at types.addr.ai_profile_ptr (`0x083B7CE4`),
    // pointing to `[0x083B7CF0..]` whose `+0x0F` byte is already populated in ROM!
    clearMapLayers(ws, 0x01); // Plains
    setTerrain(ws, 2, 3, 0x08); // Unallied City (capturable!)
    for (0..128) |idx| rt.bus_write8(unit_list +% @as(u32, @intCast(idx)) *% @as(u32, types.unit_record_stride), 0);
    _ = placeU(ws, unit_list, 1, 1, 0, 2, 2, 100, 99); // Allied Infantry(1)
    _ = placeU(ws, unit_list, 2, 1, 0, 3, 2, 100, 99); // Allied Infantry(1)
    _ = placeU(ws, unit_list, 3, 6, 0, 2, 1, 100, 99); // Allied Tank(6, role 2)
    rt.bus_write32(types.addr.ai_prod_denom_5104, 1);

    const out_pt: u32 = 0x0203_9400;
    const pickers = [_]struct {
        addr: u32,
        func: *const fn (u32, u32, u32) void,
    }{
        .{ .addr = 0x08062EF8, .func = &ai.pickTileIfFewerAlliedRole2ThanInfantryNative },
        .{ .addr = 0x08062F3C, .func = &ai.pickTileIfRole2BelowCaptureScorePlus5Native },
        .{ .addr = 0x08062FD8, .func = &ai.pickTileIfInfantryBelowCaptureScorePlus2Native },
    };

    for (pickers) |pk| {
        // Test both true case (2, 2) and far/unmet case (after adding extra role-2 tanks / inf)
        rt.bus_write32(out_pt, 0xDEAD_BEEF);
        pk.func(2, 2, out_pt);
        const nat_p = rt.bus_read32(out_pt);

        rt.bus_write32(out_pt, 0xDEAD_BEEF);
        _ = runInterp(pk.addr, .{ 2, 2, out_pt, 0 });
        try std.testing.expectEqual(rt.bus_read32(out_pt), nat_p);
    }

    // Add 8 role-2 Tanks nearby so role-2 >= inf AND role-2 >= captureScore+5 -> test false branches!
    for (4..12) |k| {
        _ = placeU(ws, unit_list, @intCast(k), 6, 0, @truncate(k - 4), 4, 100, 99);
    }
    for (pickers) |pk| {
        rt.bus_write32(out_pt, 0xDEAD_BEEF);
        pk.func(2, 2, out_pt);
        const nat_p = rt.bus_read32(out_pt);

        rt.bus_write32(out_pt, 0xDEAD_BEEF);
        _ = runInterp(pk.addr, .{ 2, 2, out_pt, 0 });
        try std.testing.expectEqual(rt.bus_read32(out_pt), nat_p);
    }
}

test "oracle 9H.8: cargo unload strategies, infantry pickup & production facility scorer match interpreter" {
    resetWram();

    const ws = seedMapDimensions(8, 8);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
    rt.bus_write16(types.addr.active_army_slot_4870, 1);
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write8(types.addr.selected_unit_idx, 1);
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    rt.bus_write16(types.addr.active_army_owner_mask, 0x20);
    rt.bus_write8(rt.bus_read32(types.addr.ai_profile_ptr) +% 0x0F, 6);

    const e1 = seedEntity(1, 0, 0, 0);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0010);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "ally_mask"), 0b0010);
    const e2 = seedEntity(2, 0, 0, 0);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0001);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "ally_mask"), 0b0001);

    const setTerrain = struct {
        fn s(map_ws: u32, x: u32, y: u32, tid: u8) void {
            const cell = @as(u32, rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y))) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), tid);
        }
    }.s;

    const clearMap = struct {
        fn c(map_ws: u32, ulist: u32, tid: u8) void {
            for (0..128) |idx| rt.bus_write8(ulist +% @as(u32, @intCast(idx)) *% @as(u32, types.unit_record_stride), 0);
            for (0..8) |yy| {
                const y: u32 = @intCast(yy);
                const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
                for (0..8) |xx| {
                    const cell = @as(u32, row) +% @as(u32, @intCast(xx));
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), tid);
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, cell), 0);
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_occupancy_layer_off, cell), 0);
                }
            }
        }
    }.c;

    const placeU = struct {
        fn p(map_ws: u32, ulist: u32, idx: u32, utype: u8, st1: u8, x: u8, y: u8, c7: u8, c8: u8, c9: u8, cb: u8) u32 {
            const u = ulist +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(u +% 0, utype);
            rt.bus_write8(u +% 1, st1);
            rt.bus_write8(u +% 2, x);
            rt.bus_write8(u +% 3, y);
            rt.bus_write8(u +% 4, 100);
            rt.bus_write8(u +% 6, 99);
            rt.bus_write8(u +% 7, c7);
            rt.bus_write8(u +% 8, c8);
            rt.bus_write8(u +% 9, c9);
            rt.bus_write8(u +% 11, cb);
            const cell = @as(u32, rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y))) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, cell), @truncate(idx));
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_occupancy_layer_off, cell), @truncate(idx));
            return u;
        }
    }.p;

    const out_pt: u32 = 0x0203_9400;

    // 1. pickTileIfAlliedRole2LowBelowEnemyPlus5 (0x08062F88)
    clearMap(ws, unit_list, 0x01);
    rt.bus_write32(types.addr.ai_prod_denom_5104, 1);
    // enemy_r2 == 0 -> sentinel unchanged
    _ = placeU(ws, unit_list, 1, 6, 0, 2, 2, 0, 0, 0, 0);
    rt.bus_write32(out_pt, 0xDEAD_BEEF);
    ai.pickTileIfAlliedRole2LowBelowEnemyPlus5Native(2, 2, out_pt);
    const nat_r2_zero = rt.bus_read32(out_pt);
    rt.bus_write32(out_pt, 0xDEAD_BEEF);
    _ = runInterp(0x08062F88, .{ 2, 2, out_pt, 0 });
    try std.testing.expectEqual(rt.bus_read32(out_pt), nat_r2_zero);
    // enemy_r2 = 1 -> allied(1) < 1 + 5 -> writes (2, 2)
    _ = placeU(ws, unit_list, 64, 6, 0, 3, 2, 0, 0, 0, 0);
    rt.bus_write32(out_pt, 0xDEAD_BEEF);
    ai.pickTileIfAlliedRole2LowBelowEnemyPlus5Native(2, 2, out_pt);
    const nat_r2_hit = rt.bus_read32(out_pt);
    rt.bus_write32(out_pt, 0xDEAD_BEEF);
    _ = runInterp(0x08062F88, .{ 2, 2, out_pt, 0 });
    try std.testing.expectEqual(rt.bus_read32(out_pt), nat_r2_hit);
    // Add 6 more allied low-type role-2 tanks -> 7 >= 6 -> sentinel unchanged
    for (2..8) |k| _ = placeU(ws, unit_list, @intCast(k), 6, 0, @truncate(k - 1), 3, 0, 0, 0, 0);
    rt.bus_write32(out_pt, 0xDEAD_BEEF);
    ai.pickTileIfAlliedRole2LowBelowEnemyPlus5Native(2, 2, out_pt);
    const nat_r2_full = rt.bus_read32(out_pt);
    rt.bus_write32(out_pt, 0xDEAD_BEEF);
    _ = runInterp(0x08062F88, .{ 2, 2, out_pt, 0 });
    try std.testing.expectEqual(rt.bus_read32(out_pt), nat_r2_full);

    // 2. evaluateCargoUnloadTileStrategy (0x08063024) & tryEvaluateSecondCargoUnloadAtTile (0x08062D6C)
    clearMap(ws, unit_list, 0x01);
    setTerrain(ws, 4, 4, 0x08); // Neutral capturable city
    const lander = placeU(ws, unit_list, 1, 0x17, 0, 2, 2, 0, 2, 0, 9);
    _ = placeU(ws, unit_list, 2, 1, 0, 2, 2, 0, 0, 0, 0); // cargo2 = Infantry(1), strat = 0 (default -> 8)
    _ = placeU(ws, unit_list, 64, 6, 0, 5, 5, 0, 0, 0, 0);
    rt.bus_write32(types.addr.active_unit_ptr, lander);
    rt.bus_write32(types.addr.ai_build_cursor_5004, 0);

    for ([_]struct { utype: u8, cb: u8 }{
        .{ .utype = 1, .cb = 0 },  // default Infantry -> 8
        .{ .utype = 6, .cb = 0 },  // default Tank -> 0 (noop)
        .{ .utype = 9, .cb = 0 },  // default Rockets/Art -> 9 (noop)
        .{ .utype = 6, .cb = 2 },  // explicit strat 2
        .{ .utype = 6, .cb = 3 },  // explicit strat 3
        .{ .utype = 6, .cb = 4 },  // explicit strat 4
        .{ .utype = 1, .cb = 8 },  // explicit strat 8
    }) |tc| {
        rt.bus_write8(unit_list +% 2 * 12 +% 0, tc.utype);
        rt.bus_write8(unit_list +% 2 * 12 +% 11, tc.cb);

        rt.bus_write8(lander +% 11, 9); // >7 -> clamped to 1
        rt.bus_write32(out_pt, 0xDEAD_BEEF);
        ai.evaluateCargoUnloadTileStrategyNative(2, 2, out_pt);
        const nat_s = rt.bus_read32(out_pt);
        const nat_lb = rt.bus_read8(lander +% 11);
        const nat_denom = rt.bus_read32(types.addr.ai_prod_denom_5104);

        rt.bus_write8(lander +% 11, 9);
        rt.bus_write32(out_pt, 0xDEAD_BEEF);
        _ = runInterp(0x08063024, .{ 2, 2, out_pt, 0 });
        try std.testing.expectEqual(rt.bus_read32(out_pt), nat_s);
        try std.testing.expectEqual(rt.bus_read8(lander +% 11), nat_lb);
        try std.testing.expectEqual(rt.bus_read32(types.addr.ai_prod_denom_5104), nat_denom);
    }

    // tryEvaluateSecondCargoUnloadAtTile (0x08062D6C)
    // Case A: cargo2 == 0 -> returns 0
    rt.bus_write8(lander +% 8, 0);
    try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x08062D6C, .{ 2, 2, out_pt, 0 }))), ai.tryEvaluateSecondCargoUnloadAtTileNative(2, 2, out_pt));
    // Case B: cargo2 = 2 (Infantry), neighbors open -> picks neighbor passing strat 8
    rt.bus_write8(lander +% 8, 2);
    rt.bus_write8(unit_list +% 2 * 12 +% 0, 1);
    rt.bus_write8(unit_list +% 2 * 12 +% 11, 8);
    rt.bus_write8(lander +% 11, 1);
    rt.bus_write32(out_pt, 0xDEAD_BEEF);
    const nat_u2 = ai.tryEvaluateSecondCargoUnloadAtTileNative(2, 2, out_pt);
    const nat_u2_tile = rt.bus_read32(out_pt);
    rt.bus_write8(lander +% 11, 1);
    rt.bus_write32(out_pt, 0xDEAD_BEEF);
    const int_u2: u8 = @truncate(runInterp(0x08062D6C, .{ 2, 2, out_pt, 0 }));
    try std.testing.expectEqual(int_u2, nat_u2);
    try std.testing.expectEqual(rt.bus_read32(out_pt), nat_u2_tile);
    // Case C: all 4 neighbors around (0, 0) blocked/oob -> returns 0
    _ = placeU(ws, unit_list, 3, 6, 0, 1, 0, 0, 0, 0, 0);
    _ = placeU(ws, unit_list, 4, 6, 0, 0, 1, 0, 0, 0, 0);
    rt.bus_write32(out_pt, 0xDEAD_BEEF);
    try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x08062D6C, .{ 0, 0, out_pt, 0 }))), ai.tryEvaluateSecondCargoUnloadAtTileNative(0, 0, out_pt));

    // 3. findNearestInfantryPickupTileForTransport (0x08061AB0)
    clearMap(ws, unit_list, 0x01);
    setTerrain(ws, 4, 1, 0x26); // Owned(0x20) Factory(0x06) -> ai_production_terrain_table[6]!=0 -> skipped!
    const apc = placeU(ws, unit_list, 1, 0x07, 0, 1, 1, 0, 0, 0, 0);
    rt.bus_write32(types.addr.active_unit_ptr, apc);
    _ = placeU(ws, unit_list, 2, 1, 0, 3, 1, 0, 0, 0x08, 0); // role = 1 (eligible in mode 0 & 1), unassigned
    _ = placeU(ws, unit_list, 3, 1, 0, 5, 5, 0, 0, 0x08, 0); // role = 1, assigned (skipped)
    _ = placeU(ws, unit_list, 4, 1, 0, 6, 6, 0, 0, 0x28, 0); // role = 5 (only mode 1!)
    // Seed target distances monotonically so best tile is well-defined
    for (0..8) |yy| {
        const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yy)));
        for (0..8) |xx| {
            const d: u8 = @intCast(yy + xx);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_target_dist_layer_off, @as(u32, row) +% @as(u32, @intCast(xx))), d);
        }
    }

    for ([_]u32{ 0, 1 }) |mode_idx| {
        for (0..64) |k| rt.bus_write8(types.addr.ai_unit_assigned_flags +% @as(u32, @intCast(k)), 0);
        rt.bus_write8(types.addr.ai_unit_assigned_flags +% 3, 1);
        rt.bus_write16(out_pt, 0x270F);
        rt.bus_write16(out_pt +% 2, 0);
        ai.findNearestInfantryPickupTileForTransportNative(mode_idx, out_pt);
        const nat_pk = rt.bus_read32(out_pt);
        var nat_f: [64]u8 = undefined;
        readBytes(types.addr.ai_unit_assigned_flags, &nat_f);

        for (0..64) |k| rt.bus_write8(types.addr.ai_unit_assigned_flags +% @as(u32, @intCast(k)), 0);
        rt.bus_write8(types.addr.ai_unit_assigned_flags +% 3, 1);
        rt.bus_write16(out_pt, 0x270F);
        rt.bus_write16(out_pt +% 2, 0);
        _ = runInterp(0x08061AB0, .{ mode_idx, out_pt, 0, 0 });
        var int_f: [64]u8 = undefined;
        readBytes(types.addr.ai_unit_assigned_flags, &int_f);
        try std.testing.expectEqual(rt.bus_read32(out_pt), nat_pk);
        try std.testing.expectEqualSlices(u8, &int_f, &nat_f);
    }

    // 4. scoreAiProductionFacilitiesByObjective (0x08067D70)
    clearMap(ws, unit_list, 0x01);
    const node_buf: u32 = 0x0203_9500;
    rt.bus_write32(types.addr.ai_node_list_ptr, node_buf);
    const bq = rt.bus_read32(types.addr.ai_build_queue_ptr);
    // Facility 0: (1, 1), req_fac = Base (1) for Infantry(1), score = 0xFF
    rt.bus_write8(bq +% 0, 1);
    rt.bus_write8(bq +% 1, 1);
    rt.bus_write8(bq +% 2, 1);
    rt.bus_write8(bq +% 3, 0xAA);
    // Terminator at entry 1
    rt.bus_write8(bq +% 4, 0xFF);
    rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 1); // Infantry -> req_fac = 1
    rt.bus_write32(types.addr.ai_build_cursor_5004, 1);

    // Skip branch (`skip_val == ai_build_cursor_5004`)
    try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x08067D70, .{ 1, 0, out_pt, 0 }))), ai.scoreAiProductionFacilitiesByObjectiveNative(1, 0, out_pt));

    // All 5 objective modes (first with no objectives -> returns 0, then with objective -> returns 1 & writes score)
    for ([_]u8{ 0, 1, 2, 3, 4 }) |m| {
        clearMap(ws, unit_list, 0x01);
        // Empty objective case
        rt.bus_write8(bq +% 3, 0xAA);
        rt.bus_write32(out_pt, 0xDEAD_BEEF);
        const nat_empty = ai.scoreAiProductionFacilitiesByObjectiveNative(9, m, out_pt);
        rt.bus_write8(bq +% 3, 0xAA);
        rt.bus_write32(out_pt, 0xDEAD_BEEF);
        const int_empty: u8 = @truncate(runInterp(0x08067D70, .{ 9, m, out_pt, 0 }));
        try std.testing.expectEqual(int_empty, nat_empty);

        // Populate matching objective for mode `m`
        switch (m) {
            0 => setTerrain(ws, 4, 1, 0x08), // Unallied City (ai_capture_terrain_table[8]==1, owner 0 != 0x20)
            1 => _ = placeU(ws, unit_list, 2, 0x14, 0, 3, 2, 0, 0, 0, 0), // Empty T-Copter (army 0, cargo0=0)
            2 => setTerrain(ws, 5, 2, 0x0D), // Shoal (`0x0D`)
            3 => _ = placeU(ws, unit_list, 3, 1, 0, 2, 3, 0, 0, 0, 0), // Army Infantry not hidden/loaded
            else => _ = placeU(ws, unit_list, 4, 6, 0, 4, 2, 0, 0, 0, 0), // Ground-transportable Tank (`table[6]==1`)
        }
        rt.bus_write8(bq +% 3, 0xAA);
        rt.bus_write32(out_pt, 0xDEAD_BEEF);
        const nat_hit = ai.scoreAiProductionFacilitiesByObjectiveNative(9, m, out_pt);
        const nat_score = rt.bus_read8(bq +% 3);
        const nat_t = rt.bus_read32(out_pt);

        rt.bus_write8(bq +% 3, 0xAA);
        rt.bus_write32(out_pt, 0xDEAD_BEEF);
        const int_hit: u8 = @truncate(runInterp(0x08067D70, .{ 9, m, out_pt, 0 }));
        try std.testing.expectEqual(int_hit, nat_hit);
        try std.testing.expectEqual(rt.bus_read8(bq +% 3), nat_score);
        try std.testing.expectEqual(rt.bus_read32(out_pt), nat_t);
    }
}

test "oracle 9H.9: AI production facility selection, infantry need, threat totals & counter unit match interpreter" {
    resetWram();

    const ws = seedMapDimensions(8, 8);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const prof = rt.bus_read32(types.addr.ai_profile_ptr);
    const bq = rt.bus_read32(types.addr.ai_build_queue_ptr);
    const out_pt: u32 = 0x0203_9000;
    const node_buf: u32 = 0x0203_9500;
    rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
    rt.bus_write32(types.addr.ai_node_list_ptr, node_buf);
    rt.bus_write16(types.addr.active_army_slot_4870, 0);
    rt.bus_write16(types.addr.active_cursor_state, 0);
    rt.bus_write8(types.addr.selected_unit_idx, 0);
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    rt.bus_write16(types.addr.active_army_owner_mask, 0x20);
    rt.bus_write8(prof +% 0x0F, 6);

    const clearMap = struct {
        fn c(map_ws: u32, ulist: u32, tid: u8) void {
            for (0..256) |idx| rt.bus_write8(ulist +% @as(u32, @intCast(idx)) *% @as(u32, types.unit_record_stride), 0);
            for (0..8) |yy| {
                const y: u32 = @intCast(yy);
                const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
                for (0..8) |xx| {
                    const cell = @as(u32, row) +% @as(u32, @intCast(xx));
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), tid);
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, cell), 0);
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_occupancy_layer_off, cell), 0);
                }
            }
        }
    }.c;

    const setTerrain = struct {
        fn s(map_ws: u32, x: u32, y: u32, tid: u8) void {
            const cell = @as(u32, rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y))) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), tid);
        }
    }.s;

    const placeU = struct {
        fn p(map_ws: u32, ulist: u32, idx: u32, utype: u8, st1: u8, hp_byte: u8, x: u8, y: u8) void {
            const u = ulist +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(u +% 0, utype);
            rt.bus_write8(u +% 1, st1);
            rt.bus_write8(u +% 2, x);
            rt.bus_write8(u +% 3, y);
            rt.bus_write8(u +% 4, hp_byte);
            const cell = @as(u32, rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y))) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, cell), @truncate(idx));
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_occupancy_layer_off, cell), @truncate(idx));
        }
    }.p;

    // 1. countArmyTotalProperties (0x08068824)
    for (0..4) |army_i| {
        const aid: u8 = @intCast(army_i);
        const e = seedEntity(aid, 0, 0, 0);
        rt.bus_write8(e +% 0x0C, @intCast(army_i * 3 + 1));
        rt.bus_write8(e +% 0x0D, @intCast(army_i * 2));
        rt.bus_write8(e +% 0x0E, @intCast(army_i + 1));
        rt.bus_write8(e +% 0x0F, @intCast(army_i));
        try std.testing.expectEqual(runInterp(0x08068824, .{ aid, 0, 0, 0 }), ai.countArmyTotalPropertiesNative(aid));
    }

    // 2. selectBestScoredAiProductionFacility (0x080680D0)
    // Empty queue -> returns 0, writes 0x270F
    rt.bus_write8(bq +% 0, 0xFF);
    rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 1); // Infantry -> req_fac = 1
    rt.bus_write32(out_pt, 0xDEAD_BEEF);
    const nat_empty_sel = ai.selectBestScoredAiProductionFacilityNative(out_pt);
    const nat_empty_xy = rt.bus_read32(out_pt);
    rt.bus_write32(out_pt, 0xDEAD_BEEF);
    try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x080680D0, .{ out_pt, 0, 0, 0 }))), nat_empty_sel);
    try std.testing.expectEqual(rt.bus_read32(out_pt), nat_empty_xy);

    // Mismatched facility & score >= 0xFE -> returns 0
    rt.bus_write8(bq +% 0, 2);
    rt.bus_write8(bq +% 1, 3);
    rt.bus_write8(bq +% 2, 4); // Airport != 1
    rt.bus_write8(bq +% 3, 1);
    rt.bus_write8(bq +% 4, 4);
    rt.bus_write8(bq +% 5, 5);
    rt.bus_write8(bq +% 6, 1); // Base
    rt.bus_write8(bq +% 7, 0xFE); // Already used (>= 0xFE)
    rt.bus_write8(bq +% 8, 0xFF);
    try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x080680D0, .{ out_pt, 0, 0, 0 }))), ai.selectBestScoredAiProductionFacilityNative(out_pt));

    // Multiple matching facilities -> picks lowest score and marks score 0xFE
    rt.bus_write8(bq +% 0, 2);
    rt.bus_write8(bq +% 1, 1);
    rt.bus_write8(bq +% 2, 1);
    rt.bus_write8(bq +% 3, 12);
    rt.bus_write8(bq +% 4, 5);
    rt.bus_write8(bq +% 5, 4);
    rt.bus_write8(bq +% 6, 1);
    rt.bus_write8(bq +% 7, 4);
    rt.bus_write8(bq +% 8, 6);
    rt.bus_write8(bq +% 9, 7);
    rt.bus_write8(bq +% 10, 1);
    rt.bus_write8(bq +% 11, 7);
    rt.bus_write8(bq +% 12, 0xFF);
    const nat_sel = ai.selectBestScoredAiProductionFacilityNative(out_pt);
    const nat_sel_xy = rt.bus_read32(out_pt);
    const nat_sel_scores = [3]u8{ rt.bus_read8(bq +% 3), rt.bus_read8(bq +% 7), rt.bus_read8(bq +% 11) };
    rt.bus_write8(bq +% 3, 12);
    rt.bus_write8(bq +% 7, 4);
    rt.bus_write8(bq +% 11, 7);
    rt.bus_write32(out_pt, 0xDEAD_BEEF);
    try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x080680D0, .{ out_pt, 0, 0, 0 }))), nat_sel);
    try std.testing.expectEqual(rt.bus_read32(out_pt), nat_sel_xy);
    try std.testing.expectEqualSlices(u8, &[_]u8{ rt.bus_read8(bq +% 3), rt.bus_read8(bq +% 7), rt.bus_read8(bq +% 11) }, &nat_sel_scores);

    // 3. pickAiProductionFacilityForSelectedUnit (0x08067C38)
    for ([_]struct { role: u8, utype: u8, has_obj: bool }{
        .{ .role = 5, .utype = 1, .has_obj = true },     // role == 5 bypasses scoring -> first <= 0xFD
        .{ .role = 2, .utype = 0x14, .has_obj = true },  // T-Copter mode 3 hit
        .{ .role = 2, .utype = 0x14, .has_obj = false }, // T-Copter fallback
        .{ .role = 2, .utype = 0x17, .has_obj = true },  // Lander mode 4 hit
        .{ .role = 2, .utype = 1, .has_obj = true },     // Infantry mode 0/1 hit
        .{ .role = 2, .utype = 6, .has_obj = false },    // Tank empty objectives -> fallback first-match
    }) |tc| {
        clearMap(ws, unit_list, 0x01);
        rt.bus_write32(types.addr.ai_build_cursor_5004, 0);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, tc.utype);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 7, tc.role);
        const req_fac = rt.bus_read8(types.addr.ai_unit_role_table +% tc.utype);
        if (tc.has_obj) {
            if (tc.utype == 0x14) {
                placeU(ws, unit_list, 3, 1, 0, 100, 3, 3); // army 0 Infantry for mode 3
            } else if (tc.utype == 0x17) {
                placeU(ws, unit_list, 4, 6, 0, 100, 4, 3); // army 0 Tank for mode 4
            } else {
                setTerrain(ws, 4, 2, 0x08); // neutral city for mode 0
            }
        }
        // Entry 0: wrong fac; Entry 1: score=0xFE (skipped by <=0xFD fallback); Entry 2: match score=20; Entry 3: match score=10
        const init_q = [_]u8{
            1, 1, 9,    5,
            2, 2, req_fac, 0xFE,
            3, 3, req_fac, 20,
            4, 4, req_fac, 10,
            0xFF,
        };
        for (init_q, 0..) |b, bi| rt.bus_write8(bq +% @as(u32, @intCast(bi)), b);
        rt.bus_write32(out_pt, 0xDEAD_BEEF);
        const nat_pk_ret = ai.pickAiProductionFacilityForSelectedUnitNative(out_pt);
        const nat_pk_xy = rt.bus_read32(out_pt);
        var nat_q_after: [init_q.len]u8 = undefined;
        readBytes(bq, &nat_q_after);

        for (init_q, 0..) |b, bi| rt.bus_write8(bq +% @as(u32, @intCast(bi)), b);
        rt.bus_write32(out_pt, 0xDEAD_BEEF);
        const int_pk_ret: u8 = @truncate(runInterp(0x08067C38, .{ out_pt, 0, 0, 0 }));
        var int_q_after: [init_q.len]u8 = undefined;
        readBytes(bq, &int_q_after);
        try std.testing.expectEqual(int_pk_ret, nat_pk_ret);
        try std.testing.expectEqual(rt.bus_read32(out_pt), nat_pk_xy);
        try std.testing.expectEqualSlices(u8, &int_q_after, &nat_q_after);
    }

    // 4. computeAiEnemyThreatTotals (0x08069748)
    for ([_]struct { co_en: u8, co_id: u8, pwr: u8 }{
        .{ .co_en = 0, .co_id = 0, .pwr = 0 },
        .{ .co_en = 1, .co_id = 2, .pwr = 0 }, // Max direct boost
        .{ .co_en = 1, .co_id = 2, .pwr = 1 }, // Max power active
        .{ .co_en = 1, .co_id = 10, .pwr = 1 }, // Kanbei
    }) |tc| {
        clearMap(ws, unit_list, 0x01);
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, tc.co_en);
        const e0 = seedEntity(0, tc.co_id, tc.pwr, 0);
        rt.bus_write8(e0 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0010); // army 1 enemy, army 0/2 allied
        rt.bus_write8(e0 +% @offsetOf(types.UnitEntity, "ally_mask"), 0b0101);
        _ = seedEntity(1, 3, 0, 0);
        _ = seedEntity(2, 0, 0, 0);
        // Allied units (army 0 = slots 0..63, army 2 = slots 128..191)
        placeU(ws, unit_list, 1, 6, 0, 100, 1, 1);  // Allied Tank HP 100
        placeU(ws, unit_list, 129, 7, 0, 90, 2, 1); // Allied Md.Tank HP 90 (triggers i16 negative/wrap on Infantry/Mech)
        // Enemy units (army 1 = slots 64..127)
        placeU(ws, unit_list, 64, 1, 0, 80, 4, 4);  // Enemy Infantry HP 80 (subtracted far below zero -> negative i16)
        placeU(ws, unit_list, 65, 6, 0, 100, 5, 4); // Enemy Tank HP 100
        placeU(ws, unit_list, 66, 20, 0, 60, 6, 4); // Enemy T-Copter HP 60

        ai.computeAiEnemyThreatTotalsNative();
        var nat_ratios: [50]u8 = undefined;
        readBytes(types.addr.ai_ratio_table, &nat_ratios);

        _ = runInterp(0x08069748, .{ 0, 0, 0, 0 });
        var int_ratios: [50]u8 = undefined;
        readBytes(types.addr.ai_ratio_table, &int_ratios);
        try std.testing.expectEqualSlices(u8, &int_ratios, &nat_ratios);
    }

    // 5. evaluateAiInfantryNeed (0x08066FCC)
    rt.bus_write8(prof +% 0, 2);   // min inf count
    rt.bus_write8(prof +% 1, 60);  // max inf / prop %
    rt.bus_write8(prof +% 2, 25);  // min inf / total %
    const e0_inf = seedEntity(0, 0, 0, 0);
    rt.bus_write8(e0_inf +% 0x0C, 3);
    rt.bus_write8(e0_inf +% 0x0D, 1);
    rt.bus_write8(e0_inf +% 0x0E, 0);
    rt.bus_write8(e0_inf +% 0x0F, 0);

    // Case A: no factory -> early return
    rt.bus_write8(bq +% 0, 0xFF);
    rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 0x77);
    ai.evaluateAiInfantryNeedNative(50);
    try std.testing.expectEqual(@as(u8, 0x77), rt.bus_read8(types.addr.ai_scratch_50f0 +% 6));
    try std.testing.expectEqual(@as(u32, 0), runInterp(0x08066FCC, .{ 50, 0, 0, 0 }) & 0);

    // With factory present (Base = type 2)
    rt.bus_write8(bq +% 0, 1);
    rt.bus_write8(bq +% 1, 1);
    rt.bus_write8(bq +% 2, 2);
    rt.bus_write8(bq +% 3, 1);
    rt.bus_write8(bq +% 4, 0xFF);

    for ([_]struct { tot: u32, inf: u32, chance: i16, seed: u32 }{
        .{ .tot = 0, .inf = 1, .chance = 50, .seed = 0x1234_5678 },   // total == 0, inf < 2 -> build
        .{ .tot = 10, .inf = 2, .chance = 100, .seed = 0xABCD_0001 }, // ratio 20 <= 25 -> build
        .{ .tot = 10, .inf = 3, .chance = 0, .seed = 0x5555_1111 },   // prop_total=5, prop_ratio=60 <= 60 -> build
        .{ .tot = 10, .inf = 4, .chance = 50, .seed = 0x9999_2222 },  // prop_ratio=80 > 60 -> skip
        .{ .tot = 10, .inf = 1, .chance = -1, .seed = 0x0000_0007 },  // negative chance sign-extended unsigned compare
    }) |tc| {
        rt.bus_write32(types.addr.ai_total_units, tc.tot);
        rt.bus_write32(types.addr.ai_prod_denom_5104, tc.inf);

        rt.bus_write32(types.addr.rng_seed, tc.seed);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 0);
        ai.evaluateAiInfantryNeedNative(tc.chance);
        const nat_u = rt.bus_read8(types.addr.ai_scratch_50f0 +% 6);
        const nat_seed = rt.bus_read32(types.addr.rng_seed);

        rt.bus_write32(types.addr.rng_seed, tc.seed);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 0);
        _ = runInterp(0x08066FCC, .{ @bitCast(@as(i32, tc.chance)), 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read8(types.addr.ai_scratch_50f0 +% 6), nat_u);
        try std.testing.expectEqual(rt.bus_read32(types.addr.rng_seed), nat_seed);
    }

    // 6. evaluateAiCounterUnitProduction (0x080671E0)
    // Case A: scratch[+6] != 0 -> early return
    rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 5);
    ai.evaluateAiCounterUnitProductionNative();
    try std.testing.expectEqual(@as(u8, 5), rt.bus_read8(types.addr.ai_scratch_50f0 +% 6));

    // Seed Base(2), Airport(4), Port(6) in build queue
    const full_bq = [_]u8{
        1, 1, 2, 1,
        2, 1, 4, 1,
        3, 1, 6, 1,
        0xFF,
    };
    for (full_bq, 0..) |b, bi| rt.bus_write8(bq +% @as(u32, @intCast(bi)), b);
    for (0..24) |ci| rt.bus_write8(prof +% @as(u32, @intCast(ci)) *% 12 +% 0x1B, 1);
    rt.bus_write8(prof +% 0x21, 30); // max air %
    rt.bus_write8(prof +% 0x23, 80); // max single-unit gold %

    for ([_]struct { gold: u32, co_id: u8, pwr: u8, air_pct_over: bool, spend_pct_cap: u8, enemy_t: u8, enemy_hp: u8 }{
        .{ .gold = 20000, .co_id = 0, .pwr = 0, .air_pct_over = false, .spend_pct_cap = 80, .enemy_t = 6, .enemy_hp = 120 },  // best_threat > 100
        .{ .gold = 9000, .co_id = 2, .pwr = 1, .air_pct_over = false, .spend_pct_cap = 80, .enemy_t = 14, .enemy_hp = 80 },   // best_threat <= 100, Bomber threat
        .{ .gold = 15000, .co_id = 0, .pwr = 0, .air_pct_over = true, .spend_pct_cap = 100, .enemy_t = 14, .enemy_hp = 100 }, // triggers air_pct > profile[+0x21]
        .{ .gold = 8000, .co_id = 10, .pwr = 0, .air_pct_over = false, .spend_pct_cap = 20, .enemy_t = 7, .enemy_hp = 100 }, // Kanbei cost + triggers spend cap
        .{ .gold = 5000, .co_id = 0, .pwr = 0, .air_pct_over = false, .spend_pct_cap = 100, .enemy_t = 0, .enemy_hp = 0 },   // zero threats
    }) |tc| {
        clearMap(ws, unit_list, 0x01);
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
        const e0 = seedEntity(0, tc.co_id, tc.pwr, 0);
        rt.bus_write8(e0 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0010);
        rt.bus_write8(e0 +% @offsetOf(types.UnitEntity, "ally_mask"), 0b0001);
        rt.bus_write32(e0 +% @offsetOf(types.UnitEntity, "gold"), tc.gold);
        _ = seedEntity(1, 0, 0, 0);
        if (tc.air_pct_over) {
            placeU(ws, unit_list, 1, 14, 0, 100, 1, 1); // Allied Fighter (air class)
            rt.bus_write32(types.addr.ai_total_units, 1);
        } else {
            placeU(ws, unit_list, 1, 1, 0, 100, 1, 1);
            rt.bus_write32(types.addr.ai_total_units, 10);
        }
        if (tc.enemy_t != 0) {
            placeU(ws, unit_list, 64, tc.enemy_t, 0, tc.enemy_hp, 5, 5);
        }
        rt.bus_write8(prof +% 0x23, tc.spend_pct_cap);

        rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 0);
        ai.evaluateAiCounterUnitProductionNative();
        const nat_cu = rt.bus_read8(types.addr.ai_scratch_50f0 +% 6);
        var nat_cu_ratios: [50]u8 = undefined;
        readBytes(types.addr.ai_ratio_table, &nat_cu_ratios);

        rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 0);
        _ = runInterp(0x080671E0, .{ 0, 0, 0, 0 });
        var int_cu_ratios: [50]u8 = undefined;
        readBytes(types.addr.ai_ratio_table, &int_cu_ratios);
        try std.testing.expectEqual(rt.bus_read8(types.addr.ai_scratch_50f0 +% 6), nat_cu);
        try std.testing.expectEqualSlices(u8, &int_cu_ratios, &nat_cu_ratios);
    }
}

test "oracle 9H.10: AI danger map, property influence & strategic route builder match interpreter" {
    resetWram();
    const ws = seedMapDimensions(10, 10);
    rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);

    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);
    const zone_tbl = rt.bus_read32(types.addr.ai_zone_table_ptr);
    const node_list = ws +% 0x5200;

    const writeAiUnit = struct {
        fn w(base: u32, idx: u32, utype: u8, status: u8, x: u8, y: u8, hp: u8) u32 {
            const p = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(p +% 0, utype);
            rt.bus_write8(p +% 1, status);
            rt.bus_write8(p +% 2, x);
            rt.bus_write8(p +% 3, y);
            rt.bus_write8(p +% 4, hp);
            return p;
        }
    }.w;

    const setTileFull = struct {
        fn t(map_ws: u32, x: u16, y: u16, terrain_and_owner: u8, vis: u8, unit_id: u8, zone: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            const cell = @as(u32, row) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), terrain_and_owner);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_visibility_layer_off, cell), vis);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, cell), unit_id);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.ai_zone_layer_off, cell), zone);
        }
    }.t;

    // Seed entities: Army 1 (team 1, enemy mask 0b0010 -> Army 2) and Army 2 (team 2, enemy mask 0b0001 -> Army 1).
    const e1 = seedEntity(1, 0, 0, 0);
    rt.bus_write8(e1 +% @as(u32, @offsetOf(types.UnitEntity, "team_id")), 1);
    rt.bus_write8(e1 +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")), 0b0010);
    rt.bus_write8(e1 +% 0x29, 2); // HQ x
    rt.bus_write8(e1 +% 0x2A, 2); // HQ y

    const e2 = seedEntity(2, 2, 0, 0);
    rt.bus_write8(e2 +% @as(u32, @offsetOf(types.UnitEntity, "team_id")), 2);
    rt.bus_write8(e2 +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")), 0b0001);

    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write16(types.addr.active_army_slot_4870, 1);
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, 0);

    // Fill 10x10 plains visible everywhere.
    for (0..10) |yi| {
        for (0..10) |xi| {
            setTileFull(ws, @intCast(xi), @intCast(yi), 0x01, 1, 0, @intCast((yi * 10 + xi) & 0xFF));
        }
    }

    // 1. isUnitWithinEnemyThreatDistance (0x08069134)
    const u_act = writeAiUnit(unit_list, 1, 6, 0, 2, 2, 100); // Tank (move 6)
    rt.bus_write32(types.addr.active_unit_ptr, u_act);
    for ([_]u8{ 6, 10, 11 }) |enemy_type| { // Direct Tank, Indirect Artillery, Indirect Rockets
        for ([_][2]u8{ .{ 2, 2 }, .{ 8, 5 }, .{ 9, 9 }, .{ 4, 8 } }) |pos| {
            const u_en = writeAiUnit(unit_list, 65, enemy_type, 0, pos[0], pos[1], 100);
            const nat_d = ai.isUnitWithinEnemyThreatDistanceNative(u_act, u_en);
            const int_d: u8 = @truncate(runInterp(0x08069134, .{ u_act, u_en, 0, 0 }));
            try std.testing.expectEqual(int_d, nat_d);
        }
    }

    // 2. stampArmyEnemyThreatOnDangerLayer (0x08068F68) & rebuildAiEnemyDangerMap (0x08068E78)
    _ = writeAiUnit(unit_list, 65, 6, 0, 5, 2, 100); // Army 2 Tank within range
    _ = writeAiUnit(unit_list, 66, 10, 0, 6, 5, 100); // Army 2 Artillery (indirect range)
    _ = writeAiUnit(unit_list, 67, 6, 0x08, 3, 3, 100); // Transported -> skipped
    _ = writeAiUnit(unit_list, 68, 0, 0, 9, 9, 100); // Empty
    _ = writeAiUnit(unit_list, 69, 24, types.UnitRecord.status_submerged_mask, 8, 2, 100); // Submerged sub -> skipped

    var snap_threat: [100]u8 = undefined;
    for (&snap_threat) |*b| b.* = 0;

    // Direct stampArmyEnemyThreatOnDangerLayer check (with cleared layer).
    for (0..10) |yi| {
        const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
        for (0..10) |xi| {
            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, @as(u32, row) +% @as(u32, @intCast(xi))), 0);
        }
    }
    rt.bus_write16(types.addr.active_army_slot_4870, 1);
    ai.stampArmyEnemyThreatOnDangerLayerNative(2, 0xFF);
    const nat_stamp_army = rt.bus_read16(types.addr.active_army_slot_4870);
    for (0..10) |yi| {
        const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
        for (0..10) |xi| {
            snap_threat[yi * 10 + xi] = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, @as(u32, row) +% @as(u32, @intCast(xi))));
        }
    }

    for (0..10) |yi| {
        const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
        for (0..10) |xi| {
            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, @as(u32, row) +% @as(u32, @intCast(xi))), 0);
        }
    }
    rt.bus_write16(types.addr.active_army_slot_4870, 1);
    _ = runInterp(0x08068F68, .{ 2, 0xFF, 0, 0 });
    try std.testing.expectEqual(rt.bus_read16(types.addr.active_army_slot_4870), nat_stamp_army);
    for (0..10) |yi| {
        const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
        for (0..10) |xi| {
            const iv = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, @as(u32, row) +% @as(u32, @intCast(xi))));
            try std.testing.expectEqual(iv, snap_threat[yi * 10 + xi]);
        }
    }

    // rebuildAiEnemyDangerMap: cached early return when bit 0 set, then full rebuild when bit 0 == 0.
    rt.bus_write8(types.addr.ai_flags_5008, 1);
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, 0), 0x5A);
    ai.rebuildAiEnemyDangerMapNative();
    const nat_cached_byte = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, 0));
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, 0), 0x5A);
    _ = runInterp(0x08068E78, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, 0)), nat_cached_byte);

    rt.bus_write16(types.addr.active_army_slot_4870, 1);
    rt.bus_write8(types.addr.ai_flags_5008, 0);
    ai.rebuildAiEnemyDangerMapNative();
    const nat_reb_army = rt.bus_read16(types.addr.active_army_slot_4870);
    const nat_reb_flags = rt.bus_read8(types.addr.ai_flags_5008);
    for (0..10) |yi| {
        const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
        for (0..10) |xi| {
            snap_threat[yi * 10 + xi] = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, @as(u32, row) +% @as(u32, @intCast(xi))));
        }
    }

    rt.bus_write16(types.addr.active_army_slot_4870, 1);
    rt.bus_write8(types.addr.ai_flags_5008, 0);
    _ = runInterp(0x08068E78, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read16(types.addr.active_army_slot_4870), nat_reb_army);
    try std.testing.expectEqual(rt.bus_read8(types.addr.ai_flags_5008), nat_reb_flags);
    for (0..10) |yi| {
        const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
        for (0..10) |xi| {
            const iv = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, @as(u32, row) +% @as(u32, @intCast(xi))));
            try std.testing.expectEqual(iv, snap_threat[yi * 10 + xi]);
        }
    }

    // 3. buildAiUnalliedPropertyInfluenceLayer (0x080685D0)
    // Set cities/bases on map and seed ai_zone_table_ptr entries (terminated by 0xFF).
    _ = writeAiUnit(unit_list, 2, 0, 0, 6, 2, 100); // Army 1 Infantry on (6, 2)
    setTileFull(ws, 1, 1, 0x08, 1, 0, 1); // Neutral City (unallied)
    setTileFull(ws, 2, 2, 0x09, 1, 0, 2); // Neutral Base (overlapping range-3 influence)
    setTileFull(ws, 5, 5, 0x28, 1, 0, 3); // Army 1 City (allied -> skipped)
    setTileFull(ws, 6, 2, 0x48, 1, 2, 4); // Enemy 2 City occupied by Army 1 Infantry (type 0 <= 2 -> skipped)
    setTileFull(ws, 3, 7, 0x13, 1, 0, 5); // Reef -> skipped
    setTileFull(ws, 8, 8, 0x48, 1, 0, 6); // Enemy 2 City (unallied -> floods)

    const zone_entries = [_][3]u8{
        .{ 0x08, 1, 1 },
        .{ 0x09, 2, 2 },
        .{ 0x08, 5, 5 },
        .{ 0x08, 6, 2 },
        .{ 0x13, 3, 7 },
        .{ 0x08, 8, 8 },
        .{ 0xFF, 0, 0 },
    };
    for (zone_entries, 0..) |ze, i| {
        const zp = zone_tbl +% @as(u32, @intCast(i << 3));
        rt.bus_write8(zp +% 0, ze[0]);
        rt.bus_write8(zp +% 1, ze[1]);
        rt.bus_write8(zp +% 2, ze[2]);
        rt.bus_write8(zp +% 3, 0);
        rt.bus_write32(zp +% 4, 0);
    }
    _ = entity_tbl;

    ai.buildAiUnalliedPropertyInfluenceLayerNative();
    var nat_supply: [100]u8 = undefined;
    for (0..10) |yi| {
        const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
        for (0..10) |xi| {
            nat_supply[yi * 10 + xi] = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_supply_layer_off, @as(u32, row) +% @as(u32, @intCast(xi))));
        }
    }

    _ = runInterp(0x080685D0, .{ 0, 0, 0, 0 });
    for (0..10) |yi| {
        const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
        for (0..10) |xi| {
            const iv = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_supply_layer_off, @as(u32, row) +% @as(u32, @intCast(xi))));
            try std.testing.expectEqual(iv, nat_supply[yi * 10 + xi]);
        }
    }

    // 4. clearAiStrategicRouteHeaders (0x08068AE0)
    const army1_route_base = types.addr.ai_strategic_route_table +% ((@as(u32, 1) * 3) << 10);
    var init_route: [0xC00]u8 = undefined;
    @memset(&init_route, 0xA5);
    writeBytes(army1_route_base, &init_route);
    ai.clearAiStrategicRouteHeadersNative();
    var nat_clr: [0xC00]u8 = undefined;
    readBytes(army1_route_base, &nat_clr);

    writeBytes(army1_route_base, &init_route);
    _ = runInterp(0x08068AE0, .{ 0, 0, 0, 0 });
    var int_clr: [0xC00]u8 = undefined;
    readBytes(army1_route_base, &int_clr);
    try std.testing.expectEqualSlices(u8, &int_clr, &nat_clr);

    // 5. collectAiZoneNodesByHqDistance (0x08068D44) & popClosestUnvisitedAiZoneNode (0x08068DD0)
    rt.bus_write32(types.addr.ai_node_list_ptr, node_list);
    ai.collectAiZoneNodesByHqDistanceNative();
    var nat_nodes: [32]u8 = undefined;
    readBytes(node_list, &nat_nodes);

    var zero_nodes: [32]u8 = undefined;
    @memset(&zero_nodes, 0);
    writeBytes(node_list, &zero_nodes);
    _ = runInterp(0x08068D44, .{ 0, 0, 0, 0 });
    var int_nodes: [32]u8 = undefined;
    readBytes(node_list, &int_nodes);
    try std.testing.expectEqualSlices(u8, &int_nodes, &nat_nodes);

    // Clear threat layer except mark (2, 2) blocked to exercise visited-skip branch in popClosestUnvisitedAiZoneNode.
    for (0..10) |yi| {
        const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
        for (0..10) |xi| {
            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, @as(u32, row) +% @as(u32, @intCast(xi))), 0);
        }
    }
    const row2 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 2));
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, @as(u32, row2) +% 2), 1);

    const out_x_addr = ws +% 0x5400;
    const out_y_addr = ws +% 0x5404;
    var step: usize = 0;
    while (step < 6) : (step += 1) {
        var step_nat_nodes: [32]u8 = undefined;
        readBytes(node_list, &step_nat_nodes);
        const snap_before = step_nat_nodes;

        rt.bus_write32(out_x_addr, 0x12345678);
        rt.bus_write32(out_y_addr, 0x87654321);
        const n_hit = ai.popClosestUnvisitedAiZoneNodeNative(out_x_addr, out_y_addr);
        const n_x = rt.bus_read32(out_x_addr);
        const n_y = rt.bus_read32(out_y_addr);
        readBytes(node_list, &step_nat_nodes);

        writeBytes(node_list, &snap_before);
        rt.bus_write32(out_x_addr, 0x12345678);
        rt.bus_write32(out_y_addr, 0x87654321);
        const i_hit: u8 = @truncate(runInterp(0x08068DD0, .{ out_x_addr, out_y_addr, 0, 0 }));
        const i_x = rt.bus_read32(out_x_addr);
        const i_y = rt.bus_read32(out_y_addr);
        readBytes(node_list, &int_nodes);

        try std.testing.expectEqual(i_hit, n_hit);
        try std.testing.expectEqual(i_x, n_x);
        try std.testing.expectEqual(i_y, n_y);
        try std.testing.expectEqualSlices(u8, &int_nodes, &step_nat_nodes);
    }

    // 6. buildAiStrategicRoutesForDomain (0x08068B1C)
    // Put a Sea barrier (0x0F) along column x = 4 to split ground routes into 2 components while keeping air unified.
    for (0..10) |yi| {
        setTileFull(ws, 4, @intCast(yi), 0x0F, 1, 0, @intCast(200 + yi));
    }
    setTileFull(ws, 1, 1, 0x08, 1, 0, 11);
    setTileFull(ws, 2, 2, 0x09, 1, 0, 12);
    setTileFull(ws, 6, 2, 0x08, 1, 0, 13);
    setTileFull(ws, 8, 8, 0x10, 1, 0, 14);

    for ([_][2]u32{ .{ 0, 6 }, .{ 1, 16 } }) |cfg| {
        ai.clearAiStrategicRouteHeadersNative();
        var clean_route: [0xC00]u8 = undefined;
        @memset(&clean_route, 0);
        writeBytes(army1_route_base, &clean_route);
        ai.clearAiStrategicRouteHeadersNative();

        ai.buildAiStrategicRoutesForDomainNative(cfg[0], cfg[1]);
        var nat_route: [0xC00]u8 = undefined;
        readBytes(army1_route_base, &nat_route);

        writeBytes(army1_route_base, &clean_route);
        ai.clearAiStrategicRouteHeadersNative();
        _ = runInterp(0x08068B1C, .{ cfg[0], cfg[1], 0, 0 });
        var int_route: [0xC00]u8 = undefined;
        readBytes(army1_route_base, &int_route);
        try std.testing.expectEqualSlices(u8, &int_route, &nat_route);
    }
}

test "oracle 9H.11: AI turn init, profile blending, unit roles & strategic route rebuilder match interpreter" {
    resetWram();
    const ws = seedMapDimensions(10, 10);
    rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);

    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const zone_tbl = rt.bus_read32(types.addr.ai_zone_table_ptr);
    const node_list = ws +% 0x5200;
    rt.bus_write32(types.addr.ai_node_list_ptr, node_list);

    const setTileFull = struct {
        fn t(map_ws: u32, x: u16, y: u16, terrain_and_owner: u8, vis: u8, unit_id: u8, zone: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            const cell = @as(u32, row) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), terrain_and_owner);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_visibility_layer_off, cell), vis);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, cell), unit_id);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.ai_zone_layer_off, cell), zone);
        }
    }.t;

    const writeAiUnit = struct {
        fn w(base: u32, idx: u32, utype: u8, status: u8, x: u8, y: u8, hp_and_ammo: u16, fuel: u8, b9: u8) u32 {
            const p = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(p +% 0, utype);
            rt.bus_write8(p +% 1, status);
            rt.bus_write8(p +% 2, x);
            rt.bus_write8(p +% 3, y);
            rt.bus_write16(p +% 4, hp_and_ammo);
            rt.bus_write8(p +% 6, fuel);
            rt.bus_write8(p +% 9, b9);
            return p;
        }
    }.w;

    // 1. copyAiProfileBytes (0x080684C4) & blendAiProfileWithCoOverlay (0x080683B0)
    const dst_prof = types.addr.ai_profile_base_buf;
    const src_prof = types.addr.ai_profile_table;
    var sentinel_prof: [0x130]u8 = undefined;
    @memset(&sentinel_prof, 0x5A);

    writeBytes(dst_prof, &sentinel_prof);
    ai.copyAiProfileBytesNative(dst_prof, src_prof);
    var nat_prof: [0x130]u8 = undefined;
    readBytes(dst_prof, &nat_prof);

    writeBytes(dst_prof, &sentinel_prof);
    _ = runInterp(0x080684C4, .{ dst_prof, src_prof, 0, 0 });
    var int_prof: [0x130]u8 = undefined;
    readBytes(dst_prof, &int_prof);
    try std.testing.expectEqualSlices(u8, &int_prof, &nat_prof);

    for ([_]u8{ 0, 2, 7 }) |co_id| {
        _ = seedEntity(1, co_id, 0, 0);
        writeBytes(dst_prof, &sentinel_prof);
        ai.blendAiProfileWithCoOverlayNative(dst_prof, 116, 1, 1);
        readBytes(dst_prof, &nat_prof);

        writeBytes(dst_prof, &sentinel_prof);
        _ = runInterp(0x080683B0, .{ dst_prof, 116, 1, 1 });
        readBytes(dst_prof, &int_prof);
        try std.testing.expectEqualSlices(u8, &int_prof, &nat_prof);
    }

    // 2. loadActiveArmyAiProfile (0x0806826C): blended (map 1), direct (map 18), and custom map (0xA4)
    const load_cases = [_]struct { map_id: u8, co_id: u8, flags: u8 }{
        .{ .map_id = 1, .co_id = 2, .flags = 0 },
        .{ .map_id = 18, .co_id = 7, .flags = 0 },
        .{ .map_id = 0xA4, .co_id = 1, .flags = 0 },
        .{ .map_id = 0xA4, .co_id = 3, .flags = 2 },
        .{ .map_id = 0xA4, .co_id = 5, .flags = 4 },
    };
    for (load_cases) |lc| {
        _ = seedEntity(2, lc.co_id, 0, 0);
        rt.bus_write8(types.addr.battle_ui_state +% 2, lc.map_id);
        rt.bus_write8(types.addr.ai_flags_50e4, lc.flags);

        writeBytes(types.addr.ai_profile_base_buf, &sentinel_prof);
        writeBytes(types.addr.ai_profile_active_buf, &sentinel_prof);
        ai.loadActiveArmyAiProfileNative(2);
        var nat_act: [0x130]u8 = undefined;
        readBytes(types.addr.ai_profile_base_buf, &nat_prof);
        readBytes(types.addr.ai_profile_active_buf, &nat_act);

        writeBytes(types.addr.ai_profile_base_buf, &sentinel_prof);
        writeBytes(types.addr.ai_profile_active_buf, &sentinel_prof);
        _ = runInterp(0x0806826C, .{ 2, 0, 0, 0 });
        var int_act: [0x130]u8 = undefined;
        readBytes(types.addr.ai_profile_base_buf, &int_prof);
        readBytes(types.addr.ai_profile_active_buf, &int_act);
        try std.testing.expectEqualSlices(u8, &int_prof, &nat_prof);
        try std.testing.expectEqualSlices(u8, &int_act, &nat_act);
    }

    // 3. clearAiZoneTableDynamicFields (0x08068760)
    var init_zones: [92 * 8]u8 = undefined;
    for (&init_zones, 0..) |*b, i| b.* = @truncate(0x31 +% i);
    writeBytes(zone_tbl, &init_zones);
    ai.clearAiZoneTableDynamicFieldsNative();
    var nat_zones: [92 * 8]u8 = undefined;
    readBytes(zone_tbl, &nat_zones);

    writeBytes(zone_tbl, &init_zones);
    _ = runInterp(0x08068760, .{ 0, 0, 0, 0 });
    var int_zones: [92 * 8]u8 = undefined;
    readBytes(zone_tbl, &int_zones);
    try std.testing.expectEqualSlices(u8, &int_zones, &nat_zones);

    // 4. countEnemyArmiesTotalProperties (0x0806877C)
    for (0..10) |yi| {
        for (0..10) |xi| {
            setTileFull(ws, @intCast(xi), @intCast(yi), 0x01, 1, 0, @intCast((yi * 10 + xi) & 0xFF));
        }
    }
    setTileFull(ws, 1, 1, 0x08 | (1 << 5), 1, 0, 1); // Army 1 City
    setTileFull(ws, 2, 2, 0x08 | (2 << 5), 1, 0, 2); // Army 2 City
    setTileFull(ws, 3, 3, 0x09 | (2 << 5), 1, 0, 3); // Army 2 Base
    setTileFull(ws, 4, 4, 0x08 | (3 << 5), 1, 0, 4); // Army 3 City
    setTileFull(ws, 5, 5, 0x0A | (4 << 5), 1, 0, 5); // Army 4 Airport

    const e1 = seedEntity(1, 0, 0, 0);
    rt.bus_write16(types.addr.active_cursor_state, 1);
    for ([_]u8{ 0b0110, 0b1010, 0b1110, 0b0000 }) |mask| {
        rt.bus_write8(e1 +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")), mask);
        rt.bus_write32(types.addr.ai_zone_quota_cap, 999);
        ai.countEnemyArmiesTotalPropertiesNative();
        const nat_cap = rt.bus_read32(types.addr.ai_zone_quota_cap);

        rt.bus_write32(types.addr.ai_zone_quota_cap, 999);
        _ = runInterp(0x0806877C, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read32(types.addr.ai_zone_quota_cap), nat_cap);
    }

    // 5. evaluateAiUnitSupplyOrRepairRole (0x08068848), clearAiUnitResupplyRoleIfFueled (0x080688CC),
    //    clearAiUnitRepairRoleIfHealthy (0x080688F8), updateActiveArmyAiUnitRoles (0x08068910)
    // Load clean AI profile into ai_profile_active_buf (pointed to by ai_profile_ptr).
    rt.bus_write8(types.addr.battle_ui_state +% 2, 1);
    rt.bus_write8(e1 +% @as(u32, @offsetOf(types.UnitEntity, "co_id")), 0);
    ai.loadActiveArmyAiProfileNative(1);
    rt.bus_write16(types.addr.active_army_unit_base, 0);

    const tank_prof_ptr = rt.bus_read32(types.addr.ai_profile_ptr) +% (6 * 12 + 4);
    const seedRoleUnits = struct {
        fn s(base: u32) void {
            // 0: low HP -> role 2 (hp=10 < threshold)
            _ = writeAiUnit(base, 0, 6, 0, 1, 1, (9 << 7) | 10, 70, 0x00);
            // 1: zero ammo on ammo-using Tank (type 6, max_ammo=9) -> role 1
            _ = writeAiUnit(base, 1, 6, 0, 1, 2, (0 << 7) | 100, 70, 0x08);
            // 2: low fuel -> role 1 (fuel=5 out of 70)
            _ = writeAiUnit(base, 2, 6, 0, 1, 3, (9 << 7) | 100, 5, 0x00);
            // 3: healthy, full ammo/fuel -> stays role 0
            _ = writeAiUnit(base, 3, 6, 0, 1, 4, (9 << 7) | 100, 70, 0x10);
            // 4: role 1, fueled above max_fuel - 5 (66 > 65) -> clears role
            _ = writeAiUnit(base, 4, 6, 0, 2, 1, (9 << 7) | 100, 66, 0x01);
            // 5: role 1, fuel == max_fuel - 5 (65 == 65) -> keeps role 1
            _ = writeAiUnit(base, 5, 6, 0, 2, 2, (9 << 7) | 100, 65, 0x09);
            // 6: role 2, healthy hp=92 (> 0x5B) -> clears role
            _ = writeAiUnit(base, 6, 6, 0, 2, 3, (9 << 7) | 92, 70, 0x02);
            // 7: role 2, hp=91 (== 0x5B) -> keeps role 2
            _ = writeAiUnit(base, 7, 6, 0, 2, 4, (9 << 7) | 91, 70, 0x12);
            // 8: invalid role 5 -> clamped/reset to 0 then evaluated
            _ = writeAiUnit(base, 8, 6, 0, 2, 5, (9 << 7) | 15, 70, 0x15);
            // 9: zero-type slot (empty)
            _ = writeAiUnit(base, 9, 0, 0, 0, 0, 0, 0, 0);
        }
    }.s;

    // Direct single-unit role helper checks
    seedRoleUnits(unit_list);
    rt.bus_write32(types.addr.ai_max_counter_loss_ptr, tank_prof_ptr);
    for ([_]usize{ 0, 1, 2, 3 }) |idx| {
        const up = unit_list +% @as(u32, @intCast(idx * 12));
        ai.evaluateAiUnitSupplyOrRepairRoleNative(up);
        const nat_b9 = rt.bus_read8(up +% 9);
        seedRoleUnits(unit_list);
        _ = runInterp(0x08068848, .{ up, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read8(up +% 9), nat_b9);
        seedRoleUnits(unit_list);
    }

    for ([_]usize{ 4, 5 }) |idx| {
        const up = unit_list +% @as(u32, @intCast(idx * 12));
        ai.clearAiUnitResupplyRoleIfFueledNative(up);
        const nat_b9 = rt.bus_read8(up +% 9);
        seedRoleUnits(unit_list);
        _ = runInterp(0x080688CC, .{ up, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read8(up +% 9), nat_b9);
        seedRoleUnits(unit_list);
    }

    for ([_]usize{ 6, 7 }) |idx| {
        const up = unit_list +% @as(u32, @intCast(idx * 12));
        ai.clearAiUnitRepairRoleIfHealthyNative(up);
        const nat_b9 = rt.bus_read8(up +% 9);
        seedRoleUnits(unit_list);
        _ = runInterp(0x080688F8, .{ up, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read8(up +% 9), nat_b9);
        seedRoleUnits(unit_list);
    }

    // Full army role update pass
    seedRoleUnits(unit_list);
    ai.updateActiveArmyAiUnitRolesNative();
    var nat_units: [10 * 12]u8 = undefined;
    readBytes(unit_list, &nat_units);
    const nat_role_ptr = rt.bus_read32(types.addr.ai_max_counter_loss_ptr);

    seedRoleUnits(unit_list);
    rt.bus_write32(types.addr.ai_max_counter_loss_ptr, 0);
    _ = runInterp(0x08068910, .{ 0, 0, 0, 0 });
    var int_units: [10 * 12]u8 = undefined;
    readBytes(unit_list, &int_units);
    try std.testing.expectEqualSlices(u8, &int_units, &nat_units);
    try std.testing.expectEqual(rt.bus_read32(types.addr.ai_max_counter_loss_ptr), nat_role_ptr);

    // 6. computeAiMapTerrainDomainFlags (0x080689A8)
    for ([_]u8{ 0x01, 0x0F, 0x0A, 0x0B, 0x12 }) |special_tid| {
        for (0..10) |yi| {
            for (0..10) |xi| {
                setTileFull(ws, @intCast(xi), @intCast(yi), 0x01, 1, 0, 0);
            }
        }
        setTileFull(ws, 4, 4, special_tid, 1, 0, 0);
        rt.bus_write8(types.addr.ai_flags_50e4, 0xFF);
        ai.computeAiMapTerrainDomainFlagsNative();
        const nat_df = rt.bus_read8(types.addr.ai_flags_50e4);

        rt.bus_write8(types.addr.ai_flags_50e4, 0xFF);
        _ = runInterp(0x080689A8, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read8(types.addr.ai_flags_50e4), nat_df);
    }

    // 7. clearAiBattleSectorGrid (0x080691A4)
    var init_grid: [0x14A8]u8 = undefined;
    @memset(&init_grid, 0xCC);
    writeBytes(types.addr.ai_battle_sector_grid, &init_grid);
    ai.clearAiBattleSectorGridNative();
    var nat_grid: [0x14A8]u8 = undefined;
    readBytes(types.addr.ai_battle_sector_grid, &nat_grid);

    writeBytes(types.addr.ai_battle_sector_grid, &init_grid);
    _ = runInterp(0x080691A4, .{ 0, 0, 0, 0 });
    var int_grid: [0x14A8]u8 = undefined;
    readBytes(types.addr.ai_battle_sector_grid, &int_grid);
    try std.testing.expectEqualSlices(u8, &int_grid, &nat_grid);

    // 8. prepareAiTurnPropertyInfluenceAndFlags (0x08068A54) & initAiTurnState (0x08068368)
    setTileFull(ws, 1, 1, 0x08 | (2 << 5), 1, 0, 1);
    setTileFull(ws, 7, 7, 0x0A | (0 << 5), 1, 0, 2);
    const init_z_entries = [_][3]u8{
        .{ 0x08, 1, 1 },
        .{ 0x0A, 7, 7 },
        .{ 0xFF, 0, 0 },
    };
    for (init_z_entries, 0..) |ze, i| {
        const zp = zone_tbl +% @as(u32, @intCast(i << 3));
        rt.bus_write8(zp +% 0, ze[0]);
        rt.bus_write8(zp +% 1, ze[1]);
        rt.bus_write8(zp +% 2, ze[2]);
        rt.bus_write8(zp +% 3, 0x77);
        rt.bus_write8(zp +% 4, 0x88);
        rt.bus_write8(zp +% 5, 0x99);
    }
    var assigned_flags: [64]u8 = undefined;
    @memset(&assigned_flags, 0x55);
    writeBytes(types.addr.ai_unit_assigned_flags, &assigned_flags);
    ai.prepareAiTurnPropertyInfluenceAndFlagsNative();
    var nat_prep_supply: [100]u8 = undefined;
    for (0..10) |yi| {
        const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
        for (0..10) |xi| {
            nat_prep_supply[yi * 10 + xi] = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_supply_layer_off, @as(u32, row) +% @as(u32, @intCast(xi))));
        }
    }
    var nat_assigned: [64]u8 = undefined;
    readBytes(types.addr.ai_unit_assigned_flags, &nat_assigned);

    writeBytes(types.addr.ai_unit_assigned_flags, &assigned_flags);
    _ = runInterp(0x08068A54, .{ 0, 0, 0, 0 });
    var int_assigned: [64]u8 = undefined;
    readBytes(types.addr.ai_unit_assigned_flags, &int_assigned);
    try std.testing.expectEqualSlices(u8, &int_assigned, &nat_assigned);
    for (0..10) |yi| {
        const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
        for (0..10) |xi| {
            const iv = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_supply_layer_off, @as(u32, row) +% @as(u32, @intCast(xi))));
            try std.testing.expectEqual(iv, nat_prep_supply[yi * 10 + xi]);
        }
    }

    // Full initAiTurnState (0x08068368)
    seedRoleUnits(unit_list);
    writeBytes(zone_tbl, &init_zones);
    for (init_z_entries, 0..) |ze, i| {
        const zp = zone_tbl +% @as(u32, @intCast(i << 3));
        rt.bus_write8(zp +% 0, ze[0]);
        rt.bus_write8(zp +% 1, ze[1]);
        rt.bus_write8(zp +% 2, ze[2]);
    }
    writeBytes(types.addr.ai_battle_sector_grid, &init_grid);
    rt.bus_write16(types.addr.ai_state_51b0, 99);
    rt.bus_write32(types.addr.ai_co_power_counter, 777);
    rt.bus_write8(types.addr.ai_turn_flag_48c4, 1);
    ai.initAiTurnStateNative();
    readBytes(types.addr.ai_profile_active_buf, &nat_prof);
    readBytes(types.addr.ai_battle_sector_grid, &nat_grid);
    readBytes(unit_list, &nat_units);
    const nat_state51b0 = rt.bus_read16(types.addr.ai_state_51b0);
    const nat_pow_cnt = rt.bus_read32(types.addr.ai_co_power_counter);
    const nat_flag48c4 = rt.bus_read8(types.addr.ai_turn_flag_48c4);
    const nat_init_cap = rt.bus_read32(types.addr.ai_zone_quota_cap);

    seedRoleUnits(unit_list);
    writeBytes(zone_tbl, &init_zones);
    for (init_z_entries, 0..) |ze, i| {
        const zp = zone_tbl +% @as(u32, @intCast(i << 3));
        rt.bus_write8(zp +% 0, ze[0]);
        rt.bus_write8(zp +% 1, ze[1]);
        rt.bus_write8(zp +% 2, ze[2]);
    }
    writeBytes(types.addr.ai_battle_sector_grid, &init_grid);
    rt.bus_write16(types.addr.ai_state_51b0, 99);
    rt.bus_write32(types.addr.ai_co_power_counter, 777);
    rt.bus_write8(types.addr.ai_turn_flag_48c4, 1);
    _ = runInterp(0x08068368, .{ 0, 0, 0, 0 });
    readBytes(types.addr.ai_profile_active_buf, &int_prof);
    readBytes(types.addr.ai_battle_sector_grid, &int_grid);
    readBytes(unit_list, &int_units);
    try std.testing.expectEqualSlices(u8, &int_prof, &nat_prof);
    try std.testing.expectEqualSlices(u8, &int_grid, &nat_grid);
    try std.testing.expectEqualSlices(u8, &int_units, &nat_units);
    try std.testing.expectEqual(rt.bus_read16(types.addr.ai_state_51b0), nat_state51b0);
    try std.testing.expectEqual(rt.bus_read32(types.addr.ai_co_power_counter), nat_pow_cnt);
    try std.testing.expectEqual(rt.bus_read8(types.addr.ai_turn_flag_48c4), nat_flag48c4);
    try std.testing.expectEqual(rt.bus_read32(types.addr.ai_zone_quota_cap), nat_init_cap);

    // 9. buildAiStrategicRoutesForActiveArmy (0x08068ABC) & rebuildAllArmiesAiStrategicRoutes (0x08068A64)
    const e1a = seedEntity(1, 0, 0, 0);
    rt.bus_write8(e1a +% @as(u32, @offsetOf(types.UnitEntity, "controller_type")), 1);
    rt.bus_write16(e1a +% @as(u32, @offsetOf(types.UnitEntity, "defeated_flag")), 0);
    rt.bus_write8(e1a +% @as(u32, @offsetOf(types.UnitEntity, "hq_x")), 2);
    rt.bus_write8(e1a +% @as(u32, @offsetOf(types.UnitEntity, "hq_y")), 2);

    const e2a = seedEntity(2, 1, 0, 0);
    rt.bus_write8(e2a +% @as(u32, @offsetOf(types.UnitEntity, "controller_type")), 1);
    rt.bus_write16(e2a +% @as(u32, @offsetOf(types.UnitEntity, "defeated_flag")), 0);
    rt.bus_write8(e2a +% @as(u32, @offsetOf(types.UnitEntity, "hq_x")), 8);
    rt.bus_write8(e2a +% @as(u32, @offsetOf(types.UnitEntity, "hq_y")), 8);

    // Army 3 alive without HQ -> skipped
    const e3a = seedEntity(3, 2, 0, 0);
    rt.bus_write8(e3a +% @as(u32, @offsetOf(types.UnitEntity, "controller_type")), 1);
    rt.bus_write16(e3a +% @as(u32, @offsetOf(types.UnitEntity, "defeated_flag")), 0);
    rt.bus_write8(e3a +% @as(u32, @offsetOf(types.UnitEntity, "hq_x")), 0x80);

    // Army 4 dead -> skipped
    const e4a = seedEntity(4, 3, 0, 0);
    rt.bus_write8(e4a +% @as(u32, @offsetOf(types.UnitEntity, "controller_type")), 0);

    const all_routes_base = types.addr.ai_strategic_route_table;
    var empty_routes: [12 * 0x400]u8 = undefined;
    @memset(&empty_routes, 0);

    // Direct 0x08068ABC for army 1
    rt.bus_write16(types.addr.active_cursor_state, 1);
    writeBytes(all_routes_base, &empty_routes);
    ai.buildAiStrategicRoutesForActiveArmyNative();
    var nat_all_routes: [12 * 0x400]u8 = undefined;
    readBytes(all_routes_base, &nat_all_routes);

    writeBytes(all_routes_base, &empty_routes);
    _ = runInterp(0x08068ABC, .{ 0, 0, 0, 0 });
    var int_all_routes: [12 * 0x400]u8 = undefined;
    readBytes(all_routes_base, &int_all_routes);
    try std.testing.expectEqualSlices(u8, &int_all_routes, &nat_all_routes);

    // 0x08068A64 early return (bit 1 clear) then full rebuild (bit 1 set)
    rt.bus_write8(types.addr.ai_flags_50e4, 0);
    rt.bus_write16(types.addr.active_cursor_state, 2);
    rt.bus_write16(types.addr.active_army_slot_4870, 99);
    writeBytes(all_routes_base, &empty_routes);
    ai.rebuildAllArmiesAiStrategicRoutesNative();
    try std.testing.expectEqual(@as(u16, 2), rt.bus_read16(types.addr.active_cursor_state));
    try std.testing.expectEqual(@as(u16, 99), rt.bus_read16(types.addr.active_army_slot_4870));

    _ = runInterp(0x08068A64, .{ 0, 0, 0, 0 });
    readBytes(all_routes_base, &int_all_routes);
    try std.testing.expectEqualSlices(u8, &empty_routes, &int_all_routes);
    try std.testing.expectEqual(@as(u16, 99), rt.bus_read16(types.addr.active_army_slot_4870));

    rt.bus_write8(types.addr.ai_flags_50e4, 2);
    rt.bus_write16(types.addr.active_cursor_state, 2);
    rt.bus_write16(types.addr.active_army_slot_4870, 99);
    writeBytes(all_routes_base, &empty_routes);
    ai.rebuildAllArmiesAiStrategicRoutesNative();
    readBytes(all_routes_base, &nat_all_routes);
    const nat_reb_cur = rt.bus_read16(types.addr.active_cursor_state);
    const nat_reb_4870 = rt.bus_read16(types.addr.active_army_slot_4870);

    rt.bus_write16(types.addr.active_cursor_state, 2);
    rt.bus_write16(types.addr.active_army_slot_4870, 99);
    writeBytes(all_routes_base, &empty_routes);
    _ = runInterp(0x08068A64, .{ 0, 0, 0, 0 });
    readBytes(all_routes_base, &int_all_routes);
    try std.testing.expectEqualSlices(u8, &int_all_routes, &nat_all_routes);
    try std.testing.expectEqual(rt.bus_read16(types.addr.active_cursor_state), nat_reb_cur);
    try std.testing.expectEqual(rt.bus_read16(types.addr.active_army_slot_4870), nat_reb_4870);
}

test "oracle 9H.12: AI battle sector grid & active unit attackable grid match interpreter" {
    resetWram();
    const ws = seedMapDimensions(20, 16);
    rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);

    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);

    const setTileOv = struct {
        fn t(map_ws: u32, x: u16, y: u16, ov: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            const cell = @as(u32, row) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), ov);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_visibility_layer_off, cell), 1);
        }
    }.t;

    const writeUnit = struct {
        fn w(base: u32, idx: u32, utype: u8, x: u8, y: u8, hp: u8) u32 {
            const p = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(p +% 0, utype);
            rt.bus_write8(p +% 1, 0);
            rt.bus_write8(p +% 2, x);
            rt.bus_write8(p +% 3, y);
            rt.bus_write16(p +% 4, hp);
            return p;
        }
    }.w;

    const e1 = seedEntity(1, 0, 0, 0);
    rt.bus_write8(e1 +% @as(u32, @offsetOf(types.UnitEntity, "team_id")), 1);
    rt.bus_write8(e1 +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")), 0b0010);

    const e2 = seedEntity(2, 1, 0, 0);
    rt.bus_write8(e2 +% @as(u32, @offsetOf(types.UnitEntity, "team_id")), 2);
    rt.bus_write8(e2 +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")), 0b0001);

    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write16(types.addr.active_army_unit_base, 0);

    // Clear 20x16 map to Plains (0x01).
    for (0..16) |yi| {
        for (0..20) |xi| {
            setTileOv(ws, @intCast(xi), @intCast(yi), 0x01);
        }
    }

    // Seed capturable properties across multiple 4x4 sectors:
    // Sector (0,0): (1,1) allied, (2,1) allied, (1,2) neutral -> allied majority (2/3)
    setTileOv(ws, 1, 1, 0x08 | (1 << 5));
    setTileOv(ws, 2, 1, 0x09 | (1 << 5));
    setTileOv(ws, 1, 2, 0x08);
    // Sector (1,0): (5,1) enemy, (6,1) enemy, (5,2) allied -> enemy majority (2/3)
    setTileOv(ws, 5, 1, 0x08 | (2 << 5));
    setTileOv(ws, 6, 1, 0x10 | (2 << 5));
    setTileOv(ws, 5, 2, 0x08 | (1 << 5));
    // Sector (2,1): (9,5) allied, (10,5) enemy -> tie (allied == enemy == 1)
    setTileOv(ws, 9, 5, 0x08 | (1 << 5));
    setTileOv(ws, 10, 5, 0x08 | (2 << 5));
    // Sector (3,2): (13,9) neutral, (14,9) neutral -> neutral-only (allied == enemy == 0)
    setTileOv(ws, 13, 9, 0x08);
    setTileOv(ws, 14, 9, 0x0B);
    // Sector (4,3): (17,13) 1 allied out of 1 (100% -> high pct)
    setTileOv(ws, 17, 13, 0x10 | (1 << 5));

    // 1. scoreAiBattleSectorProperties (0x0806959C)
    ai.clearAiBattleSectorGridNative();
    ai.scoreAiBattleSectorPropertiesNative();
    var nat_grid: [0x14A0]u8 = undefined;
    readBytes(types.addr.ai_battle_sector_grid, &nat_grid);

    ai.clearAiBattleSectorGridNative();
    _ = runInterp(0x0806959C, .{ 0, 0, 0, 0 });
    var int_grid: [0x14A0]u8 = undefined;
    readBytes(types.addr.ai_battle_sector_grid, &int_grid);
    try std.testing.expectEqualSlices(u8, &int_grid, &nat_grid);

    // 2. accumulateAiSectorUnitThreat (0x080691FC)
    // Army 1 units covering multiple move domains & borders
    _ = writeUnit(unit_list, 1, 1, 2, 2, 100); // Infantry (move_dom 1) at sector (0,0)
    _ = writeUnit(unit_list, 2, 6, 12, 8, 85); // Tank (move_dom 4, direct) at sector (3,2)
    _ = writeUnit(unit_list, 3, 16, 44, 36, 90); // Fighter (move_dom 16, direct) at corner sector (11,9)
    _ = writeUnit(unit_list, 4, 10, 0, 36, 75); // Artillery (move_dom 2, indirect) at corner sector (0,9)
    // Army 2 (enemy) units
    _ = writeUnit(unit_list, 65, 11, 8, 4, 100); // Rockets (move_dom 2, indirect) at sector (2,1)
    _ = writeUnit(unit_list, 66, 14, 44, 0, 80); // Battleship (move_dom 32, indirect) at corner sector (11,0)
    _ = writeUnit(unit_list, 67, 7, 16, 12, 95); // MdTank (move_dom 4, direct) at sector (4,3)

    for ([_]u8{ 0, 1 }) |co_on| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_on);
        for ([_]u8{ 0, 1, 2 }) |co_id| {
            rt.bus_write8(e1 +% @as(u32, @offsetOf(types.UnitEntity, "co_id")), co_id);
            for ([_]u8{ 0, 1 }) |pwr| {
                rt.bus_write8(e1 +% @as(u32, @offsetOf(types.UnitEntity, "active_flag")), pwr);
                for ([_]u8{ 0, 1, 2 }) |mode| {
                    ai.clearAiBattleSectorGridNative();
                    ai.accumulateAiSectorUnitThreatNative(mode);
                    readBytes(types.addr.ai_battle_sector_grid, &nat_grid);

                    ai.clearAiBattleSectorGridNative();
                    _ = runInterp(0x080691FC, .{ mode, 0, 0, 0 });
                    readBytes(types.addr.ai_battle_sector_grid, &int_grid);
                    try std.testing.expectEqualSlices(u8, &int_grid, &nat_grid);
                }
            }
        }
    }

    // 3. rebuildAiBattleSectorGrid (0x08069730)
    for ([_]u8{ 0, 1 }) |mode| {
        ai.clearAiBattleSectorGridNative();
        ai.rebuildAiBattleSectorGridNative(mode);
        readBytes(types.addr.ai_battle_sector_grid, &nat_grid);

        ai.clearAiBattleSectorGridNative();
        _ = runInterp(0x08069730, .{ mode, 0, 0, 0 });
        readBytes(types.addr.ai_battle_sector_grid, &int_grid);
        try std.testing.expectEqualSlices(u8, &int_grid, &nat_grid);
    }

    // 4. buildActiveUnitAttackableGrid (0x0805F71C)
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
    const atk_units = [_]u8{ 5, 6, 10 }; // APC (unarmed -> 0 early), Tank (direct -> 0), Artillery (indirect -> 1)
    for (atk_units) |utype| {
        const up = writeUnit(unit_list, 10, utype, 7, 7, 100);
        rt.bus_write32(types.addr.active_unit_ptr, up);

        ai.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_reach_layer_off, 0xEE);
        const nat_ret = ai.buildActiveUnitAttackableGridNative();
        var nat_reach: [20 * 16]u8 = undefined;
        for (0..16) |yi| {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
            for (0..20) |xi| {
                nat_reach[yi * 20 + xi] = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_reach_layer_off, @as(u32, row) +% @as(u32, @intCast(xi))));
            }
        }

        ai.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_reach_layer_off, 0xEE);
        const int_ret: u8 = @truncate(runInterp(0x0805F71C, .{ 0, 0, 0, 0 }));
        try std.testing.expectEqual(int_ret, nat_ret);
        for (0..16) |yi| {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
            for (0..20) |xi| {
                const iv = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_reach_layer_off, @as(u32, row) +% @as(u32, @intCast(xi))));
                try std.testing.expectEqual(iv, nat_reach[yi * 20 + xi]);
            }
        }
    }
}

test "oracle 9H.13: path reconstruction, nibble packing & AI action commit/cover/retreat match interpreter" {
    resetWram();
    const ws = seedMapDimensions(10, 10);
    rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, 0);

    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);

    const seedAiJmpBuf = struct {
        fn s() void {
            rt.bus_write32(types.addr.ai_jmp_buf +% 9 * 4, 0x0300_7F00);
            rt.bus_write32(types.addr.ai_jmp_buf +% 10 * 4, 0xDEAD_0001);
        }
    }.s;

    const setTileFull = struct {
        fn t(map_ws: u32, x: u16, y: u16, ov: u8, uid: u8, threat: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            const cell = @as(u32, row) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), ov);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_visibility_layer_off, cell), 1);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, cell), uid);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.ai_threat_layer_off, cell), threat);
        }
    }.t;

    const writeUnit = struct {
        fn w(base: u32, idx: u32, utype: u8, status: u8, x: u8, y: u8, fuel: u8) u32 {
            const p = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(p +% 0, utype);
            rt.bus_write8(p +% 1, status);
            rt.bus_write8(p +% 2, x);
            rt.bus_write8(p +% 3, y);
            rt.bus_write16(p +% 4, 100);
            rt.bus_write8(p +% 6, fuel);
            return p;
        }
    }.w;

    const e1 = seedEntity(1, 0, 0, 0);
    rt.bus_write8(e1 +% @as(u32, @offsetOf(types.UnitEntity, "team_id")), 1);
    rt.bus_write8(e1 +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")), 0b0010);

    const e2 = seedEntity(2, 1, 0, 0);
    rt.bus_write8(e2 +% @as(u32, @offsetOf(types.UnitEntity, "team_id")), 2);
    rt.bus_write8(e2 +% @as(u32, @offsetOf(types.UnitEntity, "team_bit")), 0b0001);

    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, 0);

    for (0..10) |yi| {
        for (0..10) |xi| {
            setTileFull(ws, @intCast(xi), @intCast(yi), 0x01, 0, 0);
        }
    }

    // 1. packPathDirectionsToNibbles (0x08034850)
    const src_steps = [_]u8{ 0, 1, 2, 3, 4, 0xF3, 0x12, 0x00, 0xA1, 0xB2, 0x04, 0x01 };
    const dst_pack_addr = ws +% 0x5500;
    const src_pack_addr = ws +% 0x54E0;
    writeBytes(src_pack_addr, &src_steps);
    const init_pack: [8]u8 = @splat(0x77);
    writeBytes(dst_pack_addr, &init_pack);
    pathfinding.packPathDirectionsToNibblesNative(src_pack_addr, dst_pack_addr);
    var nat_pack: [8]u8 = undefined;
    readBytes(dst_pack_addr, &nat_pack);

    writeBytes(dst_pack_addr, &init_pack);
    _ = runInterp(0x08034850, .{ src_pack_addr, dst_pack_addr, 0, 0 });
    var int_pack: [8]u8 = undefined;
    readBytes(dst_pack_addr, &int_pack);
    try std.testing.expectEqualSlices(u8, &int_pack, &nat_pack);

    // 2. reconstructShortestPath (0x0801DC38)
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
    const u_tank = writeUnit(unit_list, 1, 6, 0, 2, 2, 70);
    rt.bus_write32(types.addr.active_unit_ptr, u_tank);
    rt.bus_write8(types.addr.selected_unit_idx, 1);
    rt.bus_write16(types.addr.unit_move_origin, 2);
    rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
    pathfinding.computeUnitReachableTilesNative(u_tank);

    for ([_]u32{ 0x1234_5678, 0x8765_4321 }) |seed_val| {
        for ([_][2]i32{ .{ 2, 2 }, .{ 5, 2 }, .{ 4, 4 }, .{ 3, 5 } }) |dest| {
            const buf_zero: [16]u8 = @splat(0xEE);
            writeBytes(types.addr.path_step_buf, &buf_zero);
            rt.bus_write32(types.addr.rng_seed, seed_val);
            pathfinding.reconstructShortestPathNative(dest[0], dest[1], types.addr.path_step_buf);
            var nat_steps: [16]u8 = undefined;
            readBytes(types.addr.path_step_buf, &nat_steps);
            const nat_fuel = rt.bus_read8(types.addr.move_fuel_cost);
            const nat_rng = rt.bus_read32(types.addr.rng_seed);

            writeBytes(types.addr.path_step_buf, &buf_zero);
            rt.bus_write32(types.addr.rng_seed, seed_val);
            _ = runInterp(0x0801DC38, .{ @bitCast(dest[0]), @bitCast(dest[1]), types.addr.path_step_buf, 0 });
            var int_steps: [16]u8 = undefined;
            readBytes(types.addr.path_step_buf, &int_steps);
            try std.testing.expectEqualSlices(u8, &int_steps, &nat_steps);
            try std.testing.expectEqual(rt.bus_read8(types.addr.move_fuel_cost), nat_fuel);
            try std.testing.expectEqual(rt.bus_read32(types.addr.rng_seed), nat_rng);
        }
    }

    // 3. commitAiUnitAction (0x080644D8)
    const scratch_sentinel: [20]u8 = @splat(0xCC);
    const commit_cases = [_]struct { dx: u16, dy: u16, act: u8, pa: u8, pb: u8 }{
        .{ .dx = 4, .dy = 2, .act = 2, .pa = 0, .pb = 0 }, // move + wait
        .{ .dx = 2, .dy = 2, .act = 2, .pa = 0, .pb = 0 }, // same-tile wait (no-op on scratch)
        .{ .dx = 2, .dy = 2, .act = 3, .pa = 65, .pb = 7 }, // same-tile attack (writes scratch)
    };
    for (commit_cases) |cc| {
        writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0xCAFE_BABE);
        ai.commitAiUnitActionNative(cc.dx, cc.dy, cc.act, cc.pa, cc.pb);
        var nat_scr: [20]u8 = undefined;
        readBytes(types.addr.ai_scratch_50f0, &nat_scr);
        const nat_rng = rt.bus_read32(types.addr.rng_seed);

        seedAiJmpBuf();
        writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0xCAFE_BABE);
        const jr = runInterpStack(0x080644D8, .{ cc.dx, cc.dy, cc.act, cc.pa }, &.{cc.pb});
        try std.testing.expectEqual(@as(u32, 1), jr);
        var int_scr: [20]u8 = undefined;
        readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
        try std.testing.expectEqual(rt.bus_read32(types.addr.rng_seed), nat_rng);
    }

    // Submarine dive/surface cases on Sea map (0x0F)
    for (0..10) |yi| {
        for (0..10) |xi| {
            setTileFull(ws, @intCast(xi), @intCast(yi), 0x0F, 0, 0);
        }
    }
    for ([_]u8{ 0x00, 0x20 }) |sub_status| {
        for ([_]bool{ false, true }) |has_enemy| {
            const u_sub = writeUnit(unit_list, 3, 0x18, sub_status, 2, 2, 60);
            rt.bus_write32(types.addr.active_unit_ptr, u_sub);
            rt.bus_write8(types.addr.selected_unit_idx, 3);
            setTileFull(ws, 2, 2, 0x0F, 3, 0);
            if (has_enemy) {
                _ = writeUnit(unit_list, 65, 14, 0, 5, 2, 99);
                setTileFull(ws, 5, 2, 0x0F, 65, 0);
            } else {
                _ = writeUnit(unit_list, 65, 0, 0, 5, 2, 0);
                setTileFull(ws, 5, 2, 0x0F, 0, 0);
            }

            writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
            rt.bus_write32(types.addr.rng_seed, 0x1122_3344);
            ai.commitAiUnitActionNative(3, 2, 2, 0, 0);
            var nat_scr: [20]u8 = undefined;
            readBytes(types.addr.ai_scratch_50f0, &nat_scr);

            seedAiJmpBuf();
            writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
            rt.bus_write32(types.addr.rng_seed, 0x1122_3344);
            const jr = runInterpStack(0x080644D8, .{ 3, 2, 2, 0 }, &.{0});
            try std.testing.expectEqual(@as(u32, 1), jr);
            var int_scr: [20]u8 = undefined;
            readBytes(types.addr.ai_scratch_50f0, &int_scr);
            try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
        }
    }

    // Reset back to Plains (0x01)
    for (0..10) |yi| {
        for (0..10) |xi| {
            setTileFull(ws, @intCast(xi), @intCast(yi), 0x01, 0, 0);
        }
    }

    // 4. pickBestCoverStopTileAndWait (0x08066248)
    // Case A: current tile is stoppable -> early exit
    _ = writeUnit(unit_list, 1, 6, 0, 2, 2, 70);
    rt.bus_write32(types.addr.active_unit_ptr, unit_list +% 12);
    rt.bus_write8(types.addr.selected_unit_idx, 1);
    writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
    ai.pickBestCoverStopTileAndWaitNative();
    var nat_scr: [20]u8 = undefined;
    readBytes(types.addr.ai_scratch_50f0, &nat_scr);
    try std.testing.expectEqualSlices(u8, &scratch_sentinel, &nat_scr);

    seedAiJmpBuf();
    writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
    _ = runInterp(0x08066248, .{ 0, 0, 0, 0 });
    var int_scr: [20]u8 = undefined;
    readBytes(types.addr.ai_scratch_50f0, &int_scr);
    try std.testing.expectEqualSlices(u8, &scratch_sentinel, &int_scr);

    // Case B: current tile occupied by allied unit -> picks highest defense reachable tile (Forest 0x04 / City 0x08)
    _ = writeUnit(unit_list, 2, 0, 0, 2, 2, 99);
    setTileFull(ws, 2, 2, 0x01, 2, 0);
    setTileFull(ws, 3, 2, 0x04, 0, 0); // Forest
    setTileFull(ws, 4, 2, 0x08, 0, 0); // City
    for ([_]u8{ 6, 16 }) |utype| { // Ground Tank vs Air Fighter
        const ua = writeUnit(unit_list, 1, utype, 0, 2, 2, 70);
        rt.bus_write32(types.addr.active_unit_ptr, ua);
        writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x5566_7788);
        ai.pickBestCoverStopTileAndWaitNative();
        readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        seedAiJmpBuf();
        writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x5566_7788);
        const jr = runInterp(0x08066248, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(@as(u32, 1), jr);
        readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 5. retreatFromDangerOrPickCover (0x0806636C)
    setTileFull(ws, 2, 2, 0x01, 0, 0);
    const u_ret = writeUnit(unit_list, 1, 6, 0, 2, 2, 70);
    rt.bus_write32(types.addr.active_unit_ptr, u_ret);
    rt.bus_write8(types.addr.selected_unit_idx, 1);

    // Case A: not threatened -> false, scratch untouched
    rt.bus_write8(types.addr.ai_flags_5008, 1);
    writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
    try std.testing.expect(!ai.retreatFromDangerOrPickCoverNative());
    _ = runInterp(0x0806636C, .{ 0, 0, 0, 0 });
    readBytes(types.addr.ai_scratch_50f0, &int_scr);
    try std.testing.expectEqualSlices(u8, &scratch_sentinel, &int_scr);

    // Case B: threatened at (2,2), safe tiles exist -> retreats to closest safe tile (Pass 1)
    for (0..10) |yi| {
        for (0..10) |xi| {
            const threat: u8 = if (xi <= 3 and yi <= 3) 0xFF else 0;
            setTileFull(ws, @intCast(xi), @intCast(yi), 0x01, 0, threat);
        }
    }
    writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
    rt.bus_write32(types.addr.rng_seed, 0x1357_2468);
    try std.testing.expect(ai.retreatFromDangerOrPickCoverNative());
    readBytes(types.addr.ai_scratch_50f0, &nat_scr);

    seedAiJmpBuf();
    writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
    rt.bus_write32(types.addr.rng_seed, 0x1357_2468);
    const jr_b = runInterp(0x0806636C, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(@as(u32, 1), jr_b);
    readBytes(types.addr.ai_scratch_50f0, &int_scr);
    try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

    // Case C: all threatened -> falls back to Pass 2 best cover when ai_flags_5008 & 2 == 0
    for (0..10) |yi| {
        for (0..10) |xi| {
            const ov: u8 = if (xi == 3 and yi == 2) 0x04 else 0x01; // Forest cover at (3, 2)
            setTileFull(ws, @intCast(xi), @intCast(yi), ov, 0, 0xFF);
        }
    }
    rt.bus_write8(types.addr.ai_flags_5008, 1);
    writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
    rt.bus_write32(types.addr.rng_seed, 0x2468_1357);
    try std.testing.expect(ai.retreatFromDangerOrPickCoverNative());
    readBytes(types.addr.ai_scratch_50f0, &nat_scr);

    seedAiJmpBuf();
    writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
    rt.bus_write32(types.addr.rng_seed, 0x2468_1357);
    const jr_c = runInterp(0x0806636C, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(@as(u32, 1), jr_c);
    readBytes(types.addr.ai_scratch_50f0, &int_scr);
    try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

    // Case D: all threatened & ai_flags_5008 & 2 != 0 -> returns false without committing
    rt.bus_write8(types.addr.ai_flags_5008, 3);
    writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
    try std.testing.expect(!ai.retreatFromDangerOrPickCoverNative());
    _ = runInterp(0x0806636C, .{ 0, 0, 0, 0 });
    readBytes(types.addr.ai_scratch_50f0, &int_scr);
    try std.testing.expectEqualSlices(u8, &scratch_sentinel, &int_scr);

    // Case E: full danger-map rebuild (ai_flags_5008 == 0) with live enemy unit at (4, 2)
    for (0..10) |yi| {
        for (0..10) |xi| {
            setTileFull(ws, @intCast(xi), @intCast(yi), 0x01, 0, 0);
        }
    }
    _ = writeUnit(unit_list, 65, 6, 0, 4, 2, 70);
    setTileFull(ws, 4, 2, 0x01, 65, 0);

    rt.bus_write8(types.addr.ai_flags_5008, 0);
    writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
    rt.bus_write32(types.addr.rng_seed, 0x9988_7766);
    const nat_e = ai.retreatFromDangerOrPickCoverNative();
    readBytes(types.addr.ai_scratch_50f0, &nat_scr);

    seedAiJmpBuf();
    rt.bus_write8(types.addr.ai_flags_5008, 0);
    writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
    rt.bus_write32(types.addr.rng_seed, 0x9988_7766);
    const jr_e = runInterp(0x0806636C, .{ 0, 0, 0, 0 });
    if (nat_e) try std.testing.expectEqual(@as(u32, 1), jr_e);
    readBytes(types.addr.ai_scratch_50f0, &int_scr);
    try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
}

test {
    _ = @import("oracle_ai_test.zig");
}
