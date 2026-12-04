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

test "oracle 9I.3-b1: combat HUD digits, curtain strips/procs, byte copy, ordering, launch & move origin" {
    oracle.resetWram();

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
        battle.combat_flow.drawHudDecimalDigitsNative(dc.x, dc.y, dc.val);
        const nd0 = rt.bus_read32(0x0203_F000);
        try std.testing.expect(nd0 > 0 and nd0 <= 16);
        var nargs0: [16][4]u32 = undefined;
        for (0..nd0) |k| {
            const base = 0x0203_F004 +% @as(u32, @intCast(k)) * 16;
            nargs0[k] = .{ rt.bus_read32(base), rt.bus_read32(base +% 4), rt.bus_read32(base +% 8), rt.bus_read32(base +% 12) };
        }
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x3F000]))[0 .. 4 + 16 * 16], 0);
        _ = oracle.runInterp(0x0802C0C4, .{ dc.x, dc.y, dc.val, 0 });
        try std.testing.expectEqual(rt.bus_read32(0x0203_F000), nd0);
        for (0..nd0) |k| {
            const base = 0x0203_F004 +% @as(u32, @intCast(k)) * 16;
            const iarg = [4]u32{ rt.bus_read32(base), rt.bus_read32(base +% 4), rt.bus_read32(base +% 8), rt.bus_read32(base +% 12) };
            try std.testing.expectEqualSlices(u32, &iarg, &nargs0[k]);
        }

        // Alt digits (0x0802C11C)
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x3F000]))[0 .. 4 + 16 * 16], 0);
        battle.combat_flow.drawHudAltDecimalDigitsNative(dc.x, dc.y, dc.val);
        const nd1 = rt.bus_read32(0x0203_F000);
        try std.testing.expectEqual(nd0, nd1);
        var nargs1: [16][4]u32 = undefined;
        for (0..nd1) |k| {
            const base = 0x0203_F004 +% @as(u32, @intCast(k)) * 16;
            nargs1[k] = .{ rt.bus_read32(base), rt.bus_read32(base +% 4), rt.bus_read32(base +% 8), rt.bus_read32(base +% 12) };
        }
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x3F000]))[0 .. 4 + 16 * 16], 0);
        _ = oracle.runInterp(0x0802C11C, .{ dc.x, dc.y, dc.val, 0 });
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
        battle.combat_flow.fillBattleCurtainTileStripNative(fc.col, fc.tile, fc.pal);
        var nat_buf: [0x500]u8 = undefined;
        oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &nat_buf);

        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x12B40]))[0..0x500], 0xAA);
        _ = oracle.runInterp(0x0802C174, .{ fc.col, @bitCast(@as(i32, fc.tile)), @bitCast(@as(i32, fc.pal)), 0 });
        var int_buf: [0x500]u8 = undefined;
        oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &int_buf);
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
        battle.combat_flow.stepBattleCurtainOpenProcNative(proc0);
        var nat_open_tiles: [0x500]u8 = undefined;
        var nat_open_proc: [types.proc_slot_stride]u8 = undefined;
        oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &nat_open_tiles);
        oracle.readBytes(proc0, &nat_open_proc);

        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x12B40]))[0..0x500], 0);
        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0..types.proc_slot_stride], 0);
        rt.bus_write32(proc0 +% @offsetOf(types.ProcSlot, "on_idle"), 0x0802_C265);
        rt.bus_write16(proc0 +% types.ProcSlot.timer_1e_off, timer_val);
        _ = oracle.runInterp(0x0802C264, .{ proc0, 0, 0, 0 });
        var int_open_tiles: [0x500]u8 = undefined;
        var int_open_proc: [types.proc_slot_stride]u8 = undefined;
        oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &int_open_tiles);
        oracle.readBytes(proc0, &int_open_proc);
        try std.testing.expectEqualSlices(u8, &int_open_tiles, &nat_open_tiles);
        try std.testing.expectEqualSlices(u8, &int_open_proc, &nat_open_proc);

        // Close proc
        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x12B40]))[0..0x500], 0);
        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0..types.proc_slot_stride], 0);
        rt.bus_write32(proc0 +% @offsetOf(types.ProcSlot, "on_idle"), 0x0802_C2BD);
        rt.bus_write16(proc0 +% types.ProcSlot.timer_1e_off, timer_val);
        battle.combat_flow.stepBattleCurtainCloseProcNative(proc0);
        var nat_close_tiles: [0x500]u8 = undefined;
        var nat_close_proc: [types.proc_slot_stride]u8 = undefined;
        oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &nat_close_tiles);
        oracle.readBytes(proc0, &nat_close_proc);

        @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x12B40]))[0..0x500], 0);
        @memset(@as([*]u8, @ptrCast(&rt.iwram.?[0x0E10]))[0..types.proc_slot_stride], 0);
        rt.bus_write32(proc0 +% @offsetOf(types.ProcSlot, "on_idle"), 0x0802_C2BD);
        rt.bus_write16(proc0 +% types.ProcSlot.timer_1e_off, timer_val);
        _ = oracle.runInterp(0x0802C2BC, .{ proc0, 0, 0, 0 });
        var int_close_tiles: [0x500]u8 = undefined;
        var int_close_proc: [types.proc_slot_stride]u8 = undefined;
        oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &int_close_tiles);
        oracle.readBytes(proc0, &int_close_proc);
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
            battle.combat_flow.copyBytesNative(src_addr, dst_addr, len);
            var nat_cp: [32]u8 = undefined;
            oracle.readBytes(dst_addr, &nat_cp);

            @memset(@as([*]u8, @ptrCast(&rt.ewram.?[0x3F240]))[0..32], 0xEE);
            _ = oracle.runInterp(0x0802C5E0, .{ src_addr, dst_addr, len, 0 });
            var int_cp: [32]u8 = undefined;
            oracle.readBytes(dst_addr, &int_cp);
            try std.testing.expectEqualSlices(u8, &int_cp, &nat_cp);
        }
    }

    // 5. isCombatMenuRootProcDefNative (0x0802C680)
    for ([_]u32{ types.addr.combat_menu_root_proc_def, types.addr.combat_menu_root_proc_def + 1, 0 }) |ptr| {
        const nat_res = battle.combat_flow.isCombatMenuRootProcDefNative(ptr);
        const int_res = oracle.runInterp(0x0802C680, .{ ptr, 0, 0, 0 }) != 0;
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
        const nat_ptr = battle.combat_flow.selectMapBattleAttackAnimPtrNative(unit_a, unit_b);
        const int_ptr = oracle.runInterp(0x0802C94C, .{ unit_a, unit_b, 0, 0 });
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
        const nat_ord = battle.combat_flow.isUnitOrderedBeforeInBattleSceneNative(unit_a, unit_b);
        const int_ord: u8 = @truncate(oracle.runInterp(0x0802CE68, .{ unit_a, unit_b, 0, 0 }));
        try std.testing.expectEqual(int_ord, nat_ord);
    }

    // 8. saveUnitMoveOriginNative (0x0802D6F4) & restoreUnitMoveOriginNative (0x0802D70C)
    rt.bus_write16(types.addr.unit_move_origin, 0x0013);
    rt.bus_write16(types.addr.unit_move_origin +% 2, 0x0007);
    rt.bus_write32(types.addr.saved_unit_move_origin, 0);
    unit.actions.saveUnitMoveOriginNative();
    const nat_saved_orig = rt.bus_read32(types.addr.saved_unit_move_origin);
    rt.bus_write32(types.addr.saved_unit_move_origin, 0);
    _ = oracle.runInterp(0x0802D6F4, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read32(types.addr.saved_unit_move_origin), nat_saved_orig);

    rt.bus_write32(types.addr.unit_move_origin, 0);
    unit.actions.restoreUnitMoveOriginNative();
    const nat_rest_orig = rt.bus_read32(types.addr.unit_move_origin);
    rt.bus_write32(types.addr.unit_move_origin, 0);
    _ = oracle.runInterp(0x0802D70C, .{ 0, 0, 0, 0 });
    try std.testing.expectEqual(rt.bus_read32(types.addr.unit_move_origin), nat_rest_orig);

    // 9. launchCombatResolutionNative (0x0802CF04): target == 0 (ammo/wait) & target != 0 (anim-on/off/mode3)
    const seedCombatLaunch = struct {
        fn f(mode_09: u8, ctrl1: u8, atk_ammo: u16) void {
            oracle.resetWram();
            const ws = oracle.seedMapDimensions(16, 12);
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
            const e1 = oracle.seedEntity(1, 1, 0, 0);
            rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "army_id"), 1);
            rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "controller_type"), ctrl1);
            rt.bus_write8(e1 +% types.UnitEntity.hq_x_off, 2);
            rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "funds"), 500);

            const e2 = oracle.seedEntity(2, 2, 0, 0);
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
    battle.combat_flow.launchCombatResolutionNative(0, 10);
    var nat_u1_wait: [types.unit_record_stride]u8 = undefined;
    oracle.readBytes(rt.bus_read32(types.addr.unit_list_ptr) +% @as(u32, types.unit_record_stride), &nat_u1_wait);
    const nat_done = rt.bus_read8(types.addr.action_menu_done_flag);

    seedCombatLaunch(0, 0, 5);
    _ = oracle.runInterp(0x0802CF04, .{ 0, 10, 0, 0 });
    var int_u1_wait: [types.unit_record_stride]u8 = undefined;
    oracle.readBytes(rt.bus_read32(types.addr.unit_list_ptr) +% @as(u32, types.unit_record_stride), &int_u1_wait);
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
        battle.combat_flow.launchCombatResolutionNative(65, lc.timer);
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
        oracle.readBytes(types.addr.combat_side_summary_buf, &nat_sum);
        oracle.readBytes(types.addr.combat_side_unit_ptrs, &nat_ptrs);
        oracle.readBytes(types.addr.proc_table, &nat_procs);

        seedCombatLaunch(lc.mode, lc.ctrl, 9);
        _ = oracle.runInterp(0x0802CF04, .{ 65, lc.timer, 0, 0 });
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
        oracle.readBytes(types.addr.combat_side_summary_buf, &int_sum);
        oracle.readBytes(types.addr.combat_side_unit_ptrs, &int_ptrs);
        oracle.readBytes(types.addr.proc_table, &int_procs);
        try std.testing.expectEqualSlices(u8, &int_sum, &nat_sum);
        try std.testing.expectEqualSlices(u8, &int_ptrs, &nat_ptrs);
        try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
    }
}

