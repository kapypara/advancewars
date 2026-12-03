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

test "oracle 9I.1b1: CO Power leaf predicates, area damage, and fade procs" {
    oracle.resetWram();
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
                oracle.runInterp(0x0801C1CC, .{ uptr, 0, 0, 0 }) != 0,
                co.isCoPowerDirectCombatUnitNative(uptr),
            );
            try std.testing.expectEqual(
                oracle.runInterp(0x0801C1FC, .{ uptr, 0, 0, 0 }) != 0,
                co.isCoPowerIndirectUnitNative(uptr),
            );
            try std.testing.expectEqual(
                oracle.runInterp(0x0801C224, .{ uptr, 0, 0, 0 }) != 0,
                co.isCoPowerFootUnitNative(uptr),
            );
            try std.testing.expectEqual(
                oracle.runInterp(0x0801C240, .{ uptr, 0, 0, 0 }) != 0,
                co.isCoPowerActedNonFootUnitNative(uptr),
            );
        }
    }

    // 2. applyAreaDamageAtTile (0x0801C94C)
    const ws = oracle.seedMapDimensions(8, 6);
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
        _ = oracle.runInterp(0x0801C94C, .{ @bitCast(c.x), @bitCast(c.y), @bitCast(c.dmg), 0 });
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
        _ = oracle.runInterp(if (fc.is_out) @as(u32, 0x0801C888) else 0x0801C8CC, .{ proc_ptr, 0, 0, 0 });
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
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(10, 8);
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
    oracle.readBytes(grid_buf, &nat_grid);

    seedRing(ws, grid_buf);
    _ = oracle.runInterp(0x0801D3C0, .{ 0, 0, 0, 0 });
    oracle.readBytes(grid_buf, &int_grid);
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
            oracle.readBytes(grid_buf, &nat_grid);

            pathfinding.fillMapByteLayerNative(grid_buf, 0xAA);
            _ = oracle.runInterp(0x0801E4A0, .{ 4, 4, @bitCast(@as(i32, rad)), mark });
            oracle.readBytes(grid_buf, &int_grid);
            try std.testing.expectEqualSlices(u8, &int_grid, &nat_grid);
        }
    }

    // 2b. markUnitAttackableTargetsAtTile across Tank(5), Artillery(10), Rockets(11) & Andy(1)/Grit(2) CO range bonuses
    for ([_]u8{ 0, 1 }) |co_en| {
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, co_en);
        for ([_]u8{ 1, 2 }) |co_id| { // Andy vs Grit (+1/+2 indirect range)
            for ([_]u8{ 0, 1 }) |pwr| {
                _ = oracle.seedEntity(1, co_id, pwr, 0);
                _ = oracle.seedEntity(2, 0, 0, 0);
                for ([_]u8{ 5, 10, 11 }) |utype| {
                    rt.bus_write8(u_atk, utype);
                    pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
                    pathfinding.markUnitAttackableTargetsAtTileNative(4, 4, u_atk);
                    oracle.readBytes(grid_buf, &nat_grid);

                    pathfinding.fillMapByteLayerNative(grid_buf, 0xFF);
                    _ = oracle.runInterp(0x0801E6E8, .{ 4, 4, u_atk, 0 });
                    oracle.readBytes(grid_buf, &int_grid);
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
    oracle.resetWram();

    // 1. initDefaultTerrainLookupTableNative (0x0801F114)
    const lut_ptr = rt.bus_read32(types.addr.terrain_tile_lut_ptr);
    var nat_lut: [1024]u8 = undefined;
    var int_lut: [1024]u8 = undefined;
    const zeros: [1024]u8 = @splat(0);
    oracle.writeBytes(lut_ptr, &zeros);
    map.terrain.initDefaultTerrainLookupTableNative();
    oracle.readBytes(lut_ptr, &nat_lut);

    oracle.writeBytes(lut_ptr, &zeros);
    _ = oracle.runInterp(0x0801F114, .{ 0, 0, 0, 0 });
    oracle.readBytes(lut_ptr, &int_lut);
    try std.testing.expectEqualSlices(u8, &int_lut, &nat_lut);

    // 2. rebuildMapPropertyListsNative (0x0801F4B8)
    const ws = oracle.seedMapDimensions(8, 6);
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
        map.terrain.rebuildMapPropertyListsNative();
        oracle.readBytes(zone_tbl, &nat_zones);
        oracle.readBytes(types.addr.map_effect_overlay_list, &nat_overlays);
        oracle.readBytes(ws +% types.MapWorkspace.ai_zone_layer_off, &nat_layer);
        oracle.readBytes(entity_tbl, &nat_ents);
        const nat_flag47 = rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.neutral_hq_flag_off);

        seedProps(ws, with_prod);
        _ = oracle.runInterp(0x0801F4B8, .{ 0, 0, 0, 0 });
        oracle.readBytes(zone_tbl, &int_zones);
        oracle.readBytes(types.addr.map_effect_overlay_list, &int_overlays);
        oracle.readBytes(ws +% types.MapWorkspace.ai_zone_layer_off, &int_layer);
        oracle.readBytes(entity_tbl, &int_ents);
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
        map.terrain.countMapFactoriesAndCitiesNative(scratch_out_cities, scratch_out_factories);
        const nc = rt.bus_read8(scratch_out_cities);
        const nf = rt.bus_read8(scratch_out_factories);

        rt.bus_write8(scratch_out_cities, 0xFF);
        rt.bus_write8(scratch_out_factories, 0xFF);
        _ = oracle.runInterp(0x0801F34C, .{ scratch_out_cities, scratch_out_factories, 0, 0 });
        const ic = rt.bus_read8(scratch_out_cities);
        const inf = rt.bus_read8(scratch_out_factories);

        try std.testing.expectEqual(ic, nc);
        try std.testing.expectEqual(inf, nf);
    }

    // 3b. Standard ROM map (map_id = 0, Field Training 1)
    rt.bus_write32(types.addr.tile_info_proc_ptr, 0x0203_0000);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off, 0);
    map.terrain.countMapFactoriesAndCitiesNative(scratch_out_cities, scratch_out_factories);
    const std_nc = rt.bus_read8(scratch_out_cities);
    const std_nf = rt.bus_read8(scratch_out_factories);

    rt.bus_write8(scratch_out_cities, 0xFF);
    rt.bus_write8(scratch_out_factories, 0xFF);
    _ = oracle.runInterp(0x0801F34C, .{ scratch_out_cities, scratch_out_factories, 0, 0 });
    const std_ic = rt.bus_read8(scratch_out_cities);
    const std_inf = rt.bus_read8(scratch_out_factories);
    try std.testing.expectEqual(std_ic, std_nc);
    try std.testing.expectEqual(std_inf, std_nf);

    // 4. drawUnitMapMetaTileNative (0x0801FB14) via runInterpStack
    _ = oracle.seedEntity(1, 1, 0, 2); // Andy, visible ally flag
    _ = oracle.seedEntity(2, 2, 0, 0); // Grit, non-ally
    _ = oracle.seedEntity(3, 3, 0, 2); // Max, visible ally flag
    _ = oracle.seedEntity(4, 4, 0, 0); // Olaf, non-ally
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
        map.terrain.drawUnitMapMetaTileNative(bg_dst, mc.utype, mc.army_or_acted, mc.has_cargo, mc.facing_or_flag, mc.hp_disp, mc.submerged, mc.show_hp);
        const nat_t = readTile(bg_dst);

        clearTile(bg_dst);
        _ = oracle.runInterpStack(
            0x0801FB14,
            .{ bg_dst, mc.utype, mc.army_or_acted, mc.has_cargo },
            &.{ mc.facing_or_flag, mc.hp_disp, mc.submerged, mc.show_hp },
        );
        const int_t = readTile(bg_dst);
        try std.testing.expectEqual(int_t, nat_t);
    }
}

