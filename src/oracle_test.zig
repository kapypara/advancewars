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
const state = game.state;
const ui = game.ui;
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

// ---------------------------------------------------------------------------
// Phase 9I.1 Batch 1 — CO Power Effects & Pathfinding Attack-Range Targeting
// ---------------------------------------------------------------------------

test "oracle 9I.1b1: CO Power leaf predicates, area damage, and fade procs" {
    resetWram();
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const uptr = unit_list +% 2 *% @as(u32, types.unit_record_stride);

    // 1. All 4 CO Power leaf predicates (0x0801C1CC, 0x0801C1FC, 0x0801C224, 0x0801C240)
    const unit_types = [_]u8{ 0, 1, 2, 3, 6, 10, 11, 15, 16, 21, 24 };
    const statuses = [_]u8{ 0x00, 0x01, 0x08, 0x09 };
    for (unit_types) |utype| {
        for (statuses) |st| {
            rt.bus_write8(uptr, utype);
            rt.bus_write8(uptr +% @offsetOf(types.UnitRecord, "status"), st);

            try std.testing.expectEqual(
                runInterp(0x0801C1CC, .{ uptr, 0, 0, 0 }) != 0,
                co.isCoPowerDirectCombatUnitNative(uptr),
            );
            try std.testing.expectEqual(
                runInterp(0x0801C1FC, .{ uptr, 0, 0, 0 }) != 0,
                co.isCoPowerIndirectUnitNative(uptr),
            );
            try std.testing.expectEqual(
                runInterp(0x0801C224, .{ uptr, 0, 0, 0 }) != 0,
                co.isCoPowerFootUnitNative(uptr),
            );
            try std.testing.expectEqual(
                runInterp(0x0801C240, .{ uptr, 0, 0, 0 }) != 0,
                co.isCoPowerActedNonFootUnitNative(uptr),
            );
        }
    }

    // 2. applyAreaDamageAtTile (0x0801C94C)
    const ws = seedMapDimensions(8, 6);
    const area_cases = [_]struct {
        x: i32,
        y: i32,
        dmg: i32,
        occ: u8,
        utype: u8,
        status: u8,
        init_hp: u8,
    }{
        .{ .x = 3, .y = 2, .dmg = 20, .occ = 5, .utype = 6, .status = 0x00, .init_hp = 55 }, // normal: 55 -> 35
        .{ .x = 3, .y = 2, .dmg = 20, .occ = 5, .utype = 6, .status = 0x00, .init_hp = 15 }, // clamp to 1
        .{ .x = 3, .y = 2, .dmg = 10, .occ = 5, .utype = 6, .status = 0x00, .init_hp = 10 }, // exact boundary -> clamp to 1
        .{ .x = 4, .y = 3, .dmg = 20, .occ = 6, .utype = 6, .status = 0x00, .init_hp = 0x80 | 55 }, // 0x80 flag preserve -> 0x80 | 35
        .{ .x = 4, .y = 3, .dmg = 90, .occ = 6, .utype = 6, .status = 0x00, .init_hp = 0x80 | 55 }, // 0x80 + 1 HP clamp -> 0x81
        .{ .x = 2, .y = 1, .dmg = 20, .occ = 7, .utype = 6, .status = types.UnitRecord.status_carried_mask, .init_hp = 70 }, // carried skip
        .{ .x = 1, .y = 1, .dmg = 20, .occ = 0, .utype = 0, .status = 0x00, .init_hp = 70 }, // empty occupancy skip
        .{ .x = -1, .y = 2, .dmg = 20, .occ = 5, .utype = 6, .status = 0x00, .init_hp = 70 }, // x < 0 oob
        .{ .x = 2, .y = -1, .dmg = 20, .occ = 5, .utype = 6, .status = 0x00, .init_hp = 70 }, // y < 0 oob
        .{ .x = 8, .y = 2, .dmg = 20, .occ = 5, .utype = 6, .status = 0x00, .init_hp = 70 }, // x >= width oob
        .{ .x = 2, .y = 6, .dmg = 20, .occ = 5, .utype = 6, .status = 0x00, .init_hp = 70 }, // y >= height oob
    };
    for (area_cases) |c| {
        const seedArea = struct {
            fn f(map_ws: u32, ulist: u32, tc: @TypeOf(c)) u32 {
                if (tc.x >= 0 and tc.y >= 0 and tc.x < 8 and tc.y < 6) {
                    const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, @intCast(tc.y)));
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_occupancy_layer_off, @as(u32, row) +% @as(u32, @intCast(tc.x))), tc.occ);
                }
                const target_idx: u32 = if (tc.occ != 0) tc.occ else 5;
                const up = ulist +% target_idx *% @as(u32, types.unit_record_stride);
                rt.bus_write8(up, tc.utype);
                rt.bus_write8(up +% @offsetOf(types.UnitRecord, "status"), tc.status);
                rt.bus_write8(up +% @offsetOf(types.UnitRecord, "hp_flags"), tc.init_hp);
                return up;
            }
        }.f;

        const up_n = seedArea(ws, unit_list, c);
        co.applyAreaDamageAtTileNative(c.x, c.y, c.dmg);
        const nat_hp = rt.bus_read8(up_n +% @offsetOf(types.UnitRecord, "hp_flags"));

        const up_i = seedArea(ws, unit_list, c);
        _ = runInterp(0x0801C94C, .{ @bitCast(c.x), @bitCast(c.y), @bitCast(c.dmg), 0 });
        const int_hp = rt.bus_read8(up_i +% @offsetOf(types.UnitRecord, "hp_flags"));

        try std.testing.expectEqual(int_hp, nat_hp);
    }

    // 3. stepCoPowerFadeOutProc (0x0801C888) and stepCoPowerFadeInProc (0x0801C8CC)
    const proc_idx: u8 = 3;
    const proc_ptr = types.addr.proc_table +% @as(u32, proc_idx) *% @as(u32, types.proc_slot_stride);
    const fade_cases = [_]struct {
        is_out: bool,
        timer: u16,
        level: u16,
        inv: u16,
    }{
        .{ .is_out = true, .timer = 0, .level = 0, .inv = 10 },
        .{ .is_out = true, .timer = 2, .level = 4, .inv = 6 },
        .{ .is_out = true, .timer = 2, .level = 9, .inv = 1 }, // hits 10 -> clears active proc on_idle
        .{ .is_out = false, .timer = 1, .level = 5, .inv = 5 },
        .{ .is_out = false, .timer = 2, .level = 5, .inv = 5 },
        .{ .is_out = false, .timer = 2, .level = 1, .inv = 9 }, // hits 0 -> clears active proc on_idle
    };
    for (fade_cases) |fc| {
        const seedFade = struct {
            fn f(pptr: u32, pidx: u8, t: u16, lvl: u16, inv: u16) void {
                rt.bus_write8(types.addr.active_proc_idx, pidx);
                rt.bus_write32(pptr +% @offsetOf(types.ProcSlot, "on_idle"), 0x0801_C889);
                rt.bus_write16(pptr +% types.ProcSlot.timer_1e_off, t);
                rt.bus_write16(types.addr.co_fade_level_1e60, lvl);
                rt.bus_write16(types.addr.co_fade_inv_2f30, inv);
            }
        }.f;

        seedFade(proc_ptr, proc_idx, fc.timer, fc.level, fc.inv);
        if (fc.is_out) co.stepCoPowerFadeOutProcNative(proc_ptr) else co.stepCoPowerFadeInProcNative(proc_ptr);
        const nat_timer = rt.bus_read16(proc_ptr +% types.ProcSlot.timer_1e_off);
        const nat_lvl = rt.bus_read16(types.addr.co_fade_level_1e60);
        const nat_inv = rt.bus_read16(types.addr.co_fade_inv_2f30);
        const nat_idle = rt.bus_read32(proc_ptr +% @offsetOf(types.ProcSlot, "on_idle"));

        seedFade(proc_ptr, proc_idx, fc.timer, fc.level, fc.inv);
        _ = runInterp(if (fc.is_out) @as(u32, 0x0801C888) else 0x0801C8CC, .{ proc_ptr, 0, 0, 0 });
        const int_timer = rt.bus_read16(proc_ptr +% types.ProcSlot.timer_1e_off);
        const int_lvl = rt.bus_read16(types.addr.co_fade_level_1e60);
        const int_inv = rt.bus_read16(types.addr.co_fade_inv_2f30);
        const int_idle = rt.bus_read32(proc_ptr +% @offsetOf(types.ProcSlot, "on_idle"));

        try std.testing.expectEqual(int_timer, nat_timer);
        try std.testing.expectEqual(int_lvl, nat_lvl);
        try std.testing.expectEqual(int_inv, nat_inv);
        try std.testing.expectEqual(int_idle, nat_idle);
    }
}

test "oracle 9I.1b1: pathfinding border ring and attackable enemy range targeting" {
    resetWram();
    const ws = seedMapDimensions(10, 8);
    const grid_buf = ws +% types.MapWorkspace.ai_reach_layer_off;
    pathfinding.bindReachabilityGridNative(grid_buf);

    // 1. markReachableTileBorderRing (0x0801D3C0)
    const seedRing = struct {
        fn f(map_ws: u32, g: u32) void {
            pathfinding.fillMapByteLayerNative(map_ws +% types.MapWorkspace.unit_layer_off, 0);
            pathfinding.fillMapByteLayerNative(g, 0xFF);
            // Tile (3, 3): val=0 (expands even if unit_layer != 0)
            const r3 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, 3));
            rt.bus_write8(map_ws +% types.MapWorkspace.unit_layer_off +% r3 +% 3, 5);
            rt.bus_write8(rt.bus_read32(types.addr.reachability_rows +% (3 << 2)) +% 3, 0);
            // Tile (6, 4): val=2, unit_layer=0 -> expands to neighbors (including neighbor (7,4) with val=3)
            rt.bus_write8(rt.bus_read32(types.addr.reachability_rows +% (4 << 2)) +% 6, 2);
            rt.bus_write8(rt.bus_read32(types.addr.reachability_rows +% (4 << 2)) +% 7, 3);
            // Tile (1, 1): val=2, unit_layer!=0 -> does NOT expand
            const r1 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, 1));
            rt.bus_write8(map_ws +% types.MapWorkspace.unit_layer_off +% r1 +% 1, 7);
            rt.bus_write8(rt.bus_read32(types.addr.reachability_rows +% (1 << 2)) +% 1, 2);
            // Corner (0, 7): val=0 -> boundary clamping
            rt.bus_write8(rt.bus_read32(types.addr.reachability_rows +% (7 << 2)) +% 0, 0);
        }
    }.f;

    var nat_grid: [80]u8 = undefined;
    var int_grid: [80]u8 = undefined;
    seedRing(ws, grid_buf);
    pathfinding.markReachableTileBorderRingNative();
    readBytes(grid_buf, &nat_grid);

    seedRing(ws, grid_buf);
    _ = runInterp(0x0801D3C0, .{ 0, 0, 0, 0 });
    readBytes(grid_buf, &int_grid);
    try std.testing.expectEqualSlices(u8, &int_grid, &nat_grid);

    // 2. markAttackableEnemiesInRange (0x0801E4A0) & markUnitAttackableTargetsAtTile (0x0801E6E8)
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const setMapTile = struct {
        fn f(map_ws: u32, x: u32, y: u32, tid: u8, occ: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            const cell = @as(u32, row) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), tid);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, cell), occ);
        }
    }.f;
    const writeUnit = struct {
        fn w(base: u32, idx: u32, utype: u8, x: u8, y: u8, hp: u8, ammo: u8) u32 {
            const p: u32 = base +% idx *% @as(u32, types.unit_record_stride);
            rt.bus_write8(p +% 0, utype);
            rt.bus_write8(p +% 1, 0);
            rt.bus_write8(p +% 2, x);
            rt.bus_write8(p +% 3, y);
            rt.bus_write16(p +% 4, (@as(u16, hp & 0x7F)) | ((@as(u16, ammo & 0x0F)) << 7));
            rt.bus_write8(p +% 6, 50);
            return p;
        }
    }.w;

    for (0..8) |yy| {
        for (0..10) |xx| {
            setMapTile(ws, @intCast(xx), @intCast(yy), 0x01, 0);
        }
    }
    // Army 1 attacker at slot 2, ally at slot 3 (5,4); Army 2 enemies at slots 65 (4,4 dist=1), 66 (6,4 dist=2), 67 (7,4 dist=3), 68 (8,4 dist=4)
    const u_atk = writeUnit(unit_list, 2, 10, 4, 4, 100, 9);
    _ = writeUnit(unit_list, 3, 5, 5, 4, 100, 9);
    _ = writeUnit(unit_list, 65, 5, 4, 3, 100, 9);
    _ = writeUnit(unit_list, 66, 5, 6, 4, 100, 9);
    _ = writeUnit(unit_list, 67, 5, 7, 4, 100, 9);
    _ = writeUnit(unit_list, 68, 5, 8, 4, 100, 9);
    setMapTile(ws, 5, 4, 0x01, 3);
    setMapTile(ws, 4, 3, 0x01, 65);
    setMapTile(ws, 6, 4, 0x01, 66);
    setMapTile(ws, 7, 4, 0x01, 67);
    setMapTile(ws, 8, 4, 0x01, 68);
    rt.bus_write8(types.addr.selected_unit_idx, 2);
    rt.bus_write16(types.addr.unit_move_target, 4);
    rt.bus_write16(types.addr.unit_move_target +% 2, 4);

    // 2a. Direct range scans across radii & marks
    for ([_]i16{ -1, 0, 1, 3 }) |rad| {
        for ([_]u8{ 0, 0xFF }) |mark| {
            rt.bus_write8(u_atk, 5); // Tank (direct)
            pathfinding.fillMapByteLayerNative(grid_buf, 0xAA);
            pathfinding.markAttackableEnemiesInRangeNative(4, 4, rad, mark);
            readBytes(grid_buf, &nat_grid);

            pathfinding.fillMapByteLayerNative(grid_buf, 0xAA);
            _ = runInterp(0x0801E4A0, .{ 4, 4, @bitCast(@as(i32, rad)), mark });
            readBytes(grid_buf, &int_grid);
            try std.testing.expectEqualSlices(u8, &int_grid, &nat_grid);
        }
    }

    // 2b. markUnitAttackableTargetsAtTile across Tank(5), Artillery(10), Rockets(11) & Andy(1)/Grit(2) CO range bonuses
    for ([_]u8{ 0, 1 }) |co_en| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_en);
        for ([_]u8{ 1, 2 }) |co_id| { // Andy vs Grit (+1/+2 indirect range)
            for ([_]u8{ 0, 1 }) |pwr| {
                _ = seedEntity(1, co_id, pwr, 0);
                _ = seedEntity(2, 0, 0, 0);
                for ([_]u8{ 5, 10, 11 }) |utype| {
                    rt.bus_write8(u_atk, utype);
                    pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
                    pathfinding.markUnitAttackableTargetsAtTileNative(4, 4, u_atk);
                    readBytes(grid_buf, &nat_grid);

                    pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
                    _ = runInterp(0x0801E6E8, .{ 4, 4, u_atk, 0 });
                    readBytes(grid_buf, &int_grid);
                    try std.testing.expectEqualSlices(u8, &int_grid, &nat_grid);
                }
            }
        }
    }
}

// ---------------------------------------------------------------------------
// Phase 9I.1 Batch 2 — Lower map.zig & Upper battle.zig Differential Oracles
// ---------------------------------------------------------------------------

test "oracle 9I.1b2: lower map terrain LUT, property lists, count, and unit meta-tile" {
    resetWram();

    // 1. initDefaultTerrainLookupTableNative (0x0801F114)
    const lut_ptr = rt.bus_read32(types.addr.terrain_tile_lut_ptr);
    var nat_lut: [1024]u8 = undefined;
    var int_lut: [1024]u8 = undefined;
    const zeros: [1024]u8 = @splat(0);
    writeBytes(lut_ptr, &zeros);
    map.initDefaultTerrainLookupTableNative();
    readBytes(lut_ptr, &nat_lut);

    writeBytes(lut_ptr, &zeros);
    _ = runInterp(0x0801F114, .{ 0, 0, 0, 0 });
    readBytes(lut_ptr, &int_lut);
    try std.testing.expectEqualSlices(u8, &int_lut, &nat_lut);

    // 2. rebuildMapPropertyListsNative (0x0801F4B8)
    const ws = seedMapDimensions(8, 6);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);
    const zone_tbl = rt.bus_read32(types.addr.ai_zone_table_ptr);

    const seedProps = struct {
        fn s(map_ws: u32, with_prod: bool) void {
            var y: u32 = 0;
            while (y < 6) : (y += 1) {
                const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
                var x: u32 = 0;
                while (x < 8) : (x += 1) {
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row) +% x), 0x01);
                }
            }
            const writeProp = struct {
                fn w(m: u32, px: u32, py: u32, val: u8) void {
                    const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(m, py));
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(m, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row) +% px), val);
                }
            }.w;
            writeProp(map_ws, 0, 0, (1 << 5) | 0x08); // Army 1 HQ
            writeProp(map_ws, 2, 1, (1 << 5) | 0x06); // Army 1 City
            writeProp(map_ws, 4, 2, (2 << 5) | 0x11); // Army 2 ComTower/Lab
            writeProp(map_ws, 6, 4, (0 << 5) | 0x12); // Neutral property 0x12
            if (with_prod) {
                writeProp(map_ws, 1, 0, (1 << 5) | 0x0A); // Army 1 Base
                writeProp(map_ws, 3, 2, (2 << 5) | 0x0B); // Army 2 Airport
                writeProp(map_ws, 5, 3, (3 << 5) | 0x0E); // Army 3 Port
            }
        }
    }.s;

    for ([_]bool{ true, false }) |with_prod| {
        var nat_zones: [64]u8 = undefined;
        var int_zones: [64]u8 = undefined;
        var nat_overlays: [40]u8 = undefined;
        var int_overlays: [40]u8 = undefined;
        var nat_layer: [48]u8 = undefined;
        var int_layer: [48]u8 = undefined;
        var nat_ents: [5 * types.entity_stride]u8 = undefined;
        var int_ents: [5 * types.entity_stride]u8 = undefined;

        seedProps(ws, with_prod);
        map.rebuildMapPropertyListsNative();
        readBytes(zone_tbl, &nat_zones);
        readBytes(types.addr.map_effect_overlay_list, &nat_overlays);
        readBytes(ws +% types.MapWorkspace.ai_zone_layer_off, &nat_layer);
        readBytes(entity_tbl, &nat_ents);
        const nat_flag47 = rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.neutral_hq_flag_off);

        seedProps(ws, with_prod);
        _ = runInterp(0x0801F4B8, .{ 0, 0, 0, 0 });
        readBytes(zone_tbl, &int_zones);
        readBytes(types.addr.map_effect_overlay_list, &int_overlays);
        readBytes(ws +% types.MapWorkspace.ai_zone_layer_off, &int_layer);
        readBytes(entity_tbl, &int_ents);
        const int_flag47 = rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.neutral_hq_flag_off);

        try std.testing.expectEqual(int_flag47, nat_flag47);
        try std.testing.expectEqualSlices(u8, &int_zones, &nat_zones);
        try std.testing.expectEqualSlices(u8, &int_overlays, &nat_overlays);
        try std.testing.expectEqualSlices(u8, &int_layer, &nat_layer);
        try std.testing.expectEqualSlices(u8, &int_ents, &nat_ents);
    }

    // 3. countMapFactoriesAndCitiesNative (0x0801F34C)
    const scratch_out_cities: u32 = 0x0203_F000;
    const scratch_out_factories: u32 = 0x0203_F004;
    // 3a. Custom map slots (0xA4..0xAF) reading save_records
    for ([_]u8{ 0xA4, 0xA8, 0xAF }) |cid| {
        const rec = types.addr.save_records +% (@as(u32, cid -% 0xA4) << 5);
        rt.bus_write8(rec +% 0x1B, 17);
        rt.bus_write8(rec +% 0x1C, 9);
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off, cid);

        rt.bus_write8(scratch_out_cities, 0xFF);
        rt.bus_write8(scratch_out_factories, 0xFF);
        map.countMapFactoriesAndCitiesNative(scratch_out_cities, scratch_out_factories);
        const nc = rt.bus_read8(scratch_out_cities);
        const nf = rt.bus_read8(scratch_out_factories);

        rt.bus_write8(scratch_out_cities, 0xFF);
        rt.bus_write8(scratch_out_factories, 0xFF);
        _ = runInterp(0x0801F34C, .{ scratch_out_cities, scratch_out_factories, 0, 0 });
        const ic = rt.bus_read8(scratch_out_cities);
        const inf = rt.bus_read8(scratch_out_factories);

        try std.testing.expectEqual(ic, nc);
        try std.testing.expectEqual(inf, nf);
    }

    // 3b. Standard ROM map (map_id = 0, Field Training 1)
    rt.bus_write32(types.addr.tile_info_proc_ptr, 0x0203_0000);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off, 0);
    map.countMapFactoriesAndCitiesNative(scratch_out_cities, scratch_out_factories);
    const std_nc = rt.bus_read8(scratch_out_cities);
    const std_nf = rt.bus_read8(scratch_out_factories);

    rt.bus_write8(scratch_out_cities, 0xFF);
    rt.bus_write8(scratch_out_factories, 0xFF);
    _ = runInterp(0x0801F34C, .{ scratch_out_cities, scratch_out_factories, 0, 0 });
    const std_ic = rt.bus_read8(scratch_out_cities);
    const std_inf = rt.bus_read8(scratch_out_factories);
    try std.testing.expectEqual(std_ic, std_nc);
    try std.testing.expectEqual(std_inf, std_nf);

    // 4. drawUnitMapMetaTileNative (0x0801FB14) via runInterpStack
    _ = seedEntity(1, 1, 0, 2); // Andy, visible ally flag
    _ = seedEntity(2, 2, 0, 0); // Grit, non-ally
    _ = seedEntity(3, 3, 0, 2); // Max, visible ally flag
    _ = seedEntity(4, 4, 0, 0); // Olaf, non-ally
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write16(types.addr.active_army_unit_base, 0x40);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.transport_enabled_off, 1);

    const bg_dst = types.addr.bg_tilemap_buffer +% 0x80;
    const meta_cases = [_]struct {
        utype: u8,
        army_or_acted: u16,
        has_cargo: u8,
        facing_or_flag: u8,
        hp_disp: u16,
        submerged: u16,
        show_hp: u8,
    }{
        .{ .utype = 0, .army_or_acted = 0x0000, .has_cargo = 0, .facing_or_flag = 0, .hp_disp = 10, .submerged = 0, .show_hp = 0 },
        .{ .utype = 0, .army_or_acted = 0x0040, .has_cargo = 0, .facing_or_flag = 0, .hp_disp = 7, .submerged = 0, .show_hp = 0 },
        .{ .utype = 0, .army_or_acted = 0x0040, .has_cargo = 0, .facing_or_flag = 0, .hp_disp = 7, .submerged = 0, .show_hp = 1 },
        .{ .utype = 7, .army_or_acted = 0x0080, .has_cargo = 1, .facing_or_flag = 0, .hp_disp = 5, .submerged = 0, .show_hp = 1 },
        .{ .utype = 23, .army_or_acted = 0x0100, .has_cargo = 0, .facing_or_flag = 1, .hp_disp = 0, .submerged = 0, .show_hp = 1 },
        .{ .utype = 21, .army_or_acted = 0x0040, .has_cargo = 0, .facing_or_flag = 0, .hp_disp = 3, .submerged = 0x20, .show_hp = 1 },
        .{ .utype = 16, .army_or_acted = 0x00C0, .has_cargo = 0, .facing_or_flag = 1, .hp_disp = 9, .submerged = 0, .show_hp = 0 },
    };
    for (meta_cases) |mc| {
        const clearTile = struct {
            fn c(dst: u32) void {
                rt.bus_write16(dst +% 0x0, 0);
                rt.bus_write16(dst +% 0x2, 0);
                rt.bus_write16(dst +% 0x40, 0);
                rt.bus_write16(dst +% 0x42, 0);
            }
        }.c;
        const readTile = struct {
            fn r(dst: u32) [4]u16 {
                return .{
                    rt.bus_read16(dst +% 0x0),
                    rt.bus_read16(dst +% 0x2),
                    rt.bus_read16(dst +% 0x40),
                    rt.bus_read16(dst +% 0x42),
                };
            }
        }.r;

        clearTile(bg_dst);
        map.drawUnitMapMetaTileNative(bg_dst, mc.utype, mc.army_or_acted, mc.has_cargo, mc.facing_or_flag, mc.hp_disp, mc.submerged, mc.show_hp);
        const nat_t = readTile(bg_dst);

        clearTile(bg_dst);
        _ = runInterpStack(
            0x0801FB14,
            .{ bg_dst, mc.utype, mc.army_or_acted, mc.has_cargo },
            &.{ mc.facing_or_flag, mc.hp_disp, mc.submerged, mc.show_hp },
        );
        const int_t = readTile(bg_dst);
        try std.testing.expectEqual(int_t, nat_t);
    }
}

test "oracle 9I.1b2: battle hooks, daily fuel crash, next unacted unit, submerged visibility" {
    resetWram();

    // 1. applyTrainingDay2BonusStateNative (0x08022898)
    for ([_]u8{ 0, 1, 2, 3 }) |dflag| {
        rt.bus_write8(types.addr.battle_ui_state +% 0x3E, dflag);
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off, 10);
        battle.applyTrainingDay2BonusStateNative();
        const nat_id = rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off);

        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off, 10);
        _ = runInterp(0x08022898, .{ 0, 0, 0, 0 });
        const int_id = rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off);
        try std.testing.expectEqual(int_id, nat_id);
    }

    // 2. noopBattleHookNative (0x080238B0)
    battle.noopBattleHookNative();
    _ = runInterp(0x080238B0, .{ 0x1234, 0x5678, 0, 0 });

    // 3. consumeUnitDailyFuelAndCheckCrashNative (0x08023978)
    const ws = seedMapDimensions(8, 6);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const setFogTile = struct {
        fn f(map_ws: u32, x: u8, y: u8, val: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row) +% x), val);
        }
    }.f;

    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write16(types.addr.active_army_owner_mask, 1 << 5);
    _ = seedEntity(1, 1, 0, 2); // Andy

    const fuel_cases = [_]struct {
        co_en: u8,
        utype: u8,
        status: u8,
        x: u8,
        y: u8,
        tile: u8,
        init_fuel: u8,
    }{
        .{ .co_en = 1, .utype = 5, .status = types.UnitRecord.status_carried_mask, .x = 2, .y = 2, .tile = 0x01, .init_fuel = 0x80 | 20 }, // carried skip
        .{ .co_en = 1, .utype = 0, .status = 0x00, .x = 1, .y = 1, .tile = (1 << 5) | 0x06, .init_fuel = 30 }, // Infantry on allied City -> repair skip
        .{ .co_en = 1, .utype = 5, .status = 0x00, .x = 1, .y = 2, .tile = (1 << 5) | 0x0A, .init_fuel = 30 }, // Tank on allied Base -> repair skip
        .{ .co_en = 1, .utype = 16, .status = 0x00, .x = 2, .y = 1, .tile = (1 << 5) | 0x0B, .init_fuel = 10 }, // Fighter on allied Airport -> repair skip
        .{ .co_en = 1, .utype = 16, .status = 0x00, .x = 2, .y = 1, .tile = (2 << 5) | 0x0B, .init_fuel = 20 }, // Fighter on enemy Airport -> normal drain
        .{ .co_en = 1, .utype = 16, .status = 0x00, .x = 2, .y = 1, .tile = 0x01, .init_fuel = 0x80 | 3 }, // Air crash (returns 1, preserves 0x80)
        .{ .co_en = 0, .utype = 21, .status = types.UnitRecord.status_submerged_mask, .x = 3, .y = 3, .tile = 0x05, .init_fuel = 12 }, // Submerged sub drains 5 -> 7
        .{ .co_en = 1, .utype = 21, .status = types.UnitRecord.status_submerged_mask, .x = 3, .y = 3, .tile = 0x05, .init_fuel = 4 }, // Submerged sub sinks (returns 1)
        .{ .co_en = 1, .utype = 5, .status = 0x00, .x = 4, .y = 4, .tile = 0x01, .init_fuel = 1 }, // Ground unit hits 0 -> does NOT crash (returns 0)
    };

    for (fuel_cases) |fc| {
        const uptr = unit_list +% 3 *% @as(u32, types.unit_record_stride);
        const seedFuel = struct {
            fn s(map_ws: u32, u: u32, c: @TypeOf(fc)) void {
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, c.co_en);
                setFogTile(map_ws, c.x, c.y, c.tile);
                rt.bus_write8(u +% 0, c.utype);
                rt.bus_write8(u +% 1, c.status);
                rt.bus_write8(u +% 2, c.x);
                rt.bus_write8(u +% 3, c.y);
                rt.bus_write8(u +% 6, c.init_fuel);
            }
        }.s;

        seedFuel(ws, uptr, fc);
        const nat_crash = battle.consumeUnitDailyFuelAndCheckCrashNative(uptr);
        const nat_fuel = rt.bus_read8(uptr +% 6);

        seedFuel(ws, uptr, fc);
        const int_crash: u8 = @truncate(runInterp(0x08023978, .{ uptr, 0, 0, 0 }));
        const int_fuel = rt.bus_read8(uptr +% 6);

        try std.testing.expectEqual(int_crash, nat_crash);
        try std.testing.expectEqual(int_fuel, nat_fuel);
    }

    // 4. findNextUnactedActiveArmyUnitNative (0x08023AA8)
    const clearArmyUnits = struct {
        fn c(base_u: u32, base_idx: u16) void {
            var i: u32 = 1;
            while (i <= 50) : (i += 1) {
                const up = base_u +% (@as(u32, base_idx) +% i) *% @as(u32, types.unit_record_stride);
                rt.bus_write8(up +% 0, 0);
                rt.bus_write8(up +% 1, 0);
            }
        }
    }.c;

    rt.bus_write16(types.addr.active_army_unit_base, 64);
    const next_cases = [_]struct {
        init_cnt: u16,
        slots: []const struct { idx: u16, utype: u8, status: u8 },
    }{
        .{ .init_cnt = 0, .slots = &.{ .{ .idx = 1, .utype = 1, .status = 1 }, .{ .idx = 4, .utype = 5, .status = 0 }, .{ .idx = 10, .utype = 5, .status = 0 } } },
        .{ .init_cnt = 40, .slots = &.{ .{ .idx = 2, .utype = 5, .status = 0 }, .{ .idx = 45, .utype = 5, .status = 1 } } },
        .{ .init_cnt = 49, .slots = &.{ .{ .idx = 50, .utype = 5, .status = 0 } } },
        .{ .init_cnt = 5, .slots = &.{ .{ .idx = 2, .utype = 1, .status = 1 }, .{ .idx = 8, .utype = 5, .status = 1 } } },
    };
    for (next_cases) |nc| {
        const seedUnits = struct {
            fn s(base_u: u32, case: @TypeOf(nc)) void {
                clearArmyUnits(base_u, 64);
                rt.bus_write16(types.addr.unit_active_count, case.init_cnt);
                for (case.slots) |sl| {
                    const up = base_u +% (@as(u32, 64) +% sl.idx) *% @as(u32, types.unit_record_stride);
                    rt.bus_write8(up +% 0, sl.utype);
                    rt.bus_write8(up +% 1, sl.status);
                }
            }
        }.s;

        seedUnits(unit_list, nc);
        const nat_ptr = battle.findNextUnactedActiveArmyUnitNative();
        const nat_cnt = rt.bus_read16(types.addr.unit_active_count);

        seedUnits(unit_list, nc);
        const int_ptr = runInterp(0x08023AA8, .{ 0, 0, 0, 0 });
        const int_cnt = rt.bus_read16(types.addr.unit_active_count);

        try std.testing.expectEqual(int_ptr, nat_ptr);
        try std.testing.expectEqual(int_cnt, nat_cnt);
    }

    // 5. isUnitVisibleWithAlliesNative (0x08023BFC)
    for (0..6) |yy| {
        for (0..8) |xx| {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yy)));
            const cell = @as(u32, row) +% @as(u32, @intCast(xx));
            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell), 0x05);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell), 0);
        }
    }
    _ = seedEntity(1, 1, 0, 2); // Army 1 ally (flags_1c & 2 != 0)
    _ = seedEntity(2, 2, 0, 0); // Army 2 enemy (flags_1c & 2 == 0)

    const u_ally_sub = unit_list +% 2 *% @as(u32, types.unit_record_stride);
    rt.bus_write8(u_ally_sub +% 0, 21);
    rt.bus_write8(u_ally_sub +% 1, types.UnitRecord.status_submerged_mask);

    const u_enemy_surf = unit_list +% 65 *% @as(u32, types.unit_record_stride);
    rt.bus_write8(u_enemy_surf +% 0, 21);
    rt.bus_write8(u_enemy_surf +% 1, 0x00);

    const u_enemy_sub = unit_list +% 66 *% @as(u32, types.unit_record_stride);
    rt.bus_write8(u_enemy_sub +% 0, 21);
    rt.bus_write8(u_enemy_sub +% 1, types.UnitRecord.status_submerged_mask);

    const vis_cases = [_]struct {
        uptr: u32,
        x: u16,
        y: i16,
        tile: u8,
        spot_x: ?u8,
        spot_y: ?u8,
        spot_occ: u8,
    }{
        .{ .uptr = 0, .x = 3, .y = 3, .tile = 0x05, .spot_x = null, .spot_y = null, .spot_occ = 0 },
        .{ .uptr = u_enemy_surf, .x = 3, .y = 3, .tile = 0x05, .spot_x = null, .spot_y = null, .spot_occ = 0 },
        .{ .uptr = u_ally_sub, .x = 3, .y = 3, .tile = 0x05, .spot_x = null, .spot_y = null, .spot_occ = 0 },
        .{ .uptr = u_enemy_sub, .x = 3, .y = 3, .tile = 0x05, .spot_x = null, .spot_y = null, .spot_occ = 0 }, // hidden
        .{ .uptr = u_enemy_sub, .x = 3, .y = 3, .tile = (1 << 5) | 0x0E, .spot_x = null, .spot_y = null, .spot_occ = 0 }, // on allied port
        .{ .uptr = u_enemy_sub, .x = 3, .y = 3, .tile = 0x05, .spot_x = 2, .spot_y = 3, .spot_occ = 2 }, // west ally
        .{ .uptr = u_enemy_sub, .x = 3, .y = 3, .tile = 0x05, .spot_x = 4, .spot_y = 3, .spot_occ = 2 }, // east ally
        .{ .uptr = u_enemy_sub, .x = 3, .y = 3, .tile = 0x05, .spot_x = 3, .spot_y = 2, .spot_occ = 2 }, // north ally
        .{ .uptr = u_enemy_sub, .x = 3, .y = 3, .tile = 0x05, .spot_x = 3, .spot_y = 4, .spot_occ = 2 }, // south ally
        .{ .uptr = u_enemy_sub, .x = 3, .y = 3, .tile = 0x05, .spot_x = 2, .spot_y = 3, .spot_occ = 65 }, // enemy neighbor -> hidden
        .{ .uptr = u_enemy_sub, .x = 0, .y = 0, .tile = 0x05, .spot_x = null, .spot_y = null, .spot_occ = 0 }, // boundary (0,0)
        .{ .uptr = u_enemy_sub, .x = 7, .y = 5, .tile = 0x05, .spot_x = null, .spot_y = null, .spot_occ = 0 }, // boundary (7,5)
    };

    for (vis_cases) |vc| {
        setFogTile(ws, @truncate(vc.x), @intCast(vc.y), vc.tile);
        if (vc.spot_x) |sx| {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, vc.spot_y.?));
            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, @as(u32, row) +% sx), vc.spot_occ);
        }

        const nat_v = battle.isUnitVisibleWithAlliesNative(vc.uptr, vc.x, vc.y);
        const int_v: u8 = @truncate(runInterp(0x08023BFC, .{ vc.uptr, vc.x, @bitCast(@as(i32, vc.y)), 0 }));
        try std.testing.expectEqual(int_v, nat_v);

        if (vc.spot_x) |sx| {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, vc.spot_y.?));
            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, @as(u32, row) +% sx), 0);
        }
    }
}

// ---------------------------------------------------------------------------
// Phase 9I.1 Batch 3 — Viewport Scroll Strips, Cursor/Camera, Property Tiles
// ---------------------------------------------------------------------------

test "oracle 9I.1b3: drawOverlayTerrainRowStrip and drawOverlayTerrainColStrip (fog and clear)" {
    resetWram();
    const ws = seedMapDimensions(20, 16);

    // Seed terrain (u16) and fog (u8: 0=shrouded, 1/2=visible) across the 20x16 map.
    var y: u16 = 0;
    while (y < 16) : (y += 1) {
        const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, y));
        var x: u16 = 0;
        while (x < 20) : (x += 1) {
            const cell = @as(u32, row) +% x;
            const tid: u16 = ((x +% y *% 3) % 12) +% 1;
            rt.bus_write16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, cell), tid);
            rt.bus_write8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell, if (((x +% y) & 1) == 0) 0 else 1);
        }
    }

    var nat_buf: [0x800]u8 = undefined;
    var int_buf: [0x800]u8 = undefined;
    var zeros: [0x800]u8 = undefined;
    @memset(&zeros, 0);

    const cases = [_][4]u16{
        .{ 0, 0, 0, 0 },
        .{ 3, 5, 2, 1 },
        .{ 15, 14, 4, 3 }, // tests 0xF tilemap wrap
    };
    for (cases) |c| {
        writeBytes(types.addr.ai_map_overlay_buf, &zeros);
        map.drawOverlayTerrainRowStripNative(c[0], c[1], c[2], c[3]);
        readBytes(types.addr.ai_map_overlay_buf, &nat_buf);

        writeBytes(types.addr.ai_map_overlay_buf, &zeros);
        _ = runInterp(0x080214CC, .{ c[0], c[1], c[2], c[3] });
        readBytes(types.addr.ai_map_overlay_buf, &int_buf);

        try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);

        writeBytes(types.addr.ai_map_overlay_buf, &zeros);
        map.drawOverlayTerrainColStripNative(c[0], c[1], c[2], c[3]);
        readBytes(types.addr.ai_map_overlay_buf, &nat_buf);

        writeBytes(types.addr.ai_map_overlay_buf, &zeros);
        _ = runInterp(0x0802162C, .{ c[0], c[1], c[2], c[3] });
        readBytes(types.addr.ai_map_overlay_buf, &int_buf);

        try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);
    }
}

test "oracle 9I.1b3: easeCursorPxTowards and stepCursorPxTowards (5th stack arg)" {
    resetWram();
    const out_x_ptr: u32 = 0x0203_F000;
    const out_y_ptr: u32 = 0x0203_F004;

    const cases = [_]struct { ix: i16, iy: i16, tx: i16, ty: i16 }{
        .{ .ix = 64, .iy = 48, .tx = 64, .ty = 48 },
        .{ .ix = 64, .iy = 48, .tx = 65, .ty = 47 },
        .{ .ix = 64, .iy = 48, .tx = 67, .ty = 44 },
        .{ .ix = 16, .iy = 96, .tx = 128, .ty = 16 },
        .{ .ix = 120, .iy = 16, .tx = -16, .ty = 80 },
    };

    for (cases) |c| {
        // easeCursorPxTowards (0x08020B7C)
        rt.bus_write16(types.addr.cursor_x_px, @bitCast(c.ix));
        rt.bus_write16(types.addr.cursor_y_px, @bitCast(c.iy));
        rt.bus_write16(out_x_ptr, 0xDEAD);
        rt.bus_write16(out_y_ptr, 0xDEAD);
        map.easeCursorPxTowardsNative(c.tx, c.ty, 0, out_x_ptr, out_y_ptr);
        const ease_nat = [4]i16{
            @bitCast(rt.bus_read16(out_x_ptr)),
            @bitCast(rt.bus_read16(out_y_ptr)),
            @bitCast(rt.bus_read16(types.addr.cursor_x_px)),
            @bitCast(rt.bus_read16(types.addr.cursor_y_px)),
        };

        rt.bus_write16(types.addr.cursor_x_px, @bitCast(c.ix));
        rt.bus_write16(types.addr.cursor_y_px, @bitCast(c.iy));
        rt.bus_write16(out_x_ptr, 0xDEAD);
        rt.bus_write16(out_y_ptr, 0xDEAD);
        _ = runInterpStack(0x08020B7C, .{
            @bitCast(@as(i32, c.tx)),
            @bitCast(@as(i32, c.ty)),
            0,
            out_x_ptr,
        }, &[_]u32{out_y_ptr});
        const ease_int = [4]i16{
            @bitCast(rt.bus_read16(out_x_ptr)),
            @bitCast(rt.bus_read16(out_y_ptr)),
            @bitCast(rt.bus_read16(types.addr.cursor_x_px)),
            @bitCast(rt.bus_read16(types.addr.cursor_y_px)),
        };
        try std.testing.expectEqualSlices(i16, &ease_int, &ease_nat);

        // stepCursorPxTowards (0x08020C0C)
        rt.bus_write16(types.addr.cursor_x_px, @bitCast(c.ix));
        rt.bus_write16(types.addr.cursor_y_px, @bitCast(c.iy));
        rt.bus_write16(out_x_ptr, 0xDEAD);
        rt.bus_write16(out_y_ptr, 0xDEAD);
        map.stepCursorPxTowardsNative(c.tx, c.ty, 0, out_x_ptr, out_y_ptr);
        const step_nat = [4]i16{
            @bitCast(rt.bus_read16(out_x_ptr)),
            @bitCast(rt.bus_read16(out_y_ptr)),
            @bitCast(rt.bus_read16(types.addr.cursor_x_px)),
            @bitCast(rt.bus_read16(types.addr.cursor_y_px)),
        };

        rt.bus_write16(types.addr.cursor_x_px, @bitCast(c.ix));
        rt.bus_write16(types.addr.cursor_y_px, @bitCast(c.iy));
        rt.bus_write16(out_x_ptr, 0xDEAD);
        rt.bus_write16(out_y_ptr, 0xDEAD);
        _ = runInterpStack(0x08020C0C, .{
            @bitCast(@as(i32, c.tx)),
            @bitCast(@as(i32, c.ty)),
            0,
            out_x_ptr,
        }, &[_]u32{out_y_ptr});
        const step_int = [4]i16{
            @bitCast(rt.bus_read16(out_x_ptr)),
            @bitCast(rt.bus_read16(out_y_ptr)),
            @bitCast(rt.bus_read16(types.addr.cursor_x_px)),
            @bitCast(rt.bus_read16(types.addr.cursor_y_px)),
        };
        try std.testing.expectEqualSlices(i16, &step_int, &step_nat);
    }
}

test "oracle 9I.1b3: stepAiDpadCursorRepeat, stepPlayerDpadCursor, and stepPathDpadCursor" {
    resetWram();
    const ws = seedMapDimensions(20, 16);
    const input_buf: u32 = 0x0203_F100;
    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, input_buf);

    // 1. stepAiDpadCursorRepeat (0x08021010)
    const ai_cases = [_]struct {
        flags: u16,
        cam_x: u16,
        cam_y: u16,
        tx: u16,
        ty: u16,
        sx: u16,
        sy: u16,
        held: u16,
    }{
        .{ .flags = 1, .cam_x = 32, .cam_y = 16, .tx = 5, .ty = 5, .sx = 20, .sy = 20, .held = 0x10 }, // blocked
        .{ .flags = 0, .cam_x = 32, .cam_y = 16, .tx = 5, .ty = 5, .sx = 20, .sy = 20, .held = 0x10 }, // right
        .{ .flags = 0, .cam_x = 32, .cam_y = 16, .tx = 0, .ty = 0, .sx = 0, .sy = 0, .held = 0x20 }, // left clamp/origin
        .{ .flags = 0, .cam_x = 32, .cam_y = 16, .tx = 19, .ty = 15, .sx = 76, .sy = 60, .held = 0x90 }, // up-right clamp
    };
    for (ai_cases) |c| {
        rt.bus_write16(ws +% types.CameraState.flags_10_off, c.flags);
        rt.bus_write16(ws +% types.CameraState.cam_px_x_off, c.cam_x);
        rt.bus_write16(ws +% types.CameraState.cam_px_y_off, c.cam_y);
        rt.bus_write16(input_buf, c.held);
        rt.bus_write16(types.addr.cursor_tile_x, c.tx);
        rt.bus_write16(types.addr.cursor_tile_y, c.ty);
        rt.bus_write16(types.addr.cursor_snap_tile_pos, c.sx);
        rt.bus_write16(types.addr.cursor_snap_tile_pos +% 2, c.sy);
        map.stepAiDpadCursorRepeatNative();
        const nat = [4]u16{
            rt.bus_read16(types.addr.cursor_tile_x),
            rt.bus_read16(types.addr.cursor_tile_y),
            rt.bus_read16(types.addr.cursor_snap_tile_pos),
            rt.bus_read16(types.addr.cursor_snap_tile_pos +% 2),
        };

        rt.bus_write16(ws +% types.CameraState.flags_10_off, c.flags);
        rt.bus_write16(ws +% types.CameraState.cam_px_x_off, c.cam_x);
        rt.bus_write16(ws +% types.CameraState.cam_px_y_off, c.cam_y);
        rt.bus_write16(input_buf, c.held);
        rt.bus_write16(types.addr.cursor_tile_x, c.tx);
        rt.bus_write16(types.addr.cursor_tile_y, c.ty);
        rt.bus_write16(types.addr.cursor_snap_tile_pos, c.sx);
        rt.bus_write16(types.addr.cursor_snap_tile_pos +% 2, c.sy);
        _ = runInterp(0x08021010, .{ 0, 0, 0, 0 });
        const int = [4]u16{
            rt.bus_read16(types.addr.cursor_tile_x),
            rt.bus_read16(types.addr.cursor_tile_y),
            rt.bus_read16(types.addr.cursor_snap_tile_pos),
            rt.bus_read16(types.addr.cursor_snap_tile_pos +% 2),
        };
        try std.testing.expectEqualSlices(u16, &int, &nat);
    }

    // 2. stepPlayerDpadCursor (0x080210F0) & 3. stepPathDpadCursor (0x08021194)
    // Seed reachability layer at (5,5)=5 (positive), (6,5)=2 (<=0x78), (4,5)=0x80 (>0x78), (5,4)=0x81 (>0x78).
    const r5 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 5));
    const r4 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 4));
    rt.bus_write8(ws +% types.MapWorkspace.ai_reach_layer_off +% (@as(u32, r5) +% 5), 5);
    rt.bus_write8(ws +% types.MapWorkspace.ai_reach_layer_off +% (@as(u32, r5) +% 6), 2);
    rt.bus_write8(ws +% types.MapWorkspace.ai_reach_layer_off +% (@as(u32, r5) +% 4), 0x80);
    rt.bus_write8(ws +% types.MapWorkspace.ai_reach_layer_off +% (@as(u32, r4) +% 5), 0x81);

    const dpad_cases = [_]struct { flags: u16, tx: u16, ty: u16, newly: u16, repeat: u16 }{
        .{ .flags = 2, .tx = 5, .ty = 5, .newly = 0x10, .repeat = 0x10 }, // blocked by flags
        .{ .flags = 0, .tx = 5, .ty = 5, .newly = 0x00, .repeat = 0x00 }, // idle
        .{ .flags = 0, .tx = 5, .ty = 5, .newly = 0x10, .repeat = 0x00 }, // right into reachable <=0x78
        .{ .flags = 0, .tx = 5, .ty = 5, .newly = 0x20, .repeat = 0x00 }, // left into >0x78, newly != repeat (blocked in path)
        .{ .flags = 0, .tx = 5, .ty = 5, .newly = 0x20, .repeat = 0x20 }, // left into >0x78, newly == repeat (allowed in path)
        .{ .flags = 0, .tx = 0, .ty = 0, .newly = 0x60, .repeat = 0x60 }, // up-left clamp at 0
    };
    for (dpad_cases) |c| {
        // stepPlayerDpadCursor
        rt.bus_write16(ws +% types.CameraState.flags_10_off, c.flags);
        rt.bus_write16(input_buf +% 2, c.newly);
        rt.bus_write16(input_buf +% 4, c.repeat);
        rt.bus_write16(types.addr.cursor_tile_x, c.tx);
        rt.bus_write16(types.addr.cursor_tile_y, c.ty);
        rt.bus_write16(types.addr.cursor_snap_tile_pos, c.tx *% 4);
        rt.bus_write16(types.addr.cursor_snap_tile_pos +% 2, c.ty *% 4);
        map.stepPlayerDpadCursorNative();
        const p_nat = [4]u16{
            rt.bus_read16(types.addr.cursor_tile_x),
            rt.bus_read16(types.addr.cursor_tile_y),
            rt.bus_read16(types.addr.cursor_snap_tile_pos),
            rt.bus_read16(types.addr.cursor_snap_tile_pos +% 2),
        };

        rt.bus_write16(ws +% types.CameraState.flags_10_off, c.flags);
        rt.bus_write16(input_buf +% 2, c.newly);
        rt.bus_write16(input_buf +% 4, c.repeat);
        rt.bus_write16(types.addr.cursor_tile_x, c.tx);
        rt.bus_write16(types.addr.cursor_tile_y, c.ty);
        rt.bus_write16(types.addr.cursor_snap_tile_pos, c.tx *% 4);
        rt.bus_write16(types.addr.cursor_snap_tile_pos +% 2, c.ty *% 4);
        _ = runInterp(0x080210F0, .{ 0, 0, 0, 0 });
        const p_int = [4]u16{
            rt.bus_read16(types.addr.cursor_tile_x),
            rt.bus_read16(types.addr.cursor_tile_y),
            rt.bus_read16(types.addr.cursor_snap_tile_pos),
            rt.bus_read16(types.addr.cursor_snap_tile_pos +% 2),
        };
        try std.testing.expectEqualSlices(u16, &p_int, &p_nat);

        // stepPathDpadCursor
        rt.bus_write16(ws +% types.CameraState.flags_10_off, c.flags);
        rt.bus_write16(input_buf +% 2, c.newly);
        rt.bus_write16(input_buf +% 4, c.repeat);
        rt.bus_write16(types.addr.cursor_tile_x, c.tx);
        rt.bus_write16(types.addr.cursor_tile_y, c.ty);
        rt.bus_write16(types.addr.cursor_snap_tile_pos, c.tx *% 4);
        rt.bus_write16(types.addr.cursor_snap_tile_pos +% 2, c.ty *% 4);
        map.stepPathDpadCursorNative();
        const k_nat = [4]u16{
            rt.bus_read16(types.addr.cursor_tile_x),
            rt.bus_read16(types.addr.cursor_tile_y),
            rt.bus_read16(types.addr.cursor_snap_tile_pos),
            rt.bus_read16(types.addr.cursor_snap_tile_pos +% 2),
        };

        rt.bus_write16(ws +% types.CameraState.flags_10_off, c.flags);
        rt.bus_write16(input_buf +% 2, c.newly);
        rt.bus_write16(input_buf +% 4, c.repeat);
        rt.bus_write16(types.addr.cursor_tile_x, c.tx);
        rt.bus_write16(types.addr.cursor_tile_y, c.ty);
        rt.bus_write16(types.addr.cursor_snap_tile_pos, c.tx *% 4);
        rt.bus_write16(types.addr.cursor_snap_tile_pos +% 2, c.ty *% 4);
        _ = runInterp(0x08021194, .{ 0, 0, 0, 0 });
        const k_int = [4]u16{
            rt.bus_read16(types.addr.cursor_tile_x),
            rt.bus_read16(types.addr.cursor_tile_y),
            rt.bus_read16(types.addr.cursor_snap_tile_pos),
            rt.bus_read16(types.addr.cursor_snap_tile_pos +% 2),
        };
        try std.testing.expectEqualSlices(u16, &k_int, &k_nat);
    }
}

test "oracle 9I.1b3: stepCameraTargetTowardsGoal and updateCameraFollowCursor" {
    resetWram();
    const ws = seedMapDimensions(24, 18);

    const step_cases = [_][4]u16{
        .{ 10, 20, 15, 10 }, // x<goal, y>goal
        .{ 15, 10, 10, 20 }, // x>goal, y<goal
        .{ 12, 12, 12, 12 }, // equal
    };
    for (step_cases) |sc| {
        rt.bus_write16(types.addr.camera_step_pos, sc[0]);
        rt.bus_write16(types.addr.camera_step_pos +% 2, sc[1]);
        rt.bus_write16(types.addr.cursor_snap_tile_pos, sc[2]);
        rt.bus_write16(types.addr.cursor_snap_tile_pos +% 2, sc[3]);
        map.stepCameraTargetTowardsGoalNative();
        const nx = rt.bus_read16(types.addr.camera_step_pos);
        const ny = rt.bus_read16(types.addr.camera_step_pos +% 2);

        rt.bus_write16(types.addr.camera_step_pos, sc[0]);
        rt.bus_write16(types.addr.camera_step_pos +% 2, sc[1]);
        rt.bus_write16(types.addr.cursor_snap_tile_pos, sc[2]);
        rt.bus_write16(types.addr.cursor_snap_tile_pos +% 2, sc[3]);
        _ = runInterp(0x080212B8, .{ 0, 0, 0, 0 });
        const ix = rt.bus_read16(types.addr.camera_step_pos);
        const iy = rt.bus_read16(types.addr.camera_step_pos +% 2);

        try std.testing.expectEqual(ix, nx);
        try std.testing.expectEqual(iy, ny);
    }

    const cam_cases = [_]struct { cam_x: u16, cam_y: u16, flags: u16, cur_x: u16, cur_y: u16 }{
        .{ .cam_x = 32, .cam_y = 32, .flags = 0, .cur_x = 3, .cur_y = 3 }, // triggers flags 2|4, steps -4
        .{ .cam_x = 32, .cam_y = 32, .flags = 0, .cur_x = 15, .cur_y = 10 }, // triggers flags 1|8, steps +4
        .{ .cam_x = 0, .cam_y = 0, .flags = 2 | 4, .cur_x = 0, .cur_y = 0 }, // clears at 0
        .{ .cam_x = 144, .cam_y = 128, .flags = 1 | 8, .cur_x = 22, .cur_y = 16 }, // clears at max viewport edge (24-9=15, 18-8=10)
        .{ .cam_x = 28, .cam_y = 20, .flags = 1 | 8, .cur_x = 12, .cur_y = 8 }, // completes 16px boundary & clears
    };
    for (cam_cases) |cc| {
        rt.bus_write16(ws +% 0xC, 1);
        rt.bus_write16(ws +% 0xE, 1);
        rt.bus_write16(ws +% types.CameraState.cam_px_x_off, cc.cam_x);
        rt.bus_write16(ws +% types.CameraState.cam_px_y_off, cc.cam_y);
        rt.bus_write16(ws +% types.CameraState.flags_10_off, cc.flags);
        rt.bus_write16(types.addr.cursor_tile_x, cc.cur_x);
        rt.bus_write16(types.addr.cursor_tile_y, cc.cur_y);
        map.updateCameraFollowCursorNative();
        const nat = [11]u16{
            rt.bus_read16(ws +% types.CameraState.cam_px_x_off),
            rt.bus_read16(ws +% types.CameraState.cam_px_y_off),
            rt.bus_read16(ws +% types.CameraState.flags_10_off),
            rt.bus_read16(types.addr.camera_scroll_x_off),
            rt.bus_read16(types.addr.camera_scroll_y_off),
            rt.bus_read16(types.addr.bg0_hofs_shadow),
            rt.bus_read16(types.addr.bg0_vofs_shadow),
            rt.bus_read16(types.addr.bg1_hofs_shadow),
            rt.bus_read16(types.addr.bg1_vofs_shadow),
            rt.bus_read16(types.addr.bg2_hofs_shadow),
            rt.bus_read16(types.addr.bg2_vofs_shadow),
        };

        rt.bus_write16(ws +% 0xC, 1);
        rt.bus_write16(ws +% 0xE, 1);
        rt.bus_write16(ws +% types.CameraState.cam_px_x_off, cc.cam_x);
        rt.bus_write16(ws +% types.CameraState.cam_px_y_off, cc.cam_y);
        rt.bus_write16(ws +% types.CameraState.flags_10_off, cc.flags);
        rt.bus_write16(types.addr.cursor_tile_x, cc.cur_x);
        rt.bus_write16(types.addr.cursor_tile_y, cc.cur_y);
        _ = runInterp(0x08021398, .{ 0, 0, 0, 0 });
        const int = [11]u16{
            rt.bus_read16(ws +% types.CameraState.cam_px_x_off),
            rt.bus_read16(ws +% types.CameraState.cam_px_y_off),
            rt.bus_read16(ws +% types.CameraState.flags_10_off),
            rt.bus_read16(types.addr.camera_scroll_x_off),
            rt.bus_read16(types.addr.camera_scroll_y_off),
            rt.bus_read16(types.addr.bg0_hofs_shadow),
            rt.bus_read16(types.addr.bg0_vofs_shadow),
            rt.bus_read16(types.addr.bg1_hofs_shadow),
            rt.bus_read16(types.addr.bg1_vofs_shadow),
            rt.bus_read16(types.addr.bg2_hofs_shadow),
            rt.bus_read16(types.addr.bg2_vofs_shadow),
        };
        try std.testing.expectEqualSlices(u16, &int, &nat);
    }
}

test "oracle 9I.1b3: property capture tile toggles (toggle, low-group, high-group)" {
    resetWram();
    const ws = seedMapDimensions(16, 12);
    const tx: u16 = 4;
    const ty: u16 = 3;
    const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, ty));
    const cell = @as(u32, row) +% tx;
    const t_addr = types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, cell);

    // Sample indices across groups in property_capture_tile_lut plus non-property tile (0x0001).
    const lut_indices = [_]u32{ 0, 1, 5, 10, 15, 25, 35, 45 };
    var tiles: [lut_indices.len + 1]u16 = undefined;
    for (lut_indices, 0..) |idx, i| {
        tiles[i] = rt.bus_read16(types.addr.property_capture_tile_lut +% (idx << 1));
    }
    tiles[lut_indices.len] = 1;

    for (tiles) |tile| {
        for ([_]u8{ 0, 1, 2, 3, 4 }) |owner_bits| {
            // toggleCapturedPropertyTile (0x08021B38)
            rt.bus_write16(t_addr, tile);
            const nat_tog = map.toggleCapturedPropertyTileNative(tx, ty, owner_bits);
            const nat_tog_tile = rt.bus_read16(t_addr);

            rt.bus_write16(t_addr, tile);
            const int_tog: i16 = @truncate(@as(i32, @bitCast(runInterp(0x08021B38, .{ tx, ty, owner_bits, 0 }))));
            const int_tog_tile = rt.bus_read16(t_addr);

            try std.testing.expectEqual(int_tog, nat_tog);
            try std.testing.expectEqual(int_tog_tile, nat_tog_tile);

            // setCapturedPropertyTileIfLowGroup (0x08021C20)
            rt.bus_write16(t_addr, tile);
            const nat_low = map.setCapturedPropertyTileIfLowGroupNative(tx, ty, owner_bits);
            const nat_low_tile = rt.bus_read16(t_addr);

            rt.bus_write16(t_addr, tile);
            const int_low: i16 = @truncate(@as(i32, @bitCast(runInterp(0x08021C20, .{ tx, ty, owner_bits, 0 }))));
            const int_low_tile = rt.bus_read16(t_addr);

            try std.testing.expectEqual(int_low, nat_low);
            try std.testing.expectEqual(int_low_tile, nat_low_tile);

            // setCapturedPropertyTileIfHighGroup (0x08021D0C)
            rt.bus_write16(t_addr, tile);
            const nat_high = map.setCapturedPropertyTileIfHighGroupNative(tx, ty, owner_bits);
            const nat_high_tile = rt.bus_read16(t_addr);

            rt.bus_write16(t_addr, tile);
            const int_high: i16 = @truncate(@as(i32, @bitCast(runInterp(0x08021D0C, .{ tx, ty, owner_bits, 0 }))));
            const int_high_tile = rt.bus_read16(t_addr);

            try std.testing.expectEqual(int_high, nat_high);
            try std.testing.expectEqual(int_high_tile, nat_high_tile);
        }
    }
}

test "oracle 9I.1b4: isTileOwnedBaseOrAirportOrPort, getTileInfoCategoryByte, getTileInfoParamWord" {
    resetWram();
    const ws = seedMapDimensions(16, 12);
    const active_mask: u16 = 0x20; // Army 1 ((1 << 5))
    rt.bus_write16(types.addr.active_army_owner_mask, active_mask);

    // 1. isTileOwnedBaseOrAirportOrPort (0x08021E40)
    const prop_cases = [_]struct { x: i16, y: i16, unit: u8, fog_ov: u8 }{
        .{ .x = 2, .y = 3, .unit = 0, .fog_ov = 0x20 | 0x0E }, // empty active Base -> 1
        .{ .x = 3, .y = 3, .unit = 0, .fog_ov = 0x20 | 0x0A }, // empty active Airport -> 1
        .{ .x = 4, .y = 3, .unit = 0, .fog_ov = 0x20 | 0x0B }, // empty active Port -> 1
        .{ .x = 5, .y = 3, .unit = 0, .fog_ov = 0x20 | 0x06 }, // empty active City -> 0
        .{ .x = 6, .y = 3, .unit = 0, .fog_ov = 0x20 | 0x08 }, // empty active HQ -> 0
        .{ .x = 7, .y = 3, .unit = 0, .fog_ov = 0x40 | 0x0E }, // empty enemy Base -> 0
        .{ .x = 8, .y = 3, .unit = 5, .fog_ov = 0x20 | 0x0E }, // occupied active Base -> 0
    };
    for (prop_cases) |c| {
        const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(c.y)));
        const cell = @as(u32, row) +% @as(u32, @intCast(c.x));
        rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell), c.unit);
        rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell), c.fog_ov);

        const nat = map.isTileOwnedBaseOrAirportOrPortNative(c.x, c.y);
        const int: u8 = @truncate(runInterp(0x08021E40, .{ @bitCast(@as(i32, c.x)), @bitCast(@as(i32, c.y)), 0, 0 }));
        try std.testing.expectEqual(int, nat);
    }

    // 2. getTileInfoCategoryByte (0x08022814) & getTileInfoParamWord (0x08022850)
    // Seed custom Design Map save_records slots 0..11 (for tile_id 0xA4..0xAF)
    rt.bus_write8(types.addr.save_records +% (0 << 5) +% 0x15, 0x03);
    rt.bus_write8(types.addr.save_records +% (1 << 5) +% 0x15, 0xFF);
    rt.bus_write8(types.addr.save_records +% (11 << 5) +% 0x15, 0x07);
    for ([_]u16{ 0, 1, 5, 12, 0xA3, 0xA4, 0xA5, 0xAF, 0xB0 }) |tid| {
        const nat_cat = map.getTileInfoCategoryByteNative(tid);
        const int_cat: u8 = @truncate(runInterp(0x08022814, .{ tid, 0, 0, 0 }));
        try std.testing.expectEqual(int_cat, nat_cat);

        const nat_param = map.getTileInfoParamWordNative(tid);
        const int_param = runInterp(0x08022850, .{ tid, 0, 0, 0 });
        try std.testing.expectEqual(int_param, nat_param);
    }
}

test "oracle 9I.1b4: pushMapEffectOamSprite and drawActiveMapEffectOverlays" {
    resetWram();
    const ws = seedMapDimensions(20, 16);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);
    for (1..5) |a| {
        const ea = entity_tbl +% @as(u32, @intCast(a)) *% @as(u32, types.entity_stride);
        rt.bus_write8(ea +% @offsetOf(types.UnitEntity, "army_id"), @intCast(a));
    }

    // 1. pushMapEffectOamSprite (0x0802222C): fog=0 vs fog=1, negative screen offset, count=0x7F vs 0x80
    const city_desc = rt.bus_read32(types.addr.map_effect_oam_city);
    const row3 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 3));
    const row4 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 4));
    rt.bus_write8(types.MapWorkspace.fogLayerAddr(ws, 1) +% @as(u32, row3) +% 2, 0); // shrouded (off-left for 2nd test)
    rt.bus_write8(types.MapWorkspace.fogLayerAddr(ws, 1) +% @as(u32, row3) +% 3, 0); // shrouded (in-viewport)
    rt.bus_write8(types.MapWorkspace.fogLayerAddr(ws, 1) +% @as(u32, row4) +% 5, 1); // visible
    rt.bus_write16(ws +% types.CameraState.cam_px_x_off, 48);
    rt.bus_write16(ws +% types.CameraState.cam_px_y_off, 32);

    for ([_]struct { x: i16, y: i16, init_cnt: u16 }{
        .{ .x = 2, .y = 3, .init_cnt = 0 },     // fog=0, negative x px (-16)
        .{ .x = 5, .y = 4, .init_cnt = 4 },     // fog=1, positive px
        .{ .x = 5, .y = 4, .init_cnt = 0x7F },  // last valid slot 127
        .{ .x = 5, .y = 4, .init_cnt = 0x80 },  // full: must early-return
    }) |tc| {
        var zero_oam: [128 * 8]u8 = undefined;
        @memset(&zero_oam, 0);

        writeBytes(types.addr.oam_attr_table, &zero_oam);
        rt.bus_write16(types.addr.oam_debug_count_2f60, tc.init_cnt);
        map.pushMapEffectOamSpriteNative(tc.x, tc.y, city_desc);
        const nat_cnt = rt.bus_read16(types.addr.oam_debug_count_2f60);
        var nat_oam: [128 * 8]u8 = undefined;
        readBytes(types.addr.oam_attr_table, &nat_oam);

        writeBytes(types.addr.oam_attr_table, &zero_oam);
        rt.bus_write16(types.addr.oam_debug_count_2f60, tc.init_cnt);
        _ = runInterp(0x0802222C, .{ @bitCast(@as(i32, tc.x)), @bitCast(@as(i32, tc.y)), city_desc, 0 });
        const int_cnt = rt.bus_read16(types.addr.oam_debug_count_2f60);
        var int_oam: [128 * 8]u8 = undefined;
        readBytes(types.addr.oam_attr_table, &int_oam);

        try std.testing.expectEqual(int_cnt, nat_cnt);
        try std.testing.expectEqualSlices(u8, &int_oam, &nat_oam);
    }

    // 2. drawActiveMapEffectOverlays (0x08022328): City(0x06), Base(0x0A), Airport(0x0B), Port(0x0E fog0/1), HQ(0x08), out-of-view, 0xFF end
    const entries = [_][4]u8{
        .{ (1 << 5) | 0x06, 4, 3, 0 }, // Army 1 City in viewport
        .{ (2 << 5) | 0x0A, 6, 4, 0 }, // Army 2 Base in viewport
        .{ (3 << 5) | 0x0B, 7, 5, 0 }, // Army 3 Airport in viewport
        .{ (2 << 5) | 0x0E, 3, 3, 0 }, // Army 2 Port in shrouded tile (3,3) inside viewport
        .{ (2 << 5) | 0x0E, 5, 4, 0 }, // Army 2 Port in visible tile (5,4)
        .{ (1 << 5) | 0x08, 8, 6, 0 }, // Army 1 HQ in viewport
        .{ (1 << 5) | 0x06, 0, 0, 0 }, // Off-screen left/top culled
        .{ 0xFF, 0, 0, 0 },            // Sentinel terminator
    };
    for (entries, 0..) |e, idx| {
        const addr = types.addr.map_effect_overlay_list +% @as(u32, @intCast(idx)) *% 4;
        for (e, 0..) |b, k| rt.bus_write8(addr +% @as(u32, @intCast(k)), b);
    }

    var zero_oam: [128 * 8]u8 = undefined;
    @memset(&zero_oam, 0);

    writeBytes(types.addr.oam_attr_table, &zero_oam);
    rt.bus_write16(types.addr.oam_debug_count_2f60, 0);
    map.drawActiveMapEffectOverlaysNative();
    const nat_ov_cnt = rt.bus_read16(types.addr.oam_debug_count_2f60);
    var nat_ov_oam: [128 * 8]u8 = undefined;
    readBytes(types.addr.oam_attr_table, &nat_ov_oam);

    writeBytes(types.addr.oam_attr_table, &zero_oam);
    rt.bus_write16(types.addr.oam_debug_count_2f60, 0);
    _ = runInterp(0x08022328, .{ 0, 0, 0, 0 });
    const int_ov_cnt = rt.bus_read16(types.addr.oam_debug_count_2f60);
    var int_ov_oam: [128 * 8]u8 = undefined;
    readBytes(types.addr.oam_attr_table, &int_ov_oam);

    try std.testing.expectEqual(int_ov_cnt, nat_ov_cnt);
    try std.testing.expect(nat_ov_cnt == 6);
    try std.testing.expectEqualSlices(u8, &int_ov_oam, &nat_ov_oam);
}

test "oracle 9I.1b4: configWeatherFogBlendRegs, hide/reveal unit vision, hasAlliedUnitAtTile & isUnitVisibleWithAllies" {
    resetWram();
    const ws = seedMapDimensions(16, 12);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);

    // 1. configWeatherFogBlendRegs (0x08021FC8) across weather 0 (clear), 1 (rain), 2 (snow)
    for ([_]u8{ 0, 1, 2 }) |w| {
        const setupBlend = struct {
            fn s(weather: u8) void {
                rt.bus_write8(types.addr.bg0_cnt_shadow, 0xFF);
                rt.bus_write8(types.addr.bg1_cnt_shadow, 0xAA);
                rt.bus_write8(types.addr.bg2_cnt_shadow, 0x55);
                rt.bus_write8(types.addr.bg3_cnt_shadow, 0x00);
                rt.bus_write16(types.addr.ui_blend_ctrl, 0x00C0);
                rt.bus_write16(types.addr.dispcnt_shadow, 0xFFFF);
                rt.bus_write16(types.addr.bldcnt_shadow, 0x1234);
                rt.bus_write16(types.addr.bldalpha_shadow, 0x5678);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, weather);
            }
        }.s;

        setupBlend(w);
        map.configWeatherFogBlendRegsNative();
        const nat = [10]u16{
            rt.bus_read8(types.addr.bg0_cnt_shadow),
            rt.bus_read8(types.addr.bg1_cnt_shadow),
            rt.bus_read8(types.addr.bg2_cnt_shadow),
            rt.bus_read8(types.addr.bg3_cnt_shadow),
            rt.bus_read16(types.addr.ui_blend_ctrl),
            rt.bus_read16(types.addr.co_fade_level_1e60),
            rt.bus_read16(types.addr.co_fade_inv_2f30),
            rt.bus_read16(types.addr.dispcnt_shadow),
            rt.bus_read16(types.addr.bldcnt_shadow),
            rt.bus_read16(types.addr.bldalpha_shadow),
        };

        setupBlend(w);
        _ = runInterp(0x08021FC8, .{ 0, 0, 0, 0 });
        const int = [10]u16{
            rt.bus_read8(types.addr.bg0_cnt_shadow),
            rt.bus_read8(types.addr.bg1_cnt_shadow),
            rt.bus_read8(types.addr.bg2_cnt_shadow),
            rt.bus_read8(types.addr.bg3_cnt_shadow),
            rt.bus_read16(types.addr.ui_blend_ctrl),
            rt.bus_read16(types.addr.co_fade_level_1e60),
            rt.bus_read16(types.addr.co_fade_inv_2f30),
            rt.bus_read16(types.addr.dispcnt_shadow),
            rt.bus_read16(types.addr.bldcnt_shadow),
            rt.bus_read16(types.addr.bldalpha_shadow),
        };
        try std.testing.expectEqualSlices(u16, &int, &nat);
    }

    // 2. hideUnitAndRemoveVision (0x08023908) & revealUnitAndAddVision (0x08023940)
    // Army 1 Recon (type 2, vision 5) at (6, 6); fog_enabled 0 vs 1
    for (1..5) |a| {
        const ea = entity_tbl +% @as(u32, @intCast(a)) *% @as(u32, types.entity_stride);
        rt.bus_write8(ea +% @offsetOf(types.UnitEntity, "co_id"), 1);
        rt.bus_write8(ea +% @offsetOf(types.UnitEntity, "active_flag"), 0);
        rt.bus_write8(ea +% @offsetOf(types.UnitEntity, "flags_1c"), if (a == 1 or a == 3) 2 else 0);
    }
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
    rt.bus_write16(types.addr.fog_layer_primary_idx, 0);
    rt.bus_write16(types.addr.fog_layer_secondary_idx, 1);
    var ty: u16 = 0;
    while (ty < 12) : (ty += 1) {
        const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, ty));
        var tx: u16 = 0;
        while (tx < 16) : (tx += 1) {
            const cell = @as(u32, row) +% tx;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell), 0x01); // Plains
            rt.bus_write8(types.MapWorkspace.fogLayerAddr(ws, 0) +% cell, 1);
            rt.bus_write8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell, 1);
        }
    }
    const u_slot1 = unit_list +% 1 *% @as(u32, types.unit_record_stride);
    rt.bus_write8(u_slot1 +% @offsetOf(types.UnitRecord, "unit_type"), 2);
    rt.bus_write8(u_slot1 +% @offsetOf(types.UnitRecord, "tile_x"), 6);
    rt.bus_write8(u_slot1 +% @offsetOf(types.UnitRecord, "tile_y"), 6);

    for ([_]u8{ 0, 1 }) |fog_on| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, fog_on);
        var nat_fog: [0x508]u8 = undefined;
        var int_fog: [0x508]u8 = undefined;

        // hideUnitAndRemoveVision
        rt.bus_write8(u_slot1 +% @offsetOf(types.UnitRecord, "status"), 0);
        @memset(&nat_fog, 2);
        writeBytes(types.MapWorkspace.fogLayerAddr(ws, 0), &nat_fog);
        map.hideUnitAndRemoveVisionNative(1);
        const nat_h_st = rt.bus_read8(u_slot1 +% @offsetOf(types.UnitRecord, "status"));
        readBytes(types.MapWorkspace.fogLayerAddr(ws, 0), &nat_fog);

        rt.bus_write8(u_slot1 +% @offsetOf(types.UnitRecord, "status"), 0);
        @memset(&int_fog, 2);
        writeBytes(types.MapWorkspace.fogLayerAddr(ws, 0), &int_fog);
        _ = runInterp(0x08023908, .{ 1, 0, 0, 0 });
        const int_h_st = rt.bus_read8(u_slot1 +% @offsetOf(types.UnitRecord, "status"));
        readBytes(types.MapWorkspace.fogLayerAddr(ws, 0), &int_fog);
        try std.testing.expectEqual(int_h_st, nat_h_st);
        try std.testing.expectEqualSlices(u8, &int_fog, &nat_fog);

        // revealUnitAndAddVision
        rt.bus_write8(u_slot1 +% @offsetOf(types.UnitRecord, "status"), types.UnitRecord.status_hidden_mask);
        @memset(&nat_fog, 1);
        writeBytes(types.MapWorkspace.fogLayerAddr(ws, 0), &nat_fog);
        map.revealUnitAndAddVisionNative(1);
        const nat_r_st = rt.bus_read8(u_slot1 +% @offsetOf(types.UnitRecord, "status"));
        readBytes(types.MapWorkspace.fogLayerAddr(ws, 0), &nat_fog);

        rt.bus_write8(u_slot1 +% @offsetOf(types.UnitRecord, "status"), types.UnitRecord.status_hidden_mask);
        @memset(&int_fog, 1);
        writeBytes(types.MapWorkspace.fogLayerAddr(ws, 0), &int_fog);
        _ = runInterp(0x08023940, .{ 1, 0, 0, 0 });
        const int_r_st = rt.bus_read8(u_slot1 +% @offsetOf(types.UnitRecord, "status"));
        readBytes(types.MapWorkspace.fogLayerAddr(ws, 0), &int_fog);
        try std.testing.expectEqual(int_r_st, nat_r_st);
        try std.testing.expectEqualSlices(u8, &int_fog, &nat_fog);
    }

    // 3. hasAlliedUnitAtTile (0x08023BA0) & isUnitVisibleWithAllies (0x08023BFC) with real map.hasAlliedUnitAtTile
    const r4 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 4));
    const r5 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 5));
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, @as(u32, r4) +% 4), 0); // empty
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, @as(u32, r5) +% 4), 1); // Army 1 (flags_1c=2)
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, @as(u32, r5) +% 5), 65); // Army 2 (flags_1c=0)
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, @as(u32, r4) +% 5), 129); // Army 3 (flags_1c=2)

    for ([_][2]i16{ .{ 4, 4 }, .{ 4, 5 }, .{ 5, 5 }, .{ 5, 4 } }) |pt| {
        const nat = map.hasAlliedUnitAtTileNative(pt[0], pt[1]);
        const int: u8 = @truncate(runInterp(0x08023BA0, .{ @bitCast(@as(i32, pt[0])), @bitCast(@as(i32, pt[1])), 0, 0 }));
        try std.testing.expectEqual(int, nat);
    }

    // Submerged Army 2 unit (slot 66, status=0x20) checked against cardinal neighbors and boundary
    const enemy_sub = unit_list +% 66 *% @as(u32, types.unit_record_stride);
    rt.bus_write8(enemy_sub +% @offsetOf(types.UnitRecord, "unit_type"), 24);
    rt.bus_write8(enemy_sub +% @offsetOf(types.UnitRecord, "status"), types.UnitRecord.status_submerged_mask);
    for ([_][2]i16{ .{ 5, 5 }, .{ 6, 5 }, .{ 3, 5 }, .{ 9, 9 }, .{ 0, 0 } }) |pt| {
        const nat_vis = battle.isUnitVisibleWithAlliesNative(enemy_sub, @bitCast(pt[0]), pt[1]);
        const int_vis: u8 = @truncate(runInterp(0x08023BFC, .{ enemy_sub, @as(u16, @bitCast(pt[0])), @bitCast(@as(i32, pt[1])), 0 }));
        try std.testing.expectEqual(int_vis, nat_vis);
    }
}

// ---------------------------------------------------------------------------
// Phase 9I.2 Batch 1 — Lower unit.zig Functions (0x08024124..0x08026750)
// ---------------------------------------------------------------------------

test "oracle 9I.2-b1: copyArmyUnitSlice, pickRandomAllowedCoId, fillEmptyArmySlotsWithRandomAiCos, initAllArmyEntitiesAndCounts" {
    resetWram();
    const ws = seedMapDimensions(12, 10);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);

    // 1. copyArmyUnitSliceNative (0x08024774)
    const src_buf = ws +% 0x5000;
    for (0..64) |i| {
        const off = @as(u32, @intCast(i)) *% @as(u32, types.unit_record_stride);
        rt.bus_write32(src_buf +% off +% 0, 0x1020_3000 +% @as(u32, @intCast(i)));
        rt.bus_write32(src_buf +% off +% 4, 0x4050_6000 +% @as(u32, @intCast(i)));
        rt.bus_write32(src_buf +% off +% 8, 0x7080_9000 +% @as(u32, @intCast(i)));
    }
    for ([_]u32{ 1, 2, 4 }) |army_slot| {
        const dst_slice = unit_list +% (army_slot - 1) *% 0x300;
        var nat_slice: [0x300]u8 = undefined;
        var int_slice: [0x300]u8 = undefined;

        for (0..0x300) |k| rt.bus_write8(dst_slice +% @as(u32, @intCast(k)), 0xAA);
        unit.copyArmyUnitSliceNative(src_buf, army_slot);
        readBytes(dst_slice, &nat_slice);

        for (0..0x300) |k| rt.bus_write8(dst_slice +% @as(u32, @intCast(k)), 0xAA);
        _ = runInterp(0x08024774, .{ src_buf, army_slot, 0, 0 });
        readBytes(dst_slice, &int_slice);

        try std.testing.expectEqualSlices(u8, &int_slice, &nat_slice);
        try std.testing.expectEqual(@as(u32, 0x1020_3000), rt.bus_read32(dst_slice));
    }

    // 2. pickRandomAllowedCoIdNative (0x080247A4)
    const allowed = [_]u8{ 1, 3, 5, 7, 11, 0xFF };
    writeBytes(types.addr.allowed_co_list_buf, &allowed);
    for ([_]u32{ 0x1234_5678, 0xCAFE_BABE, 0x0000_0007 }) |seed| {
        rt.bus_write32(types.addr.rng_seed, seed);
        const nat_co = unit.pickRandomAllowedCoIdNative();
        const nat_rng = rt.bus_read32(types.addr.rng_seed);

        rt.bus_write32(types.addr.rng_seed, seed);
        const int_co: u8 = @truncate(runInterp(0x080247A4, .{ 0, 0, 0, 0 }));
        const int_rng = rt.bus_read32(types.addr.rng_seed);

        try std.testing.expectEqual(int_co, nat_co);
        try std.testing.expectEqual(int_rng, nat_rng);
    }

    // 3. fillEmptyArmySlotsWithRandomAiCosNative (0x080247DC)
    // Map ID 1 has 2 players in tile_info_table; map ID 11 (or test map_id 1 & 2)
    for ([_]u8{ 1, 5 }) |mid| {
        const seedUi = struct {
            fn s(m: u8) void {
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off, m);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.controllers_base_off +% 1, 1); // human slot 1
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.controllers_base_off +% 2, 0); // empty -> fill
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.controllers_base_off +% 3, 0); // empty -> fill
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.controllers_base_off +% 4, 0); // empty -> fill
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_ids_base_off +% 1, 1);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_ids_base_off +% 2, 0);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_ids_base_off +% 3, 0);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_ids_base_off +% 4, 0);
                rt.bus_write32(types.addr.rng_seed, 0xDEAD_BEEF);
            }
        }.s;

        seedUi(mid);
        unit.fillEmptyArmySlotsWithRandomAiCosNative();
        var nat_ui: [16]u8 = undefined;
        readBytes(types.addr.battle_ui_state +% types.BattleUiState.controllers_base_off, &nat_ui);
        const nat_rng2 = rt.bus_read32(types.addr.rng_seed);

        seedUi(mid);
        _ = runInterp(0x080247DC, .{ 0, 0, 0, 0 });
        var int_ui: [16]u8 = undefined;
        readBytes(types.addr.battle_ui_state +% types.BattleUiState.controllers_base_off, &int_ui);
        const int_rng2 = rt.bus_read32(types.addr.rng_seed);

        try std.testing.expectEqualSlices(u8, &int_ui, &nat_ui);
        try std.testing.expectEqual(int_rng2, nat_rng2);
    }

    // 4. initAllArmyEntitiesAndCountsNative (0x08024EE8)
    for ([_]struct { active_armies: u8, co_on: u8 }{
        .{ .active_armies = 2, .co_on = 1 },
        .{ .active_armies = 4, .co_on = 0 },
    }) |cfg| {
        const seedInit = struct {
            fn s(w: u32, ul: u32, et: u32, act: u8, co_on: u8) void {
                rt.bus_write8(w +% types.map_meta_473b_off, act);
                for (1..5) |a| {
                    rt.bus_write8(types.addr.army_alive_table +% @as(u32, @intCast(a)), 1);
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.army_ids_base_off +% @as(u32, @intCast(a)), @intCast(a));
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.controllers_base_off +% @as(u32, @intCast(a)), if (a <= act) 1 else 0);
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_ids_base_off +% @as(u32, @intCast(a)), @intCast(a + 2));
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.team_ids_base_off +% @as(u32, @intCast(a)), @intCast(a & 1));
                }
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_on);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_powers_enabled_off, 1);
                for (0..5) |a| {
                    const ea = et +% @as(u32, @intCast(a)) *% @as(u32, types.entity_stride);
                    for (0..types.entity_stride) |k| rt.bus_write8(ea +% @as(u32, @intCast(k)), 0);
                }
                for (0..256) |u| rt.bus_write8(ul +% @as(u32, @intCast(u)) *% @as(u32, types.unit_record_stride), 0);
                // Seed units across armies 1, 2, 3
                rt.bus_write8(ul +% 1 *% @as(u32, types.unit_record_stride), 1);
                rt.bus_write8(ul +% 2 *% @as(u32, types.unit_record_stride), 1);
                rt.bus_write8(ul +% 65 *% @as(u32, types.unit_record_stride), 6);
                rt.bus_write8(ul +% 130 *% @as(u32, types.unit_record_stride), 10);
            }
        }.s;

        seedInit(ws, unit_list, entity_tbl, cfg.active_armies, cfg.co_on);
        unit.initAllArmyEntitiesAndCountsNative();
        var nat_ent: [5 * types.entity_stride]u8 = undefined;
        readBytes(entity_tbl, &nat_ent);
        var nat_alive: [5]u8 = undefined;
        readBytes(types.addr.army_alive_table, &nat_alive);
        const nat_pow = rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.co_powers_enabled_off);

        seedInit(ws, unit_list, entity_tbl, cfg.active_armies, cfg.co_on);
        _ = runInterp(0x08024EE8, .{ 0, 0, 0, 0 });
        var int_ent: [5 * types.entity_stride]u8 = undefined;
        readBytes(entity_tbl, &int_ent);
        var int_alive: [5]u8 = undefined;
        readBytes(types.addr.army_alive_table, &int_alive);
        const int_pow = rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.co_powers_enabled_off);

        try std.testing.expectEqualSlices(u8, &int_ent, &nat_ent);
        try std.testing.expectEqualSlices(u8, &int_alive, &nat_alive);
        try std.testing.expectEqual(int_pow, nat_pow);
    }
}

test "oracle 9I.2-b1: purchaseAndSpawnUnitAtTile, destroyUnitAndCargo, awardArmyParDaysBonus" {
    resetWram();
    const ws = seedMapDimensions(12, 10);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);

    // 1. purchaseAndSpawnUnitAtTileNative (0x080243DC): insufficient funds vs sufficient funds
    for ([_]u32{ 500, 10_000 }) |gold| {
        const seedPurchase = struct {
            fn s(w: u32, ul: u32, et: u32, g: u32) void {
                for (0..256) |u| rt.bus_write8(ul +% @as(u32, @intCast(u)) *% @as(u32, types.unit_record_stride), 0);
                for (0..120) |c| {
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(w, types.MapWorkspace.unit_layer_off, @intCast(c)), 0);
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(w, types.MapWorkspace.unit_occupancy_layer_off, @intCast(c)), 0);
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(w, types.MapWorkspace.fog_overlay_layer_off, @intCast(c)), 0x01);
                }
                rt.bus_write16(types.addr.active_cursor_state, 1);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
                const ea = et +% 1 *% @as(u32, types.entity_stride);
                rt.bus_write32(ea +% @offsetOf(types.UnitEntity, "gold"), g);
                rt.bus_write32(ea +% @offsetOf(types.UnitEntity, "total_spent"), 0);
                rt.bus_write8(ea +% types.UnitEntity.co_id_off, 1); // Andy (100% deploy cost)
                rt.bus_write8(ea +% types.UnitEntity.active_flag_off, 0);
                rt.bus_write8(ea +% types.UnitEntity.flags_1c_off, 2);
            }
        }.s;

        seedPurchase(ws, unit_list, entity_tbl, gold);
        const nat_cost = unit.purchaseAndSpawnUnitAtTileNative(4, 5, 6); // Tank (7000)
        const ea = entity_tbl +% 1 *% @as(u32, types.entity_stride);
        const nat_gold = rt.bus_read32(ea +% @offsetOf(types.UnitEntity, "gold"));
        const nat_spent = rt.bus_read32(ea +% @offsetOf(types.UnitEntity, "total_spent"));
        const nat_u1 = rt.bus_read8(unit_list +% 1 *% @as(u32, types.unit_record_stride));

        seedPurchase(ws, unit_list, entity_tbl, gold);
        const int_cost = runInterp(0x080243DC, .{ 4, 5, 6, 0 });
        const int_gold = rt.bus_read32(ea +% @offsetOf(types.UnitEntity, "gold"));
        const int_spent = rt.bus_read32(ea +% @offsetOf(types.UnitEntity, "total_spent"));
        const int_u1 = rt.bus_read8(unit_list +% 1 *% @as(u32, types.unit_record_stride));

        try std.testing.expectEqual(int_cost, nat_cost);
        try std.testing.expectEqual(int_gold, nat_gold);
        try std.testing.expectEqual(int_spent, nat_spent);
        try std.testing.expectEqual(int_u1, nat_u1);
    }

    // 2. destroyUnitAndCargoNative (0x0802430C): Lander carrying two units
    const seedDestroy = struct {
        fn s(ul: u32, et: u32) void {
            for (0..256) |u| rt.bus_write8(ul +% @as(u32, @intCast(u)) *% @as(u32, types.unit_record_stride), 0);
            const lander = ul +% 2 *% @as(u32, types.unit_record_stride);
            rt.bus_write8(lander +% 0, 23); // Lander
            rt.bus_write8(lander +% 4, 100);
            rt.bus_write8(lander +% 7, 3); // cargo_a
            rt.bus_write8(lander +% 8, 4); // cargo_b
            const c3 = ul +% 3 *% @as(u32, types.unit_record_stride);
            rt.bus_write8(c3 +% 0, 1); // Inf
            rt.bus_write8(c3 +% 4, 85);
            const c4 = ul +% 4 *% @as(u32, types.unit_record_stride);
            rt.bus_write8(c4 +% 0, 6); // Tank
            rt.bus_write8(c4 +% 4, 50);
            const ea1 = et +% 1 *% @as(u32, types.entity_stride);
            rt.bus_write8(ea1 +% types.UnitEntity.units_lost_base_off +% 23, 0);
            rt.bus_write8(ea1 +% types.UnitEntity.units_lost_base_off +% 1, 98); // test cap at 99
            rt.bus_write8(ea1 +% types.UnitEntity.units_lost_base_off +% 6, 99); // stays 99
            rt.bus_write16(types.addr.defeat_vip_army_flag, 0);
        }
    }.s;

    seedDestroy(unit_list, entity_tbl);
    unit.destroyUnitAndCargoNative(2);
    var nat_ul: [6 * types.unit_record_stride]u8 = undefined;
    readBytes(unit_list, &nat_ul);
    const ea1 = entity_tbl +% 1 *% @as(u32, types.entity_stride);
    const nat_losses = [3]u8{
        rt.bus_read8(ea1 +% types.UnitEntity.units_lost_base_off +% 23),
        rt.bus_read8(ea1 +% types.UnitEntity.units_lost_base_off +% 1),
        rt.bus_read8(ea1 +% types.UnitEntity.units_lost_base_off +% 6),
    };

    seedDestroy(unit_list, entity_tbl);
    _ = runInterp(0x0802430C, .{ 2, 0, 0, 0 });
    var int_ul: [6 * types.unit_record_stride]u8 = undefined;
    readBytes(unit_list, &int_ul);
    const int_losses = [3]u8{
        rt.bus_read8(ea1 +% types.UnitEntity.units_lost_base_off +% 23),
        rt.bus_read8(ea1 +% types.UnitEntity.units_lost_base_off +% 1),
        rt.bus_read8(ea1 +% types.UnitEntity.units_lost_base_off +% 6),
    };
    try std.testing.expectEqualSlices(u8, &int_ul, &nat_ul);
    try std.testing.expectEqualSlices(u8, &int_losses, &nat_losses);

    // 3. awardArmyParDaysBonusNative (0x08024BD0) — par_days for map 1, test day < par, == par, > par
    const par1 = rt.bus_read16(types.addr.tile_info_table +% 1 *% types.tile_info_stride +% types.tile_info_par_days_off);
    for ([_]u16{ 1, par1, par1 + 3, par1 + 5 }) |day| {
        rt.bus_write16(types.addr.day_counter, day);
        unit.awardArmyParDaysBonusNative(1, 1);
        _ = runInterp(0x08024BD0, .{ 1, 1, 0, 0 });
    }
}

test "oracle 9I.2-b1: range target collectors, load action, and turn weather/reset" {
    resetWram();
    const ws = seedMapDimensions(8, 8);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);
    const cand_buf = ws +% 0x5000;
    const node_buf = ws +% 0x5200;
    const reach_buf = ws +% 0x5400;

    rt.bus_write32(types.addr.ai_attack_candidates_ptr, cand_buf);
    rt.bus_write32(types.addr.ai_node_list_ptr, node_buf);
    for (0..8) |y| {
        rt.bus_write32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2), reach_buf +% @as(u32, @intCast(y)) * 8);
    }

    const setTile = struct {
        fn s(mws: u32, x: u16, y: u16, occ: u8, terr_ov: u8, vis0: u8, reach: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(mws, y));
            const cell = @as(u32, row) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(mws, types.MapWorkspace.unit_layer_off, cell), occ);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(mws, types.MapWorkspace.unit_occupancy_layer_off, cell), 0);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(mws, types.MapWorkspace.fog_overlay_layer_off, cell), terr_ov);
            rt.bus_write8(types.MapWorkspace.fogLayerAddr(mws, 0) +% cell, vis0);
            rt.bus_write8(mws +% 0x5400 +% @as(u32, y) * 8 +% @as(u32, x), reach);
        }
    }.s;

    for (0..8) |y| {
        for (0..8) |x| {
            setTile(ws, @intCast(x), @intCast(y), 0, 0x01, 1, 0xFF);
        }
    }

    // Seed entities 1 (Army 1, team 0) & 2 (Army 2, team 1)
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write16(types.addr.active_army_owner_mask, 1 << 5);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
    _ = seedEntity(1, 1, 0, 2);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% types.UnitEntity.team_id_off, 0);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% types.UnitEntity.ally_mask_off, 1);
    _ = seedEntity(2, 5, 0, 0);
    rt.bus_write8(entity_tbl +% 2 *% @as(u32, types.entity_stride) +% types.UnitEntity.team_id_off, 1);
    rt.bus_write8(entity_tbl +% 2 *% @as(u32, types.entity_stride) +% types.UnitEntity.ally_mask_off, 2);

    // Units:
    // 1: Tank at (2, 2)
    const unit1 = unit_list +% 1 *% @as(u32, types.unit_record_stride);
    rt.bus_write8(unit1 +% 0, 6);
    rt.bus_write8(unit1 +% 2, 2);
    rt.bus_write8(unit1 +% 3, 2);
    rt.bus_write8(unit1 +% 4, 100);
    rt.bus_write8(unit1 +% 6, 10); // low fuel -> suppliable
    // 2: Infantry at (3, 3)
    const unit2 = unit_list +% 2 *% @as(u32, types.unit_record_stride);
    rt.bus_write8(unit2 +% 0, 1);
    rt.bus_write8(unit2 +% 2, 3);
    rt.bus_write8(unit2 +% 3, 3);
    rt.bus_write8(unit2 +% 4, 100);
    rt.bus_write8(unit2 +% 6, 99);
    // 3: APC at (4, 3) (unit type 7 = APC, cap=1, carries Infantry/Mech)
    const unit3 = unit_list +% 3 *% @as(u32, types.unit_record_stride);
    rt.bus_write8(unit3 +% 0, 7);
    rt.bus_write8(unit3 +% 2, 4);
    rt.bus_write8(unit3 +% 3, 3);
    rt.bus_write8(unit3 +% 4, 100);
    rt.bus_write8(unit3 +% 6, 70);
    // 65: Enemy Infantry at (3, 2)
    const unit65 = unit_list +% 65 *% @as(u32, types.unit_record_stride);
    rt.bus_write8(unit65 +% 0, 1);
    rt.bus_write8(unit65 +% 2, 3);
    rt.bus_write8(unit65 +% 3, 2);
    rt.bus_write8(unit65 +% 4, 100);
    rt.bus_write8(unit65 +% 6, 99);

    setTile(ws, 2, 2, 1, 0x01, 1, 0);
    setTile(ws, 3, 2, 65, 0x01, 1, 1); // enemy in range
    setTile(ws, 3, 3, 2, (0 << 5) | 0x06, 0, 2); // neutral city, fog=0
    setTile(ws, 4, 3, 3, (2 << 5) | 0x0E, 0, 3); // enemy base, APC, fog=0

    // 1. collectAttackTargetsInRangeNative (0x08025C70)
    rt.bus_write8(types.addr.selected_unit_idx, 1);
    rt.bus_write32(types.addr.active_unit_ptr, unit1);
    rt.bus_write16(types.addr.unit_move_target, 2);
    rt.bus_write16(types.addr.unit_move_target +% 2, 2);
    for (0..32) |k| rt.bus_write8(cand_buf +% @as(u32, @intCast(k)), 0xCC);
    const n_atk = unit.collectAttackTargetsInRangeNative();
    var nat_atk: [32]u8 = undefined;
    readBytes(cand_buf, &nat_atk);

    for (0..32) |k| rt.bus_write8(cand_buf +% @as(u32, @intCast(k)), 0xCC);
    const i_atk: i32 = @bitCast(runInterp(0x08025C70, .{ 0, 0, 0, 0 }));
    var int_atk: [32]u8 = undefined;
    readBytes(cand_buf, &int_atk);
    try std.testing.expectEqual(i_atk, n_atk);
    try std.testing.expectEqual(@as(i32, 1), n_atk);
    try std.testing.expectEqualSlices(u8, &int_atk, &nat_atk);

    // 2. collectFogHiddenTargetsInRangeNative (0x08025D48)
    for (0..32) |k| rt.bus_write8(cand_buf +% @as(u32, @intCast(k)), 0xCC);
    const n_fog = unit.collectFogHiddenTargetsInRangeNative();
    var nat_fog: [32]u8 = undefined;
    readBytes(cand_buf, &nat_fog);

    for (0..32) |k| rt.bus_write8(cand_buf +% @as(u32, @intCast(k)), 0xCC);
    const i_fog: i32 = @bitCast(runInterp(0x08025D48, .{ 0, 0, 0, 0 }));
    var int_fog: [32]u8 = undefined;
    readBytes(cand_buf, &int_fog);
    try std.testing.expectEqual(i_fog, n_fog);
    try std.testing.expectEqualSlices(u8, &int_fog, &nat_fog);

    // 3. collectCaptureTargetsInRangeNative (0x08025DFC) — Tank (0) and Infantry (>0)
    for ([_]u32{ unit1, unit2 }) |au| {
        rt.bus_write32(types.addr.active_unit_ptr, au);
        for (0..24) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xAA);
        const n_cap = unit.collectCaptureTargetsInRangeNative();
        var nat_cap: [24]u8 = undefined;
        readBytes(node_buf, &nat_cap);

        for (0..24) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xAA);
        const i_cap: i32 = @bitCast(runInterp(0x08025DFC, .{ 0, 0, 0, 0 }));
        var int_cap: [24]u8 = undefined;
        readBytes(node_buf, &int_cap);

        try std.testing.expectEqual(i_cap, n_cap);
        try std.testing.expectEqualSlices(u8, &int_cap, &nat_cap);
    }

    // 4. collectLoadableTransportsInRangeNative (0x08025EC4)
    rt.bus_write8(types.addr.selected_unit_idx, 2);
    rt.bus_write32(types.addr.active_unit_ptr, unit2);
    for (0..32) |k| rt.bus_write8(cand_buf +% @as(u32, @intCast(k)), 0xCC);
    const n_load = unit.collectLoadableTransportsInRangeNative();
    var nat_load: [32]u8 = undefined;
    readBytes(cand_buf, &nat_load);

    for (0..32) |k| rt.bus_write8(cand_buf +% @as(u32, @intCast(k)), 0xCC);
    const i_load: i32 = @bitCast(runInterp(0x08025EC4, .{ 0, 0, 0, 0 }));
    var int_load: [32]u8 = undefined;
    readBytes(cand_buf, &int_load);
    try std.testing.expectEqual(i_load, n_load);
    try std.testing.expectEqual(@as(i32, 1), n_load);
    try std.testing.expectEqualSlices(u8, &int_load, &nat_load);

    // 5. collectSupplyTargetsInRangeNative (0x08025F80) — canSupplyUnitAtTile reads unit_occupancy_layer_off (0x051A)
    const cell_2_2 = @as(u32, rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 2))) +% 2;
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell_2_2), 1);
    rt.bus_write8(types.addr.selected_unit_idx, 3);
    rt.bus_write32(types.addr.active_unit_ptr, unit3);
    for (0..32) |k| rt.bus_write8(cand_buf +% @as(u32, @intCast(k)), 0xCC);
    const n_sup = unit.collectSupplyTargetsInRangeNative();
    const n_sup_term = rt.bus_read16(cand_buf +% @as(u32, @intCast(n_sup * 8)));

    for (0..32) |k| rt.bus_write8(cand_buf +% @as(u32, @intCast(k)), 0xCC);
    const i_sup: i32 = @bitCast(runInterp(0x08025F80, .{ 0, 0, 0, 0 }));
    const i_sup_term = rt.bus_read16(cand_buf +% @as(u32, @intCast(i_sup * 8)));
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell_2_2), 0);
    try std.testing.expectEqual(i_sup, n_sup);
    try std.testing.expectEqual(@as(i32, 1), n_sup);
    try std.testing.expectEqual(i_sup_term, n_sup_term);
    try std.testing.expectEqual(@as(u16, 0), n_sup_term);

    // 6. commitActiveUnitLoadActionNative (0x08026374) — cargo_a empty vs cargo_a occupied (reads unit_layer_off 0x0012 while 0x051A is 0)
    rt.bus_write16(types.addr.unit_move_target, 4);
    rt.bus_write16(types.addr.unit_move_target +% 2, 3);
    for ([_]u8{ 0, 1 }) |pre_cargo_a| {
        const seedLoad = struct {
            fn s(au: u32, tr: u32, sel: u8, pre_a: u8) void {
                rt.bus_write8(types.addr.selected_unit_idx, sel);
                rt.bus_write32(types.addr.active_unit_ptr, au);
                rt.bus_write8(au +% 1, 0);
                rt.bus_write8(tr +% 1, 0);
                rt.bus_write8(tr +% 7, pre_a);
                rt.bus_write8(tr +% 8, 0);
            }
        }.s;
        seedLoad(unit1, unit3, 1, pre_cargo_a);
        unit.commitActiveUnitLoadActionNative();
        const nat_st = [4]u8{ rt.bus_read8(unit1 +% 1), rt.bus_read8(unit3 +% 1), rt.bus_read8(unit3 +% 7), rt.bus_read8(unit3 +% 8) };

        seedLoad(unit1, unit3, 1, pre_cargo_a);
        _ = runInterp(0x08026374, .{ 0, 0, 0, 0 });
        const int_st = [4]u8{ rt.bus_read8(unit1 +% 1), rt.bus_read8(unit3 +% 1), rt.bus_read8(unit3 +% 7), rt.bus_read8(unit3 +% 8) };
        try std.testing.expectEqualSlices(u8, &int_st, &nat_st);
        if (pre_cargo_a == 0) {
            try std.testing.expectEqual(@as(u8, 1), nat_st[2]);
        } else {
            try std.testing.expectEqual(@as(u8, 1), nat_st[3]);
        }
    }

    // 7. advanceTurnWeatherAndResetUnitsNative (0x08026750)
    for ([_]u8{ 0, 1 }) |skip_f| {
        const seedAdv = struct {
            fn s(et: u32, u_a: u32, u_b: u32, sf: u8) void {
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, 0);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_mode_off, 1);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.base_weather_off, 0);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.pending_weather_off, 0x55);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, sf);
                rt.bus_write32(types.addr.rng_seed, 0xABCD_1234);
                rt.bus_write32(types.addr.action_cmd_packet_buf +% 8, 0);
                rt.bus_write16(types.addr.active_cursor_state, 1);
                rt.bus_write16(types.addr.active_army_unit_base, 0);
                rt.bus_write16(types.addr.cursor_tile_x, 6);
                rt.bus_write16(types.addr.cursor_tile_y, 7);
                const ea1 = et +% 1 *% @as(u32, types.entity_stride);
                rt.bus_write8(ea1 +% types.UnitEntity.saved_cursor_x_off, 0);
                rt.bus_write8(ea1 +% types.UnitEntity.saved_cursor_y_off, 0);
                rt.bus_write16(types.addr.turn_phase, 0);
                rt.bus_write8(u_a +% 1, 0x05);
                rt.bus_write8(u_b +% 1, 0x01);
            }
        }.s;

        seedAdv(entity_tbl, unit1, unit2, skip_f);
        unit.advanceTurnWeatherAndResetUnitsNative();
        const ea1 = entity_tbl +% 1 *% @as(u32, types.entity_stride);
        const nat_adv = [8]u32{
            rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.pending_weather_off),
            rt.bus_read32(types.addr.action_cmd_packet_buf +% 8),
            rt.bus_read8(ea1 +% types.UnitEntity.saved_cursor_x_off),
            rt.bus_read8(ea1 +% types.UnitEntity.saved_cursor_y_off),
            rt.bus_read16(types.addr.turn_phase),
            rt.bus_read8(unit1 +% 1),
            rt.bus_read8(unit2 +% 1),
            rt.bus_read32(types.addr.rng_seed),
        };

        seedAdv(entity_tbl, unit1, unit2, skip_f);
        _ = runInterp(0x08026750, .{ 0, 0, 0, 0 });
        const int_adv = [8]u32{
            rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.pending_weather_off),
            rt.bus_read32(types.addr.action_cmd_packet_buf +% 8),
            rt.bus_read8(ea1 +% types.UnitEntity.saved_cursor_x_off),
            rt.bus_read8(ea1 +% types.UnitEntity.saved_cursor_y_off),
            rt.bus_read16(types.addr.turn_phase),
            rt.bus_read8(unit1 +% 1),
            rt.bus_read8(unit2 +% 1),
            rt.bus_read32(types.addr.rng_seed),
        };
        try std.testing.expectEqualSlices(u32, &int_adv, &nat_adv);
    }
}

test "oracle 9I.2-b2: battle preview slide, CO fades, capture anim, gauge palette & UI procs" {
    resetWram();
    const ws = seedMapDimensions(8, 8);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);

    // 1. slideBattlePreviewRightNative (0x08026E34) & slideBattlePreviewLeftNative (0x08026E80)
    for ([_]i32{ -120, -87, -10, 0, 2, 3, 4, 158, 159, 160, 161, 250, 300 }) |start_x| {
        for ([_]u8{ 0, 1 }) |start_side| {
            rt.bus_write8(types.addr.battle_preview_slide_state, start_side);
            rt.bus_write32(types.addr.battle_preview_slide_state +% 4, @bitCast(start_x));
            battle.slideBattlePreviewRightNative();
            const nr_side = rt.bus_read8(types.addr.battle_preview_slide_state);
            const nr_x: i32 = @bitCast(rt.bus_read32(types.addr.battle_preview_slide_state +% 4));

            rt.bus_write8(types.addr.battle_preview_slide_state, start_side);
            rt.bus_write32(types.addr.battle_preview_slide_state +% 4, @bitCast(start_x));
            _ = runInterp(0x08026E34, .{ 0, 0, 0, 0 });
            const ir_side = rt.bus_read8(types.addr.battle_preview_slide_state);
            const ir_x: i32 = @bitCast(rt.bus_read32(types.addr.battle_preview_slide_state +% 4));
            try std.testing.expectEqual(ir_side, nr_side);
            try std.testing.expectEqual(ir_x, nr_x);

            rt.bus_write8(types.addr.battle_preview_slide_state, start_side);
            rt.bus_write32(types.addr.battle_preview_slide_state +% 4, @bitCast(start_x));
            battle.slideBattlePreviewLeftNative();
            const nl_side = rt.bus_read8(types.addr.battle_preview_slide_state);
            const nl_x: i32 = @bitCast(rt.bus_read32(types.addr.battle_preview_slide_state +% 4));

            rt.bus_write8(types.addr.battle_preview_slide_state, start_side);
            rt.bus_write32(types.addr.battle_preview_slide_state +% 4, @bitCast(start_x));
            _ = runInterp(0x08026E80, .{ 0, 0, 0, 0 });
            const il_side = rt.bus_read8(types.addr.battle_preview_slide_state);
            const il_x: i32 = @bitCast(rt.bus_read32(types.addr.battle_preview_slide_state +% 4));
            try std.testing.expectEqual(il_side, nl_side);
            try std.testing.expectEqual(il_x, nl_x);
        }
    }

    // 2. stepCoFadeOutProcNative (0x080279B8) & stepCoFadeInProcNative (0x08027A30)
    const proc_slot_2 = types.addr.proc_table +% 2 *% @as(u32, types.proc_slot_stride);
    rt.bus_write16(types.addr.active_proc_idx, 2);
    for ([_]i16{ 0, 7, 15, 31, 32 }) |timer_val| {
        const seedFade = struct {
            fn s(slot: u32, tv: i16) void {
                rt.bus_write16(slot +% @as(u32, @offsetOf(types.ProcSlot, "flags")), 1);
                rt.bus_write16(slot +% types.ProcSlot.timer_1e_off, @bitCast(tv));
                rt.bus_write16(types.addr.co_fade_level_1e60, 0x77);
                rt.bus_write16(types.addr.co_fade_inv_2f30, 0x88);
            }
        }.s;

        seedFade(proc_slot_2, timer_val);
        ui.stepCoFadeOutProcNative();
        const no = [4]u16{
            rt.bus_read16(types.addr.co_fade_level_1e60),
            rt.bus_read16(types.addr.co_fade_inv_2f30),
            rt.bus_read16(proc_slot_2 +% types.ProcSlot.timer_1e_off),
            rt.bus_read16(proc_slot_2 +% @as(u32, @offsetOf(types.ProcSlot, "flags"))),
        };
        seedFade(proc_slot_2, timer_val);
        _ = runInterp(0x080279B8, .{ 0, 0, 0, 0 });
        const io = [4]u16{
            rt.bus_read16(types.addr.co_fade_level_1e60),
            rt.bus_read16(types.addr.co_fade_inv_2f30),
            rt.bus_read16(proc_slot_2 +% types.ProcSlot.timer_1e_off),
            rt.bus_read16(proc_slot_2 +% @as(u32, @offsetOf(types.ProcSlot, "flags"))),
        };
        try std.testing.expectEqualSlices(u16, &io, &no);

        seedFade(proc_slot_2, timer_val);
        ui.stepCoFadeInProcNative();
        const ni = [4]u16{
            rt.bus_read16(types.addr.co_fade_level_1e60),
            rt.bus_read16(types.addr.co_fade_inv_2f30),
            rt.bus_read16(proc_slot_2 +% types.ProcSlot.timer_1e_off),
            rt.bus_read16(proc_slot_2 +% @as(u32, @offsetOf(types.ProcSlot, "flags"))),
        };
        seedFade(proc_slot_2, timer_val);
        _ = runInterp(0x08027A30, .{ 0, 0, 0, 0 });
        const ii = [4]u16{
            rt.bus_read16(types.addr.co_fade_level_1e60),
            rt.bus_read16(types.addr.co_fade_inv_2f30),
            rt.bus_read16(proc_slot_2 +% types.ProcSlot.timer_1e_off),
            rt.bus_read16(proc_slot_2 +% @as(u32, @offsetOf(types.ProcSlot, "flags"))),
        };
        try std.testing.expectEqualSlices(u16, &ii, &ni);
    }

    // 3. spawnPropertyCaptureAnimProcNative (0x08027850) via runInterpStack
    const cap_buf = ws +% 0x5600;
    rt.bus_write32(types.addr.capture_anim_state_ptr, cap_buf);
    const row3 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 3));
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row3) +% 4), (2 << 5) | 0x06);

    for ([_]struct { prev: u16, new: u16, owner: u16 }{
        .{ .prev = 0, .new = 10, .owner = 1 },
        .{ .prev = 15, .new = 25, .owner = 3 },
    }) |cc| {
        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0 .. types.proc_slot_count * types.proc_slot_stride], 0);
        for (0..32) |k| rt.bus_write8(cap_buf +% @as(u32, @intCast(k)), 0xAA);
        battle.spawnPropertyCaptureAnimProcNative(4, 3, cc.prev, cc.new, cc.owner);
        var nat_cap: [32]u8 = undefined;
        readBytes(cap_buf, &nat_cap);

        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0 .. types.proc_slot_count * types.proc_slot_stride], 0);
        for (0..32) |k| rt.bus_write8(cap_buf +% @as(u32, @intCast(k)), 0xAA);
        _ = runInterpStack(0x08027850, .{ 4, 3, cc.prev, cc.new }, &.{cc.owner});
        var int_cap: [32]u8 = undefined;
        readBytes(cap_buf, &int_cap);
        try std.testing.expectEqualSlices(u8, &int_cap, &nat_cap);
    }

    // 4. stepCaptureHoldTimerProcNative (0x080276E4) & stepCaptureClearSpritesProcNative (0x080274F8)
    for ([_]u16{ 5, 0x1E }) |hold_t| {
        const seedHold = struct {
            fn s(slot: u32, cb: u32, t: u16) void {
                rt.bus_write16(cb, t);
                rt.bus_write8(cb +% 4, 12);
                rt.bus_write16(cb +% 0x10, 40);
                rt.bus_write16(cb +% 0x12, 48);
                rt.bus_write32(slot +% 8, 0x0802_76E5);
                rt.bus_write16(types.addr.oam_queue_used, 0);
                rt.bus_write16(0x0300_6724, 0x4770); // Thumb BX LR stub for IWRAM OAM draw dispatcher 0x0300_6725
            }
        }.s;
        seedHold(proc_slot_2, cap_buf, hold_t);
        battle.stepCaptureHoldTimerProcNative(proc_slot_2);
        const nh = [2]u32{ rt.bus_read16(cap_buf), rt.bus_read32(proc_slot_2 +% 8) };

        seedHold(proc_slot_2, cap_buf, hold_t);
        _ = runInterp(0x080276E4, .{ proc_slot_2, 0, 0, 0 });
        const ih = [2]u32{ rt.bus_read16(cap_buf), rt.bus_read32(proc_slot_2 +% 8) };
        try std.testing.expectEqualSlices(u32, &ih, &nh);
    }
    rt.bus_write16(0x0300_6724, 0);

    // 5. fadeCaptureSpriteStepNative (0x08027480) & stepCaptureClearSpritesProcNative (0x080274F8)
    // Inactive anim slot -> returns -1
    const anim_base = types.addr.anim_pool;
    rt.bus_write16(proc_slot_2 +% @as(u32, @offsetOf(types.ProcSlot, "anim_slot")), 0);
    rt.bus_write32(anim_base, 0);
    try std.testing.expectEqual(
        @as(i8, @truncate(@as(i32, @bitCast(runInterp(0x08027480, .{ 2, 0, 0, 0 }))))),
        battle.fadeCaptureSpriteStepNative(2),
    );
    // Test stepCaptureClearSpritesProcNative with all -1 slots clearing proc_ptr+8
    for ([_]u32{ 8, 9, 0xA, 0xB }) |off| rt.bus_write8(cap_buf +% off, 0xFF);
    rt.bus_write32(proc_slot_2 +% 8, 0x0802_74F9);
    battle.stepCaptureClearSpritesProcNative(proc_slot_2);
    const nat_clr_cb = rt.bus_read32(proc_slot_2 +% 8);
    for ([_]u32{ 8, 9, 0xA, 0xB }) |off| rt.bus_write8(cap_buf +% off, 0xFF);
    rt.bus_write32(proc_slot_2 +% 8, 0x0802_74F9);
    _ = runInterp(0x080274F8, .{ proc_slot_2, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read32(proc_slot_2 +% 8), nat_clr_cb);
    try std.testing.expectEqual(@as(u32, 0), nat_clr_cb);

    // 6. isCoStatusProcActiveNative (0x08027F7C) & destroyProcChild18IfSetNative (0x08027F6C)
    @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0 .. types.proc_slot_count * types.proc_slot_stride], 0);
    try std.testing.expectEqual(
        @as(u8, @truncate(runInterp(0x08027F7C, .{ 0, 0, 0, 0 }))),
        ui.isCoStatusProcActiveNative(),
    );
    rt.bus_write16(types.addr.proc_table +% @as(u32, @offsetOf(types.ProcSlot, "flags")), 1);
    rt.bus_write32(types.addr.proc_table +% @as(u32, @offsetOf(types.ProcSlot, "script_start")), types.addr.co_status_proc_def);
    try std.testing.expectEqual(
        @as(u8, @truncate(runInterp(0x08027F7C, .{ 0, 0, 0, 0 }))),
        ui.isCoStatusProcActiveNative(),
    );
    try std.testing.expectEqual(@as(u8, 1), ui.isCoStatusProcActiveNative());

    rt.bus_write16(types.addr.active_cursor_state, 2);
    rt.bus_write16(types.addr.active_army_unit_base, 0xDEAD);
    rt.bus_write32(proc_slot_2 +% types.ProcSlot.data_18_off, 0);
    ui.destroyProcChild18IfSetNative(proc_slot_2);
    const nat_d0 = rt.bus_read16(types.addr.active_army_unit_base);
    rt.bus_write16(types.addr.active_army_unit_base, 0xDEAD);
    _ = runInterp(0x08027F6C, .{ proc_slot_2, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read16(types.addr.active_army_unit_base), nat_d0);
    try std.testing.expectEqual(@as(u16, 0xDEAD), nat_d0);

    rt.bus_write8(0x0203_FFF0, 0xFF);
    rt.bus_write32(proc_slot_2 +% types.ProcSlot.data_18_off, 0x0203_FFF0);
    rt.bus_write16(types.addr.active_cursor_state, 2);
    rt.bus_write16(types.addr.active_army_unit_base, 0xDEAD);
    ui.destroyProcChild18IfSetNative(proc_slot_2);
    const nat_d1_cur = rt.bus_read16(types.addr.active_cursor_state);
    const nat_d1_base = rt.bus_read16(types.addr.active_army_unit_base);
    rt.bus_write16(types.addr.active_cursor_state, 2);
    rt.bus_write16(types.addr.active_army_unit_base, 0xDEAD);
    _ = runInterp(0x08027F6C, .{ proc_slot_2, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read16(types.addr.active_cursor_state), nat_d1_cur);
    try std.testing.expectEqual(rt.bus_read16(types.addr.active_army_unit_base), nat_d1_base);
    try std.testing.expectEqual(@as(u16, 0x0040), nat_d1_base);

    // 7. animateCoPowerReadyGaugePaletteNative (0x08026B4C)
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_powers_enabled_off, 1);
    const ea1 = entity_tbl +% 1 *% @as(u32, types.entity_stride);
    rt.bus_write8(ea1 +% @offsetOf(types.UnitEntity, "army_id"), 1);
    rt.bus_write8(ea1 +% @offsetOf(types.UnitEntity, "co_id"), 1);
    rt.bus_write8(ea1 +% types.UnitEntity.co_power_used_off, 0);
    rt.bus_write16(types.addr.battle_preview_army_slot, 1);
    rt.bus_write32(types.addr.frame_gate_mask, 0x0C);
    for ([_]u32{ 0, 60_000 }) |meter| {
        rt.bus_write32(ea1 +% @offsetOf(types.UnitEntity, "funds"), meter);
        rt.bus_write16(types.addr.palette_shadow_buf +% (0xBF << 2), 0x5555);
        battle.animateCoPowerReadyGaugePaletteNative();
        const npal = rt.bus_read16(types.addr.palette_shadow_buf +% (0xBF << 2));

        rt.bus_write16(types.addr.palette_shadow_buf +% (0xBF << 2), 0x5555);
        _ = runInterp(0x08026B4C, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read16(types.addr.palette_shadow_buf +% (0xBF << 2)), npal);
    }
}

test "oracle 9I.2-b3: army defeat checks, VIP destroy flag, free target & supplier helpers" {
    resetWram();
    const ws = seedMapDimensions(8, 8);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);

    const entityPtr = struct {
        fn e(tbl: u32, slot: u32) u32 {
            return tbl +% slot *% @as(u32, types.entity_stride);
        }
    }.e;
    const setTileB3 = struct {
        fn s(map_ws: u32, x: u32, y: u32, u_occ: u8, fog_ov: u8, fog_vis: u8, ai_reach: i8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            const cell = @as(u32, row) +% x;
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, cell), u_occ);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, cell), fog_ov);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_visibility_layer_off, cell), fog_vis);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.ai_reach_layer_off, cell), @bitCast(ai_reach));
        }
    }.s;

    // 1. markArmyDefeatedNative (0x08028714) & isArmyEligibleForDefeatCheckNative (0x0802877C)
    for ([_]u16{ 1, 2, 4 }) |slot| {
        for ([_]u8{ 0x01, 0x02, 0x10, 0x20 }) |reason| {
            rt.bus_write16(types.addr.day_counter, 17);
            rt.bus_write16(entityPtr(entity_tbl, slot) +% types.UnitEntity.defeated_flag_off, 0);
            rt.bus_write8(entityPtr(entity_tbl, slot) +% types.UnitEntity.flag12_off, 0);
            battle.markArmyDefeatedNative(slot, reason);
            const n_d = rt.bus_read16(entityPtr(entity_tbl, slot) +% types.UnitEntity.defeated_flag_off);
            const n_r = rt.bus_read8(entityPtr(entity_tbl, slot) +% types.UnitEntity.flag12_off);

            rt.bus_write16(entityPtr(entity_tbl, slot) +% types.UnitEntity.defeated_flag_off, 0);
            rt.bus_write8(entityPtr(entity_tbl, slot) +% types.UnitEntity.flag12_off, 0);
            _ = runInterp(0x08028714, .{ slot, reason, 0, 0 });
            try std.testing.expectEqual(rt.bus_read16(entityPtr(entity_tbl, slot) +% types.UnitEntity.defeated_flag_off), n_d);
            try std.testing.expectEqual(rt.bus_read8(entityPtr(entity_tbl, slot) +% types.UnitEntity.flag12_off), n_r);
        }
    }

    rt.bus_write8(types.addr.army_alive_table +% 1, 1);
    rt.bus_write8(types.addr.army_alive_table +% 2, 0);
    for ([_]u8{ 0, 1, 2 }) |vip| {
        rt.bus_write8(types.addr.defeat_vip_army_flag, vip);
        for ([_]u16{ 1, 2 }) |slot| {
            const ne = @intFromBool(battle.isArmyEligibleForDefeatCheckNative(slot));
            const ie: u8 = @truncate(runInterp(0x0802877C, .{ slot, 0, 0, 0 }));
            try std.testing.expectEqual(ie, ne);
        }
    }
    rt.bus_write8(types.addr.defeat_vip_army_flag, 0);

    // 2. isArmyActiveNotDefeatedNative (0x080287A8)
    for ([_]u8{ 0, 1 }) |alive| {
        rt.bus_write8(types.addr.army_alive_table +% 1, alive);
        for ([_]u16{ 0, 5 }) |def_day| {
            rt.bus_write16(entityPtr(entity_tbl, 1) +% types.UnitEntity.defeated_flag_off, def_day);
            for ([_]u8{ 0, 1 }) |dc2d| {
                rt.bus_write8(entityPtr(entity_tbl, 1) +% types.UnitEntity.defeat_check_2d_off, dc2d);
                const na = @intFromBool(battle.isArmyActiveNotDefeatedNative(1));
                const ia: u8 = @truncate(runInterp(0x080287A8, .{ 1, 0, 0, 0 }));
                try std.testing.expectEqual(ia, na);
            }
        }
    }

    // 3. isArmyHqIntactNative (0x080287E8)
    // army_tile_owner_mask_table[1] = 0x20, army_tile_owner_mask_table[2] = 0x40
    rt.bus_write8(entityPtr(entity_tbl, 1) +% types.UnitEntity.hq_x_off, 2);
    rt.bus_write8(entityPtr(entity_tbl, 1) +% types.UnitEntity.hq_y_off, 3);
    for ([_]u8{ 0x00, 0x02 }) |rules| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.victory_rules_mask_off, rules);
        for ([_]u8{ 0, 1 }) |alive| {
            rt.bus_write8(types.addr.army_alive_table +% 1, alive);
            for ([_]u8{ 0, 2 }) |co_id| {
                rt.bus_write8(entityPtr(entity_tbl, 1) +% types.UnitEntity.co_id_off, co_id);
                for ([_]u8{ 0x08, 0x28, 0x48 }) |hq_tile| {
                    setTileB3(ws, 2, 3, 0, hq_tile, 0, 0);
                    const nh = @intFromBool(battle.isArmyHqIntactNative(1));
                    const ih: u8 = @truncate(runInterp(0x080287E8, .{ 1, 0, 0, 0 }));
                    try std.testing.expectEqual(ih, nh);
                }
            }
        }
    }

    // 4. hasArmyRemainingUnitsOrProductionNative (0x0802887C) & getArmyDefeatReasonMaskNative (0x08028BD0)
    for ([_]u8{ 0x00, 0x01, 0x02, 0x08, 0x0B }) |rules| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.victory_rules_mask_off, rules);
        rt.bus_write8(types.addr.army_alive_table +% 1, 1);
        rt.bus_write8(entityPtr(entity_tbl, 1) +% types.UnitEntity.co_id_off, 1);
        for ([_]u8{ 0, 1 }) |built| {
            rt.bus_write8(entityPtr(entity_tbl, 1) +% types.UnitEntity.units_built_base_off +% 3, built);
            for ([_]u8{ 0, 1 }) |has_unit| {
                rt.bus_write8(unit_list +% 50 *% @as(u32, types.unit_record_stride), has_unit);
                for ([_]u8{ 0, 1 }) |lost| {
                    rt.bus_write8(entityPtr(entity_tbl, 1) +% types.UnitEntity.units_lost_base_off +% 2, lost);
                    for ([_]u8{ 0x28, 0x48 }) |hq_tile| {
                        setTileB3(ws, 2, 3, 0, hq_tile, 0, 0);
                        const nr = @intFromBool(battle.hasArmyRemainingUnitsOrProductionNative(1));
                        const ir: u8 = @truncate(runInterp(0x0802887C, .{ 1, 0, 0, 0 }));
                        try std.testing.expectEqual(ir, nr);

                        const nm = battle.getArmyDefeatReasonMaskNative(1);
                        const im: u8 = @truncate(runInterp(0x08028BD0, .{ 1, 0, 0, 0 }));
                        try std.testing.expectEqual(im, nm);
                    }
                }
            }
        }
    }
    rt.bus_write8(entityPtr(entity_tbl, 1) +% types.UnitEntity.units_lost_base_off +% 2, 0);
    rt.bus_write8(unit_list +% 50 *% @as(u32, types.unit_record_stride), 0);

    // 5. evaluateAndMarkArmyDefeatsSilentNative (0x080289C0) & hasMultipleHostileSurvivingArmiesNative (0x08028A8C)
    const setupArmiesB3 = struct {
        fn s(et: u32, ul: u32, map_ws: u32, set_tile: anytype, t1: u8, t2: u8, t3: u8, vip: u8) void {
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.victory_rules_mask_off, 0x03);
            rt.bus_write16(types.addr.day_counter, 9);
            rt.bus_write8(types.addr.defeat_vip_army_flag, vip);
            for (1..5) |a| {
                const ea = et +% @as(u32, @intCast(a)) *% @as(u32, types.entity_stride);
                rt.bus_write16(ea +% types.UnitEntity.defeated_flag_off, 0);
                rt.bus_write8(ea +% types.UnitEntity.flag12_off, 0);
                rt.bus_write8(ea +% types.UnitEntity.defeat_check_2d_off, 0);
                rt.bus_write8(ea +% types.UnitEntity.co_id_off, 1);
                rt.bus_write8(ea +% types.UnitEntity.units_built_base_off +% 1, 1);
                rt.bus_write8(ea +% types.UnitEntity.hq_x_off, @intCast(a));
                rt.bus_write8(ea +% types.UnitEntity.hq_y_off, 1);
                set_tile(map_ws, @intCast(a), 1, 0, @as(u8, @intCast(a)) << 5 | 0x08, 0, 0);
                rt.bus_write8(ul +% (@as(u32, @intCast((a - 1) * 64 + 1))) *% @as(u32, types.unit_record_stride), 1);
            }
            // Army 1..3 alive, Army 4 dead
            rt.bus_write8(types.addr.army_alive_table +% 1, 1);
            rt.bus_write8(types.addr.army_alive_table +% 2, 1);
            rt.bus_write8(types.addr.army_alive_table +% 3, 1);
            rt.bus_write8(types.addr.army_alive_table +% 4, 0);
            rt.bus_write8(et +% 1 *% @as(u32, types.entity_stride) +% types.UnitEntity.team_id_off, t1);
            rt.bus_write8(et +% 2 *% @as(u32, types.entity_stride) +% types.UnitEntity.team_id_off, t2);
            rt.bus_write8(et +% 3 *% @as(u32, types.entity_stride) +% types.UnitEntity.team_id_off, t3);
            // Make army 3 routed (units_built=1, 0 units) if t3 == 99
            if (t3 == 99) {
                rt.bus_write8(ul +% (2 * 64 + 1) *% @as(u32, types.unit_record_stride), 0);
            }
        }
    }.s;

    for ([_][4]u8{
        .{ 0, 1, 99, 0 }, // 1 & 2 hostile surviving -> false
        .{ 0, 0, 99, 0 }, // 1 & 2 same team -> true
        .{ 0, 0, 99, 2 }, // 2 VIP defeated -> 1 sole survivor -> true
        .{ 0, 1, 2, 0 },  // 3 hostile surviving -> false
    }) |cfg| {
        setupArmiesB3(entity_tbl, unit_list, ws, setTileB3, cfg[0], cfg[1], cfg[2], cfg[3]);
        const nh = @intFromBool(battle.hasMultipleHostileSurvivingArmiesNative());
        const ih: u8 = @truncate(runInterp(0x08028A8C, .{ 0, 0, 0, 0 }));
        try std.testing.expectEqual(ih, nh);

        // Also test silent defeat marking when army 2 has defeat_check_2d=1 and army 3 has captured HQ
        setupArmiesB3(entity_tbl, unit_list, ws, setTileB3, cfg[0], cfg[1], cfg[2], cfg[3]);
        rt.bus_write8(entityPtr(entity_tbl, 2) +% types.UnitEntity.defeat_check_2d_off, 1);
        setTileB3(ws, 3, 1, 0, (1 << 5) | 0x08, 0, 0);
        battle.evaluateAndMarkArmyDefeatsSilentNative();
        var nat_ent: [5 * types.entity_stride]u8 = undefined;
        readBytes(entity_tbl, &nat_ent);

        setupArmiesB3(entity_tbl, unit_list, ws, setTileB3, cfg[0], cfg[1], cfg[2], cfg[3]);
        rt.bus_write8(entityPtr(entity_tbl, 2) +% types.UnitEntity.defeat_check_2d_off, 1);
        setTileB3(ws, 3, 1, 0, (1 << 5) | 0x08, 0, 0);
        _ = runInterp(0x080289C0, .{ 0, 0, 0, 0 });
        var int_ent: [5 * types.entity_stride]u8 = undefined;
        readBytes(entity_tbl, &int_ent);
        try std.testing.expectEqualSlices(u8, &int_ent, &nat_ent);
    }

    // 6. updateUnitDestroyDefeatFlagNative (0x0802AB2C)
    const rec1 = unit_list +% 1 *% @as(u32, types.unit_record_stride);
    const rec2 = unit_list +% 2 *% @as(u32, types.unit_record_stride);
    const rec65 = unit_list +% 65 *% @as(u32, types.unit_record_stride);
    for ([_]struct { st1: u8, st2: u8, u2t: u8, st65: u8 }{
        .{ .st1 = 0x40, .st2 = 0x00, .u2t = 1, .st65 = 0x00 }, // VIP flag 0x40
        .{ .st1 = 0x80, .st2 = 0x80, .u2t = 1, .st65 = 0x00 }, // another alive 0x80 in same army
        .{ .st1 = 0x80, .st2 = 0x80, .u2t = 0, .st65 = 0x80 }, // rec2 dead + rec65 other army -> sets flag!
        .{ .st1 = 0xC0, .st2 = 0x00, .u2t = 1, .st65 = 0x00 }, // both 0x40 | 0x80
    }) |uc| {
        const seedUdf = struct {
            fn s(p1: u32, p2: u32, p65: u32, st1: u8, st2: u8, u2t: u8, st65: u8) void {
                rt.bus_write8(types.addr.defeat_vip_army_flag, 0xAA);
                rt.bus_write8(p1, 1);
                rt.bus_write8(p1 +% 1, st1);
                rt.bus_write8(p2, u2t);
                rt.bus_write8(p2 +% 1, st2);
                rt.bus_write8(p65, 1);
                rt.bus_write8(p65 +% 1, st65);
            }
        }.s;
        seedUdf(rec1, rec2, rec65, uc.st1, uc.st2, uc.u2t, uc.st65);
        battle.updateUnitDestroyDefeatFlagNative(rec1);
        const nf = rt.bus_read8(types.addr.defeat_vip_army_flag);

        seedUdf(rec1, rec2, rec65, uc.st1, uc.st2, uc.u2t, uc.st65);
        _ = runInterp(0x0802AB2C, .{ rec1, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read8(types.addr.defeat_vip_army_flag), nf);
    }

    // 7. canSelectFreeTargetTileNative (0x08029654)
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write8(entityPtr(entity_tbl, 1) +% types.UnitEntity.team_id_off, 0);
    rt.bus_write8(entityPtr(entity_tbl, 2) +% types.UnitEntity.team_id_off, 1);
    rt.bus_write16(types.addr.cursor_tile_x, 4);
    rt.bus_write16(types.addr.cursor_tile_x +% 2, 4);
    for ([_]struct { reach: i8, vis: u8, occ: u8 }{
        .{ .reach = -1, .vis = 0, .occ = 0 },
        .{ .reach = 0, .vis = 0, .occ = 0 },
        .{ .reach = 1, .vis = 1, .occ = 0 },
        .{ .reach = 1, .vis = 1, .occ = 1 },
        .{ .reach = 1, .vis = 1, .occ = 65 },
    }) |ft| {
        setTileB3(ws, 4, 4, ft.occ, 0, ft.vis, ft.reach);
        const nft = @intFromBool(unit.canSelectFreeTargetTileNative());
        const ift: u8 = @truncate(runInterp(0x08029654, .{ 0, 0, 0, 0 }));
        try std.testing.expectEqual(ift, nft);
    }

    // 8. markActiveProcStateDoneNative (0x0802A314)
    for ([_]i16{ 0, 3 }) |pidx| {
        const pslot = types.addr.proc_table +% @as(u32, @intCast(pidx)) *% @as(u32, types.proc_slot_stride);
        rt.bus_write16(types.addr.active_proc_idx, @bitCast(pidx));
        rt.bus_write16(pslot +% @offsetOf(types.ProcSlot, "state38"), 0);
        unit.markActiveProcStateDoneNative();
        const ns = rt.bus_read16(pslot +% @offsetOf(types.ProcSlot, "state38"));

        rt.bus_write16(pslot +% @offsetOf(types.ProcSlot, "state38"), 0);
        _ = runInterp(0x0802A314, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read16(pslot +% @offsetOf(types.ProcSlot, "state38")), ns);
        try std.testing.expectEqual(@as(u16, 1), ns);
    }

    // 9. hasActiveArmySupplierAtTileNative (0x0802A688) & hasAdjacentActiveArmySupplierNative (0x0802A6FC)
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    rt.bus_write8(rec1, 12); // APC (supplier capability = 1)
    rt.bus_write8(rec2, 7); // Tank (supplier capability = 0)
    rt.bus_write8(rec65, 12); // Enemy army APC (army base 0x40 != 0)
    setTileB3(ws, 2, 2, 1, 0, 1, 0);
    setTileB3(ws, 3, 2, 2, 0, 1, 0);
    setTileB3(ws, 4, 2, 65, 0, 1, 0);
    setTileB3(ws, 5, 2, 0, 0, 1, 0);
    for ([_]i16{ 2, 3, 4, 5 }) |tx| {
        const nsup = @intFromBool(unit.hasActiveArmySupplierAtTileNative(tx, 2));
        const isup: u8 = @truncate(runInterp(0x0802A688, .{ @bitCast(@as(i32, tx)), 2, 0, 0 }));
        try std.testing.expectEqual(isup, nsup);
    }

    // Check adjacent supplier across boundary (0,0), (7,7), and around (2,2)
    for ([_]struct { utype: u8, tx: u8, ty: u8 }{
        .{ .utype = 12, .tx = 1, .ty = 2 }, // APC not supply-eligible (or check table)
        .{ .utype = 7, .tx = 1, .ty = 2 },  // Tank West of active APC at (2,2)
        .{ .utype = 7, .tx = 3, .ty = 2 },  // Tank East of active APC at (2,2)
        .{ .utype = 7, .tx = 2, .ty = 1 },  // Tank North of active APC at (2,2)
        .{ .utype = 7, .tx = 2, .ty = 3 },  // Tank South of active APC at (2,2)
        .{ .utype = 7, .tx = 0, .ty = 0 },  // Top-left corner, no adjacent supplier
        .{ .utype = 7, .tx = 7, .ty = 7 },  // Bottom-right corner, no adjacent supplier
    }) |adj| {
        const rec3 = unit_list +% 3 *% @as(u32, types.unit_record_stride);
        rt.bus_write8(rec3, adj.utype);
        rt.bus_write8(rec3 +% 2, adj.tx);
        rt.bus_write8(rec3 +% 3, adj.ty);
        const nadj = @intFromBool(unit.hasAdjacentActiveArmySupplierNative(rec3));
        const iadj: u8 = @truncate(runInterp(0x0802A6FC, .{ rec3, 0, 0, 0 }));
        try std.testing.expectEqual(iadj, nadj);
    }
}

test "oracle 9I.2-b4: upper ui camera pan, viewport, hud panels, unload cycle, funds & cards" {
    resetWram();
    const ws = seedMapDimensions(20, 16);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    rt.bus_write16(0x0300_6724, 0x4770); // Thumb BX LR stub for IWRAM OAM dispatcher 0x0300_6725

    const entityPtr = struct {
        fn e(tbl: u32, slot: u32) u32 {
            return tbl +% slot *% @as(u32, types.entity_stride);
        }
    }.e;
    const setOcc = struct {
        fn s(map_ws: u32, x: u32, y: u32, occ: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.unit_layer_off, @as(u32, row) +% x), occ);
        }
    }.s;

    // 1. isTileInViewportNative (0x0802A104)
    for ([_]struct { cam_x: i16, cam_y: i16, tx: i32, ty: i32 }{
        .{ .cam_x = 32, .cam_y = 16, .tx = 2, .ty = 1 },   // exact top-left
        .{ .cam_x = 32, .cam_y = 16, .tx = 1, .ty = 1 },   // left - 1
        .{ .cam_x = 32, .cam_y = 16, .tx = 2, .ty = 0 },   // top - 1
        .{ .cam_x = 32, .cam_y = 16, .tx = 16, .ty = 10 }, // right/bottom edge (inside)
        .{ .cam_x = 32, .cam_y = 16, .tx = 17, .ty = 10 }, // right + 1 (outside)
        .{ .cam_x = 32, .cam_y = 16, .tx = 16, .ty = 11 }, // bottom + 1 (outside)
        .{ .cam_x = -16, .cam_y = -16, .tx = 0, .ty = 0 }, // negative scroll
    }) |vc| {
        rt.bus_write16(ws +% 4, @bitCast(vc.cam_x));
        rt.bus_write16(ws +% 6, @bitCast(vc.cam_y));
        const n_in = @intFromBool(ui.isTileInViewportNative(vc.tx, vc.ty));
        const i_in: u8 = @truncate(runInterp(0x0802A104, .{ @bitCast(vc.tx), @bitCast(vc.ty), 0, 0 }));
        try std.testing.expectEqual(i_in, n_in);
    }

    // 2. initCameraPanProcNative (0x080290EC)
    rt.bus_write8(ws +% 0x10, 20);
    rt.bus_write8(ws +% 0x11, 16);
    const proc2 = types.addr.proc_table +% 2 *% @as(u32, types.proc_slot_stride);
    for ([_]struct { sx: i16, sy: i16, tx: i16, ty: i16 }{
        .{ .sx = 0, .sy = 0, .tx = 0, .ty = 0 },
        .{ .sx = 0, .sy = 0, .tx = 96, .ty = 64 },
        .{ .sx = 48, .sy = 48, .tx = -32, .ty = 300 },
    }) |cp| {
        const seedCam = struct {
            fn f(map_ws: u32, p: u32, sx: i16, sy: i16, tx: i16, ty: i16) void {
                rt.bus_write16(map_ws +% 4, @bitCast(sx));
                rt.bus_write16(map_ws +% 6, @bitCast(sy));
                rt.bus_write16(p +% 0x20, @bitCast(tx));
                rt.bus_write16(p +% 0x22, @bitCast(ty));
                rt.bus_write16(p +% 0x24, 0x1234);
                rt.bus_write16(p +% 0x26, 0x5678);
                rt.bus_write16(p +% 0x28, 0x9ABC);
                rt.bus_write16(p +% 0x2A, 0xDEF0);
                rt.bus_write16(p +% 0x1E, 0x42);
            }
        }.f;
        seedCam(ws, proc2, cp.sx, cp.sy, cp.tx, cp.ty);
        ui.initCameraPanProcNative(proc2);
        var nat_p: [44]u8 = undefined;
        readBytes(proc2, &nat_p);

        seedCam(ws, proc2, cp.sx, cp.sy, cp.tx, cp.ty);
        _ = runInterp(0x080290EC, .{ proc2, 0, 0, 0 });
        var int_p: [44]u8 = undefined;
        readBytes(proc2, &int_p);
        try std.testing.expectEqualSlices(u8, &int_p, &nat_p);
    }

    // 3. getHudUnitPanelModeAtTileNative (0x0802BAA4)
    rt.bus_write16(types.addr.active_cursor_state, 1);
    const rec1 = unit_list +% 1 *% @as(u32, types.unit_record_stride);
    const rec2 = unit_list +% 2 *% @as(u32, types.unit_record_stride);
    const rec3 = unit_list +% 3 *% @as(u32, types.unit_record_stride);
    rt.bus_write8(rec1, 0); // Infantry (transportable by army 1 if APC/TCopter alive)
    rt.bus_write8(rec1 +% 7, 0);
    rt.bus_write8(rec1 +% 8, 0);
    rt.bus_write8(rec2, 7); // Tank (not foot-transportable, empty cargo)
    rt.bus_write8(rec2 +% 7, 0);
    rt.bus_write8(rec2 +% 8, 0);
    rt.bus_write8(rec3, 12); // APC carrying cargo 1
    rt.bus_write8(rec3 +% 7, 1);
    rt.bus_write8(rec3 +% 8, 0);
    const rec65 = unit_list +% 65 *% @as(u32, types.unit_record_stride);
    rt.bus_write8(rec65, 7); // Army 2 APC (empty cargo)
    rt.bus_write8(rec65 +% 7, 0);
    rt.bus_write8(rec65 +% 8, 0);
    setOcc(ws, 1, 1, 0);
    setOcc(ws, 2, 1, 1);
    setOcc(ws, 3, 1, 2);
    setOcc(ws, 4, 1, 3);
    setOcc(ws, 5, 1, 65);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.transport_enabled_off, 1);
    rt.bus_write8(entityPtr(entity_tbl, 1) +% @offsetOf(types.UnitEntity, "flags_1c"), 0);
    rt.bus_write8(entityPtr(entity_tbl, 2) +% @offsetOf(types.UnitEntity, "flags_1c"), 2);
    for ([_]u8{ 1, 2, 3, 4, 5 }) |tx| {
        const nmode = ui.getHudUnitPanelModeAtTileNative(tx, 1);
        const imode: u8 = @truncate(runInterp(0x0802BAA4, .{ tx, 1, 0, 0 }));
        try std.testing.expectEqual(imode, nmode);
    }
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.transport_enabled_off, 0);
    rt.bus_write8(entityPtr(entity_tbl, 2) +% @offsetOf(types.UnitEntity, "flags_1c"), 0);

    // 4. syncHudCursorTileNative (0x0802BB2C) & initHudPanelStateNative (0x0802BF70)
    for ([_]struct { cx: u16, cy: u16 }{
        .{ .cx = 3, .cy = 5 },
        .{ .cx = 7, .cy = 2 },
        .{ .cx = 8, .cy = 9 },
        .{ .cx = 14, .cy = 11 },
    }) |hc| {
        rt.bus_write16(types.addr.cursor_tile_x, hc.cx);
        rt.bus_write16(types.addr.cursor_tile_y, hc.cy);
        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x33E0]))[0..20], 0x55);
        ui.initHudPanelStateNative();
        var nat_hud: [20]u8 = undefined;
        readBytes(types.addr.hud_panel_state, &nat_hud);

        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x33E0]))[0..20], 0x55);
        _ = runInterp(0x0802BF70, .{ 0, 0, 0, 0 });
        var int_hud: [20]u8 = undefined;
        readBytes(types.addr.hud_panel_state, &int_hud);
        try std.testing.expectEqualSlices(u8, &int_hud, &nat_hud);

        rt.bus_write16(types.addr.cursor_tile_x, hc.cx +% 1);
        rt.bus_write16(types.addr.cursor_tile_y, hc.cy +% 1);
        ui.syncHudCursorTileNative();
        const nsx = rt.bus_read8(types.addr.hud_panel_state +% 0x10);
        const nsy = rt.bus_read8(types.addr.hud_panel_state +% 0x11);
        rt.bus_write8(types.addr.hud_panel_state +% 0x10, 0);
        rt.bus_write8(types.addr.hud_panel_state +% 0x11, 0);
        _ = runInterp(0x0802BB2C, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read8(types.addr.hud_panel_state +% 0x10), nsx);
        try std.testing.expectEqual(rt.bus_read8(types.addr.hud_panel_state +% 0x11), nsy);
    }

    // 5. slideHudPanelLeftNative (0x0802BB44), slideHudPanelRightNative (0x0802BBC8), updateHudPanelSideNative (0x0802BC50)
    rt.bus_write16(types.addr.cursor_tile_x, 5);
    rt.bus_write16(types.addr.cursor_tile_y, 6);
    for ([_]i32{ 3, -20, 0xF2, 0x95, 0x94, 0x93, 0xB5, -90, 2 }) |cur_x| {
        for ([_]u8{ 0, 1 }) |dir_side| {
            const seedSlide = struct {
                fn f(cx: i32, side_v: u8) void {
                    rt.bus_write8(types.addr.hud_panel_state +% 0x10, 1);
                    rt.bus_write8(types.addr.hud_panel_state +% 0x11, 1);
                    rt.bus_write8(types.addr.hud_panel_state +% 8, side_v);
                    rt.bus_write32(types.addr.hud_panel_state +% 0xC, @bitCast(cx));
                }
            }.f;
            seedSlide(cur_x, dir_side);
            ui.slideHudPanelLeftNative();
            var nl: [20]u8 = undefined;
            readBytes(types.addr.hud_panel_state, &nl);
            seedSlide(cur_x, dir_side);
            _ = runInterp(0x0802BB44, .{ 0, 0, 0, 0 });
            var il: [20]u8 = undefined;
            readBytes(types.addr.hud_panel_state, &il);
            try std.testing.expectEqualSlices(u8, &il, &nl);

            seedSlide(cur_x, dir_side);
            ui.slideHudPanelRightNative();
            var nr: [20]u8 = undefined;
            readBytes(types.addr.hud_panel_state, &nr);
            seedSlide(cur_x, dir_side);
            _ = runInterp(0x0802BBC8, .{ 0, 0, 0, 0 });
            var ir: [20]u8 = undefined;
            readBytes(types.addr.hud_panel_state, &ir);
            try std.testing.expectEqualSlices(u8, &ir, &nr);
        }
    }
    rt.bus_write16(ws +% 4, 0);
    rt.bus_write16(ws +% 6, 0);
    for ([_]struct { tx: u16, ty: u16, side: u8 }{
        .{ .tx = 2, .ty = 1, .side = 0 },  // rel_y <= 0x30, side 0
        .{ .tx = 2, .ty = 1, .side = 1 },  // rel_y <= 0x30, side 1
        .{ .tx = 4, .ty = 6, .side = 0 },  // rel_y > 0x30, rel_x <= 0x7F
        .{ .tx = 12, .ty = 6, .side = 1 }, // rel_y > 0x30, rel_x > 0x7F
    }) |us| {
        rt.bus_write16(types.addr.cursor_tile_x, us.tx);
        rt.bus_write16(types.addr.cursor_tile_y, us.ty);
        rt.bus_write8(types.addr.hud_panel_state +% 8, us.side);
        rt.bus_write32(types.addr.hud_panel_state +% 0xC, 0x94);
        ui.updateHudPanelSideNative();
        var nu: [20]u8 = undefined;
        readBytes(types.addr.hud_panel_state, &nu);

        rt.bus_write8(types.addr.hud_panel_state +% 8, us.side);
        rt.bus_write32(types.addr.hud_panel_state +% 0xC, 0x94);
        _ = runInterp(0x0802BC50, .{ 0, 0, 0, 0 });
        var iu: [20]u8 = undefined;
        readBytes(types.addr.hud_panel_state, &iu);
        try std.testing.expectEqualSlices(u8, &iu, &nu);
    }

    // 6. cycleUnloadDirNextNative (0x0802979C) & cycleUnloadDirPrevNative (0x08029810) (single-valid-bit no-SFX & multi-bit)
    rt.bus_write16(types.addr.active_proc_idx, 2);
    rt.bus_write16(proc2 +% 0x1E, 0x2); // Only dir 2 (bit 1 -> dir idx 2) valid -> returns without SFX
    rt.bus_write16(proc2 +% 0x20, 2);
    ui.cycleUnloadDirNextNative();
    const nd_same = rt.bus_read16(proc2 +% 0x20);
    rt.bus_write16(proc2 +% 0x20, 2);
    _ = runInterp(0x0802979C, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read16(proc2 +% 0x20), nd_same);

    rt.bus_write16(proc2 +% 0x1E, 0xF); // All 4 dirs valid -> steps to 3 and plays SFX 0x6A
    rt.bus_write16(proc2 +% 0x20, 2);
    ui.cycleUnloadDirNextNative();
    const nd_next = rt.bus_read16(proc2 +% 0x20);
    rt.bus_write16(proc2 +% 0x20, 2);
    _ = runInterp(0x0802979C, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read16(proc2 +% 0x20), nd_next);

    rt.bus_write16(proc2 +% 0x1E, 0xF);
    rt.bus_write16(proc2 +% 0x20, 0);
    ui.cycleUnloadDirPrevNative();
    const nd_prev = rt.bus_read16(proc2 +% 0x20);
    rt.bus_write16(proc2 +% 0x20, 0);
    _ = runInterp(0x08029810, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read16(proc2 +% 0x20), nd_prev);

    // 7. spawnFundsDeltaTickProcNative (0x0802A000)
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write32(entityPtr(entity_tbl, 1), 15_000);
    for ([_]u8{ 0, 1 }) |ui_flag| {
        rt.bus_write8(types.addr.battle_ui_state +% 0x47, ui_flag);
        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0 .. types.proc_slot_count * types.proc_slot_stride], 0);
        ui.spawnFundsDeltaTickProcNative(6, 7, 2500, 1);
        var nat_sp: [64]u8 = undefined;
        readBytes(types.addr.proc_table, &nat_sp);

        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0 .. types.proc_slot_count * types.proc_slot_stride], 0);
        rt.bus_write16(0x0203_FFF0, 6);
        rt.bus_write16(0x0203_FFF2, 7);
        _ = runInterp(0x0802A000, .{ 0x0203_FFF0, 1, 2500, 1 });
        var int_sp: [64]u8 = undefined;
        readBytes(types.addr.proc_table, &int_sp);
        try std.testing.expectEqualSlices(u8, &int_sp, &nat_sp);
    }

    // 8. drawHudTwoDigitNumberNative (0x0802BEC8)
    for ([_]i16{ 0, 7, 10, 42, 99 }) |val| {
        rt.bus_write16(types.addr.oam_queue_used, 0);
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x11D24]))[0..64], 0);
        ui.drawHudTwoDigitNumberNative(120, 48, val);
        const nu_cnt = rt.bus_read16(types.addr.oam_queue_used);
        var nat_oam: [64]u8 = undefined;
        readBytes(types.addr.oam_queue, &nat_oam);

        rt.bus_write16(types.addr.oam_queue_used, 0);
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x11D24]))[0..64], 0);
        _ = runInterp(0x0802BEC8, .{ 120, 48, @bitCast(@as(i32, val)), 0 });
        try std.testing.expectEqual(rt.bus_read16(types.addr.oam_queue_used), nu_cnt);
        var int_oam: [64]u8 = undefined;
        readBytes(types.addr.oam_queue, &int_oam);
        try std.testing.expectEqualSlices(u8, &int_oam, &nat_oam);
    }

    // 9. drawHudUnitMiniCardNative (0x0802BCFC) via runInterpStack
    rt.bus_write8(types.addr.dma_immediate_flag, 0);
    rt.bus_write8(entityPtr(entity_tbl, 1) +% 0x1A, 1); // Andy
    rt.bus_write8(entityPtr(entity_tbl, 2) +% 0x1A, 2); // Max
    for ([_]struct { ut: u16, army: u16, cargo: u8, hp: u8, st: u8, slot: u16, trans_en: u8, army2_f1c: u8 }{
        .{ .ut = 7, .army = 1, .cargo = 0, .hp = 0, .st = 0, .slot = 0, .trans_en = 0, .army2_f1c = 0 },
        .{ .ut = 7, .army = 2, .cargo = 1, .hp = 8, .st = 0x20, .slot = 1, .trans_en = 0, .army2_f1c = 0 },
        .{ .ut = 7, .army = 2, .cargo = 0, .hp = 0, .st = 0, .slot = 0, .trans_en = 1, .army2_f1c = 2 },
    }) |mc| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.transport_enabled_off, mc.trans_en);
        rt.bus_write8(entityPtr(entity_tbl, 2) +% @offsetOf(types.UnitEntity, "flags_1c"), mc.army2_f1c);
        rt.bus_write16(types.addr.dma_queue_count, 0);
        rt.bus_write16(types.addr.oam_queue_used, 0);
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x10274]))[0..96], 0);
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x11D24]))[0..64], 0);
        ui.drawHudUnitMiniCardNative(40, 110, mc.ut, mc.army, mc.cargo, mc.hp, mc.st, mc.slot);
        const ndma = rt.bus_read16(types.addr.dma_queue_count);
        const noam = rt.bus_read16(types.addr.oam_queue_used);
        var n_dbuf: [96]u8 = undefined;
        var n_obuf: [64]u8 = undefined;
        readBytes(types.addr.dma_queue_buf, &n_dbuf);
        readBytes(types.addr.oam_queue, &n_obuf);

        rt.bus_write16(types.addr.dma_queue_count, 0);
        rt.bus_write16(types.addr.oam_queue_used, 0);
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x10274]))[0..96], 0);
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x11D24]))[0..64], 0);
        _ = runInterpStack(0x0802BCFC, .{ 40, 110, mc.ut, mc.army }, &.{ mc.cargo, mc.hp, mc.st, mc.slot });
        try std.testing.expectEqual(rt.bus_read16(types.addr.dma_queue_count), ndma);
        try std.testing.expectEqual(rt.bus_read16(types.addr.oam_queue_used), noam);
        var i_dbuf: [96]u8 = undefined;
        var i_obuf: [64]u8 = undefined;
        readBytes(types.addr.dma_queue_buf, &i_dbuf);
        readBytes(types.addr.oam_queue, &i_obuf);
        try std.testing.expectEqualSlices(u8, &i_dbuf, &n_dbuf);
        try std.testing.expectEqualSlices(u8, &i_obuf, &n_obuf);
    }

    // 10. renderBattleInfoHudNative (0x0802AD80) — distinct COs on adjacent army slots + Army 4 vs OOB slot 5
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
    rt.bus_write8(types.addr.battle_ui_state +% 0x30, 0);
    rt.bus_write8(types.addr.battle_ui_state +% 0x31, 0);
    rt.bus_write16(types.addr.battle_split_mode_3280, 0);
    rt.bus_write32(types.addr.frame_gate_mask, 15);
    @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0 .. types.proc_slot_count * types.proc_slot_stride], 0);

    // Army 1 = Andy (co_id=1, 0x24=1), Army 2 = Sonja (co_id=7, 0x24=0), Army 3 = Andy, Army 4 = Sonja, OOB 5 = Andy
    const hud_cos = [_]struct { slot: u16, co: u8 }{
        .{ .slot = 1, .co = 1 },
        .{ .slot = 2, .co = 7 },
        .{ .slot = 3, .co = 1 },
        .{ .slot = 4, .co = 7 },
        .{ .slot = 5, .co = 1 },
    };
    for (hud_cos) |hc| {
        const ea = seedEntity(hc.slot, hc.co, 0, 0);
        rt.bus_write8(ea +% @offsetOf(types.UnitEntity, "army_id"), @truncate(hc.slot));
        rt.bus_write8(ea +% types.UnitEntity.team_id_off, 0);
        rt.bus_write8(ea +% types.UnitEntity.ally_mask_off, 1);
        rt.bus_write8(ea +% types.UnitEntity.team_bit_off, 1);
    }

    // Thumb draw-recorder stub at 0x0300_6724 recording count at 0x0203_F000 and each (r0, r1, r2, r3) at 0x0203_F004+
    rt.bus_write16(0x0300_6724, 0xB430); // push {r4, r5}
    rt.bus_write16(0x0300_6726, 0x4C06); // ldr r4, [pc, #24] -> 0x0300_6740
    rt.bus_write16(0x0300_6728, 0x6825); // ldr r5, [r4, #0]
    rt.bus_write16(0x0300_672A, 0x012D); // lsl r5, r5, #4
    rt.bus_write16(0x0300_672C, 0x192D); // add r5, r5, r4
    rt.bus_write16(0x0300_672E, 0x6068); // str r0, [r5, #4]
    rt.bus_write16(0x0300_6730, 0x60A9); // str r1, [r5, #8]
    rt.bus_write16(0x0300_6732, 0x60EA); // str r2, [r5, #12]
    rt.bus_write16(0x0300_6734, 0x612B); // str r3, [r5, #16]
    rt.bus_write16(0x0300_6736, 0x6825); // ldr r5, [r4, #0]
    rt.bus_write16(0x0300_6738, 0x3501); // add r5, #1
    rt.bus_write16(0x0300_673A, 0x6025); // str r5, [r4, #0]
    rt.bus_write16(0x0300_673C, 0xBC30); // pop {r4, r5}
    rt.bus_write16(0x0300_673E, 0x4770); // bx lr
    rt.bus_write32(0x0300_6740, 0x0203_F000);

    // Seed cargo units idx 2 (Infantry) & idx 3 (Mech) for Tank cargo mini-card tests
    for ([_]struct { idx: u8, ut: u8 }{
        .{ .idx = 2, .ut = 0 },
        .{ .idx = 3, .ut = 1 },
    }) |cu| {
        const crec = unit_list +% @as(u32, cu.idx) *% @as(u32, types.unit_record_stride);
        rt.bus_write8(crec +% 0, cu.ut);
        rt.bus_write8(crec +% 1, 0);
        rt.bus_write8(crec +% 2, 0);
        rt.bus_write8(crec +% 3, 0);
        rt.bus_write8(crec +% 4, 100);
        rt.bus_write8(crec +% 5, 0);
        rt.bus_write8(crec +% 6, 99);
        rt.bus_write8(crec +% 7, 0);
        rt.bus_write8(crec +% 8, 0);
    }

    const HudCase = struct {
        idx: u8,
        tx: u8,
        ty: u8,
        utype: u8,
        hp_raw: u8,
        cargo_a: u8,
        cargo_b: u8,
        raw_terrain: u8,
        hud_px_x: i32,
        side_flag: u8,
        transport_en: u8,
        army2_flags1c: u8,
        frame_gate: u32,
        summary_en: u8,
        rem_cap: u8,
        expect_draws: ?u32,
    };
    const hud_cases = [_]HudCase{
        // Original Army 1 Andy vs Army 2/4 Sonja '?' HP cases on left panel
        .{ .idx = 1, .tx = 2, .ty = 2, .utype = 6, .hp_raw = 0, .cargo_a = 0, .cargo_b = 0, .raw_terrain = 0x01, .hud_px_x = 3, .side_flag = 0, .transport_en = 0, .army2_flags1c = 0, .frame_gate = 15, .summary_en = 0, .rem_cap = 0, .expect_draws = 12 },
        .{ .idx = 65, .tx = 3, .ty = 2, .utype = 6, .hp_raw = 0, .cargo_a = 0, .cargo_b = 0, .raw_terrain = 0x01, .hud_px_x = 3, .side_flag = 0, .transport_en = 0, .army2_flags1c = 0, .frame_gate = 15, .summary_en = 0, .rem_cap = 0, .expect_draws = 11 },
        .{ .idx = 193, .tx = 4, .ty = 2, .utype = 6, .hp_raw = 0, .cargo_a = 0, .cargo_b = 0, .raw_terrain = 0x01, .hud_px_x = 3, .side_flag = 0, .transport_en = 0, .army2_flags1c = 0, .frame_gate = 15, .summary_en = 0, .rem_cap = 0, .expect_draws = 11 },
        // Tank (type 6) with 1 cargo & 2 cargo on left (side=0) and right (side=1) panels
        .{ .idx = 1, .tx = 2, .ty = 2, .utype = 6, .hp_raw = 0, .cargo_a = 2, .cargo_b = 0, .raw_terrain = 0x01, .hud_px_x = 3, .side_flag = 0, .transport_en = 0, .army2_flags1c = 0, .frame_gate = 15, .summary_en = 0, .rem_cap = 0, .expect_draws = 13 },
        .{ .idx = 1, .tx = 2, .ty = 2, .utype = 6, .hp_raw = 0, .cargo_a = 2, .cargo_b = 3, .raw_terrain = 0x01, .hud_px_x = 3, .side_flag = 0, .transport_en = 0, .army2_flags1c = 0, .frame_gate = 15, .summary_en = 0, .rem_cap = 0, .expect_draws = 14 },
        .{ .idx = 1, .tx = 2, .ty = 2, .utype = 6, .hp_raw = 0, .cargo_a = 2, .cargo_b = 3, .raw_terrain = 0x01, .hud_px_x = 0x94, .side_flag = 1, .transport_en = 0, .army2_flags1c = 0, .frame_gate = 15, .summary_en = 0, .rem_cap = 0, .expect_draws = 14 },
        // APC (type 7, 1-slot) & Lander (type 23, 2-slot) with transport_enabled_off = 1 on left & right panels
        .{ .idx = 1, .tx = 2, .ty = 2, .utype = 7, .hp_raw = 0, .cargo_a = 0, .cargo_b = 0, .raw_terrain = 0x01, .hud_px_x = 3, .side_flag = 0, .transport_en = 1, .army2_flags1c = 0, .frame_gate = 15, .summary_en = 0, .rem_cap = 0, .expect_draws = null },
        .{ .idx = 1, .tx = 2, .ty = 2, .utype = 7, .hp_raw = 0, .cargo_a = 2, .cargo_b = 0, .raw_terrain = 0x01, .hud_px_x = 0x94, .side_flag = 1, .transport_en = 1, .army2_flags1c = 0, .frame_gate = 15, .summary_en = 0, .rem_cap = 0, .expect_draws = null },
        .{ .idx = 1, .tx = 2, .ty = 2, .utype = 23, .hp_raw = 0, .cargo_a = 0, .cargo_b = 0, .raw_terrain = 0x0F, .hud_px_x = 3, .side_flag = 0, .transport_en = 1, .army2_flags1c = 0, .frame_gate = 15, .summary_en = 0, .rem_cap = 0, .expect_draws = null },
        .{ .idx = 1, .tx = 2, .ty = 2, .utype = 23, .hp_raw = 0, .cargo_a = 2, .cargo_b = 3, .raw_terrain = 0x0F, .hud_px_x = 0x94, .side_flag = 1, .transport_en = 1, .army2_flags1c = 0, .frame_gate = 15, .summary_en = 0, .rem_cap = 0, .expect_draws = null },
        // Army 2 APC with flags_1c = 2 (transport disabled for Army 2 while active_cursor_state = 1 has flags_1c = 0)
        .{ .idx = 65, .tx = 3, .ty = 2, .utype = 7, .hp_raw = 0, .cargo_a = 2, .cargo_b = 0, .raw_terrain = 0x01, .hud_px_x = 3, .side_flag = 0, .transport_en = 1, .army2_flags1c = 2, .frame_gate = 15, .summary_en = 0, .rem_cap = 0, .expect_draws = null },
        // Capturable City (terrain_id = 10, owner=1 -> 0x2A): cap_pts = 20 (hp_raw=0), cap_pts = 10 (hp_raw=10) blink off (9) & on (10) on left & right panels
        .{ .idx = 1, .tx = 2, .ty = 2, .utype = 6, .hp_raw = 0, .cargo_a = 0, .cargo_b = 0, .raw_terrain = 0x2A, .hud_px_x = 3, .side_flag = 0, .transport_en = 0, .army2_flags1c = 0, .frame_gate = 9, .summary_en = 0, .rem_cap = 0, .expect_draws = null },
        .{ .idx = 1, .tx = 2, .ty = 2, .utype = 6, .hp_raw = 10, .cargo_a = 0, .cargo_b = 0, .raw_terrain = 0x2A, .hud_px_x = 3, .side_flag = 0, .transport_en = 0, .army2_flags1c = 0, .frame_gate = 9, .summary_en = 0, .rem_cap = 0, .expect_draws = null },
        .{ .idx = 1, .tx = 2, .ty = 2, .utype = 6, .hp_raw = 10, .cargo_a = 0, .cargo_b = 0, .raw_terrain = 0x2A, .hud_px_x = 3, .side_flag = 0, .transport_en = 0, .army2_flags1c = 0, .frame_gate = 10, .summary_en = 0, .rem_cap = 0, .expect_draws = null },
        .{ .idx = 1, .tx = 2, .ty = 2, .utype = 6, .hp_raw = 10, .cargo_a = 0, .cargo_b = 0, .raw_terrain = 0x2A, .hud_px_x = 0x94, .side_flag = 1, .transport_en = 0, .army2_flags1c = 0, .frame_gate = 10, .summary_en = 0, .rem_cap = 0, .expect_draws = null },
        // Empty tile (idx=0) exercising drawHudArmySummaryNative y - y_off on left & right panels
        .{ .idx = 0, .tx = 5, .ty = 2, .utype = 0, .hp_raw = 0, .cargo_a = 0, .cargo_b = 0, .raw_terrain = 0x2A, .hud_px_x = 3, .side_flag = 0, .transport_en = 0, .army2_flags1c = 0, .frame_gate = 10, .summary_en = 1, .rem_cap = 15, .expect_draws = null },
        .{ .idx = 0, .tx = 5, .ty = 2, .utype = 0, .hp_raw = 0, .cargo_a = 0, .cargo_b = 0, .raw_terrain = 0x2A, .hud_px_x = 0x94, .side_flag = 1, .transport_en = 0, .army2_flags1c = 0, .frame_gate = 10, .summary_en = 1, .rem_cap = 0, .expect_draws = null },
    };

    for (hud_cases) |hc| {
        if (hc.idx != 0) {
            const urec = unit_list +% @as(u32, hc.idx) *% @as(u32, types.unit_record_stride);
            rt.bus_write8(urec +% 0, hc.utype);
            rt.bus_write8(urec +% 1, 0);
            rt.bus_write8(urec +% 2, hc.tx);
            rt.bus_write8(urec +% 3, hc.ty);
            rt.bus_write8(urec +% 4, 100);
            rt.bus_write8(urec +% 5, hc.hp_raw << 3);
            rt.bus_write8(urec +% 6, 50);
            rt.bus_write8(urec +% 7, hc.cargo_a);
            rt.bus_write8(urec +% 8, hc.cargo_b);
        }
        setOcc(ws, hc.tx, hc.ty, hc.idx);
        const row2 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, hc.ty));
        rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.terrain_layer_off, @as(u32, row2) +% hc.tx), hc.raw_terrain);
        rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row2) +% hc.tx), 0x01);
        rt.bus_write8(entityPtr(entity_tbl, 2) +% @offsetOf(types.UnitEntity, "flags_1c"), hc.army2_flags1c);
        rt.bus_write8(entityPtr(entity_tbl, 1) +% @offsetOf(types.UnitEntity, "controller_type"), 1);
        rt.bus_write8(entityPtr(entity_tbl, 2) +% @offsetOf(types.UnitEntity, "controller_type"), 2);
        rt.bus_write8(entityPtr(entity_tbl, 1) +% 0x10, 4);
        rt.bus_write8(entityPtr(entity_tbl, 2) +% 0x10, 3);
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.transport_enabled_off, hc.transport_en);
        rt.bus_write8(types.addr.battle_ui_state +% 0x30, hc.summary_en);
        rt.bus_write8(types.addr.battle_ui_state +% 0x31, hc.rem_cap);
        rt.bus_write32(types.addr.frame_gate_mask, hc.frame_gate);

        const seedHud = struct {
            fn f(tx: u8, ty: u8, px_x: i32, side_flag: u8) void {
                rt.bus_write16(types.addr.cursor_tile_x, tx);
                rt.bus_write16(types.addr.cursor_tile_y, ty);
                rt.bus_write8(types.addr.hud_panel_state +% 8, side_flag);
                rt.bus_write8(types.addr.hud_panel_state +% 0x10, tx);
                rt.bus_write8(types.addr.hud_panel_state +% 0x11, ty);
                rt.bus_write32(types.addr.hud_panel_state +% 0xC, @bitCast(px_x));
                rt.bus_write8(types.addr.palette_synced_flag, 0);
                rt.bus_write16(types.addr.dma_queue_count, 0);
                rt.bus_write16(types.addr.oam_queue_used, 0);
                @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x3F000]))[0 .. 4 + 32 * 16], 0);
                rt.bus_write8(types.addr.dispcnt_shadow +% 1, 0);
                rt.bus_write8(types.addr.bldcnt_shadow, 0);
                rt.bus_write8(types.addr.bldalpha_shadow, 0xFF);
                @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x10274]))[0..256], 0);
                @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x11D24]))[0..256], 0);
                @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x13D4C]))[0..512], 0);
                @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x1EF0]))[0..1024], 0);
            }
        }.f;

        seedHud(hc.tx, hc.ty, hc.hud_px_x, hc.side_flag);
        ui.renderBattleInfoHudNative();
        const nh_dma = rt.bus_read16(types.addr.dma_queue_count);
        const nh_draws = rt.bus_read32(0x0203_F000);
        try std.testing.expect(nh_draws <= 32);
        var nh_args: [32][4]u32 = undefined;
        for (0..32) |k| {
            const base = 0x0203_F004 +% @as(u32, @intCast(k)) * 16;
            nh_args[k] = .{
                rt.bus_read32(base),
                rt.bus_read32(base +% 4),
                rt.bus_read32(base +% 8),
                rt.bus_read32(base +% 12),
            };
        }
        const nh_win = [7]u8{
            rt.bus_read8(types.addr.dispcnt_shadow +% 1),
            rt.bus_read8(types.addr.hud_win_x_lo),
            rt.bus_read8(types.addr.hud_win_x_hi),
            rt.bus_read8(types.addr.hud_win_y_lo),
            rt.bus_read8(types.addr.hud_win_y_hi),
            rt.bus_read8(types.addr.bldcnt_shadow),
            rt.bus_read8(types.addr.bldalpha_shadow),
        };
        var nh_dbuf: [256]u8 = undefined;
        var nh_obuf: [256]u8 = undefined;
        var nh_pbuf: [1024]u8 = undefined;
        readBytes(types.addr.dma_queue_buf, &nh_dbuf);
        readBytes(types.addr.oam_queue, &nh_obuf);
        readBytes(types.addr.palette_shadow_buf, &nh_pbuf);

        seedHud(hc.tx, hc.ty, hc.hud_px_x, hc.side_flag);
        _ = runInterp(0x0802AD80, .{ 0, 0, 0, 0 });
        const ih_draws = rt.bus_read32(0x0203_F000);
        var ih_args: [32][4]u32 = undefined;
        for (0..32) |k| {
            const base = 0x0203_F004 +% @as(u32, @intCast(k)) * 16;
            ih_args[k] = .{
                rt.bus_read32(base),
                rt.bus_read32(base +% 4),
                rt.bus_read32(base +% 8),
                rt.bus_read32(base +% 12),
            };
        }
        try std.testing.expectEqual(rt.bus_read16(types.addr.dma_queue_count), nh_dma);
        try std.testing.expectEqual(ih_draws, nh_draws);
        if (hc.expect_draws) |exp_d| {
            try std.testing.expectEqual(exp_d, nh_draws);
        }
        for (0..nh_draws) |k| {
            try std.testing.expectEqualSlices(u32, &ih_args[k], &nh_args[k]);
        }
        const ih_win = [7]u8{
            rt.bus_read8(types.addr.dispcnt_shadow +% 1),
            rt.bus_read8(types.addr.hud_win_x_lo),
            rt.bus_read8(types.addr.hud_win_x_hi),
            rt.bus_read8(types.addr.hud_win_y_lo),
            rt.bus_read8(types.addr.hud_win_y_hi),
            rt.bus_read8(types.addr.bldcnt_shadow),
            rt.bus_read8(types.addr.bldalpha_shadow),
        };
        try std.testing.expectEqualSlices(u8, &ih_win, &nh_win);
        var ih_dbuf: [256]u8 = undefined;
        var ih_obuf: [256]u8 = undefined;
        var ih_pbuf: [1024]u8 = undefined;
        readBytes(types.addr.dma_queue_buf, &ih_dbuf);
        readBytes(types.addr.oam_queue, &ih_obuf);
        readBytes(types.addr.palette_shadow_buf, &ih_pbuf);
        try std.testing.expectEqualSlices(u8, &ih_dbuf, &nh_dbuf);
        try std.testing.expectEqualSlices(u8, &ih_obuf, &nh_obuf);
        try std.testing.expectEqualSlices(u8, &ih_pbuf, &nh_pbuf);
    }

    // 11. drawHudUnitPreviewTextNative (0x0802B7D4) & renderBattleInfoHudNative (0x0802AD80)
    //     with attack_target_cursor_proc_def active and asymmetric attacker/defender preview damage
    const atk_urec = unit_list +% 1 *% @as(u32, types.unit_record_stride);
    rt.bus_write8(atk_urec +% 0, 5); // Tank (Army 1) at (3, 2)
    rt.bus_write8(atk_urec +% 1, 0);
    rt.bus_write8(atk_urec +% 2, 3);
    rt.bus_write8(atk_urec +% 3, 2);
    rt.bus_write8(atk_urec +% 4, 100 | 0x80); // 100 HP + ammo bit 0
    rt.bus_write8(atk_urec +% 5, 0x04); // primaryAmmo = 9 (bits 7..10 of u16(+4))
    rt.bus_write8(atk_urec +% 6, 70);
    rt.bus_write8(atk_urec +% 7, 0);
    rt.bus_write8(atk_urec +% 8, 0);

    const def_urec = unit_list +% 65 *% @as(u32, types.unit_record_stride);
    rt.bus_write8(def_urec +% 0, 1); // Infantry (Army 2) at (4, 2)
    rt.bus_write8(def_urec +% 1, 0);
    rt.bus_write8(def_urec +% 2, 4);
    rt.bus_write8(def_urec +% 3, 2);
    rt.bus_write8(def_urec +% 4, 100);
    rt.bus_write8(def_urec +% 5, 0);
    rt.bus_write8(def_urec +% 6, 99);
    rt.bus_write8(def_urec +% 7, 0);
    rt.bus_write8(def_urec +% 8, 0);

    const row2_atk = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 2));
    setOcc(ws, 3, 2, 1);
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.terrain_layer_off, @as(u32, row2_atk) +% 3), 0x01); // Plain
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row2_atk) +% 3), 0x01);
    setOcc(ws, 4, 2, 65);
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.terrain_layer_off, @as(u32, row2_atk) +% 4), 0x4A); // Army 2 City
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row2_atk) +% 4), 0x01);

    rt.bus_write8(entityPtr(entity_tbl, 1) +% @offsetOf(types.UnitEntity, "flags_1c"), 0);
    rt.bus_write8(entityPtr(entity_tbl, 2) +% @offsetOf(types.UnitEntity, "flags_1c"), 0);
    rt.bus_write8(entityPtr(entity_tbl, 1) +% @offsetOf(types.UnitEntity, "controller_type"), 1);
    rt.bus_write8(entityPtr(entity_tbl, 2) +% @offsetOf(types.UnitEntity, "controller_type"), 2);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.transport_enabled_off, 0);
    rt.bus_write8(types.addr.battle_ui_state +% 0x30, 0);
    rt.bus_write8(types.addr.battle_ui_state +% 0x31, 0);
    rt.bus_write32(types.addr.frame_gate_mask, 15);
    rt.bus_write8(types.addr.selected_unit_idx, 1);
    rt.bus_write16(types.addr.unit_move_target, 3);
    rt.bus_write16(types.addr.unit_move_target +% 2, 2);
    rt.bus_write16(types.addr.cursor_tile_x, 4);
    rt.bus_write16(types.addr.cursor_tile_y, 2);
    rt.bus_write32(types.addr.proc_table +% @offsetOf(types.ProcSlot, "script_start"), types.addr.attack_target_cursor_proc_def);

    for ([_]struct { px_x: i16, side: i16 }{
        .{ .px_x = 3, .side = 0 },
        .{ .px_x = 0x94, .side = 1 },
    }) |pc| {
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x3F000]))[0 .. 4 + 32 * 16], 0);
        rt.bus_write16(types.addr.oam_queue_used, 0);
        rt.bus_write16(types.addr.battle_ctx_attacker +% 0x14, 0);
        rt.bus_write16(types.addr.battle_ctx_defender +% 0x14, 0);
        ui.drawHudUnitPreviewTextNative(pc.px_x, 2, pc.side);
        const nat_att_dmg: i16 = @bitCast(rt.bus_read16(types.addr.battle_ctx_attacker +% 0x14));
        const nat_def_dmg: i16 = @bitCast(rt.bus_read16(types.addr.battle_ctx_defender +% 0x14));
        try std.testing.expect(nat_att_dmg != nat_def_dmg);
        const np_draws = rt.bus_read32(0x0203_F000);
        try std.testing.expect(np_draws > 0 and np_draws <= 32);
        var np_args: [32][4]u32 = undefined;
        for (0..32) |k| {
            const base = 0x0203_F004 +% @as(u32, @intCast(k)) * 16;
            np_args[k] = .{
                rt.bus_read32(base),
                rt.bus_read32(base +% 4),
                rt.bus_read32(base +% 8),
                rt.bus_read32(base +% 12),
            };
        }

        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x3F000]))[0 .. 4 + 32 * 16], 0);
        rt.bus_write16(types.addr.oam_queue_used, 0);
        rt.bus_write16(types.addr.battle_ctx_attacker +% 0x14, 0);
        rt.bus_write16(types.addr.battle_ctx_defender +% 0x14, 0);
        _ = runInterp(0x0802B7D4, .{ @bitCast(@as(i32, pc.px_x)), 2, @bitCast(@as(i32, pc.side)), 0 });
        try std.testing.expectEqual(@as(i16, @bitCast(rt.bus_read16(types.addr.battle_ctx_attacker +% 0x14))), nat_att_dmg);
        try std.testing.expectEqual(@as(i16, @bitCast(rt.bus_read16(types.addr.battle_ctx_defender +% 0x14))), nat_def_dmg);
        const ip_draws = rt.bus_read32(0x0203_F000);
        try std.testing.expectEqual(ip_draws, np_draws);
        for (0..np_draws) |k| {
            const base = 0x0203_F004 +% @as(u32, @intCast(k)) * 16;
            const ip_arg = [4]u32{
                rt.bus_read32(base),
                rt.bus_read32(base +% 4),
                rt.bus_read32(base +% 8),
                rt.bus_read32(base +% 12),
            };
            try std.testing.expectEqualSlices(u32, &ip_arg, &np_args[k]);
        }

        const seedAttackHud = struct {
            fn f(px_x: i32, side_flag: u8) void {
                rt.bus_write16(types.addr.cursor_tile_x, 4);
                rt.bus_write16(types.addr.cursor_tile_y, 2);
                rt.bus_write8(types.addr.hud_panel_state +% 8, side_flag);
                rt.bus_write8(types.addr.hud_panel_state +% 0x10, 4);
                rt.bus_write8(types.addr.hud_panel_state +% 0x11, 2);
                rt.bus_write32(types.addr.hud_panel_state +% 0xC, @bitCast(px_x));
                rt.bus_write8(types.addr.palette_synced_flag, 0);
                rt.bus_write16(types.addr.dma_queue_count, 0);
                rt.bus_write16(types.addr.oam_queue_used, 0);
                rt.bus_write16(types.addr.battle_ctx_attacker +% 0x14, 0);
                rt.bus_write16(types.addr.battle_ctx_defender +% 0x14, 0);
                @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x3F000]))[0 .. 4 + 32 * 16], 0);
                rt.bus_write8(types.addr.dispcnt_shadow +% 1, 0);
                rt.bus_write8(types.addr.bldcnt_shadow, 0);
                rt.bus_write8(types.addr.bldalpha_shadow, 0xFF);
                @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x10274]))[0..256], 0);
                @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x11D24]))[0..256], 0);
                @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x13D4C]))[0..512], 0);
                @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x1EF0]))[0..1024], 0);
            }
        }.f;

        seedAttackHud(pc.px_x, @intCast(pc.side));
        ui.renderBattleInfoHudNative();
        const nha_dma = rt.bus_read16(types.addr.dma_queue_count);
        const nha_draws = rt.bus_read32(0x0203_F000);
        try std.testing.expect(nha_draws <= 32);
        var nha_args: [32][4]u32 = undefined;
        for (0..32) |k| {
            const base = 0x0203_F004 +% @as(u32, @intCast(k)) * 16;
            nha_args[k] = .{
                rt.bus_read32(base),
                rt.bus_read32(base +% 4),
                rt.bus_read32(base +% 8),
                rt.bus_read32(base +% 12),
            };
        }
        const nha_win = [7]u8{
            rt.bus_read8(types.addr.dispcnt_shadow +% 1),
            rt.bus_read8(types.addr.hud_win_x_lo),
            rt.bus_read8(types.addr.hud_win_x_hi),
            rt.bus_read8(types.addr.hud_win_y_lo),
            rt.bus_read8(types.addr.hud_win_y_hi),
            rt.bus_read8(types.addr.bldcnt_shadow),
            rt.bus_read8(types.addr.bldalpha_shadow),
        };
        var nha_dbuf: [256]u8 = undefined;
        var nha_obuf: [256]u8 = undefined;
        var nha_pbuf: [1024]u8 = undefined;
        readBytes(types.addr.dma_queue_buf, &nha_dbuf);
        readBytes(types.addr.oam_queue, &nha_obuf);
        readBytes(types.addr.palette_shadow_buf, &nha_pbuf);

        seedAttackHud(pc.px_x, @intCast(pc.side));
        _ = runInterp(0x0802AD80, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read16(types.addr.dma_queue_count), nha_dma);
        const iha_draws = rt.bus_read32(0x0203_F000);
        try std.testing.expectEqual(iha_draws, nha_draws);
        for (0..nha_draws) |k| {
            const base = 0x0203_F004 +% @as(u32, @intCast(k)) * 16;
            const iha_arg = [4]u32{
                rt.bus_read32(base),
                rt.bus_read32(base +% 4),
                rt.bus_read32(base +% 8),
                rt.bus_read32(base +% 12),
            };
            try std.testing.expectEqualSlices(u32, &iha_arg, &nha_args[k]);
        }
        const iha_win = [7]u8{
            rt.bus_read8(types.addr.dispcnt_shadow +% 1),
            rt.bus_read8(types.addr.hud_win_x_lo),
            rt.bus_read8(types.addr.hud_win_x_hi),
            rt.bus_read8(types.addr.hud_win_y_lo),
            rt.bus_read8(types.addr.hud_win_y_hi),
            rt.bus_read8(types.addr.bldcnt_shadow),
            rt.bus_read8(types.addr.bldalpha_shadow),
        };
        try std.testing.expectEqualSlices(u8, &iha_win, &nha_win);
        var iha_dbuf: [256]u8 = undefined;
        var iha_obuf: [256]u8 = undefined;
        var iha_pbuf: [1024]u8 = undefined;
        readBytes(types.addr.dma_queue_buf, &iha_dbuf);
        readBytes(types.addr.oam_queue, &iha_obuf);
        readBytes(types.addr.palette_shadow_buf, &iha_pbuf);
        try std.testing.expectEqualSlices(u8, &iha_dbuf, &nha_dbuf);
        try std.testing.expectEqualSlices(u8, &iha_obuf, &nha_obuf);
        try std.testing.expectEqualSlices(u8, &iha_pbuf, &nha_pbuf);
    }

    rt.bus_write32(types.addr.proc_table +% @offsetOf(types.ProcSlot, "script_start"), 0);
    @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x3F000]))[0 .. 4 + 32 * 16], 0);
    for (0..8) |k| rt.bus_write32(0x0300_6724 +% @as(u32, @intCast(k)) * 4, 0);
}

test "oracle 9I.3-b1: combat HUD digits, curtain strips/procs, byte copy, ordering, launch & move origin" {
    resetWram();

    const entityPtr = struct {
        fn p(base: u32, slot: u16) u32 {
            return base +% @as(u32, slot) *% @as(u32, types.entity_stride);
        }
    }.p;

    // Install Thumb draw-recorder stub at 0x0300_6724 recording count at 0x0203_F000 and (r0..r3) at 0x0203_F004+
    const installDrawStub = struct {
        fn f() void {
            rt.bus_write16(0x0300_6724, 0xB430); // push {r4, r5}
            rt.bus_write16(0x0300_6726, 0x4C06); // ldr r4, [pc, #24] -> 0x0300_6740
            rt.bus_write16(0x0300_6728, 0x6825); // ldr r5, [r4, #0]
            rt.bus_write16(0x0300_672A, 0x012D); // lsl r5, r5, #4
            rt.bus_write16(0x0300_672C, 0x192D); // add r5, r5, r4
            rt.bus_write16(0x0300_672E, 0x6068); // str r0, [r5, #4]
            rt.bus_write16(0x0300_6730, 0x60A9); // str r1, [r5, #8]
            rt.bus_write16(0x0300_6732, 0x60EA); // str r2, [r5, #12]
            rt.bus_write16(0x0300_6734, 0x612B); // str r3, [r5, #16]
            rt.bus_write16(0x0300_6736, 0x6825); // ldr r5, [r4, #0]
            rt.bus_write16(0x0300_6738, 0x3501); // add r5, #1
            rt.bus_write16(0x0300_673A, 0x6025); // str r5, [r4, #0]
            rt.bus_write16(0x0300_673C, 0xBC30); // pop {r4, r5}
            rt.bus_write16(0x0300_673E, 0x4770); // bx lr
            rt.bus_write32(0x0300_6740, 0x0203_F000);
        }
    }.f;
    installDrawStub();

    // 1. drawHudDecimalDigitsNative (0x0802C0C4) & drawHudAltDecimalDigitsNative (0x0802C11C)
    for ([_]struct { x: u16, y: u8, val: u32 }{
        .{ .x = 40, .y = 20, .val = 0 },
        .{ .x = 120, .y = 32, .val = 12345 },
        .{ .x = 5, .y = 250, .val = 987 }, // wraps x: 5 -> 510 -> 503
    }) |dc| {
        // Primary digits (0x0802C0C4)
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x3F000]))[0 .. 4 + 16 * 16], 0);
        battle.drawHudDecimalDigitsNative(dc.x, dc.y, dc.val);
        const nd0 = rt.bus_read32(0x0203_F000);
        try std.testing.expect(nd0 > 0 and nd0 <= 16);
        var nargs0: [16][4]u32 = undefined;
        for (0..nd0) |k| {
            const base = 0x0203_F004 +% @as(u32, @intCast(k)) * 16;
            nargs0[k] = .{ rt.bus_read32(base), rt.bus_read32(base +% 4), rt.bus_read32(base +% 8), rt.bus_read32(base +% 12) };
        }
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x3F000]))[0 .. 4 + 16 * 16], 0);
        _ = runInterp(0x0802C0C4, .{ dc.x, dc.y, dc.val, 0 });
        try std.testing.expectEqual(rt.bus_read32(0x0203_F000), nd0);
        for (0..nd0) |k| {
            const base = 0x0203_F004 +% @as(u32, @intCast(k)) * 16;
            const iarg = [4]u32{ rt.bus_read32(base), rt.bus_read32(base +% 4), rt.bus_read32(base +% 8), rt.bus_read32(base +% 12) };
            try std.testing.expectEqualSlices(u32, &iarg, &nargs0[k]);
        }

        // Alt digits (0x0802C11C)
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x3F000]))[0 .. 4 + 16 * 16], 0);
        battle.drawHudAltDecimalDigitsNative(dc.x, dc.y, dc.val);
        const nd1 = rt.bus_read32(0x0203_F000);
        try std.testing.expectEqual(nd0, nd1);
        var nargs1: [16][4]u32 = undefined;
        for (0..nd1) |k| {
            const base = 0x0203_F004 +% @as(u32, @intCast(k)) * 16;
            nargs1[k] = .{ rt.bus_read32(base), rt.bus_read32(base +% 4), rt.bus_read32(base +% 8), rt.bus_read32(base +% 12) };
        }
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x3F000]))[0 .. 4 + 16 * 16], 0);
        _ = runInterp(0x0802C11C, .{ dc.x, dc.y, dc.val, 0 });
        try std.testing.expectEqual(rt.bus_read32(0x0203_F000), nd1);
        for (0..nd1) |k| {
            const base = 0x0203_F004 +% @as(u32, @intCast(k)) * 16;
            const iarg = [4]u32{ rt.bus_read32(base), rt.bus_read32(base +% 4), rt.bus_read32(base +% 8), rt.bus_read32(base +% 12) };
            try std.testing.expectEqualSlices(u32, &iarg, &nargs1[k]);
        }
    }

    // 2. fillBattleCurtainTileStripNative (0x0802C174)
    for ([_]struct { col: u8, tile: i16, pal: i16 }{
        .{ .col = 0, .tile = -2, .pal = 0 },
        .{ .col = 3, .tile = 2, .pal = 1 },
        .{ .col = 14, .tile = 9, .pal = 0 },
    }) |fc| {
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x12B40]))[0..0x500], 0xAA);
        battle.fillBattleCurtainTileStripNative(fc.col, fc.tile, fc.pal);
        var nat_buf: [0x500]u8 = undefined;
        readBytes(types.addr.bg2_reach_tilemap_buf, &nat_buf);

        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x12B40]))[0..0x500], 0xAA);
        _ = runInterp(0x0802C174, .{ fc.col, @bitCast(@as(i32, fc.tile)), @bitCast(@as(i32, fc.pal)), 0 });
        var int_buf: [0x500]u8 = undefined;
        readBytes(types.addr.bg2_reach_tilemap_buf, &int_buf);
        try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);
    }

    // 3. stepBattleCurtainOpenProcNative (0x0802C264) & stepBattleCurtainCloseProcNative (0x0802C2BC)
    const proc0 = types.addr.proc_table;
    for ([_]u16{ 0, 5, 0x15 }) |timer_val| {
        // Open proc
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x12B40]))[0..0x500], 0);
        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0..types.proc_slot_stride], 0);
        rt.bus_write32(proc0 +% @offsetOf(types.ProcSlot, "on_idle"), 0x0802_C265);
        rt.bus_write16(proc0 +% types.ProcSlot.timer_1e_off, timer_val);
        battle.stepBattleCurtainOpenProcNative(proc0);
        var nat_open_tiles: [0x500]u8 = undefined;
        var nat_open_proc: [types.proc_slot_stride]u8 = undefined;
        readBytes(types.addr.bg2_reach_tilemap_buf, &nat_open_tiles);
        readBytes(proc0, &nat_open_proc);

        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x12B40]))[0..0x500], 0);
        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0..types.proc_slot_stride], 0);
        rt.bus_write32(proc0 +% @offsetOf(types.ProcSlot, "on_idle"), 0x0802_C265);
        rt.bus_write16(proc0 +% types.ProcSlot.timer_1e_off, timer_val);
        _ = runInterp(0x0802C264, .{ proc0, 0, 0, 0 });
        var int_open_tiles: [0x500]u8 = undefined;
        var int_open_proc: [types.proc_slot_stride]u8 = undefined;
        readBytes(types.addr.bg2_reach_tilemap_buf, &int_open_tiles);
        readBytes(proc0, &int_open_proc);
        try std.testing.expectEqualSlices(u8, &int_open_tiles, &nat_open_tiles);
        try std.testing.expectEqualSlices(u8, &int_open_proc, &nat_open_proc);

        // Close proc
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x12B40]))[0..0x500], 0);
        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0..types.proc_slot_stride], 0);
        rt.bus_write32(proc0 +% @offsetOf(types.ProcSlot, "on_idle"), 0x0802_C2BD);
        rt.bus_write16(proc0 +% types.ProcSlot.timer_1e_off, timer_val);
        battle.stepBattleCurtainCloseProcNative(proc0);
        var nat_close_tiles: [0x500]u8 = undefined;
        var nat_close_proc: [types.proc_slot_stride]u8 = undefined;
        readBytes(types.addr.bg2_reach_tilemap_buf, &nat_close_tiles);
        readBytes(proc0, &nat_close_proc);

        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x12B40]))[0..0x500], 0);
        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0..types.proc_slot_stride], 0);
        rt.bus_write32(proc0 +% @offsetOf(types.ProcSlot, "on_idle"), 0x0802_C2BD);
        rt.bus_write16(proc0 +% types.ProcSlot.timer_1e_off, timer_val);
        _ = runInterp(0x0802C2BC, .{ proc0, 0, 0, 0 });
        var int_close_tiles: [0x500]u8 = undefined;
        var int_close_proc: [types.proc_slot_stride]u8 = undefined;
        readBytes(types.addr.bg2_reach_tilemap_buf, &int_close_tiles);
        readBytes(proc0, &int_close_proc);
        try std.testing.expectEqualSlices(u8, &int_close_tiles, &nat_close_tiles);
        try std.testing.expectEqualSlices(u8, &int_close_proc, &nat_close_proc);
    }

    // 4. copyBytesNative (0x0802C5E0): len=0 & len=23
    {
        const src_addr: u32 = 0x0203_F200;
        const dst_addr: u32 = 0x0203_F240;
        for (0..32) |i| {
            rt.bus_write8(src_addr +% @as(u32, @intCast(i)), @truncate(0x10 + i * 3));
        }
        for ([_]u32{ 0, 23 }) |len| {
            @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x3F240]))[0..32], 0xEE);
            battle.copyBytesNative(src_addr, dst_addr, len);
            var nat_cp: [32]u8 = undefined;
            readBytes(dst_addr, &nat_cp);

            @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x3F240]))[0..32], 0xEE);
            _ = runInterp(0x0802C5E0, .{ src_addr, dst_addr, len, 0 });
            var int_cp: [32]u8 = undefined;
            readBytes(dst_addr, &int_cp);
            try std.testing.expectEqualSlices(u8, &int_cp, &nat_cp);
        }
    }

    // 5. isCombatMenuRootProcDefNative (0x0802C680)
    for ([_]u32{ types.addr.combat_menu_root_proc_def, types.addr.combat_menu_root_proc_def + 1, 0 }) |ptr| {
        const nat_res = battle.isCombatMenuRootProcDefNative(ptr);
        const int_res = runInterp(0x0802C680, .{ ptr, 0, 0, 0 }) != 0;
        try std.testing.expectEqual(int_res, nat_res);
    }

    // 6. selectMapBattleAttackAnimPtrNative (0x0802C94C) — all 4 directions + tie
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const unit_a = unit_list +% 1 *% @as(u32, types.unit_record_stride);
    const unit_b = unit_list +% 65 *% @as(u32, types.unit_record_stride);
    for ([_]struct { ax: u8, ay: u8, bx: u8, by: u8 }{
        .{ .ax = 5, .ay = 5, .bx = 2, .by = 5 }, // right
        .{ .ax = 2, .ay = 5, .bx = 5, .by = 5 }, // left
        .{ .ax = 5, .ay = 5, .bx = 5, .by = 2 }, // down
        .{ .ax = 5, .ay = 2, .bx = 5, .by = 5 }, // up
        .{ .ax = 5, .ay = 5, .bx = 7, .by = 7 }, // |dx| == |dy| -> left
    }) |dc| {
        rt.bus_write8(unit_a +% @offsetOf(types.UnitRecord, "tile_x"), dc.ax);
        rt.bus_write8(unit_a +% @offsetOf(types.UnitRecord, "tile_y"), dc.ay);
        rt.bus_write8(unit_b +% @offsetOf(types.UnitRecord, "tile_x"), dc.bx);
        rt.bus_write8(unit_b +% @offsetOf(types.UnitRecord, "tile_y"), dc.by);
        const nat_ptr = battle.selectMapBattleAttackAnimPtrNative(unit_a, unit_b);
        const int_ptr = runInterp(0x0802C94C, .{ unit_a, unit_b, 0, 0 });
        try std.testing.expectEqual(int_ptr, nat_ptr);
    }

    // 7. isUnitOrderedBeforeInBattleSceneNative (0x0802CE68) — x comparison + hq_x tie-break
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);
    for ([_]struct { ax: u8, bx: u8, hq1: u8, hq2: u8 }{
        .{ .ax = 7, .bx = 4, .hq1 = 2, .hq2 = 10 },
        .{ .ax = 4, .bx = 7, .hq1 = 10, .hq2 = 2 },
        .{ .ax = 5, .bx = 5, .hq1 = 12, .hq2 = 3 },
        .{ .ax = 5, .bx = 5, .hq1 = 3, .hq2 = 12 },
        .{ .ax = 5, .bx = 5, .hq1 = 6, .hq2 = 6 },
    }) |oc| {
        rt.bus_write8(unit_a +% @offsetOf(types.UnitRecord, "tile_x"), oc.ax);
        rt.bus_write8(unit_b +% @offsetOf(types.UnitRecord, "tile_x"), oc.bx);
        rt.bus_write8(entityPtr(entity_tbl, 1) +% types.UnitEntity.hq_x_off, oc.hq1);
        rt.bus_write8(entityPtr(entity_tbl, 2) +% types.UnitEntity.hq_x_off, oc.hq2);
        const nat_ord = battle.isUnitOrderedBeforeInBattleSceneNative(unit_a, unit_b);
        const int_ord: u8 = @truncate(runInterp(0x0802CE68, .{ unit_a, unit_b, 0, 0 }));
        try std.testing.expectEqual(int_ord, nat_ord);
    }

    // 8. saveUnitMoveOriginNative (0x0802D6F4) & restoreUnitMoveOriginNative (0x0802D70C)
    rt.bus_write16(types.addr.unit_move_origin, 0x0013);
    rt.bus_write16(types.addr.unit_move_origin +% 2, 0x0007);
    rt.bus_write32(types.addr.saved_unit_move_origin, 0);
    unit.saveUnitMoveOriginNative();
    const nat_saved_orig = rt.bus_read32(types.addr.saved_unit_move_origin);
    rt.bus_write32(types.addr.saved_unit_move_origin, 0);
    _ = runInterp(0x0802D6F4, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read32(types.addr.saved_unit_move_origin), nat_saved_orig);

    rt.bus_write32(types.addr.unit_move_origin, 0);
    unit.restoreUnitMoveOriginNative();
    const nat_rest_orig = rt.bus_read32(types.addr.unit_move_origin);
    rt.bus_write32(types.addr.unit_move_origin, 0);
    _ = runInterp(0x0802D70C, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read32(types.addr.unit_move_origin), nat_rest_orig);

    // 9. launchCombatResolutionNative (0x0802CF04): target == 0 (ammo/wait) & target != 0 (anim-on/off/mode3)
    const seedCombatLaunch = struct {
        fn f(mode_09: u8, ctrl1: u8, atk_ammo: u16) void {
            resetWram();
            const ws = seedMapDimensions(16, 12);
            const ul = rt.bus_read32(types.addr.unit_list_ptr);
            const et = rt.bus_read32(types.addr.entity_table_ptr);

            // Plain tiles everywhere + City for defender
            const row4 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 4));
            for (0..16) |tx| {
                rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.terrain_layer_off, @as(u32, row4) +% @as(u32, @intCast(tx))), 0x01);
                rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row4) +% @as(u32, @intCast(tx))), 0x01);
            }
            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.terrain_layer_off, @as(u32, row4) +% 6), 0x4A); // City

            // Army 1 = Andy (co_id=1), Army 2 = Max (co_id=2)
            const e1 = seedEntity(1, 1, 0, 0);
            rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "army_id"), 1);
            rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "controller_type"), ctrl1);
            rt.bus_write8(e1 +% types.UnitEntity.hq_x_off, 2);
            rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "funds"), 500);

            const e2 = seedEntity(2, 2, 0, 0);
            rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "army_id"), 2);
            rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "controller_type"), 1);
            rt.bus_write8(e2 +% types.UnitEntity.hq_x_off, 14);
            rt.bus_write32(e2 +% @offsetOf(types.UnitEntity, "funds"), 200);

            // Unit 1: Tank (type 6) at (5,4)
            const unit1 = ul +% 1 *% @as(u32, types.unit_record_stride);
            rt.bus_write8(unit1 +% 0, 6); // Tank
            rt.bus_write8(unit1 +% 1, 0);
            rt.bus_write8(unit1 +% 2, 5);
            rt.bus_write8(unit1 +% 3, 4);
            rt.bus_write16(unit1 +% 4, 100 | (atk_ammo << 7));
            rt.bus_write8(unit1 +% 6, 70);

            // Unit 65: Tank (type 6) at (6,4)
            const unit65 = ul +% 65 *% @as(u32, types.unit_record_stride);
            rt.bus_write8(unit65 +% 0, 6);
            rt.bus_write8(unit65 +% 1, 0);
            rt.bus_write8(unit65 +% 2, 6);
            rt.bus_write8(unit65 +% 3, 4);
            rt.bus_write16(unit65 +% 4, 100 | (9 << 7));
            rt.bus_write8(unit65 +% 6, 70);

            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, @as(u32, row4) +% 5), 1);
            rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, @as(u32, row4) +% 6), 65);
            rt.bus_write32(types.addr.active_unit_ptr, unit1);
            rt.bus_write8(types.addr.selected_unit_idx, 1);
            rt.bus_write16(types.addr.active_cursor_state, 1);
            rt.bus_write16(types.addr.unit_move_origin, 4);
            rt.bus_write16(types.addr.unit_move_origin +% 2, 4);
            rt.bus_write16(types.addr.unit_move_target, 5);
            rt.bus_write16(types.addr.unit_move_target +% 2, 4);
            rt.bus_write8(types.addr.move_fuel_cost, 1);

            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_powers_enabled_off, 1);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.mode_flag_09_off, mode_09);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, 1);
            rt.bus_write32(types.addr.rng_seed, 0x1234_5678);
            rt.bus_write16(types.addr.battle_turn_counter, 4);
            _ = et;
        }
    }.f;

    // 9a. target == 0 (ammo decrement + wait)
    seedCombatLaunch(0, 0, 5);
    battle.launchCombatResolutionNative(0, 10);
    var nat_u1_wait: [types.unit_record_stride]u8 = undefined;
    readBytes(rt.bus_read32(types.addr.unit_list_ptr) +% @as(u32, types.unit_record_stride), &nat_u1_wait);
    const nat_done = rt.bus_read8(types.addr.action_menu_done_flag);

    seedCombatLaunch(0, 0, 5);
    _ = runInterp(0x0802CF04, .{ 0, 10, 0, 0 });
    var int_u1_wait: [types.unit_record_stride]u8 = undefined;
    readBytes(rt.bus_read32(types.addr.unit_list_ptr) +% @as(u32, types.unit_record_stride), &int_u1_wait);
    try std.testing.expectEqualSlices(u8, &int_u1_wait, &nat_u1_wait);
    try std.testing.expectEqual(rt.bus_read8(types.addr.action_menu_done_flag), nat_done);

    // 9b. target != 0 across anim-off (0 -> 0x0828B504), anim-on (1 -> 0x0828B48C), mode=3 + ctrl=1 (-> 0x0828B48C), and mode=3 + ctrl=0 (-> 0x0828B504)
    for ([_]struct { mode: u8, ctrl: u8, timer: u8, exp_proc: u32 }{
        .{ .mode = 0, .ctrl = 0, .timer = 15, .exp_proc = types.addr.map_battle_proc_def },
        .{ .mode = 1, .ctrl = 0, .timer = 22, .exp_proc = types.addr.anim_battle_proc_def },
        .{ .mode = 3, .ctrl = 1, .timer = 9, .exp_proc = types.addr.anim_battle_proc_def },
        .{ .mode = 3, .ctrl = 0, .timer = 13, .exp_proc = types.addr.map_battle_proc_def },
    }) |lc| {
        seedCombatLaunch(lc.mode, lc.ctrl, 9);
        battle.launchCombatResolutionNative(65, lc.timer);
        const nat_pkt_rng = rt.bus_read32(types.addr.action_cmd_packet_buf +% 8);
        const nat_left = rt.bus_read8(types.addr.combat_left_slot);
        const nat_right = rt.bus_read8(types.addr.combat_right_slot);
        const nat_act = rt.bus_read16(types.addr.combat_side_active_flag);
        const nat_weather = rt.bus_read16(types.addr.combat_scene_weather);
        const nat_turn_cnt = rt.bus_read16(types.addr.battle_turn_counter);
        const et_n = rt.bus_read32(types.addr.entity_table_ptr);
        const nat_m1 = rt.bus_read32(entityPtr(et_n, 1) +% @offsetOf(types.UnitEntity, "funds"));
        const nat_m2 = rt.bus_read32(entityPtr(et_n, 2) +% @offsetOf(types.UnitEntity, "funds"));
        try std.testing.expect(nat_m1 > 500 and nat_m2 > 200);
        try std.testing.expectEqual(lc.exp_proc, rt.bus_read32(types.addr.proc_table +% @offsetOf(types.ProcSlot, "script_start")));
        try std.testing.expectEqual(@as(u16, lc.timer), rt.bus_read16(types.addr.proc_table +% types.ProcSlot.timer_1e_off));
        var nat_sum: [32]u8 = undefined;
        var nat_ptrs: [8]u8 = undefined;
        var nat_procs: [4 * types.proc_slot_stride]u8 = undefined;
        readBytes(types.addr.combat_side_summary_buf, &nat_sum);
        readBytes(types.addr.combat_side_unit_ptrs, &nat_ptrs);
        readBytes(types.addr.proc_table, &nat_procs);

        seedCombatLaunch(lc.mode, lc.ctrl, 9);
        _ = runInterp(0x0802CF04, .{ 65, lc.timer, 0, 0 });
        const et_i = rt.bus_read32(types.addr.entity_table_ptr);
        try std.testing.expectEqual(rt.bus_read32(types.addr.action_cmd_packet_buf +% 8), nat_pkt_rng);
        try std.testing.expectEqual(rt.bus_read8(types.addr.combat_left_slot), nat_left);
        try std.testing.expectEqual(rt.bus_read8(types.addr.combat_right_slot), nat_right);
        try std.testing.expectEqual(rt.bus_read16(types.addr.combat_side_active_flag), nat_act);
        try std.testing.expectEqual(rt.bus_read16(types.addr.combat_scene_weather), nat_weather);
        try std.testing.expectEqual(rt.bus_read16(types.addr.battle_turn_counter), nat_turn_cnt);
        try std.testing.expectEqual(rt.bus_read32(entityPtr(et_i, 1) +% @offsetOf(types.UnitEntity, "funds")), nat_m1);
        try std.testing.expectEqual(rt.bus_read32(entityPtr(et_i, 2) +% @offsetOf(types.UnitEntity, "funds")), nat_m2);
        var int_sum: [32]u8 = undefined;
        var int_ptrs: [8]u8 = undefined;
        var int_procs: [4 * types.proc_slot_stride]u8 = undefined;
        readBytes(types.addr.combat_side_summary_buf, &int_sum);
        readBytes(types.addr.combat_side_unit_ptrs, &int_ptrs);
        readBytes(types.addr.proc_table, &int_procs);
        try std.testing.expectEqualSlices(u8, &int_sum, &nat_sum);
        try std.testing.expectEqualSlices(u8, &int_ptrs, &nat_ptrs);
        try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
    }
}

test "oracle 9I.3-b2: menu predicates, anim/sound toggles, unit action predicates & M2.2 widenings" {
    resetWram();

    const setUnit = struct {
        fn f(ul: u32, ws: u32, idx: u8, utype: u8, status: u8, x: u8, y: u8, hp: u8, ammo: u16, fuel: u8, cargo_a: u8, cargo_b: u8) void {
            const u = ul +% @as(u32, idx) *% @as(u32, types.unit_record_stride);
            rt.bus_write8(u +% 0, utype);
            rt.bus_write8(u +% 1, status);
            rt.bus_write8(u +% 2, x);
            rt.bus_write8(u +% 3, y);
            rt.bus_write16(u +% 4, @as(u16, hp) | (ammo << 7));
            rt.bus_write8(u +% 6, fuel);
            rt.bus_write8(u +% 7, cargo_a);
            rt.bus_write8(u +% 8, cargo_b);
            if (ws != 0 and utype != 0) {
                const row_off = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, y));
                const cell = @as(u32, row_off) +% x;
                rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell), idx);
                rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell), idx);
            }
        }
    }.f;

    // 1. battle.zig menu predicates (0x0802D768..0x0802D9AC)
    const ui_state = types.addr.battle_ui_state;
    for ([_]u8{ 0, 1, 3 }) |gm| {
        rt.bus_write8(ui_state +% types.BattleUiState.game_mode_off, gm);
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D768, .{ 0, 0, 0, 0 }))), battle.menuIsNotMode3Native());
    }

    // Real ROM map_ids: 116 (0x74, u16_1E=0), 130 (u16_1E=1), 1 (u16_1E=2), 0 (u16_1E=0xFFFF)
    for ([_]u8{ 116, 130, 1, 0 }) |mid| {
        rt.bus_write8(ui_state +% types.BattleUiState.map_id_off, mid);
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D77C, .{ 0, 0, 0, 0 }))), battle.menuIsPredeployedOrNoShopMapNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D7D0, .{ 0, 0, 0, 0 }))), battle.menuIsMapId0x74Native());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D7E4, .{ 0, 0, 0, 0 }))), battle.menuIsMapParam1EZeroNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D988, .{ 0, 0, 0, 0 }))), battle.menuIsMapParam1ENot1Native());
    }

    for ([_]u8{ 0, 1, 2 }) |sf| {
        rt.bus_write8(ui_state +% types.BattleUiState.skip_fuel_off, sf);
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D7A0, .{ 0, 0, 0, 0 }))), battle.menuIsSkipFuelEnabledNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D7B8, .{ 0, 0, 0, 0 }))), battle.menuIsSkipFuelGuardNative());
    }

    for ([_]u8{ 0x74, 1 }) |mid| {
        for ([_]u8{ 0, 1, 2 }) |sf| {
            rt.bus_write8(ui_state +% types.BattleUiState.map_id_off, mid);
            rt.bus_write8(ui_state +% types.BattleUiState.skip_fuel_off, sf);
            try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D808, .{ 0, 0, 0, 0 }))), battle.menuCanShowSaveOrSuspendNative());
        }
    }

    for ([_]u8{ 0, 1, 2 }) |sf| {
        for ([_]u8{ 116, 1 }) |mid| { // u16_1E == 0 vs u16_1E == 2
            for ([_]u8{ 0, 1, 2, 3 }) |mode| {
                rt.bus_write8(ui_state +% types.BattleUiState.skip_fuel_off, sf);
                rt.bus_write8(ui_state +% types.BattleUiState.map_id_off, mid);
                rt.bus_write8(ui_state +% types.BattleUiState.mode_flag_09_off, mode);
                try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D82C, .{ 0, 0, 0, 0 }))), battle.menuCanShowAnimOption0Native());
                try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D85C, .{ 0, 0, 0, 0 }))), battle.menuCanSelectAnimMode0Native());
                try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D88C, .{ 0, 0, 0, 0 }))), battle.menuCanSelectAnimMode1Native());
                try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D8BC, .{ 0, 0, 0, 0 }))), battle.menuCanSelectAnimMode2Native());
                try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D8EC, .{ 0, 0, 0, 0 }))), battle.menuCanSelectAnimMode3Native());
            }
        }
    }

    for ([_]u8{ 0, 1, 2 }) |snd| {
        rt.bus_write8(ui_state +% types.BattleUiState.sound_flag_off, snd);
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D91C, .{ 0, 0, 0, 0 }))), battle.menuIsSoundFlagOnNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D930, .{ 0, 0, 0, 0 }))), battle.menuIsSoundFlagOffNative());
    }

    // menuCanUseCoPowerNative (0x0802D9AC)
    {
        const e1 = seedEntity(1, 1, 0, 0);
        rt.bus_write16(types.addr.active_cursor_state, 1);
        for ([_]u32{ 0, 999_999 }) |funds| {
            rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "funds"), funds);
            for ([_]u8{ 0, 1 }) |en| {
                rt.bus_write8(ui_state +% types.BattleUiState.co_powers_enabled_off, en);
                try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D9AC, .{ 0, 0, 0, 0 }))), battle.menuCanUseCoPowerNative());
            }
        }
    }

    // 2. cycleBattleAnimModeAndPreviewNative (0x0802DF58) & toggleBattleSoundFlagAndRefreshNative (0x0802DFB8)
    const seedMenuEnv = struct {
        fn f(mode_09: u8, snd_flag: u8) void {
            resetWram();
            _ = seedMapDimensions(16, 12);
            _ = seedEntity(1, 1, 0, 0);
            rt.bus_write16(types.addr.active_cursor_state, 1);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.mode_flag_09_off, mode_09);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.sound_flag_off, snd_flag);
            // Seed empty menu descriptor at 0x0203_F100 (0xFF terminator) & proc_table[0] with script_start=0x08281D60
            rt.bus_write8(0x0203_F100, 0xFF);
            const p0 = types.addr.proc_table;
            rt.bus_write32(p0 +% @offsetOf(types.ProcSlot, "script_start"), 0x0828_1D60);
            rt.bus_write32(p0 +% 0x20, 0x0203_F100);
            rt.bus_write16(p0 +% 0x48, 1);
            rt.bus_write16(p0 +% 0x4A, 1);
        }
    }.f;

    for ([_]u8{ 0, 1, 2, 3 }) |start_mode| {
        seedMenuEnv(start_mode, 1);
        battle.cycleBattleAnimModeAndPreviewNative(4, 5, 6);
        const nat_mode = rt.bus_read8(ui_state +% types.BattleUiState.mode_flag_09_off);
        const nat_sum1a = rt.bus_read16(types.addr.result_summary_buf +% 0x1A);
        const expected_mode: u8 = if (start_mode == 3) 0 else start_mode + 1;
        try std.testing.expectEqual(expected_mode, nat_mode);
        try std.testing.expectEqual(@as(u16, expected_mode), nat_sum1a);
        var nat_procs: [4 * types.proc_slot_stride]u8 = undefined;
        var nat_anims: [4 * types.anim_slot_stride]u8 = undefined;
        readBytes(types.addr.proc_table, &nat_procs);
        readBytes(types.addr.anim_pool, &nat_anims);

        seedMenuEnv(start_mode, 1);
        _ = runInterp(0x0802DF58, .{ 4, 5, 6, 0 });
        try std.testing.expectEqual(rt.bus_read8(ui_state +% types.BattleUiState.mode_flag_09_off), nat_mode);
        try std.testing.expectEqual(rt.bus_read16(types.addr.result_summary_buf +% 0x1A), nat_sum1a);
        var int_procs: [4 * types.proc_slot_stride]u8 = undefined;
        var int_anims: [4 * types.anim_slot_stride]u8 = undefined;
        readBytes(types.addr.proc_table, &int_procs);
        readBytes(types.addr.anim_pool, &int_anims);
        try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        try std.testing.expectEqualSlices(u8, &int_anims, &nat_anims);
    }

    for ([_]u8{ 0, 1 }) |start_snd| {
        seedMenuEnv(0, start_snd);
        battle.toggleBattleSoundFlagAndRefreshNative();
        const nat_snd = rt.bus_read8(ui_state +% types.BattleUiState.sound_flag_off);
        try std.testing.expectEqual(@as(u8, 1 - start_snd), nat_snd);
        var nat_procs: [4 * types.proc_slot_stride]u8 = undefined;
        readBytes(types.addr.proc_table, &nat_procs);

        seedMenuEnv(0, start_snd);
        _ = runInterp(0x0802DFB8, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read8(ui_state +% types.BattleUiState.sound_flag_off), nat_snd);
        var int_procs: [4 * types.proc_slot_stride]u8 = undefined;
        readBytes(types.addr.proc_table, &int_procs);
        try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
    }

    // 3. unit.zig action-menu predicates (0x0802D9D4..0x0802DE88)
    // 3a. menuHasActiveArmyUnitsNative (0x0802D9D4): 2 (empty), 0 (slot 1), 0 (slot 50), 2 (slot 51 out of slice)
    {
        resetWram();
        const ul = rt.bus_read32(types.addr.unit_list_ptr);
        rt.bus_write16(types.addr.active_army_unit_base, 0);
        try std.testing.expectEqual(@as(u8, 2), unit.menuHasActiveArmyUnitsNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D9D4, .{ 0, 0, 0, 0 }))), unit.menuHasActiveArmyUnitsNative());

        setUnit(ul, 0, 51, 1, 0, 1, 1, 100, 0, 99, 0, 0);
        try std.testing.expectEqual(@as(u8, 2), unit.menuHasActiveArmyUnitsNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D9D4, .{ 0, 0, 0, 0 }))), unit.menuHasActiveArmyUnitsNative());

        setUnit(ul, 0, 50, 1, 0, 2, 2, 100, 0, 99, 0, 0);
        try std.testing.expectEqual(@as(u8, 0), unit.menuHasActiveArmyUnitsNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802D9D4, .{ 0, 0, 0, 0 }))), unit.menuHasActiveArmyUnitsNative());
    }

    // 3b. Join, Capture (Sami vs Non-Sami), Load, Unload 0/1, Supply, Submerge/Surface, Direct/Indirect/Fog Attack
    const seedUnitMenuBoard = struct {
        fn f() struct { ws: u32, ul: u32, e1: u32, e2: u32 } {
            resetWram();
            const ws = seedMapDimensions(16, 12);
            const ul = rt.bus_read32(types.addr.unit_list_ptr);
            const e1 = seedEntity(1, 1, 0, 0);
            const e2 = seedEntity(2, 2, 0, 0);
            rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "army_id"), 1);
            rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_id"), 1);
            rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "ally_mask"), 0x02);
            rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "army_id"), 2);
            rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "team_id"), 2);
            rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "ally_mask"), 0x04);
            rt.bus_write16(types.addr.active_cursor_state, 1);
            rt.bus_write16(types.addr.active_army_unit_base, 0);
            rt.bus_write8(types.addr.selected_unit_idx, 1);
            rt.bus_write8(ui_state +% types.BattleUiState.co_enabled_off, 1);
            rt.bus_write8(ui_state +% types.BattleUiState.fog_enabled_off, 0);

            // Seed Plain terrain and fog visibility across map
            for (0..12) |y| {
                const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)));
                for (0..16) |x| {
                    const cell = @as(u32, row) +% @as(u32, @intCast(x));
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.terrain_layer_off, cell), 0x01);
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell), 0x01);
                    rt.bus_write8(types.MapWorkspace.fogLayerAddr(ws, 0) +% cell, 1);
                    rt.bus_write8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell, 1);
                }
            }
            return .{ .ws = ws, .ul = ul, .e1 = e1, .e2 = e2 };
        }
    }.f;

    // Join (0x0802DA6C) + Load (0x0802DD5C) + Capture (0x0802DACC / DB18 / DB58)
    {
        const b = seedUnitMenuBoard();
        // Unit 1: Infantry (type 1) at (3,3); target (4,3) is enemy City (0x4A) owned by army 2 (fog_overlay = 0x41)
        setUnit(b.ul, b.ws, 1, 1, 0, 3, 3, 100, 0, 99, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, b.ul +% 1 *% @as(u32, types.unit_record_stride));
        rt.bus_write16(types.addr.unit_move_origin, 3);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 3);
        rt.bus_write16(types.addr.unit_move_target, 4);
        rt.bus_write16(types.addr.unit_move_target +% 2, 3);
        const row3 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(b.ws, 3));
        rt.bus_write8(types.MapWorkspace.tileAddrU8(b.ws, types.MapWorkspace.terrain_layer_off, @as(u32, row3) +% 4), 0x4A);
        rt.bus_write8(types.MapWorkspace.tileAddrU8(b.ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row3) +% 4), 0x41);

        // Enabled capture on empty enemy City; test Andy (co_id=1), Sami (co_id=4), and co_enabled=0
        for ([_]struct { co_en: u8, co_id: u8 }{
            .{ .co_en = 1, .co_id = 1 },
            .{ .co_en = 1, .co_id = 4 },
            .{ .co_en = 0, .co_id = 4 },
        }) |cc| {
            rt.bus_write8(ui_state +% types.BattleUiState.co_enabled_off, cc.co_en);
            rt.bus_write8(b.e1 +% types.UnitEntity.co_id_off, cc.co_id);
            try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DA6C, .{ 0, 0, 0, 0 }))), unit.menuCanJoinAtTargetTileNative());
            try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DD5C, .{ 0, 0, 0, 0 }))), unit.menuCanLoadAtTargetTileNative());
            try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DACC, .{ 0, 0, 0, 0 }))), unit.menuCanCaptureAtTargetTileNative());
            try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DB18, .{ 0, 0, 0, 0 }))), unit.menuCanCaptureSamiNative());
            try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DB58, .{ 0, 0, 0, 0 }))), unit.menuCanCaptureNonSamiNative());
        }

        // Joinable unit at (4,3) -> Join=0, Capture=1
        setUnit(b.ul, b.ws, 2, 1, 0, 4, 3, 50, 0, 99, 0, 0);
        try std.testing.expectEqual(@as(u8, 0), unit.menuCanJoinAtTargetTileNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DA6C, .{ 0, 0, 0, 0 }))), unit.menuCanJoinAtTargetTileNative());
        try std.testing.expectEqual(@as(u8, 1), unit.menuCanCaptureAtTargetTileNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DACC, .{ 0, 0, 0, 0 }))), unit.menuCanCaptureAtTargetTileNative());

        // Friendly APC (type 0x07) at (4,3) -> Load=0, Capture=1
        // Reset (4,3) fog_overlay to Plain (0x01) since APC unloads/loads on Plain
        rt.bus_write8(types.MapWorkspace.tileAddrU8(b.ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row3) +% 4), 0x01);
        setUnit(b.ul, b.ws, 2, 0x07, 0, 4, 3, 100, 0, 70, 0, 0);
        try std.testing.expectEqual(@as(u8, 0), unit.menuCanLoadAtTargetTileNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DD5C, .{ 0, 0, 0, 0 }))), unit.menuCanLoadAtTargetTileNative());
        try std.testing.expectEqual(@as(u8, 1), unit.menuCanCaptureAtTargetTileNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DACC, .{ 0, 0, 0, 0 }))), unit.menuCanCaptureAtTargetTileNative());
    }

    // Unload Slot 0 & Slot 1 (0x0802DD84 / 0x0802DDC0)
    {
        const b = seedUnitMenuBoard();
        // Unit 1: Lander (type 0x17) carrying unit 2 (Infantry) in slot 0 and unit 3 (Tank) in slot 1 at (5,5)
        setUnit(b.ul, b.ws, 1, 0x17, 0, 5, 5, 100, 0, 99, 2, 3);
        setUnit(b.ul, 0, 2, 1, types.UnitRecord.status_carried_mask, 5, 5, 100, 0, 99, 0, 0);
        setUnit(b.ul, 0, 3, 6, types.UnitRecord.status_carried_mask, 5, 5, 100, 9, 70, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, b.ul +% 1 *% @as(u32, types.unit_record_stride));
        rt.bus_write16(types.addr.unit_move_target, 5);
        rt.bus_write16(types.addr.unit_move_target +% 2, 5);
        // Set (5,5) to Shoal (fog_overlay terrain_id = 13) so Lander can unload onto adjacent Plain tiles
        const row5 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(b.ws, 5));
        rt.bus_write8(types.MapWorkspace.tileAddrU8(b.ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row5) +% 5), 13);
        // Clear unit_layer at (5,5) for move target check (moving unit vacates occupancy in UI preview)
        rt.bus_write8(types.MapWorkspace.tileAddrU8(b.ws, types.MapWorkspace.unit_layer_off, @as(u32, row5) +% 5), 0);

        try std.testing.expectEqual(@as(u8, 0), unit.menuCanUnloadCargoSlot0Native());
        try std.testing.expectEqual(@as(u8, 0), unit.menuCanUnloadCargoSlot1Native());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DD84, .{ 0, 0, 0, 0 }))), unit.menuCanUnloadCargoSlot0Native());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DDC0, .{ 0, 0, 0, 0 }))), unit.menuCanUnloadCargoSlot1Native());

        // Clear cargo slots -> both disabled (1)
        rt.bus_write8(b.ul +% 1 *% @as(u32, types.unit_record_stride) +% 7, 0);
        rt.bus_write8(b.ul +% 1 *% @as(u32, types.unit_record_stride) +% 8, 0);
        try std.testing.expectEqual(@as(u8, 1), unit.menuCanUnloadCargoSlot0Native());
        try std.testing.expectEqual(@as(u8, 1), unit.menuCanUnloadCargoSlot1Native());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DD84, .{ 0, 0, 0, 0 }))), unit.menuCanUnloadCargoSlot0Native());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DDC0, .{ 0, 0, 0, 0 }))), unit.menuCanUnloadCargoSlot1Native());
    }

    // Supply (0x0802DDFC) & Submerge/Surface (0x0802DE4C / 0x0802DE88)
    {
        const b = seedUnitMenuBoard();
        // Unit 1: APC (0x07) at (4,4) with ally Tank at (5,4) low fuel
        setUnit(b.ul, b.ws, 1, 0x07, 0, 4, 4, 100, 0, 70, 0, 0);
        setUnit(b.ul, b.ws, 2, 6, 0, 5, 4, 100, 9, 10, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, b.ul +% 1 *% @as(u32, types.unit_record_stride));
        rt.bus_write16(types.addr.unit_move_target, 4);
        rt.bus_write16(types.addr.unit_move_target +% 2, 4);
        const row4 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(b.ws, 4));
        rt.bus_write8(types.MapWorkspace.tileAddrU8(b.ws, types.MapWorkspace.unit_layer_off, @as(u32, row4) +% 4), 0);
        try std.testing.expectEqual(@as(u8, 0), unit.menuCanSupplyFromTargetTileNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DDFC, .{ 0, 0, 0, 0 }))), unit.menuCanSupplyFromTargetTileNative());

        // Non-Sub (APC) -> Dive=1, Surface=1
        try std.testing.expectEqual(@as(u8, 1), unit.menuCanSubmergeSubmarineNative());
        try std.testing.expectEqual(@as(u8, 1), unit.menuCanSurfaceSubmarineNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DE4C, .{ 0, 0, 0, 0 }))), unit.menuCanSubmergeSubmarineNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DE88, .{ 0, 0, 0, 0 }))), unit.menuCanSurfaceSubmarineNative());

        // Submarine (0x18) surfaced -> Dive=0, Surface=1; submerged (status=0x20) -> Dive=1, Surface=0
        setUnit(b.ul, 0, 1, 0x18, 0, 4, 4, 100, 6, 60, 0, 0);
        try std.testing.expectEqual(@as(u8, 0), unit.menuCanSubmergeSubmarineNative());
        try std.testing.expectEqual(@as(u8, 1), unit.menuCanSurfaceSubmarineNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DE4C, .{ 0, 0, 0, 0 }))), unit.menuCanSubmergeSubmarineNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DE88, .{ 0, 0, 0, 0 }))), unit.menuCanSurfaceSubmarineNative());

        setUnit(b.ul, 0, 1, 0x18, types.UnitRecord.status_submerged_mask, 4, 4, 100, 6, 60, 0, 0);
        try std.testing.expectEqual(@as(u8, 1), unit.menuCanSubmergeSubmarineNative());
        try std.testing.expectEqual(@as(u8, 0), unit.menuCanSurfaceSubmarineNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DE4C, .{ 0, 0, 0, 0 }))), unit.menuCanSubmergeSubmarineNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DE88, .{ 0, 0, 0, 0 }))), unit.menuCanSurfaceSubmarineNative());
    }

    // Direct Attack (0x0802DB98), Indirect Attack Disabled (0x0802DC3C -> 2), Fog Indirect Attack (0x0802DCC0)
    {
        const b = seedUnitMenuBoard();
        // Artillery (type 0x0A: min_range=2, max_range=3) at (3,3), unmoved
        setUnit(b.ul, 0, 1, 0x0A, 0, 3, 3, 100, 9, 50, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, b.ul +% 1 *% @as(u32, types.unit_record_stride));
        rt.bus_write16(types.addr.unit_move_origin, 3);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 3);
        rt.bus_write16(types.addr.unit_move_target, 3);
        rt.bus_write16(types.addr.unit_move_target +% 2, 3);
        rt.bus_write16(types.addr.action_selected_dir_pair, 0);

        // No enemies -> Direct=1, IndirectOrigin=2 (greyed), FogIndirect=1
        try std.testing.expectEqual(@as(u8, 1), unit.menuCanDirectAttackFromTargetTileNative());
        try std.testing.expectEqual(@as(u8, 2), unit.menuCanIndirectAttackFromOriginNative());
        try std.testing.expectEqual(@as(u8, 1), unit.menuCanIndirectAttackFogTargetNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DB98, .{ 0, 0, 0, 0 }))), unit.menuCanDirectAttackFromTargetTileNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DC3C, .{ 0, 0, 0, 0 }))), unit.menuCanIndirectAttackFromOriginNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DCC0, .{ 0, 0, 0, 0 }))), unit.menuCanIndirectAttackFogTargetNative());

        // Place visible enemy Tank at (5,3) (dist=2) -> Direct=0, IndirectOrigin=1, FogIndirect=1
        setUnit(b.ul, b.ws, 65, 6, 0, 5, 3, 100, 9, 70, 0, 0);
        try std.testing.expectEqual(@as(u8, 0), unit.menuCanDirectAttackFromTargetTileNative());
        try std.testing.expectEqual(@as(u8, 1), unit.menuCanIndirectAttackFromOriginNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DB98, .{ 0, 0, 0, 0 }))), unit.menuCanDirectAttackFromTargetTileNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DC3C, .{ 0, 0, 0, 0 }))), unit.menuCanIndirectAttackFromOriginNative());

        // Hide enemy in fog (fogLayer 0 = 0 at (5,3), fog_enabled = 1) -> FogIndirect=0
        rt.bus_write8(ui_state +% types.BattleUiState.fog_enabled_off, 1);
        const row3 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(b.ws, 3));
        rt.bus_write8(types.MapWorkspace.fogLayerAddr(b.ws, 0) +% @as(u32, row3) +% 5, 0);
        rt.bus_write8(types.MapWorkspace.fogLayerAddr(b.ws, 1) +% @as(u32, row3) +% 5, 0);
        rt.bus_write8(b.ul +% 65 *% @as(u32, types.unit_record_stride) +% 1, types.UnitRecord.status_hidden_mask);
        try std.testing.expectEqual(@as(u8, 0), unit.menuCanIndirectAttackFogTargetNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DCC0, .{ 0, 0, 0, 0 }))), unit.menuCanIndirectAttackFogTargetNative());

        // Moved Artillery -> IndirectOrigin=1, Direct=1, FogIndirect=1
        rt.bus_write16(types.addr.unit_move_target, 4);
        try std.testing.expectEqual(@as(u8, 1), unit.menuCanDirectAttackFromTargetTileNative());
        try std.testing.expectEqual(@as(u8, 1), unit.menuCanIndirectAttackFromOriginNative());
        try std.testing.expectEqual(@as(u8, 1), unit.menuCanIndirectAttackFogTargetNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DB98, .{ 0, 0, 0, 0 }))), unit.menuCanDirectAttackFromTargetTileNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DC3C, .{ 0, 0, 0, 0 }))), unit.menuCanIndirectAttackFromOriginNative());
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802DCC0, .{ 0, 0, 0, 0 }))), unit.menuCanIndirectAttackFogTargetNative());
    }

    // 4. M2.2 Defensive Widening Edge-Case Tests
    // 4a. computeWeaponBaseDamageNative (battle.zig:2494-2553) with atk_type == 0 / def_type == 0 (secondary, primary & submerged)
    {
        resetWram();
        const ws = seedMapDimensions(16, 12);
        const ul = rt.bus_read32(types.addr.unit_list_ptr);
        _ = seedEntity(1, 1, 0, 0);
        _ = seedEntity(2, 2, 0, 0);
        for ([_]struct { atk_t: u8, def_t: u8, def_status: u8, ammo: u16, dist: i16 }{
            .{ .atk_t = 0, .def_t = 1, .def_status = 0, .ammo = 0, .dist = 1 },
            .{ .atk_t = 1, .def_t = 0, .def_status = 0, .ammo = 0, .dist = 1 },
            .{ .atk_t = 0, .def_t = 0, .def_status = 0, .ammo = 0, .dist = 1 },
            .{ .atk_t = 6, .def_t = 0, .def_status = 0, .ammo = 9, .dist = 1 },
            .{ .atk_t = 0, .def_t = 1, .def_status = types.UnitRecord.status_submerged_mask, .ammo = 9, .dist = 0 },
        }) |wt| {
            setUnit(ul, ws, 1, wt.atk_t, 0, 2, 2, 100, wt.ammo, 50, 0, 0);
            setUnit(ul, ws, 65, wt.def_t, wt.def_status, 3, 2, 100, 0, 50, 0, 0);
            const atk_ctx = types.addr.battle_ctx_attacker;
            const def_ctx = types.addr.battle_ctx_defender;
            rt.bus_write32(atk_ctx, ul +% 1 *% @as(u32, types.unit_record_stride));
            rt.bus_write32(def_ctx, ul +% 65 *% @as(u32, types.unit_record_stride));
            rt.bus_write16(atk_ctx +% @offsetOf(types.BattleSideCtx, "ammo"), wt.ammo);
            rt.bus_write16(atk_ctx +% @offsetOf(types.BattleSideCtx, "weapon_used"), 0);
            rt.bus_write16(atk_ctx +% @offsetOf(types.BattleSideCtx, "counter_power"), 0);
            battle.computeWeaponBaseDamageNative(atk_ctx, def_ctx, wt.dist, 1);
            var nat_ctx: [0x1C]u8 = undefined;
            readBytes(atk_ctx, &nat_ctx);

            rt.bus_write16(atk_ctx +% @offsetOf(types.BattleSideCtx, "ammo"), wt.ammo);
            rt.bus_write16(atk_ctx +% @offsetOf(types.BattleSideCtx, "weapon_used"), 0);
            rt.bus_write16(atk_ctx +% @offsetOf(types.BattleSideCtx, "counter_power"), 0);
            _ = runInterp(0x08022BFC, .{ atk_ctx, def_ctx, @as(u32, @bitCast(@as(i32, wt.dist))), 1 });
            var int_ctx: [0x1C]u8 = undefined;
            readBytes(atk_ctx, &int_ctx);
            try std.testing.expectEqualSlices(u8, &int_ctx, &nat_ctx);
        }
    }

    // 4b. renderBattleInfoHudNative (ui.zig:17006) with army_id == 0 (unit_co_id == 0 -> -0x20 offset, NOT +0x1FE0)
    {
        resetWram();
        const ws = seedMapDimensions(16, 12);
        const ul = rt.bus_read32(types.addr.unit_list_ptr);
        const e1 = seedEntity(1, 1, 0, 0);
        const e2 = seedEntity(2, 2, 0, 0);
        rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "army_id"), 1);
        rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "army_id"), 0); // triggers unit_co_id == 0
        rt.bus_write16(types.addr.active_cursor_state, 1);
        setUnit(ul, ws, 65, 6, 0, 4, 2, 100, 9, 70, 0, 0);
        const row2 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 2));
        rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.terrain_layer_off, @as(u32, row2) +% 4), 0x01);
        rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row2) +% 4), 0x01);

        const seedHud0 = struct {
            fn f() void {
                rt.bus_write16(0x0300_6724, 0x4770); // bx lr stub for hw.func_0801B888
                rt.bus_write16(types.addr.cursor_tile_x, 4);
                rt.bus_write16(types.addr.cursor_tile_y, 2);
                rt.bus_write8(types.addr.hud_panel_state +% 8, 1);
                rt.bus_write8(types.addr.hud_panel_state +% 0x10, 4);
                rt.bus_write8(types.addr.hud_panel_state +% 0x11, 2);
                rt.bus_write32(types.addr.hud_panel_state +% 0xC, 3);
                rt.bus_write8(types.addr.palette_synced_flag, 0);
                rt.bus_write16(types.addr.dma_queue_count, 0);
                rt.bus_write16(types.addr.oam_queue_used, 0);
                @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x10274]))[0..256], 0);
                @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x1EF0]))[0..1024], 0);
            }
        }.f;

        seedHud0();
        ui.renderBattleInfoHudNative();
        var nat_pbuf: [1024]u8 = undefined;
        readBytes(types.addr.palette_shadow_buf, &nat_pbuf);

        seedHud0();
        _ = runInterp(0x0802AD80, .{ 0, 0, 0, 0 });
        var int_pbuf: [1024]u8 = undefined;
        readBytes(types.addr.palette_shadow_buf, &int_pbuf);
        try std.testing.expectEqualSlices(u8, &int_pbuf, &nat_pbuf);
        rt.bus_write16(0x0300_6724, 0);
    }
}

test "oracle 9I.3-b4: buy menu rows, tilemaps, path/stop checks, selection, substate dispatch & SIO" {
    const setUnit = struct {
        fn f(ul: u32, ws: u32, idx: u8, utype: u8, status: u8, x: u8, y: u8, hp: u8, ammo: u16, fuel: u8, cargo_a: u8, cargo_b: u8) void {
            const u = ul +% @as(u32, idx) *% @as(u32, types.unit_record_stride);
            rt.bus_write8(u +% 0, utype);
            rt.bus_write8(u +% 1, status);
            rt.bus_write8(u +% 2, x);
            rt.bus_write8(u +% 3, y);
            rt.bus_write16(u +% 4, @as(u16, hp) | (ammo << 7));
            rt.bus_write8(u +% 6, fuel);
            rt.bus_write8(u +% 7, cargo_a);
            rt.bus_write8(u +% 8, cargo_b);
            if (ws != 0 and utype != 0) {
                const row_off = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, y));
                const cell = @as(u32, row_off) +% x;
                rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell), idx);
                rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell), idx);
            }
        }
    }.f;

    // 1. isCameraAndCursorTileAlignedNative (0x0802EF2C)
    {
        for ([_]struct { cam_flags: u16, cx_px: u16, cy_px: u16 }{
            .{ .cam_flags = 0, .cx_px = 0, .cy_px = 0 },
            .{ .cam_flags = 0x10, .cx_px = 32, .cy_px = 48 },
            .{ .cam_flags = 1, .cx_px = 32, .cy_px = 48 },
            .{ .cam_flags = 0, .cx_px = 33, .cy_px = 48 },
            .{ .cam_flags = 0, .cx_px = 32, .cy_px = 49 },
        }) |tc| {
            resetWram();
            const ws = seedMapDimensions(16, 12);
            rt.bus_write16(ws +% types.CameraState.flags_10_off, tc.cam_flags);
            rt.bus_write16(types.addr.cursor_x_px, tc.cx_px);
            rt.bus_write16(types.addr.cursor_y_px, tc.cy_px);
            const nat_res = battle.isCameraAndCursorTileAlignedNative();
            const int_res = @as(u8, @truncate(runInterp(0x0802EF2C, .{ 0, 0, 0, 0 }))) != 0;
            try std.testing.expectEqual(int_res, nat_res);
        }
    }

    // 2. canActiveUnitStopAtTileNative (0x0802FA70)
    {
        const seedStopEnv = struct {
            fn f(sel_idx: u8, active_base: u16, reach_cost: u8, occ_idx: u8, occ_type: u8, occ_hp: u8, cargo_a: u8, cargo_b: u8) struct { ws: u32, ul: u32 } {
                resetWram();
                const ws = seedMapDimensions(16, 12);
                const ul = rt.bus_read32(types.addr.unit_list_ptr);
                _ = seedEntity(1, 1, 0, 0);
                _ = seedEntity(2, 2, 0, 0);
                rt.bus_write16(types.addr.active_cursor_state, 1);
                rt.bus_write16(types.addr.active_army_unit_base, active_base);
                rt.bus_write8(types.addr.selected_unit_idx, sel_idx);
                // Active unit at (2, 2): Infantry (1) with 50 HP
                setUnit(ul, ws, 1, 1, 0, 2, 2, 50, 0, 99, 0, 0);
                rt.bus_write32(types.addr.active_unit_ptr, ul +% 1 *% @as(u32, types.unit_record_stride));
                if (occ_idx != 0) {
                    setUnit(ul, ws, occ_idx, occ_type, 0, 4, 2, occ_hp, 0, 70, cargo_a, cargo_b);
                }
                pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
                const row2 = rt.bus_read32(types.addr.reachability_rows +% (2 << 2));
                rt.bus_write8(row2 +% 4, reach_cost);
                const row2_off = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 2));
                const cell42 = @as(u32, row2_off) +% 4;
                rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.terrain_layer_off, cell42), 1);
                rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell42), 1);
                return .{ .ws = ws, .ul = ul };
            }
        }.f;

        // Wrong army base
        _ = seedStopEnv(1, 0x40, 2, 0, 0, 0, 0, 0);
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802FA70, .{ 4, 2, 0, 0 }))) != 0, battle.canActiveUnitStopAtTileNative(4, 2));
        try std.testing.expect(!battle.canActiveUnitStopAtTileNative(4, 2));

        // Unreachable (> 0x78)
        _ = seedStopEnv(1, 0, 0x79, 0, 0, 0, 0, 0);
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802FA70, .{ 4, 2, 0, 0 }))) != 0, battle.canActiveUnitStopAtTileNative(4, 2));
        try std.testing.expect(!battle.canActiveUnitStopAtTileNative(4, 2));

        // Empty reachable tile
        _ = seedStopEnv(1, 0, 0x78, 0, 0, 0, 0, 0);
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802FA70, .{ 4, 2, 0, 0 }))) != 0, battle.canActiveUnitStopAtTileNative(4, 2));
        try std.testing.expect(battle.canActiveUnitStopAtTileNative(4, 2));

        // Enemy unit at tile
        _ = seedStopEnv(1, 0, 2, 65, 1, 100, 0, 0);
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802FA70, .{ 4, 2, 0, 0 }))) != 0, battle.canActiveUnitStopAtTileNative(4, 2));
        try std.testing.expect(!battle.canActiveUnitStopAtTileNative(4, 2));

        // Joinable friendly Infantry (50 + 50 <= 100)
        _ = seedStopEnv(1, 0, 2, 2, 1, 50, 0, 0);
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802FA70, .{ 4, 2, 0, 0 }))) != 0, battle.canActiveUnitStopAtTileNative(4, 2));
        try std.testing.expect(battle.canActiveUnitStopAtTileNative(4, 2));

        // Non-joinable friendly Infantry (100 HP target cannot join)
        _ = seedStopEnv(1, 0, 2, 2, 1, 100, 0, 0);
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802FA70, .{ 4, 2, 0, 0 }))) != 0, battle.canActiveUnitStopAtTileNative(4, 2));
        try std.testing.expect(!battle.canActiveUnitStopAtTileNative(4, 2));

        // Loadable friendly APC (empty cargo)
        _ = seedStopEnv(1, 0, 2, 2, 7, 100, 0, 0);
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802FA70, .{ 4, 2, 0, 0 }))) != 0, battle.canActiveUnitStopAtTileNative(4, 2));
        try std.testing.expect(battle.canActiveUnitStopAtTileNative(4, 2));

        // Full friendly APC (cargo_a != 0)
        _ = seedStopEnv(1, 0, 2, 2, 7, 100, 3, 0);
        try std.testing.expectEqual(@as(u8, @truncate(runInterp(0x0802FA70, .{ 4, 2, 0, 0 }))) != 0, battle.canActiveUnitStopAtTileNative(4, 2));
        try std.testing.expect(!battle.canActiveUnitStopAtTileNative(4, 2));
    }

    // 3. validateAndTruncatePathNative (0x0802FB14)
    {
        const seedPathEnv = struct {
            fn f(steps: []const u8, trap_enemy: bool) u32 {
                resetWram();
                const ws = seedMapDimensions(16, 12);
                const ul = rt.bus_read32(types.addr.unit_list_ptr);
                rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
                const e1 = seedEntity(1, 1, 0, 0);
                const e2 = seedEntity(2, 2, 0, 0);
                rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_id"), 0);
                rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "team_id"), 1);
                rt.bus_write16(types.addr.active_cursor_state, 1);
                // Friendly unit at (3, 2) - along step 0 (1=right from 2,2)
                setUnit(ul, ws, 2, 1, 0, 3, 2, 100, 0, 99, 0, 0);
                if (trap_enemy) {
                    // Enemy unit at (3, 3) - along step 1 (2=down from 3,2)
                    setUnit(ul, ws, 65, 6, 0, 3, 3, 100, 9, 70, 0, 0);
                }
                pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
                const row2 = rt.bus_read32(types.addr.reachability_rows +% (2 << 2));
                rt.bus_write8(row2 +% 3, 5);
                const pbuf = types.addr.path_step_buf;
                @memset(@as([*]u8, @ptrCast(&rt.iwram.?[pbuf - 0x0300_0000]))[0..16], 0xEE);
                writeBytes(pbuf, steps);
                rt.bus_write16(types.addr.unit_move_target, 0x99);
                rt.bus_write16(types.addr.unit_move_target +% 2, 0x99);
                rt.bus_write8(types.addr.move_fuel_cost, 0x99);
                return pbuf;
            }
        }.f;

        // Immediate terminator (4) -> false
        {
            const pbuf = seedPathEnv(&[_]u8{4}, true);
            const nat_ok = battle.validateAndTruncatePathNative(2, 2, pbuf, 7);
            const pbuf2 = seedPathEnv(&[_]u8{4}, true);
            const int_ok = @as(u8, @truncate(runInterp(0x0802FB14, .{ 2, 2, pbuf2, 7 }))) != 0;
            try std.testing.expectEqual(int_ok, nat_ok);
            try std.testing.expect(!nat_ok);
        }

        // Clear multi-step path passing friendly unit (1=right, 2=down, 0=left, 3=up, 4=end)
        {
            const steps = [_]u8{ 1, 2, 0, 3, 4 };
            const pbuf1 = seedPathEnv(&steps, false);
            const nat_ok = battle.validateAndTruncatePathNative(2, 2, pbuf1, 4);
            var nat_buf: [16]u8 = undefined;
            readBytes(pbuf1, &nat_buf);

            const pbuf2 = seedPathEnv(&steps, false);
            const int_ok = @as(u8, @truncate(runInterp(0x0802FB14, .{ 2, 2, pbuf2, 4 }))) != 0;
            var int_buf: [16]u8 = undefined;
            readBytes(pbuf2, &int_buf);

            try std.testing.expectEqual(int_ok, nat_ok);
            try std.testing.expect(!nat_ok);
            try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);
        }

        // Fog-hidden enemy trap at step 1 (3,3) -> truncates to [0xA, mode] and records prev (3,2) + fuel cost 5
        {
            const steps = [_]u8{ 1, 2, 1, 4 };
            const pbuf1 = seedPathEnv(&steps, true);
            const nat_ok = battle.validateAndTruncatePathNative(2, 2, pbuf1, 4);
            var nat_buf: [16]u8 = undefined;
            readBytes(pbuf1, &nat_buf);
            const nat_tx = rt.bus_read16(types.addr.unit_move_target);
            const nat_ty = rt.bus_read16(types.addr.unit_move_target +% 2);
            const nat_fuel = rt.bus_read8(types.addr.move_fuel_cost);

            const pbuf2 = seedPathEnv(&steps, true);
            const int_ok = @as(u8, @truncate(runInterp(0x0802FB14, .{ 2, 2, pbuf2, 4 }))) != 0;
            var int_buf: [16]u8 = undefined;
            readBytes(pbuf2, &int_buf);
            const int_tx = rt.bus_read16(types.addr.unit_move_target);
            const int_ty = rt.bus_read16(types.addr.unit_move_target +% 2);
            const int_fuel = rt.bus_read8(types.addr.move_fuel_cost);

            try std.testing.expectEqual(int_ok, nat_ok);
            try std.testing.expect(nat_ok);
            try std.testing.expectEqual(int_tx, nat_tx);
            try std.testing.expectEqual(int_ty, nat_ty);
            try std.testing.expectEqual(int_fuel, nat_fuel);
            try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);
        }
    }

    // 4. confirmUnitMovePathNative (0x0802F94C)
    {
        const seedConfirmEnv = struct {
            fn f(reach_dest: u8, hidden_enemy: bool) struct { ws: u32, ul: u32 } {
                resetWram();
                const ws = seedMapDimensions(16, 12);
                const ul = rt.bus_read32(types.addr.unit_list_ptr);
                rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
                const e1 = seedEntity(1, 1, 0, 0);
                const e2 = seedEntity(2, 2, 0, 0);
                rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_id"), 0);
                rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "team_id"), 1);
                rt.bus_write16(types.addr.active_cursor_state, 1);
                rt.bus_write16(types.addr.active_army_unit_base, 0);
                rt.bus_write8(types.addr.selected_unit_idx, 1);
                // Active Tank at (2, 2) with 60 fuel
                setUnit(ul, ws, 1, 6, 0, 2, 2, 100, 9, 60, 0, 0);
                rt.bus_write32(types.addr.active_unit_ptr, ul +% 1 *% @as(u32, types.unit_record_stride));
                const row2_off = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 2));
                // Moving unit picked up from (2, 2) has its origin cleared in unit_layer_off
                rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, @as(u32, row2_off) +% 2), 0);
                if (hidden_enemy) {
                    // Hidden enemy at (3, 2) on path to (4, 2)
                    setUnit(ul, ws, 65, 1, types.UnitRecord.status_hidden_mask, 3, 2, 100, 0, 99, 0, 0);
                    // Clear unit_layer at (3, 2) so BFS/occupancy trap behaves like fog-hidden unit (occupancy stays 65!)
                    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, @as(u32, row2_off) +% 3), 0);
                }
                pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
                map.fillReachabilityGridNative(0xFF);
                const r2 = rt.bus_read32(types.addr.reachability_rows +% (2 << 2));
                rt.bus_write8(r2 +% 2, 0);
                rt.bus_write8(r2 +% 3, 1);
                rt.bus_write8(r2 +% 4, reach_dest);
                // Seed path arrow trail at [0x082E26D4] = 0x030000A0 for reconstructShortestPath (0x0803AAB8): (2,2)->(3,2)->(4,2)
                const path_trail: u32 = 0x0300_00A0;
                rt.bus_write8(path_trail +% 0x20, 2);
                rt.bus_write8(path_trail +% 0x21, 3);
                rt.bus_write8(path_trail +% 0x22, 4);
                rt.bus_write8(path_trail +% 0x2B, 2);
                rt.bus_write8(path_trail +% 0x2C, 2);
                rt.bus_write8(path_trail +% 0x2D, 2);
                rt.bus_write8(path_trail +% 0x42, 2);
                rt.bus_write8(types.addr.action_menu_done_flag, 1);
                rt.bus_write16(types.addr.battle_substate, 1);
                return .{ .ws = ws, .ul = ul };
            }
        }.f;

        // Unreachable -> substate stays 1
        _ = seedConfirmEnv(0xFF, false);
        battle.confirmUnitMovePathNative(4, 2);
        const nat_s_un = rt.bus_read16(types.addr.battle_substate);
        _ = seedConfirmEnv(0xFF, false);
        _ = runInterp(0x0802F94C, .{ 4, 2, 0, 0 });
        const int_s_un = rt.bus_read16(types.addr.battle_substate);
        try std.testing.expectEqual(int_s_un, nat_s_un);
        try std.testing.expectEqual(@as(u16, 1), nat_s_un);

        // Same-tile (2, 2) -> substate = 3, fuel unchanged (60)
        const nsame = seedConfirmEnv(2, false);
        battle.confirmUnitMovePathNative(2, 2);
        const nat_same_sub = rt.bus_read16(types.addr.battle_substate);
        const nat_same_fuel = rt.bus_read8(nsame.ul +% 1 *% @as(u32, types.unit_record_stride) +% 6);
        const isame = seedConfirmEnv(2, false);
        _ = runInterp(0x0802F94C, .{ 2, 2, 0, 0 });
        const int_same_sub = rt.bus_read16(types.addr.battle_substate);
        const int_same_fuel = rt.bus_read8(isame.ul +% 1 *% @as(u32, types.unit_record_stride) +% 6);
        try std.testing.expectEqual(int_same_sub, nat_same_sub);
        try std.testing.expectEqual(int_same_fuel, nat_same_fuel);
        try std.testing.expectEqual(@as(u16, 3), nat_same_sub);

        // Multi-tile valid (4, 2) -> substate = 3, fuel consumed
        const nvalid = seedConfirmEnv(2, false);
        battle.confirmUnitMovePathNative(4, 2);
        const nat_val_sub = rt.bus_read16(types.addr.battle_substate);
        const nat_val_fuel = rt.bus_read8(nvalid.ul +% 1 *% @as(u32, types.unit_record_stride) +% 6);
        const ivalid = seedConfirmEnv(2, false);
        _ = runInterp(0x0802F94C, .{ 4, 2, 0, 0 });
        const int_val_sub = rt.bus_read16(types.addr.battle_substate);
        const int_val_fuel = rt.bus_read8(ivalid.ul +% 1 *% @as(u32, types.unit_record_stride) +% 6);
        try std.testing.expectEqual(int_val_sub, nat_val_sub);
        try std.testing.expectEqual(int_val_fuel, nat_val_fuel);

        // Blocked by hidden enemy at (3, 2) -> substate = 5, path truncated with 0xA
        _ = seedConfirmEnv(2, true);
        battle.confirmUnitMovePathNative(4, 2);
        const nat_blk_sub = rt.bus_read16(types.addr.battle_substate);
        var nat_pbuf: [16]u8 = undefined;
        readBytes(types.addr.path_step_buf, &nat_pbuf);
        _ = seedConfirmEnv(2, true);
        _ = runInterp(0x0802F94C, .{ 4, 2, 0, 0 });
        const int_blk_sub = rt.bus_read16(types.addr.battle_substate);
        var int_pbuf: [16]u8 = undefined;
        readBytes(types.addr.path_step_buf, &int_pbuf);
        try std.testing.expectEqual(int_blk_sub, nat_blk_sub);
        try std.testing.expectEqual(@as(u16, 5), nat_blk_sub);
        try std.testing.expectEqualSlices(u8, &int_pbuf, &nat_pbuf);
    }

    // 5. initBattleBgTilemapBufferNative (0x0802F384) & initBattleBg2ReachTilemapBufferNative (0x0802F4A4)
    {
        const seedTilemapEnv = struct {
            fn f(w: u16, h: u16) void {
                resetWram();
                const info_ptr: u32 = 0x0300_6100;
                rt.bus_write32(types.addr.tile_info_proc_ptr, info_ptr);
                rt.bus_write16(info_ptr, w);
                rt.bus_write16(info_ptr +% 2, h);
                var i: u32 = 0;
                while (i < 2048) : (i += 1) {
                    const v: u8 = @truncate((i *% 13) ^ 0xA5);
                    rt.bus_write8(types.addr.bg_tilemap_buffer +% i, v);
                    rt.bus_write8(types.addr.bg2_reach_tilemap_buf +% i, v);
                }
                rt.bus_write16(0x0300_31D4, 0);
                rt.bus_write16(0x0300_4474, 0);
            }
        }.f;

        for ([_]struct { w: u16, h: u16 }{
            .{ .w = 0, .h = 0 },
            .{ .w = 16, .h = 12 },
            .{ .w = 32, .h = 20 },
            .{ .w = 40, .h = 16 },
        }) |tc| {
            // 0x0802F384 -> bg_tilemap_buffer
            seedTilemapEnv(tc.w, tc.h);
            battle.initBattleBgTilemapBufferNative();
            var nat_bg: [2048]u8 = undefined;
            readBytes(types.addr.bg_tilemap_buffer, &nat_bg);

            seedTilemapEnv(tc.w, tc.h);
            _ = runInterp(0x0802F384, .{ 0, 0, 0, 0 });
            var int_bg: [2048]u8 = undefined;
            readBytes(types.addr.bg_tilemap_buffer, &int_bg);
            try std.testing.expectEqualSlices(u8, &int_bg, &nat_bg);

            // 0x0802F4A4 -> bg2_reach_tilemap_buf
            seedTilemapEnv(tc.w, tc.h);
            battle.initBattleBg2ReachTilemapBufferNative();
            var nat_bg2: [2048]u8 = undefined;
            readBytes(types.addr.bg2_reach_tilemap_buf, &nat_bg2);
            const nat_d = rt.bus_read16(0x0300_31D4);

            seedTilemapEnv(tc.w, tc.h);
            _ = runInterp(0x0802F4A4, .{ 0, 0, 0, 0 });
            var int_bg2: [2048]u8 = undefined;
            readBytes(types.addr.bg2_reach_tilemap_buf, &int_bg2);
            const int_d = rt.bus_read16(0x0300_31D4);
            try std.testing.expectEqual(int_d, nat_d);
            try std.testing.expectEqualSlices(u8, &int_bg2, &nat_bg2);
        }
    }

    // 6. drawBuyMenuVisibleRowsNative (0x0802EA80) & refreshBuyMenuScrollAndDescNative (0x0802ECDC)
    {
        const seedBuyRowsEnv = struct {
            fn f(cursor: i16, scroll: i16, total: i16) u32 {
                resetWram();
                _ = seedMapDimensions(16, 12);
                const e1 = seedEntity(1, 1, 0, 0);
                rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "gold"), 8000);
                rt.bus_write16(types.addr.active_cursor_state, 1);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
                rt.bus_write16(types.addr.active_army_unit_base, 0x0000);
                battle.populateProductionBuyListNative(0x07); // populates ground units (> 7)
                var i: u32 = 0;
                while (i < 2048) : (i += 1) {
                    rt.bus_write8(types.addr.bg2_reach_tilemap_buf +% i, 0x77);
                }
                rt.bus_write32(types.addr.ui_dialog_state_ptr, 0x0300_6200);
                const p0 = types.addr.proc_table;
                rt.bus_write16(p0 +% 0x1E, @bitCast(scroll));
                rt.bus_write16(p0 +% 0x20, @bitCast(cursor));
                rt.bus_write16(p0 +% 0x22, @bitCast(total));
                return p0;
            }
        }.f;

        for ([_]i16{ 0, 1, 3 }) |scroll_top| {
            _ = seedBuyRowsEnv(0, scroll_top, 10);
            battle.drawBuyMenuVisibleRowsNative(scroll_top);
            var nat_bg2: [2048]u8 = undefined;
            var nat_anim: [0x200]u8 = undefined;
            readBytes(types.addr.bg2_reach_tilemap_buf, &nat_bg2);
            readBytes(types.addr.anim_pool, &nat_anim);

            _ = seedBuyRowsEnv(0, scroll_top, 10);
            _ = runInterp(0x0802EA80, .{ @bitCast(@as(i32, scroll_top)), 0, 0, 0 });
            var int_bg2: [2048]u8 = undefined;
            var int_anim: [0x200]u8 = undefined;
            readBytes(types.addr.bg2_reach_tilemap_buf, &int_bg2);
            readBytes(types.addr.anim_pool, &int_anim);

            try std.testing.expectEqualSlices(u8, &int_bg2, &nat_bg2);
            try std.testing.expectEqualSlices(u8, &int_anim, &nat_anim);
        }

        // refreshBuyMenuScrollAndDescNative: scroll up (cursor == scroll > 0) and scroll down (cursor == scroll + 6)
        for ([_]struct { cursor: i16, scroll: i16, total: i16 }{
            .{ .cursor = 2, .scroll = 2, .total = 11 }, // scrolls up to 1
            .{ .cursor = 6, .scroll = 0, .total = 11 }, // scrolls down to 1
            .{ .cursor = 10, .scroll = 4, .total = 11 }, // at bottom (4 <= 11-7=4) -> scrolls down to 5
        }) |tc| {
            const p_nat = seedBuyRowsEnv(tc.cursor, tc.scroll, tc.total);
            battle.refreshBuyMenuScrollAndDescNative(p_nat);
            const nat_s = rt.bus_read16(p_nat +% 0x1E);
            var nat_bg2: [2048]u8 = undefined;
            readBytes(types.addr.bg2_reach_tilemap_buf, &nat_bg2);

            const p_int = seedBuyRowsEnv(tc.cursor, tc.scroll, tc.total);
            _ = runInterp(0x0802ECDC, .{ p_int, 0, 0, 0 });
            const int_s = rt.bus_read16(p_int +% 0x1E);
            var int_bg2: [2048]u8 = undefined;
            readBytes(types.addr.bg2_reach_tilemap_buf, &int_bg2);

            try std.testing.expectEqual(int_s, nat_s);
            try std.testing.expectEqualSlices(u8, &int_bg2, &nat_bg2);
        }
    }

    // 7. startEnemyAttackRangePreviewNative (0x0802F648)
    {
        const seedRangePreviewEnv = struct {
            fn f(utype: u8) u32 {
                resetWram();
                const ws = seedMapDimensions(16, 12);
                const ul = rt.bus_read32(types.addr.unit_list_ptr);
                rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
                _ = seedEntity(1, 1, 0, 0);
                _ = seedEntity(2, 2, 0, 0);
                rt.bus_write16(types.addr.active_cursor_state, 1);
                rt.bus_write16(types.addr.battle_substate, 0);
                // Fill terrain with plain (1)
                var yy: u16 = 0;
                while (yy < 12) : (yy += 1) {
                    const row_off = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, yy));
                    var xx: u16 = 0;
                    while (xx < 16) : (xx += 1) {
                        const cell = @as(u32, row_off) +% xx;
                        rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.terrain_layer_off, cell), 1);
                        rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell), 1);
                    }
                }
                if (utype != 0xFF) {
                    setUnit(ul, ws, 65, utype, 0, 5, 5, 100, if (utype == 7) 0 else 9, 60, 0, 0);
                }
                return ws;
            }
        }.f;

        // Empty tile (0xFF sentinel -> no unit), APC (7, unarmed -> false), Tank (6, direct -> true), Artillery (10, indirect -> true)
        for ([_]u8{ 0xFF, 7, 6, 10 }) |ut| {
            const nws = seedRangePreviewEnv(ut);
            const nat_ok = battle.startEnemyAttackRangePreviewNative(5, 5);
            const nat_sub = rt.bus_read16(types.addr.battle_substate);
            var nat_reach: [16 * 12]u8 = undefined;
            readBytes(nws +% types.MapWorkspace.ai_reach_layer_off, &nat_reach);

            const iws = seedRangePreviewEnv(ut);
            const int_ok = @as(u8, @truncate(runInterp(0x0802F648, .{ 5, 5, 0, 0 }))) != 0;
            const int_sub = rt.bus_read16(types.addr.battle_substate);
            var int_reach: [16 * 12]u8 = undefined;
            readBytes(iws +% types.MapWorkspace.ai_reach_layer_off, &int_reach);

            try std.testing.expectEqual(int_ok, nat_ok);
            try std.testing.expectEqual(int_sub, nat_sub);
            try std.testing.expectEqualSlices(u8, &int_reach, &nat_reach);
        }
    }

    // 8. selectTileOrUnitOnMapNative (0x0802F7E4)
    {
        const seedSelectEnv = struct {
            fn f(terrain_id: u8, utype: u8, unit_status: u8) u32 {
                resetWram();
                const ws = seedMapDimensions(16, 12);
                const ul = rt.bus_read32(types.addr.unit_list_ptr);
                rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
                const e1 = seedEntity(1, 1, 0, 0);
                rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "gold"), 10000);
                rt.bus_write16(types.addr.active_cursor_state, 1);
                rt.bus_write16(types.addr.battle_substate, 0);
                rt.bus_write8(types.addr.menu_guard, 0xFF);
                var yy: u16 = 0;
                while (yy < 12) : (yy += 1) {
                    const row_off = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, yy));
                    var xx: u16 = 0;
                    while (xx < 16) : (xx += 1) {
                        const cell = @as(u32, row_off) +% xx;
                        rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.terrain_layer_off, cell), 1);
                        rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell), 1);
                    }
                }
                const row4 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 4));
                rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.terrain_layer_off, @as(u32, row4) +% 4), terrain_id);
                rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row4) +% 4), terrain_id);
                if (utype != 0xFF) {
                    setUnit(ul, ws, 1, utype, unit_status, 4, 4, 100, 9, 60, 0, 0);
                }
                return ws;
            }
        }.f;

        for ([_]struct { tid: u8, ut: u8, st: u8 }{
            .{ .tid = 0x48, .ut = 0xFF, .st = 0 }, // owned factory (army 1 bit 0x40 | 0x08 = 0x48) -> buy menu
            .{ .tid = 1, .ut = 0xFF, .st = 0 }, // empty plain -> map action menu
            .{ .tid = 1, .ut = 1, .st = 1 }, // acted infantry -> unit/map action menu
            .{ .tid = 1, .ut = 1, .st = 0 }, // unacted infantry -> substate = 1 + reach grid
        }) |tc| {
            const nws = seedSelectEnv(tc.tid, tc.ut, tc.st);
            battle.selectTileOrUnitOnMapNative(4, 4);
            const nat_sub = rt.bus_read16(types.addr.battle_substate);
            const nat_cnt = rt.bus_read16(types.addr.buy_menu_unit_count);
            var nat_reach: [16 * 12]u8 = undefined;
            readBytes(nws +% types.MapWorkspace.ai_reach_layer_off, &nat_reach);

            const iws = seedSelectEnv(tc.tid, tc.ut, tc.st);
            _ = runInterp(0x0802F7E4, .{ 4, 4, 0, 0 });
            const int_sub = rt.bus_read16(types.addr.battle_substate);
            const int_cnt = rt.bus_read16(types.addr.buy_menu_unit_count);
            var int_reach: [16 * 12]u8 = undefined;
            readBytes(iws +% types.MapWorkspace.ai_reach_layer_off, &int_reach);

            try std.testing.expectEqual(int_sub, nat_sub);
            try std.testing.expectEqual(int_cnt, nat_cnt);
            try std.testing.expectEqualSlices(u8, &int_reach, &nat_reach);
        }
    }

    // 9. dispatchBattleSubstateNative (0x0802EF60) switch arms (0, 1, 2, 4, 6, 8, 9)
    {
        const seedDispatchEnv = struct {
            fn f(sub: u16, held_keys: u16, new_keys: u16, done_flag: u8) void {
                resetWram();
                const ws = seedMapDimensions(16, 12);
                const ul = rt.bus_read32(types.addr.unit_list_ptr);
                rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
                _ = seedEntity(1, 1, 0, 0);
                rt.bus_write16(types.addr.active_cursor_state, 1);
                rt.bus_write16(types.addr.battle_substate, sub);
                rt.bus_write8(types.addr.menu_guard, 0xFF);
                rt.bus_write8(types.addr.action_menu_done_flag, done_flag);
                rt.bus_write8(types.addr.selected_unit_idx, 1);
                setUnit(ul, ws, 1, 1, 0, 3, 3, 100, 0, 99, 0, 0);
                rt.bus_write32(types.addr.active_unit_ptr, ul +% 1 *% @as(u32, types.unit_record_stride));
                const input_buf: u32 = 0x0203_F100;
                rt.bus_write32(types.addr.ai_input_state_ptr_31b4, input_buf);
                rt.bus_write16(input_buf, held_keys);
                rt.bus_write16(input_buf +% 4, new_keys);
                rt.bus_write16(types.addr.cursor_tile_x, 3);
                rt.bus_write16(types.addr.cursor_tile_y, 3);
                rt.bus_write16(types.addr.cursor_x_px, 48);
                rt.bus_write16(types.addr.cursor_y_px, 48);
                pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
                map.fillReachabilityGridNative(0xFF);
                rt.bus_write8(rt.bus_read32(types.addr.reachability_rows +% (3 << 2)) +% 3, 0);
                const path_trail: u32 = 0x0300_00A0;
                rt.bus_write8(path_trail +% 0x1E, 3);
                rt.bus_write8(path_trail +% 0x1F, 3);
                rt.bus_write8(path_trail +% 0x20, 3);
                rt.bus_write8(path_trail +% 0x2B, 3);
                rt.bus_write8(path_trail +% 0x42, 0);
            }
        }.f;

        for ([_]struct { sub: u16, held: u16, new_k: u16, done: u8 }{
            .{ .sub = 0, .held = 0, .new_k = 0, .done = 0 },
            .{ .sub = 1, .held = 0, .new_k = 2, .done = 0 }, // B cancels move -> substate = 0
            .{ .sub = 2, .held = 0, .new_k = 2, .done = 0 }, // B cancels unload -> substate = 0
            .{ .sub = 4, .held = 0, .new_k = 0, .done = 1 }, // done_flag=1 -> substate = 0
            .{ .sub = 6, .held = 0, .new_k = 0, .done = 0 }, // B released -> substate = 0
            .{ .sub = 8, .held = 0, .new_k = 0, .done = 0 }, // B released -> substate = 0
            .{ .sub = 9, .held = 0, .new_k = 0, .done = 0 }, // out-of-range -> stays 9
        }) |tc| {
            seedDispatchEnv(tc.sub, tc.held, tc.new_k, tc.done);
            battle.dispatchBattleSubstateNative();
            const nat_sub = rt.bus_read16(types.addr.battle_substate);
            const nat_cx = rt.bus_read16(types.addr.cursor_tile_x);

            seedDispatchEnv(tc.sub, tc.held, tc.new_k, tc.done);
            _ = runInterp(0x0802EF60, .{ 0, 0, 0, 0 });
            const int_sub = rt.bus_read16(types.addr.battle_substate);
            const int_cx = rt.bus_read16(types.addr.cursor_tile_x);

            try std.testing.expectEqual(int_sub, nat_sub);
            try std.testing.expectEqual(int_cx, nat_cx);
        }
    }

    // 10. disableLinkSioTransferNative (0x0802FEA8)
    {
        const seedSioEnv = struct {
            fn f(flags: u32) void {
                resetWram();
                rt.bus_write32(types.addr.link_sio_state_90, 0xCAFE_BABE);
                rt.bus_write32(types.addr.link_sio_flags, flags);
                rt.bus_write32(types.addr.link_sio_state_88, 0x1234_5678);
                rt.bus_write32(types.addr.link_sio_phase, 2);
            }
        }.f;

        for ([_]u32{ 0x0000_0004, 0xC000_0007, 0xFFFF_FFFF }) |flags| {
            seedSioEnv(flags);
            battle.disableLinkSioTransferNative();
            const nat_90 = rt.bus_read32(types.addr.link_sio_state_90);
            const nat_84 = rt.bus_read32(types.addr.link_sio_flags);
            const nat_88 = rt.bus_read32(types.addr.link_sio_state_88);
            const nat_94 = rt.bus_read32(types.addr.link_sio_phase);

            seedSioEnv(flags);
            _ = runInterp(0x0802FEA8, .{ 0, 0, 0, 0 });
            const int_90 = rt.bus_read32(types.addr.link_sio_state_90);
            const int_84 = rt.bus_read32(types.addr.link_sio_flags);
            const int_88 = rt.bus_read32(types.addr.link_sio_state_88);
            const int_94 = rt.bus_read32(types.addr.link_sio_phase);

            try std.testing.expectEqual(int_90, nat_90);
            try std.testing.expectEqual(int_84, nat_84);
            try std.testing.expectEqual(int_88, nat_88);
            try std.testing.expectEqual(int_94, nat_94);
            try std.testing.expectEqual(@as(u32, 0), nat_90);
            try std.testing.expectEqual(flags & ~@as(u32, 3), nat_84);
            try std.testing.expectEqual(@as(u32, 0), nat_88);
            try std.testing.expectEqual(@as(u32, 0), nat_94);
        }
    }
}

test "oracle 9I.3-b3: buy menu, tilemap, icons, popup row, refund & action menus" {
    const setUnit = struct {
        fn f(ul: u32, ws: u32, idx: u8, utype: u8, status: u8, x: u8, y: u8, hp: u8, ammo: u16, fuel: u8, cargo_a: u8, cargo_b: u8) void {
            const u = ul +% @as(u32, idx) *% @as(u32, types.unit_record_stride);
            rt.bus_write8(u +% 0, utype);
            rt.bus_write8(u +% 1, status);
            rt.bus_write8(u +% 2, x);
            rt.bus_write8(u +% 3, y);
            rt.bus_write16(u +% 4, @as(u16, hp) | (ammo << 7));
            rt.bus_write8(u +% 6, fuel);
            rt.bus_write8(u +% 7, cargo_a);
            rt.bus_write8(u +% 8, cargo_b);
            if (ws != 0 and utype != 0) {
                const row_off = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, y));
                const cell = @as(u32, row_off) +% x;
                rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell), idx);
                rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell), idx);
            }
        }
    }.f;

    // 1. populateProductionBuyListNative (0x0802E818)
    {
        const domain_masks = [_]u8{ 0x07, 0x10, 0x20, 0x08, 0x00 };
        const funds_list = [_]u32{ 0, 1200, 7000, 25000, 999_999 };
        const co_configs = [_]struct { en: u8, co_id: u8, active: u8 }{
            .{ .en = 0, .co_id = 5, .active = 0 },
            .{ .en = 1, .co_id = 1, .active = 0 },
            .{ .en = 1, .co_id = 5, .active = 0 }, // Kanbei (+20% cost)
            .{ .en = 1, .co_id = 5, .active = 1 },
        };
        const seedBuyEnv = struct {
            fn f(co_en: u8, co_id: u8, active_flag: u8, funds: u32) void {
                resetWram();
                _ = seedMapDimensions(16, 12);
                const e1 = seedEntity(1, co_id, active_flag, 0);
                rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "gold"), funds);
                rt.bus_write16(types.addr.active_cursor_state, 1);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_en);
                var i: u32 = 0;
                while (i < 128) : (i += 1) {
                    rt.bus_write8(types.addr.buy_menu_unit_list +% i, 0xAA);
                }
            }
        }.f;

        for (domain_masks) |mask| {
            for (co_configs) |cfg| {
                for (funds_list) |gold| {
                    seedBuyEnv(cfg.en, cfg.co_id, cfg.active, gold);
                    battle.populateProductionBuyListNative(mask);
                    const nat_cnt = rt.bus_read16(types.addr.buy_menu_unit_count);
                    var nat_buf: [128]u8 = undefined;
                    readBytes(types.addr.buy_menu_unit_list, &nat_buf);

                    seedBuyEnv(cfg.en, cfg.co_id, cfg.active, gold);
                    _ = runInterp(0x0802E818, .{ mask, 0, 0, 0 });
                    const int_cnt = rt.bus_read16(types.addr.buy_menu_unit_count);
                    var int_buf: [128]u8 = undefined;
                    readBytes(types.addr.buy_menu_unit_list, &int_buf);

                    try std.testing.expectEqual(int_cnt, nat_cnt);
                    try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);
                }
            }
        }
    }

    // 2. openProductionBuyMenuNative (0x0802E778) switch arms (8, 9, 10, 11, 14, 18, 1)
    {
        const seedOpenBuyEnv = struct {
            fn f(tx: i16, ty: i16, terrain_id: u8) void {
                resetWram();
                const ws = seedMapDimensions(16, 12);
                const e1 = seedEntity(1, 1, 0, 0);
                rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "gold"), 10000);
                rt.bus_write16(types.addr.active_cursor_state, 1);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
                const row_off = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, @intCast(ty)));
                const cell = @as(u32, row_off) +% @as(u32, @intCast(tx));
                rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell), terrain_id);
                var i: u32 = 0;
                while (i < 128) : (i += 1) {
                    rt.bus_write8(types.addr.buy_menu_unit_list +% i, 0x55);
                }
            }
        }.f;

        for ([_]u8{ 8, 9, 10, 11, 14, 18, 1 }) |tid| {
            seedOpenBuyEnv(4, 3, tid);
            battle.openProductionBuyMenuNative(4, 3);
            const nat_cnt = rt.bus_read16(types.addr.buy_menu_unit_count);
            const nat_lock = rt.bus_read16(types.addr.battle_lock_a);
            var nat_list: [128]u8 = undefined;
            var nat_procs: [4 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.buy_menu_unit_list, &nat_list);
            readBytes(types.addr.proc_table, &nat_procs);

            seedOpenBuyEnv(4, 3, tid);
            _ = runInterp(0x0802E778, .{ 4, 3, 0, 0 });
            const int_cnt = rt.bus_read16(types.addr.buy_menu_unit_count);
            const int_lock = rt.bus_read16(types.addr.battle_lock_a);
            var int_list: [128]u8 = undefined;
            var int_procs: [4 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.buy_menu_unit_list, &int_list);
            readBytes(types.addr.proc_table, &int_procs);

            try std.testing.expectEqual(int_cnt, nat_cnt);
            try std.testing.expectEqual(int_lock, nat_lock);
            try std.testing.expectEqualSlices(u8, &int_list, &nat_list);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }
    }

    // 3. clearBuyMenuBgTilemapNative (0x0802E984)
    {
        const seedBg2 = struct {
            fn f() void {
                resetWram();
                var i: u32 = 0;
                while (i < 2048) : (i += 1) {
                    rt.bus_write8(types.addr.bg2_reach_tilemap_buf +% i, @truncate((i *% 7) ^ 0x5A));
                }
                rt.bus_write16(0x0300_31D4, 0);
            }
        }.f;

        seedBg2();
        battle.clearBuyMenuBgTilemapNative();
        var nat_bg2: [2048]u8 = undefined;
        readBytes(types.addr.bg2_reach_tilemap_buf, &nat_bg2);
        const nat_dirty = rt.bus_read16(0x0300_31D4);

        seedBg2();
        _ = runInterp(0x0802E984, .{ 0, 0, 0, 0 });
        var int_bg2: [2048]u8 = undefined;
        readBytes(types.addr.bg2_reach_tilemap_buf, &int_bg2);
        const int_dirty = rt.bus_read16(0x0300_31D4);

        try std.testing.expectEqual(int_dirty, nat_dirty);
        try std.testing.expectEqualSlices(u8, &int_bg2, &nat_bg2);
    }

    // 4. getBattlePopupWindowRowNative (0x0802E4E8)
    {
        for ([_]u16{ 0, 0x0F, 0x10, 0x14 }) |row_val| {
            resetWram();
            const p2 = types.addr.proc_table +% 2 *% types.proc_slot_stride;
            rt.bus_write32(p2 +% @offsetOf(types.ProcSlot, "script_start"), types.addr.battle_popup_window_proc_def);
            rt.bus_write16(p2 +% 0x48, row_val);
            const nat_row = battle.getBattlePopupWindowRowNative();
            const int_row: u16 = @truncate(runInterp(0x0802E4E8, .{ 0, 0, 0, 0 }));
            try std.testing.expectEqual(int_row, nat_row);
            try std.testing.expectEqual(@as(u16, if (row_val > 0xF) 0x10 else 1), nat_row);
        }
        // Not found in proc_table case
        resetWram();
        const nat_nf = battle.getBattlePopupWindowRowNative();
        const int_nf: u16 = @truncate(runInterp(0x0802E4E8, .{ 0, 0, 0, 0 }));
        try std.testing.expectEqual(int_nf, nat_nf);
    }

    // 5. cycleBattleUiMode2CNative (0x0802E0E0): 0 -> 1 -> 2 -> 0 (plus 3 -> 0)
    {
        for ([_]u8{ 0, 1, 2, 3 }) |start_mode| {
            resetWram();
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, start_mode);
            battle.cycleBattleUiMode2CNative();
            const nat_mode = rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.weather_off);
            var nat_pal: [0x400]u8 = undefined;
            var nat_vram: [0xE00]u8 = undefined;
            readBytes(types.addr.palette_shadow_buf, &nat_pal);
            readBytes(0x0601_06C0, &nat_vram);

            resetWram();
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, start_mode);
            _ = runInterp(0x0802E0E0, .{ 0, 0, 0, 0 });
            const int_mode = rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.weather_off);
            var int_pal: [0x400]u8 = undefined;
            var int_vram: [0xE00]u8 = undefined;
            readBytes(types.addr.palette_shadow_buf, &int_pal);
            readBytes(0x0601_06C0, &int_vram);

            try std.testing.expectEqual(int_mode, nat_mode);
            try std.testing.expectEqualSlices(u8, &int_pal, &nat_pal);
            try std.testing.expectEqualSlices(u8, &int_vram, &nat_vram);
        }
    }

    // 6. commitMenuDeleteRefundActionNative (0x0802E384): hp=100, hp=51, hp=0
    {
        const seedDeleteEnv = struct {
            fn f(utype: u8, hp: u8) struct { ws: u32, ul: u32, e1: u32 } {
                resetWram();
                const ws = seedMapDimensions(16, 12);
                const ul = rt.bus_read32(types.addr.unit_list_ptr);
                rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
                const e1 = seedEntity(1, 1, 0, 0);
                rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "gold"), 500);
                rt.bus_write16(types.addr.active_cursor_state, 1);
                rt.bus_write8(types.addr.selected_unit_idx, 1);
                rt.bus_write8(types.addr.unit_active_count, 1);
                setUnit(ul, ws, 1, utype, 0, 4, 4, hp, 0, 50, 0, 0);
                rt.bus_write32(types.addr.active_unit_ptr, ul +% 1 *% @as(u32, types.unit_record_stride));
                return .{ .ws = ws, .ul = ul, .e1 = e1 };
            }
        }.f;

        for ([_]struct { utype: u8, hp: u8 }{
            .{ .utype = 1, .hp = 100 },
            .{ .utype = 2, .hp = 51 },
            .{ .utype = 6, .hp = 0 },
        }) |tc| {
            const nenv = seedDeleteEnv(tc.utype, tc.hp);
            battle.commitMenuDeleteRefundActionNative();
            const nat_gold = rt.bus_read32(nenv.e1 +% @offsetOf(types.UnitEntity, "gold"));
            const nat_done = rt.bus_read8(types.addr.action_menu_done_flag);
            const nat_cnt = rt.bus_read8(types.addr.unit_active_count);
            var nat_unit: [types.unit_record_stride]u8 = undefined;
            readBytes(nenv.ul +% @as(u32, types.unit_record_stride), &nat_unit);

            const ienv = seedDeleteEnv(tc.utype, tc.hp);
            _ = runInterp(0x0802E384, .{ 0, 0, 0, 0 });
            const int_gold = rt.bus_read32(ienv.e1 +% @offsetOf(types.UnitEntity, "gold"));
            const int_done = rt.bus_read8(types.addr.action_menu_done_flag);
            const int_cnt = rt.bus_read8(types.addr.unit_active_count);
            var int_unit: [types.unit_record_stride]u8 = undefined;
            readBytes(ienv.ul +% @as(u32, types.unit_record_stride), &int_unit);

            try std.testing.expectEqual(int_gold, nat_gold);
            try std.testing.expectEqual(int_done, nat_done);
            try std.testing.expectEqual(int_cnt, nat_cnt);
            try std.testing.expectEqualSlices(u8, &int_unit, &nat_unit);
        }
    }

    // 7. loadBattleMenuActionIconsNative (0x0802E488)
    {
        for ([_]u32{ 0, 4, 8 }) |bg2cnt| {
            const char_base = ((bg2cnt >> 2) & 0x3) << 14;
            const dst_base = char_base +% types.addr.vram_battle_menu_icons_dst;
            const zeroVram = struct {
                fn f(base: u32) void {
                    var i: u32 = 0;
                    while (i < 0x1000) : (i += 1) {
                        rt.bus_write8(base +% i, 0);
                    }
                }
            }.f;

            resetWram();
            zeroVram(dst_base);
            rt.bus_write32(types.addr.bg2_cnt_shadow, bg2cnt);
            battle.loadBattleMenuActionIconsNative();
            var nat_vram: [0x1000]u8 = undefined;
            readBytes(dst_base, &nat_vram);

            resetWram();
            zeroVram(dst_base);
            rt.bus_write32(types.addr.bg2_cnt_shadow, bg2cnt);
            _ = runInterp(0x0802E488, .{ 0, 0, 0, 0 });
            var int_vram: [0x1000]u8 = undefined;
            readBytes(dst_base, &int_vram);

            try std.testing.expectEqualSlices(u8, &int_vram, &nat_vram);
        }
    }

    // 8. openMapOrUnitActionMenuNative (0x0802E600), openFieldOptionsMenuNative (0x0802E668),
    //    openCoCommandMenuNative (0x0802E6BC), openUnitActionMenuNative (0x0802E730)
    {
        const seedActionMenusEnv = struct {
            fn f(cursor_x: u16, cam_px_x: i16, guard_val: u8) void {
                resetWram();
                const ws = seedMapDimensions(16, 12);
                const e1 = seedEntity(1, 1, 0, 0);
                rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "gold"), 5000);
                rt.bus_write16(types.addr.active_cursor_state, 1);
                rt.bus_write16(types.addr.cursor_tile_x, cursor_x);
                rt.bus_write16(types.addr.cursor_tile_y, 2);
                rt.bus_write16(ws +% types.CameraState.cam_px_x_off, @bitCast(cam_px_x));
                rt.bus_write16(types.addr.field_options_menu_cursor, 2);
                rt.bus_write16(types.addr.co_command_menu_cursor, 1);
                rt.bus_write8(types.addr.menu_guard +% 0, guard_val);
                rt.bus_write8(types.addr.menu_guard +% 1, 0x11);
                rt.bus_write8(types.addr.menu_guard +% 8, 0xFF);
            }
        }.f;

        for ([_]struct { cx: u16, cam_x: i16, guard: u8 }{
            .{ .cx = 2, .cam_x = 0, .guard = 0 },
            .{ .cx = 9, .cam_x = 0, .guard = 0 },
            .{ .cx = 6, .cam_x = -16, .guard = 0 }, // 6 - (-1) = 7 > 6 -> col 1
            .{ .cx = 2, .cam_x = 0, .guard = 2 }, // guard == 2 early return for 0x0802E600
        }) |tc| {
            // 0x0802E600
            seedActionMenusEnv(tc.cx, tc.cam_x, tc.guard);
            battle.openMapOrUnitActionMenuNative();
            var nat_p0: [8 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &nat_p0);
            const nat_l0 = rt.bus_read16(types.addr.battle_lock_a);

            seedActionMenusEnv(tc.cx, tc.cam_x, tc.guard);
            _ = runInterp(0x0802E600, .{ 0, 0, 0, 0 });
            var int_p0: [8 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &int_p0);
            const int_l0 = rt.bus_read16(types.addr.battle_lock_a);
            try std.testing.expectEqual(int_l0, nat_l0);
            try std.testing.expectEqualSlices(u8, &int_p0, &nat_p0);

            // 0x0802E668
            seedActionMenusEnv(tc.cx, tc.cam_x, tc.guard);
            const sp_before_668 = rt.r[13];
            battle.openFieldOptionsMenuNative();
            try std.testing.expectEqual(sp_before_668, rt.r[13]);
            readBytes(types.addr.proc_table, &nat_p0);
            const nat_l1 = rt.bus_read16(types.addr.battle_lock_a);

            seedActionMenusEnv(tc.cx, tc.cam_x, tc.guard);
            _ = runInterp(0x0802E668, .{ 0, 0, 0, 0 });
            readBytes(types.addr.proc_table, &int_p0);
            const int_l1 = rt.bus_read16(types.addr.battle_lock_a);
            try std.testing.expectEqual(int_l1, nat_l1);
            try std.testing.expectEqualSlices(u8, &int_p0, &nat_p0);

            // 0x0802E6BC
            seedActionMenusEnv(tc.cx, tc.cam_x, tc.guard);
            const sp_before_6bc = rt.r[13];
            battle.openCoCommandMenuNative();
            try std.testing.expectEqual(sp_before_6bc, rt.r[13]);
            readBytes(types.addr.proc_table, &nat_p0);
            const nat_l2 = rt.bus_read16(types.addr.battle_lock_a);

            seedActionMenusEnv(tc.cx, tc.cam_x, tc.guard);
            _ = runInterp(0x0802E6BC, .{ 0, 0, 0, 0 });
            readBytes(types.addr.proc_table, &int_p0);
            const int_l2 = rt.bus_read16(types.addr.battle_lock_a);
            try std.testing.expectEqual(int_l2, nat_l2);
            try std.testing.expectEqualSlices(u8, &int_p0, &nat_p0);

            // 0x0802E730
            seedActionMenusEnv(tc.cx, tc.cam_x, tc.guard);
            battle.openUnitActionMenuNative();
            readBytes(types.addr.proc_table, &nat_p0);
            const nat_l3 = rt.bus_read16(types.addr.battle_lock_a);

            seedActionMenusEnv(tc.cx, tc.cam_x, tc.guard);
            _ = runInterp(0x0802E730, .{ 0, 0, 0, 0 });
            readBytes(types.addr.proc_table, &int_p0);
            const int_l3 = rt.bus_read16(types.addr.battle_lock_a);
            try std.testing.expectEqual(int_l3, nat_l3);
            try std.testing.expectEqualSlices(u8, &int_p0, &nat_p0);
        }
    }
}

// ---------------------------------------------------------------------------
// Phase 9I.4-b1 — Link / SIO IRQ, Session State & Ring-Buffer Sync (0x08030010..0x08031870)
// ---------------------------------------------------------------------------

test "oracle 9I.4-b1: SIO timer, timeout, watchdog, slot masks & link state predicates" {
    const resetSioIo = struct {
        fn f() void {
            rt.bus_write16(types.addr.reg_tm3cnt_l, 0);
            rt.bus_write16(types.addr.reg_tm3cnt_h, 0);
            rt.bus_write16(types.addr.reg_siocnt, 0);
            rt.bus_write16(types.addr.reg_siomlt_send, 0);
            rt.bus_write32(types.addr.reg_siomlt_recv, 0xFFFF_FFFF);
            rt.bus_write32(types.addr.reg_siomlt_recv +% 4, 0xFFFF_FFFF);
            rt.bus_write16(types.addr.reg_ime, 0);
        }
    }.f;

    // 1. stepLinkSioBaudOrTimeoutNative (0x08030010) & checkLinkSioWordsAndAdvanceNative (0x08030034)
    {
        for ([_]u32{ 0, 3, 7 }) |init_idx| {
            resetWram();
            rt.bus_write32(types.addr.link_sio_state_98, init_idx);
            state.stepLinkSioBaudOrTimeoutNative();
            const nat_idx = rt.bus_read32(types.addr.link_sio_state_98);

            resetWram();
            rt.bus_write32(types.addr.link_sio_state_98, init_idx);
            _ = runInterp(0x08030010, .{ 0, 0, 0, 0 });
            const int_idx = rt.bus_read32(types.addr.link_sio_state_98);
            try std.testing.expectEqual(int_idx, nat_idx);
        }

        const word_cases = [_][4]u16{
            .{ 0x1111, 0x2222, 0x3333, 0x4444 }, // none match
            .{ 0x7FFF, 0x0000, 0x0000, 0x0000 }, // w0 == 0x7FFF
            .{ 0x0000, 0x0000, 0x7FFF, 0x0000 }, // w2 == 0x7FFF
            .{ 0x5FFF, 0x1234, 0x5678, 0x9ABC }, // w0 == 0x5FFF
            .{ 0x1234, 0x5FFF, 0x5FFF, 0x5FFF }, // w0 != 0x5FFF, w1..3 == 0x5FFF -> does NOT advance
        };
        for (word_cases) |wc| {
            resetWram();
            rt.bus_write32(types.addr.link_sio_state_98, 2);
            state.checkLinkSioWordsAndAdvanceNative(wc[0], wc[1], wc[2], wc[3]);
            const nat_idx = rt.bus_read32(types.addr.link_sio_state_98);

            resetWram();
            rt.bus_write32(types.addr.link_sio_state_98, 2);
            _ = runInterp(0x08030034, .{ wc[0], wc[1], wc[2], wc[3] });
            const int_idx = rt.bus_read32(types.addr.link_sio_state_98);
            try std.testing.expectEqual(int_idx, nat_idx);
        }
    }

    // 2. startLinkTm3TimerNative (0x08030098) & onLinkSioIrqTimerRearmNative (0x080300AC)
    {
        for ([_]u16{ 0, 150, 0x8000 }) |ticks| {
            resetWram();
            resetSioIo();
            state.startLinkTm3TimerNative(ticks);
            const nat_l = rt.bus_read16(types.addr.reg_tm3cnt_l);
            const nat_h = rt.bus_read16(types.addr.reg_tm3cnt_h);

            resetWram();
            resetSioIo();
            _ = runInterp(0x08030098, .{ ticks, 0, 0, 0 });
            const int_l = rt.bus_read16(types.addr.reg_tm3cnt_l);
            const int_h = rt.bus_read16(types.addr.reg_tm3cnt_h);
            try std.testing.expectEqual(int_l, nat_l);
            try std.testing.expectEqual(int_h, nat_h);
        }

        for ([_]struct { s90: u32, flags: u32, baud: u32 }{
            .{ .s90 = 0, .flags = 0, .baud = 2 },
            .{ .s90 = 1, .flags = 0, .baud = 1 },
            .{ .s90 = 0, .flags = 2, .baud = 3 },
            .{ .s90 = 0, .flags = 1, .baud = 3 },
        }) |tc| {
            resetWram();
            resetSioIo();
            rt.bus_write16(types.addr.reg_tm3cnt_h, 0x00C3);
            rt.bus_write16(types.addr.reg_siomlt_send, 0x1234);
            rt.bus_write32(types.addr.link_sio_state_90, tc.s90);
            rt.bus_write32(types.addr.link_sio_flags, tc.flags);
            rt.bus_write32(types.addr.link_sio_baud_bits, tc.baud);
            state.onLinkSioIrqTimerRearmNative();
            const nat_tm3 = rt.bus_read16(types.addr.reg_tm3cnt_h);
            const nat_sio = rt.bus_read16(types.addr.reg_siocnt);
            const nat_recv = rt.bus_read32(types.addr.reg_siomlt_recv);

            resetWram();
            resetSioIo();
            rt.bus_write16(types.addr.reg_tm3cnt_h, 0x00C3);
            rt.bus_write16(types.addr.reg_siomlt_send, 0x1234);
            rt.bus_write32(types.addr.link_sio_state_90, tc.s90);
            rt.bus_write32(types.addr.link_sio_flags, tc.flags);
            rt.bus_write32(types.addr.link_sio_baud_bits, tc.baud);
            _ = runInterp(0x080300AC, .{ 0, 0, 0, 0 });
            const int_tm3 = rt.bus_read16(types.addr.reg_tm3cnt_h);
            const int_sio = rt.bus_read16(types.addr.reg_siocnt);
            const int_recv = rt.bus_read32(types.addr.reg_siomlt_recv);
            try std.testing.expectEqual(int_tm3, nat_tm3);
            try std.testing.expectEqual(int_sio, nat_sio);
            try std.testing.expectEqual(int_recv, nat_recv);
        }
    }

    // 3. tickLinkConnectionWatchdogNative (0x080307C8)
    {
        for ([_]struct { old2: u16, siocnt: u16, cnt1f: u8 }{
            .{ .old2 = 0x0008, .siocnt = 0x0000, .cnt1f = 9 },
            .{ .old2 = 0x0000, .siocnt = 0x0008, .cnt1f = 10 },
            .{ .old2 = 0x0000, .siocnt = 0x0000, .cnt1f = 9 },
            .{ .old2 = 0x0000, .siocnt = 0x0000, .cnt1f = 10 },
        }) |tc| {
            resetWram();
            resetSioIo();
            const tm = rt.bus_read32(types.addr.turn_mode_ptr);
            rt.bus_write16(tm +% 2, tc.old2);
            rt.bus_write16(types.addr.reg_siocnt, tc.siocnt);
            rt.bus_write8(tm +% 0x1F, tc.cnt1f);
            const nat_res = state.tickLinkConnectionWatchdogNative();
            const nat_1f = rt.bus_read8(tm +% 0x1F);
            const nat_2 = rt.bus_read16(tm +% 2);

            resetWram();
            resetSioIo();
            rt.bus_write16(tm +% 2, tc.old2);
            rt.bus_write16(types.addr.reg_siocnt, tc.siocnt);
            rt.bus_write8(tm +% 0x1F, tc.cnt1f);
            const int_res: u8 = @truncate(runInterp(0x080307C8, .{ 0, 0, 0, 0 }));
            const int_1f = rt.bus_read8(tm +% 0x1F);
            const int_2 = rt.bus_read16(tm +% 2);
            try std.testing.expectEqual(int_res, nat_res);
            try std.testing.expectEqual(int_1f, nat_1f);
            try std.testing.expectEqual(int_2, nat_2);
        }
    }

    // 4. Bit/slot predicates & counters (0x0803081C..0x080308EC, 0x080316B4, 0x08031870)
    {
        for ([_]u8{ 0x00, 0x03, 0x05, 0x07, 0x0F, 0xFF }) |mask| {
            for ([_]i8{ -1, 0, 1, 2, 3, 4, 7, 8 }) |slot| {
                resetWram();
                const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                rt.bus_write8(tm +% 9, mask);
                rt.bus_write8(tm +% 8, mask ^ 0x0A);
                const nat_conn = state.isLinkPlayerConnectedNative(slot);
                const nat_m8 = state.isLinkPlayerMask8BitSetNative(slot);

                const raw_slot: u32 = @bitCast(@as(i32, slot));
                const int_conn = (runInterp(0x0803081C, .{ raw_slot, 0, 0, 0 }) & 1) != 0;
                const int_m8 = (runInterp(0x0803083C, .{ raw_slot, 0, 0, 0 }) & 1) != 0;
                try std.testing.expectEqual(int_conn, nat_conn);
                try std.testing.expectEqual(int_m8, nat_m8);
            }

            resetWram();
            const tm = rt.bus_read32(types.addr.turn_mode_ptr);
            rt.bus_write8(tm +% 8, mask);
            rt.bus_write8(tm +% 9, mask);
            const nat_m8_cnt = state.buildConnectedLinkMaskFrom8Native();
            const nat_cnt = state.countConnectedLinkPlayersNative();
            const nat_t7 = rt.bus_read8(tm +% 7);

            resetWram();
            rt.bus_write8(tm +% 8, mask);
            rt.bus_write8(tm +% 9, mask);
            const int_m8_cnt: i8 = @bitCast(@as(u8, @truncate(runInterp(0x080308BC, .{ 0, 0, 0, 0 }))));
            const int_cnt: i8 = @bitCast(@as(u8, @truncate(runInterp(0x080308EC, .{ 0, 0, 0, 0 }))));
            const int_t7 = rt.bus_read8(tm +% 7);
            try std.testing.expectEqual(int_m8_cnt, nat_m8_cnt);
            try std.testing.expectEqual(int_cnt, nat_cnt);
            try std.testing.expectEqual(int_t7, nat_t7);
        }

        for ([_]struct { mask: u8, s: [4]u8 }{
            .{ .mask = 0x03, .s = .{ 5, 5, 0, 0 } },
            .{ .mask = 0x03, .s = .{ 5, 1, 0, 0 } },
            .{ .mask = 0x07, .s = .{ 5, 5, 5, 0 } },
            .{ .mask = 0x0F, .s = .{ 5, 5, 5, 5 } },
            .{ .mask = 0x05, .s = .{ 5, 0, 5, 0 } },
        }) |tc| {
            resetWram();
            const tm = rt.bus_read32(types.addr.turn_mode_ptr);
            rt.bus_write8(tm +% 9, tc.mask);
            for (tc.s, 0..) |v, i| rt.bus_write8(tm +% 0xA +% @as(u32, @intCast(i)), v);
            const nat_ready = state.areAllConnectedPlayersReadyNative();
            const int_ready = (runInterp(0x0803085C, .{ 0, 0, 0, 0 }) & 1) != 0;
            try std.testing.expectEqual(int_ready, nat_ready);
        }

        for ([_]u8{ 0, 2, 0xFF }) |slot_byte| {
            resetWram();
            const tm = rt.bus_read32(types.addr.turn_mode_ptr);
            rt.bus_write8(tm +% 6, slot_byte);
            const nat_slot = state.getLocalLinkPlayerSlotNative();
            const int_raw = runInterp(0x080308AC, .{ 0, 0, 0, 0 });
            const int_slot: i8 = @bitCast(@as(u8, @truncate(int_raw)));
            try std.testing.expectEqual(@as(i32, int_slot), @as(i32, nat_slot));
            try std.testing.expectEqual(int_raw, @as(u32, @bitCast(@as(i32, nat_slot))));
        }

        for ([_]u8{ 0, 1, 2 }) |submode| {
            resetWram();
            const tm = rt.bus_read32(types.addr.turn_mode_ptr);
            rt.bus_write8(tm +% 1, submode);
            const nat_rep = state.isLinkReplayInputActiveNative();
            const int_rep = (runInterp(0x080316B4, .{ 0, 0, 0, 0 }) & 1) != 0;
            try std.testing.expectEqual(int_rep, nat_rep);
        }

        resetWram();
        const tm_p5 = rt.bus_read32(types.addr.turn_mode_ptr);
        state.setLinkStateToPhase5Native();
        const nat_p5 = rt.bus_read16(tm_p5 +% 4);
        resetWram();
        _ = runInterp(0x08031870, .{ 0, 0, 0, 0 });
        const int_p5 = rt.bus_read16(tm_p5 +% 4);
        try std.testing.expectEqual(int_p5, nat_p5);
    }
}

test "oracle 9I.4-b1: session reset, multiplay IRQ, packet ring-buffer & save merge" {
    const resetSioIo = struct {
        fn f() void {
            rt.bus_write16(types.addr.reg_tm3cnt_l, 0);
            rt.bus_write16(types.addr.reg_tm3cnt_h, 0);
            rt.bus_write16(types.addr.reg_siocnt, 0);
            rt.bus_write16(types.addr.reg_siomlt_send, 0);
            rt.bus_write32(types.addr.reg_siomlt_recv, 0xFFFF_FFFF);
            rt.bus_write32(types.addr.reg_siomlt_recv +% 4, 0xFFFF_FFFF);
            rt.bus_write16(types.addr.reg_ime, 0);
        }
    }.f;

    // 1. resetLinkSessionStateNative (0x080303E0) & initLinkSessionAfterHandshakeNative (0x08030634)
    {
        const dirtyEnv = struct {
            fn f() void {
                resetWram();
                const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                const rb = rt.bus_read32(types.addr.link_ring_buf_ptr);
                var i: u32 = 0;
                while (i < 0x1AB0) : (i += 1) rt.bus_write8(tm +% i, @truncate(i ^ 0xA5));
                i = 0;
                while (i < 0x220) : (i += 1) rt.bus_write8(rb +% i, @truncate(i ^ 0x5A));
                i = 0;
                while (i < 0x400) : (i += 1) rt.bus_write16(types.addr.link_send_ring_buf +% i, @truncate(i + 1));
                i = 0;
                while (i < 0x400) : (i += 1) rt.bus_write8(types.addr.link_merged_save_buf +% i, @truncate(i ^ 0x3C));
                rt.bus_write16(types.addr.link_send_head_idx, 12);
                rt.bus_write16(types.addr.link_send_tail_idx, 34);
                rt.bus_write32(types.addr.link_tx_active_flag, 1);
            }
        }.f;

        dirtyEnv();
        state.resetLinkSessionStateNative();
        state.initLinkSessionAfterHandshakeNative();
        const tm = rt.bus_read32(types.addr.turn_mode_ptr);
        var nat_tm: [0x1AB0]u8 = undefined;
        readBytes(tm, &nat_tm);
        var nat_send: [0x400]u8 = undefined;
        readBytes(types.addr.link_send_ring_buf, &nat_send);
        var nat_save: [0x200]u8 = undefined;
        readBytes(types.addr.link_merged_save_buf, &nat_save);
        var nat_names: [52]u8 = undefined;
        readBytes(types.addr.link_lobby_player_names, &nat_names);

        dirtyEnv();
        _ = runInterp(0x080303E0, .{ 0, 0, 0, 0 });
        _ = runInterp(0x08030634, .{ 0, 0, 0, 0 });
        var int_tm: [0x1AB0]u8 = undefined;
        readBytes(tm, &int_tm);
        var int_send: [0x400]u8 = undefined;
        readBytes(types.addr.link_send_ring_buf, &int_send);
        var int_save: [0x200]u8 = undefined;
        readBytes(types.addr.link_merged_save_buf, &int_save);
        var int_names: [52]u8 = undefined;
        readBytes(types.addr.link_lobby_player_names, &int_names);

        try std.testing.expectEqualSlices(u8, &int_tm, &nat_tm);
        try std.testing.expectEqualSlices(u8, &int_send, &nat_send);
        try std.testing.expectEqualSlices(u8, &int_save, &nat_save);
        try std.testing.expectEqualSlices(u8, &int_names, &nat_names);
    }

    // 2. enqueueLinkSendPacketNative (0x0803093C), dequeueLinkRecvPacketNative (0x08030A20), readLinkRecvFrameWordsNative (0x08030CE8)
    {
        const pkt_src: u32 = 0x0201_FE00;
        const out_buf: u32 = 0x0201_FE80;
        for ([_]struct { head: u16, tail: u16, len: u16 }{
            .{ .head = 0, .tail = 0, .len = 4 },
            .{ .head = 0, .tail = 510, .len = 26 }, // ring wraparound at 512
            .{ .head = 3, .tail = 1, .len = 8 }, // overflow -> -1
        }) |tc| {
            resetWram();
            rt.bus_write16(types.addr.link_send_head_idx, tc.head);
            rt.bus_write16(types.addr.link_send_tail_idx, tc.tail);
            var j: u32 = 0;
            while (j < tc.len) : (j += 1) rt.bus_write8(pkt_src +% j, @truncate(0x10 + j));
            const nat_ret = state.enqueueLinkSendPacketNative(pkt_src, tc.len);
            const nat_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var nat_ring: [0x400]u8 = undefined;
            readBytes(types.addr.link_send_ring_buf, &nat_ring);

            resetWram();
            rt.bus_write16(types.addr.link_send_head_idx, tc.head);
            rt.bus_write16(types.addr.link_send_tail_idx, tc.tail);
            j = 0;
            while (j < tc.len) : (j += 1) rt.bus_write8(pkt_src +% j, @truncate(0x10 + j));
            const int_ret: i32 = @bitCast(runInterp(0x0803093C, .{ pkt_src, tc.len, 0, 0 }));
            const int_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var int_ring: [0x400]u8 = undefined;
            readBytes(types.addr.link_send_ring_buf, &int_ring);

            try std.testing.expectEqual(int_ret, nat_ret);
            try std.testing.expectEqual(int_tail, nat_tail);
            try std.testing.expectEqualSlices(u8, &int_ring, &nat_ring);
        }

        // Round-trip packet from send ring into slot 1 recv ring (wrapping across 1024) + bad checksum (-3) + empty (-2)
        const seedRecvFromSend = struct {
            fn f(slot: u32, start_rd: u16, corrupt_csum: bool) void {
                resetWram();
                rt.bus_write16(types.addr.link_send_head_idx, 0);
                rt.bus_write16(types.addr.link_send_tail_idx, 0);
                const payload = [_]u8{ 0x3F, 0x01, 0x02, 0x00, 0xAA, 0xBB, 0xCC, 0xDD };
                writeBytes(pkt_src, &payload);
                _ = state.enqueueLinkSendPacketNative(pkt_src, payload.len);
                const count = rt.bus_read16(types.addr.link_send_tail_idx);
                rt.bus_write16(types.addr.link_recv_read_idx +% (slot << 1), start_rd);
                var idx: u16 = 0;
                while (idx < count) : (idx += 1) {
                    var w = rt.bus_read16(types.addr.link_send_ring_buf +% (@as(u32, idx) << 1));
                    if (corrupt_csum and idx == 2) w ^= 1;
                    const r_pos = (start_rd +% idx) & 0x3FF;
                    rt.bus_write16(types.addr.link_recv_ring_buf +% (slot << 1) +% (@as(u32, r_pos) << 3), w);
                }
                rt.bus_write16(types.addr.link_recv_write_idx +% (slot << 1), (start_rd +% count) & 0x3FF);
            }
        }.f;

        for ([_]struct { slot: i8, start_rd: u16, corrupt: bool }{
            .{ .slot = 1, .start_rd = 0, .corrupt = false },
            .{ .slot = 2, .start_rd = 1021, .corrupt = false }, // wrap across 1024
            .{ .slot = 1, .start_rd = 5, .corrupt = true }, // bad checksum -> -3
        }) |tc| {
            seedRecvFromSend(@intCast(tc.slot), tc.start_rd, tc.corrupt);
            const nat_len = state.dequeueLinkRecvPacketNative(tc.slot, out_buf);
            const nat_rd = rt.bus_read16(types.addr.link_recv_read_idx +% (@as(u32, @intCast(tc.slot)) << 1));
            var nat_out: [16]u8 = undefined;
            readBytes(out_buf, &nat_out);

            seedRecvFromSend(@intCast(tc.slot), tc.start_rd, tc.corrupt);
            const int_len: i16 = @bitCast(@as(u16, @truncate(runInterp(0x08030A20, .{ @as(u32, @intCast(tc.slot)), out_buf, 0, 0 }))));
            const int_rd = rt.bus_read16(types.addr.link_recv_read_idx +% (@as(u32, @intCast(tc.slot)) << 1));
            var int_out: [16]u8 = undefined;
            readBytes(out_buf, &int_out);

            try std.testing.expectEqual(int_len, nat_len);
            try std.testing.expectEqual(int_rd, nat_rd);
            try std.testing.expectEqualSlices(u8, &int_out, &nat_out);
        }

        // readLinkRecvFrameWordsNative (0x08030CE8): state_90==1, empty ring, full frame
        for ([_]u32{ 1, 0, 2 }) |mode_case| {
            const seedWordsEnv = struct {
                fn f(mc: u32) void {
                    resetWram();
                    if (mc == 1) {
                        rt.bus_write32(types.addr.link_sio_state_90, 1);
                    } else if (mc == 2) {
                        for (0..4) |p| {
                            const off: u32 = @as(u32, @intCast(p)) << 1;
                            rt.bus_write16(types.addr.link_recv_read_idx +% off, 1023);
                            rt.bus_write16(types.addr.link_recv_write_idx +% off, 0);
                            rt.bus_write16(types.addr.link_recv_ring_buf +% off +% (1023 << 3), @truncate(0x1100 + p));
                        }
                    }
                }
            }.f;

            seedWordsEnv(mode_case);
            const nat_r = state.readLinkRecvFrameWordsNative(0, out_buf);
            var nat_w: [8]u8 = undefined;
            readBytes(out_buf, &nat_w);

            seedWordsEnv(mode_case);
            const int_r: i32 = @bitCast(runInterp(0x08030CE8, .{ 0, out_buf, 0, 0 }));
            var int_w: [8]u8 = undefined;
            readBytes(out_buf, &int_w);

            try std.testing.expectEqual(int_r, nat_r);
            try std.testing.expectEqualSlices(u8, &int_w, &nat_w);
        }
    }

    // 3. sendLinkSyncWordNative (0x08030C28) & onLinkMultiplayIrqNative (0x080300EC)
    {
        const word_ptr: u32 = 0x0201_FE00;
        const cfg_ptr: u32 = 0x0201_FE10;
        for ([_]struct { status: u32, cfg_a: u16, s88: u32, start_tm3: i32, flags: u32 }{
            .{ .status = 4, .cfg_a = 10, .s88 = 0, .start_tm3 = 1, .flags = 0 },
            .{ .status = 1, .cfg_a = 10, .s88 = 0, .start_tm3 = 1, .flags = 0 },
            .{ .status = 0, .cfg_a = 0, .s88 = 1, .start_tm3 = 1, .flags = 0 },
            .{ .status = 0, .cfg_a = 10, .s88 = 1, .start_tm3 = 1, .flags = 0 },
            .{ .status = 0, .cfg_a = 10, .s88 = 1, .start_tm3 = -1, .flags = 0x800 },
        }) |tc| {
            const seedSendEnv = struct {
                fn f(c: @TypeOf(tc)) void {
                    resetWram();
                    resetSioIo();
                    rt.bus_write16(word_ptr, 0x4567);
                    rt.bus_write32(types.addr.link_sio_cfg_ptr, cfg_ptr);
                    rt.bus_write16(cfg_ptr +% 0xA, c.cfg_a);
                    rt.bus_write32(types.addr.link_sio_status, c.status);
                    rt.bus_write32(types.addr.link_sio_state_88, c.s88);
                    rt.bus_write32(types.addr.link_sio_flags, c.flags);
                    rt.bus_write32(types.addr.link_sio_state_98, 2);
                }
            }.f;

            seedSendEnv(tc);
            const nat_r = state.sendLinkSyncWordNative(word_ptr, tc.start_tm3);
            const nat_tm3l = rt.bus_read16(types.addr.reg_tm3cnt_l);
            const nat_sio = rt.bus_read16(types.addr.reg_siocnt);
            const nat_s88 = rt.bus_read32(types.addr.link_sio_state_88);

            seedSendEnv(tc);
            const int_r: i32 = @bitCast(runInterp(0x08030C28, .{ word_ptr, @bitCast(tc.start_tm3), 0, 0 }));
            const int_tm3l = rt.bus_read16(types.addr.reg_tm3cnt_l);
            const int_sio = rt.bus_read16(types.addr.reg_siocnt);
            const int_s88 = rt.bus_read32(types.addr.link_sio_state_88);

            try std.testing.expectEqual(int_r, nat_r);
            try std.testing.expectEqual(int_tm3l, nat_tm3l);
            try std.testing.expectEqual(int_sio, nat_sio);
            try std.testing.expectEqual(int_s88, nat_s88);
        }

        for ([_]struct { s90: u32, submode: u8, phase: u16, slot: u8 }{
            .{ .s90 = 0, .submode = 1, .phase = 5, .slot = 0 },
            .{ .s90 = 1, .submode = 1, .phase = 6, .slot = 0 },
            .{ .s90 = 1, .submode = 2, .phase = 5, .slot = 1 },
            .{ .s90 = 1, .submode = 3, .phase = 5, .slot = 0 },
        }) |tc| {
            const seedIrqEnv = struct {
                fn f(c: @TypeOf(tc)) void {
                    resetWram();
                    resetSioIo();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    const rb = rt.bus_read32(types.addr.link_ring_buf_ptr);
                    rt.bus_write32(types.addr.link_sio_cfg_ptr, cfg_ptr);
                    rt.bus_write16(cfg_ptr +% 0xA, 10);
                    rt.bus_write32(types.addr.link_sio_state_90, c.s90);
                    rt.bus_write32(types.addr.link_sio_flags, 0xC000);
                    rt.bus_write8(tm +% 1, c.submode);
                    rt.bus_write16(tm +% 4, c.phase);
                    rt.bus_write8(tm +% 6, c.slot);
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write16(tm +% 0xE, 0xFFFF);
                    rt.bus_write16(rb +% 6, 0x1234);
                    rt.bus_write16(types.addr.link_send_head_idx, 0);
                    rt.bus_write16(types.addr.link_send_tail_idx, 1);
                    rt.bus_write16(types.addr.link_send_ring_buf, 0x4FFF);
                    rt.bus_write16(types.addr.reg_siomlt_recv +% 0, 0x5678);
                    rt.bus_write16(types.addr.reg_siomlt_recv +% 2, 0x5678);
                    rt.bus_write16(types.addr.reg_siomlt_recv +% 4, 0xFFFF);
                    rt.bus_write16(types.addr.reg_siomlt_recv +% 6, 0xFFFF);
                }
            }.f;

            seedIrqEnv(tc);
            state.onLinkMultiplayIrqNative();
            var nat_tm: [0x30]u8 = undefined;
            readBytes(rt.bus_read32(types.addr.turn_mode_ptr), &nat_tm);
            var nat_rb: [0x218]u8 = undefined;
            readBytes(rt.bus_read32(types.addr.link_ring_buf_ptr), &nat_rb);
            const nat_tx = rt.bus_read32(types.addr.link_tx_active_flag);

            seedIrqEnv(tc);
            _ = runInterp(0x080300EC, .{ 0, 0, 0, 0 });
            var int_tm: [0x30]u8 = undefined;
            readBytes(rt.bus_read32(types.addr.turn_mode_ptr), &int_tm);
            var int_rb: [0x218]u8 = undefined;
            readBytes(rt.bus_read32(types.addr.link_ring_buf_ptr), &int_rb);
            const int_tx = rt.bus_read32(types.addr.link_tx_active_flag);

            try std.testing.expectEqual(int_tx, nat_tx);
            try std.testing.expectEqualSlices(u8, &int_tm, &nat_tm);
            try std.testing.expectEqualSlices(u8, &int_rb, &nat_rb);
        }
    }

    // 4. mergeLinkArmySaveRecordsNative (0x08031364)
    {
        const pkt_ptr: u32 = 0x0201_FE00;
        for ([_]u16{ 0, 2 }) |slot| {
            const seedMerge = struct {
                fn f(s: u16) void {
                    resetWram();
                    _ = s;
                    rt.bus_write8(types.addr.link_merged_save_buf, 0x05);
                    rt.bus_write8(types.addr.link_merged_save_buf +% 3, 0x10);
                    rt.bus_write8(types.addr.link_merged_save_buf +% 6, 0x01);
                    var i: u32 = 0;
                    while (i < 0x80) : (i += 1) rt.bus_write8(pkt_ptr +% i, @truncate(0x20 + i));
                }
            }.f;

            seedMerge(slot);
            state.mergeLinkArmySaveRecordsNative(slot, pkt_ptr);
            var nat_buf: [0x200]u8 = undefined;
            readBytes(types.addr.link_merged_save_buf, &nat_buf);

            seedMerge(slot);
            _ = runInterp(0x08031364, .{ slot, pkt_ptr, 0, 0 });
            var int_buf: [0x200]u8 = undefined;
            readBytes(types.addr.link_merged_save_buf, &int_buf);

            try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);
        }
    }
}

test "oracle 9I.4-b1: input sync buffers, frame replay & packet dispatcher" {
    const resetSioIo = struct {
        fn f() void {
            rt.bus_write16(types.addr.reg_tm3cnt_l, 0);
            rt.bus_write16(types.addr.reg_tm3cnt_h, 0);
            rt.bus_write16(types.addr.reg_siocnt, 0);
            rt.bus_write16(types.addr.reg_siomlt_send, 0);
            rt.bus_write16(types.addr.reg_ime, 0);
            rt.bus_write16(types.addr.reg_keyinput, 0x03FF);
        }
    }.f;

    // 1. resetLinkInputSyncBuffersNative (0x08031488) & pushLinkInputFrameNative (0x080314F8)
    {
        for ([_]u16{ 0, 7 }) |init_seq| {
            resetWram();
            resetSioIo();
            const rb = rt.bus_read32(types.addr.link_ring_buf_ptr);
            rt.bus_write16(rb, init_seq);
            state.resetLinkInputSyncBuffersNative();
            var nat_rb: [0x14]u8 = undefined;
            readBytes(rb, &nat_rb);
            const nat_ime = rt.bus_read16(types.addr.reg_ime);

            resetWram();
            resetSioIo();
            rt.bus_write16(rb, init_seq);
            _ = runInterp(0x08031488, .{ 0, 0, 0, 0 });
            var int_rb: [0x14]u8 = undefined;
            readBytes(rb, &int_rb);
            const int_ime = rt.bus_read16(types.addr.reg_ime);

            try std.testing.expectEqual(int_ime, nat_ime);
            try std.testing.expectEqualSlices(u8, &int_rb, &nat_rb);
        }

        for ([_]u8{ 0, 63 }) |rd| {
            resetWram();
            const rb = rt.bus_read32(types.addr.link_ring_buf_ptr);
            rt.bus_write8(rb +% 5, rd);
            for (0..4) |p| {
                rt.bus_write16(rb +% 8 +% (@as(u32, rd) << 3) +% (@as(u32, @intCast(p)) << 1), @truncate(0x8001 + p));
            }
            state.pushLinkInputFrameNative();
            const nat_rd = rt.bus_read8(rb +% 5);
            var nat_out: [8]u8 = undefined;
            readBytes(rb +% 0x208, &nat_out);

            resetWram();
            rt.bus_write8(rb +% 5, rd);
            for (0..4) |p| {
                rt.bus_write16(rb +% 8 +% (@as(u32, rd) << 3) +% (@as(u32, @intCast(p)) << 1), @truncate(0x8001 + p));
            }
            _ = runInterp(0x080314F8, .{ 0, 0, 0, 0 });
            const int_rd = rt.bus_read8(rb +% 5);
            var int_out: [8]u8 = undefined;
            readBytes(rb +% 0x208, &int_out);

            try std.testing.expectEqual(int_rd, nat_rd);
            try std.testing.expectEqualSlices(u8, &int_out, &nat_out);
        }
    }

    // 2. applyLinkInputFrameToPlayersNative (0x08031544) & pollAndSyncLinkInputFrameNative (0x080316CC)
    {
        for ([_]struct { w0: u16, w1: u16 }{
            .{ .w0 = 0x8401, .w1 = 0x8402 }, // normal seq=1 match
            .{ .w0 = 0x5FFF, .w1 = 0x8402 }, // special word -> fallback to frame_input_state+6
            .{ .w0 = 0x8401, .w1 = 0x8802 }, // seq mismatch -> zero + tm+0x1B++
        }) |tc| {
            const seedApply = struct {
                fn f(c: @TypeOf(tc)) void {
                    resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    const rb = rt.bus_read32(types.addr.link_ring_buf_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write16(rb +% 0x208, c.w0);
                    rt.bus_write16(rb +% 0x20A, c.w1);
                    rt.bus_write16(types.addr.frame_input_state +% 6, 0x0008);
                    rt.bus_write16(types.addr.frame_input_state +% 0x14 +% 6, 0x0004);
                }
            }.f;

            seedApply(tc);
            state.applyLinkInputFrameToPlayersNative();
            var nat_fis: [80]u8 = undefined;
            readBytes(types.addr.frame_input_state, &nat_fis);
            const nat_1b = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1B);

            seedApply(tc);
            _ = runInterp(0x08031544, .{ 0, 0, 0, 0 });
            var int_fis: [80]u8 = undefined;
            readBytes(types.addr.frame_input_state, &int_fis);
            const int_1b = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1B);

            try std.testing.expectEqual(int_1b, nat_1b);
            try std.testing.expectEqualSlices(u8, &int_fis, &nat_fis);
        }

        const ai_input_buf: u32 = 0x0201_FE00;
        for ([_]struct { skip_fuel: u8, submode: u8, slot: u8, w0: u16, w1: u16 }{
            .{ .skip_fuel = 0, .submode = 2, .slot = 0, .w0 = 0x8401, .w1 = 0x8402 },
            .{ .skip_fuel = 1, .submode = 2, .slot = 0, .w0 = 0x8401, .w1 = 0x8402 },
            .{ .skip_fuel = 1, .submode = 2, .slot = 0, .w0 = 0x5FFF, .w1 = 0x8402 },
            .{ .skip_fuel = 1, .submode = 2, .slot = 0, .w0 = 0x8401, .w1 = 0x8802 },
        }) |tc| {
            const seedPoll = struct {
                fn f(c: @TypeOf(tc)) void {
                    resetWram();
                    resetSioIo();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    const rb = rt.bus_read32(types.addr.link_ring_buf_ptr);
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ai_input_buf);
                    rt.bus_write16(ai_input_buf +% 6, 0x0040);
                    rt.bus_write8(types.addr.battle_ui_state +% 0x32, c.skip_fuel);
                    rt.bus_write8(tm +% 1, c.submode);
                    rt.bus_write8(tm +% 6, c.slot);
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write16(rb +% 0, 1);
                    rt.bus_write8(rb +% 5, 0);
                    rt.bus_write16(rb +% 8, c.w0);
                    rt.bus_write16(rb +% 10, c.w1);
                    rt.bus_write16(types.addr.reg_keyinput, @as(u16, 0x03FF) & ~@as(u16, 0x0001));
                }
            }.f;

            seedPoll(tc);
            const nat_keys = state.pollAndSyncLinkInputFrameNative();
            const nat_210 = rt.bus_read16(rt.bus_read32(types.addr.link_ring_buf_ptr) +% 0x210);
            const nat_1b = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1B);

            seedPoll(tc);
            const int_keys: u16 = @truncate(runInterp(0x080316CC, .{ 0, 0, 0, 0 }));
            const int_210 = rt.bus_read16(rt.bus_read32(types.addr.link_ring_buf_ptr) +% 0x210);
            const int_1b = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1B);

            try std.testing.expectEqual(int_keys, nat_keys);
            try std.testing.expectEqual(int_210, nat_210);
            try std.testing.expectEqual(int_1b, nat_1b);
        }
    }

    // 3. processLinkIncomingPacketsNative (0x08030DF8) safe branches
    {
        const enqueueIntoRecvSlot = struct {
            fn f(slot: u32, pkt_bytes: []const u8) void {
                const tmp: u32 = 0x0201_FE40;
                rt.bus_write16(types.addr.link_send_head_idx, 0);
                rt.bus_write16(types.addr.link_send_tail_idx, 0);
                writeBytes(tmp, pkt_bytes);
                _ = state.enqueueLinkSendPacketNative(tmp, @intCast(pkt_bytes.len));
                const cnt = rt.bus_read16(types.addr.link_send_tail_idx);
                rt.bus_write16(types.addr.link_recv_read_idx +% (slot << 1), 0);
                var idx: u16 = 0;
                while (idx < cnt) : (idx += 1) {
                    const w = rt.bus_read16(types.addr.link_send_ring_buf +% (@as(u32, idx) << 1));
                    rt.bus_write16(types.addr.link_recv_ring_buf +% (slot << 1) +% (@as(u32, idx) << 3), w);
                }
                rt.bus_write16(types.addr.link_recv_write_idx +% (slot << 1), cnt);
                rt.bus_write16(types.addr.link_send_head_idx, 0);
                rt.bus_write16(types.addr.link_send_tail_idx, 0);
            }
        }.f;

        for ([_]u8{ 0, 1, 2, 3, 4 }) |case_id| {
            const seedDisp = struct {
                fn f(cid: u8, enq: *const fn (u32, []const u8) void) void {
                    resetWram();
                    resetSioIo();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    const rb = rt.bus_read32(types.addr.link_ring_buf_ptr);
                    rt.bus_write16(tm +% 4, 5);
                    rt.bus_write8(tm +% 1, 1);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 9, 0x03);
                    if (cid == 0) {
                        rt.bus_write16(tm +% 4, 4); // early return
                    } else if (cid == 1) {
                        rt.bus_write16(tm +% 4, 6);
                        rt.bus_write8(tm +% 0x1A, 60); // > 60 timeout -> phase 2 + proc
                    } else if (cid == 2) {
                        enq(1, &[_]u8{ 0x36, 0x00, 0x02, 0x00 }); // join ack
                    } else if (cid == 3) {
                        enq(1, &[_]u8{ 0x3A, 0x01, 0x00, 0x00 }); // ready mask
                    } else if (cid == 4) {
                        var pkt2c = std.mem.zeroes([26]u8);
                        pkt2c[0] = 0x2C;
                        pkt2c[1] = 0x01;
                        pkt2c[2] = 0x00;
                        pkt2c[6] = 'A';
                        pkt2c[7] = 'W';
                        enq(1, &pkt2c);
                        rt.bus_write8(tm +% 9, 0x01); // slot 1 not yet connected -> emits 0x35
                    }
                    _ = rb;
                }
            }.f;

            seedDisp(case_id, enqueueIntoRecvSlot);
            state.processLinkIncomingPacketsNative();
            var nat_tm: [0x1C0]u8 = undefined;
            readBytes(rt.bus_read32(types.addr.turn_mode_ptr), &nat_tm);
            const nat_ready = rt.bus_read8(types.addr.link_player_ready_mask);
            const nat_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var nat_names: [32]u8 = undefined;
            readBytes(types.addr.link_lobby_player_names, &nat_names);

            seedDisp(case_id, enqueueIntoRecvSlot);
            _ = runInterp(0x08030DF8, .{ 0, 0, 0, 0 });
            var int_tm: [0x1C0]u8 = undefined;
            readBytes(rt.bus_read32(types.addr.turn_mode_ptr), &int_tm);
            const int_ready = rt.bus_read8(types.addr.link_player_ready_mask);
            const int_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var int_names: [32]u8 = undefined;
            readBytes(types.addr.link_lobby_player_names, &int_names);

            try std.testing.expectEqual(int_ready, nat_ready);
            try std.testing.expectEqual(int_tail, nat_tail);
            try std.testing.expectEqualSlices(u8, &int_tm, &nat_tm);
            try std.testing.expectEqualSlices(u8, &int_names, &nat_names);
        }
    }
}

// ---------------------------------------------------------------------------
// Phase 9I.4-b2 — Action Command Queue, Link Lobby/Turn Flow & Overlay UI (0x08031880..0x08032FC8)
// ---------------------------------------------------------------------------

test "oracle 9I.4-b2: action command queues (20-byte & 128-byte) & link mode transitions" {
    const resetSioIo = struct {
        fn f() void {
            rt.bus_write16(types.addr.reg_tm3cnt_l, 0);
            rt.bus_write16(types.addr.reg_tm3cnt_h, 0);
            rt.bus_write16(types.addr.reg_siocnt, 0);
            rt.bus_write16(types.addr.reg_siomlt_send, 0);
            rt.bus_write32(types.addr.reg_siomlt_recv, 0xFFFF_FFFF);
            rt.bus_write32(types.addr.reg_siomlt_recv +% 4, 0xFFFF_FFFF);
            rt.bus_write16(types.addr.reg_ime, 0);
        }
    }.f;

    // 1. enqueueLocalActionCommandPacketNative (0x08031BA0), enqueueExtendedActionCommandPacketNative (0x08031C1C), popLocalActionCommandPacketNative (0x08031AD0)
    {
        for ([_]struct { idx: u8, seq: u16, extended: bool }{
            .{ .idx = 0, .seq = 0x1234, .extended = false },
            .{ .idx = 31, .seq = 0xFFFF, .extended = false },
            .{ .idx = 5, .seq = 0x0042, .extended = true },
            .{ .idx = 31, .seq = 0x0100, .extended = true },
        }) |tc| {
            var payload: [128]u8 = undefined;
            for (&payload, 0..) |*b, i| b.* = @truncate(0x30 +% i *% 3);
            const payload_addr: u32 = 0x0201_FD00;
            const out_len_addr: u32 = 0x0201_FE00;

            const seedEnq = struct {
                fn f(c: @TypeOf(tc), p_addr: u32, p_bytes: []const u8) void {
                    resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 2);
                    rt.bus_write16(tm +% 0x20, c.seq);
                    rt.bus_write8(tm +% 0x1AAC, c.idx);
                    rt.bus_write8(tm +% 0x1AAD, c.idx);
                    writeBytes(p_addr, p_bytes);
                }
            }.f;

            seedEnq(tc, payload_addr, &payload);
            if (tc.extended) {
                turn.enqueueExtendedActionCommandPacketNative(payload_addr);
            } else {
                turn.enqueueLocalActionCommandPacketNative(payload_addr);
            }
            const nat_pop = turn.popLocalActionCommandPacketNative(out_len_addr);
            const nat_len = rt.bus_read32(out_len_addr);
            const nat_pop_empty = blk: {
                rt.bus_write8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1AAC, (tc.idx +% 1) & 0x1F);
                break :blk turn.popLocalActionCommandPacketNative(out_len_addr);
            };
            var nat_entry: [136]u8 = undefined;
            readBytes(nat_pop, &nat_entry);
            const nat_seq = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x20);
            const nat_wr = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1AAD);

            seedEnq(tc, payload_addr, &payload);
            _ = runInterp(if (tc.extended) @as(u32, 0x08031C1C) else 0x08031BA0, .{ payload_addr, 0, 0, 0 });
            const int_pop = runInterp(0x08031AD0, .{ out_len_addr, 0, 0, 0 });
            const int_len = rt.bus_read32(out_len_addr);
            const int_pop_empty = blk: {
                rt.bus_write8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1AAC, (tc.idx +% 1) & 0x1F);
                break :blk runInterp(0x08031AD0, .{ out_len_addr, 0, 0, 0 });
            };
            var int_entry: [136]u8 = undefined;
            readBytes(int_pop, &int_entry);
            const int_seq = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x20);
            const int_wr = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1AAD);

            try std.testing.expectEqual(int_pop, nat_pop);
            try std.testing.expectEqual(int_len, nat_len);
            try std.testing.expectEqual(int_pop_empty, nat_pop_empty);
            try std.testing.expectEqual(int_seq, nat_seq);
            try std.testing.expectEqual(int_wr, nat_wr);
            try std.testing.expectEqualSlices(u8, &int_entry, &nat_entry);
        }
    }

    // 2. enqueueRemoteActionCommandPacketNative (0x08031B28), dequeueRemoteActionCommandPacketNative (0x08031C98), dequeueExtendedRemoteActionCommandPacketNative (0x08031D84)
    {
        const pkt_addr: u32 = 0x0201_FD00;
        const out_addr: u32 = 0x0201_FE00;

        for ([_]struct { rx_idx: u8, len: u16 }{
            .{ .rx_idx = 0, .len = 0 },
            .{ .rx_idx = 3, .len = 20 },
            .{ .rx_idx = 15, .len = 128 },
        }) |tc| {
            var pkt: [134]u8 = undefined;
            pkt[0] = 0x3F;
            pkt[1] = 1;
            pkt[2] = 0x05;
            pkt[3] = 0x00;
            pkt[4] = @truncate(tc.len);
            pkt[5] = @truncate(tc.len >> 8);
            for (pkt[6..], 0..) |*b, i| b.* = @truncate(0xA0 +% i);

            resetWram();
            const tm = rt.bus_read32(types.addr.turn_mode_ptr);
            rt.bus_write8(tm +% 0x1AAF, tc.rx_idx);
            writeBytes(pkt_addr, &pkt);
            turn.enqueueRemoteActionCommandPacketNative(pkt_addr);
            var nat_slot: [136]u8 = undefined;
            readBytes(tm +% 0x122C +% (@as(u32, tc.rx_idx) *% 136), &nat_slot);
            const nat_tail = rt.bus_read8(tm +% 0x1AAF);

            resetWram();
            rt.bus_write8(tm +% 0x1AAF, tc.rx_idx);
            writeBytes(pkt_addr, &pkt);
            _ = runInterp(0x08031B28, .{ pkt_addr, 0, 0, 0 });
            var int_slot: [136]u8 = undefined;
            readBytes(tm +% 0x122C +% (@as(u32, tc.rx_idx) *% 136), &int_slot);
            const int_tail = rt.bus_read8(tm +% 0x1AAF);

            try std.testing.expectEqual(int_tail, nat_tail);
            try std.testing.expectEqualSlices(u8, &int_slot, &nat_slot);
        }

        // Dequeue cases: 0=empty, 1=self-sender, 2=seq match (20B), 3=stale seq then match (20B), 4=seq match (128B)
        for ([_]u8{ 0, 1, 2, 3, 4 }) |cid| {
            const seedDeq = struct {
                fn f(case_id: u8, p_addr: u32) void {
                    resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0); // local slot = 0
                    rt.bus_write8(tm +% 0x1AAE, 14);
                    rt.bus_write8(tm +% 0x1AAF, 14);
                    rt.bus_write16(tm +% 0x24 +% 2, 7); // expected seq for slot 1 = 7

                    var p: [134]u8 = undefined;
                    for (&p, 0..) |*b, i| b.* = @truncate(0x10 +% i);
                    p[0] = 0x3F;
                    p[4] = if (case_id == 4) 0x80 else 0x14;
                    p[5] = 0;

                    if (case_id == 0) {
                        // empty (tag != 0x3F)
                    } else if (case_id == 1) {
                        p[1] = 0; // self sender
                        writeBytes(p_addr, &p);
                        turn.enqueueRemoteActionCommandPacketNative(p_addr);
                    } else if (case_id == 2 or case_id == 4) {
                        p[1] = 1;
                        p[2] = 7;
                        p[3] = 0;
                        writeBytes(p_addr, &p);
                        turn.enqueueRemoteActionCommandPacketNative(p_addr);
                    } else if (case_id == 3) {
                        // stale seq=5 at idx 14, valid seq=7 at idx 15 (wrap to 0)
                        p[1] = 1;
                        p[2] = 5;
                        p[3] = 0;
                        writeBytes(p_addr, &p);
                        turn.enqueueRemoteActionCommandPacketNative(p_addr);
                        p[2] = 7;
                        p[6] = 0xEE;
                        writeBytes(p_addr, &p);
                        turn.enqueueRemoteActionCommandPacketNative(p_addr);
                    }
                }
            }.f;

            const is_ext = cid == 4;
            seedDeq(cid, pkt_addr);
            const nat_ret = if (is_ext) turn.dequeueExtendedRemoteActionCommandPacketNative(out_addr) else turn.dequeueRemoteActionCommandPacketNative(out_addr);
            var nat_out: [128]u8 = undefined;
            readBytes(out_addr, &nat_out);
            const nat_tm_rx = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1AAE);
            const nat_seq1 = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x26);
            const nat_send_tail = rt.bus_read16(types.addr.link_send_tail_idx);

            seedDeq(cid, pkt_addr);
            const int_ret: i32 = @bitCast(runInterp(if (is_ext) @as(u32, 0x08031D84) else 0x08031C98, .{ out_addr, 0, 0, 0 }));
            var int_out: [128]u8 = undefined;
            readBytes(out_addr, &int_out);
            const int_tm_rx = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1AAE);
            const int_seq1 = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x26);
            const int_send_tail = rt.bus_read16(types.addr.link_send_tail_idx);

            try std.testing.expectEqual(int_ret, nat_ret);
            try std.testing.expectEqual(int_tm_rx, nat_tm_rx);
            try std.testing.expectEqual(int_seq1, nat_seq1);
            try std.testing.expectEqual(int_send_tail, nat_send_tail);
            try std.testing.expectEqualSlices(u8, &int_out, &nat_out);
        }
    }

    // 3. Link mode transitions: 0x08031880, 0x080318F8, 0x08031964, 0x080319D4, 0x08031A58
    {
        for ([_]u32{ 0x08031880, 0x080318F8, 0x08031964, 0x080319D4, 0x08031A58 }) |fn_addr| {
            const seedMode = struct {
                fn f() void {
                    resetWram();
                    resetSioIo();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 1, 9);
                    rt.bus_write16(tm +% 4, 9);
                    rt.bus_write32(types.addr.link_sio_status, 5); // skip echo poll loop
                    rt.bus_write16(types.addr.link_send_head_idx, 17);
                    rt.bus_write16(types.addr.link_send_tail_idx, 3);
                    for (0..4) |i| {
                        rt.bus_write16(types.addr.link_recv_read_idx +% (@as(u32, @intCast(i)) << 1), @intCast(10 + i));
                    }
                    rt.bus_write8(0x0300_4448, 0x55);
                    rt.bus_write8(types.addr.link_player_ready_mask, 0x0F);
                    rt.bus_write8(types.addr.link_player_ack_mask, 0x0F);
                    rt.bus_write16(rt.bus_read32(types.addr.link_ring_buf_ptr) +% 0x212, 0x1234);
                }
            }.f;

            seedMode();
            switch (fn_addr) {
                0x08031880 => turn.enterLinkBattleInputModeNative(),
                0x080318F8 => turn.enterLinkLobbyHostWaitModeNative(),
                0x08031964 => turn.enterLinkLobbyClientWaitModeNative(),
                0x080319D4 => turn.enterLinkResumeSyncModeNative(),
                0x08031A58 => turn.exitLinkModeAndClearFlagsNative(),
                else => unreachable,
            }
            var nat_tm: [0x20]u8 = undefined;
            readBytes(rt.bus_read32(types.addr.turn_mode_ptr), &nat_tm);
            var nat_timer: [16]u8 = undefined;
            readBytes(types.addr.link_sio_timer_state, &nat_timer);
            const nat_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var nat_rwr: [8]u8 = undefined;
            readBytes(types.addr.link_recv_write_idx, &nat_rwr);
            const nat_flags = [3]u8{
                rt.bus_read8(0x0300_4448),
                rt.bus_read8(types.addr.link_player_ready_mask),
                rt.bus_read8(types.addr.link_player_ack_mask),
            };
            const nat_212 = rt.bus_read16(rt.bus_read32(types.addr.link_ring_buf_ptr) +% 0x212);

            seedMode();
            _ = runInterp(fn_addr, .{ 0, 0, 0, 0 });
            var int_tm: [0x20]u8 = undefined;
            readBytes(rt.bus_read32(types.addr.turn_mode_ptr), &int_tm);
            var int_timer: [16]u8 = undefined;
            readBytes(types.addr.link_sio_timer_state, &int_timer);
            const int_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var int_rwr: [8]u8 = undefined;
            readBytes(types.addr.link_recv_write_idx, &int_rwr);
            const int_flags = [3]u8{
                rt.bus_read8(0x0300_4448),
                rt.bus_read8(types.addr.link_player_ready_mask),
                rt.bus_read8(types.addr.link_player_ack_mask),
            };
            const int_212 = rt.bus_read16(rt.bus_read32(types.addr.link_ring_buf_ptr) +% 0x212);

            try std.testing.expectEqualSlices(u8, &int_tm, &nat_tm);
            try std.testing.expectEqualSlices(u8, &int_timer, &nat_timer);
            try std.testing.expectEqual(int_tail, nat_tail);
            try std.testing.expectEqualSlices(u8, &int_rwr, &nat_rwr);
            try std.testing.expectEqualSlices(u8, &int_flags, &nat_flags);
            try std.testing.expectEqual(int_212, nat_212);
        }
    }
}

test "oracle 9I.4-b2: link abort/validity, result summary, army snapshots & save sync/commit" {
    // 1. pollLinkSlotValidityNative (0x08031F38) & stepLinkAbortCheckProcNative (0x08031EE8)
    {
        for ([_]struct { phase: u32, siocnt: u16, active: u32 }{
            .{ .phase = 0, .siocnt = 0, .active = 0 },
            .{ .phase = 1, .siocnt = 0x0020, .active = 1 },
        }) |tc| {
            const seedAbort = struct {
                fn f(c: @TypeOf(tc)) void {
                    resetWram();
                    rt.bus_write32(types.addr.link_sio_phase, c.phase);
                    rt.bus_write32(types.addr.link_sio_active_flag, c.active);
                    rt.bus_write16(types.addr.reg_siocnt, c.siocnt);
                    rt.bus_write32(types.addr.link_sio_status, 5); // skip echo poll
                    rt.bus_write8(types.addr.active_proc_idx, 1);
                    rt.bus_write16(types.addr.proc_table +% types.proc_slot_stride +% 0x12, 1);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 0x1E, 9);
                    rt.bus_write16(tm +% 4, 2);
                }
            }.f;

            seedAbort(tc);
            const nat_valid = turn.pollLinkSlotValidityNative();
            const nat_slot = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 6);

            seedAbort(tc);
            const int_valid = runInterp(0x08031F38, .{ 0, 0, 0, 0 }) != 0;
            const int_slot = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 6);
            try std.testing.expectEqual(int_valid, nat_valid);
            try std.testing.expectEqual(int_slot, nat_slot);

            seedAbort(tc);
            turn.stepLinkAbortCheckProcNative();
            const nat_p4 = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            const nat_32 = rt.bus_read8(types.addr.battle_ui_state +% 0x32);
            const nat_proc = rt.bus_read16(types.addr.proc_table +% types.proc_slot_stride +% 0x12);

            seedAbort(tc);
            _ = runInterp(0x08031EE8, .{ 0, 0, 0, 0 });
            const int_p4 = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            const int_32 = rt.bus_read8(types.addr.battle_ui_state +% 0x32);
            const int_proc = rt.bus_read16(types.addr.proc_table +% types.proc_slot_stride +% 0x12);
            try std.testing.expectEqual(int_p4, nat_p4);
            try std.testing.expectEqual(int_32, nat_32);
            try std.testing.expectEqual(int_proc, nat_proc);
        }
    }

    // 2. sendLinkResultSummaryPacketNative (0x08031FA0), populateArmyAliveTableFromLinkNative (0x08032000), snapshotConnectedArmiesForBattleNative (0x08032054)
    {
        for ([_]u8{ 0, 15, 16 }) |tick| {
            resetWram();
            const tm = rt.bus_read32(types.addr.turn_mode_ptr);
            rt.bus_write8(tm +% 0, 2);
            rt.bus_write8(tm +% 6, 1);
            rt.bus_write8(tm +% 0x1E, tick);
            for (0..12) |i| rt.bus_write8(types.addr.result_summary_buf +% @as(u32, @intCast(i)), @truncate(0x50 + i));
            turn.sendLinkResultSummaryPacketNative();
            const nat_tick = rt.bus_read8(tm +% 0x1E);
            const nat_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var nat_ring: [64]u8 = undefined;
            readBytes(types.addr.link_send_ring_buf, &nat_ring);

            resetWram();
            rt.bus_write8(tm +% 0, 2);
            rt.bus_write8(tm +% 6, 1);
            rt.bus_write8(tm +% 0x1E, tick);
            for (0..12) |i| rt.bus_write8(types.addr.result_summary_buf +% @as(u32, @intCast(i)), @truncate(0x50 + i));
            _ = runInterp(0x08031FA0, .{ 0, 0, 0, 0 });
            const int_tick = rt.bus_read8(tm +% 0x1E);
            const int_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var int_ring: [64]u8 = undefined;
            readBytes(types.addr.link_send_ring_buf, &int_ring);

            try std.testing.expectEqual(int_tick, nat_tick);
            try std.testing.expectEqual(int_tail, nat_tail);
            try std.testing.expectEqualSlices(u8, &int_ring, &nat_ring);
        }

        for ([_]struct { mask: u8, slot: u8 }{
            .{ .mask = 0x05, .slot = 0 },
            .{ .mask = 0x0F, .slot = 2 },
        }) |tc| {
            resetWram();
            const tm = rt.bus_read32(types.addr.turn_mode_ptr);
            rt.bus_write8(tm +% 9, tc.mask);
            rt.bus_write8(tm +% 6, tc.slot);
            rt.bus_write32(types.addr.frame_gate_mask, 0x1234_5678);
            turn.populateArmyAliveTableFromLinkNative();
            turn.snapshotConnectedArmiesForBattleNative();
            var nat_alive: [8]u8 = undefined;
            readBytes(types.addr.army_alive_table, &nat_alive);
            const nat_bui = rt.bus_read8(types.addr.battle_ui_state +% 0x39 +% tc.slot);
            var nat_snap: [8]u8 = undefined;
            readBytes(tm +% 0x1AB0, &nat_snap);

            resetWram();
            rt.bus_write8(tm +% 9, tc.mask);
            rt.bus_write8(tm +% 6, tc.slot);
            rt.bus_write32(types.addr.frame_gate_mask, 0x1234_5678);
            _ = runInterp(0x08032000, .{ 0, 0, 0, 0 });
            _ = runInterp(0x08032054, .{ 0, 0, 0, 0 });
            var int_alive: [8]u8 = undefined;
            readBytes(types.addr.army_alive_table, &int_alive);
            const int_bui = rt.bus_read8(types.addr.battle_ui_state +% 0x39 +% tc.slot);
            var int_snap: [8]u8 = undefined;
            readBytes(tm +% 0x1AB0, &int_snap);

            try std.testing.expectEqualSlices(u8, &int_alive, &nat_alive);
            try std.testing.expectEqual(int_bui, nat_bui);
            try std.testing.expectEqualSlices(u8, &int_snap, &nat_snap);
        }
    }

    // 3. packLocalSaveFlagsAndRecordsNative (0x08032D68), syncLinkLobbyStage2HostAckNative (0x08032EDC), syncLinkLobbyClientAckNative (0x08032F50), commitLinkLobbySaveFlagsAndRecordsNative (0x08032FC8)
    {
        const seedSave = struct {
            fn f() void {
                resetWram();
                for (0..32) |i| rt.bus_write8(types.addr.save_flags +% @as(u32, @intCast(i)), @truncate(0x20 + i));
                // Slot 0: active (record+0x15 != 0xFF); Slot 1: empty (record+0x15 == 0xFF); Slot 2: active
                for (0..3) |s| {
                    const base = types.addr.save_records +% (@as(u32, @intCast(s)) << 5);
                    for (0..32) |i| rt.bus_write8(base +% @as(u32, @intCast(i)), @truncate(0x60 + s * 16 + i));
                    rt.bus_write8(base +% 0x14, 0);
                    if (s == 1) rt.bus_write8(base +% 0x15, 0xFF);
                }
                // Fill destination with sentinel to verify 17-byte zeroing & exact copies
                for (0..0x100) |i| rt.bus_write8(types.addr.link_lobby_save_buf +% @as(u32, @intCast(i)), 0xAA);
            }
        }.f;

        seedSave();
        turn.packLocalSaveFlagsAndRecordsNative();
        var nat_buf: [0x100]u8 = undefined;
        readBytes(types.addr.link_lobby_save_buf, &nat_buf);

        seedSave();
        _ = runInterp(0x08032D68, .{ 0, 0, 0, 0 });
        var int_buf: [0x100]u8 = undefined;
        readBytes(types.addr.link_lobby_save_buf, &int_buf);
        try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);

        for ([_]u8{ 0, 1 }) |tm0| {
            const seedCommit = struct {
                fn f(m0: u8) void {
                    resetWram();
                    rt.bus_write8(rt.bus_read32(types.addr.turn_mode_ptr), m0);
                    for (0..0x200) |i| rt.bus_write8(types.addr.link_merged_save_buf +% @as(u32, @intCast(i)), @truncate(0x41 +% i));
                }
            }.f;

            seedCommit(tm0);
            turn.commitLinkLobbySaveFlagsAndRecordsNative();
            var nat_sf: [32]u8 = undefined;
            readBytes(types.addr.save_flags, &nat_sf);
            var nat_sr: [12 * 32]u8 = undefined;
            readBytes(types.addr.save_records, &nat_sr);

            seedCommit(tm0);
            _ = runInterp(0x08032FC8, .{ 0, 0, 0, 0 });
            var int_sf: [32]u8 = undefined;
            readBytes(types.addr.save_flags, &int_sf);
            var int_sr: [12 * 32]u8 = undefined;
            readBytes(types.addr.save_records, &int_sr);

            try std.testing.expectEqualSlices(u8, &int_sf, &nat_sf);
            try std.testing.expectEqualSlices(u8, &int_sr, &nat_sr);
        }

        for ([_]struct { frame: u32, conn: u8, mask: u8 }{
            .{ .frame = 0x10, .conn = 0x03, .mask = 0x01 },
            .{ .frame = 0x10, .conn = 0x03, .mask = 0x03 },
            .{ .frame = 0x13, .conn = 0x03, .mask = 0x03 },
        }) |tc| {
            const seedSync = struct {
                fn f(c: @TypeOf(tc)) void {
                    resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 9, c.conn);
                    rt.bus_write32(types.addr.frame_gate_mask, c.frame);
                    rt.bus_write8(types.addr.link_player_ack_mask, c.mask);
                    rt.bus_write8(types.addr.link_player_ready_mask, c.mask);
                    rt.bus_write16(types.addr.link_send_head_idx, 9);
                }
            }.f;

            seedSync(tc);
            const nat_h = turn.syncLinkLobbyStage2HostAckNative();
            const nat_c = turn.syncLinkLobbyClientAckNative();
            const nat_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            const nat_ov2 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr) +% 2);

            seedSync(tc);
            const int_h = runInterp(0x08032EDC, .{ 0, 0, 0, 0 }) != 0;
            const int_c = runInterp(0x08032F50, .{ 0, 0, 0, 0 }) != 0;
            const int_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            const int_ov2 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr) +% 2);

            try std.testing.expectEqual(int_h, nat_h);
            try std.testing.expectEqual(int_c, nat_c);
            try std.testing.expectEqual(int_tail, nat_tail);
            try std.testing.expectEqual(int_ov2, nat_ov2);
        }
    }
}

test "oracle 9I.4-b2: lobby UI, checkerboard BG, status icons, overlay stage & handshake proc" {
    // 1. initLinkLobbyCheckerboardBgNative (0x08032130)
    {
        resetWram();
        turn_init_bg: {
            ui.initLinkLobbyCheckerboardBgNative(8);
            break :turn_init_bg;
        }
        var nat_bg: [2048]u8 = undefined;
        readBytes(types.addr.ai_map_overlay_buf, &nat_bg);

        resetWram();
        _ = runInterp(0x08032130, .{ 8, 0, 0, 0 });
        var int_bg: [2048]u8 = undefined;
        readBytes(types.addr.ai_map_overlay_buf, &int_bg);
        try std.testing.expectEqualSlices(u8, &int_bg, &nat_bg);
    }

    // 2. switchTurnOverlayStageNative (0x08032B34), resetLinkLobbyPlayersAndStage3Native (0x08032E78), stepLinkCancelWaitProcNative (0x08032988)
    {
        for ([_]struct { cur: u16, next: u16, param: u16 }{
            .{ .cur = 2, .next = 2, .param = 5 },
            .{ .cur = 0, .next = 1, .param = 2 },
        }) |tc| {
            resetWram();
            const nat_ret = turn.switchTurnOverlayStageNative(tc.cur, tc.next, tc.param);
            var nat_tile: [0x100]u8 = undefined;
            readBytes(types.addr.bg2_reach_tilemap_buf, &nat_tile);
            var nat_anim: [0x80]u8 = undefined;
            readBytes(types.addr.anim_pool, &nat_anim);

            resetWram();
            const int_ret: u16 = @truncate(runInterp(0x08032B34, .{ tc.cur, tc.next, tc.param, 0 }));
            var int_tile: [0x100]u8 = undefined;
            readBytes(types.addr.bg2_reach_tilemap_buf, &int_tile);
            var int_anim: [0x80]u8 = undefined;
            readBytes(types.addr.anim_pool, &int_anim);

            try std.testing.expectEqual(int_ret, nat_ret);
            try std.testing.expectEqualSlices(u8, &int_tile, &nat_tile);
            try std.testing.expectEqualSlices(u8, &int_anim, &nat_anim);
        }

        // resetLinkLobbyPlayersAndStage3Native (0x08032E78)
        {
            const seedReset = struct {
                fn f() void {
                    resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 9, 0x05);
                    for (0..4) |i| {
                        rt.bus_write8(tm +% 0xA +% @as(u32, @intCast(i)), 5);
                        rt.bus_write8(types.addr.link_player_ready_counts +% @as(u32, @intCast(i)), 9);
                    }
                    rt.bus_write8(types.addr.save_records +% 0x15, 0xFF);
                    rt.bus_write8(types.addr.save_records +% 32 +% 0x15, 0xFF);
                    rt.bus_write8(types.addr.save_records +% 64 +% 0x15, 0xFF);
                    rt.bus_write16(rt.bus_read32(types.addr.map_overlay_ptr), 1);
                }
            }.f;

            seedReset();
            turn.resetLinkLobbyPlayersAndStage3Native();
            const nat_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));
            var nat_tm_a: [4]u8 = undefined;
            readBytes(rt.bus_read32(types.addr.turn_mode_ptr) +% 0xA, &nat_tm_a);

            seedReset();
            _ = runInterp(0x08032E78, .{ 0, 0, 0, 0 });
            const int_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));
            var int_tm_a: [4]u8 = undefined;
            readBytes(rt.bus_read32(types.addr.turn_mode_ptr) +% 0xA, &int_tm_a);

            try std.testing.expectEqual(int_ov, nat_ov);
            try std.testing.expectEqualSlices(u8, &int_tm_a, &nat_tm_a);
        }

        // stepLinkCancelWaitProcNative (0x08032988)
        for ([_]u16{ 0, 2 }) |keys| {
            const ai_input_buf: u32 = 0x0201_FE00;
            const seedCancel = struct {
                fn f(k: u16, buf: u32) void {
                    resetWram();
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, buf);
                    rt.bus_write16(buf +% 4, k);
                    rt.bus_write8(types.addr.active_proc_idx, 1);
                    rt.bus_write16(types.addr.proc_table +% types.proc_slot_stride +% 0x12, 1);
                    rt.bus_write16(rt.bus_read32(types.addr.map_overlay_ptr), 2);
                }
            }.f;

            seedCancel(keys, ai_input_buf);
            turn.stepLinkCancelWaitProcNative();
            const nat_flag = rt.bus_read16(types.addr.co_power_proc_flag_31f4);
            const nat_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));

            seedCancel(keys, ai_input_buf);
            _ = runInterp(0x08032988, .{ 0, 0, 0, 0 });
            const int_flag = rt.bus_read16(types.addr.co_power_proc_flag_31f4);
            const int_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));

            try std.testing.expectEqual(int_flag, nat_flag);
            try std.testing.expectEqual(int_ov, nat_ov);
        }
    }

    // 3. drawLinkSyncDebugCountersNative (0x08031E70), drawLinkLobbyPlayerStatusIconsNative (0x080329F8), stepLinkLobbyStatusUiProcNative (0x0803269C)
    {
        resetWram();
        rt.bus_write16(0x0300_6724, 0x4770); // bx lr stub for hw.func_0801B888
        const tm = rt.bus_read32(types.addr.turn_mode_ptr);
        for (0..4) |i| rt.bus_write8(tm +% 0x16 +% @as(u32, @intCast(i)), @truncate(10 + i * 7));
        rt.bus_write8(tm +% 0x1B, 42);
        ui.drawLinkSyncDebugCountersNative();
        var nat_oam: [64]u8 = undefined;
        readBytes(types.addr.oam_queue, &nat_oam);

        resetWram();
        rt.bus_write16(0x0300_6724, 0x4770);
        for (0..4) |i| rt.bus_write8(tm +% 0x16 +% @as(u32, @intCast(i)), @truncate(10 + i * 7));
        rt.bus_write8(tm +% 0x1B, 42);
        _ = runInterp(0x08031E70, .{ 0, 0, 0, 0 });
        var int_oam: [64]u8 = undefined;
        readBytes(types.addr.oam_queue, &int_oam);
        try std.testing.expectEqualSlices(u8, &int_oam, &nat_oam);

        for ([_]i16{ 2, 0, 1 }) |mode| {
            const seedIcons = struct {
                fn f() void {
                    resetWram();
                    rt.bus_write8(0x0300_2F80, 1);
                    const t = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(t +% 9, 0x05);
                    rt.bus_write8(t +% 0xA, 2); // <= 4 icon
                    rt.bus_write8(t +% 0xB, 5); // > 4 name
                    rt.bus_write8(t +% 0xC, 5); // > 4 name
                    rt.bus_write8(t +% 0xD, 0);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 0, 1);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 2, 0);
                    for (0..4) |s| {
                        rt.bus_write8(types.addr.link_lobby_player_names +% (@as(u32, @intCast(s)) *% 13), 'A');
                    }
                }
            }.f;

            seedIcons();
            ui.drawLinkLobbyPlayerStatusIconsNative(mode);
            var nat_tile: [0x200]u8 = undefined;
            readBytes(types.addr.bg2_reach_tilemap_buf, &nat_tile);

            seedIcons();
            _ = runInterp(0x080329F8, .{ @bitCast(@as(i32, mode)), 0, 0, 0 });
            var int_tile: [0x200]u8 = undefined;
            readBytes(types.addr.bg2_reach_tilemap_buf, &int_tile);
            try std.testing.expectEqualSlices(u8, &int_tile, &nat_tile);
        }

        // stepLinkLobbyStatusUiProcNative (0x0803269C) across overlay modes 3, 1, 0 and statuses 0..5
        for ([_]struct { ov_mode: u16, tm0: u8, y: u16 }{
            .{ .ov_mode = 3, .tm0 = 1, .y = 0x10 },
            .{ .ov_mode = 1, .tm0 = 2, .y = 0x20 },
            .{ .ov_mode = 0, .tm0 = 1, .y = 0x80 },
        }) |tc| {
            const proc_addr: u32 = types.addr.proc_table;
            const seedUiProc = struct {
                fn f(c: @TypeOf(tc), p: u32) void {
                    resetWram();
                    rt.bus_write16(0x0300_6724, 0x4770);
                    rt.bus_write16(p +% 0x1C, c.y);
                    rt.bus_write32(types.addr.frame_gate_mask, 8);
                    rt.bus_write16(rt.bus_read32(types.addr.map_overlay_ptr) +% 2, c.ov_mode);
                    const t = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(t +% 0, c.tm0);
                    rt.bus_write8(t +% 6, 0);
                    rt.bus_write8(t +% 9, 0x0F);
                    rt.bus_write8(t +% 0xA, 0);
                    rt.bus_write8(t +% 0xB, 1);
                    rt.bus_write8(t +% 0xC, 3);
                    rt.bus_write8(t +% 0xD, 4);
                    @memset(@as([*]u8, @ptrCast(&rt.vram.?[0x10000]))[0..0x2000], 0);
                    @memset(@as([*]u8, @ptrCast(&rt.palette.?[0]))[0..0x400], 0);
                }
            }.f;

            seedUiProc(tc, proc_addr);
            ui.stepLinkLobbyStatusUiProcNative(proc_addr);
            const nat_y = rt.bus_read16(proc_addr +% 0x1C);
            var nat_pal: [512]u8 = undefined;
            readBytes(types.addr.palette_shadow_buf +% 0x200, &nat_pal);

            seedUiProc(tc, proc_addr);
            _ = runInterp(0x0803269C, .{ proc_addr, 0, 0, 0 });
            const int_y = rt.bus_read16(proc_addr +% 0x1C);
            var int_pal: [512]u8 = undefined;
            readBytes(types.addr.palette_shadow_buf +% 0x200, &int_pal);

            try std.testing.expectEqual(int_y, nat_y);
            try std.testing.expectEqualSlices(u8, &int_pal, &nat_pal);
        }

        // initLinkLobbyUiScreenNative (0x080322EC)
        {
            const seedUiScreen = struct {
                fn f() void {
                    resetWram();
                    const t = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(t +% 6, 1);
                    @memset(@as([*]u8, @ptrCast(&rt.vram.?[0]))[0..0x18000], 0);
                    @memset(@as([*]u8, @ptrCast(&rt.palette.?[0]))[0..0x400], 0);
                }
            }.f;

            seedUiScreen();
            ui.initLinkLobbyUiScreenNative();
            const nat_tm1e = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1E);
            const nat_ov0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));
            var nat_pal: [512]u8 = undefined;
            readBytes(types.addr.palette_shadow_buf, &nat_pal);
            var nat_bg: [512]u8 = undefined;
            readBytes(types.addr.link_lobby_bg_overlay_buf, &nat_bg);

            seedUiScreen();
            _ = runInterp(0x080322EC, .{ 0, 0, 0, 0 });
            const int_tm1e = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1E);
            const int_ov0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));
            var int_pal: [512]u8 = undefined;
            readBytes(types.addr.palette_shadow_buf, &int_pal);
            var int_bg: [512]u8 = undefined;
            readBytes(types.addr.link_lobby_bg_overlay_buf, &int_bg);

            try std.testing.expectEqual(int_tm1e, nat_tm1e);
            try std.testing.expectEqual(int_ov0, nat_ov0);
            try std.testing.expectEqualSlices(u8, &int_pal, &nat_pal);
            try std.testing.expectEqualSlices(u8, &int_bg, &nat_bg);
        }
    }

    // 4. stepLinkLobbyHandshakeProcNative (0x08032B98)
    {
        const ai_input_buf: u32 = 0x0201_FE00;
        for ([_]u8{ 0, 1, 2, 3 }) |cid| {
            const seedHs = struct {
                fn f(case_id: u8, buf: u32) void {
                    resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, buf);
                    rt.bus_write8(types.addr.active_proc_idx, 1);
                    rt.bus_write16(types.addr.proc_table +% types.proc_slot_stride +% 0x12, 1);
                    rt.bus_write16(rt.bus_read32(types.addr.map_overlay_ptr), 0);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 8, 0x03);
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write8(tm +% 0xA, 5);
                    rt.bus_write8(tm +% 0xB, 5);
                    if (case_id == 0) {
                        rt.bus_write8(tm +% 9, 0x01); // countConnectedLinkPlayers == 1 -> stage 1
                    } else if (case_id == 1) {
                        rt.bus_write8(tm +% 0x1F, 11); // watchdog fails -> phase 7 & clear proc
                    } else if (case_id == 2) {
                        rt.bus_write16(buf +% 4, 1); // host A pressed -> sends 0xFF packet & phase 6
                    } else if (case_id == 3) {
                        rt.bus_write8(tm +% 6, 1); // client slot 1 receives 0xFF packet
                        rt.bus_write16(tm +% 0x24, 0);
                        const pkt_addr: u32 = 0x0201_FD00;
                        rt.bus_write8(pkt_addr, 0x3F);
                        rt.bus_write8(pkt_addr +% 1, 0);
                        rt.bus_write16(pkt_addr +% 2, 0);
                        rt.bus_write16(pkt_addr +% 4, 20);
                        rt.bus_write8(pkt_addr +% 6, 0xFF);
                        turn.enqueueRemoteActionCommandPacketNative(pkt_addr);
                    }
                }
            }.f;

            seedHs(cid, ai_input_buf);
            turn.stepLinkLobbyHandshakeProcNative();
            const nat_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));
            const nat_p4 = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            const nat_proc = rt.bus_read16(types.addr.proc_table +% types.proc_slot_stride +% 0x12);

            seedHs(cid, ai_input_buf);
            _ = runInterp(0x08032B98, .{ 0, 0, 0, 0 });
            const int_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));
            const int_p4 = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            const int_proc = rt.bus_read16(types.addr.proc_table +% types.proc_slot_stride +% 0x12);

            try std.testing.expectEqual(int_ov, nat_ov);
            try std.testing.expectEqual(int_p4, nat_p4);
            try std.testing.expectEqual(int_proc, nat_proc);
        }
    }
}

test "oracle 9I.4-u1: link lobby UI, slide, fade, and cursor procs vs interpreter" {
    ensureInit();

    // 1. ui.copyFixed16NullTerminatedNative (0x08033094)
    {
        const cases = [_][]const u8{
            "ANDY",
            "0123456789ABCDEF",
            "",
        };
        const src_addr: u32 = 0x0201_FC00;
        const dst_addr: u32 = 0x0201_FC40;
        for (cases) |txt| {
            const seed = struct {
                fn f(s_addr: u32, d_addr: u32, bytes: []const u8) void {
                    resetWram();
                    var i: u32 = 0;
                    while (i < 24) : (i += 1) {
                        rt.bus_write8(s_addr +% i, 0);
                        rt.bus_write8(d_addr +% i, 0xAA);
                    }
                    for (bytes, 0..) |b, idx| {
                        rt.bus_write8(s_addr +% @as(u32, @intCast(idx)), b);
                    }
                }
            }.f;

            seed(src_addr, dst_addr, txt);
            ui.copyFixed16NullTerminatedNative(dst_addr, src_addr);
            var nat_out: [16]u8 = undefined;
            for (0..16) |k| nat_out[k] = rt.bus_read8(dst_addr +% @as(u32, @intCast(k)));

            seed(src_addr, dst_addr, txt);
            _ = runInterp(0x08033094, .{ dst_addr, src_addr, 0, 0 });
            var int_out: [16]u8 = undefined;
            for (0..16) |k| int_out[k] = rt.bus_read8(dst_addr +% @as(u32, @intCast(k)));

            try std.testing.expectEqualSlices(u8, &int_out, &nat_out);
        }
    }

    // 2. turn.tickLinkLobbyReadyProcNative (0x080330AC)
    {
        for ([_]u8{ 0, 1, 2 }) |cid| {
            const seed = struct {
                fn f(case_id: u8) void {
                    resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, if (case_id == 0) 0 else 1);
                    rt.bus_write8(tm +% 8, 0x03);
                    rt.bus_write8(tm +% 9, if (case_id == 1) 0x01 else 0x03);
                    rt.bus_write8(tm +% 0x1E, if (case_id == 2) 0x03 else 0x01);
                    rt.bus_write8(tm +% 0x1F, 0);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 0, 1);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 1, if (case_id == 2) 1 else 0);
                }
            }.f;

            seed(cid);
            const nat_ret = turn.tickLinkLobbyReadyProcNative();
            const tm_n = rt.bus_read32(types.addr.turn_mode_ptr);
            var nat_tm: [0x28]u8 = undefined;
            for (0..0x28) |k| nat_tm[k] = rt.bus_read8(tm_n +% @as(u32, @intCast(k)));

            seed(cid);
            const int_ret = @as(u8, @truncate(runInterp(0x080330AC, .{ 0, 0, 0, 0 })));
            const tm_i = rt.bus_read32(types.addr.turn_mode_ptr);
            var int_tm: [0x28]u8 = undefined;
            for (0..0x28) |k| int_tm[k] = rt.bus_read8(tm_i +% @as(u32, @intCast(k)));

            try std.testing.expectEqual(int_ret, nat_ret);
            try std.testing.expectEqualSlices(u8, &int_tm, &nat_tm);
        }
    }

    // 3. ui.tickLinkPaletteFadeOutProcNative (0x080333D0) & ui.tickLinkPaletteFadeStepProcNative (0x08033420)
    {
        for ([_]u16{ 0, 1, 2 }) |step| {
            const seed = struct {
                fn f(s: u16) void {
                    resetWram();
                    const p = types.addr.proc_table +% types.proc_slot_stride;
                    rt.bus_write8(types.addr.active_proc_idx, 1);
                    rt.bus_write16(p +% 0x12, 1);
                    rt.bus_write16(p +% 0x1C, s);
                    rt.bus_write32(types.addr.frame_gate_mask, 0);
                    rt.bus_write32(types.addr.palette_shadow_buf, 0x7FFF_1234);
                }
            }.f;

            const proc_ptr = types.addr.proc_table +% types.proc_slot_stride;
            seed(step);
            ui.tickLinkPaletteFadeOutProcNative(proc_ptr);
            const nat_s1c = rt.bus_read16(proc_ptr +% 0x1C);
            const nat_s12 = rt.bus_read16(proc_ptr +% 0x12);
            const nat_pal = rt.bus_read32(types.addr.palette_shadow_buf);

            seed(step);
            _ = runInterp(0x080333D0, .{ proc_ptr, 0, 0, 0 });
            const int_s1c = rt.bus_read16(proc_ptr +% 0x1C);
            const int_s12 = rt.bus_read16(proc_ptr +% 0x12);
            const int_pal = rt.bus_read32(types.addr.palette_shadow_buf);

            try std.testing.expectEqual(int_s1c, nat_s1c);
            try std.testing.expectEqual(int_s12, nat_s12);
            try std.testing.expectEqual(int_pal, nat_pal);
        }

        for ([_]u16{ 0, 1, 5 }) |step| {
            const seed = struct {
                fn f(s: u16) void {
                    resetWram();
                    const p = types.addr.proc_table +% types.proc_slot_stride;
                    rt.bus_write8(types.addr.active_proc_idx, 1);
                    rt.bus_write16(p +% 0x12, 1);
                    rt.bus_write16(p +% 0x1E, s);
                    rt.bus_write32(types.addr.palette_shadow_buf, 0x5A5A_2108);
                }
            }.f;

            const proc_ptr = types.addr.proc_table +% types.proc_slot_stride;
            seed(step);
            ui.tickLinkPaletteFadeStepProcNative(proc_ptr);
            const nat_s1e = rt.bus_read16(proc_ptr +% 0x1E);
            const nat_s12 = rt.bus_read16(proc_ptr +% 0x12);
            const nat_pal = rt.bus_read32(types.addr.palette_shadow_buf);

            seed(step);
            _ = runInterp(0x08033420, .{ proc_ptr, 0, 0, 0 });
            const int_s1e = rt.bus_read16(proc_ptr +% 0x1E);
            const int_s12 = rt.bus_read16(proc_ptr +% 0x12);
            const int_pal = rt.bus_read32(types.addr.palette_shadow_buf);

            try std.testing.expectEqual(int_s1e, nat_s1e);
            try std.testing.expectEqual(int_s12, nat_s12);
            try std.testing.expectEqual(int_pal, nat_pal);
        }
    }

    // 4. turn.countReadyLinkPlayersProcNative (0x08033510) & turn.resetLinkTurnSessionIfState7ProcNative (0x0803365C)
    {
        for ([_]u8{ 0, 1, 2 }) |cid| {
            const seed = struct {
                fn f(case_id: u8) void {
                    resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, if (case_id == 0) 0 else 1);
                    rt.bus_write8(tm +% 8, 0x0F);
                    rt.bus_write8(tm +% 9, if (case_id == 1) 0x07 else 0x0F);
                    rt.bus_write8(tm +% 0x1E, if (case_id == 2) 0x0F else 0x03);
                }
            }.f;

            seed(cid);
            turn.countReadyLinkPlayersProcNative();
            const tm_n = rt.bus_read32(types.addr.turn_mode_ptr);
            var nat_tm: [0x28]u8 = undefined;
            for (0..0x28) |k| nat_tm[k] = rt.bus_read8(tm_n +% @as(u32, @intCast(k)));

            seed(cid);
            _ = runInterp(0x08033510, .{ 0, 0, 0, 0 });
            const tm_i = rt.bus_read32(types.addr.turn_mode_ptr);
            var int_tm: [0x28]u8 = undefined;
            for (0..0x28) |k| int_tm[k] = rt.bus_read8(tm_i +% @as(u32, @intCast(k)));

            try std.testing.expectEqualSlices(u8, &int_tm, &nat_tm);
        }

        for ([_]u16{ 4, 7 }) |st| {
            const seed = struct {
                fn f(s: u16) void {
                    resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write16(tm +% 4, s);
                    rt.bus_write8(tm +% 6, 1);
                    rt.bus_write8(tm +% 0x1E, 0x0F);
                    rt.bus_write8(tm +% 0x1F, 5);
                }
            }.f;

            seed(st);
            turn.resetLinkTurnSessionIfState7ProcNative();
            const tm_n = rt.bus_read32(types.addr.turn_mode_ptr);
            var nat_tm: [0x28]u8 = undefined;
            for (0..0x28) |k| nat_tm[k] = rt.bus_read8(tm_n +% @as(u32, @intCast(k)));

            seed(st);
            _ = runInterp(0x0803365C, .{ 0, 0, 0, 0 });
            const tm_i = rt.bus_read32(types.addr.turn_mode_ptr);
            var int_tm: [0x28]u8 = undefined;
            for (0..0x28) |k| int_tm[k] = rt.bus_read8(tm_i +% @as(u32, @intCast(k)));

            try std.testing.expectEqualSlices(u8, &int_tm, &nat_tm);
        }
    }

    // 5. turn.handleLinkSelectInputProcNative (0x0803375C), stepLinkLobbySlotCursorNative (0x080337A8),
    //    initLinkLobbySlotSelectionProcNative (0x08033878), updateLinkConfirmStateProcNative (0x08033A28)
    {
        const input_buf: u32 = 0x0201_FC80;
        for ([_]u16{ 0x0040, 0x0080, 0x0001, 0x0002 }) |btn| {
            const seed = struct {
                fn f(b: u16, ibuf: u32) void {
                    resetWram();
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                    rt.bus_write16(ibuf +% 4, b);
                    rt.bus_write16(ibuf +% 8, b);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 0, 1);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 1, 1);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 2, 0);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 3, 1);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write16(ov +% 4, 0);
                    rt.bus_write16(ov +% 6, 0);
                    rt.bus_write8(ov +% 0xA, 0);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 8, 0x0F);
                    rt.bus_write8(tm +% 9, 0x0F);
                }
            }.f;

            seed(btn, input_buf);
            turn.stepLinkLobbySlotCursorNative();
            const ov_n = rt.bus_read32(types.addr.map_overlay_ptr);
            const nat_slot = rt.bus_read16(ov_n +% 4);
            const nat_prev = rt.bus_read16(ov_n +% 6);
            const nat_par = rt.bus_read8(ov_n +% 0xA);

            seed(btn, input_buf);
            _ = runInterp(0x080337A8, .{ 0, 0, 0, 0 });
            const ov_i = rt.bus_read32(types.addr.map_overlay_ptr);
            const int_slot = rt.bus_read16(ov_i +% 4);
            const int_prev = rt.bus_read16(ov_i +% 6);
            const int_par = rt.bus_read8(ov_i +% 0xA);
            try std.testing.expectEqual(int_slot, nat_slot);
            try std.testing.expectEqual(int_prev, nat_prev);
            try std.testing.expectEqual(int_par, nat_par);

            seed(btn, input_buf);
            turn.handleLinkSelectInputProcNative();
            const nat_ov9 = rt.bus_read8(rt.bus_read32(types.addr.map_overlay_ptr) +% 9);
            const nat_tm4 = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);

            seed(btn, input_buf);
            _ = runInterp(0x0803375C, .{ 0, 0, 0, 0 });
            const int_ov9 = rt.bus_read8(rt.bus_read32(types.addr.map_overlay_ptr) +% 9);
            const int_tm4 = rt.bus_read16(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            try std.testing.expectEqual(int_ov9, nat_ov9);
            try std.testing.expectEqual(int_tm4, nat_tm4);
        }

        // initLinkLobbySlotSelectionProcNative (0x08033878)
        {
            const seed = struct {
                fn f() void {
                    resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 1);
                    rt.bus_write8(tm +% 8, 0x07);
                    rt.bus_write8(tm +% 9, 0x07);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 0, 0);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 1, 1);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 2, 1);
                }
            }.f;
            seed();
            turn.initLinkLobbySlotSelectionProcNative();
            const ov_n = rt.bus_read32(types.addr.map_overlay_ptr);
            const nat_s4 = rt.bus_read16(ov_n +% 4);
            const nat_s6 = rt.bus_read16(ov_n +% 6);
            const nat_sa = rt.bus_read16(ov_n +% 0xA);

            seed();
            _ = runInterp(0x08033878, .{ 0, 0, 0, 0 });
            const ov_i = rt.bus_read32(types.addr.map_overlay_ptr);
            const int_s4 = rt.bus_read16(ov_i +% 4);
            const int_s6 = rt.bus_read16(ov_i +% 6);
            const int_sa = rt.bus_read16(ov_i +% 0xA);
            try std.testing.expectEqual(int_s4, nat_s4);
            try std.testing.expectEqual(int_s6, nat_s6);
            try std.testing.expectEqual(int_sa, nat_sa);
        }

        // updateLinkConfirmStateProcNative (0x08033A28)
        for ([_]u8{ 0, 1 }) |slot_match| {
            const seed = struct {
                fn f(m: u8) void {
                    resetWram();
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write16(ov +% 0, 2);
                    rt.bus_write8(tm +% 6, 1);
                    rt.bus_write8(ov +% 9, if (m == 1) 1 else 2);
                }
            }.f;
            seed(slot_match);
            turn.updateLinkConfirmStateProcNative();
            const nat_ov0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr) +% 0);

            seed(slot_match);
            _ = runInterp(0x08033A28, .{ 0, 0, 0, 0 });
            const int_ov0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr) +% 0);
            try std.testing.expectEqual(int_ov0, nat_ov0);
        }
    }

    // 6. ui.initLinkSlotSlideInProcNative, stepLinkSlotSlideInProcNative, initLinkSlotSlideOutProcNative,
    //    stepLinkSlotSlideOutProcNative, drawLinkPlayerNameHeaderNative, stepLinkSlotPageSwitchNative,
    //    handleLinkSlotConfirmProcNative
    {
        const seedSlide = struct {
            fn f(t: u16, dir: u8) void {
                resetWram();
                const p = types.addr.proc_table +% types.proc_slot_stride;
                const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                rt.bus_write8(types.addr.active_proc_idx, 1);
                rt.bus_write16(p +% 0x12, 1);
                rt.bus_write16(ov +% 0xA, t);
                rt.bus_write8(ov +% 0x10, dir);
                rt.bus_write16(ov +% 4, 1);
                rt.bus_write16(ov +% 6, 1);
            }
        }.f;

        seedSlide(5, 1);
        ui.initLinkSlotSlideInProcNative();
        const nat_in0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr) +% 0xE);
        seedSlide(5, 1);
        _ = runInterp(0x08033A60, .{ 0, 0, 0, 0 });
        const int_in0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr) +% 0xE);
        try std.testing.expectEqual(int_in0, nat_in0);

        for ([_]u16{ 0, 4, 14 }) |t| {
            seedSlide(t, 1);
            ui.stepLinkSlotSlideInProcNative();
            const nat_ov = rt.bus_read32(types.addr.map_overlay_ptr);
            const nat_t = rt.bus_read16(nat_ov +% 0xA);
            const nat_e = rt.bus_read16(nat_ov +% 0xE);
            const nat_s = rt.bus_read16(types.addr.proc_table +% types.proc_slot_stride +% 0x12);
            const nat_hx = rt.bus_read16(types.addr.bg0_hofs_shadow);

            seedSlide(t, 1);
            _ = runInterp(0x08033AB8, .{ 0, 0, 0, 0 });
            const int_ov = rt.bus_read32(types.addr.map_overlay_ptr);
            const int_t = rt.bus_read16(int_ov +% 0xA);
            const int_e = rt.bus_read16(int_ov +% 0xE);
            const int_s = rt.bus_read16(types.addr.proc_table +% types.proc_slot_stride +% 0x12);
            const int_hx = rt.bus_read16(types.addr.bg0_hofs_shadow);

            try std.testing.expectEqual(int_t, nat_t);
            try std.testing.expectEqual(int_e, nat_e);
            try std.testing.expectEqual(int_s, nat_s);
            try std.testing.expectEqual(int_hx, nat_hx);
        }

        seedSlide(5, 2);
        ui.initLinkSlotSlideOutProcNative();
        const nat_out0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr) +% 0xE);
        seedSlide(5, 2);
        _ = runInterp(0x08033B30, .{ 0, 0, 0, 0 });
        const int_out0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr) +% 0xE);
        try std.testing.expectEqual(int_out0, nat_out0);

        for ([_]u16{ 0, 4, 14 }) |t| {
            seedSlide(t, 2);
            ui.stepLinkSlotSlideOutProcNative();
            const nat_ov = rt.bus_read32(types.addr.map_overlay_ptr);
            const nat_t = rt.bus_read16(nat_ov +% 0xA);
            const nat_e = rt.bus_read16(nat_ov +% 0xE);
            const nat_s = rt.bus_read16(types.addr.proc_table +% types.proc_slot_stride +% 0x12);

            seedSlide(t, 2);
            _ = runInterp(0x08033B88, .{ 0, 0, 0, 0 });
            const int_ov = rt.bus_read32(types.addr.map_overlay_ptr);
            const int_t = rt.bus_read16(int_ov +% 0xA);
            const int_e = rt.bus_read16(int_ov +% 0xE);
            const int_s = rt.bus_read16(types.addr.proc_table +% types.proc_slot_stride +% 0x12);

            try std.testing.expectEqual(int_t, nat_t);
            try std.testing.expectEqual(int_e, nat_e);
            try std.testing.expectEqual(int_s, nat_s);
        }

        // drawLinkPlayerNameHeaderNative (0x08033BFC), stepLinkSlotPageSwitchNative (0x08033C90),
        // handleLinkSlotConfirmProcNative (0x0803402C)
        const seedPanel = struct {
            fn f(btn: u16) void {
                resetWram();
                const ibuf: u32 = 0x0201_FC80;
                rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                rt.bus_write16(ibuf +% 4, btn);
                rt.bus_write16(ibuf +% 8, btn);
                const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                rt.bus_write16(ov +% 4, 0);
                rt.bus_write16(ov +% 6, 0);
                rt.bus_write8(ov +% 9, 1);
                rt.bus_write8(types.addr.link_player_ready_counts +% 0, 1);
                rt.bus_write8(types.addr.link_player_ready_counts +% 1, 1);
                rt.bus_write8(types.addr.link_player_ready_counts +% 2, 1);
                const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                rt.bus_write8(tm +% 6, 0);
                const name_ptr = types.addr.link_player_name_buf;
                rt.bus_write32(name_ptr, 0x00444E41); // "AND"
            }
        }.f;

        seedPanel(0);
        ui.drawLinkPlayerNameHeaderNative();
        var nat_hdr: [32]u8 = undefined;
        for (0..32) |k| nat_hdr[k] = rt.bus_read8(types.addr.bg_overlay_tilemap_buf +% @as(u32, @intCast(k)));
        seedPanel(0);
        _ = runInterp(0x08033BFC, .{ 0, 0, 0, 0 });
        var int_hdr: [32]u8 = undefined;
        for (0..32) |k| int_hdr[k] = rt.bus_read8(types.addr.bg_overlay_tilemap_buf +% @as(u32, @intCast(k)));
        try std.testing.expectEqualSlices(u8, &int_hdr, &nat_hdr);

        for ([_]u16{ 0x0010, 0x0020 }) |btn| {
            seedPanel(btn);
            ui.stepLinkSlotPageSwitchNative();
            const ov_n = rt.bus_read32(types.addr.map_overlay_ptr);
            const nat_p = rt.bus_read16(ov_n +% 4);
            const nat_d = rt.bus_read8(ov_n +% 0x10);
            seedPanel(btn);
            _ = runInterp(0x08033C90, .{ 0, 0, 0, 0 });
            const ov_i = rt.bus_read32(types.addr.map_overlay_ptr);
            const int_p = rt.bus_read16(ov_i +% 4);
            const int_d = rt.bus_read8(ov_i +% 0x10);
            try std.testing.expectEqual(int_p, nat_p);
            try std.testing.expectEqual(int_d, nat_d);
        }

        for ([_]u16{ 0x0001, 0x0002 }) |btn| {
            seedPanel(btn);
            ui.handleLinkSlotConfirmProcNative();
            const nat_ov8 = rt.bus_read8(rt.bus_read32(types.addr.map_overlay_ptr) +% 8);
            const nat_rm = rt.bus_read8(types.addr.link_player_ready_mask);
            const nat_am = rt.bus_read8(types.addr.link_player_ack_mask);
            seedPanel(btn);
            _ = runInterp(0x0803402C, .{ 0, 0, 0, 0 });
            const int_ov8 = rt.bus_read8(rt.bus_read32(types.addr.map_overlay_ptr) +% 8);
            const int_rm = rt.bus_read8(types.addr.link_player_ready_mask);
            const int_am = rt.bus_read8(types.addr.link_player_ack_mask);
            try std.testing.expectEqual(int_ov8, nat_ov8);
            try std.testing.expectEqual(int_rm, nat_rm);
            try std.testing.expectEqual(int_am, nat_am);
        }
    }
}

test "oracle 9I.4-u2: link transfer, nibble path unpack, AI turn dispatch, and phase state machine vs interpreter" {
    ensureInit();

    // 1. pathfinding.unpackPathNibblesToDirectionsNative (0x0803487C) + pack/unpack consistency
    {
        const packed_cases = [_][8]u8{
            .{ 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 },
            .{ 0x21, 0x43, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 },
            .{ 0x13, 0x24, 0x31, 0x04, 0x00, 0x00, 0x00, 0x00 },
        };
        const src_addr: u32 = 0x0201_FC00;
        const dst_addr: u32 = 0x0201_FC40;
        for (packed_cases) |pk| {
            const seed = struct {
                fn f(s_addr: u32, d_addr: u32, bytes: [8]u8) void {
                    resetWram();
                    for (bytes, 0..) |b, idx| {
                        rt.bus_write8(s_addr +% @as(u32, @intCast(idx)), b);
                    }
                    var k: u32 = 0;
                    while (k < 24) : (k += 1) {
                        rt.bus_write8(d_addr +% k, 0xAA);
                    }
                }
            }.f;

            seed(src_addr, dst_addr, pk);
            pathfinding.unpackPathNibblesToDirectionsNative(src_addr, dst_addr);
            var nat_out: [20]u8 = undefined;
            for (0..20) |k| nat_out[k] = rt.bus_read8(dst_addr +% @as(u32, @intCast(k)));

            seed(src_addr, dst_addr, pk);
            _ = runInterp(0x0803487C, .{ src_addr, dst_addr, 0, 0 });
            var int_out: [20]u8 = undefined;
            for (0..20) |k| int_out[k] = rt.bus_read8(dst_addr +% @as(u32, @intCast(k)));

            try std.testing.expectEqualSlices(u8, &int_out, &nat_out);
        }
    }

    // 2. turn.tickLinkDataSendProcNative (0x08034490), initLinkDataRecvProcNative (0x08034554),
    //    stepLinkDataRecvProcNative (0x080345B0), spawnLinkTransferProcNative (0x08034678),
    //    stepLinkTransferResultProcNative (0x08034184)
    {
        // spawnLinkTransferProcNative + tickLinkDataSendProcNative + initLinkDataRecvProcNative + stepLinkDataRecvProcNative
        {
            const buf_addr: u32 = 0x0201_FB00;
            const seed = struct {
                fn f(b_addr: u32) void {
                    resetWram();
                    rt.bus_write16(types.addr.active_proc_idx, 1);
                    const p = types.addr.proc_table +% types.proc_slot_stride;
                    rt.bus_write16(p +% 0x12, 1);
                    rt.bus_write32(p +% 0x20, 0);
                    rt.bus_write32(p +% 0x24, b_addr);
                    rt.bus_write16(p +% 0x2A, 4);
                    rt.bus_write16(p +% 0x2C, 1);
                    rt.bus_write8(p +% 0x2E, 8);
                    rt.bus_write8(types.addr.ai_turn_flag_48c4, 0);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 8, 0x03);
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write16(tm +% 0x22, 4);
                    var k: u32 = 0;
                    while (k < 32) : (k += 1) {
                        rt.bus_write8(b_addr +% k, @as(u8, @truncate(k + 1)));
                    }
                }
            }.f;

            seed(buf_addr);
            const nat_pid = turn.spawnLinkTransferProcNative(buf_addr, 16, 0x01, 0);
            const nat_tm12 = rt.bus_read32(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x10);

            seed(buf_addr);
            const int_pid = @as(i32, @bitCast(runInterp(0x08034678, .{ buf_addr, 16, 0x01, 0 })));
            const int_tm12 = rt.bus_read32(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x10);
            try std.testing.expectEqual(int_pid, nat_pid);
            try std.testing.expectEqual(int_tm12, nat_tm12);

            seed(buf_addr);
            turn.tickLinkDataSendProcNative();
            var nat_send: [0x24]u8 = undefined;
            for (0..0x24) |k| nat_send[k] = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% @as(u32, @intCast(k)));
            seed(buf_addr);
            _ = runInterp(0x08034490, .{ 0, 0, 0, 0 });
            var int_send: [0x24]u8 = undefined;
            for (0..0x24) |k| int_send[k] = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% @as(u32, @intCast(k)));
            try std.testing.expectEqualSlices(u8, &int_send, &nat_send);

            seed(buf_addr);
            const nat_rinit = turn.initLinkDataRecvProcNative();
            seed(buf_addr);
            const int_rinit = runInterp(0x08034554, .{ 0, 0, 0, 0 });
            try std.testing.expectEqual(int_rinit, nat_rinit);

            seed(buf_addr);
            turn.stepLinkDataRecvProcNative();
            const nat_recv_st = rt.bus_read8(types.addr.link_recv_staging_buf);
            seed(buf_addr);
            _ = runInterp(0x080345B0, .{ 0, 0, 0, 0 });
            const int_recv_st = rt.bus_read8(types.addr.link_recv_staging_buf);
            try std.testing.expectEqual(int_recv_st, nat_recv_st);
        }

        // stepLinkTransferResultProcNative (0x08034184) stage 0 / 1
        for ([_]u16{ 0, 1 }) |stage| {
            const seed = struct {
                fn f(s: u16) void {
                    resetWram();
                    const p = types.addr.proc_table +% types.proc_slot_stride;
                    const ibuf: u32 = 0x0201_FC80;
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                    rt.bus_write16(ibuf +% 4, 0x0002); // B cancel safely without jumping to EWRAM multiboot stub
                    rt.bus_write16(p +% 0x12, 1);
                    rt.bus_write16(p +% 0x18, s);
                    rt.bus_write16(p +% 0x1A, 0);
                }
            }.f;
            const p_addr = types.addr.proc_table +% types.proc_slot_stride;

            seed(stage);
            turn.stepLinkTransferResultProcNative(p_addr);
            const nat_s12 = rt.bus_read16(p_addr +% 0x12);
            const nat_s18 = rt.bus_read16(p_addr +% 0x18);

            seed(stage);
            _ = runInterp(0x08034184, .{ p_addr, 0, 0, 0 });
            const int_s12 = rt.bus_read16(p_addr +% 0x12);
            const int_s18 = rt.bus_read16(p_addr +% 0x18);

            try std.testing.expectEqual(int_s12, nat_s12);
            try std.testing.expectEqual(int_s18, nat_s18);
        }
    }

    // 3. AI turn dispatch & packet commits:
    //    stepAiTurnUiDispatchNative (0x080347BC), pollAiActionCommandAndStartNative (0x080347EC),
    //    stepAiActionExecutionNative (0x0803482C), commitUnitMoveActionPacketNative (0x080348BC),
    //    sendWeatherActionPacketNative (0x08034940), updateAiTurnCameraAndFastForwardNative (0x080349EC)
    {
        for ([_]u8{ 0, 1 }) |has_cmd| {
            const seed = struct {
                fn f(cmd: u8) void {
                    resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 8, 0x03);
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write8(types.addr.battle_turn_counter, 0);
                    rt.bus_write16(types.addr.map_overlay_ptr, 0);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write16(ov +% 0, 0);
                    if (cmd == 1) {
                        const ibuf: u32 = 0x0201_FC80;
                        rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                        rt.bus_write16(ibuf +% 2, 0x0001); // held A -> fast forward
                    }
                }
            }.f;

            seed(has_cmd);
            turn.pollAiActionCommandAndStartNative();
            const nat_tm = rt.bus_read32(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            seed(has_cmd);
            _ = runInterp(0x080347EC, .{ 0, 0, 0, 0 });
            const int_tm = rt.bus_read32(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            try std.testing.expectEqual(int_tm, nat_tm);

            seed(has_cmd);
            turn.stepAiActionExecutionNative();
            const nat_ex = rt.bus_read32(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            seed(has_cmd);
            _ = runInterp(0x0803482C, .{ 0, 0, 0, 0 });
            const int_ex = rt.bus_read32(rt.bus_read32(types.addr.turn_mode_ptr) +% 4);
            try std.testing.expectEqual(int_ex, nat_ex);

            seed(has_cmd);
            turn.updateAiTurnCameraAndFastForwardNative();
            const nat_ff = rt.bus_read8(types.addr.battle_ui_state +% 8);
            seed(has_cmd);
            _ = runInterp(0x080349EC, .{ 0, 0, 0, 0 });
            const int_ff = rt.bus_read8(types.addr.battle_ui_state +% 8);
            try std.testing.expectEqual(int_ff, nat_ff);

            seed(has_cmd);
            turn.stepAiTurnUiDispatchNative();
            const nat_ui_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));
            seed(has_cmd);
            _ = runInterp(0x080347BC, .{ 0, 0, 0, 0 });
            const int_ui_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));
            try std.testing.expectEqual(int_ui_ov, nat_ui_ov);
        }

        // commitUnitMoveActionPacketNative (0x080348BC) & sendWeatherActionPacketNative (0x08034940)
        for ([_]u8{ 0, 2 }) |warg| {
            const seed = struct {
                fn f() void {
                    resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 8, 0x03);
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write8(types.addr.ai_turn_active_flag, 0);
                    rt.bus_write16(types.addr.unit_move_origin, 3);
                    rt.bus_write16(types.addr.unit_move_origin +% 2, 4);
                    rt.bus_write16(types.addr.unit_move_target, 5);
                    rt.bus_write16(types.addr.unit_move_target +% 2, 4);
                    rt.bus_write8(types.addr.path_step_buf, 1);
                    rt.bus_write8(types.addr.path_step_buf +% 1, 2);
                    rt.bus_write8(types.addr.path_step_buf +% 2, 0xFF);
                }
            }.f;

            seed();
            turn.commitUnitMoveActionPacketNative();
            var nat_pkt: [0x14]u8 = undefined;
            for (0..0x14) |k| nat_pkt[k] = rt.bus_read8(types.addr.action_cmd_packet_buf +% @as(u32, @intCast(k)));
            const nat_flag = rt.bus_read8(types.addr.ai_turn_active_flag);
            seed();
            _ = runInterp(0x080348BC, .{ 0, 0, 0, 0 });
            var int_pkt: [0x14]u8 = undefined;
            for (0..0x14) |k| int_pkt[k] = rt.bus_read8(types.addr.action_cmd_packet_buf +% @as(u32, @intCast(k)));
            const int_flag = rt.bus_read8(types.addr.ai_turn_active_flag);
            try std.testing.expectEqualSlices(u8, &int_pkt, &nat_pkt);
            try std.testing.expectEqual(int_flag, nat_flag);

            seed();
            turn.sendWeatherActionPacketNative(warg);
            var nat_wpkt: [0x14]u8 = undefined;
            for (0..0x14) |k| nat_wpkt[k] = rt.bus_read8(types.addr.action_cmd_packet_buf +% @as(u32, @intCast(k)));
            seed();
            _ = runInterp(0x08034940, .{ warg, 0, 0, 0 });
            var int_wpkt: [0x14]u8 = undefined;
            for (0..0x14) |k| int_wpkt[k] = rt.bus_read8(types.addr.action_cmd_packet_buf +% @as(u32, @intCast(k)));
            try std.testing.expectEqualSlices(u8, &int_wpkt, &nat_wpkt);
        }
    }

    // 4. turn.stepTurnPhaseStateMachineNative (0x08034A1C)
    {
        const phases = [_]u16{ 0, 6, 9, 14, 16, 17 };
        for (phases) |ph| {
            for ([_]i16{ 0, 1 }) |locked| {
                const seed = struct {
                    fn f(phase: u16, lck: i16) void {
                        resetWram();
                        const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                        rt.bus_write16(types.addr.turn_phase, phase);
                        rt.bus_write16(types.addr.pending_turn_phase, phase);
                        rt.bus_write16(ov +% 0, 0);
                        rt.bus_write16(types.addr.battle_lock_a, @bitCast(lck));
                        rt.bus_write16(types.addr.battle_lock_b, 0);
                        rt.bus_write16(types.addr.battle_turn_counter, 1);
                    }
                }.f;

                seed(ph, locked);
                turn.stepTurnPhaseStateMachineNative();
                const nat_ph = rt.bus_read16(types.addr.turn_phase);
                const nat_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));

                seed(ph, locked);
                _ = runInterp(0x08034A1C, .{ 0, 0, 0, 0 });
                const int_ph = rt.bus_read16(types.addr.turn_phase);
                const int_ov = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));

                try std.testing.expectEqual(int_ph, nat_ph);
                try std.testing.expectEqual(int_ov, nat_ov);
            }
        }
    }

    // 5. turn.initBattleUiModeAndSettingsNative (0x08034B50) & turn.resetBattleUiStateDefaultsNative (0x08034BA8)
    {
        for ([_]u8{ 0, 1, 2, 3, 4 }) |gm| {
            const seed = struct {
                fn f(mode: u8) void {
                    resetWram();
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.game_mode_off, mode);
                    rt.bus_write16(types.addr.result_summary_buf +% 0x1A, 0x05);
                }
            }.f;

            seed(gm);
            turn.initBattleUiModeAndSettingsNative();
            var nat_bui: [0x40]u8 = undefined;
            for (0..0x40) |k| nat_bui[k] = rt.bus_read8(types.addr.battle_ui_state +% @as(u32, @intCast(k)));

            seed(gm);
            _ = runInterp(0x08034B50, .{ 0, 0, 0, 0 });
            var int_bui: [0x40]u8 = undefined;
            for (0..0x40) |k| int_bui[k] = rt.bus_read8(types.addr.battle_ui_state +% @as(u32, @intCast(k)));
            try std.testing.expectEqualSlices(u8, &int_bui, &nat_bui);

            seed(gm);
            turn.resetBattleUiStateDefaultsNative();
            var nat_def: [0x40]u8 = undefined;
            for (0..0x40) |k| nat_def[k] = rt.bus_read8(types.addr.battle_ui_state +% @as(u32, @intCast(k)));

            seed(gm);
            _ = runInterp(0x08034BA8, .{ 0, 0, 0, 0 });
            var int_def: [0x40]u8 = undefined;
            for (0..0x40) |k| int_def[k] = rt.bus_read8(types.addr.battle_ui_state +% @as(u32, @intCast(k)));
            try std.testing.expectEqualSlices(u8, &int_def, &nat_def);
        }
    }
}

test "oracle 9I.4-u3: turn phases, day limit victory, weather tiles, and rain/snow particles vs interpreter" {
    ensureInit();

    // 1. turn.checkDayLimitAndResolveVictoryNative (0x08034D68)
    {
        for ([_]struct { limit: u8, day: u8, active: u16 }{
            .{ .limit = 0, .day = 5, .active = 2 },
            .{ .limit = 10, .day = 5, .active = 2 },
            .{ .limit = 5, .day = 5, .active = 2 }, // triggers day-limit property tiebreak
        }) |tc| {
            const seed = struct {
                fn f(limit: u8, day: u8, active: u16) void {
                    resetWram();
                    rt.bus_write8(types.addr.battle_ui_state +% 0x30, limit);
                    rt.bus_write16(types.addr.day_counter, day);
                    rt.bus_write16(types.addr.active_cursor_state, active);
                    const ent = rt.bus_read32(types.addr.entity_table_ptr);
                    // Army 1: 5 properties, Army 2: 3 properties
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1B, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x10, 5);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x26, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x1B, 2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x10, 3);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x26, 2);
                    rt.bus_write8(types.addr.army_alive_table +% 1, 1);
                    rt.bus_write8(types.addr.army_alive_table +% 2, 1);
                }
            }.f;

            seed(tc.limit, tc.day, tc.active);
            turn.checkDayLimitAndResolveVictoryNative();
            const nat_phase = rt.bus_read16(types.addr.turn_phase);
            const nat_flag = rt.bus_read16(types.addr.script_flag_2f44);
            const nat_def2 = rt.bus_read16(rt.bus_read32(types.addr.entity_table_ptr) +% @as(u32, types.entity_stride) * 2 +% 0x14);

            seed(tc.limit, tc.day, tc.active);
            _ = runInterp(0x08034D68, .{ 0, 0, 0, 0 });
            const int_phase = rt.bus_read16(types.addr.turn_phase);
            const int_flag = rt.bus_read16(types.addr.script_flag_2f44);
            const int_def2 = rt.bus_read16(rt.bus_read32(types.addr.entity_table_ptr) +% @as(u32, types.entity_stride) * 2 +% 0x14);

            try std.testing.expectEqual(int_phase, nat_phase);
            try std.testing.expectEqual(int_flag, nat_flag);
            try std.testing.expectEqual(int_def2, nat_def2);
        }
    }

    // 2. turn.beginTurnStartUiTransitionNative (0x08034E1C) & turn.advanceTurnBannerAndActiveArmyNative (0x08034EE8)
    {
        for ([_]struct { ctrl2: u8, keys: u16 }{
            .{ .ctrl2 = 2, .keys = 0 }, // single human (AI army 2)
            .{ .ctrl2 = 1, .keys = 0 }, // multi human, waiting for A
            .{ .ctrl2 = 1, .keys = 1 }, // multi human, A pressed
        }) |tc| {
            const seed = struct {
                fn f(ctrl2: u8, keys: u16) void {
                    resetWram();
                    rt.bus_write16(0x0300_6724, 0x4770);
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off, 1);
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
                    rt.bus_write16(types.addr.active_cursor_state, 1);
                    rt.bus_write16(types.addr.day_counter, 1);
                    const ent = rt.bus_read32(types.addr.entity_table_ptr);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1A, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1B, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1D, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x26, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x1A, 2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x1B, ctrl2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x1D, 2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x26, 2);
                    rt.bus_write8(types.addr.army_alive_table +% 1, 1);
                    rt.bus_write8(types.addr.army_alive_table +% 2, 1);
                    const ibuf: u32 = 0x0201_FC80;
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                    rt.bus_write16(ibuf +% 4, keys);
                    _ = seedMapDimensions(4, 4);
                }
            }.f;

            seed(tc.ctrl2, tc.keys);
            turn.beginTurnStartUiTransitionNative();
            const nat_tr_phase = rt.bus_read16(types.addr.turn_phase);
            const nat_tr_flag = rt.bus_read16(types.addr.script_flag_2f44);
            seed(tc.ctrl2, tc.keys);
            _ = runInterp(0x08034E1C, .{ 0, 0, 0, 0 });
            const int_tr_phase = rt.bus_read16(types.addr.turn_phase);
            const int_tr_flag = rt.bus_read16(types.addr.script_flag_2f44);
            try std.testing.expectEqual(int_tr_phase, nat_tr_phase);
            try std.testing.expectEqual(int_tr_flag, nat_tr_flag);

            seed(tc.ctrl2, tc.keys);
            turn.advanceTurnBannerAndActiveArmyNative();
            const nat_b_phase = rt.bus_read16(types.addr.turn_phase);
            const nat_b_army = rt.bus_read16(types.addr.active_cursor_state);
            const nat_b_day = rt.bus_read16(types.addr.day_counter);
            seed(tc.ctrl2, tc.keys);
            _ = runInterp(0x08034EE8, .{ 0, 0, 0, 0 });
            const int_b_phase = rt.bus_read16(types.addr.turn_phase);
            const int_b_army = rt.bus_read16(types.addr.active_cursor_state);
            const int_b_day = rt.bus_read16(types.addr.day_counter);
            try std.testing.expectEqual(int_b_phase, nat_b_phase);
            try std.testing.expectEqual(int_b_army, nat_b_army);
            try std.testing.expectEqual(int_b_day, nat_b_day);
        }
    }

    // 3. turn.dispatchTurnControllerPhaseNative (0x0803502C)
    {
        for ([_]struct { ctrl: u8, skip: u8, slot: u8 }{
            .{ .ctrl = 1, .skip = 0, .slot = 0 },
            .{ .ctrl = 2, .skip = 0, .slot = 0 },
            .{ .ctrl = 2, .skip = 1, .slot = 1 },
            .{ .ctrl = 3, .skip = 0, .slot = 0 },
            .{ .ctrl = 6, .skip = 0, .slot = 0 },
        }) |tc| {
            const seed = struct {
                fn f(ctrl: u8, skip: u8, slot: u8) void {
                    resetWram();
                    rt.bus_write16(types.addr.active_cursor_state, 1);
                    rt.bus_write16(types.addr.turn_phase, 10);
                    rt.bus_write16(types.addr.ai_state_51b0, 9);
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, skip);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, slot);
                    rt.bus_write8(tm +% 8, 0x03);
                    const ent = rt.bus_read32(types.addr.entity_table_ptr);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1B, ctrl);
                }
            }.f;

            seed(tc.ctrl, tc.skip, tc.slot);
            turn.dispatchTurnControllerPhaseNative();
            const nat_ph = rt.bus_read16(types.addr.turn_phase);
            const nat_ai = rt.bus_read16(types.addr.ai_state_51b0);

            seed(tc.ctrl, tc.skip, tc.slot);
            _ = runInterp(0x0803502C, .{ 0, 0, 0, 0 });
            const int_ph = rt.bus_read16(types.addr.turn_phase);
            const int_ai = rt.bus_read16(types.addr.ai_state_51b0);
            try std.testing.expectEqual(int_ph, nat_ph);
            try std.testing.expectEqual(int_ai, nat_ai);
        }
    }

    // 4. waitTurnPhaseAudioAndAdvance11Native (0x080350C0), beginActiveArmyTurnPhaseNative (0x080350DC),
    //    applyDailyTurnUpkeepAndAdvancePhaseNative (0x08035170), stepTurnPhase14EventCheckNative (0x080351C8),
    //    enterTurnPhase17Native (0x080351E8), finishCoPowerProcAndAdvancePhase5Native (0x080351F4),
    //    decrementBattleTurnCounterNative (0x0803525C)
    {
        for ([_]u8{ 0, 1 }) |flag| {
            const seed = struct {
                fn f(fl: u8) void {
                    resetWram();
                    rt.bus_write16(types.addr.turn_phase, 4);
                    rt.bus_write16(types.addr.day_counter, if (fl == 0) 1 else 2);
                    rt.bus_write16(types.addr.co_power_proc_flag_31f4, fl);
                    rt.bus_write32(types.addr.script_var_31fc, 0x0300_3240);
                    rt.bus_write16(types.addr.battle_turn_counter, if (fl == 0) 0 else 5);
                    if (fl == 1) {
                        rt.bus_write32(types.addr.script_pool, 0x0828_0000);
                    }
                }
            }.f;

            seed(flag);
            turn.waitTurnPhaseAudioAndAdvance11Native();
            const nat_w = rt.bus_read16(types.addr.turn_phase);
            seed(flag);
            _ = runInterp(0x080350C0, .{ 0, 0, 0, 0 });
            const int_w = rt.bus_read16(types.addr.turn_phase);
            try std.testing.expectEqual(int_w, nat_w);

            seed(flag);
            turn.applyDailyTurnUpkeepAndAdvancePhaseNative();
            const nat_d = rt.bus_read16(types.addr.turn_phase);
            seed(flag);
            _ = runInterp(0x08035170, .{ 0, 0, 0, 0 });
            const int_d = rt.bus_read16(types.addr.turn_phase);
            try std.testing.expectEqual(int_d, nat_d);

            seed(flag);
            turn.stepTurnPhase14EventCheckNative();
            const nat_e = rt.bus_read16(types.addr.turn_phase);
            seed(flag);
            _ = runInterp(0x080351C8, .{ 0, 0, 0, 0 });
            const int_e = rt.bus_read16(types.addr.turn_phase);
            try std.testing.expectEqual(int_e, nat_e);

            seed(flag);
            turn.enterTurnPhase17Native();
            const nat_17 = rt.bus_read16(types.addr.turn_phase);
            seed(flag);
            _ = runInterp(0x080351E8, .{ 0, 0, 0, 0 });
            const int_17 = rt.bus_read16(types.addr.turn_phase);
            try std.testing.expectEqual(int_17, nat_17);

            seed(flag);
            turn.finishCoPowerProcAndAdvancePhase5Native();
            const nat_p5 = rt.bus_read16(types.addr.turn_phase);
            const nat_cf = rt.bus_read16(types.addr.co_power_proc_flag_31f4);
            seed(flag);
            _ = runInterp(0x080351F4, .{ 0, 0, 0, 0 });
            const int_p5 = rt.bus_read16(types.addr.turn_phase);
            const int_cf = rt.bus_read16(types.addr.co_power_proc_flag_31f4);
            try std.testing.expectEqual(int_p5, nat_p5);
            try std.testing.expectEqual(int_cf, nat_cf);

            seed(flag);
            turn.decrementBattleTurnCounterNative();
            const nat_tc = rt.bus_read16(types.addr.battle_turn_counter);
            seed(flag);
            _ = runInterp(0x0803525C, .{ 0, 0, 0, 0 });
            const int_tc = rt.bus_read16(types.addr.battle_turn_counter);
            try std.testing.expectEqual(int_tc, nat_tc);
        }

        // beginActiveArmyTurnPhaseNative (0x080350DC)
        for ([_]u8{ 0, 1 }) |wait_busy| {
            const seedBegin = struct {
                fn f(busy: u8) void {
                    resetWram();
                    _ = seedMapDimensions(20, 15);
                    rt.bus_write16(types.addr.active_cursor_state, 1);
                    rt.bus_write16(types.addr.turn_phase, 11);
                    const ent = rt.bus_read32(types.addr.entity_table_ptr);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1B, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% types.UnitEntity.saved_cursor_x_off, 5);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% types.UnitEntity.saved_cursor_y_off, 4);
                    if (busy == 1) {
                        const p = types.addr.proc_table;
                        rt.bus_write16(p +% 0x12, 1);
                        rt.bus_write32(p +% 0x0, types.addr.co_power_wait_proc_def);
                    }
                }
            }.f;

            seedBegin(wait_busy);
            turn.beginActiveArmyTurnPhaseNative();
            const nat_ph = rt.bus_read16(types.addr.turn_phase);
            const nat_cx = rt.bus_read16(types.addr.cursor_tile_x);

            seedBegin(wait_busy);
            _ = runInterp(0x080350DC, .{ 0, 0, 0, 0 });
            const int_ph = rt.bus_read16(types.addr.turn_phase);
            const int_cx = rt.bus_read16(types.addr.cursor_tile_x);
            try std.testing.expectEqual(int_ph, nat_ph);
            try std.testing.expectEqual(int_cx, nat_cx);
        }
    }

    // 5. loadWeatherTilesAndPaletteNative (0x08035274), syncAndSpawnWeatherTransitionProcNative (0x08035454),
    //    initWeatherOverlayForBattleNative (0x080356EC)
    {
        for ([_]u16{ 0, 1, 2 }) |wid| {
            const seedW = struct {
                fn f() void {
                    resetWram();
                    @memset(@as([*]u8, @ptrCast(&rt.vram.?[0x106C0]))[0..0xE00], 0);
                    @memset(@as([*]u8, @ptrCast(&rt.palette.?[0]))[0..0x400], 0);
                    rt.bus_write8(types.addr.palette_synced_flag, 0);
                }
            }.f;

            seedW();
            turn.loadWeatherTilesAndPaletteNative(wid);
            var nat_vram: [0xE00]u8 = undefined;
            var nat_pal: [0x200]u8 = undefined;
            readBytes(types.addr.vram_weather_tiles_dst, &nat_vram);
            readBytes(types.addr.palette_shadow_buf, &nat_pal);

            seedW();
            _ = runInterp(0x08035274, .{ wid, 0, 0, 0 });
            var int_vram: [0xE00]u8 = undefined;
            var int_pal: [0x200]u8 = undefined;
            readBytes(types.addr.vram_weather_tiles_dst, &int_vram);
            readBytes(types.addr.palette_shadow_buf, &int_pal);

            try std.testing.expectEqualSlices(u8, &int_vram, &nat_vram);
            try std.testing.expectEqualSlices(u8, &int_pal, &nat_pal);
        }

        for ([_]struct { cur: u8, pend: u8 }{
            .{ .cur = 0, .pend = 0 },
            .{ .cur = 0, .pend = 1 },
            .{ .cur = 1, .pend = 2 },
        }) |tc| {
            const seedT = struct {
                fn f(c: u8, p: u8) void {
                    resetWram();
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, c);
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.pending_weather_off, p);
                    rt.bus_write8(types.addr.weather_turn_state +% 3, 2);
                }
            }.f;

            seedT(tc.cur, tc.pend);
            turn.syncAndSpawnWeatherTransitionProcNative();
            var nat_procs: [0x120]u8 = undefined;
            readBytes(types.addr.proc_table, &nat_procs);

            seedT(tc.cur, tc.pend);
            _ = runInterp(0x08035454, .{ 0, 0, 0, 0 });
            var int_procs: [0x120]u8 = undefined;
            readBytes(types.addr.proc_table, &int_procs);

            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }

        for ([_]u8{ 0, 1 }) |co_en| {
            const seedOv = struct {
                fn f(ce: u8) void {
                    resetWram();
                    @memset(@as([*]u8, @ptrCast(&rt.vram.?[0x114C0]))[0..0x100], 0);
                    rt.bus_write32(types.addr.rng_seed, 0x1357_2468);
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, ce);
                    const ent = rt.bus_read32(types.addr.entity_table_ptr);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1B, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% types.UnitEntity.co_id_off, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x1B, 2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% types.UnitEntity.co_id_off, 2);
                }
            }.f;

            seedOv(co_en);
            turn.initWeatherOverlayForBattleNative();
            var nat_wts: [8]u8 = undefined;
            readBytes(types.addr.weather_turn_state, &nat_wts);
            var nat_rain: [32 * 12]u8 = undefined;
            readBytes(types.addr.rain_particle_buf, &nat_rain);

            seedOv(co_en);
            _ = runInterp(0x080356EC, .{ 0, 0, 0, 0 });
            var int_wts: [8]u8 = undefined;
            readBytes(types.addr.weather_turn_state, &int_wts);
            var int_rain: [32 * 12]u8 = undefined;
            readBytes(types.addr.rain_particle_buf, &int_rain);

            try std.testing.expectEqualSlices(u8, &int_wts, &nat_wts);
            try std.testing.expectEqualSlices(u8, &int_rain, &nat_rain);
        }
    }

    // 6. Rain & Snow particle init/step & dispatcher:
    //    ui.initRainWeatherParticlesNative (0x08035488), ui.stepRainWeatherParticlesNative (0x08035518),
    //    ui.initSnowWeatherParticlesNative (0x080355B4), ui.stepSnowWeatherParticlesNative (0x08035648),
    //    ui.stepActiveWeatherParticlesNative (0x080357D8)
    {
        const seedP = struct {
            fn f(w: u8, fg: u32) void {
                resetWram();
                @memset(@as([*]u8, @ptrCast(&rt.vram.?[0x114C0]))[0..0x100], 0);
                rt.bus_write32(types.addr.rng_seed, 0xCAFE_BABE);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, w);
                rt.bus_write32(types.addr.frame_gate_mask, fg);
                _ = seedMapDimensions(20, 15);
                const cam = rt.bus_read32(types.addr.camera_state_ptr);
                rt.bus_write16(cam +% 4, 16);
                rt.bus_write16(cam +% 6, 32);
            }
        }.f;

        // Rain init + step
        seedP(1, 0);
        ui.initRainWeatherParticlesNative();
        var nat_rvram: [0x60]u8 = undefined;
        var nat_rbuf: [32 * 12]u8 = undefined;
        readBytes(types.addr.vram_rain_dst, &nat_rvram);
        readBytes(types.addr.rain_particle_buf, &nat_rbuf);
        seedP(1, 0);
        _ = runInterp(0x08035488, .{ 0, 0, 0, 0 });
        var int_rvram: [0x60]u8 = undefined;
        var int_rbuf: [32 * 12]u8 = undefined;
        readBytes(types.addr.vram_rain_dst, &int_rvram);
        readBytes(types.addr.rain_particle_buf, &int_rbuf);
        try std.testing.expectEqualSlices(u8, &int_rvram, &nat_rvram);
        try std.testing.expectEqualSlices(u8, &int_rbuf, &nat_rbuf);

        for ([_]u32{ 0, 1 }) |fg| {
            seedP(1, fg);
            ui.initRainWeatherParticlesNative();
            ui.stepActiveWeatherParticlesNative();
            var nat_oam: [0x80]u8 = undefined;
            readBytes(types.addr.oam_attr_table, &nat_oam);
            const nat_cnt = rt.bus_read16(0x0300_1D38);

            seedP(1, fg);
            _ = runInterp(0x08035488, .{ 0, 0, 0, 0 });
            _ = runInterp(0x080357D8, .{ 0, 0, 0, 0 });
            var int_oam: [0x80]u8 = undefined;
            readBytes(types.addr.oam_attr_table, &int_oam);
            const int_cnt = rt.bus_read16(0x0300_1D38);

            try std.testing.expectEqual(int_cnt, nat_cnt);
            try std.testing.expectEqualSlices(u8, &int_oam, &nat_oam);
        }

        // Snow init + step
        seedP(2, 0);
        ui.initSnowWeatherParticlesNative();
        var nat_svram: [0x60]u8 = undefined;
        var nat_sbuf: [32 * 12]u8 = undefined;
        readBytes(types.addr.vram_snow_dst, &nat_svram);
        readBytes(types.addr.snow_particle_buf, &nat_sbuf);
        seedP(2, 0);
        _ = runInterp(0x080355B4, .{ 0, 0, 0, 0 });
        var int_svram: [0x60]u8 = undefined;
        var int_sbuf: [32 * 12]u8 = undefined;
        readBytes(types.addr.vram_snow_dst, &int_svram);
        readBytes(types.addr.snow_particle_buf, &int_sbuf);
        try std.testing.expectEqualSlices(u8, &int_svram, &nat_svram);
        try std.testing.expectEqualSlices(u8, &int_sbuf, &nat_sbuf);

        for ([_]u32{ 0, 1 }) |fg| {
            seedP(2, fg);
            ui.initSnowWeatherParticlesNative();
            ui.stepActiveWeatherParticlesNative();
            var nat_oam: [0x80]u8 = undefined;
            readBytes(types.addr.oam_attr_table, &nat_oam);
            const nat_cnt = rt.bus_read16(0x0300_1D38);

            seedP(2, fg);
            _ = runInterp(0x080355B4, .{ 0, 0, 0, 0 });
            _ = runInterp(0x080357D8, .{ 0, 0, 0, 0 });
            var int_oam: [0x80]u8 = undefined;
            readBytes(types.addr.oam_attr_table, &int_oam);
            const int_cnt = rt.bus_read16(0x0300_1D38);

            try std.testing.expectEqual(int_cnt, nat_cnt);
            try std.testing.expectEqualSlices(u8, &int_oam, &nat_oam);
        }
    }
}

test "oracle 9I.4-u4: map anim slots, camera pan, anim descriptors, move SFX, and move script VM vs interpreter" {
    ensureInit();

    // 1. ui.spawnMapAnimSlotProcNative (0x08035834)
    {
        for ([_]u8{ 0, 2, 3 }) |busy_cnt| {
            const seedS = struct {
                fn f(busy: u8) void {
                    resetWram();
                    var k: u32 = 0;
                    while (k < busy) : (k += 1) {
                        rt.bus_write8(types.addr.map_anim_slot_pool +% k *% types.map_anim_slot_stride +% 8, 2);
                    }
                }
            }.f;

            seedS(busy_cnt);
            ui.spawnMapAnimSlotProcNative(5, 7, 3);
            var nat_pool: [0x60]u8 = undefined;
            readBytes(types.addr.map_anim_slot_pool, &nat_pool);
            var nat_procs: [0xC0]u8 = undefined;
            readBytes(types.addr.proc_table, &nat_procs);

            seedS(busy_cnt);
            _ = runInterp(0x08035834, .{ 5, 7, 3, 0 });
            var int_pool: [0x60]u8 = undefined;
            readBytes(types.addr.map_anim_slot_pool, &int_pool);
            var int_procs: [0xC0]u8 = undefined;
            readBytes(types.addr.proc_table, &int_procs);

            try std.testing.expectEqualSlices(u8, &int_pool, &nat_pool);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }
    }

    // 2. ui.panCameraToPixelPosNative (0x080358C0) & ui.updateUnitAnimSlotVisibilityNative (0x08035990)
    {
        const cam_cases = [_]struct { cur_x: i16, cur_y: i16, px_x: i16, px_y: i16 }{
            .{ .cur_x = 64, .cur_y = 48, .px_x = 128, .px_y = 96 }, // inside deadzone
            .{ .cur_x = 64, .cur_y = 48, .px_x = 16, .px_y = 16 }, // clamp left/top to 0
            .{ .cur_x = 64, .cur_y = 48, .px_x = 400, .px_y = 320 }, // clamp right/bottom to (w-15)*16, (h-10)*16
            .{ .cur_x = 0, .cur_y = 0, .px_x = 200, .px_y = 120 }, // mid-map pan
        };
        for (cam_cases) |tc| {
            const seedC = struct {
                fn f(cx: i16, cy: i16) void {
                    resetWram();
                    _ = seedMapDimensions(25, 20);
                    const cam = rt.bus_read32(types.addr.camera_state_ptr);
                    rt.bus_write16(cam +% 4, @bitCast(cx));
                    rt.bus_write16(cam +% 6, @bitCast(cy));
                }
            }.f;

            seedC(tc.cur_x, tc.cur_y);
            ui.panCameraToPixelPosNative(tc.px_x, tc.px_y);
            const cam = rt.bus_read32(types.addr.camera_state_ptr);
            const nat_cx = rt.bus_read16(cam +% 4);
            const nat_cy = rt.bus_read16(cam +% 6);

            seedC(tc.cur_x, tc.cur_y);
            _ = runInterp(0x080358C0, .{ @bitCast(@as(i32, tc.px_x)), @bitCast(@as(i32, tc.px_y)), 0, 0 });
            const int_cx = rt.bus_read16(cam +% 4);
            const int_cy = rt.bus_read16(cam +% 6);
            try std.testing.expectEqual(int_cx, nat_cx);
            try std.testing.expectEqual(int_cy, nat_cy);
        }

        const vis_cases = [_]struct { px_x: i16, px_y: i16, st8: u8 }{
            .{ .px_x = 64, .px_y = 240, .st8 = 2 }, // offscreen Y
            .{ .px_x = 320, .px_y = 64, .st8 = 2 }, // offscreen X
            .{ .px_x = 16, .px_y = 16, .st8 = 2 }, // onscreen with pan
            .{ .px_x = 96, .px_y = 80, .st8 = 1 }, // onscreen no pan
        };
        for (vis_cases) |vc| {
            const seedV = struct {
                fn f(px: i16, py: i16, st: u8) void {
                    resetWram();
                    _ = seedMapDimensions(25, 20);
                    const cam = rt.bus_read32(types.addr.camera_state_ptr);
                    rt.bus_write16(cam +% 4, 32);
                    rt.bus_write16(cam +% 6, 32);
                    const slot_addr: u32 = types.addr.map_anim_slot_pool;
                    rt.bus_write16(slot_addr +% 0x14, @bitCast(px));
                    rt.bus_write16(slot_addr +% 0x16, @bitCast(py));
                    rt.bus_write8(slot_addr +% 8, st);
                    const p = types.addr.proc_table +% types.proc_slot_stride;
                    rt.bus_write32(p +% 0x18, slot_addr);
                    rt.bus_write16(p +% 0x26, 0);
                }
            }.f;

            seedV(vc.px_x, vc.px_y, vc.st8);
            ui.updateUnitAnimSlotVisibilityNative(1);
            const cam = rt.bus_read32(types.addr.camera_state_ptr);
            const nat_vx = rt.bus_read16(cam +% 4);
            const nat_vy = rt.bus_read16(cam +% 6);
            var nat_anim: [types.anim_slot_stride]u8 = undefined;
            readBytes(types.addr.anim_pool, &nat_anim);

            seedV(vc.px_x, vc.px_y, vc.st8);
            _ = runInterp(0x08035990, .{ 1, 0, 0, 0 });
            const int_vx = rt.bus_read16(cam +% 4);
            const int_vy = rt.bus_read16(cam +% 6);
            var int_anim: [types.anim_slot_stride]u8 = undefined;
            readBytes(types.addr.anim_pool, &int_anim);

            try std.testing.expectEqual(int_vx, nat_vx);
            try std.testing.expectEqual(int_vy, nat_vy);
            try std.testing.expectEqualSlices(u8, &int_anim, &nat_anim);
        }
    }

    // 3. Leaf anim descriptor helpers:
    //    turn.getUnitAnimSlotFlagNative (0x08035A3C), turn.getAnimDescriptorHalfwordNative (0x08035A54),
    //    turn.getAnimDescriptorScriptPtrNative (0x08035ABC), turn.isRainWeatherActiveNative (0x08035C3C)
    {
        for ([_]i16{ 0, 1, -1, 2 }) |idx| {
            resetWram();
            const nat_f = turn.getUnitAnimSlotFlagNative(idx);
            const int_f: i16 = @bitCast(@as(u16, @truncate(runInterp(0x08035A3C, .{ @bitCast(@as(i32, idx)), 0, 0, 0 }))));
            try std.testing.expectEqual(int_f, nat_f);
        }
        for ([_]u8{ 0, 1 }) |m9| {
            for ([_]u16{ 0, 1, 26, 28, 29 }) |aid| {
                resetWram();
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.mode_flag_09_off, m9);
                const nat_hw = turn.getAnimDescriptorHalfwordNative(aid);
                const int_hw: i16 = @bitCast(@as(u16, @truncate(runInterp(0x08035A54, .{ aid, 0, 0, 0 }))));
                try std.testing.expectEqual(int_hw, nat_hw);
            }
        }
        for ([_]u16{ 0, 1, 3, 19 }) |aid| {
            resetWram();
            const nat_sp = turn.getAnimDescriptorScriptPtrNative(aid);
            const int_sp = runInterp(0x08035ABC, .{ aid, 0, 0, 0 });
            try std.testing.expectEqual(int_sp, nat_sp);
        }
        for ([_]u8{ 0, 1, 2 }) |w| {
            resetWram();
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, w);
            const nat_r = turn.isRainWeatherActiveNative();
            const int_r: u8 = @truncate(runInterp(0x08035C3C, .{ 0, 0, 0, 0 }));
            try std.testing.expectEqual(int_r, nat_r);
        }
    }

    // 4. ui.spawnMapEffectMarkerNative (0x08035B18)
    {
        for ([_]struct { px: i16, py: i16 }{
            .{ .px = 250, .py = 48 }, // offscreen X
            .{ .px = 48, .py = 180 }, // offscreen Y
            .{ .px = 48, .py = 64 }, // onscreen
        }) |tc| {
            const seedM = struct {
                fn f() void {
                    resetWram();
                    _ = seedMapDimensions(20, 15);
                }
            }.f;

            seedM();
            ui.spawnMapEffectMarkerNative(tc.px, tc.py, 2);
            var nat_procs: [types.proc_slot_stride * 2]u8 = undefined;
            readBytes(types.addr.proc_table, &nat_procs);
            var nat_anim: [types.anim_slot_stride]u8 = undefined;
            readBytes(types.addr.anim_pool, &nat_anim);

            seedM();
            _ = runInterp(0x08035B18, .{ @bitCast(@as(i32, tc.px)), @bitCast(@as(i32, tc.py)), 2, 0 });
            var int_procs: [types.proc_slot_stride * 2]u8 = undefined;
            readBytes(types.addr.proc_table, &int_procs);
            var int_anim: [types.anim_slot_stride]u8 = undefined;
            readBytes(types.addr.anim_pool, &int_anim);

            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
            try std.testing.expectEqualSlices(u8, &int_anim, &nat_anim);
        }
    }

    // 5. turn.isUnitAnimSlotOnSeaTileNative (0x08035BE0) & turn.selectUnitMoveSfxIdNative (0x08035C54)
    {
        const slot_ptr: u32 = types.addr.map_anim_slot_pool;
        var tid: u8 = 0;
        while (tid <= 20) : (tid += 1) {
            for ([_]u8{ 0, 1 }) |rain| {
                const seedT = struct {
                    fn f(sp: u32, t: u8, r: u8) void {
                        resetWram();
                        _ = seedMapDimensions(10, 10);
                        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, r);
                        rt.bus_write16(sp +% 0x14, 16);
                        rt.bus_write16(sp +% 0x16, 32);
                        const cam = rt.bus_read32(types.addr.camera_state_ptr);
                        const row_off = rt.bus_read16(cam +% types.MapWorkspace.row_table_off +% (2 << 1));
                        rt.bus_write8(cam +% types.MapWorkspace.fog_overlay_layer_off +% row_off +% 1, t);
                    }
                }.f;

                seedT(slot_ptr, tid, rain);
                const nat_sea = turn.isUnitAnimSlotOnSeaTileNative(slot_ptr);
                const nat_sfx = turn.selectUnitMoveSfxIdNative(slot_ptr);

                seedT(slot_ptr, tid, rain);
                const int_sea: u8 = @truncate(runInterp(0x08035BE0, .{ slot_ptr, 0, 0, 0 }));
                const int_sfx: u16 = @truncate(runInterp(0x08035C54, .{ slot_ptr, 0, 0, 0 }));

                try std.testing.expectEqual(int_sea, nat_sea);
                try std.testing.expectEqual(int_sfx, nat_sfx);
            }
        }
    }

    // 6. SFX helpers: fadeUnitLoopSfxProcNative (0x08035D64), playUnitAnimSlotSfxNative (0x08035DD0),
    //    stopUnitAnimSlotSfxNative (0x08035E38), startUnitAnimSlotLoopSfxNative (0x08035E74),
    //    startUnitAnimSlotSfxOrStepNative (0x08035EE4), stepUnitAnimSlotStepSfxNative (0x08035F58)
    {
        for ([_]i16{ 0, 0x280 }) |tmr| {
            const p = types.addr.proc_table;
            const seedF = struct {
                fn f(proc_addr: u32, t: i16) void {
                    resetWram();
                    rt.bus_write16(proc_addr +% 0x1E, @bitCast(t));
                    rt.bus_write32(proc_addr +% 8, 0x0803_5D65);
                    rt.bus_write32(types.addr.m4a_player_sfx_a +% 0x34, 0x6873_6D53);
                    rt.bus_write8(types.addr.m4a_player_sfx_a +% 8, 1);
                    rt.bus_write32(types.addr.m4a_player_sfx_a +% 0x2C, 0x0300_6500);
                    rt.bus_write8(0x0300_6500, 0x80);
                }
            }.f;

            seedF(p, tmr);
            turn.fadeUnitLoopSfxProcNative(p);
            const nat_idle = rt.bus_read32(p +% 8);
            const nat_t1e = rt.bus_read16(p +% 0x1E);
            const nat_vol = rt.bus_read8(0x0300_6500 +% 0xB);

            seedF(p, tmr);
            _ = runInterp(0x08035D64, .{ p, 0, 0, 0 });
            const int_idle = rt.bus_read32(p +% 8);
            const int_t1e = rt.bus_read16(p +% 0x1E);
            const int_vol = rt.bus_read8(0x0300_6500 +% 0xB);

            try std.testing.expectEqual(int_idle, nat_idle);
            try std.testing.expectEqual(int_t1e, nat_t1e);
            try std.testing.expectEqual(int_vol, nat_vol);
        }

        const slot_ptr: u32 = types.addr.map_anim_slot_pool;
        for ([_]u8{ 0, 1, 2, 3, 29 }) |stype| {
            const seedSfx = struct {
                fn f(sp: u32, st: u8) void {
                    resetWram();
                    _ = seedMapDimensions(10, 10);
                    rt.bus_write16(0x0300_00E8, 1);
                    rt.bus_write8(sp +% 9, st);
                    rt.bus_write8(sp +% 0xC, 1);
                    rt.bus_write16(sp +% 0x14, 16);
                    rt.bus_write16(sp +% 0x16, 16);
                    const cam = rt.bus_read32(types.addr.camera_state_ptr);
                    const row_off = rt.bus_read16(cam +% types.MapWorkspace.row_table_off +% (1 << 1));
                    rt.bus_write8(cam +% types.MapWorkspace.fog_overlay_layer_off +% row_off +% 1, 1);
                }
            }.f;

            inline for (.{
                .{ .nat = turn.playUnitAnimSlotSfxNative, .addr = 0x08035DD0 },
                .{ .nat = turn.stopUnitAnimSlotSfxNative, .addr = 0x08035E38 },
                .{ .nat = turn.startUnitAnimSlotLoopSfxNative, .addr = 0x08035E74 },
                .{ .nat = turn.startUnitAnimSlotSfxOrStepNative, .addr = 0x08035EE4 },
                .{ .nat = turn.stepUnitAnimSlotStepSfxNative, .addr = 0x08035F58 },
            }) |pair| {
                seedSfx(slot_ptr, stype);
                pair.nat(slot_ptr);
                var nat_procs: [0xC0]u8 = undefined;
                readBytes(types.addr.proc_table, &nat_procs);
                const nat_e8 = rt.bus_read16(0x0300_00E8);

                seedSfx(slot_ptr, stype);
                _ = runInterp(pair.addr, .{ slot_ptr, 0, 0, 0 });
                var int_procs: [0xC0]u8 = undefined;
                readBytes(types.addr.proc_table, &int_procs);
                const int_e8 = rt.bus_read16(0x0300_00E8);

                try std.testing.expectEqual(int_e8, nat_e8);
                try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
            }
        }
    }

    // 7. turn.stepUnitMoveAnimScriptNative (0x08035F80) across opcodes -1..10
    {
        const script_addr: u32 = 0x0201_FC00;
        const cases = [_]struct { script: [2]u8, prev_dir: i8 }{
            .{ .script = .{ 0xFF, 0 }, .prev_dir = 0 }, // -1: end loop / start sfx
            .{ .script = .{ 1, 0 }, .prev_dir = 0 }, // 1: step direction
            .{ .script = .{ 4, 0 }, .prev_dir = 1 }, // 4: PathDir.end
            .{ .script = .{ 6, 4 }, .prev_dir = 0 }, // 6: face dir (6-5=1), then 4 (end)
            .{ .script = .{ 9, 7 }, .prev_dir = 0 }, // 9: imm sleep 7
            .{ .script = .{ 10, 0 }, .prev_dir = 0 }, // 10: capture/supply popup + link pkt
        };
        for (cases) |tc| {
            const seedVm = struct {
                fn f(sa: u32, sc: [2]u8, pdir: i8) void {
                    resetWram();
                    _ = seedMapDimensions(15, 12);
                    rt.bus_write16(types.addr.active_proc_idx, 1);
                    rt.bus_write16(types.addr.active_cursor_state, 1);
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, 1);
                    rt.bus_write16(types.addr.turn_phase, 5);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 8, 0x03);
                    const ent = rt.bus_read32(types.addr.entity_table_ptr);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% types.UnitEntity.flags_1c_off, 2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1B, 1);

                    const slot_addr: u32 = types.addr.map_anim_slot_pool;
                    const unit_ptr = rt.bus_read32(types.addr.unit_list_ptr);
                    rt.bus_write32(slot_addr +% 0x0, unit_ptr);
                    rt.bus_write32(slot_addr +% 0x4, sa);
                    rt.bus_write8(slot_addr +% 0x8, 2);
                    rt.bus_write8(slot_addr +% 0x9, 1);
                    rt.bus_write8(slot_addr +% 0xB, @bitCast(pdir));
                    rt.bus_write16(slot_addr +% 0x14, 32);
                    rt.bus_write16(slot_addr +% 0x16, 48);

                    const p = types.addr.proc_table +% types.proc_slot_stride;
                    rt.bus_write32(p +% 0x18, slot_addr);
                    rt.bus_write16(p +% 0x26, 0);

                    const anim = types.addr.anim_pool;
                    rt.bus_write32(anim +% 0x48, sa +% 0x10);
                    rt.bus_write32(sa +% 0x10 +% 4, 0x0828_CFD0);
                    rt.bus_write32(sa +% 0x10 +% 8, 0x0828_CFD4);

                    rt.bus_write8(sa +% 0, sc[0]);
                    rt.bus_write8(sa +% 1, sc[1]);
                    // 0x08018BA8 scans 0x03004520[i*8] until 0xFF sentinel; zeroed IWRAM would wrap u8 forever.
                    rt.bus_write8(0x0300_4520, 0xFF);
                }
            }.f;

            seedVm(script_addr, tc.script, tc.prev_dir);
            turn.stepUnitMoveAnimScriptNative();
            var nat_slot: [types.map_anim_slot_stride]u8 = undefined;
            readBytes(types.addr.map_anim_slot_pool, &nat_slot);
            var nat_anim: [types.anim_slot_stride]u8 = undefined;
            readBytes(types.addr.anim_pool, &nat_anim);

            seedVm(script_addr, tc.script, tc.prev_dir);
            _ = runInterp(0x08035F80, .{ 0, 0, 0, 0 });
            var int_slot: [types.map_anim_slot_stride]u8 = undefined;
            readBytes(types.addr.map_anim_slot_pool, &int_slot);
            var int_anim: [types.anim_slot_stride]u8 = undefined;
            readBytes(types.addr.anim_pool, &int_anim);

            try std.testing.expectEqualSlices(u8, &int_slot, &nat_slot);
            try std.testing.expectEqualSlices(u8, &int_anim, &nat_anim);
        }
    }
}

test "oracle 9I.4-reg: M2.4 remediation regressions (RX loop, 0x3B merge, UI tilemaps/procs, SFX procs, day-limit tiebreak)" {
    ensureInit();

    // 1. state.processLinkIncomingPacketsNative (0x08030DF8):
    //    - 2 queued 0x3F packets in slot 1 (first matches seq, second mismatches) -> tail == 5 (1 packet/slot)
    //    - 2 queued 0x2C packets in slot 1 (tm+4 == 5 -> 0x36, tm+4 == 6 -> 0x35, disconnected) -> tail == 5, full ring/scratch/names parity
    //    - 0x3B save-merge (pkt_len == 0x84) -> link_merged_save_buf & link_player_ack_mask parity
    //    - 0x3E self-sender loops to next packet in slot, remote-sender breaks
    {
        const appendToRecvSlot = struct {
            fn f(slot: u32, pkt_bytes: []const u8) void {
                const tmp: u32 = 0x0201_FE40;
                const saved_head = rt.bus_read16(types.addr.link_send_head_idx);
                const saved_tail = rt.bus_read16(types.addr.link_send_tail_idx);
                rt.bus_write16(types.addr.link_send_head_idx, 0);
                rt.bus_write16(types.addr.link_send_tail_idx, 0);
                writeBytes(tmp, pkt_bytes);
                _ = state.enqueueLinkSendPacketNative(tmp, @intCast(pkt_bytes.len));
                const cnt = rt.bus_read16(types.addr.link_send_tail_idx);
                var w_idx = rt.bus_read16(types.addr.link_recv_write_idx +% (slot << 1));
                var idx: u16 = 0;
                while (idx < cnt) : (idx += 1) {
                    const w = rt.bus_read16(types.addr.link_send_ring_buf +% (@as(u32, idx) << 1));
                    rt.bus_write16(types.addr.link_recv_ring_buf +% (slot << 1) +% (@as(u32, w_idx) << 3), w);
                    w_idx = (w_idx +% 1) & 0x3FF;
                }
                rt.bus_write16(types.addr.link_recv_write_idx +% (slot << 1), w_idx);
                rt.bus_write16(types.addr.link_send_head_idx, saved_head);
                rt.bus_write16(types.addr.link_send_tail_idx, saved_tail);
            }
        }.f;

        // 1a. Two queued 0x3F packets in slot 1: first matches seq=0, second mismatches seq=99
        {
            const seed3f = struct {
                fn f(enq: *const fn (u32, []const u8) void) void {
                    resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write16(tm +% 4, 5);
                    rt.bus_write8(tm +% 1, 1);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write16(tm +% 0x24 +% 2, 0);

                    var pkt1 = std.mem.zeroes([26]u8);
                    pkt1[0] = 0x3F;
                    pkt1[1] = 1; // sender = 1
                    pkt1[2] = 0; // seq = 0 (match)
                    pkt1[3] = 0;
                    pkt1[4] = 0x42;
                    enq(1, &pkt1);

                    var pkt2 = std.mem.zeroes([26]u8);
                    pkt2[0] = 0x3F;
                    pkt2[1] = 1; // sender = 1
                    pkt2[2] = 99; // seq = 99 (mismatch)
                    pkt2[3] = 0;
                    pkt2[4] = 0x77;
                    enq(1, &pkt2);
                }
            }.f;

            seed3f(appendToRecvSlot);
            state.processLinkIncomingPacketsNative();
            const nat_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            const nat_read1 = rt.bus_read16(types.addr.link_recv_read_idx +% 2);
            var nat_tm: [0x1C0]u8 = undefined;
            readBytes(rt.bus_read32(types.addr.turn_mode_ptr), &nat_tm);
            var nat_send: [32]u8 = undefined;
            readBytes(types.addr.link_send_ring_buf, &nat_send);

            seed3f(appendToRecvSlot);
            _ = runInterp(0x08030DF8, .{ 0, 0, 0, 0 });
            const int_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            const int_read1 = rt.bus_read16(types.addr.link_recv_read_idx +% 2);
            var int_tm: [0x1C0]u8 = undefined;
            readBytes(rt.bus_read32(types.addr.turn_mode_ptr), &int_tm);
            var int_send: [32]u8 = undefined;
            readBytes(types.addr.link_send_ring_buf, &int_send);

            try std.testing.expectEqual(@as(u16, 5), nat_tail);
            try std.testing.expectEqual(int_tail, nat_tail);
            try std.testing.expectEqual(int_read1, nat_read1);
            try std.testing.expectEqualSlices(u8, &int_tm, &nat_tm);
            try std.testing.expectEqualSlices(u8, &int_send, &nat_send);
        }

        // 1b. Two queued 0x2C packets in slot 1 with tm+4 == 5 (expects 0x36) and tm+4 == 6 (expects 0x35) -> breaks after first packet
        for ([_]u16{ 5, 6 }) |tm4_val| {
            const expected_tag: u8 = if (tm4_val <= 5) 0x36 else 0x35;
            const seed2c = struct {
                fn f(enq: *const fn (u32, []const u8) void, tm4: u16) void {
                    resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 0, 1);
                    rt.bus_write16(tm +% 4, tm4);
                    rt.bus_write8(tm +% 1, 1);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 9, 0x01); // slot 1 not yet connected

                    var p1 = std.mem.zeroes([26]u8);
                    p1[0] = 0x2C;
                    p1[1] = 1;
                    p1[2] = 1;
                    p1[6] = 'F';
                    p1[7] = '1';
                    enq(1, &p1);

                    var p2 = std.mem.zeroes([26]u8);
                    p2[0] = 0x2C;
                    p2[1] = 1;
                    p2[2] = 1;
                    p2[6] = 'S';
                    p2[7] = '2';
                    enq(1, &p2);
                }
            }.f;

            seed2c(appendToRecvSlot, tm4_val);
            state.processLinkIncomingPacketsNative();
            const nat_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var nat_scratch: [4]u8 = undefined;
            readBytes(types.addr.link_pkt_scratch_buf, &nat_scratch);
            var nat_names: [52]u8 = undefined;
            readBytes(types.addr.link_lobby_player_names, &nat_names);
            var nat_send: [0x400]u8 = undefined;
            readBytes(types.addr.link_send_ring_buf, &nat_send);

            seed2c(appendToRecvSlot, tm4_val);
            _ = runInterp(0x08030DF8, .{ 0, 0, 0, 0 });
            const int_tail = rt.bus_read16(types.addr.link_send_tail_idx);
            var int_scratch: [4]u8 = undefined;
            readBytes(types.addr.link_pkt_scratch_buf, &int_scratch);
            var int_names: [52]u8 = undefined;
            readBytes(types.addr.link_lobby_player_names, &int_names);
            var int_send: [0x400]u8 = undefined;
            readBytes(types.addr.link_send_ring_buf, &int_send);

            try std.testing.expectEqual(@as(u16, 5), nat_tail);
            try std.testing.expectEqual(int_tail, nat_tail);
            try std.testing.expectEqual(expected_tag, nat_scratch[0]);
            try std.testing.expectEqual(expected_tag, nat_send[6]);
            try std.testing.expectEqualSlices(u8, &int_scratch, &nat_scratch);
            try std.testing.expectEqualSlices(u8, &int_names, &nat_names);
            try std.testing.expectEqualSlices(u8, &int_send, &nat_send);
        }

        // 1c. 0x3B save-merge (pkt_len == 0x84)
        {
            const seed3b = struct {
                fn f(enq: *const fn (u32, []const u8) void) void {
                    resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write16(tm +% 4, 5);
                    rt.bus_write8(tm +% 1, 1);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 9, 0x03);
                    // Pre-seed bitmask bytes in link_merged_save_buf to verify OR merge
                    rt.bus_write8(types.addr.link_merged_save_buf +% 0, 0x01);
                    rt.bus_write8(types.addr.link_merged_save_buf +% 3, 0x02);
                    rt.bus_write8(types.addr.link_merged_save_buf +% 6, 0x04);

                    var pkt = std.mem.zeroes([0x84]u8);
                    pkt[0] = 0x3B;
                    pkt[1] = 1;
                    var i: usize = 4;
                    while (i < 0x84) : (i += 1) {
                        pkt[i] = @truncate(i +% 0x10);
                    }
                    enq(1, &pkt);
                }
            }.f;

            seed3b(appendToRecvSlot);
            state.processLinkIncomingPacketsNative();
            const nat_ack = rt.bus_read8(types.addr.link_player_ack_mask);
            var nat_save: [0x120]u8 = undefined;
            readBytes(types.addr.link_merged_save_buf, &nat_save);

            seed3b(appendToRecvSlot);
            _ = runInterp(0x08030DF8, .{ 0, 0, 0, 0 });
            const int_ack = rt.bus_read8(types.addr.link_player_ack_mask);
            var int_save: [0x120]u8 = undefined;
            readBytes(types.addr.link_merged_save_buf, &int_save);

            try std.testing.expectEqual(@as(u8, 0x02), nat_ack);
            try std.testing.expectEqual(int_ack, nat_ack);
            try std.testing.expectEqualSlices(u8, &int_save, &nat_save);
        }

        // 1d. 0x3E self-sender loops to next packet in slot
        {
            const seed3e = struct {
                fn f(enq: *const fn (u32, []const u8) void) void {
                    resetWram();
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write16(tm +% 4, 5);
                    rt.bus_write8(tm +% 1, 1);
                    rt.bus_write8(tm +% 6, 0); // my_slot = 0
                    rt.bus_write8(tm +% 9, 0x03);
                    rt.bus_write16(tm +% 0x22, 4);
                    rt.bus_write8(types.addr.ai_turn_flag_48c4, 1);

                    enq(1, &[_]u8{ 0x3E, 0x00, 0x05, 0x00 }); // self-sender -> continue
                    enq(1, &[_]u8{ 0x3E, 0x01, 0x05, 0x00 }); // remote sender, seq == 4+1 -> ack + break
                }
            }.f;

            seed3e(appendToRecvSlot);
            state.processLinkIncomingPacketsNative();
            const nat_1c = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1C);
            const nat_read1 = rt.bus_read16(types.addr.link_recv_read_idx +% 2);

            seed3e(appendToRecvSlot);
            _ = runInterp(0x08030DF8, .{ 0, 0, 0, 0 });
            const int_1c = rt.bus_read8(rt.bus_read32(types.addr.turn_mode_ptr) +% 0x1C);
            const int_read1 = rt.bus_read16(types.addr.link_recv_read_idx +% 2);

            try std.testing.expectEqual(int_1c, nat_1c);
            try std.testing.expectEqual(int_read1, nat_read1);
        }
    }

    // 2. UI link screens & progress bars (bg_tilemap_buffer, bg2_reach_tilemap_buf, proc_table)
    {
        // 2a. openLinkMapSelectConfirmScreenProcNative (0x08033918)
        for ([_]u8{ 0, 1 }) |ov_slot| {
            const seedConfirm = struct {
                fn f(oslot: u8) void {
                    resetWram();
                    rt.bus_write8(0x0300_2F80, 1);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write16(ov +% 0, 0);
                    rt.bus_write8(ov +% 8, 1);
                    rt.bus_write8(ov +% 9, oslot);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(types.addr.active_proc_idx, 0);
                }
            }.f;

            seedConfirm(ov_slot);
            ui.openLinkMapSelectConfirmScreenProcNative();
            var nat_bg1: [0x800]u8 = undefined;
            var nat_bg2: [0x800]u8 = undefined;
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.bg_tilemap_buffer, &nat_bg1);
            readBytes(types.addr.bg2_reach_tilemap_buf, &nat_bg2);
            readBytes(types.addr.proc_table, &nat_procs);
            const nat_ov0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));

            seedConfirm(ov_slot);
            _ = runInterp(0x08033918, .{ 0, 0, 0, 0 });
            var int_bg1: [0x800]u8 = undefined;
            var int_bg2: [0x800]u8 = undefined;
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.bg_tilemap_buffer, &int_bg1);
            readBytes(types.addr.bg2_reach_tilemap_buf, &int_bg2);
            readBytes(types.addr.proc_table, &int_procs);
            const int_ov0 = rt.bus_read16(rt.bus_read32(types.addr.map_overlay_ptr));

            try std.testing.expectEqual(int_ov0, nat_ov0);
            try std.testing.expectEqualSlices(u8, &int_bg1, &nat_bg1);
            try std.testing.expectEqualSlices(u8, &int_bg2, &nat_bg2);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }

        // 2b. renderLinkSlotPanelNative (0x08033D38)
        for ([_]u8{ 1, 2 }) |cnt| {
            for ([_]u16{ 0, 1 }) |slot| {
                const seedRender = struct {
                    fn f(c: u8, s: u16) void {
                        resetWram();
                        rt.bus_write16(0x0300_6724, 0x4770);
                        rt.bus_write8(0x0300_2F80, 1);
                        const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                        rt.bus_write8(ov +% 0xC, c);
                        rt.bus_write16(ov +% 4, s);
                        rt.bus_write16(ov +% 0xE, 0x30);
                        rt.bus_write32(types.addr.frame_gate_mask, 8);
                        writeBytes(types.addr.link_player_name_buf, "ANDY\x00");
                        writeBytes(types.addr.link_player_name_buf +% 19, "MAX\x00");
                    }
                }.f;

                seedRender(cnt, slot);
                ui.renderLinkSlotPanelNative();
                var nat_bg2: [0x800]u8 = undefined;
                var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
                readBytes(types.addr.bg2_reach_tilemap_buf, &nat_bg2);
                readBytes(types.addr.proc_table, &nat_procs);
                const nat_hofs = rt.bus_read16(types.addr.bg0_hofs_shadow);
                const nat_vofs = rt.bus_read16(types.addr.bg0_vofs_shadow);

                seedRender(cnt, slot);
                _ = runInterp(0x08033D38, .{ 0, 0, 0, 0 });
                var int_bg2: [0x800]u8 = undefined;
                var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
                readBytes(types.addr.bg2_reach_tilemap_buf, &int_bg2);
                readBytes(types.addr.proc_table, &int_procs);
                const int_hofs = rt.bus_read16(types.addr.bg0_hofs_shadow);
                const int_vofs = rt.bus_read16(types.addr.bg0_vofs_shadow);

                try std.testing.expectEqual(int_hofs, nat_hofs);
                try std.testing.expectEqual(int_vofs, nat_vofs);
                try std.testing.expectEqualSlices(u8, &int_bg2, &nat_bg2);
                try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
            }
        }

        // 2c. drawLinkPlayerNameHeaderNative (0x08033BFC) checking bg_tilemap_buffer & proc_table (ov_slot != local_slot)
        for ([_]u8{ 0, 1 }) |ov_slot| {
            const seedHdr = struct {
                fn f(oslot: u8) void {
                    resetWram();
                    rt.bus_write8(0x0300_2F80, 1);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write16(ov +% 4, 0);
                    rt.bus_write8(ov +% 9, oslot);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(0x0201_F9F0 +% 0x15, 0);
                    writeBytes(types.addr.link_player_name_buf, "ANDY\x00");
                }
            }.f;

            seedHdr(ov_slot);
            ui.drawLinkPlayerNameHeaderNative();
            var nat_bg1: [0x800]u8 = undefined;
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.bg_tilemap_buffer, &nat_bg1);
            readBytes(types.addr.proc_table, &nat_procs);

            seedHdr(ov_slot);
            _ = runInterp(0x08033BFC, .{ 0, 0, 0, 0 });
            var int_bg1: [0x800]u8 = undefined;
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.bg_tilemap_buffer, &int_bg1);
            readBytes(types.addr.proc_table, &int_procs);

            try std.testing.expectEqualSlices(u8, &int_bg1, &nat_bg1);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }

        // 2d. openLinkPlayerListScreenProcNative (0x08033EB4)
        for ([_]u8{ 0, 1 }) |ov_slot| {
            const seedList = struct {
                fn f(oslot: u8) void {
                    resetWram();
                    rt.bus_write8(0x0300_2F80, 1);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write8(ov +% 9, oslot);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    // Save slot 0 valid (full 16-byte name to keep stack deterministic), slot 1 empty (0xFF), slot 2 valid
                    rt.bus_write8(0x0201_F9F0 +% (0 << 6) +% 0x15, 0);
                    writeBytes(0x0201_F9F0 +% (0 << 6) +% 4, "PLAYER_ZERO_0001");
                    rt.bus_write8(0x0201_F9F0 +% (1 << 6) +% 0x15, 0xFF);
                    rt.bus_write8(0x0201_F9F0 +% (2 << 6) +% 0x15, 0);
                    writeBytes(0x0201_F9F0 +% (2 << 6) +% 4, "PLAYER_TWO_00002");
                }
            }.f;

            seedList(ov_slot);
            ui.openLinkPlayerListScreenProcNative();
            var nat_bg1: [0x800]u8 = undefined;
            var nat_bg2: [0x800]u8 = undefined;
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            var nat_counts: [4]u8 = undefined;
            readBytes(types.addr.bg_tilemap_buffer, &nat_bg1);
            readBytes(types.addr.bg2_reach_tilemap_buf, &nat_bg2);
            readBytes(types.addr.proc_table, &nat_procs);
            readBytes(types.addr.link_player_ready_counts, &nat_counts);

            seedList(ov_slot);
            _ = runInterp(0x08033EB4, .{ 0, 0, 0, 0 });
            var int_bg1: [0x800]u8 = undefined;
            var int_bg2: [0x800]u8 = undefined;
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            var int_counts: [4]u8 = undefined;
            readBytes(types.addr.bg_tilemap_buffer, &int_bg1);
            readBytes(types.addr.bg2_reach_tilemap_buf, &int_bg2);
            readBytes(types.addr.proc_table, &int_procs);
            readBytes(types.addr.link_player_ready_counts, &int_counts);

            try std.testing.expectEqualSlices(u8, &int_counts, &nat_counts);
            try std.testing.expectEqualSlices(u8, &int_bg1, &nat_bg1);
            try std.testing.expectEqualSlices(u8, &int_bg2, &nat_bg2);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }

        // 2e. drawMapLoadingProgressBarProcNative (0x08033188) & tickSaveProgressBarProcNative (0x0803329C)
        for ([_]u16{ 0, 50, 100 }) |pct| {
            const seedBar = struct {
                fn f(p: u16) void {
                    resetWram();
                    rt.bus_write16(0x0300_6724, 0x4770);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write16(ov +% 0xA, p);
                }
            }.f;

            seedBar(pct);
            ui.drawMapLoadingProgressBarProcNative();
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &nat_procs);

            seedBar(pct);
            _ = runInterp(0x08033188, .{ 0, 0, 0, 0 });
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &int_procs);

            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }
        for ([_]u32{ 0, 1, 8 }) |fmask| {
            const seedSaveBar = struct {
                fn f(fm: u32) void {
                    resetWram();
                    rt.bus_write16(0x0300_6724, 0x4770);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write16(ov +% 0xA, 20);
                    rt.bus_write32(types.addr.frame_gate_mask, fm);
                    const p = types.addr.proc_table +% types.proc_slot_stride;
                    rt.bus_write16(p +% 0x1E, 100);
                    rt.bus_write16(p +% 0x20, 40);
                }
            }.f;

            const proc_ptr = types.addr.proc_table +% types.proc_slot_stride;
            seedSaveBar(fmask);
            ui.tickSaveProgressBarProcNative(proc_ptr);
            const nat_x = rt.bus_read16(proc_ptr +% 0x1E);
            const nat_tgt = rt.bus_read16(proc_ptr +% 0x22);

            seedSaveBar(fmask);
            _ = runInterp(0x0803329C, .{ proc_ptr, 0, 0, 0 });
            const int_x = rt.bus_read16(proc_ptr +% 0x1E);
            const int_tgt = rt.bus_read16(proc_ptr +% 0x22);

            try std.testing.expectEqual(int_x, nat_x);
            try std.testing.expectEqual(int_tgt, nat_tgt);
        }
    }

    // 3. SFX proc_table parity with 0x0300_00E8 = 1 (stepLinkLobbySlotCursorNative & stepUnitMoveAnimScriptNative op 10)
    {
        const input_buf: u32 = 0x0201_FC80;
        for ([_]u16{ 0x0040, 0x0080 }) |btn| {
            const seedCur = struct {
                fn f(b: u16, ibuf: u32) void {
                    resetWram();
                    rt.bus_write8(0x0300_00E8, 1);
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                    rt.bus_write16(ibuf +% 4, b);
                    rt.bus_write16(ibuf +% 8, b);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 0, 1);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 1, 1);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 2, 1);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write16(ov +% 4, 0);
                    rt.bus_write16(ov +% 6, 0);
                    rt.bus_write8(ov +% 0xA, 0);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 8, 0x07);
                    rt.bus_write8(tm +% 9, 0x07);
                }
            }.f;

            seedCur(btn, input_buf);
            turn.stepLinkLobbySlotCursorNative();
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &nat_procs);

            seedCur(btn, input_buf);
            _ = runInterp(0x080337A8, .{ 0, 0, 0, 0 });
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &int_procs);

            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }

        // stepUnitMoveAnimScriptNative op 10 with 0x0300_00E8 = 1
        {
            const script_addr: u32 = 0x0201_FC00;
            const seedVm10 = struct {
                fn f(sa: u32) void {
                    resetWram();
                    rt.bus_write8(0x0300_00E8, 1);
                    _ = seedMapDimensions(15, 12);
                    rt.bus_write16(types.addr.active_proc_idx, 1);
                    rt.bus_write16(types.addr.active_cursor_state, 1);
                    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, 1);
                    rt.bus_write16(types.addr.turn_phase, 5);
                    const tm = rt.bus_read32(types.addr.turn_mode_ptr);
                    rt.bus_write8(tm +% 6, 0);
                    rt.bus_write8(tm +% 8, 0x03);
                    const ent = rt.bus_read32(types.addr.entity_table_ptr);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% types.UnitEntity.flags_1c_off, 2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1B, 1);

                    const slot_addr: u32 = types.addr.map_anim_slot_pool;
                    const unit_ptr = rt.bus_read32(types.addr.unit_list_ptr);
                    rt.bus_write32(slot_addr +% 0x0, unit_ptr);
                    rt.bus_write32(slot_addr +% 0x4, sa);
                    rt.bus_write8(slot_addr +% 0x8, 2);
                    rt.bus_write8(slot_addr +% 0x9, 1);
                    rt.bus_write16(slot_addr +% 0x14, 32);
                    rt.bus_write16(slot_addr +% 0x16, 48);

                    const p = types.addr.proc_table +% types.proc_slot_stride;
                    rt.bus_write32(p +% 0x18, slot_addr);
                    rt.bus_write16(p +% 0x26, 0);

                    const anim = types.addr.anim_pool;
                    rt.bus_write32(anim +% 0x48, sa +% 0x10);
                    rt.bus_write32(sa +% 0x10 +% 4, 0x0828_CFD0);
                    rt.bus_write32(sa +% 0x10 +% 8, 0x0828_CFD4);
                    rt.bus_write8(sa +% 0, 10);
                    rt.bus_write8(0x0300_4520, 0xFF);
                }
            }.f;

            seedVm10(script_addr);
            turn.stepUnitMoveAnimScriptNative();
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &nat_procs);

            seedVm10(script_addr);
            _ = runInterp(0x08035F80, .{ 0, 0, 0, 0 });
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &int_procs);

            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }

        // Remaining 7 SFX sites with 0x0300_00E8 = 1:
        // tickLinkLobbyReadyProcNative (0x080330AC), handleLinkSelectInputProcNative (0x0803375C),
        // stepLinkSlotSlideInProcNative (0x08033AB8), stepLinkSlotPageSwitchNative (0x08033C90),
        // handleLinkSlotConfirmProcNative (0x0803402C)
        {
            const seedReady = struct {
                fn f(ibuf: u32) void {
                    resetWram();
                    rt.bus_write8(0x0300_00E8, 1);
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                    rt.bus_write16(ibuf +% 4, 2);
                }
            }.f;
            seedReady(input_buf);
            _ = turn.tickLinkLobbyReadyProcNative();
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &nat_procs);
            seedReady(input_buf);
            _ = runInterp(0x080330AC, .{ 0, 0, 0, 0 });
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &int_procs);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }
        for ([_]u16{ 2, 1 }) |btn| {
            const seedSel = struct {
                fn f(b: u16, ibuf: u32) void {
                    resetWram();
                    rt.bus_write8(0x0300_00E8, 1);
                    rt.bus_write8(types.addr.active_proc_idx, 1);
                    rt.bus_write16(types.addr.proc_table +% types.proc_slot_stride +% 0x12, 1);
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                    rt.bus_write16(ibuf +% 4, b);
                    rt.bus_write16(rt.bus_read32(types.addr.map_overlay_ptr) +% 4, 2);
                }
            }.f;
            seedSel(btn, input_buf);
            turn.handleLinkSelectInputProcNative();
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &nat_procs);
            seedSel(btn, input_buf);
            _ = runInterp(0x0803375C, .{ 0, 0, 0, 0 });
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &int_procs);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }
        {
            const seedSlideSfx = struct {
                fn f() void {
                    resetWram();
                    rt.bus_write8(0x0300_00E8, 1);
                    rt.bus_write8(types.addr.active_proc_idx, 1);
                    rt.bus_write16(types.addr.proc_table +% types.proc_slot_stride +% 0x12, 1);
                    const ov = rt.bus_read32(types.addr.map_overlay_ptr);
                    rt.bus_write16(ov +% 0xA, 1);
                    rt.bus_write8(ov +% 0x10, 1);
                }
            }.f;
            seedSlideSfx();
            ui.stepLinkSlotSlideInProcNative();
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &nat_procs);
            seedSlideSfx();
            _ = runInterp(0x08033AB8, .{ 0, 0, 0, 0 });
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &int_procs);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }
        {
            const seedPageSfx = struct {
                fn f(ibuf: u32) void {
                    resetWram();
                    rt.bus_write8(0x0300_00E8, 1);
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                    rt.bus_write16(ibuf +% 4, 0x0010);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 0, 1);
                    rt.bus_write8(types.addr.link_player_ready_counts +% 1, 1);
                    rt.bus_write16(rt.bus_read32(types.addr.map_overlay_ptr) +% 4, 0);
                }
            }.f;
            seedPageSfx(input_buf);
            ui.stepLinkSlotPageSwitchNative();
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &nat_procs);
            seedPageSfx(input_buf);
            _ = runInterp(0x08033C90, .{ 0, 0, 0, 0 });
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &int_procs);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }
        for ([_]u16{ 2, 1 }) |btn| {
            const seedConfirmSfx = struct {
                fn f(b: u16, ibuf: u32) void {
                    resetWram();
                    rt.bus_write8(0x0300_00E8, 1);
                    rt.bus_write8(types.addr.active_proc_idx, 1);
                    rt.bus_write16(types.addr.proc_table +% types.proc_slot_stride +% 0x12, 1);
                    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, ibuf);
                    rt.bus_write16(ibuf +% 4, b);
                }
            }.f;
            seedConfirmSfx(btn, input_buf);
            ui.handleLinkSlotConfirmProcNative();
            var nat_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &nat_procs);
            seedConfirmSfx(btn, input_buf);
            _ = runInterp(0x0803402C, .{ 0, 0, 0, 0 });
            var int_procs: [40 * types.proc_slot_stride]u8 = undefined;
            readBytes(types.addr.proc_table, &int_procs);
            try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        }
    }

    // 4. turn.checkDayLimitAndResolveVictoryNative (0x08034D68) tiebreak & non-wrap coverage
    {
        for ([_]struct { active: u16, p1: u8, p2: u8 }{
            .{ .active = 2, .p1 = 5, .p2 = 3 }, // wrap + non-tie (army 2 loses)
            .{ .active = 2, .p1 = 4, .p2 = 4 }, // wrap + exact tie (neither loses)
            .{ .active = 1, .p1 = 5, .p2 = 3 }, // no wrap -> turn_phase = 2
        }) |tc| {
            const seedDay = struct {
                fn f(active: u16, p1: u8, p2: u8) void {
                    resetWram();
                    rt.bus_write8(types.addr.battle_ui_state +% 0x30, 5);
                    rt.bus_write16(types.addr.day_counter, 5);
                    rt.bus_write16(types.addr.active_cursor_state, active);
                    const ent = rt.bus_read32(types.addr.entity_table_ptr);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x1B, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x10, p1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 1 +% 0x26, 1);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x1B, 2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x10, p2);
                    rt.bus_write8(ent +% @as(u32, types.entity_stride) * 2 +% 0x26, 2);
                    rt.bus_write8(types.addr.army_alive_table +% 1, 1);
                    rt.bus_write8(types.addr.army_alive_table +% 2, 1);
                }
            }.f;

            seedDay(tc.active, tc.p1, tc.p2);
            turn.checkDayLimitAndResolveVictoryNative();
            const nat_phase = rt.bus_read16(types.addr.turn_phase);
            const nat_flag = rt.bus_read16(types.addr.script_flag_2f44);
            const ent_n = rt.bus_read32(types.addr.entity_table_ptr);
            const nat_def1 = rt.bus_read16(ent_n +% @as(u32, types.entity_stride) * 1 +% 0x14);
            const nat_def2 = rt.bus_read16(ent_n +% @as(u32, types.entity_stride) * 2 +% 0x14);

            seedDay(tc.active, tc.p1, tc.p2);
            _ = runInterp(0x08034D68, .{ 0, 0, 0, 0 });
            const int_phase = rt.bus_read16(types.addr.turn_phase);
            const int_flag = rt.bus_read16(types.addr.script_flag_2f44);
            const ent_i = rt.bus_read32(types.addr.entity_table_ptr);
            const int_def1 = rt.bus_read16(ent_i +% @as(u32, types.entity_stride) * 1 +% 0x14);
            const int_def2 = rt.bus_read16(ent_i +% @as(u32, types.entity_stride) * 2 +% 0x14);

            try std.testing.expectEqual(int_phase, nat_phase);
            try std.testing.expectEqual(int_flag, nat_flag);
            try std.testing.expectEqual(int_def1, nat_def1);
            try std.testing.expectEqual(int_def2, nat_def2);
        }
    }
}

test {
    _ = @import("oracle_ai_test.zig");
}