test "oracle 9I.3-b2: menu predicates, anim/sound toggles, unit action predicates & M2.2 widenings" {
    oracle.resetWram();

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
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D768, .{ 0, 0, 0, 0 }))), battle.combat_flow.menuIsNotMode3Native());
    }

    // Real ROM map_ids: 116 (0x74, u16_1E=0), 130 (u16_1E=1), 1 (u16_1E=2), 0 (u16_1E=0xFFFF)
    for ([_]u8{ 116, 130, 1, 0 }) |mid| {
        rt.bus_write8(ui_state +% types.BattleUiState.map_id_off, mid);
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D77C, .{ 0, 0, 0, 0 }))), battle.combat_flow.menuIsPredeployedOrNoShopMapNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D7D0, .{ 0, 0, 0, 0 }))), battle.combat_flow.menuIsMapId0x74Native());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D7E4, .{ 0, 0, 0, 0 }))), battle.combat_flow.menuIsMapParam1EZeroNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D988, .{ 0, 0, 0, 0 }))), battle.preview.menuIsMapParam1ENot1Native());
    }

    for ([_]u8{ 0, 1, 2 }) |sf| {
        rt.bus_write8(ui_state +% types.BattleUiState.skip_fuel_off, sf);
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D7A0, .{ 0, 0, 0, 0 }))), battle.combat_flow.menuIsSkipFuelEnabledNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D7B8, .{ 0, 0, 0, 0 }))), battle.combat_flow.menuIsSkipFuelGuardNative());
    }

    for ([_]u8{ 0x74, 1 }) |mid| {
        for ([_]u8{ 0, 1, 2 }) |sf| {
            rt.bus_write8(ui_state +% types.BattleUiState.map_id_off, mid);
            rt.bus_write8(ui_state +% types.BattleUiState.skip_fuel_off, sf);
            try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D808, .{ 0, 0, 0, 0 }))), battle.combat_flow.menuCanShowSaveOrSuspendNative());
        }
    }

    for ([_]u8{ 0, 1, 2 }) |sf| {
        for ([_]u8{ 116, 1 }) |mid| { // u16_1E == 0 vs u16_1E == 2
            for ([_]u8{ 0, 1, 2, 3 }) |mode| {
                rt.bus_write8(ui_state +% types.BattleUiState.skip_fuel_off, sf);
                rt.bus_write8(ui_state +% types.BattleUiState.map_id_off, mid);
                rt.bus_write8(ui_state +% types.BattleUiState.mode_flag_09_off, mode);
                try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D82C, .{ 0, 0, 0, 0 }))), battle.combat_flow.menuCanShowAnimOption0Native());
                try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D85C, .{ 0, 0, 0, 0 }))), battle.combat_flow.menuCanSelectAnimMode0Native());
                try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D88C, .{ 0, 0, 0, 0 }))), battle.combat_flow.menuCanSelectAnimMode1Native());
                try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D8BC, .{ 0, 0, 0, 0 }))), battle.combat_flow.menuCanSelectAnimMode2Native());
                try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D8EC, .{ 0, 0, 0, 0 }))), battle.combat_flow.menuCanSelectAnimMode3Native());
            }
        }
    }

    for ([_]u8{ 0, 1, 2 }) |snd| {
        rt.bus_write8(ui_state +% types.BattleUiState.sound_flag_off, snd);
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D91C, .{ 0, 0, 0, 0 }))), battle.preview.menuIsSoundFlagOnNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D930, .{ 0, 0, 0, 0 }))), battle.preview.menuIsSoundFlagOffNative());
    }

    // menuCanUseCoPowerNative (0x0802D9AC)
    {
        const e1 = oracle.seedEntity(1, 1, 0, 0);
        rt.bus_write16(types.addr.active_cursor_state, 1);
        for ([_]u32{ 0, 999_999 }) |funds| {
            rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "funds"), funds);
            for ([_]u8{ 0, 1 }) |en| {
                rt.bus_write8(ui_state +% types.BattleUiState.co_powers_enabled_off, en);
                try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D9AC, .{ 0, 0, 0, 0 }))), battle.preview.menuCanUseCoPowerNative());
            }
        }
    }

    // 2. cycleBattleAnimModeAndPreviewNative (0x0802DF58) & toggleBattleSoundFlagAndRefreshNative (0x0802DFB8)
    const seedMenuEnv = struct {
        fn f(mode_09: u8, snd_flag: u8) void {
            oracle.resetWram();
            _ = oracle.seedMapDimensions(16, 12);
            _ = oracle.seedEntity(1, 1, 0, 0);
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
        battle.preview.cycleBattleAnimModeAndPreviewNative(4, 5, 6);
        const nat_mode = rt.bus_read8(ui_state +% types.BattleUiState.mode_flag_09_off);
        const nat_sum1a = rt.bus_read16(types.addr.result_summary_buf +% 0x1A);
        const expected_mode: u8 = if (start_mode == 3) 0 else start_mode + 1;
        try std.testing.expectEqual(expected_mode, nat_mode);
        try std.testing.expectEqual(@as(u16, expected_mode), nat_sum1a);
        var nat_procs: [4 * types.proc_slot_stride]u8 = undefined;
        var nat_anims: [4 * types.anim_slot_stride]u8 = undefined;
        oracle.readBytes(types.addr.proc_table, &nat_procs);
        oracle.readBytes(types.addr.anim_pool, &nat_anims);

        seedMenuEnv(start_mode, 1);
        _ = oracle.runInterp(0x0802DF58, .{ 4, 5, 6, 0 });
        try std.testing.expectEqual(rt.bus_read8(ui_state +% types.BattleUiState.mode_flag_09_off), nat_mode);
        try std.testing.expectEqual(rt.bus_read16(types.addr.result_summary_buf +% 0x1A), nat_sum1a);
        var int_procs: [4 * types.proc_slot_stride]u8 = undefined;
        var int_anims: [4 * types.anim_slot_stride]u8 = undefined;
        oracle.readBytes(types.addr.proc_table, &int_procs);
        oracle.readBytes(types.addr.anim_pool, &int_anims);
        try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
        try std.testing.expectEqualSlices(u8, &int_anims, &nat_anims);
    }

    for ([_]u8{ 0, 1 }) |start_snd| {
        seedMenuEnv(0, start_snd);
        battle.preview.toggleBattleSoundFlagAndRefreshNative();
        const nat_snd = rt.bus_read8(ui_state +% types.BattleUiState.sound_flag_off);
        try std.testing.expectEqual(@as(u8, 1 - start_snd), nat_snd);
        var nat_procs: [4 * types.proc_slot_stride]u8 = undefined;
        oracle.readBytes(types.addr.proc_table, &nat_procs);

        seedMenuEnv(0, start_snd);
        _ = oracle.runInterp(0x0802DFB8, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read8(ui_state +% types.BattleUiState.sound_flag_off), nat_snd);
        var int_procs: [4 * types.proc_slot_stride]u8 = undefined;
        oracle.readBytes(types.addr.proc_table, &int_procs);
        try std.testing.expectEqualSlices(u8, &int_procs, &nat_procs);
    }

    // 3. unit.zig action-menu predicates (0x0802D9D4..0x0802DE88)
    // 3a. menuHasActiveArmyUnitsNative (0x0802D9D4): 2 (empty), 0 (slot 1), 0 (slot 50), 2 (slot 51 out of slice)
    {
        oracle.resetWram();
        const ul = rt.bus_read32(types.addr.unit_list_ptr);
        rt.bus_write16(types.addr.active_army_unit_base, 0);
        try std.testing.expectEqual(@as(u8, 2), unit.actions.menuHasActiveArmyUnitsNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D9D4, .{ 0, 0, 0, 0 }))), unit.actions.menuHasActiveArmyUnitsNative());

        setUnit(ul, 0, 51, 1, 0, 1, 1, 100, 0, 99, 0, 0);
        try std.testing.expectEqual(@as(u8, 2), unit.actions.menuHasActiveArmyUnitsNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D9D4, .{ 0, 0, 0, 0 }))), unit.actions.menuHasActiveArmyUnitsNative());

        setUnit(ul, 0, 50, 1, 0, 2, 2, 100, 0, 99, 0, 0);
        try std.testing.expectEqual(@as(u8, 0), unit.actions.menuHasActiveArmyUnitsNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802D9D4, .{ 0, 0, 0, 0 }))), unit.actions.menuHasActiveArmyUnitsNative());
    }

    // 3b. Join, Capture (Sami vs Non-Sami), Load, Unload 0/1, Supply, Submerge/Surface, Direct/Indirect/Fog Attack
    const seedUnitMenuBoard = struct {
        fn f() struct { ws: u32, ul: u32, e1: u32, e2: u32 } {
            oracle.resetWram();
            const ws = oracle.seedMapDimensions(16, 12);
            const ul = rt.bus_read32(types.addr.unit_list_ptr);
            const e1 = oracle.seedEntity(1, 1, 0, 0);
            const e2 = oracle.seedEntity(2, 2, 0, 0);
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
            try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DA6C, .{ 0, 0, 0, 0 }))), unit.actions.menuCanJoinAtTargetTileNative());
            try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DD5C, .{ 0, 0, 0, 0 }))), unit.actions.menuCanLoadAtTargetTileNative());
            try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DACC, .{ 0, 0, 0, 0 }))), unit.actions.menuCanCaptureAtTargetTileNative());
            try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DB18, .{ 0, 0, 0, 0 }))), unit.actions.menuCanCaptureSamiNative());
            try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DB58, .{ 0, 0, 0, 0 }))), unit.actions.menuCanCaptureNonSamiNative());
        }

        // Joinable unit at (4,3) -> Join=0, Capture=1
        setUnit(b.ul, b.ws, 2, 1, 0, 4, 3, 50, 0, 99, 0, 0);
        try std.testing.expectEqual(@as(u8, 0), unit.actions.menuCanJoinAtTargetTileNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DA6C, .{ 0, 0, 0, 0 }))), unit.actions.menuCanJoinAtTargetTileNative());
        try std.testing.expectEqual(@as(u8, 1), unit.actions.menuCanCaptureAtTargetTileNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DACC, .{ 0, 0, 0, 0 }))), unit.actions.menuCanCaptureAtTargetTileNative());

        // Friendly APC (type 0x07) at (4,3) -> Load=0, Capture=1
        // Reset (4,3) fog_overlay to Plain (0x01) since APC unloads/loads on Plain
        rt.bus_write8(types.MapWorkspace.tileAddrU8(b.ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row3) +% 4), 0x01);
        setUnit(b.ul, b.ws, 2, 0x07, 0, 4, 3, 100, 0, 70, 0, 0);
        try std.testing.expectEqual(@as(u8, 0), unit.actions.menuCanLoadAtTargetTileNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DD5C, .{ 0, 0, 0, 0 }))), unit.actions.menuCanLoadAtTargetTileNative());
        try std.testing.expectEqual(@as(u8, 1), unit.actions.menuCanCaptureAtTargetTileNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DACC, .{ 0, 0, 0, 0 }))), unit.actions.menuCanCaptureAtTargetTileNative());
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

        try std.testing.expectEqual(@as(u8, 0), unit.actions.menuCanUnloadCargoSlot0Native());
        try std.testing.expectEqual(@as(u8, 0), unit.actions.menuCanUnloadCargoSlot1Native());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DD84, .{ 0, 0, 0, 0 }))), unit.actions.menuCanUnloadCargoSlot0Native());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DDC0, .{ 0, 0, 0, 0 }))), unit.actions.menuCanUnloadCargoSlot1Native());

        // Clear cargo slots -> both disabled (1)
        rt.bus_write8(b.ul +% 1 *% @as(u32, types.unit_record_stride) +% 7, 0);
        rt.bus_write8(b.ul +% 1 *% @as(u32, types.unit_record_stride) +% 8, 0);
        try std.testing.expectEqual(@as(u8, 1), unit.actions.menuCanUnloadCargoSlot0Native());
        try std.testing.expectEqual(@as(u8, 1), unit.actions.menuCanUnloadCargoSlot1Native());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DD84, .{ 0, 0, 0, 0 }))), unit.actions.menuCanUnloadCargoSlot0Native());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DDC0, .{ 0, 0, 0, 0 }))), unit.actions.menuCanUnloadCargoSlot1Native());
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
        try std.testing.expectEqual(@as(u8, 0), unit.actions.menuCanSupplyFromTargetTileNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DDFC, .{ 0, 0, 0, 0 }))), unit.actions.menuCanSupplyFromTargetTileNative());

        // Non-Sub (APC) -> Dive=1, Surface=1
        try std.testing.expectEqual(@as(u8, 1), unit.actions.menuCanSubmergeSubmarineNative());
        try std.testing.expectEqual(@as(u8, 1), unit.actions.menuCanSurfaceSubmarineNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DE4C, .{ 0, 0, 0, 0 }))), unit.actions.menuCanSubmergeSubmarineNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DE88, .{ 0, 0, 0, 0 }))), unit.actions.menuCanSurfaceSubmarineNative());

        // Submarine (0x18) surfaced -> Dive=0, Surface=1; submerged (status=0x20) -> Dive=1, Surface=0
        setUnit(b.ul, 0, 1, 0x18, 0, 4, 4, 100, 6, 60, 0, 0);
        try std.testing.expectEqual(@as(u8, 0), unit.actions.menuCanSubmergeSubmarineNative());
        try std.testing.expectEqual(@as(u8, 1), unit.actions.menuCanSurfaceSubmarineNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DE4C, .{ 0, 0, 0, 0 }))), unit.actions.menuCanSubmergeSubmarineNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DE88, .{ 0, 0, 0, 0 }))), unit.actions.menuCanSurfaceSubmarineNative());

        setUnit(b.ul, 0, 1, 0x18, types.UnitRecord.status_submerged_mask, 4, 4, 100, 6, 60, 0, 0);
        try std.testing.expectEqual(@as(u8, 1), unit.actions.menuCanSubmergeSubmarineNative());
        try std.testing.expectEqual(@as(u8, 0), unit.actions.menuCanSurfaceSubmarineNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DE4C, .{ 0, 0, 0, 0 }))), unit.actions.menuCanSubmergeSubmarineNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DE88, .{ 0, 0, 0, 0 }))), unit.actions.menuCanSurfaceSubmarineNative());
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
        try std.testing.expectEqual(@as(u8, 1), unit.actions.menuCanDirectAttackFromTargetTileNative());
        try std.testing.expectEqual(@as(u8, 2), unit.actions.menuCanIndirectAttackFromOriginNative());
        try std.testing.expectEqual(@as(u8, 1), unit.actions.menuCanIndirectAttackFogTargetNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DB98, .{ 0, 0, 0, 0 }))), unit.actions.menuCanDirectAttackFromTargetTileNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DC3C, .{ 0, 0, 0, 0 }))), unit.actions.menuCanIndirectAttackFromOriginNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DCC0, .{ 0, 0, 0, 0 }))), unit.actions.menuCanIndirectAttackFogTargetNative());

        // Place visible enemy Tank at (5,3) (dist=2) -> Direct=0, IndirectOrigin=1, FogIndirect=1
        setUnit(b.ul, b.ws, 65, 6, 0, 5, 3, 100, 9, 70, 0, 0);
        try std.testing.expectEqual(@as(u8, 0), unit.actions.menuCanDirectAttackFromTargetTileNative());
        try std.testing.expectEqual(@as(u8, 1), unit.actions.menuCanIndirectAttackFromOriginNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DB98, .{ 0, 0, 0, 0 }))), unit.actions.menuCanDirectAttackFromTargetTileNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DC3C, .{ 0, 0, 0, 0 }))), unit.actions.menuCanIndirectAttackFromOriginNative());

        // Hide enemy in fog (fogLayer 0 = 0 at (5,3), fog_enabled = 1) -> FogIndirect=0
        rt.bus_write8(ui_state +% types.BattleUiState.fog_enabled_off, 1);
        const row3 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(b.ws, 3));
        rt.bus_write8(types.MapWorkspace.fogLayerAddr(b.ws, 0) +% @as(u32, row3) +% 5, 0);
        rt.bus_write8(types.MapWorkspace.fogLayerAddr(b.ws, 1) +% @as(u32, row3) +% 5, 0);
        rt.bus_write8(b.ul +% 65 *% @as(u32, types.unit_record_stride) +% 1, types.UnitRecord.status_hidden_mask);
        try std.testing.expectEqual(@as(u8, 0), unit.actions.menuCanIndirectAttackFogTargetNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DCC0, .{ 0, 0, 0, 0 }))), unit.actions.menuCanIndirectAttackFogTargetNative());

        // Moved Artillery -> IndirectOrigin=1, Direct=1, FogIndirect=1
        rt.bus_write16(types.addr.unit_move_target, 4);
        try std.testing.expectEqual(@as(u8, 1), unit.actions.menuCanDirectAttackFromTargetTileNative());
        try std.testing.expectEqual(@as(u8, 1), unit.actions.menuCanIndirectAttackFromOriginNative());
        try std.testing.expectEqual(@as(u8, 1), unit.actions.menuCanIndirectAttackFogTargetNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DB98, .{ 0, 0, 0, 0 }))), unit.actions.menuCanDirectAttackFromTargetTileNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DC3C, .{ 0, 0, 0, 0 }))), unit.actions.menuCanIndirectAttackFromOriginNative());
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802DCC0, .{ 0, 0, 0, 0 }))), unit.actions.menuCanIndirectAttackFogTargetNative());
    }

    // 4. M2.2 Defensive Widening Edge-Case Tests
    // 4a. computeWeaponBaseDamageNative (battle.zig:2494-2553) with atk_type == 0 / def_type == 0 (secondary, primary & submerged)
    {
        oracle.resetWram();
        const ws = oracle.seedMapDimensions(16, 12);
        const ul = rt.bus_read32(types.addr.unit_list_ptr);
        _ = oracle.seedEntity(1, 1, 0, 0);
        _ = oracle.seedEntity(2, 2, 0, 0);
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
            battle.damage.computeWeaponBaseDamageNative(atk_ctx, def_ctx, wt.dist, 1);
            var nat_ctx: [0x1C]u8 = undefined;
            oracle.readBytes(atk_ctx, &nat_ctx);

            rt.bus_write16(atk_ctx +% @offsetOf(types.BattleSideCtx, "ammo"), wt.ammo);
            rt.bus_write16(atk_ctx +% @offsetOf(types.BattleSideCtx, "weapon_used"), 0);
            rt.bus_write16(atk_ctx +% @offsetOf(types.BattleSideCtx, "counter_power"), 0);
            _ = oracle.runInterp(0x08022BFC, .{ atk_ctx, def_ctx, @as(u32, @bitCast(@as(i32, wt.dist))), 1 });
            var int_ctx: [0x1C]u8 = undefined;
            oracle.readBytes(atk_ctx, &int_ctx);
            try std.testing.expectEqualSlices(u8, &int_ctx, &nat_ctx);
        }
    }

    // 4b. renderBattleInfoHudNative (ui.zig:17006) with army_id == 0 (unit_co_id == 0 -> -0x20 offset, NOT +0x1FE0)
    {
        oracle.resetWram();
        const ws = oracle.seedMapDimensions(16, 12);
        const ul = rt.bus_read32(types.addr.unit_list_ptr);
        const e1 = oracle.seedEntity(1, 1, 0, 0);
        const e2 = oracle.seedEntity(2, 2, 0, 0);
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
        ui.menus.renderBattleInfoHudNative();
        var nat_pbuf: [1024]u8 = undefined;
        oracle.readBytes(types.addr.palette_shadow_buf, &nat_pbuf);

        seedHud0();
        _ = oracle.runInterp(0x0802AD80, .{ 0, 0, 0, 0 });
        var int_pbuf: [1024]u8 = undefined;
        oracle.readBytes(types.addr.palette_shadow_buf, &int_pbuf);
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
            oracle.resetWram();
            const ws = oracle.seedMapDimensions(16, 12);
            rt.bus_write16(ws +% types.CameraState.flags_10_off, tc.cam_flags);
            rt.bus_write16(types.addr.cursor_x_px, tc.cx_px);
            rt.bus_write16(types.addr.cursor_y_px, tc.cy_px);
            const nat_res = battle.preview.isCameraAndCursorTileAlignedNative();
            const int_res = @as(u8, @truncate(oracle.runInterp(0x0802EF2C, .{ 0, 0, 0, 0 }))) != 0;
            try std.testing.expectEqual(int_res, nat_res);
        }
    }

    // 2. canActiveUnitStopAtTileNative (0x0802FA70)
    {
        const seedStopEnv = struct {
            fn f(sel_idx: u8, active_base: u16, reach_cost: u8, occ_idx: u8, occ_type: u8, occ_hp: u8, cargo_a: u8, cargo_b: u8) struct { ws: u32, ul: u32 } {
                oracle.resetWram();
                const ws = oracle.seedMapDimensions(16, 12);
                const ul = rt.bus_read32(types.addr.unit_list_ptr);
                _ = oracle.seedEntity(1, 1, 0, 0);
                _ = oracle.seedEntity(2, 2, 0, 0);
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
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802FA70, .{ 4, 2, 0, 0 }))) != 0, battle.preview.canActiveUnitStopAtTileNative(4, 2));
        try std.testing.expect(!battle.preview.canActiveUnitStopAtTileNative(4, 2));

        // Unreachable (> 0x78)
        _ = seedStopEnv(1, 0, 0x79, 0, 0, 0, 0, 0);
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802FA70, .{ 4, 2, 0, 0 }))) != 0, battle.preview.canActiveUnitStopAtTileNative(4, 2));
        try std.testing.expect(!battle.preview.canActiveUnitStopAtTileNative(4, 2));

        // Empty reachable tile
        _ = seedStopEnv(1, 0, 0x78, 0, 0, 0, 0, 0);
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802FA70, .{ 4, 2, 0, 0 }))) != 0, battle.preview.canActiveUnitStopAtTileNative(4, 2));
        try std.testing.expect(battle.preview.canActiveUnitStopAtTileNative(4, 2));

        // Enemy unit at tile
        _ = seedStopEnv(1, 0, 2, 65, 1, 100, 0, 0);
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802FA70, .{ 4, 2, 0, 0 }))) != 0, battle.preview.canActiveUnitStopAtTileNative(4, 2));
        try std.testing.expect(!battle.preview.canActiveUnitStopAtTileNative(4, 2));

        // Joinable friendly Infantry (50 + 50 <= 100)
        _ = seedStopEnv(1, 0, 2, 2, 1, 50, 0, 0);
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802FA70, .{ 4, 2, 0, 0 }))) != 0, battle.preview.canActiveUnitStopAtTileNative(4, 2));
        try std.testing.expect(battle.preview.canActiveUnitStopAtTileNative(4, 2));

        // Non-joinable friendly Infantry (100 HP target cannot join)
        _ = seedStopEnv(1, 0, 2, 2, 1, 100, 0, 0);
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802FA70, .{ 4, 2, 0, 0 }))) != 0, battle.preview.canActiveUnitStopAtTileNative(4, 2));
        try std.testing.expect(!battle.preview.canActiveUnitStopAtTileNative(4, 2));

        // Loadable friendly APC (empty cargo)
        _ = seedStopEnv(1, 0, 2, 2, 7, 100, 0, 0);
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802FA70, .{ 4, 2, 0, 0 }))) != 0, battle.preview.canActiveUnitStopAtTileNative(4, 2));
        try std.testing.expect(battle.preview.canActiveUnitStopAtTileNative(4, 2));

        // Full friendly APC (cargo_a != 0)
        _ = seedStopEnv(1, 0, 2, 2, 7, 100, 3, 0);
        try std.testing.expectEqual(@as(u8, @truncate(oracle.runInterp(0x0802FA70, .{ 4, 2, 0, 0 }))) != 0, battle.preview.canActiveUnitStopAtTileNative(4, 2));
        try std.testing.expect(!battle.preview.canActiveUnitStopAtTileNative(4, 2));
    }

    // 3. validateAndTruncatePathNative (0x0802FB14)
    {
        const seedPathEnv = struct {
            fn f(steps: []const u8, trap_enemy: bool) u32 {
                oracle.resetWram();
                const ws = oracle.seedMapDimensions(16, 12);
                const ul = rt.bus_read32(types.addr.unit_list_ptr);
                rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
                const e1 = oracle.seedEntity(1, 1, 0, 0);
                const e2 = oracle.seedEntity(2, 2, 0, 0);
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
                oracle.writeBytes(pbuf, steps);
                rt.bus_write16(types.addr.unit_move_target, 0x99);
                rt.bus_write16(types.addr.unit_move_target +% 2, 0x99);
                rt.bus_write8(types.addr.move_fuel_cost, 0x99);
                return pbuf;
            }
        }.f;

        // Immediate terminator (4) -> false
        {
            const pbuf = seedPathEnv(&[_]u8{4}, true);
            const nat_ok = battle.preview.validateAndTruncatePathNative(2, 2, pbuf, 7);
            const pbuf2 = seedPathEnv(&[_]u8{4}, true);
            const int_ok = @as(u8, @truncate(oracle.runInterp(0x0802FB14, .{ 2, 2, pbuf2, 7 }))) != 0;
            try std.testing.expectEqual(int_ok, nat_ok);
            try std.testing.expect(!nat_ok);
        }

        // Clear multi-step path passing friendly unit (1=right, 2=down, 0=left, 3=up, 4=end)
        {
            const steps = [_]u8{ 1, 2, 0, 3, 4 };
            const pbuf1 = seedPathEnv(&steps, false);
            const nat_ok = battle.preview.validateAndTruncatePathNative(2, 2, pbuf1, 4);
            var nat_buf: [16]u8 = undefined;
            oracle.readBytes(pbuf1, &nat_buf);

            const pbuf2 = seedPathEnv(&steps, false);
            const int_ok = @as(u8, @truncate(oracle.runInterp(0x0802FB14, .{ 2, 2, pbuf2, 4 }))) != 0;
            var int_buf: [16]u8 = undefined;
            oracle.readBytes(pbuf2, &int_buf);

            try std.testing.expectEqual(int_ok, nat_ok);
            try std.testing.expect(!nat_ok);
            try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);
        }

        // Fog-hidden enemy trap at step 1 (3,3) -> truncates to [0xA, mode] and records prev (3,2) + fuel cost 5
        {
            const steps = [_]u8{ 1, 2, 1, 4 };
            const pbuf1 = seedPathEnv(&steps, true);
            const nat_ok = battle.preview.validateAndTruncatePathNative(2, 2, pbuf1, 4);
            var nat_buf: [16]u8 = undefined;
            oracle.readBytes(pbuf1, &nat_buf);
            const nat_tx = rt.bus_read16(types.addr.unit_move_target);
            const nat_ty = rt.bus_read16(types.addr.unit_move_target +% 2);
            const nat_fuel = rt.bus_read8(types.addr.move_fuel_cost);

            const pbuf2 = seedPathEnv(&steps, true);
            const int_ok = @as(u8, @truncate(oracle.runInterp(0x0802FB14, .{ 2, 2, pbuf2, 4 }))) != 0;
            var int_buf: [16]u8 = undefined;
            oracle.readBytes(pbuf2, &int_buf);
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
                oracle.resetWram();
                const ws = oracle.seedMapDimensions(16, 12);
                const ul = rt.bus_read32(types.addr.unit_list_ptr);
                rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
                const e1 = oracle.seedEntity(1, 1, 0, 0);
                const e2 = oracle.seedEntity(2, 2, 0, 0);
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
                map.terrain.fillReachabilityGridNative(0xFF);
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
        battle.preview.confirmUnitMovePathNative(4, 2);
        const nat_s_un = rt.bus_read16(types.addr.battle_substate);
        _ = seedConfirmEnv(0xFF, false);
        _ = oracle.runInterp(0x0802F94C, .{ 4, 2, 0, 0 });
        const int_s_un = rt.bus_read16(types.addr.battle_substate);
        try std.testing.expectEqual(int_s_un, nat_s_un);
        try std.testing.expectEqual(@as(u16, 1), nat_s_un);

        // Same-tile (2, 2) -> substate = 3, fuel unchanged (60)
        const nsame = seedConfirmEnv(2, false);
        battle.preview.confirmUnitMovePathNative(2, 2);
        const nat_same_sub = rt.bus_read16(types.addr.battle_substate);
        const nat_same_fuel = rt.bus_read8(nsame.ul +% 1 *% @as(u32, types.unit_record_stride) +% 6);
        const isame = seedConfirmEnv(2, false);
        _ = oracle.runInterp(0x0802F94C, .{ 2, 2, 0, 0 });
        const int_same_sub = rt.bus_read16(types.addr.battle_substate);
        const int_same_fuel = rt.bus_read8(isame.ul +% 1 *% @as(u32, types.unit_record_stride) +% 6);
        try std.testing.expectEqual(int_same_sub, nat_same_sub);
        try std.testing.expectEqual(int_same_fuel, nat_same_fuel);
        try std.testing.expectEqual(@as(u16, 3), nat_same_sub);

        // Multi-tile valid (4, 2) -> substate = 3, fuel consumed
        const nvalid = seedConfirmEnv(2, false);
        battle.preview.confirmUnitMovePathNative(4, 2);
        const nat_val_sub = rt.bus_read16(types.addr.battle_substate);
        const nat_val_fuel = rt.bus_read8(nvalid.ul +% 1 *% @as(u32, types.unit_record_stride) +% 6);
        const ivalid = seedConfirmEnv(2, false);
        _ = oracle.runInterp(0x0802F94C, .{ 4, 2, 0, 0 });
        const int_val_sub = rt.bus_read16(types.addr.battle_substate);
        const int_val_fuel = rt.bus_read8(ivalid.ul +% 1 *% @as(u32, types.unit_record_stride) +% 6);
        try std.testing.expectEqual(int_val_sub, nat_val_sub);
        try std.testing.expectEqual(int_val_fuel, nat_val_fuel);

        // Blocked by hidden enemy at (3, 2) -> substate = 5, path truncated with 0xA
        _ = seedConfirmEnv(2, true);
        battle.preview.confirmUnitMovePathNative(4, 2);
        const nat_blk_sub = rt.bus_read16(types.addr.battle_substate);
        var nat_pbuf: [16]u8 = undefined;
        oracle.readBytes(types.addr.path_step_buf, &nat_pbuf);
        _ = seedConfirmEnv(2, true);
        _ = oracle.runInterp(0x0802F94C, .{ 4, 2, 0, 0 });
        const int_blk_sub = rt.bus_read16(types.addr.battle_substate);
        var int_pbuf: [16]u8 = undefined;
        oracle.readBytes(types.addr.path_step_buf, &int_pbuf);
        try std.testing.expectEqual(int_blk_sub, nat_blk_sub);
        try std.testing.expectEqual(@as(u16, 5), nat_blk_sub);
        try std.testing.expectEqualSlices(u8, &int_pbuf, &nat_pbuf);
    }

    // 5. initBattleBgTilemapBufferNative (0x0802F384) & initBattleBg2ReachTilemapBufferNative (0x0802F4A4)
    {
        const seedTilemapEnv = struct {
            fn f(w: u16, h: u16) void {
                oracle.resetWram();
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
            battle.preview.initBattleBgTilemapBufferNative();
            var nat_bg: [2048]u8 = undefined;
            oracle.readBytes(types.addr.bg_tilemap_buffer, &nat_bg);

            seedTilemapEnv(tc.w, tc.h);
            _ = oracle.runInterp(0x0802F384, .{ 0, 0, 0, 0 });
            var int_bg: [2048]u8 = undefined;
            oracle.readBytes(types.addr.bg_tilemap_buffer, &int_bg);
            try std.testing.expectEqualSlices(u8, &int_bg, &nat_bg);

            // 0x0802F4A4 -> bg2_reach_tilemap_buf
            seedTilemapEnv(tc.w, tc.h);
            battle.preview.initBattleBg2ReachTilemapBufferNative();
            var nat_bg2: [2048]u8 = undefined;
            oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &nat_bg2);
            const nat_d = rt.bus_read16(0x0300_31D4);

            seedTilemapEnv(tc.w, tc.h);
            _ = oracle.runInterp(0x0802F4A4, .{ 0, 0, 0, 0 });
            var int_bg2: [2048]u8 = undefined;
            oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &int_bg2);
            const int_d = rt.bus_read16(0x0300_31D4);
            try std.testing.expectEqual(int_d, nat_d);
            try std.testing.expectEqualSlices(u8, &int_bg2, &nat_bg2);
        }
    }

    // 6. drawBuyMenuVisibleRowsNative (0x0802EA80) & refreshBuyMenuScrollAndDescNative (0x0802ECDC)
    {
        const seedBuyRowsEnv = struct {
            fn f(cursor: i16, scroll: i16, total: i16) u32 {
                oracle.resetWram();
                _ = oracle.seedMapDimensions(16, 12);
                const e1 = oracle.seedEntity(1, 1, 0, 0);
                rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "gold"), 8000);
                rt.bus_write16(types.addr.active_cursor_state, 1);
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
                rt.bus_write16(types.addr.active_army_unit_base, 0x0000);
                battle.preview.populateProductionBuyListNative(0x07); // populates ground units (> 7)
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
            battle.preview.drawBuyMenuVisibleRowsNative(scroll_top);
            var nat_bg2: [2048]u8 = undefined;
            var nat_anim: [0x200]u8 = undefined;
            oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &nat_bg2);
            oracle.readBytes(types.addr.anim_pool, &nat_anim);

            _ = seedBuyRowsEnv(0, scroll_top, 10);
            _ = oracle.runInterp(0x0802EA80, .{ @bitCast(@as(i32, scroll_top)), 0, 0, 0 });
            var int_bg2: [2048]u8 = undefined;
            var int_anim: [0x200]u8 = undefined;
            oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &int_bg2);
            oracle.readBytes(types.addr.anim_pool, &int_anim);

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
            battle.preview.refreshBuyMenuScrollAndDescNative(p_nat);
            const nat_s = rt.bus_read16(p_nat +% 0x1E);
            var nat_bg2: [2048]u8 = undefined;
            oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &nat_bg2);

            const p_int = seedBuyRowsEnv(tc.cursor, tc.scroll, tc.total);
            _ = oracle.runInterp(0x0802ECDC, .{ p_int, 0, 0, 0 });
            const int_s = rt.bus_read16(p_int +% 0x1E);
            var int_bg2: [2048]u8 = undefined;
            oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &int_bg2);

            try std.testing.expectEqual(int_s, nat_s);
            try std.testing.expectEqualSlices(u8, &int_bg2, &nat_bg2);
        }
    }

    // 7. startEnemyAttackRangePreviewNative (0x0802F648)
    {
        const seedRangePreviewEnv = struct {
            fn f(utype: u8) u32 {
                oracle.resetWram();
                const ws = oracle.seedMapDimensions(16, 12);
                const ul = rt.bus_read32(types.addr.unit_list_ptr);
                rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
                _ = oracle.seedEntity(1, 1, 0, 0);
                _ = oracle.seedEntity(2, 2, 0, 0);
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
            const nat_ok = battle.preview.startEnemyAttackRangePreviewNative(5, 5);
            const nat_sub = rt.bus_read16(types.addr.battle_substate);
            var nat_reach: [16 * 12]u8 = undefined;
            oracle.readBytes(nws +% types.MapWorkspace.ai_reach_layer_off, &nat_reach);

            const iws = seedRangePreviewEnv(ut);
            const int_ok = @as(u8, @truncate(oracle.runInterp(0x0802F648, .{ 5, 5, 0, 0 }))) != 0;
            const int_sub = rt.bus_read16(types.addr.battle_substate);
            var int_reach: [16 * 12]u8 = undefined;
            oracle.readBytes(iws +% types.MapWorkspace.ai_reach_layer_off, &int_reach);

            try std.testing.expectEqual(int_ok, nat_ok);
            try std.testing.expectEqual(int_sub, nat_sub);
            try std.testing.expectEqualSlices(u8, &int_reach, &nat_reach);
        }
    }

    // 8. selectTileOrUnitOnMapNative (0x0802F7E4)
    {
        const seedSelectEnv = struct {
            fn f(terrain_id: u8, utype: u8, unit_status: u8) u32 {
                oracle.resetWram();
                const ws = oracle.seedMapDimensions(16, 12);
                const ul = rt.bus_read32(types.addr.unit_list_ptr);
                rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
                const e1 = oracle.seedEntity(1, 1, 0, 0);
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
            battle.preview.selectTileOrUnitOnMapNative(4, 4);
            const nat_sub = rt.bus_read16(types.addr.battle_substate);
            const nat_cnt = rt.bus_read16(types.addr.buy_menu_unit_count);
            var nat_reach: [16 * 12]u8 = undefined;
            oracle.readBytes(nws +% types.MapWorkspace.ai_reach_layer_off, &nat_reach);

            const iws = seedSelectEnv(tc.tid, tc.ut, tc.st);
            _ = oracle.runInterp(0x0802F7E4, .{ 4, 4, 0, 0 });
            const int_sub = rt.bus_read16(types.addr.battle_substate);
            const int_cnt = rt.bus_read16(types.addr.buy_menu_unit_count);
            var int_reach: [16 * 12]u8 = undefined;
            oracle.readBytes(iws +% types.MapWorkspace.ai_reach_layer_off, &int_reach);

            try std.testing.expectEqual(int_sub, nat_sub);
            try std.testing.expectEqual(int_cnt, nat_cnt);
            try std.testing.expectEqualSlices(u8, &int_reach, &nat_reach);
        }
    }

    // 9. dispatchBattleSubstateNative (0x0802EF60) switch arms (0, 1, 2, 4, 6, 8, 9)
    {
        const seedDispatchEnv = struct {
            fn f(sub: u16, held_keys: u16, new_keys: u16, done_flag: u8) void {
                oracle.resetWram();
                const ws = oracle.seedMapDimensions(16, 12);
                const ul = rt.bus_read32(types.addr.unit_list_ptr);
                rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
                _ = oracle.seedEntity(1, 1, 0, 0);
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
                map.terrain.fillReachabilityGridNative(0xFF);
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
            battle.preview.dispatchBattleSubstateNative();
            const nat_sub = rt.bus_read16(types.addr.battle_substate);
            const nat_cx = rt.bus_read16(types.addr.cursor_tile_x);

            seedDispatchEnv(tc.sub, tc.held, tc.new_k, tc.done);
            _ = oracle.runInterp(0x0802EF60, .{ 0, 0, 0, 0 });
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
                oracle.resetWram();
                rt.bus_write32(types.addr.link_sio_state_90, 0xCAFE_BABE);
                rt.bus_write32(types.addr.link_sio_flags, flags);
                rt.bus_write32(types.addr.link_sio_state_88, 0x1234_5678);
                rt.bus_write32(types.addr.link_sio_phase, 2);
            }
        }.f;

        for ([_]u32{ 0x0000_0004, 0xC000_0007, 0xFFFF_FFFF }) |flags| {
            seedSioEnv(flags);
            battle.preview.disableLinkSioTransferNative();
            const nat_90 = rt.bus_read32(types.addr.link_sio_state_90);
            const nat_84 = rt.bus_read32(types.addr.link_sio_flags);
            const nat_88 = rt.bus_read32(types.addr.link_sio_state_88);
            const nat_94 = rt.bus_read32(types.addr.link_sio_phase);

            seedSioEnv(flags);
            _ = oracle.runInterp(0x0802FEA8, .{ 0, 0, 0, 0 });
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
                oracle.resetWram();
                _ = oracle.seedMapDimensions(16, 12);
                const e1 = oracle.seedEntity(1, co_id, active_flag, 0);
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
                    battle.preview.populateProductionBuyListNative(mask);
                    const nat_cnt = rt.bus_read16(types.addr.buy_menu_unit_count);
                    var nat_buf: [128]u8 = undefined;
                    oracle.readBytes(types.addr.buy_menu_unit_list, &nat_buf);

                    seedBuyEnv(cfg.en, cfg.co_id, cfg.active, gold);
                    _ = oracle.runInterp(0x0802E818, .{ mask, 0, 0, 0 });
                    const int_cnt = rt.bus_read16(types.addr.buy_menu_unit_count);
                    var int_buf: [128]u8 = undefined;
                    oracle.readBytes(types.addr.buy_menu_unit_list, &int_buf);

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
                oracle.resetWram();
                const ws = oracle.seedMapDimensions(16, 12);
                const e1 = oracle.seedEntity(1, 1, 0, 0);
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
            battle.preview.openProductionBuyMenuNative(4, 3);
            const nat_cnt = rt.bus_read16(types.addr.buy_menu_unit_count);
            const nat_lock = rt.bus_read16(types.addr.battle_lock_a);
            var nat_list: [128]u8 = undefined;
            var nat_procs: [4 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.buy_menu_unit_list, &nat_list);
            oracle.readBytes(types.addr.proc_table, &nat_procs);

            seedOpenBuyEnv(4, 3, tid);
            _ = oracle.runInterp(0x0802E778, .{ 4, 3, 0, 0 });
            const int_cnt = rt.bus_read16(types.addr.buy_menu_unit_count);
            const int_lock = rt.bus_read16(types.addr.battle_lock_a);
            var int_list: [128]u8 = undefined;
            var int_procs: [4 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.buy_menu_unit_list, &int_list);
            oracle.readBytes(types.addr.proc_table, &int_procs);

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
                oracle.resetWram();
                var i: u32 = 0;
                while (i < 2048) : (i += 1) {
                    rt.bus_write8(types.addr.bg2_reach_tilemap_buf +% i, @truncate((i *% 7) ^ 0x5A));
                }
                rt.bus_write16(0x0300_31D4, 0);
            }
        }.f;

        seedBg2();
        battle.preview.clearBuyMenuBgTilemapNative();
        var nat_bg2: [2048]u8 = undefined;
        oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &nat_bg2);
        const nat_dirty = rt.bus_read16(0x0300_31D4);

        seedBg2();
        _ = oracle.runInterp(0x0802E984, .{ 0, 0, 0, 0 });
        var int_bg2: [2048]u8 = undefined;
        oracle.readBytes(types.addr.bg2_reach_tilemap_buf, &int_bg2);
        const int_dirty = rt.bus_read16(0x0300_31D4);

        try std.testing.expectEqual(int_dirty, nat_dirty);
        try std.testing.expectEqualSlices(u8, &int_bg2, &nat_bg2);
    }

    // 4. getBattlePopupWindowRowNative (0x0802E4E8)
    {
        for ([_]u16{ 0, 0x0F, 0x10, 0x14 }) |row_val| {
            oracle.resetWram();
            const p2 = types.addr.proc_table +% 2 *% types.proc_slot_stride;
            rt.bus_write32(p2 +% @offsetOf(types.ProcSlot, "script_start"), types.addr.battle_popup_window_proc_def);
            rt.bus_write16(p2 +% 0x48, row_val);
            const nat_row = battle.preview.getBattlePopupWindowRowNative();
            const int_row: u16 = @truncate(oracle.runInterp(0x0802E4E8, .{ 0, 0, 0, 0 }));
            try std.testing.expectEqual(int_row, nat_row);
            try std.testing.expectEqual(@as(u16, if (row_val > 0xF) 0x10 else 1), nat_row);
        }
        // Not found in proc_table case
        oracle.resetWram();
        const nat_nf = battle.preview.getBattlePopupWindowRowNative();
        const int_nf: u16 = @truncate(oracle.runInterp(0x0802E4E8, .{ 0, 0, 0, 0 }));
        try std.testing.expectEqual(int_nf, nat_nf);
    }

    // 5. cycleBattleUiMode2CNative (0x0802E0E0): 0 -> 1 -> 2 -> 0 (plus 3 -> 0)
    {
        for ([_]u8{ 0, 1, 2, 3 }) |start_mode| {
            oracle.resetWram();
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, start_mode);
            battle.preview.cycleBattleUiMode2CNative();
            const nat_mode = rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.weather_off);
            var nat_pal: [0x400]u8 = undefined;
            var nat_vram: [0xE00]u8 = undefined;
            oracle.readBytes(types.addr.palette_shadow_buf, &nat_pal);
            oracle.readBytes(0x0601_06C0, &nat_vram);

            oracle.resetWram();
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, start_mode);
            _ = oracle.runInterp(0x0802E0E0, .{ 0, 0, 0, 0 });
            const int_mode = rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.weather_off);
            var int_pal: [0x400]u8 = undefined;
            var int_vram: [0xE00]u8 = undefined;
            oracle.readBytes(types.addr.palette_shadow_buf, &int_pal);
            oracle.readBytes(0x0601_06C0, &int_vram);

            try std.testing.expectEqual(int_mode, nat_mode);
            try std.testing.expectEqualSlices(u8, &int_pal, &nat_pal);
            try std.testing.expectEqualSlices(u8, &int_vram, &nat_vram);
        }
    }

    // 6. commitMenuDeleteRefundActionNative (0x0802E384): hp=100, hp=51, hp=0
    {
        const seedDeleteEnv = struct {
            fn f(utype: u8, hp: u8) struct { ws: u32, ul: u32, e1: u32 } {
                oracle.resetWram();
                const ws = oracle.seedMapDimensions(16, 12);
                const ul = rt.bus_read32(types.addr.unit_list_ptr);
                rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
                const e1 = oracle.seedEntity(1, 1, 0, 0);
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
            battle.preview.commitMenuDeleteRefundActionNative();
            const nat_gold = rt.bus_read32(nenv.e1 +% @offsetOf(types.UnitEntity, "gold"));
            const nat_done = rt.bus_read8(types.addr.action_menu_done_flag);
            const nat_cnt = rt.bus_read8(types.addr.unit_active_count);
            var nat_unit: [types.unit_record_stride]u8 = undefined;
            oracle.readBytes(nenv.ul +% @as(u32, types.unit_record_stride), &nat_unit);

            const ienv = seedDeleteEnv(tc.utype, tc.hp);
            _ = oracle.runInterp(0x0802E384, .{ 0, 0, 0, 0 });
            const int_gold = rt.bus_read32(ienv.e1 +% @offsetOf(types.UnitEntity, "gold"));
            const int_done = rt.bus_read8(types.addr.action_menu_done_flag);
            const int_cnt = rt.bus_read8(types.addr.unit_active_count);
            var int_unit: [types.unit_record_stride]u8 = undefined;
            oracle.readBytes(ienv.ul +% @as(u32, types.unit_record_stride), &int_unit);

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

            oracle.resetWram();
            zeroVram(dst_base);
            rt.bus_write32(types.addr.bg2_cnt_shadow, bg2cnt);
            battle.preview.loadBattleMenuActionIconsNative();
            var nat_vram: [0x1000]u8 = undefined;
            oracle.readBytes(dst_base, &nat_vram);

            oracle.resetWram();
            zeroVram(dst_base);
            rt.bus_write32(types.addr.bg2_cnt_shadow, bg2cnt);
            _ = oracle.runInterp(0x0802E488, .{ 0, 0, 0, 0 });
            var int_vram: [0x1000]u8 = undefined;
            oracle.readBytes(dst_base, &int_vram);

            try std.testing.expectEqualSlices(u8, &int_vram, &nat_vram);
        }
    }

    // 8. openMapOrUnitActionMenuNative (0x0802E600), openFieldOptionsMenuNative (0x0802E668),
    //    openCoCommandMenuNative (0x0802E6BC), openUnitActionMenuNative (0x0802E730)
    {
        const seedActionMenusEnv = struct {
            fn f(cursor_x: u16, cam_px_x: i16, guard_val: u8) void {
                oracle.resetWram();
                const ws = oracle.seedMapDimensions(16, 12);
                const e1 = oracle.seedEntity(1, 1, 0, 0);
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
            battle.preview.openMapOrUnitActionMenuNative();
            var nat_p0: [8 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &nat_p0);
            const nat_l0 = rt.bus_read16(types.addr.battle_lock_a);

            seedActionMenusEnv(tc.cx, tc.cam_x, tc.guard);
            _ = oracle.runInterp(0x0802E600, .{ 0, 0, 0, 0 });
            var int_p0: [8 * types.proc_slot_stride]u8 = undefined;
            oracle.readBytes(types.addr.proc_table, &int_p0);
            const int_l0 = rt.bus_read16(types.addr.battle_lock_a);
            try std.testing.expectEqual(int_l0, nat_l0);
            try std.testing.expectEqualSlices(u8, &int_p0, &nat_p0);

            // 0x0802E668
            seedActionMenusEnv(tc.cx, tc.cam_x, tc.guard);
            const sp_before_668 = rt.r[13];
            battle.preview.openFieldOptionsMenuNative();
            try std.testing.expectEqual(sp_before_668, rt.r[13]);
            oracle.readBytes(types.addr.proc_table, &nat_p0);
            const nat_l1 = rt.bus_read16(types.addr.battle_lock_a);

            seedActionMenusEnv(tc.cx, tc.cam_x, tc.guard);
            _ = oracle.runInterp(0x0802E668, .{ 0, 0, 0, 0 });
            oracle.readBytes(types.addr.proc_table, &int_p0);
            const int_l1 = rt.bus_read16(types.addr.battle_lock_a);
            try std.testing.expectEqual(int_l1, nat_l1);
            try std.testing.expectEqualSlices(u8, &int_p0, &nat_p0);

            // 0x0802E6BC
            seedActionMenusEnv(tc.cx, tc.cam_x, tc.guard);
            const sp_before_6bc = rt.r[13];
            battle.preview.openCoCommandMenuNative();
            try std.testing.expectEqual(sp_before_6bc, rt.r[13]);
            oracle.readBytes(types.addr.proc_table, &nat_p0);
            const nat_l2 = rt.bus_read16(types.addr.battle_lock_a);

            seedActionMenusEnv(tc.cx, tc.cam_x, tc.guard);
            _ = oracle.runInterp(0x0802E6BC, .{ 0, 0, 0, 0 });
            oracle.readBytes(types.addr.proc_table, &int_p0);
            const int_l2 = rt.bus_read16(types.addr.battle_lock_a);
            try std.testing.expectEqual(int_l2, nat_l2);
            try std.testing.expectEqualSlices(u8, &int_p0, &nat_p0);

            // 0x0802E730
            seedActionMenusEnv(tc.cx, tc.cam_x, tc.guard);
            battle.preview.openUnitActionMenuNative();
            oracle.readBytes(types.addr.proc_table, &nat_p0);
            const nat_l3 = rt.bus_read16(types.addr.battle_lock_a);

            seedActionMenusEnv(tc.cx, tc.cam_x, tc.guard);
            _ = oracle.runInterp(0x0802E730, .{ 0, 0, 0, 0 });
            oracle.readBytes(types.addr.proc_table, &int_p0);
            const int_l3 = rt.bus_read16(types.addr.battle_lock_a);
            try std.testing.expectEqual(int_l3, nat_l3);
            try std.testing.expectEqualSlices(u8, &int_p0, &nat_p0);
        }
    }
}

// ---------------------------------------------------------------------------
// Phase 9I.4-b1 — Link / SIO IRQ, Session State & Ring-Buffer Sync (0x08030010..0x08031870)
// ---------------------------------------------------------------------------

test "oracle: func_08052F10 battle portrait OAM tile and anim slot update" {
    oracle.ensureInit();

    const seed = struct {
        fn run(side: u32, src_proc: u32, dst_proc: u32) void {
            const proc_base = types.addr.proc_table;
            const anim_base = types.addr.anim_pool;
            const proc_stride: u32 = types.proc_slot_stride;
            const anim_stride: u32 = types.anim_slot_stride;
            const side_tbl = rt.bus_read32(0x08052FE4);
            const out_ptr = rt.bus_read32(0x08052FF0);
            const flag_ptr = rt.bus_read32(0x08052FF4);
            const dst_proc_ptr = rt.bus_read32(0x08052FFC);

            rt.bus_write16(proc_base +% src_proc *% proc_stride +% 0x26, 2);
            rt.bus_write16(proc_base +% dst_proc *% proc_stride +% 0x26, 3);
            rt.bus_write32(anim_base +% 2 *% anim_stride +% 0x30, 0x1234_5678);
            rt.bus_write32(anim_base +% 2 *% anim_stride +% 0x34, 0xABCD_0000);
            rt.bus_write32(anim_base +% 3 *% anim_stride +% 0x30, 0);
            rt.bus_write32(anim_base +% 3 *% anim_stride +% 0x34, 0);

            rt.bus_write16(side_tbl +% (side << 4) +% 2, 1); // Recon/Tank entry with +0x12 stride
            rt.bus_write16(flag_ptr, 1);
            rt.bus_write16(dst_proc_ptr, @truncate(dst_proc));
            rt.bus_write16(out_ptr +% 2, 0xFFFF);
            rt.bus_write16(out_ptr +% 4, 0xFFFF);
        }
    }.run;

    const cases = [_][4]u32{
        .{ 0, 1, 5, 8 },
        .{ 1, 2, 7, 9 },
    };

    const anim_stride: u32 = types.anim_slot_stride;
    for (cases) |tc| {
        seed(tc[0], tc[2], tc[3]);
        _ = oracle.runAbi(battle.scene_ui.battleScenePortraitOamUpdateAbi, .{ tc[0], tc[1], tc[2], 0 });
        const nat_w0 = rt.bus_read32(types.addr.anim_pool +% 3 *% anim_stride +% 0x30);
        const nat_w1 = rt.bus_read32(types.addr.anim_pool +% 3 *% anim_stride +% 0x34);
        const nat_out = rt.bus_read32(rt.bus_read32(0x08052FF0));

        seed(tc[0], tc[2], tc[3]);
        _ = oracle.runInterp(0x08052F10, .{ tc[0], tc[1], tc[2], 0 });
        const int_w0 = rt.bus_read32(types.addr.anim_pool +% 3 *% anim_stride +% 0x30);
        const int_w1 = rt.bus_read32(types.addr.anim_pool +% 3 *% anim_stride +% 0x34);
        const int_out = rt.bus_read32(rt.bus_read32(0x08052FF0));

        try std.testing.expectEqual(int_w0, nat_w0);
        try std.testing.expectEqual(int_w1, nat_w1);
        try std.testing.expectEqual(int_out, nat_out);
    }
}