test "oracle 9I.1b2: battle hooks, daily fuel crash, next unacted unit, submerged visibility" {
    oracle.resetWram();

    // 1. applyTrainingDay2BonusStateNative (0x08022898)
    for ([_]u8{ 0, 1, 2, 3 }) |dflag| {
        rt.bus_write8(types.addr.battle_ui_state +% 0x3E, dflag);
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off, 10);
        battle.damage.applyTrainingDay2BonusStateNative();
        const nat_id = rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off);

        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off, 10);
        _ = oracle.runInterp(0x08022898, .{ 0, 0, 0, 0 });
        const int_id = rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off);
        try std.testing.expectEqual(int_id, nat_id);
    }

    // 2. noopBattleHookNative (0x080238B0)
    battle.damage.noopBattleHookNative();
    _ = oracle.runInterp(0x080238B0, .{ 0x1234, 0x5678, 0, 0 });

    // 3. consumeUnitDailyFuelAndCheckCrashNative (0x08023978)
    const ws = oracle.seedMapDimensions(8, 6);
    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const setFogTile = struct {
        fn f(map_ws: u32, x: u8, y: u8, val: u8) void {
            const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(map_ws, y));
            rt.bus_write8(types.MapWorkspace.tileAddrU8(map_ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row) +% x), val);
        }
    }.f;

    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write16(types.addr.active_army_owner_mask, 1 << 5);
    _ = oracle.seedEntity(1, 1, 0, 2); // Andy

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
        const nat_crash = battle.damage.consumeUnitDailyFuelAndCheckCrashNative(uptr);
        const nat_fuel = rt.bus_read8(uptr +% 6);

        seedFuel(ws, uptr, fc);
        const int_crash: u8 = @truncate(oracle.runInterp(0x08023978, .{ uptr, 0, 0, 0 }));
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
        const nat_ptr = battle.damage.findNextUnactedActiveArmyUnitNative();
        const nat_cnt = rt.bus_read16(types.addr.unit_active_count);

        seedUnits(unit_list, nc);
        const int_ptr = oracle.runInterp(0x08023AA8, .{ 0, 0, 0, 0 });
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
    _ = oracle.seedEntity(1, 1, 0, 2); // Army 1 ally (flags_1c & 2 != 0)
    _ = oracle.seedEntity(2, 2, 0, 0); // Army 2 enemy (flags_1c & 2 == 0)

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

        const nat_v = battle.damage.isUnitVisibleWithAlliesNative(vc.uptr, vc.x, vc.y);
        const int_v: u8 = @truncate(oracle.runInterp(0x08023BFC, .{ vc.uptr, vc.x, @bitCast(@as(i32, vc.y)), 0 }));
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
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(20, 16);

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
        oracle.writeBytes(types.addr.ai_map_overlay_buf, &zeros);
        map.cursor_fog.drawOverlayTerrainRowStripNative(c[0], c[1], c[2], c[3]);
        oracle.readBytes(types.addr.ai_map_overlay_buf, &nat_buf);

        oracle.writeBytes(types.addr.ai_map_overlay_buf, &zeros);
        _ = oracle.runInterp(0x080214CC, .{ c[0], c[1], c[2], c[3] });
        oracle.readBytes(types.addr.ai_map_overlay_buf, &int_buf);

        try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);

        oracle.writeBytes(types.addr.ai_map_overlay_buf, &zeros);
        map.cursor_fog.drawOverlayTerrainColStripNative(c[0], c[1], c[2], c[3]);
        oracle.readBytes(types.addr.ai_map_overlay_buf, &nat_buf);

        oracle.writeBytes(types.addr.ai_map_overlay_buf, &zeros);
        _ = oracle.runInterp(0x0802162C, .{ c[0], c[1], c[2], c[3] });
        oracle.readBytes(types.addr.ai_map_overlay_buf, &int_buf);

        try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);
    }
}

test "oracle 9I.1b3: easeCursorPxTowards and stepCursorPxTowards (5th stack arg)" {
    oracle.resetWram();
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
        map.cursor_fog.easeCursorPxTowardsNative(c.tx, c.ty, 0, out_x_ptr, out_y_ptr);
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
        _ = oracle.runInterpStack(0x08020B7C, .{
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
        map.cursor_fog.stepCursorPxTowardsNative(c.tx, c.ty, 0, out_x_ptr, out_y_ptr);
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
        _ = oracle.runInterpStack(0x08020C0C, .{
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
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(20, 16);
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
        map.cursor_fog.stepAiDpadCursorRepeatNative();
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
        _ = oracle.runInterp(0x08021010, .{ 0, 0, 0, 0 });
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
        map.cursor_fog.stepPlayerDpadCursorNative();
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
        _ = oracle.runInterp(0x080210F0, .{ 0, 0, 0, 0 });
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
        map.cursor_fog.stepPathDpadCursorNative();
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
        _ = oracle.runInterp(0x08021194, .{ 0, 0, 0, 0 });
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
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(24, 18);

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
        map.cursor_fog.stepCameraTargetTowardsGoalNative();
        const nx = rt.bus_read16(types.addr.camera_step_pos);
        const ny = rt.bus_read16(types.addr.camera_step_pos +% 2);

        rt.bus_write16(types.addr.camera_step_pos, sc[0]);
        rt.bus_write16(types.addr.camera_step_pos +% 2, sc[1]);
        rt.bus_write16(types.addr.cursor_snap_tile_pos, sc[2]);
        rt.bus_write16(types.addr.cursor_snap_tile_pos +% 2, sc[3]);
        _ = oracle.runInterp(0x080212B8, .{ 0, 0, 0, 0 });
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
        map.cursor_fog.updateCameraFollowCursorNative();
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
        _ = oracle.runInterp(0x08021398, .{ 0, 0, 0, 0 });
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
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(16, 12);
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
            const nat_tog = map.cursor_fog.toggleCapturedPropertyTileNative(tx, ty, owner_bits);
            const nat_tog_tile = rt.bus_read16(t_addr);

            rt.bus_write16(t_addr, tile);
            const int_tog: i16 = @truncate(@as(i32, @bitCast(oracle.runInterp(0x08021B38, .{ tx, ty, owner_bits, 0 }))));
            const int_tog_tile = rt.bus_read16(t_addr);

            try std.testing.expectEqual(int_tog, nat_tog);
            try std.testing.expectEqual(int_tog_tile, nat_tog_tile);

            // setCapturedPropertyTileIfLowGroup (0x08021C20)
            rt.bus_write16(t_addr, tile);
            const nat_low = map.cursor_fog.setCapturedPropertyTileIfLowGroupNative(tx, ty, owner_bits);
            const nat_low_tile = rt.bus_read16(t_addr);

            rt.bus_write16(t_addr, tile);
            const int_low: i16 = @truncate(@as(i32, @bitCast(oracle.runInterp(0x08021C20, .{ tx, ty, owner_bits, 0 }))));
            const int_low_tile = rt.bus_read16(t_addr);

            try std.testing.expectEqual(int_low, nat_low);
            try std.testing.expectEqual(int_low_tile, nat_low_tile);

            // setCapturedPropertyTileIfHighGroup (0x08021D0C)
            rt.bus_write16(t_addr, tile);
            const nat_high = map.cursor_fog.setCapturedPropertyTileIfHighGroupNative(tx, ty, owner_bits);
            const nat_high_tile = rt.bus_read16(t_addr);

            rt.bus_write16(t_addr, tile);
            const int_high: i16 = @truncate(@as(i32, @bitCast(oracle.runInterp(0x08021D0C, .{ tx, ty, owner_bits, 0 }))));
            const int_high_tile = rt.bus_read16(t_addr);

            try std.testing.expectEqual(int_high, nat_high);
            try std.testing.expectEqual(int_high_tile, nat_high_tile);
        }
    }
}

test "oracle 9I.1b4: isTileOwnedBaseOrAirportOrPort, getTileInfoCategoryByte, getTileInfoParamWord" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(16, 12);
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

        const nat = map.cursor_fog.isTileOwnedBaseOrAirportOrPortNative(c.x, c.y);
        const int: u8 = @truncate(oracle.runInterp(0x08021E40, .{ @bitCast(@as(i32, c.x)), @bitCast(@as(i32, c.y)), 0, 0 }));
        try std.testing.expectEqual(int, nat);
    }

    // 2. getTileInfoCategoryByte (0x08022814) & getTileInfoParamWord (0x08022850)
    // Seed custom Design Map save_records slots 0..11 (for tile_id 0xA4..0xAF)
    rt.bus_write8(types.addr.save_records +% (0 << 5) +% 0x15, 0x03);
    rt.bus_write8(types.addr.save_records +% (1 << 5) +% 0x15, 0xFF);
    rt.bus_write8(types.addr.save_records +% (11 << 5) +% 0x15, 0x07);
    for ([_]u16{ 0, 1, 5, 12, 0xA3, 0xA4, 0xA5, 0xAF, 0xB0 }) |tid| {
        const nat_cat = map.cursor_fog.getTileInfoCategoryByteNative(tid);
        const int_cat: u8 = @truncate(oracle.runInterp(0x08022814, .{ tid, 0, 0, 0 }));
        try std.testing.expectEqual(int_cat, nat_cat);

        const nat_param = map.cursor_fog.getTileInfoParamWordNative(tid);
        const int_param = oracle.runInterp(0x08022850, .{ tid, 0, 0, 0 });
        try std.testing.expectEqual(int_param, nat_param);
    }
}

test "oracle 9I.1b4: pushMapEffectOamSprite and drawActiveMapEffectOverlays" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(20, 16);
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

        oracle.writeBytes(types.addr.oam_attr_table, &zero_oam);
        rt.bus_write16(types.addr.oam_debug_count_2f60, tc.init_cnt);
        map.cursor_fog.pushMapEffectOamSpriteNative(tc.x, tc.y, city_desc);
        const nat_cnt = rt.bus_read16(types.addr.oam_debug_count_2f60);
        var nat_oam: [128 * 8]u8 = undefined;
        oracle.readBytes(types.addr.oam_attr_table, &nat_oam);

        oracle.writeBytes(types.addr.oam_attr_table, &zero_oam);
        rt.bus_write16(types.addr.oam_debug_count_2f60, tc.init_cnt);
        _ = oracle.runInterp(0x0802222C, .{ @bitCast(@as(i32, tc.x)), @bitCast(@as(i32, tc.y)), city_desc, 0 });
        const int_cnt = rt.bus_read16(types.addr.oam_debug_count_2f60);
        var int_oam: [128 * 8]u8 = undefined;
        oracle.readBytes(types.addr.oam_attr_table, &int_oam);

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

    oracle.writeBytes(types.addr.oam_attr_table, &zero_oam);
    rt.bus_write16(types.addr.oam_debug_count_2f60, 0);
    map.cursor_fog.drawActiveMapEffectOverlaysNative();
    const nat_ov_cnt = rt.bus_read16(types.addr.oam_debug_count_2f60);
    var nat_ov_oam: [128 * 8]u8 = undefined;
    oracle.readBytes(types.addr.oam_attr_table, &nat_ov_oam);

    oracle.writeBytes(types.addr.oam_attr_table, &zero_oam);
    rt.bus_write16(types.addr.oam_debug_count_2f60, 0);
    _ = oracle.runInterp(0x08022328, .{ 0, 0, 0, 0 });
    const int_ov_cnt = rt.bus_read16(types.addr.oam_debug_count_2f60);
    var int_ov_oam: [128 * 8]u8 = undefined;
    oracle.readBytes(types.addr.oam_attr_table, &int_ov_oam);

    try std.testing.expectEqual(int_ov_cnt, nat_ov_cnt);
    try std.testing.expect(nat_ov_cnt == 6);
    try std.testing.expectEqualSlices(u8, &int_ov_oam, &nat_ov_oam);
}

test "oracle 9I.1b4: configWeatherFogBlendRegs, hide/reveal unit vision, hasAlliedUnitAtTile & isUnitVisibleWithAllies" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(16, 12);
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
        map.cursor_fog.configWeatherFogBlendRegsNative();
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
        _ = oracle.runInterp(0x08021FC8, .{ 0, 0, 0, 0 });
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
        oracle.writeBytes(types.MapWorkspace.fogLayerAddr(ws, 0), &nat_fog);
        map.cursor_fog.hideUnitAndRemoveVisionNative(1);
        const nat_h_st = rt.bus_read8(u_slot1 +% @offsetOf(types.UnitRecord, "status"));
        oracle.readBytes(types.MapWorkspace.fogLayerAddr(ws, 0), &nat_fog);

        rt.bus_write8(u_slot1 +% @offsetOf(types.UnitRecord, "status"), 0);
        @memset(&int_fog, 2);
        oracle.writeBytes(types.MapWorkspace.fogLayerAddr(ws, 0), &int_fog);
        _ = oracle.runInterp(0x08023908, .{ 1, 0, 0, 0 });
        const int_h_st = rt.bus_read8(u_slot1 +% @offsetOf(types.UnitRecord, "status"));
        oracle.readBytes(types.MapWorkspace.fogLayerAddr(ws, 0), &int_fog);
        try std.testing.expectEqual(int_h_st, nat_h_st);
        try std.testing.expectEqualSlices(u8, &int_fog, &nat_fog);

        // revealUnitAndAddVision
        rt.bus_write8(u_slot1 +% @offsetOf(types.UnitRecord, "status"), types.UnitRecord.status_hidden_mask);
        @memset(&nat_fog, 1);
        oracle.writeBytes(types.MapWorkspace.fogLayerAddr(ws, 0), &nat_fog);
        map.cursor_fog.revealUnitAndAddVisionNative(1);
        const nat_r_st = rt.bus_read8(u_slot1 +% @offsetOf(types.UnitRecord, "status"));
        oracle.readBytes(types.MapWorkspace.fogLayerAddr(ws, 0), &nat_fog);

        rt.bus_write8(u_slot1 +% @offsetOf(types.UnitRecord, "status"), types.UnitRecord.status_hidden_mask);
        @memset(&int_fog, 1);
        oracle.writeBytes(types.MapWorkspace.fogLayerAddr(ws, 0), &int_fog);
        _ = oracle.runInterp(0x08023940, .{ 1, 0, 0, 0 });
        const int_r_st = rt.bus_read8(u_slot1 +% @offsetOf(types.UnitRecord, "status"));
        oracle.readBytes(types.MapWorkspace.fogLayerAddr(ws, 0), &int_fog);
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
        const nat = map.cursor_fog.hasAlliedUnitAtTileNative(pt[0], pt[1]);
        const int: u8 = @truncate(oracle.runInterp(0x08023BA0, .{ @bitCast(@as(i32, pt[0])), @bitCast(@as(i32, pt[1])), 0, 0 }));
        try std.testing.expectEqual(int, nat);
    }

    // Submerged Army 2 unit (slot 66, status=0x20) checked against cardinal neighbors and boundary
    const enemy_sub = unit_list +% 66 *% @as(u32, types.unit_record_stride);
    rt.bus_write8(enemy_sub +% @offsetOf(types.UnitRecord, "unit_type"), 24);
    rt.bus_write8(enemy_sub +% @offsetOf(types.UnitRecord, "status"), types.UnitRecord.status_submerged_mask);
    for ([_][2]i16{ .{ 5, 5 }, .{ 6, 5 }, .{ 3, 5 }, .{ 9, 9 }, .{ 0, 0 } }) |pt| {
        const nat_vis = battle.damage.isUnitVisibleWithAlliesNative(enemy_sub, @bitCast(pt[0]), pt[1]);
        const int_vis: u8 = @truncate(oracle.runInterp(0x08023BFC, .{ enemy_sub, @as(u16, @bitCast(pt[0])), @bitCast(@as(i32, pt[1])), 0 }));
        try std.testing.expectEqual(int_vis, nat_vis);
    }
}

// ---------------------------------------------------------------------------
// Phase 9I.2 Batch 1 — Lower unit.zig Functions (0x08024124..0x08026750)
// ---------------------------------------------------------------------------

test "oracle 9I.2-b1: copyArmyUnitSlice, pickRandomAllowedCoId, fillEmptyArmySlotsWithRandomAiCos, initAllArmyEntitiesAndCounts" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(12, 10);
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
        unit.records.copyArmyUnitSliceNative(src_buf, army_slot);
        oracle.readBytes(dst_slice, &nat_slice);

        for (0..0x300) |k| rt.bus_write8(dst_slice +% @as(u32, @intCast(k)), 0xAA);
        _ = oracle.runInterp(0x08024774, .{ src_buf, army_slot, 0, 0 });
        oracle.readBytes(dst_slice, &int_slice);

        try std.testing.expectEqualSlices(u8, &int_slice, &nat_slice);
        try std.testing.expectEqual(@as(u32, 0x1020_3000), rt.bus_read32(dst_slice));
    }

    // 2. pickRandomAllowedCoIdNative (0x080247A4)
    const allowed = [_]u8{ 1, 3, 5, 7, 11, 0xFF };
    oracle.writeBytes(types.addr.allowed_co_list_buf, &allowed);
    for ([_]u32{ 0x1234_5678, 0xCAFE_BABE, 0x0000_0007 }) |seed| {
        rt.bus_write32(types.addr.rng_seed, seed);
        const nat_co = unit.records.pickRandomAllowedCoIdNative();
        const nat_rng = rt.bus_read32(types.addr.rng_seed);

        rt.bus_write32(types.addr.rng_seed, seed);
        const int_co: u8 = @truncate(oracle.runInterp(0x080247A4, .{ 0, 0, 0, 0 }));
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
        unit.actions.fillEmptyArmySlotsWithRandomAiCosNative();
        var nat_ui: [16]u8 = undefined;
        oracle.readBytes(types.addr.battle_ui_state +% types.BattleUiState.controllers_base_off, &nat_ui);
        const nat_rng2 = rt.bus_read32(types.addr.rng_seed);

        seedUi(mid);
        _ = oracle.runInterp(0x080247DC, .{ 0, 0, 0, 0 });
        var int_ui: [16]u8 = undefined;
        oracle.readBytes(types.addr.battle_ui_state +% types.BattleUiState.controllers_base_off, &int_ui);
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
        unit.records.initAllArmyEntitiesAndCountsNative();
        var nat_ent: [5 * types.entity_stride]u8 = undefined;
        oracle.readBytes(entity_tbl, &nat_ent);
        var nat_alive: [5]u8 = undefined;
        oracle.readBytes(types.addr.army_alive_table, &nat_alive);
        const nat_pow = rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.co_powers_enabled_off);

        seedInit(ws, unit_list, entity_tbl, cfg.active_armies, cfg.co_on);
        _ = oracle.runInterp(0x08024EE8, .{ 0, 0, 0, 0 });
        var int_ent: [5 * types.entity_stride]u8 = undefined;
        oracle.readBytes(entity_tbl, &int_ent);
        var int_alive: [5]u8 = undefined;
        oracle.readBytes(types.addr.army_alive_table, &int_alive);
        const int_pow = rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.co_powers_enabled_off);

        try std.testing.expectEqualSlices(u8, &int_ent, &nat_ent);
        try std.testing.expectEqualSlices(u8, &int_alive, &nat_alive);
        try std.testing.expectEqual(int_pow, nat_pow);
    }
}

test "oracle 9I.2-b1: purchaseAndSpawnUnitAtTile, destroyUnitAndCargo, awardArmyParDaysBonus" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(12, 10);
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
        const nat_cost = unit.actions.purchaseAndSpawnUnitAtTileNative(4, 5, 6); // Tank (7000)
        const ea = entity_tbl +% 1 *% @as(u32, types.entity_stride);
        const nat_gold = rt.bus_read32(ea +% @offsetOf(types.UnitEntity, "gold"));
        const nat_spent = rt.bus_read32(ea +% @offsetOf(types.UnitEntity, "total_spent"));
        const nat_u1 = rt.bus_read8(unit_list +% 1 *% @as(u32, types.unit_record_stride));

        seedPurchase(ws, unit_list, entity_tbl, gold);
        const int_cost = oracle.runInterp(0x080243DC, .{ 4, 5, 6, 0 });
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
    unit.actions.destroyUnitAndCargoNative(2);
    var nat_ul: [6 * types.unit_record_stride]u8 = undefined;
    oracle.readBytes(unit_list, &nat_ul);
    const ea1 = entity_tbl +% 1 *% @as(u32, types.entity_stride);
    const nat_losses = [3]u8{
        rt.bus_read8(ea1 +% types.UnitEntity.units_lost_base_off +% 23),
        rt.bus_read8(ea1 +% types.UnitEntity.units_lost_base_off +% 1),
        rt.bus_read8(ea1 +% types.UnitEntity.units_lost_base_off +% 6),
    };

    seedDestroy(unit_list, entity_tbl);
    _ = oracle.runInterp(0x0802430C, .{ 2, 0, 0, 0 });
    var int_ul: [6 * types.unit_record_stride]u8 = undefined;
    oracle.readBytes(unit_list, &int_ul);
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
        unit.actions.awardArmyParDaysBonusNative(1, 1);
        _ = oracle.runInterp(0x08024BD0, .{ 1, 1, 0, 0 });
    }
}

test "oracle 9I.2-b1: range target collectors, load action, and turn weather/reset" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(8, 8);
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
    _ = oracle.seedEntity(1, 1, 0, 2);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% types.UnitEntity.team_id_off, 0);
    rt.bus_write8(entity_tbl +% 1 *% @as(u32, types.entity_stride) +% types.UnitEntity.ally_mask_off, 1);
    _ = oracle.seedEntity(2, 5, 0, 0);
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
    const n_atk = unit.records.collectAttackTargetsInRangeNative();
    var nat_atk: [32]u8 = undefined;
    oracle.readBytes(cand_buf, &nat_atk);

    for (0..32) |k| rt.bus_write8(cand_buf +% @as(u32, @intCast(k)), 0xCC);
    const i_atk: i32 = @bitCast(oracle.runInterp(0x08025C70, .{ 0, 0, 0, 0 }));
    var int_atk: [32]u8 = undefined;
    oracle.readBytes(cand_buf, &int_atk);
    try std.testing.expectEqual(i_atk, n_atk);
    try std.testing.expectEqual(@as(i32, 1), n_atk);
    try std.testing.expectEqualSlices(u8, &int_atk, &nat_atk);

    // 2. collectFogHiddenTargetsInRangeNative (0x08025D48)
    for (0..32) |k| rt.bus_write8(cand_buf +% @as(u32, @intCast(k)), 0xCC);
    const n_fog = unit.records.collectFogHiddenTargetsInRangeNative();
    var nat_fog: [32]u8 = undefined;
    oracle.readBytes(cand_buf, &nat_fog);

    for (0..32) |k| rt.bus_write8(cand_buf +% @as(u32, @intCast(k)), 0xCC);
    const i_fog: i32 = @bitCast(oracle.runInterp(0x08025D48, .{ 0, 0, 0, 0 }));
    var int_fog: [32]u8 = undefined;
    oracle.readBytes(cand_buf, &int_fog);
    try std.testing.expectEqual(i_fog, n_fog);
    try std.testing.expectEqualSlices(u8, &int_fog, &nat_fog);

    // 3. collectCaptureTargetsInRangeNative (0x08025DFC) — Tank (0) and Infantry (>0)
    for ([_]u32{ unit1, unit2 }) |au| {
        rt.bus_write32(types.addr.active_unit_ptr, au);
        for (0..24) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xAA);
        const n_cap = unit.records.collectCaptureTargetsInRangeNative();
        var nat_cap: [24]u8 = undefined;
        oracle.readBytes(node_buf, &nat_cap);

        for (0..24) |k| rt.bus_write8(node_buf +% @as(u32, @intCast(k)), 0xAA);
        const i_cap: i32 = @bitCast(oracle.runInterp(0x08025DFC, .{ 0, 0, 0, 0 }));
        var int_cap: [24]u8 = undefined;
        oracle.readBytes(node_buf, &int_cap);

        try std.testing.expectEqual(i_cap, n_cap);
        try std.testing.expectEqualSlices(u8, &int_cap, &nat_cap);
    }

    // 4. collectLoadableTransportsInRangeNative (0x08025EC4)
    rt.bus_write8(types.addr.selected_unit_idx, 2);
    rt.bus_write32(types.addr.active_unit_ptr, unit2);
    for (0..32) |k| rt.bus_write8(cand_buf +% @as(u32, @intCast(k)), 0xCC);
    const n_load = unit.records.collectLoadableTransportsInRangeNative();
    var nat_load: [32]u8 = undefined;
    oracle.readBytes(cand_buf, &nat_load);

    for (0..32) |k| rt.bus_write8(cand_buf +% @as(u32, @intCast(k)), 0xCC);
    const i_load: i32 = @bitCast(oracle.runInterp(0x08025EC4, .{ 0, 0, 0, 0 }));
    var int_load: [32]u8 = undefined;
    oracle.readBytes(cand_buf, &int_load);
    try std.testing.expectEqual(i_load, n_load);
    try std.testing.expectEqual(@as(i32, 1), n_load);
    try std.testing.expectEqualSlices(u8, &int_load, &nat_load);

    // 5. collectSupplyTargetsInRangeNative (0x08025F80) — canSupplyUnitAtTile reads unit_occupancy_layer_off (0x051A)
    const cell_2_2 = @as(u32, rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 2))) +% 2;
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell_2_2), 1);
    rt.bus_write8(types.addr.selected_unit_idx, 3);
    rt.bus_write32(types.addr.active_unit_ptr, unit3);
    for (0..32) |k| rt.bus_write8(cand_buf +% @as(u32, @intCast(k)), 0xCC);
    const n_sup = unit.records.collectSupplyTargetsInRangeNative();
    const n_sup_term = rt.bus_read16(cand_buf +% @as(u32, @intCast(n_sup * 8)));

    for (0..32) |k| rt.bus_write8(cand_buf +% @as(u32, @intCast(k)), 0xCC);
    const i_sup: i32 = @bitCast(oracle.runInterp(0x08025F80, .{ 0, 0, 0, 0 }));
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
        unit.records.commitActiveUnitLoadActionNative();
        const nat_st = [4]u8{ rt.bus_read8(unit1 +% 1), rt.bus_read8(unit3 +% 1), rt.bus_read8(unit3 +% 7), rt.bus_read8(unit3 +% 8) };

        seedLoad(unit1, unit3, 1, pre_cargo_a);
        _ = oracle.runInterp(0x08026374, .{ 0, 0, 0, 0 });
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
        unit.records.advanceTurnWeatherAndResetUnitsNative();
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
        _ = oracle.runInterp(0x08026750, .{ 0, 0, 0, 0 });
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
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(8, 8);
    const entity_tbl = rt.bus_read32(types.addr.entity_table_ptr);

    // 1. slideBattlePreviewRightNative (0x08026E34) & slideBattlePreviewLeftNative (0x08026E80)
    for ([_]i32{ -120, -87, -10, 0, 2, 3, 4, 158, 159, 160, 161, 250, 300 }) |start_x| {
        for ([_]u8{ 0, 1 }) |start_side| {
            rt.bus_write8(types.addr.battle_preview_slide_state, start_side);
            rt.bus_write32(types.addr.battle_preview_slide_state +% 4, @bitCast(start_x));
            battle.damage.slideBattlePreviewRightNative();
            const nr_side = rt.bus_read8(types.addr.battle_preview_slide_state);
            const nr_x: i32 = @bitCast(rt.bus_read32(types.addr.battle_preview_slide_state +% 4));

            rt.bus_write8(types.addr.battle_preview_slide_state, start_side);
            rt.bus_write32(types.addr.battle_preview_slide_state +% 4, @bitCast(start_x));
            _ = oracle.runInterp(0x08026E34, .{ 0, 0, 0, 0 });
            const ir_side = rt.bus_read8(types.addr.battle_preview_slide_state);
            const ir_x: i32 = @bitCast(rt.bus_read32(types.addr.battle_preview_slide_state +% 4));
            try std.testing.expectEqual(ir_side, nr_side);
            try std.testing.expectEqual(ir_x, nr_x);

            rt.bus_write8(types.addr.battle_preview_slide_state, start_side);
            rt.bus_write32(types.addr.battle_preview_slide_state +% 4, @bitCast(start_x));
            battle.damage.slideBattlePreviewLeftNative();
            const nl_side = rt.bus_read8(types.addr.battle_preview_slide_state);
            const nl_x: i32 = @bitCast(rt.bus_read32(types.addr.battle_preview_slide_state +% 4));

            rt.bus_write8(types.addr.battle_preview_slide_state, start_side);
            rt.bus_write32(types.addr.battle_preview_slide_state +% 4, @bitCast(start_x));
            _ = oracle.runInterp(0x08026E80, .{ 0, 0, 0, 0 });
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
        ui.hud.stepCoFadeOutProcNative();
        const no = [4]u16{
            rt.bus_read16(types.addr.co_fade_level_1e60),
            rt.bus_read16(types.addr.co_fade_inv_2f30),
            rt.bus_read16(proc_slot_2 +% types.ProcSlot.timer_1e_off),
            rt.bus_read16(proc_slot_2 +% @as(u32, @offsetOf(types.ProcSlot, "flags"))),
        };
        seedFade(proc_slot_2, timer_val);
        _ = oracle.runInterp(0x080279B8, .{ 0, 0, 0, 0 });
        const io = [4]u16{
            rt.bus_read16(types.addr.co_fade_level_1e60),
            rt.bus_read16(types.addr.co_fade_inv_2f30),
            rt.bus_read16(proc_slot_2 +% types.ProcSlot.timer_1e_off),
            rt.bus_read16(proc_slot_2 +% @as(u32, @offsetOf(types.ProcSlot, "flags"))),
        };
        try std.testing.expectEqualSlices(u16, &io, &no);

        seedFade(proc_slot_2, timer_val);
        ui.hud.stepCoFadeInProcNative();
        const ni = [4]u16{
            rt.bus_read16(types.addr.co_fade_level_1e60),
            rt.bus_read16(types.addr.co_fade_inv_2f30),
            rt.bus_read16(proc_slot_2 +% types.ProcSlot.timer_1e_off),
            rt.bus_read16(proc_slot_2 +% @as(u32, @offsetOf(types.ProcSlot, "flags"))),
        };
        seedFade(proc_slot_2, timer_val);
        _ = oracle.runInterp(0x08027A30, .{ 0, 0, 0, 0 });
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
        battle.combat_flow.spawnPropertyCaptureAnimProcNative(4, 3, cc.prev, cc.new, cc.owner);
        var nat_cap: [32]u8 = undefined;
        oracle.readBytes(cap_buf, &nat_cap);

        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0 .. types.proc_slot_count * types.proc_slot_stride], 0);
        for (0..32) |k| rt.bus_write8(cap_buf +% @as(u32, @intCast(k)), 0xAA);
        _ = oracle.runInterpStack(0x08027850, .{ 4, 3, cc.prev, cc.new }, &.{cc.owner});
        var int_cap: [32]u8 = undefined;
        oracle.readBytes(cap_buf, &int_cap);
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
        battle.damage.stepCaptureHoldTimerProcNative(proc_slot_2);
        const nh = [2]u32{ rt.bus_read16(cap_buf), rt.bus_read32(proc_slot_2 +% 8) };

        seedHold(proc_slot_2, cap_buf, hold_t);
        _ = oracle.runInterp(0x080276E4, .{ proc_slot_2, 0, 0, 0 });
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
        @as(i8, @truncate(@as(i32, @bitCast(oracle.runInterp(0x08027480, .{ 2, 0, 0, 0 }))))),
        battle.damage.fadeCaptureSpriteStepNative(2),
    );
    // Test stepCaptureClearSpritesProcNative with all -1 slots clearing proc_ptr+8
    for ([_]u32{ 8, 9, 0xA, 0xB }) |off| rt.bus_write8(cap_buf +% off, 0xFF);
    rt.bus_write32(proc_slot_2 +% 8, 0x0802_74F9);
    battle.damage.stepCaptureClearSpritesProcNative(proc_slot_2);
    const nat_clr_cb = rt.bus_read32(proc_slot_2 +% 8);
    for ([_]u32{ 8, 9, 0xA, 0xB }) |off| rt.bus_write8(cap_buf +% off, 0xFF);
    rt.bus_write32(proc_slot_2 +% 8, 0x0802_74F9);
    _ = oracle.runInterp(0x080274F8, .{ proc_slot_2, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read32(proc_slot_2 +% 8), nat_clr_cb);
    try std.testing.expectEqual(@as(u32, 0), nat_clr_cb);

    // 6. isCoStatusProcActiveNative (0x08027F7C) & destroyProcChild18IfSetNative (0x08027F6C)
    @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0 .. types.proc_slot_count * types.proc_slot_stride], 0);
    try std.testing.expectEqual(
        @as(u8, @truncate(oracle.runInterp(0x08027F7C, .{ 0, 0, 0, 0 }))),
        ui.hud.isCoStatusProcActiveNative(),
    );
    rt.bus_write16(types.addr.proc_table +% @as(u32, @offsetOf(types.ProcSlot, "flags")), 1);
    rt.bus_write32(types.addr.proc_table +% @as(u32, @offsetOf(types.ProcSlot, "script_start")), types.addr.co_status_proc_def);
    try std.testing.expectEqual(
        @as(u8, @truncate(oracle.runInterp(0x08027F7C, .{ 0, 0, 0, 0 }))),
        ui.hud.isCoStatusProcActiveNative(),
    );
    try std.testing.expectEqual(@as(u8, 1), ui.hud.isCoStatusProcActiveNative());

    rt.bus_write16(types.addr.active_cursor_state, 2);
    rt.bus_write16(types.addr.active_army_unit_base, 0xDEAD);
    rt.bus_write32(proc_slot_2 +% types.ProcSlot.data_18_off, 0);
    ui.hud.destroyProcChild18IfSetNative(proc_slot_2);
    const nat_d0 = rt.bus_read16(types.addr.active_army_unit_base);
    rt.bus_write16(types.addr.active_army_unit_base, 0xDEAD);
    _ = oracle.runInterp(0x08027F6C, .{ proc_slot_2, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read16(types.addr.active_army_unit_base), nat_d0);
    try std.testing.expectEqual(@as(u16, 0xDEAD), nat_d0);

    rt.bus_write8(0x0203_FFF0, 0xFF);
    rt.bus_write32(proc_slot_2 +% types.ProcSlot.data_18_off, 0x0203_FFF0);
    rt.bus_write16(types.addr.active_cursor_state, 2);
    rt.bus_write16(types.addr.active_army_unit_base, 0xDEAD);
    ui.hud.destroyProcChild18IfSetNative(proc_slot_2);
    const nat_d1_cur = rt.bus_read16(types.addr.active_cursor_state);
    const nat_d1_base = rt.bus_read16(types.addr.active_army_unit_base);
    rt.bus_write16(types.addr.active_cursor_state, 2);
    rt.bus_write16(types.addr.active_army_unit_base, 0xDEAD);
    _ = oracle.runInterp(0x08027F6C, .{ proc_slot_2, 0, 0, 0 });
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
        battle.damage.animateCoPowerReadyGaugePaletteNative();
        const npal = rt.bus_read16(types.addr.palette_shadow_buf +% (0xBF << 2));

        rt.bus_write16(types.addr.palette_shadow_buf +% (0xBF << 2), 0x5555);
        _ = oracle.runInterp(0x08026B4C, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read16(types.addr.palette_shadow_buf +% (0xBF << 2)), npal);
    }
}

test "oracle 9I.2-b3: army defeat checks, VIP destroy flag, free target & supplier helpers" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(8, 8);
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
            battle.combat_flow.markArmyDefeatedNative(slot, reason);
            const n_d = rt.bus_read16(entityPtr(entity_tbl, slot) +% types.UnitEntity.defeated_flag_off);
            const n_r = rt.bus_read8(entityPtr(entity_tbl, slot) +% types.UnitEntity.flag12_off);

            rt.bus_write16(entityPtr(entity_tbl, slot) +% types.UnitEntity.defeated_flag_off, 0);
            rt.bus_write8(entityPtr(entity_tbl, slot) +% types.UnitEntity.flag12_off, 0);
            _ = oracle.runInterp(0x08028714, .{ slot, reason, 0, 0 });
            try std.testing.expectEqual(rt.bus_read16(entityPtr(entity_tbl, slot) +% types.UnitEntity.defeated_flag_off), n_d);
            try std.testing.expectEqual(rt.bus_read8(entityPtr(entity_tbl, slot) +% types.UnitEntity.flag12_off), n_r);
        }
    }

    rt.bus_write8(types.addr.army_alive_table +% 1, 1);
    rt.bus_write8(types.addr.army_alive_table +% 2, 0);
    for ([_]u8{ 0, 1, 2 }) |vip| {
        rt.bus_write8(types.addr.defeat_vip_army_flag, vip);
        for ([_]u16{ 1, 2 }) |slot| {
            const ne = @intFromBool(battle.combat_flow.isArmyEligibleForDefeatCheckNative(slot));
            const ie: u8 = @truncate(oracle.runInterp(0x0802877C, .{ slot, 0, 0, 0 }));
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
                const na = @intFromBool(battle.combat_flow.isArmyActiveNotDefeatedNative(1));
                const ia: u8 = @truncate(oracle.runInterp(0x080287A8, .{ 1, 0, 0, 0 }));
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
                    const nh = @intFromBool(battle.combat_flow.isArmyHqIntactNative(1));
                    const ih: u8 = @truncate(oracle.runInterp(0x080287E8, .{ 1, 0, 0, 0 }));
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
                        const nr = @intFromBool(battle.combat_flow.hasArmyRemainingUnitsOrProductionNative(1));
                        const ir: u8 = @truncate(oracle.runInterp(0x0802887C, .{ 1, 0, 0, 0 }));
                        try std.testing.expectEqual(ir, nr);

                        const nm = battle.combat_flow.getArmyDefeatReasonMaskNative(1);
                        const im: u8 = @truncate(oracle.runInterp(0x08028BD0, .{ 1, 0, 0, 0 }));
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
        const nh = @intFromBool(battle.combat_flow.hasMultipleHostileSurvivingArmiesNative());
        const ih: u8 = @truncate(oracle.runInterp(0x08028A8C, .{ 0, 0, 0, 0 }));
        try std.testing.expectEqual(ih, nh);

        // Also test silent defeat marking when army 2 has defeat_check_2d=1 and army 3 has captured HQ
        setupArmiesB3(entity_tbl, unit_list, ws, setTileB3, cfg[0], cfg[1], cfg[2], cfg[3]);
        rt.bus_write8(entityPtr(entity_tbl, 2) +% types.UnitEntity.defeat_check_2d_off, 1);
        setTileB3(ws, 3, 1, 0, (1 << 5) | 0x08, 0, 0);
        battle.combat_flow.evaluateAndMarkArmyDefeatsSilentNative();
        var nat_ent: [5 * types.entity_stride]u8 = undefined;
        oracle.readBytes(entity_tbl, &nat_ent);

        setupArmiesB3(entity_tbl, unit_list, ws, setTileB3, cfg[0], cfg[1], cfg[2], cfg[3]);
        rt.bus_write8(entityPtr(entity_tbl, 2) +% types.UnitEntity.defeat_check_2d_off, 1);
        setTileB3(ws, 3, 1, 0, (1 << 5) | 0x08, 0, 0);
        _ = oracle.runInterp(0x080289C0, .{ 0, 0, 0, 0 });
        var int_ent: [5 * types.entity_stride]u8 = undefined;
        oracle.readBytes(entity_tbl, &int_ent);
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
        battle.combat_flow.updateUnitDestroyDefeatFlagNative(rec1);
        const nf = rt.bus_read8(types.addr.defeat_vip_army_flag);

        seedUdf(rec1, rec2, rec65, uc.st1, uc.st2, uc.u2t, uc.st65);
        _ = oracle.runInterp(0x0802AB2C, .{ rec1, 0, 0, 0 });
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
        const nft = @intFromBool(unit.actions.canSelectFreeTargetTileNative());
        const ift: u8 = @truncate(oracle.runInterp(0x08029654, .{ 0, 0, 0, 0 }));
        try std.testing.expectEqual(ift, nft);
    }

    // 8. markActiveProcStateDoneNative (0x0802A314)
    for ([_]i16{ 0, 3 }) |pidx| {
        const pslot = types.addr.proc_table +% @as(u32, @intCast(pidx)) *% @as(u32, types.proc_slot_stride);
        rt.bus_write16(types.addr.active_proc_idx, @bitCast(pidx));
        rt.bus_write16(pslot +% @offsetOf(types.ProcSlot, "state38"), 0);
        unit.actions.markActiveProcStateDoneNative();
        const ns = rt.bus_read16(pslot +% @offsetOf(types.ProcSlot, "state38"));

        rt.bus_write16(pslot +% @offsetOf(types.ProcSlot, "state38"), 0);
        _ = oracle.runInterp(0x0802A314, .{ 0, 0, 0, 0 });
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
        const nsup = @intFromBool(unit.actions.hasActiveArmySupplierAtTileNative(tx, 2));
        const isup: u8 = @truncate(oracle.runInterp(0x0802A688, .{ @bitCast(@as(i32, tx)), 2, 0, 0 }));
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
        const nadj = @intFromBool(unit.actions.hasAdjacentActiveArmySupplierNative(rec3));
        const iadj: u8 = @truncate(oracle.runInterp(0x0802A6FC, .{ rec3, 0, 0, 0 }));
        try std.testing.expectEqual(iadj, nadj);
    }
}

test "oracle 9I.2-b4: upper ui camera pan, viewport, hud panels, unload cycle, funds & cards" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(20, 16);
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
        const n_in = @intFromBool(ui.hud.isTileInViewportNative(vc.tx, vc.ty));
        const i_in: u8 = @truncate(oracle.runInterp(0x0802A104, .{ @bitCast(vc.tx), @bitCast(vc.ty), 0, 0 }));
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
        ui.hud.initCameraPanProcNative(proc2);
        var nat_p: [44]u8 = undefined;
        oracle.readBytes(proc2, &nat_p);

        seedCam(ws, proc2, cp.sx, cp.sy, cp.tx, cp.ty);
        _ = oracle.runInterp(0x080290EC, .{ proc2, 0, 0, 0 });
        var int_p: [44]u8 = undefined;
        oracle.readBytes(proc2, &int_p);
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
        const nmode = ui.hud.getHudUnitPanelModeAtTileNative(tx, 1);
        const imode: u8 = @truncate(oracle.runInterp(0x0802BAA4, .{ tx, 1, 0, 0 }));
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
        ui.hud.initHudPanelStateNative();
        var nat_hud: [20]u8 = undefined;
        oracle.readBytes(types.addr.hud_panel_state, &nat_hud);

        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x33E0]))[0..20], 0x55);
        _ = oracle.runInterp(0x0802BF70, .{ 0, 0, 0, 0 });
        var int_hud: [20]u8 = undefined;
        oracle.readBytes(types.addr.hud_panel_state, &int_hud);
        try std.testing.expectEqualSlices(u8, &int_hud, &nat_hud);

        rt.bus_write16(types.addr.cursor_tile_x, hc.cx +% 1);
        rt.bus_write16(types.addr.cursor_tile_y, hc.cy +% 1);
        ui.hud.syncHudCursorTileNative();
        const nsx = rt.bus_read8(types.addr.hud_panel_state +% 0x10);
        const nsy = rt.bus_read8(types.addr.hud_panel_state +% 0x11);
        rt.bus_write8(types.addr.hud_panel_state +% 0x10, 0);
        rt.bus_write8(types.addr.hud_panel_state +% 0x11, 0);
        _ = oracle.runInterp(0x0802BB2C, .{ 0, 0, 0, 0 });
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
            ui.hud.slideHudPanelLeftNative();
            var nl: [20]u8 = undefined;
            oracle.readBytes(types.addr.hud_panel_state, &nl);
            seedSlide(cur_x, dir_side);
            _ = oracle.runInterp(0x0802BB44, .{ 0, 0, 0, 0 });
            var il: [20]u8 = undefined;
            oracle.readBytes(types.addr.hud_panel_state, &il);
            try std.testing.expectEqualSlices(u8, &il, &nl);

            seedSlide(cur_x, dir_side);
            ui.hud.slideHudPanelRightNative();
            var nr: [20]u8 = undefined;
            oracle.readBytes(types.addr.hud_panel_state, &nr);
            seedSlide(cur_x, dir_side);
            _ = oracle.runInterp(0x0802BBC8, .{ 0, 0, 0, 0 });
            var ir: [20]u8 = undefined;
            oracle.readBytes(types.addr.hud_panel_state, &ir);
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
        ui.hud.updateHudPanelSideNative();
        var nu: [20]u8 = undefined;
        oracle.readBytes(types.addr.hud_panel_state, &nu);

        rt.bus_write8(types.addr.hud_panel_state +% 8, us.side);
        rt.bus_write32(types.addr.hud_panel_state +% 0xC, 0x94);
        _ = oracle.runInterp(0x0802BC50, .{ 0, 0, 0, 0 });
        var iu: [20]u8 = undefined;
        oracle.readBytes(types.addr.hud_panel_state, &iu);
        try std.testing.expectEqualSlices(u8, &iu, &nu);
    }

    // 6. cycleUnloadDirNextNative (0x0802979C) & cycleUnloadDirPrevNative (0x08029810) (single-valid-bit no-SFX & multi-bit)
    rt.bus_write16(types.addr.active_proc_idx, 2);
    rt.bus_write16(proc2 +% 0x1E, 0x2); // Only dir 2 (bit 1 -> dir idx 2) valid -> returns without SFX
    rt.bus_write16(proc2 +% 0x20, 2);
    ui.hud.cycleUnloadDirNextNative();
    const nd_same = rt.bus_read16(proc2 +% 0x20);
    rt.bus_write16(proc2 +% 0x20, 2);
    _ = oracle.runInterp(0x0802979C, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read16(proc2 +% 0x20), nd_same);

    rt.bus_write16(proc2 +% 0x1E, 0xF); // All 4 dirs valid -> steps to 3 and plays SFX 0x6A
    rt.bus_write16(proc2 +% 0x20, 2);
    ui.hud.cycleUnloadDirNextNative();
    const nd_next = rt.bus_read16(proc2 +% 0x20);
    rt.bus_write16(proc2 +% 0x20, 2);
    _ = oracle.runInterp(0x0802979C, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read16(proc2 +% 0x20), nd_next);

    rt.bus_write16(proc2 +% 0x1E, 0xF);
    rt.bus_write16(proc2 +% 0x20, 0);
    ui.hud.cycleUnloadDirPrevNative();
    const nd_prev = rt.bus_read16(proc2 +% 0x20);
    rt.bus_write16(proc2 +% 0x20, 0);
    _ = oracle.runInterp(0x08029810, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read16(proc2 +% 0x20), nd_prev);

    // 7. spawnFundsDeltaTickProcNative (0x0802A000)
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write32(entityPtr(entity_tbl, 1), 15_000);
    for ([_]u8{ 0, 1 }) |ui_flag| {
        rt.bus_write8(types.addr.battle_ui_state +% 0x47, ui_flag);
        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0 .. types.proc_slot_count * types.proc_slot_stride], 0);
        ui.hud.spawnFundsDeltaTickProcNative(6, 7, 2500, 1);
        var nat_sp: [64]u8 = undefined;
        oracle.readBytes(types.addr.proc_table, &nat_sp);

        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0 .. types.proc_slot_count * types.proc_slot_stride], 0);
        rt.bus_write16(0x0203_FFF0, 6);
        rt.bus_write16(0x0203_FFF2, 7);
        _ = oracle.runInterp(0x0802A000, .{ 0x0203_FFF0, 1, 2500, 1 });
        var int_sp: [64]u8 = undefined;
        oracle.readBytes(types.addr.proc_table, &int_sp);
        try std.testing.expectEqualSlices(u8, &int_sp, &nat_sp);
    }

    // 8. drawHudTwoDigitNumberNative (0x0802BEC8)
    for ([_]i16{ 0, 7, 10, 42, 99 }) |val| {
        rt.bus_write16(types.addr.oam_queue_used, 0);
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x11D24]))[0..64], 0);
        ui.hud.drawHudTwoDigitNumberNative(120, 48, val);
        const nu_cnt = rt.bus_read16(types.addr.oam_queue_used);
        var nat_oam: [64]u8 = undefined;
        oracle.readBytes(types.addr.oam_queue, &nat_oam);

        rt.bus_write16(types.addr.oam_queue_used, 0);
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x11D24]))[0..64], 0);
        _ = oracle.runInterp(0x0802BEC8, .{ 120, 48, @bitCast(@as(i32, val)), 0 });
        try std.testing.expectEqual(rt.bus_read16(types.addr.oam_queue_used), nu_cnt);
        var int_oam: [64]u8 = undefined;
        oracle.readBytes(types.addr.oam_queue, &int_oam);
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
        ui.hud.drawHudUnitMiniCardNative(40, 110, mc.ut, mc.army, mc.cargo, mc.hp, mc.st, mc.slot);
        const ndma = rt.bus_read16(types.addr.dma_queue_count);
        const noam = rt.bus_read16(types.addr.oam_queue_used);
        var n_dbuf: [96]u8 = undefined;
        var n_obuf: [64]u8 = undefined;
        oracle.readBytes(types.addr.dma_queue_buf, &n_dbuf);
        oracle.readBytes(types.addr.oam_queue, &n_obuf);

        rt.bus_write16(types.addr.dma_queue_count, 0);
        rt.bus_write16(types.addr.oam_queue_used, 0);
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x10274]))[0..96], 0);
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x11D24]))[0..64], 0);
        _ = oracle.runInterpStack(0x0802BCFC, .{ 40, 110, mc.ut, mc.army }, &.{ mc.cargo, mc.hp, mc.st, mc.slot });
        try std.testing.expectEqual(rt.bus_read16(types.addr.dma_queue_count), ndma);
        try std.testing.expectEqual(rt.bus_read16(types.addr.oam_queue_used), noam);
        var i_dbuf: [96]u8 = undefined;
        var i_obuf: [64]u8 = undefined;
        oracle.readBytes(types.addr.dma_queue_buf, &i_dbuf);
        oracle.readBytes(types.addr.oam_queue, &i_obuf);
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
        const ea = oracle.seedEntity(hc.slot, hc.co, 0, 0);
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
        ui.menus.renderBattleInfoHudNative();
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
        oracle.readBytes(types.addr.dma_queue_buf, &nh_dbuf);
        oracle.readBytes(types.addr.oam_queue, &nh_obuf);
        oracle.readBytes(types.addr.palette_shadow_buf, &nh_pbuf);

        seedHud(hc.tx, hc.ty, hc.hud_px_x, hc.side_flag);
        _ = oracle.runInterp(0x0802AD80, .{ 0, 0, 0, 0 });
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
        oracle.readBytes(types.addr.dma_queue_buf, &ih_dbuf);
        oracle.readBytes(types.addr.oam_queue, &ih_obuf);
        oracle.readBytes(types.addr.palette_shadow_buf, &ih_pbuf);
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
        ui.hud.drawHudUnitPreviewTextNative(pc.px_x, 2, pc.side);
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
        _ = oracle.runInterp(0x0802B7D4, .{ @bitCast(@as(i32, pc.px_x)), 2, @bitCast(@as(i32, pc.side)), 0 });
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
        ui.menus.renderBattleInfoHudNative();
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
        oracle.readBytes(types.addr.dma_queue_buf, &nha_dbuf);
        oracle.readBytes(types.addr.oam_queue, &nha_obuf);
        oracle.readBytes(types.addr.palette_shadow_buf, &nha_pbuf);

        seedAttackHud(pc.px_x, @intCast(pc.side));
        _ = oracle.runInterp(0x0802AD80, .{ 0, 0, 0, 0 });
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
        oracle.readBytes(types.addr.dma_queue_buf, &iha_dbuf);
        oracle.readBytes(types.addr.oam_queue, &iha_obuf);
        oracle.readBytes(types.addr.palette_shadow_buf, &iha_pbuf);
        try std.testing.expectEqualSlices(u8, &iha_dbuf, &nha_dbuf);
        try std.testing.expectEqualSlices(u8, &iha_obuf, &nha_obuf);
        try std.testing.expectEqualSlices(u8, &iha_pbuf, &nha_pbuf);
    }

    rt.bus_write32(types.addr.proc_table +% @offsetOf(types.ProcSlot, "script_start"), 0);
    @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x3F000]))[0 .. 4 + 32 * 16], 0);
    for (0..8) |k| rt.bus_write32(0x0300_6724 +% @as(u32, @intCast(k)) * 4, 0);
}

