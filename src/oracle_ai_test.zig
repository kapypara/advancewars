//! Differential oracle tests for lifted AI action planners (Phases 9H.15+).

const std = @import("std");
const rt = @import("runtime");
const game = @import("game");
const oracle = @import("oracle_test.zig");

const types = game.types;
const ai = game.ai;
const ai_actions = game.ai.actions;
const ai_turn = game.ai.turn;
const map = game.map;
const pathfinding = game.pathfinding;

fn seedAiJmpBuf() void {
    rt.bus_write32(types.addr.ai_jmp_buf +% 9 * 4, 0x0300_7F00);
    rt.bus_write32(types.addr.ai_jmp_buf +% 10 * 4, 0xDEAD_0001);
}

fn setTile(ws: u32, x: u16, y: u16, ov: u8, owner_mask: u8, uid: u8, threat: u8, dropoff: u8) void {
    const row = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, y));
    const cell = @as(u32, row) +% x;
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell), ov | owner_mask);
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_visibility_layer_off, cell), 1);
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell), uid);
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell), uid);
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_threat_layer_off, cell), threat);
    rt.bus_write8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_dropoff_layer_off, cell), dropoff);
}

fn fillMap(ws: u32, ov: u8) void {
    for (0..10) |yi| {
        for (0..10) |xi| {
            setTile(ws, @intCast(xi), @intCast(yi), ov, 0, 0, 0, 0x7F);
        }
    }
}

fn writeUnitFull(base: u32, idx: u32, utype: u8, status: u8, x: u8, y: u8, hp: u8, fuel: u8, ammo: u16, cargo_a: u8, cargo_b: u8, role_flags: u8) u32 {
    const p = base +% idx *% @as(u32, types.unit_record_stride);
    rt.bus_write8(p +% 0, utype);
    rt.bus_write8(p +% 1, status);
    rt.bus_write8(p +% 2, x);
    rt.bus_write8(p +% 3, y);
    const hp_word: u16 = (@as(u16, hp) & 0x7F) | ((ammo & 0x0F) << 7);
    rt.bus_write16(p +% 4, hp_word);
    rt.bus_write8(p +% 6, fuel);
    rt.bus_write8(p +% 7, cargo_a);
    rt.bus_write8(p +% 8, cargo_b);
    rt.bus_write8(p +% 9, role_flags);
    rt.bus_write8(p +% 10, hp *% 10);
    return p;
}

test "oracle 9H.15: 15 AI core helpers, transport planners & phase dispatcher match interpreter" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(10, 10);
    rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, 0);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, 0);

    const node_list = ws +% 0x5200;
    const cand_buf = ws +% 0x5600;
    const max_loss_slot = ws +% 0x5700;
    const tmp_pos = ws +% 0x5720;
    rt.bus_write32(types.addr.ai_node_list_ptr, node_list);
    rt.bus_write32(types.addr.ai_attack_candidates_ptr, cand_buf);
    rt.bus_write32(types.addr.ai_max_counter_loss_ptr, max_loss_slot);
    rt.bus_write8(max_loss_slot +% 0, 100);
    rt.bus_write16(types.addr.active_army_owner_mask, 0x20);
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    rt.bus_write8(types.addr.menu_guard, 1);
    rt.bus_write8(types.addr.menu_guard +% 1, 0x13);
    rt.bus_write8(types.addr.menu_guard +% 8, 0xFF);

    const e1 = oracle.seedEntity(1, 0, 0, 0); // Orange Star (Army 1)
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_id"), 1);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0001);
    const e2 = oracle.seedEntity(2, 1, 0, 0); // Blue Moon (Army 2)
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "team_id"), 2);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0010);

    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const scratch_sentinel: [20]u8 = @splat(0xCC);

    // 1. clearAiMapOverlayBuffer (0x08068164)
    {
        var i: u32 = 0;
        while (i <= 0x3FF) : (i += 1) {
            rt.bus_write16(types.addr.ai_map_overlay_buf +% (i << 1), @truncate(0xA000 +% i));
        }
        ai_actions.clearAiMapOverlayBufferNative();
        var nat_buf: [2048]u8 = undefined;
        oracle.readBytes(types.addr.ai_map_overlay_buf, &nat_buf);

        i = 0;
        while (i <= 0x3FF) : (i += 1) {
            rt.bus_write16(types.addr.ai_map_overlay_buf +% (i << 1), @truncate(0x5000 +% i));
        }
        _ = oracle.runInterp(0x08068164, .{ 0, 0, 0, 0 });
        var int_buf: [2048]u8 = undefined;
        oracle.readBytes(types.addr.ai_map_overlay_buf, &int_buf);
        try std.testing.expectEqualSlices(u8, &int_buf, &nat_buf);
        try std.testing.expectEqual(@as(u16, 0), rt.bus_read16(types.addr.ai_map_overlay_buf));
    }

    // 2. moveToLowestThreatReachableTile (0x08060078)
    fillMap(ws, 0x01);
    {
        const u_tank = writeUnitFull(unit_list, 1, 6, 0, 2, 2, 100, 70, 9, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, u_tank);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);

        for ([_]u8{ 0x64, 15, 0 }) |loss_cap| {
            rt.bus_write8(max_loss_slot +% 1, loss_cap);
            rt.bus_write8(types.addr.ai_flags_5008, 3);
            rt.bus_write16(tmp_pos, 7);
            rt.bus_write16(tmp_pos +% 2, 2);
            setTile(ws, 6, 2, 0x01, 0, 0, 0xFF, 0x7F);

            oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
            rt.bus_write32(types.addr.rng_seed, 0x1020_3040);
            try std.testing.expect(ai_actions.moveToLowestThreatReachableTileNative(7, 2));
            var nat_scr: [20]u8 = undefined;
            oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

            seedAiJmpBuf();
            oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
            rt.bus_write32(types.addr.rng_seed, 0x1020_3040);
            const jr = oracle.runInterp(0x08060078, .{ tmp_pos, 0, 0, 0 });
            try std.testing.expectEqual(@as(u32, 1), jr);
            var int_scr: [20]u8 = undefined;
            oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
            try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
        }

        // Cover fallback case: target at same pos (already optimal, max_loss=0 -> cover wait)
        rt.bus_write8(max_loss_slot +% 1, 0);
        rt.bus_write8(types.addr.ai_flags_5008, 1);
        rt.bus_write16(tmp_pos, 2);
        rt.bus_write16(tmp_pos +% 2, 2);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.moveToLowestThreatReachableTileNative(2, 2));
        var nat_fb: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_fb);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08060078, .{ tmp_pos, 0, 0, 0 }));
        var int_fb: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_fb);
        try std.testing.expectEqualSlices(u8, &int_fb, &nat_fb);
    }

    // 3. selectAndCommitBestAiAttack (0x08065300)
    fillMap(ws, 0x01);
    {
        const u_tank = writeUnitFull(unit_list, 1, 6, 0, 2, 2, 100, 70, 9, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, u_tank);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        rt.bus_write8(types.addr.ai_flags_5008, 0);
        rt.bus_write8(max_loss_slot +% 1, 0x64);

        // No enemy -> returns false, untouched scratch
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(!ai_actions.selectAndCommitBestAiAttackNative());
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        _ = oracle.runInterp(0x08065300, .{ 0, 0, 0, 0 });
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &scratch_sentinel, &int_scr);

        // Enemy Infantry in range at (4, 2)
        _ = writeUnitFull(unit_list, 65, 1, 0, 4, 2, 100, 99, 0, 0, 0, 0);
        setTile(ws, 4, 2, 0x01, 0, 65, 0, 0x7F);
        rt.bus_write32(types.addr.ai_attack_candidates_ptr, cand_buf);
        const ai_prof = rt.bus_read32(types.addr.ai_profile_ptr);
        rt.bus_write8(ai_prof +% 0x04 +% 6 * 12, 100);
        rt.bus_write32(types.addr.rng_seed, 0x2233_4455);
        try std.testing.expect(ai_actions.selectAndCommitBestAiAttackNative());
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2233_4455);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08065300, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 4. mergeActiveUnitWithAlliedUnit (0x08065608)
    fillMap(ws, 0x01);
    {
        _ = writeUnitFull(unit_list, 65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
        // Active HP > 50 -> false
        const unit1 = writeUnitFull(unit_list, 1, 1, 0, 2, 2, 60, 99, 0, 0, 0, 1);
        const unit2 = writeUnitFull(unit_list, 2, 1, 0, 3, 2, 30, 99, 0, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, unit1);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        setTile(ws, 3, 2, 0x01, 0, 2, 0, 0x7F);
        try std.testing.expect(!ai_actions.mergeActiveUnitWithAlliedUnitNative());
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        _ = oracle.runInterp(0x08065608, .{ 0, 0, 0, 0 });
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &scratch_sentinel, &int_scr);

        // Active HP = 30, allied unit2 HP = 60 -> merges!
        _ = writeUnitFull(unit_list, 1, 1, 0, 2, 2, 30, 99, 0, 0, 0, 1);
        _ = writeUnitFull(unit_list, 2, 1, 0, 3, 2, 60, 99, 0, 0, 0, 0);
        _ = unit2;
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0xABCDEF01);
        try std.testing.expect(ai_actions.mergeActiveUnitWithAlliedUnitNative());
        const nat_role = rt.bus_read8(unit1 +% 9);
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        rt.bus_write8(unit1 +% 9, 1);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0xABCDEF01);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08065608, .{ 0, 0, 0, 0 }));
        try std.testing.expectEqual(rt.bus_read8(unit1 +% 9), nat_role);
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 5. moveActiveUnitToFriendlyRepair (0x08065338)
    fillMap(ws, 0x01);
    {
        const unit1 = writeUnitFull(unit_list, 1, 6, 0, 2, 2, 40, 70, 9, 0, 0, 2);
        rt.bus_write32(types.addr.active_unit_ptr, unit1);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        rt.bus_write8(max_loss_slot +% 1, 33);

        // No friendly property -> returns false and preserves max_loss_slot[1]
        try std.testing.expect(!ai_actions.moveActiveUnitToFriendlyRepairNative());
        try std.testing.expectEqual(@as(u8, 33), rt.bus_read8(max_loss_slot +% 1));
        _ = oracle.runInterp(0x08065338, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(@as(u8, 33), rt.bus_read8(max_loss_slot +% 1));

        // Friendly City (0x06 | owner 0x20) at (4, 2) -> moves directly
        setTile(ws, 4, 2, 0x06, 0x20, 0, 0, 0x7F);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.moveActiveUnitToFriendlyRepairNative());
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08065338, .{ 0, 0, 0, 0 }));
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 6. loadOrApproachSupplyOrRepair (0x08065438)
    fillMap(ws, 0x07); // Sea map for Copter -> Cruiser
    {
        const u_bcp = writeUnitFull(unit_list, 1, 0x13, 0, 2, 2, 100, 70, 6, 0, 0, 0x19);
        const u_cru = writeUnitFull(unit_list, 2, 0x16, 0, 4, 2, 100, 99, 9, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, u_bcp);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        setTile(ws, 2, 2, 0x07, 0, 1, 0, 0x7F);
        setTile(ws, 4, 2, 0x07, 0, 2, 0, 0x7F);

        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.loadOrApproachSupplyOrRepairNative());
        const nat_aflags = rt.bus_read8(u_bcp +% 9);
        const nat_tflags = rt.bus_read8(u_cru +% 9);
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        rt.bus_write8(u_bcp +% 9, 0x19);
        rt.bus_write8(u_cru +% 9, 0);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08065438, .{ 0, 0, 0, 0 }));
        try std.testing.expectEqual(rt.bus_read8(u_bcp +% 9), nat_aflags);
        try std.testing.expectEqual(rt.bus_read8(u_cru +% 9), nat_tflags);
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 7. dispatchAiUnitByRole (0x08065590)
    fillMap(ws, 0x01);
    {
        const unit1 = writeUnitFull(unit_list, 1, 6, 0, 2, 2, 40, 70, 9, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, unit1);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        // Role 0 -> false
        try std.testing.expect(!ai_actions.dispatchAiUnitByRoleNative());
        _ = oracle.runInterp(0x08065590, .{ 0, 0, 0, 0 });

        // Role 2 + friendly City at (4, 2) -> repairs
        rt.bus_write8(unit1 +% 9, 2);
        setTile(ws, 4, 2, 0x06, 0x20, 0, 0, 0x7F);
        rt.bus_write8(types.addr.ai_flags_5008, 0);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.dispatchAiUnitByRoleNative());
        const nat_flags = rt.bus_read8(types.addr.ai_flags_5008);
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        rt.bus_write8(types.addr.ai_flags_5008, 0);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08065590, .{ 0, 0, 0, 0 }));
        try std.testing.expectEqual(rt.bus_read8(types.addr.ai_flags_5008), nat_flags);
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 8 & 9. findAndCommitTransportLoad (0x080665B8) + tryBoardTransportOrApproach (0x080630B8)
    fillMap(ws, 0x01);
    {
        const u_inf = writeUnitFull(unit_list, 1, 1, 0, 1, 2, 100, 99, 0, 0, 0, 0x08);
        const u_apc = writeUnitFull(unit_list, 2, 0x07, 0, 3, 2, 100, 70, 0, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, u_inf);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        setTile(ws, 1, 2, 0x01, 0, 1, 0, 0x7F);
        setTile(ws, 3, 2, 0x01, 0, 2, 0, 0x7F);

        // findAndCommitTransportLoad directly
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.findAndCommitTransportLoadNative());
        const nat_inf_r = rt.bus_read8(u_inf +% 9);
        const nat_apc_r = rt.bus_read8(u_apc +% 9);
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        rt.bus_write8(u_inf +% 9, 0x08);
        rt.bus_write8(u_apc +% 9, 0);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080665B8, .{ 0, 0, 0, 0 }));
        try std.testing.expectEqual(rt.bus_read8(u_inf +% 9), nat_inf_r);
        try std.testing.expectEqual(rt.bus_read8(u_apc +% 9), nat_apc_r);
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // tryBoardTransportOrApproach: compute foot distance from (1,2) with unlimited cap
        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        pathfinding.computeReachableTilesNative(1, 2, 1, 0x78, 0);
        // Close tile (2,2) -> foot_cost <= 2*3 -> false
        try std.testing.expect(!ai_actions.tryBoardTransportOrApproachNative(2, 2, 0x14, 1));
        _ = oracle.runInterp(0x080630B8, .{ 2, 2, 0x14, 1 });

        // Far tile (9,2) -> T-Copter faster -> boards APC!
        rt.bus_write8(u_inf +% 9, 0);
        rt.bus_write8(u_apc +% 9, 0);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.tryBoardTransportOrApproachNative(9, 2, 0x14, 1));
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        pathfinding.computeReachableTilesNative(1, 2, 1, 0x78, 0);
        rt.bus_write8(u_inf +% 9, 0);
        rt.bus_write8(u_apc +% 9, 0);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080630B8, .{ 9, 2, 0x14, 1 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 10. moveInfantryTowardAvailableLander (0x0806606C)
    fillMap(ws, 0x01);
    {
        const u_inf = writeUnitFull(unit_list, 1, 1, 0, 2, 2, 100, 99, 0, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, u_inf);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        // Case A: ai_flags_50e4 & 2 == 0 -> pickBestCover fallback
        rt.bus_write8(types.addr.ai_flags_50e4, 0);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.moveInfantryTowardAvailableLanderNative());
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x0806606C, .{ 0, 0, 0, 0 }));
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // Case B: available empty Lander + Shoal tiles + enemy Port at (8,2)
        _ = writeUnitFull(unit_list, 2, 0x17, 0, 6, 2, 100, 99, 0, 0, 0, 0);
        setTile(ws, 3, 2, 0x0D, 0, 0, 0, 0x7F); // Shoal
        setTile(ws, 4, 2, 0x0D, 0, 0, 0, 0x7F);
        setTile(ws, 5, 2, 0x07, 0, 0, 0, 0x7F); // Sea
        setTile(ws, 6, 2, 0x07, 0, 2, 0, 0x7F);
        setTile(ws, 7, 2, 0x07, 0, 0, 0, 0x7F);
        setTile(ws, 8, 2, 0x0B, 0x40, 0, 0, 0x7F); // Unallied Port
        rt.bus_write8(types.addr.ai_flags_50e4, 2);
        rt.bus_write32(types.addr.rng_seed, 0x55AA_1122);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.moveInfantryTowardAvailableLanderNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        seedAiJmpBuf();
        rt.bus_write8(types.addr.ai_flags_50e4, 2);
        rt.bus_write32(types.addr.rng_seed, 0x55AA_1122);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x0806606C, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 11, 12, 13, 14: Lander dropoff & cargo unload planner chain
    fillMap(ws, 0x07); // Sea
    {
        setTile(ws, 1, 2, 0x0D, 0, 0, 0, 0); // Shoal dropoff score 0 (cost=1 for Lander)
        setTile(ws, 2, 2, 0x0D, 0, 0, 0, 2); // Shoal dropoff
        setTile(ws, 1, 1, 0x01, 0, 0, 0, 0x7F); // Plains above (1,2)
        setTile(ws, 1, 3, 0x01, 0, 0, 0, 0x7F); // Plains below (1,2)
        const u_ldr = writeUnitFull(unit_list, 2, 0x17, 0, 4, 2, 100, 99, 0, 3, 4, 0x80); // 2 cargo units
        _ = writeUnitFull(unit_list, 3, 1, 0x08, 4, 2, 100, 99, 0, 0, 0, 0); // Carried Infantry 1
        _ = writeUnitFull(unit_list, 4, 2, 0x08, 4, 2, 100, 70, 9, 0, 0, 0); // Carried Mech 2
        rt.bus_write32(types.addr.active_unit_ptr, u_ldr);
        rt.bus_write8(types.addr.selected_unit_idx, 2);
        setTile(ws, 4, 2, 0x07, 0, 2, 0, 0x7F);
        rt.bus_write8(max_loss_slot +% 1, 0x64);

        // 12. commitCargoUnloadAtTile (0x0806292C) at (1, 2)
        rt.bus_write16(tmp_pos, 1);
        rt.bus_write16(tmp_pos +% 2, 2);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.commitCargoUnloadAtTileNative(tmp_pos));
        const nat_ldr_r = rt.bus_read8(u_ldr +% 9);
        const nat_cur = rt.bus_read32(types.addr.ai_build_cursor_5004);
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        rt.bus_write8(u_ldr +% 9, 0x80);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x0806292C, .{ tmp_pos, 0, 0, 0 }));
        try std.testing.expectEqual(rt.bus_read8(u_ldr +% 9), nat_ldr_r);
        try std.testing.expectEqual(rt.bus_read32(types.addr.ai_build_cursor_5004), nat_cur);
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // 11. executeAiDropoffSelection (0x080628A0)
        setTile(ws, 9, 8, 0x0D, 0, 0, 0, 1); // distant dropoff tile beyond move range
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.executeAiDropoffSelectionNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080628A0, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // 13. planCargoUnloadAction (0x0806286C)
        rt.bus_write8(u_ldr +% 9, 0x40);
        rt.bus_write8(u_ldr +% 8, 0); // 1 cargo unit
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.planCargoUnloadActionNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);
        rt.bus_write8(u_ldr +% 9, 0x40);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x0806286C, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // 14. planTransportPickupOrApproach (0x080620B0)
        // Seed strategic route table group 2 (Lander sea) slot 0 -> entry 0 -> (1, 2) for Army 1
        const route_base = types.addr.ai_strategic_route_table +% 1 *% 0xC00;
        for (0..0xC00) |off| rt.bus_write8(route_base +% @as(u32, @intCast(off)), 0xFF);
        rt.bus_write8(route_base +% (2 << 5) +% 0, 0);
        rt.bus_write8(route_base +% 2 *% 0x3E0 +% 0x60 +% 0, 1);
        rt.bus_write8(route_base +% 2 *% 0x3E0 +% 0x60 +% 1, 2);
        rt.bus_write32(types.addr.ai_prod_denom_5104, 0x17); // Lander (move_domain=4 -> group 2)
        rt.bus_write8(rt.bus_read32(types.addr.ai_profile_ptr) +% 0x0F, 6);
        setTile(ws, 1, 2, 0x06, 0x40, 0, 0, 0); // Unallied City at (1, 2) for strategic route
        setTile(ws, 2, 2, 0x0D, 0, 0, 0, 0x7F);
        setTile(ws, 2, 1, 0x01, 0, 0, 0, 0x7F);

        rt.bus_write8(u_ldr +% 9, 0x40);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        const nat_p = ai_actions.planTransportPickupOrApproachNative();
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);
        const nat_drop = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_dropoff_layer_off, @as(u32, rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 2))) +% 2));

        // Reset dropoff layer + route state for interp
        setTile(ws, 2, 2, 0x0D, 0, 0, 0, 0x7F);
        rt.bus_write8(u_ldr +% 9, 0x40);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        const jr_p = oracle.runInterp(0x080620B0, .{ 0, 0, 0, 0 });
        if (nat_p) try std.testing.expectEqual(@as(u32, 1), jr_p);
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
        const int_drop = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_dropoff_layer_off, @as(u32, rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 2))) +% 2));
        try std.testing.expectEqual(int_drop, nat_drop);
    }

    // 15. dispatchAiPhaseQueueBuilder (0x08068584)
    {
        for ([_]u8{ 0, 1 }) |fog| {
            for ([_]u32{ 0, 1, 7, 18 }) |cnt| {
                rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, fog);
                rt.bus_write32(types.addr.ai_co_power_counter, cnt);
                rt.bus_write16(types.addr.ai_state_51b0, 99);
                rt.bus_write32(types.addr.ai_phase_handler_ptr, 0);
                ai_actions.dispatchAiPhaseQueueBuilderNative();
                const nat_cnt = rt.bus_read32(types.addr.ai_co_power_counter);
                const nat_st = rt.bus_read16(types.addr.ai_state_51b0);
                const nat_hp = rt.bus_read32(types.addr.ai_phase_handler_ptr);
                const nat_q0 = rt.bus_read16(types.addr.ai_unit_queue_buf);

                rt.bus_write32(types.addr.ai_co_power_counter, cnt);
                rt.bus_write16(types.addr.ai_state_51b0, 99);
                rt.bus_write32(types.addr.ai_phase_handler_ptr, 0);
                _ = oracle.runInterp(0x08068584, .{ 0, 0, 0, 0 });
                try std.testing.expectEqual(rt.bus_read32(types.addr.ai_co_power_counter), nat_cnt);
                try std.testing.expectEqual(rt.bus_read16(types.addr.ai_state_51b0), nat_st);
                try std.testing.expectEqual(rt.bus_read32(types.addr.ai_phase_handler_ptr), nat_hp);
                try std.testing.expectEqual(rt.bus_read16(types.addr.ai_unit_queue_buf), nat_q0);
            }
        }
    }
}

test "oracle 9H.16: 18 AI unit action planners & role dispatcher match interpreter" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(10, 10);
    rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, 0);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, 0);

    const node_list = ws +% 0x5200;
    const cand_buf = ws +% 0x5600;
    const max_loss_slot = ws +% 0x5700;
    rt.bus_write32(types.addr.ai_node_list_ptr, node_list);
    rt.bus_write32(types.addr.ai_attack_candidates_ptr, cand_buf);
    rt.bus_write32(types.addr.ai_max_counter_loss_ptr, max_loss_slot);
    rt.bus_write8(max_loss_slot +% 0, 100);
    rt.bus_write8(max_loss_slot +% 1, 100);
    rt.bus_write16(types.addr.active_army_owner_mask, 0x20);
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    rt.bus_write8(types.addr.menu_guard, 1);
    rt.bus_write8(types.addr.menu_guard +% 1, 0x13);
    rt.bus_write8(types.addr.menu_guard +% 8, 0xFF);

    const e1 = oracle.seedEntity(1, 0, 0, 0);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_id"), 1);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0001);
    rt.bus_write8(e1 +% 0x29, 8);
    rt.bus_write8(e1 +% 0x2A, 8);
    const e2 = oracle.seedEntity(2, 1, 0, 0);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "team_id"), 2);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0010);

    // Seed an HQ tile owned by Army 1 at (8,8) for armyHasHqNative
    const r8 = rt.bus_read16(ws +% types.MapWorkspace.row_table_off +% (8 * 2));
    rt.bus_write8(ws +% types.MapWorkspace.fog_overlay_layer_off +% r8 +% 8, 0x20 | 0x08);

    const ai_profile_slot = ws +% 0x5800;
    rt.bus_write32(types.addr.ai_profile_ptr, ai_profile_slot);
    rt.bus_write8(ai_profile_slot +% 0xC, 2);

    const zone_table = rt.bus_read32(types.addr.ai_zone_table_ptr);
    for (0..8) |zi| {
        rt.bus_write8(zone_table +% (@as(u32, @intCast(zi)) * 8) +% 3, 0);
        rt.bus_write8(zone_table +% (@as(u32, @intCast(zi)) * 8) +% 4, 0);
        rt.bus_write8(zone_table +% (@as(u32, @intCast(zi)) * 8) +% 5, 0);
    }

    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const scratch_sentinel: [20]u8 = @splat(0xCC);

    // 1. resupplyAdjacentUnit (0x08064820) & 2. resupplyOrApproachUnit (0x08065034)
    {
        fillMap(ws, 0x01);
        const u_apc = writeUnitFull(unit_list, 1, 7, 0, 2, 2, 100, 70, 0, 0, 0, 0);
        const u_tank = writeUnitFull(unit_list, 2, 6, 0, 5, 2, 100, 10, 0, 0, 0, 0x01);
        rt.bus_write32(types.addr.active_unit_ptr, u_apc);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        setTile(ws, 5, 2, 0x01, 0, 2, 0, 0x7F);

        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_2222);
        try std.testing.expect(ai_actions.resupplyAdjacentUnitNative());
        const nat_flags = rt.bus_read8(u_tank +% 0x9);
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        rt.bus_write8(u_tank +% 0x9, 0x01);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_2222);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08064820, .{ 0, 0, 0, 0 }));
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
        try std.testing.expectEqual(rt.bus_read8(u_tank +% 0x9), nat_flags);

        // No reachable resupply -> resupplyAdjacentUnit returns false, resupplyOrApproachUnit approaches/covers
        rt.bus_write8(u_tank +% 0x2, 8);
        setTile(ws, 5, 2, 0x01, 0, 0, 0, 0x7F);
        setTile(ws, 8, 2, 0x01, 0, 2, 0, 0x7F);
        try std.testing.expect(!ai_actions.resupplyAdjacentUnitNative());
        seedAiJmpBuf();
        _ = oracle.runInterp(0x08064820, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(@as(u32, 0), rt.bus_read32(types.addr.ai_jmp_buf));

        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.resupplyOrApproachUnitNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08065034, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 3. unloadCargoUnit (0x080649B0)
    {
        fillMap(ws, 0x01);
        const u_apc = writeUnitFull(unit_list, 1, 7, 0, 2, 2, 100, 70, 0, 2, 0, 0x40);
        _ = writeUnitFull(unit_list, 2, 1, 0x01, 2, 2, 100, 99, 0, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, u_apc);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        // Enemy city at (3,2) capturable by infantry cargo + supply fallback score
        setTile(ws, 3, 2, 0x06, 0x40, 0, 0, 0x7F);
        const r2 = rt.bus_read16(ws +% types.MapWorkspace.row_table_off +% (2 * 2));
        rt.bus_write8(ws +% types.MapWorkspace.ai_zone_layer_off +% r2 +% 3, 1);
        rt.bus_write8(ws +% types.MapWorkspace.ai_supply_layer_off +% r2 +% 3, 5);

        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.unloadCargoUnitNative());
        const nat_z3 = rt.bus_read8(zone_table +% 8 +% 3);
        const nat_flags = rt.bus_read8(u_apc +% 0x9);
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        rt.bus_write8(zone_table +% 8 +% 3, 0);
        rt.bus_write8(u_apc +% 0x9, 0x40);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080649B0, .{ 0, 0, 0, 0 }));
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
        try std.testing.expectEqual(rt.bus_read8(zone_table +% 8 +% 3), nat_z3);
        try std.testing.expectEqual(rt.bus_read8(u_apc +% 0x9), nat_flags);
    }

    // 4. mergeDamagedUnit (0x080650B8)
    {
        fillMap(ws, 0x01);
        const u_inf1 = writeUnitFull(unit_list, 1, 1, 0, 2, 2, 50, 99, 0, 0, 0, 0);
        _ = writeUnitFull(unit_list, 2, 1, 0, 3, 2, 60, 99, 0, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, u_inf1);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        setTile(ws, 3, 2, 0x06, 0x40, 2, 0, 0x7F);

        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.mergeDamagedUnitNative());
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080650B8, .{ 0, 0, 0, 0 }));
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 5. guardEmptyFriendlyProperty (0x080651AC) & 6. captureBestPropertyOrWait (0x080646B0)
    {
        fillMap(ws, 0x01);
        const u_inf = writeUnitFull(unit_list, 1, 1, 0, 2, 2, 100, 99, 0, 0, 0, 0);
        _ = writeUnitFull(unit_list, 65, 1, 0, 4, 2, 100, 99, 0, 0, 0, 0); // enemy infantry within 3
        rt.bus_write32(types.addr.active_unit_ptr, u_inf);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        setTile(ws, 2, 2, 0x06, 0x20, 1, 0, 0x7F); // owned city (non-production)
        setTile(ws, 4, 2, 0x01, 0, 65, 0, 0x7F);

        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.guardEmptyFriendlyPropertyNative());
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080651AC, .{ 0, 0, 0, 0 }));
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // Remove enemy infantry -> captureBestPropertyOrWait finds neutral city at (3,2)
        setTile(ws, 4, 2, 0x01, 0, 0, 0, 0x7F);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        setTile(ws, 3, 2, 0x06, 0, 0, 0, 0x7F);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.captureBestPropertyOrWaitNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080646B0, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 7. approachNearestEnemyTransportOrProperty (0x080656FC)
    {
        fillMap(ws, 0x01);
        const u_inf = writeUnitFull(unit_list, 1, 1, 0, 2, 2, 100, 99, 0, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, u_inf);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        setTile(ws, 2, 2, 0x01, 0x20, 1, 0, 0x7F);
        setTile(ws, 3, 2, 0x06, 0x40, 0, 0, 0x7F);

        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.approachNearestEnemyTransportOrPropertyNative());
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080656FC, .{ 0, 0, 0, 0 }));
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 8..13 Role planners: 0x08065900, 0x080659D0, 0x08065A90, 0x08065BFC, 0x08065C74, 0x08065E38
    {
        const role_specs = [_]struct {
            addr: u32,
            fn_ptr: *const fn () bool,
        }{
            .{ .addr = 0x08065900, .fn_ptr = ai_actions.advanceUnitRole2TransportNative },
            .{ .addr = 0x080659D0, .fn_ptr = ai_actions.advanceUnitRole3CaptureNative },
            .{ .addr = 0x08065A90, .fn_ptr = ai_actions.assignZoneTargetAndApproachNative },
            .{ .addr = 0x08065BFC, .fn_ptr = ai_actions.advanceUnitRole5SupplyNative },
            .{ .addr = 0x08065C74, .fn_ptr = ai_actions.advanceUnitRole6SectorNative },
            .{ .addr = 0x08065E38, .fn_ptr = ai_actions.advanceUnitRole7HqNative },
        };

        rt.bus_write32(types.addr.ai_zone_quota_cap, 4);
        for (role_specs) |spec| {
            fillMap(ws, 0x01);
            const u_tank = writeUnitFull(unit_list, 1, 6, 0, 2, 2, 100, 70, 9, 0, 0, 0);
            _ = writeUnitFull(unit_list, 2, 1, 0, 4, 2, 50, 99, 0, 0, 0, 0);
            rt.bus_write32(types.addr.active_unit_ptr, u_tank);
            rt.bus_write8(types.addr.selected_unit_idx, 1);
            rt.bus_write16(types.addr.unit_move_origin, 2);
            rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
            setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
            setTile(ws, 4, 2, 0x06, 0x40, 2, 0, 0x7F);
            setTile(ws, 8, 8, 0x08, 0x20, 0, 0, 0x7F);
            rt.bus_write32(types.addr.ai_battle_sector_grid +% 0x14, 10);
            rt.bus_write8(types.addr.ai_unit_assigned_flags +% 2, 0);
            for (0..8) |zi| {
                rt.bus_write8(zone_table +% (@as(u32, @intCast(zi)) * 8) +% 3, 0);
                rt.bus_write8(zone_table +% (@as(u32, @intCast(zi)) * 8) +% 4, 0);
                rt.bus_write8(zone_table +% (@as(u32, @intCast(zi)) * 8) +% 5, 0);
            }

            oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
            rt.bus_write32(types.addr.rng_seed, 0x4242_1337);
            try std.testing.expect(spec.fn_ptr());
            const nat_assigned = rt.bus_read8(types.addr.ai_unit_assigned_flags +% 2);
            var nat_scr: [20]u8 = undefined;
            oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

            rt.bus_write8(types.addr.ai_unit_assigned_flags +% 2, 0);
            for (0..8) |zi| {
                rt.bus_write8(zone_table +% (@as(u32, @intCast(zi)) * 8) +% 3, 0);
                rt.bus_write8(zone_table +% (@as(u32, @intCast(zi)) * 8) +% 4, 0);
                rt.bus_write8(zone_table +% (@as(u32, @intCast(zi)) * 8) +% 5, 0);
            }
            seedAiJmpBuf();
            oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
            rt.bus_write32(types.addr.rng_seed, 0x4242_1337);
            try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(spec.addr, .{ 0, 0, 0, 0 }));
            var int_scr: [20]u8 = undefined;
            oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
            try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
            try std.testing.expectEqual(rt.bus_read8(types.addr.ai_unit_assigned_flags +% 2), nat_assigned);
        }
    }

    // 14..18 0x08066040 chain: 0x0805FF6C, 0x080602D8, 0x08065870, 0x08065B30, 0x08066040
    {
        // 14. moveToNearestCoastalPortOrShoal (0x0805FF6C)
        fillMap(ws, 0x01);
        const u_cruiser = writeUnitFull(unit_list, 1, 0x16, 0, 2, 2, 100, 99, 9, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, u_cruiser);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        setTile(ws, 2, 2, 0x07, 0, 1, 0, 0x7F); // Sea
        setTile(ws, 3, 2, 0x07, 0, 0, 0, 0x7F);
        setTile(ws, 4, 2, 0x0B, 0x40, 0, 0, 0x7F); // Port
        const tmp_pos = ws +% 0x5720;
        rt.bus_write16(tmp_pos, 4);
        rt.bus_write16(tmp_pos +% 2, 2);

        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x5555_6666);
        try std.testing.expect(ai_actions.moveToNearestCoastalPortOrShoalNative(tmp_pos));
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x5555_6666);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x0805FF6C, .{ tmp_pos, 0, 0, 0 }));
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // 15. retreatOrMoveTowardTargetDist (0x080602D8)
        fillMap(ws, 0x01);
        const u_tank = writeUnitFull(unit_list, 1, 6, 0, 2, 2, 100, 70, 9, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, u_tank);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        const r2 = rt.bus_read16(ws +% types.MapWorkspace.row_table_off +% (2 * 2));
        rt.bus_write8(ws +% types.MapWorkspace.ai_target_dist_layer_off +% r2 +% 2, 5);
        rt.bus_write8(ws +% types.MapWorkspace.ai_target_dist_layer_off +% r2 +% 3, 2);

        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.retreatOrMoveTowardTargetDistNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080602D8, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // 16. advanceUnitRole1Hq (0x08065870) & 17. advanceUnitRole4Attack (0x08065B30)
        // 18. advanceAiUnitByState (0x08066040) across states 0, 1, 4, 9 (->1)
        const state_specs = [_]struct {
            addr: u32,
            state: u8,
            expect_lj: bool,
        }{
            .{ .addr = 0x08065870, .state = 1, .expect_lj = true },
            .{ .addr = 0x08065B30, .state = 4, .expect_lj = true },
            .{ .addr = 0x08066040, .state = 0, .expect_lj = false },
            .{ .addr = 0x08066040, .state = 1, .expect_lj = true },
            .{ .addr = 0x08066040, .state = 4, .expect_lj = true },
            .{ .addr = 0x08066040, .state = 9, .expect_lj = true },
        };
        for (state_specs) |ss| {
            fillMap(ws, 0x01);
            const u_t = writeUnitFull(unit_list, 1, 6, 0, 2, 2, 100, 70, 9, 0, 0, 0);
            _ = writeUnitFull(unit_list, 65, 1, 0, 4, 2, 50, 99, 0, 0, 0, 0);
            rt.bus_write8(u_t +% 0xB, ss.state);
            rt.bus_write32(types.addr.active_unit_ptr, u_t);
            rt.bus_write8(types.addr.selected_unit_idx, 1);
            rt.bus_write16(types.addr.unit_move_origin, 2);
            rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
            setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
            setTile(ws, 4, 2, 0x08, 0x40, 65, 0, 0x7F);

            oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
            rt.bus_write32(types.addr.rng_seed, 0x7777_8888);
            const nat_lj = switch (ss.addr) {
                0x08065870 => ai_actions.advanceUnitRole1HqNative(),
                0x08065B30 => ai_actions.advanceUnitRole4AttackNative(),
                else => ai_actions.advanceAiUnitByStateNative(),
            };
            try std.testing.expectEqual(ss.expect_lj, nat_lj);
            const nat_state = rt.bus_read8(u_t +% 0xB);
            oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

            rt.bus_write8(u_t +% 0xB, ss.state);
            seedAiJmpBuf();
            oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
            rt.bus_write32(types.addr.rng_seed, 0x7777_8888);
            const interp_ret = oracle.runInterp(ss.addr, .{ 0, 0, 0, 0 });
            if (ss.expect_lj) {
                try std.testing.expectEqual(@as(u32, 1), interp_ret);
            } else {
                try std.testing.expect(interp_ret != 1 or int_scr[0] == 0xCC);
            }
            oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
            try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
            try std.testing.expectEqual(rt.bus_read8(u_t +% 0xB), nat_state);
        }
    }
}

test "oracle 9H.16b: 9 external-callee dispatchers match interpreter" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(10, 10);
    rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, 0);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, 0);

    const cand_buf = ws +% 0x5600;
    const key_slot = ws +% 0x5740;
    const max_loss_slot = ws +% 0x5700;
    rt.bus_write32(types.addr.ai_attack_candidates_ptr, cand_buf);
    rt.bus_write32(types.addr.ai_max_counter_loss_ptr, max_loss_slot);
    rt.bus_write8(max_loss_slot +% 0, 100);
    rt.bus_write8(max_loss_slot +% 1, 100);
    rt.bus_write16(types.addr.active_army_owner_mask, 0x20);
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    rt.bus_write8(types.addr.menu_guard, 1);
    rt.bus_write8(types.addr.menu_guard +% 1, 0x13);
    rt.bus_write8(types.addr.menu_guard +% 8, 0xFF);
    rt.bus_write32(types.addr.ai_input_state_ptr_31b4, key_slot);
    rt.bus_write8(types.addr.menu_guard, 1);
    rt.bus_write8(types.addr.menu_guard +% 1, 0x13);
    rt.bus_write8(types.addr.menu_guard +% 8, 0xFF);

    const e1 = oracle.seedEntity(1, 0, 0, 0);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "army_id"), 1);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "controller_type"), 2);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_id"), 1);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0001);
    const e2 = oracle.seedEntity(2, 1, 0, 0);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "army_id"), 2);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "controller_type"), 2);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "team_id"), 2);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0010);

    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const turn_base = rt.bus_read32(types.addr.turn_mode_ptr);

    // 1. submitAiActionPacket (0x0806447C)
    for ([_]u8{ 3, 31 }) |ring_idx| {
        const scr_init = [20]u8{ 0x04, 0x01, 0x05, 0x06, 0x02, 0x03, 0x41, 0x00, 0x78, 0x56, 0x34, 0x12, 0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x3C, 0x99 };
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scr_init);
        rt.bus_write8(types.addr.action_cmd_packet_buf +% 0x13, 0xAA);
        rt.bus_write8(turn_base +% 6, 2);
        rt.bus_write16(turn_base +% 0x20, 0x0042);
        rt.bus_write8(turn_base +% 0x1AAD, ring_idx);
        const slot_addr = turn_base +% @as(u32, ring_idx) *% 136 +% 300;
        var zero_slot: [26]u8 = @splat(0);
        oracle.writeBytes(slot_addr, &zero_slot);

        ai_actions.submitAiActionPacketNative();
        var nat_pkt: [20]u8 = undefined;
        oracle.readBytes(types.addr.action_cmd_packet_buf, &nat_pkt);
        var nat_slot: [26]u8 = undefined;
        oracle.readBytes(slot_addr, &nat_slot);
        const nat_idx = rt.bus_read8(turn_base +% 0x1AAD);
        const nat_seq = rt.bus_read16(turn_base +% 0x20);

        rt.bus_write8(types.addr.action_cmd_packet_buf +% 0x13, 0xAA);
        rt.bus_write8(turn_base +% 6, 2);
        rt.bus_write16(turn_base +% 0x20, 0x0042);
        rt.bus_write8(turn_base +% 0x1AAD, ring_idx);
        oracle.writeBytes(slot_addr, &zero_slot);
        _ = oracle.runInterp(0x0806447C, .{ 0, 0, 0, 0 });
        var int_pkt: [20]u8 = undefined;
        oracle.readBytes(types.addr.action_cmd_packet_buf, &int_pkt);
        var int_slot: [26]u8 = undefined;
        oracle.readBytes(slot_addr, &int_slot);
        try std.testing.expectEqualSlices(u8, &int_pkt, &nat_pkt);
        try std.testing.expectEqualSlices(u8, &int_slot, &nat_slot);
        try std.testing.expectEqual(rt.bus_read8(turn_base +% 0x1AAD), nat_idx);
        try std.testing.expectEqual(rt.bus_read16(turn_base +% 0x20), nat_seq);
    }

    // 2. focusAiActionTargetOrAdvanceSubstate (0x08066BB4)
    fillMap(ws, 0x01);
    _ = writeUnitFull(unit_list, 2, 1, 0, 4, 4, 100, 99, 0, 0, 0, 0);
    rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 2);
    for ([_]u8{ 0, 1 }) |vis| {
        const r4 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 4));
        rt.bus_write8(types.MapWorkspace.fogLayerAddr(ws, 1) +% r4 +% 4, vis);
        rt.bus_write16(types.addr.ai_action_substate_5010, 9);
        rt.bus_write32(types.addr.ai_prod_denom_5104, 77);
        ai_actions.focusAiActionTargetOrAdvanceSubstateNative();
        const nat_sub = rt.bus_read16(types.addr.ai_action_substate_5010);
        const nat_den = rt.bus_read32(types.addr.ai_prod_denom_5104);

        rt.bus_write16(types.addr.ai_action_substate_5010, 9);
        rt.bus_write32(types.addr.ai_prod_denom_5104, 77);
        _ = oracle.runInterp(0x08066BB4, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read16(types.addr.ai_action_substate_5010), nat_sub);
        try std.testing.expectEqual(rt.bus_read32(types.addr.ai_prod_denom_5104), nat_den);
    }

    // 3. panCameraToAiTargetUnit (0x08066C28)
    for ([_]struct { denom: u32, keys: u16, expect_sub: u16 }{
        .{ .denom = 5, .keys = 0, .expect_sub = 4 },
        .{ .denom = 30, .keys = 0, .expect_sub = 3 },
        .{ .denom = 0, .keys = 1, .expect_sub = 3 },
    }) |tc| {
        rt.bus_write16(types.addr.cursor_x_px, 4 * 16);
        rt.bus_write16(types.addr.cursor_y_px, 4 * 16);
        rt.bus_write32(types.addr.ai_prod_denom_5104, tc.denom);
        rt.bus_write16(key_slot, tc.keys);
        rt.bus_write16(types.addr.ai_action_substate_5010, 4);
        ai_actions.panCameraToAiTargetUnitNative();
        const nat_sub = rt.bus_read16(types.addr.ai_action_substate_5010);
        const nat_den = rt.bus_read32(types.addr.ai_prod_denom_5104);
        const nat_cx = rt.bus_read16(types.addr.cursor_tile_x);
        const nat_cy = rt.bus_read16(types.addr.cursor_tile_y);
        try std.testing.expectEqual(tc.expect_sub, nat_sub);

        rt.bus_write16(types.addr.cursor_x_px, 4 * 16);
        rt.bus_write16(types.addr.cursor_y_px, 4 * 16);
        rt.bus_write32(types.addr.ai_prod_denom_5104, tc.denom);
        rt.bus_write16(key_slot, tc.keys);
        rt.bus_write16(types.addr.ai_action_substate_5010, 4);
        _ = oracle.runInterp(0x08066C28, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read16(types.addr.ai_action_substate_5010), nat_sub);
        try std.testing.expectEqual(rt.bus_read32(types.addr.ai_prod_denom_5104), nat_den);
        try std.testing.expectEqual(rt.bus_read16(types.addr.cursor_tile_x), nat_cx);
        try std.testing.expectEqual(rt.bus_read16(types.addr.cursor_tile_y), nat_cy);
    }

    // 4. spawnCargoSlotUnloadAnim (0x08066D64)
    {
        // Case A: param == 0 clears slot
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 0);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 7, 0);
        rt.bus_write16(types.addr.ai_unload_proc_slots, 0x1234);
        rt.bus_write16(types.addr.ai_unload_proc_slots +% 2, 0x5678);
        ai_actions.spawnCargoSlotUnloadAnimNative(0);
        ai_actions.spawnCargoSlotUnloadAnimNative(1);
        try std.testing.expectEqual(@as(u16, 0), rt.bus_read16(types.addr.ai_unload_proc_slots));
        try std.testing.expectEqual(@as(u16, 0), rt.bus_read16(types.addr.ai_unload_proc_slots +% 2));

        var clear_procs: [types.proc_slot_count * types.proc_slot_stride]u8 = @splat(0);
        var clear_anims: [32 * types.anim_slot_stride]u8 = @splat(0);
        var clear_unload_anim: [96]u8 = @splat(0);

        // Case B: param == 5 (path step buf {0x0A, 0xFF})
        fillMap(ws, 0x01);
        const u_apc = writeUnitFull(unit_list, 1, 7, 0, 2, 2, 100, 70, 0, 2, 0, 0x40);
        _ = writeUnitFull(unit_list, 2, 1, 8, 2, 2, 100, 99, 0, 0, 0, 0);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        rt.bus_write32(types.addr.active_unit_ptr, u_apc);
        rt.bus_write16(types.addr.unit_move_target, 2);
        rt.bus_write16(types.addr.unit_move_target +% 2, 2);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 5);
        rt.bus_write16(types.addr.path_step_buf, 0);
        oracle.writeBytes(types.addr.proc_table, &clear_procs);
        oracle.writeBytes(types.addr.anim_pool, &clear_anims);
        oracle.writeBytes(0x0300_44A0, &clear_unload_anim);
        ai_actions.spawnCargoSlotUnloadAnimNative(0);
        const nat_ps = rt.bus_read16(types.addr.path_step_buf);

        rt.bus_write16(types.addr.path_step_buf, 0);
        oracle.writeBytes(types.addr.proc_table, &clear_procs);
        oracle.writeBytes(types.addr.anim_pool, &clear_anims);
        oracle.writeBytes(0x0300_44A0, &clear_unload_anim);
        _ = oracle.runInterp(0x08066D64, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read16(types.addr.path_step_buf), nat_ps);
        try std.testing.expectEqual(@as(u16, 0xFF0A), nat_ps);

        // Case C: param == 4 (unload right -> (3, 2))
        fillMap(ws, 0x01);
        const apc_c = writeUnitFull(unit_list, 1, 7, 0, 2, 2, 100, 70, 0, 2, 0, 0x40);
        const inf_c = writeUnitFull(unit_list, 2, 1, 8, 2, 2, 100, 99, 0, 0, 0, 0);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        rt.bus_write32(types.addr.active_unit_ptr, apc_c);
        rt.bus_write16(types.addr.unit_move_target, 2);
        rt.bus_write16(types.addr.unit_move_target +% 2, 2);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 4);
        rt.bus_write32(types.addr.ai_cargo_unload_count_51a4, 0);
        oracle.writeBytes(types.addr.proc_table, &clear_procs);
        oracle.writeBytes(types.addr.anim_pool, &clear_anims);
        oracle.writeBytes(0x0300_44A0, &clear_unload_anim);
        ai_actions.spawnCargoSlotUnloadAnimNative(0);
        const nat_dir = rt.bus_read16(types.addr.unload_dir_idx);
        const nat_slot0 = rt.bus_read16(types.addr.ai_unload_proc_slots);
        const nat_cnt = rt.bus_read32(types.addr.ai_cargo_unload_count_51a4);
        const nat_inf_x = rt.bus_read8(inf_c +% 2);
        const nat_inf_y = rt.bus_read8(inf_c +% 3);
        const nat_apc_flags = rt.bus_read8(apc_c +% 9);

        fillMap(ws, 0x01);
        _ = writeUnitFull(unit_list, 1, 7, 0, 2, 2, 100, 70, 0, 2, 0, 0x40);
        _ = writeUnitFull(unit_list, 2, 1, 8, 2, 2, 100, 99, 0, 0, 0, 0);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        rt.bus_write32(types.addr.ai_cargo_unload_count_51a4, 0);
        oracle.writeBytes(types.addr.proc_table, &clear_procs);
        oracle.writeBytes(types.addr.anim_pool, &clear_anims);
        oracle.writeBytes(0x0300_44A0, &clear_unload_anim);
        _ = oracle.runInterp(0x08066D64, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read16(types.addr.unload_dir_idx), nat_dir);
        try std.testing.expectEqual(rt.bus_read16(types.addr.ai_unload_proc_slots), nat_slot0);
        try std.testing.expectEqual(rt.bus_read32(types.addr.ai_cargo_unload_count_51a4), nat_cnt);
        try std.testing.expectEqual(rt.bus_read8(inf_c +% 2), nat_inf_x);
        try std.testing.expectEqual(rt.bus_read8(inf_c +% 3), nat_inf_y);
        try std.testing.expectEqual(rt.bus_read8(apc_c +% 9), nat_apc_flags);
    }

    // 5. finalizeAiUnitMoveSubstate (0x08066D00)
    {
        rt.bus_write16(types.addr.battle_lock_b, 1);
        rt.bus_write16(types.addr.ai_state_51b0, 3);
        rt.bus_write16(types.addr.ai_action_substate_5010, 5);
        ai_actions.finalizeAiUnitMoveSubstateNative();
        try std.testing.expectEqual(@as(u16, 3), rt.bus_read16(types.addr.ai_state_51b0));
        try std.testing.expectEqual(@as(u16, 5), rt.bus_read16(types.addr.ai_action_substate_5010));

        fillMap(ws, 0x01);
        const unit_1 = writeUnitFull(unit_list, 1, 6, 0, 2, 2, 100, 70, 9, 0, 0, 0);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        rt.bus_write32(types.addr.active_unit_ptr, unit_1);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        rt.bus_write16(types.addr.unit_move_target, 3);
        rt.bus_write16(types.addr.unit_move_target +% 2, 2);
        rt.bus_write8(types.addr.move_fuel_cost, 1);
        rt.bus_write16(types.addr.ai_unload_proc_slots, 0);
        rt.bus_write16(types.addr.ai_unload_proc_slots +% 2, 0);
        rt.bus_write16(types.addr.battle_lock_b, 0);
        rt.bus_write16(types.addr.ai_state_51b0, 3);
        rt.bus_write16(types.addr.ai_action_substate_5010, 5);
        ai_actions.finalizeAiUnitMoveSubstateNative();
        const nat_state = rt.bus_read16(types.addr.ai_state_51b0);
        const nat_sub = rt.bus_read16(types.addr.ai_action_substate_5010);
        const nat_fuel = rt.bus_read8(unit_1 +% 6);
        const nat_status = rt.bus_read8(unit_1 +% 1);

        fillMap(ws, 0x01);
        _ = writeUnitFull(unit_list, 1, 6, 0, 2, 2, 100, 70, 9, 0, 0, 0);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        rt.bus_write8(types.addr.move_fuel_cost, 1);
        rt.bus_write16(types.addr.ai_state_51b0, 3);
        rt.bus_write16(types.addr.ai_action_substate_5010, 5);
        _ = oracle.runInterp(0x08066D00, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read16(types.addr.ai_state_51b0), nat_state);
        try std.testing.expectEqual(rt.bus_read16(types.addr.ai_action_substate_5010), nat_sub);
        try std.testing.expectEqual(rt.bus_read8(unit_1 +% 6), nat_fuel);
        try std.testing.expectEqual(rt.bus_read8(unit_1 +% 1), nat_status);
    }

    // 6. evaluateAiProductionQueue (0x08066EC8)
    {
        fillMap(ws, 0x01);
        rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0100);
        _ = writeUnitFull(unit_list, 129, 0x15, 0, 4, 4, 100, 99, 9, 0, 0, 0);
        _ = writeUnitFull(unit_list, 130, 0x15, 0, 5, 4, 100, 99, 9, 0, 0, 0);
        rt.bus_write16(types.addr.day_counter, 3);
        rt.bus_write16(types.addr.ai_state_51b0, 9);
        ai_actions.evaluateAiProductionQueueNative();
        const nat_cnt = rt.bus_read32(types.addr.ai_sub_target_count_5014);
        const nat_state = rt.bus_read16(types.addr.ai_state_51b0);

        rt.bus_write16(types.addr.ai_state_51b0, 9);
        rt.bus_write32(types.addr.ai_sub_target_count_5014, 0);
        _ = oracle.runInterp(0x08066EC8, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(@as(u32, 2), nat_cnt);
        try std.testing.expectEqual(@as(u16, 4), nat_state);
        try std.testing.expectEqual(rt.bus_read32(types.addr.ai_sub_target_count_5014), nat_cnt);
        try std.testing.expectEqual(rt.bus_read16(types.addr.ai_state_51b0), nat_state);
        rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0001);
    }

    // 7. advanceAiTurnEndOrWeather (0x08068548)
    {
        rt.bus_write8(types.addr.ai_turn_flag_48c4, 1);
        rt.bus_write16(types.addr.ai_state_51b0, 5);
        ai_actions.advanceAiTurnEndOrWeatherNative();
        try std.testing.expectEqual(@as(u16, 5), rt.bus_read16(types.addr.ai_state_51b0));

        for ([_]u8{ 0, 1 }) |skip_fuel| {
            fillMap(ws, 0x01);
            const unit_1 = writeUnitFull(unit_list, 1, 1, 1, 2, 2, 100, 99, 0, 0, 0, 0);
            rt.bus_write8(types.addr.ai_turn_flag_48c4, 0);
            rt.bus_write16(types.addr.ai_state_51b0, 5);
            rt.bus_write16(types.addr.turn_phase, 0);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, skip_fuel);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, 0);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_mode_off, 1);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.pending_weather_off, 0);
            rt.bus_write32(types.addr.weather_turn_state, 0x0032_3200);
            rt.bus_write32(types.addr.rng_seed, 0x1234_5678);
            rt.bus_write8(turn_base +% 0x1AAD, 0);
            rt.bus_write16(turn_base +% 0x20, 10);
            ai_actions.advanceAiTurnEndOrWeatherNative();
            const nat_state = rt.bus_read16(types.addr.ai_state_51b0);
            const nat_tp = rt.bus_read16(types.addr.turn_phase);
            const nat_pw = rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.pending_weather_off);
            const nat_ust = rt.bus_read8(unit_1 +% 1);
            var nat_pkt: [20]u8 = undefined;
            oracle.readBytes(types.addr.action_cmd_packet_buf, &nat_pkt);

            _ = writeUnitFull(unit_list, 1, 1, 1, 2, 2, 100, 99, 0, 0, 0, 0);
            rt.bus_write16(types.addr.ai_state_51b0, 5);
            rt.bus_write16(types.addr.turn_phase, 0);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_off, 0);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.pending_weather_off, 0);
            rt.bus_write32(types.addr.weather_turn_state, 0x0032_3200);
            rt.bus_write32(types.addr.rng_seed, 0x1234_5678);
            rt.bus_write8(turn_base +% 0x1AAD, 0);
            rt.bus_write16(turn_base +% 0x20, 10);
            _ = oracle.runInterp(0x08068548, .{ 0, 0, 0, 0 });
            var int_pkt: [20]u8 = undefined;
            oracle.readBytes(types.addr.action_cmd_packet_buf, &int_pkt);
            try std.testing.expectEqual(rt.bus_read16(types.addr.ai_state_51b0), nat_state);
            try std.testing.expectEqual(rt.bus_read16(types.addr.turn_phase), nat_tp);
            try std.testing.expectEqual(rt.bus_read8(types.addr.battle_ui_state +% types.BattleUiState.pending_weather_off), nat_pw);
            try std.testing.expectEqual(rt.bus_read8(unit_1 +% 1), nat_ust);
            try std.testing.expectEqualSlices(u8, &int_pkt, &nat_pkt);
        }
    }

    // 8. dispatchAiUnitActionSubstate (0x080667A4)
    {
        for ([_]i16{ -1, 7, 0, 2, 4, 5, 6 }) |sub| {
            fillMap(ws, 0x01);
            _ = writeUnitFull(unit_list, 2, 1, 0, 4, 4, 100, 99, 0, 0, 0, 0);
            rt.bus_write8(types.addr.ai_scratch_50f0 +% 0, if (sub == 0) 0x0C else 0);
            rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 2);
            rt.bus_write32(types.addr.ai_prod_denom_5104, 30);
            rt.bus_write16(key_slot, 0);
            rt.bus_write16(types.addr.battle_lock_b, 1);
            rt.bus_write16(types.addr.ai_state_51b0, 3);
            rt.bus_write32(types.addr.ai_cargo_unload_count_51a4, 0x1234);
            rt.bus_write16(types.addr.ai_action_substate_5010, @bitCast(sub));
            ai_actions.dispatchAiUnitActionSubstateNative();
            const nat_unload = rt.bus_read32(types.addr.ai_cargo_unload_count_51a4);
            const nat_sub = rt.bus_read16(types.addr.ai_action_substate_5010);
            const nat_st = rt.bus_read16(types.addr.ai_state_51b0);
            try std.testing.expectEqual(@as(u32, 0), nat_unload);

            rt.bus_write32(types.addr.ai_prod_denom_5104, 30);
            rt.bus_write16(types.addr.ai_state_51b0, 3);
            rt.bus_write32(types.addr.ai_cargo_unload_count_51a4, 0x1234);
            rt.bus_write16(types.addr.ai_action_substate_5010, @bitCast(sub));
            _ = oracle.runInterp(0x080667A4, .{ 0, 0, 0, 0 });
            try std.testing.expectEqual(rt.bus_read32(types.addr.ai_cargo_unload_count_51a4), nat_unload);
            try std.testing.expectEqual(rt.bus_read16(types.addr.ai_action_substate_5010), nat_sub);
            try std.testing.expectEqual(rt.bus_read16(types.addr.ai_state_51b0), nat_st);
        }
    }

    // 9. stepAiTurnStateMachine (0x0806820C)
    {
        const zone_tbl = rt.bus_read32(types.addr.ai_zone_table_ptr);
        rt.bus_write8(zone_tbl, 0xFF);
        for ([_]i16{ -1, 6, 0, 1, 2, 3, 4, 5 }) |st| {
            fillMap(ws, 0x01);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, 0);
            rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.weather_mode_off, 0);
            rt.bus_write8(types.addr.ai_turn_flag_48c4, if (st == 2) 1 else 0);
            rt.bus_write32(types.addr.ai_co_power_counter, 0);
            rt.bus_write32(types.addr.ai_phase_handler_ptr, 0);
            rt.bus_write16(types.addr.ai_action_substate_5010, 6);
            rt.bus_write16(types.addr.turn_phase, 0);
            rt.bus_write16(types.addr.ai_state_51b0, @bitCast(st));
            ai_actions.stepAiTurnStateMachineNative();
            const nat_st = rt.bus_read16(types.addr.ai_state_51b0);
            const nat_cnt = rt.bus_read32(types.addr.ai_co_power_counter);
            const nat_ph = rt.bus_read32(types.addr.ai_phase_handler_ptr);
            const nat_sub = rt.bus_read16(types.addr.ai_action_substate_5010);
            const nat_tp = rt.bus_read16(types.addr.turn_phase);

            rt.bus_write32(types.addr.ai_co_power_counter, 0);
            rt.bus_write32(types.addr.ai_phase_handler_ptr, 0);
            rt.bus_write16(types.addr.ai_action_substate_5010, 6);
            rt.bus_write16(types.addr.turn_phase, 0);
            rt.bus_write16(types.addr.ai_state_51b0, @bitCast(st));
            _ = oracle.runInterp(0x0806820C, .{ 0, 0, 0, 0 });
            try std.testing.expectEqual(rt.bus_read16(types.addr.ai_state_51b0), nat_st);
            try std.testing.expectEqual(rt.bus_read32(types.addr.ai_co_power_counter), nat_cnt);
            try std.testing.expectEqual(rt.bus_read32(types.addr.ai_phase_handler_ptr), nat_ph);
            try std.testing.expectEqual(rt.bus_read16(types.addr.ai_action_substate_5010), nat_sub);
            try std.testing.expectEqual(rt.bus_read16(types.addr.turn_phase), nat_tp);
        }
    }
}

test "oracle 9H.16b: 11 unit-action & turn/production planners match interpreter" {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(10, 10);
    rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, 0);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, 0);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off, 1);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.co_powers_enabled_off, 1);

    const node_list = ws +% 0x5200;
    const cand_buf = ws +% 0x5600;
    const max_loss_slot = ws +% 0x5700;
    rt.bus_write32(types.addr.ai_node_list_ptr, node_list);
    rt.bus_write32(types.addr.ai_attack_candidates_ptr, cand_buf);
    rt.bus_write32(types.addr.ai_max_counter_loss_ptr, max_loss_slot);
    rt.bus_write16(types.addr.active_army_owner_mask, 0x20);
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    rt.bus_write8(types.addr.menu_guard, 1);
    rt.bus_write8(types.addr.menu_guard +% 1, 0x13);
    rt.bus_write8(types.addr.menu_guard +% 8, 0xFF);

    const e1 = oracle.seedEntity(1, 0, 0, 0);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "army_id"), 1);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "controller_type"), 2);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_id"), 1);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0001);
    const e2 = oracle.seedEntity(2, 1, 0, 0);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "army_id"), 2);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "controller_type"), 2);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "team_id"), 2);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0010);

    const unit_list = rt.bus_read32(types.addr.unit_list_ptr);
    const scratch_sentinel: [20]u8 = @splat(0xCC);
    const ai_prof = rt.bus_read32(types.addr.ai_profile_ptr);
    rt.bus_write8(ai_prof +% 0x04 +% 6 * 12, 100);
    rt.bus_write8(ai_prof +% 0x09, 2);

    // 1. guardPropertyOrCommitAiAttack (0x080648A8)
    {
        // Guard case: owned City (2,2) + enemy Infantry (4,2)
        fillMap(ws, 0x01);
        const unit_1 = writeUnitFull(unit_list, 1, 6, 0, 2, 2, 100, 70, 9, 0, 0, 0);
        _ = writeUnitFull(unit_list, 65, 1, 0, 4, 2, 100, 99, 0, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, unit_1);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        setTile(ws, 2, 2, 0x0A, 0x20, 1, 0, 0x7F);
        setTile(ws, 4, 2, 0x01, 0, 65, 0, 0x7F);
        rt.bus_write8(max_loss_slot +% 0, 50);
        rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "active_flag"), 0);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.guardPropertyOrCommitAiAttackNative());
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080648A8, .{ 0, 0, 0, 0 }));
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // Skip vs Attack cases on plains (set +0xA = 90 so hp_mod = 90 >= max_loss 50)
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        rt.bus_write8(unit_1 +% 0x0A, 90);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(!ai_actions.guardPropertyOrCommitAiAttackNative());
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        _ = oracle.runInterp(0x080648A8, .{ 0, 0, 0, 0 });
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &scratch_sentinel, &int_scr);

        rt.bus_write8(max_loss_slot +% 0, 110);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1122_3344);
        try std.testing.expect(ai_actions.guardPropertyOrCommitAiAttackNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1122_3344);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080648A8, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 2. tryActivateAiCoPower (0x0806490C)
    {
        // Not ready
        rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "funds"), 0);
        rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "active_flag"), 0);
        rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "co_id"), 0);
        ai_actions.tryActivateAiCoPowerNative();
        try std.testing.expectEqual(@as(u8, 0), rt.bus_read8(e1 +% @offsetOf(types.UnitEntity, "active_flag")));

        // Ready, co_id=0 (Andy), counter=5 -> handler 0x08063298 returns 0
        rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "funds"), 100000);
        rt.bus_write32(types.addr.ai_co_power_counter, 5);
        ai_actions.tryActivateAiCoPowerNative();
        try std.testing.expectEqual(@as(u8, 0), rt.bus_read8(e1 +% @offsetOf(types.UnitEntity, "active_flag")));

        // Ready, co_id=0 (Andy), counter=1 -> activates!
        fillMap(ws, 0x01);
        rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "funds"), 100000);
        rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "active_flag"), 0);
        rt.bus_write8(e1 +% types.UnitEntity.co_power_used_off, 0);
        rt.bus_write32(types.addr.ai_co_power_counter, 1);
        ai_actions.tryActivateAiCoPowerNative();
        const nat_act0 = rt.bus_read8(e1 +% @offsetOf(types.UnitEntity, "active_flag"));
        const nat_used0 = rt.bus_read8(e1 +% types.UnitEntity.co_power_used_off);
        const nat_funds0 = rt.bus_read32(e1 +% @offsetOf(types.UnitEntity, "funds"));

        rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "funds"), 100000);
        rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "active_flag"), 0);
        rt.bus_write8(e1 +% types.UnitEntity.co_power_used_off, 0);
        _ = oracle.runInterp(0x0806490C, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read8(e1 +% @offsetOf(types.UnitEntity, "active_flag")), nat_act0);
        try std.testing.expectEqual(rt.bus_read8(e1 +% types.UnitEntity.co_power_used_off), nat_used0);
        try std.testing.expectEqual(rt.bus_read32(e1 +% @offsetOf(types.UnitEntity, "funds")), nat_funds0);

        // Ready, co_id=8 (Sami), counter=20 -> consumes delay flag & activates!
        rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "co_id"), 8);
        rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "funds"), 100000);
        rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "active_flag"), 0);
        rt.bus_write8(e1 +% types.UnitEntity.co_power_used_off, 0);
        rt.bus_write8(e1 +% 0x24, 1);
        rt.bus_write32(types.addr.ai_co_power_counter, 20);
        ai_actions.tryActivateAiCoPowerNative();
        const nat_act8 = rt.bus_read8(e1 +% @offsetOf(types.UnitEntity, "active_flag"));
        const nat_b24 = rt.bus_read8(e1 +% 0x24);

        rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "funds"), 100000);
        rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "active_flag"), 0);
        rt.bus_write8(e1 +% types.UnitEntity.co_power_used_off, 0);
        rt.bus_write8(e1 +% 0x24, 1);
        rt.bus_write32(types.addr.ai_co_power_counter, 20);
        _ = oracle.runInterp(0x0806490C, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read8(e1 +% @offsetOf(types.UnitEntity, "active_flag")), nat_act8);
        try std.testing.expectEqual(rt.bus_read8(e1 +% 0x24), nat_b24);
        rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "co_id"), 0);
        rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "active_flag"), 0);
    }

    // 3. planEmptyTransportUnitAction (0x08064980)
    {
        fillMap(ws, 0x01);
        const u_loaded = writeUnitFull(unit_list, 1, 7, 0, 2, 2, 100, 70, 0, 2, 0, 0x40);
        rt.bus_write32(types.addr.active_unit_ptr, u_loaded);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(!ai_actions.planEmptyTransportUnitActionNative());

        for ([_]u8{ 7, 0x14 }) |utype| {
            fillMap(ws, 0x01);
            const u_empty = writeUnitFull(unit_list, 1, utype, 0, 2, 2, 100, 70, 0, 0, 0, 0);
            rt.bus_write32(types.addr.active_unit_ptr, u_empty);
            rt.bus_write8(types.addr.selected_unit_idx, 1);
            rt.bus_write16(types.addr.unit_move_origin, 2);
            rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
            setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
            seedAiJmpBuf();
            oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
            rt.bus_write32(types.addr.rng_seed, 0x2468_ACE0);
            try std.testing.expect(ai_actions.planEmptyTransportUnitActionNative());
            var nat_scr: [20]u8 = undefined;
            oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

            seedAiJmpBuf();
            oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
            rt.bus_write32(types.addr.rng_seed, 0x2468_ACE0);
            try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08064980, .{ 0, 0, 0, 0 }));
            var int_scr: [20]u8 = undefined;
            oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
            try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
        }
    }

    // 4. planLoadedTransportUnitAction (0x08064C58)
    {
        fillMap(ws, 0x01);
        const u_empty = writeUnitFull(unit_list, 1, 7, 0, 2, 2, 100, 70, 0, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, u_empty);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        try std.testing.expect(!ai_actions.planLoadedTransportUnitActionNative());

        for ([_]u8{ 7, 0x14 }) |utype| {
            fillMap(ws, 0x01);
            const u_tr = writeUnitFull(unit_list, 1, utype, 0, 2, 2, 100, 70, 0, 2, 0, 0x40);
            _ = writeUnitFull(unit_list, 2, 1, 8, 2, 2, 100, 99, 0, 0, 0, 0);
            rt.bus_write32(types.addr.active_unit_ptr, u_tr);
            rt.bus_write8(types.addr.selected_unit_idx, 1);
            rt.bus_write16(types.addr.unit_move_origin, 2);
            rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
            setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
            seedAiJmpBuf();
            oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
            rt.bus_write32(types.addr.rng_seed, 0x2468_ACE1);
            try std.testing.expect(ai_actions.planLoadedTransportUnitActionNative());
            var nat_scr: [20]u8 = undefined;
            oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

            _ = writeUnitFull(unit_list, 1, utype, 0, 2, 2, 100, 70, 0, 2, 0, 0x40);
            _ = writeUnitFull(unit_list, 2, 1, 8, 2, 2, 100, 99, 0, 0, 0, 0);
            seedAiJmpBuf();
            oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
            rt.bus_write32(types.addr.rng_seed, 0x2468_ACE1);
            try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08064C58, .{ 0, 0, 0, 0 }));
            var int_scr: [20]u8 = undefined;
            oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
            try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
        }
    }

    // 5. planInfantryUnitAction (0x08064C94)
    {
        // Case A: Capture path
        fillMap(ws, 0x01);
        const u_inf = writeUnitFull(unit_list, 1, 1, 0, 2, 2, 100, 99, 0, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, u_inf);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        setTile(ws, 3, 2, 0x0A, 0, 0, 0, 0x7F);
        rt.bus_write8(max_loss_slot +% 0, 100);
        rt.bus_write8(max_loss_slot +% 1, 100);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_actions.planInfantryUnitActionNative());
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08064C94, .{ 0, 0, 0, 0 }));
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // Case B: No capturable, ai_flags_50e4 = 0 -> fallback
        fillMap(ws, 0x01);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        rt.bus_write8(types.addr.ai_flags_50e4, 0);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2468_ACE2);
        try std.testing.expect(ai_actions.planInfantryUnitActionNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2468_ACE2);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08064C94, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 6. planLanderUnitAction (0x08064DF4) & 7. moveLanderTowardTargetPropertyOrCover (0x08064F30)
    {
        // Empty Lander with pickup unit & shoal
        fillMap(ws, 0x07); // Sea
        const u_ldr = writeUnitFull(unit_list, 1, 0x17, 0, 5, 2, 100, 99, 0, 0, 0, 0);
        _ = writeUnitFull(unit_list, 2, 1, 0, 2, 2, 100, 99, 0, 0, 0, 0x18);
        setTile(ws, 2, 2, 0x01, 0, 2, 0, 0x7F);
        setTile(ws, 3, 2, 0x0D, 0, 0, 0, 0x7F); // Shoal
        setTile(ws, 5, 2, 0x07, 0, 1, 0, 0x7F);
        rt.bus_write32(types.addr.active_unit_ptr, u_ldr);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 5);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        rt.bus_write8(types.addr.ai_unit_assigned_flags +% 2, 0);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2468_ACE3);
        try std.testing.expect(ai_actions.planLanderUnitActionNative());
        const nat_assigned = rt.bus_read8(types.addr.ai_unit_assigned_flags +% 2);
        var nat_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        rt.bus_write8(types.addr.ai_unit_assigned_flags +% 2, 0);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2468_ACE3);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08064DF4, .{ 0, 0, 0, 0 }));
        var int_scr: [20]u8 = undefined;
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
        try std.testing.expectEqual(rt.bus_read8(types.addr.ai_unit_assigned_flags +% 2), nat_assigned);

        // Loaded Lander -> calls 0x08062524 -> 0x080622F4 (enemy City at (2,2), Plains (3,2), Shoal (4,2), Lander at (5,2))
        const route_base = types.addr.ai_strategic_route_table +% 1 *% 0xC00;
        for (0..0xC00) |off| rt.bus_write8(route_base +% @as(u32, @intCast(off)), 0xFF);
        rt.bus_write8(route_base +% (0 << 5) +% 0, 0);
        rt.bus_write8(route_base +% 0 *% 0x3E0 +% 0x60 +% 0, 2);
        rt.bus_write8(route_base +% 0 *% 0x3E0 +% 0x60 +% 1, 2);
        rt.bus_write8(ai_prof +% 0x0F, 6);
        const u_ldr_loaded = writeUnitFull(unit_list, 1, 0x17, 0, 5, 2, 100, 99, 0, 2, 0, 0x40);
        _ = writeUnitFull(unit_list, 2, 1, 8, 5, 2, 100, 99, 0, 0, 0, 0);
        setTile(ws, 2, 2, 0x0A, 0x40, 0, 0, 0x7F);
        setTile(ws, 3, 2, 0x01, 0, 0, 0, 0x7F);
        setTile(ws, 4, 2, 0x0D, 0, 0, 0, 0x7F);
        setTile(ws, 5, 2, 0x07, 0, 1, 0, 0x7F);
        rt.bus_write32(types.addr.active_unit_ptr, u_ldr_loaded);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2468_ACE4);
        try std.testing.expect(ai_actions.planLanderUnitActionNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        // Reset dropoff layer & cargo flags for interp
        setTile(ws, 2, 2, 0x0A, 0x40, 0, 0, 0x7F);
        setTile(ws, 3, 2, 0x01, 0, 0, 0, 0x7F);
        setTile(ws, 4, 2, 0x0D, 0, 0, 0, 0x7F);
        _ = writeUnitFull(unit_list, 1, 0x17, 0, 5, 2, 100, 99, 0, 2, 0, 0x40);
        _ = writeUnitFull(unit_list, 2, 1, 8, 5, 2, 100, 99, 0, 0, 0, 0);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2468_ACE4);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08064DF4, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // moveLanderTowardTargetPropertyOrCover (0x08064F30) with enemy Port (entry[2]==6) at (8,2)
        fillMap(ws, 0x07);
        _ = writeUnitFull(unit_list, 1, 0x17, 0, 2, 2, 100, 99, 0, 0, 0, 0);
        setTile(ws, 2, 2, 0x07, 0, 1, 0, 0x7F);
        setTile(ws, 8, 2, 0x0B, 0x40, 0, 0, 0x7F);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2468_ACE5);
        try std.testing.expect(ai_actions.moveLanderTowardTargetPropertyOrCoverNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2468_ACE5);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08064F30, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 8. startAiUnitActionExecution (0x08066818)
    {
        // action = 0x0F
        fillMap(ws, 0x01);
        const unit_1 = writeUnitFull(unit_list, 1, 6, 0, 2, 2, 100, 0x8A, 9, 0, 0, 0);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 0, 0x0F);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 1, 1);
        rt.bus_write32(types.addr.ai_scratch_50f0 +% 8, 0xCAFE_BABE);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 0x12, 55);
        ai_actions.startAiUnitActionExecutionNative();
        const nat_rng = rt.bus_read32(types.addr.rng_seed);
        const nat_fuel = rt.bus_read8(unit_1 +% 6);
        const nat_sub = rt.bus_read16(types.addr.ai_action_substate_5010);

        _ = writeUnitFull(unit_list, 1, 6, 0, 2, 2, 100, 0x8A, 9, 0, 0, 0);
        rt.bus_write32(types.addr.rng_seed, 0);
        rt.bus_write16(types.addr.ai_action_substate_5010, 0);
        _ = oracle.runInterp(0x08066818, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read32(types.addr.rng_seed), nat_rng);
        try std.testing.expectEqual(rt.bus_read8(unit_1 +% 6), nat_fuel);
        try std.testing.expectEqual(rt.bus_read16(types.addr.ai_action_substate_5010), nat_sub);
        try std.testing.expectEqual(@as(u8, 0x80 | 55), nat_fuel);

        // action = 0x02, turn_phase = 0x10, skip_fuel_off = 1, battle_ui_mode_4220 = 4
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 0, 0x02);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 2, 4);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 3, 5);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 4, 2);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 5, 3);
        rt.bus_write16(types.addr.turn_phase, 0x10);
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, 1);
        rt.bus_write16(types.addr.battle_ui_mode_4220, 4);
        rt.bus_write8(types.addr.move_fuel_cost, 9);
        ai_actions.startAiUnitActionExecutionNative();
        const nat_ox = rt.bus_read16(types.addr.unit_move_origin);
        const nat_tx = rt.bus_read16(types.addr.unit_move_target);
        const nat_mfc = rt.bus_read8(types.addr.move_fuel_cost);
        const nat_sub2 = rt.bus_read16(types.addr.ai_action_substate_5010);

        _ = writeUnitFull(unit_list, 1, 6, 0, 2, 2, 100, 0x8A, 9, 0, 0, 0);
        rt.bus_write8(types.addr.move_fuel_cost, 9);
        rt.bus_write16(types.addr.ai_action_substate_5010, 0);
        _ = oracle.runInterp(0x08066818, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read16(types.addr.unit_move_origin), nat_ox);
        try std.testing.expectEqual(rt.bus_read16(types.addr.unit_move_target), nat_tx);
        try std.testing.expectEqual(rt.bus_read8(types.addr.move_fuel_cost), nat_mfc);
        try std.testing.expectEqual(rt.bus_read16(types.addr.ai_action_substate_5010), nat_sub2);
        rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, 0);
    }

    // 9. executeAiScratchActionPhase (0x080669A0)
    {
        fillMap(ws, 0x01);
        const unit_1 = writeUnitFull(unit_list, 1, 1, 0, 2, 2, 100, 99, 0, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, unit_1);
        rt.bus_write16(types.addr.unit_move_target, 3);
        rt.bus_write16(types.addr.unit_move_target +% 2, 4);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 0, 3);
        rt.bus_write16(types.addr.ai_state_51b0, 9);
        rt.bus_write16(types.addr.ai_action_substate_5010, 9);
        ai_actions.executeAiScratchActionPhaseNative();
        const nat_ux = rt.bus_read8(unit_1 +% 2);
        const nat_uy = rt.bus_read8(unit_1 +% 3);
        const nat_st = rt.bus_read16(types.addr.ai_state_51b0);
        const nat_sub = rt.bus_read16(types.addr.ai_action_substate_5010);

        _ = writeUnitFull(unit_list, 1, 1, 0, 2, 2, 100, 99, 0, 0, 0, 0);
        rt.bus_write16(types.addr.ai_state_51b0, 9);
        rt.bus_write16(types.addr.ai_action_substate_5010, 9);
        _ = oracle.runInterp(0x080669A0, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read8(unit_1 +% 2), nat_ux);
        try std.testing.expectEqual(rt.bus_read8(unit_1 +% 3), nat_uy);
        try std.testing.expectEqual(rt.bus_read16(types.addr.ai_state_51b0), nat_st);
        try std.testing.expectEqual(rt.bus_read16(types.addr.ai_action_substate_5010), nat_sub);

        // action = 7 (Unload) -> spawnCargoSlotUnloadAnim(1/0) + substate = 5
        _ = writeUnitFull(unit_list, 2, 1, 0, 5, 5, 100, 99, 0, 0, 0, 0);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 0, 7);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 2);
        rt.bus_write16(types.addr.ai_action_substate_5010, 9);
        ai_actions.executeAiScratchActionPhaseNative();
        try std.testing.expectEqual(@as(u16, 5), rt.bus_read16(types.addr.ai_action_substate_5010));
        rt.bus_write16(types.addr.ai_action_substate_5010, 9);
        _ = oracle.runInterp(0x080669A0, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(@as(u16, 5), rt.bus_read16(types.addr.ai_action_substate_5010));

        // action = 4 (Focus target) with fog=0 -> substate = 3
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 0, 4);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 2);
        rt.bus_write16(types.addr.ai_action_substate_5010, 9);
        ai_actions.executeAiScratchActionPhaseNative();
        try std.testing.expectEqual(@as(u16, 3), rt.bus_read16(types.addr.ai_action_substate_5010));
        rt.bus_write16(types.addr.ai_action_substate_5010, 9);
        _ = oracle.runInterp(0x080669A0, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(@as(u16, 3), rt.bus_read16(types.addr.ai_action_substate_5010));

        // action = 0xC (Meta restore) -> skips active_unit move, calls restoreAiTurnScratchAndResetActed, sets state=2, substate=0
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 0, 0xC);
        rt.bus_write16(types.addr.ai_state_51b0, 9);
        rt.bus_write16(types.addr.ai_action_substate_5010, 9);
        ai_actions.executeAiScratchActionPhaseNative();
        try std.testing.expectEqual(@as(u16, 2), rt.bus_read16(types.addr.ai_state_51b0));
        try std.testing.expectEqual(@as(u16, 0), rt.bus_read16(types.addr.ai_action_substate_5010));
        rt.bus_write16(types.addr.ai_state_51b0, 9);
        rt.bus_write16(types.addr.ai_action_substate_5010, 9);
        _ = oracle.runInterp(0x080669A0, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(@as(u16, 2), rt.bus_read16(types.addr.ai_state_51b0));
        try std.testing.expectEqual(@as(u16, 0), rt.bus_read16(types.addr.ai_action_substate_5010));
    }

    // 10. planAiFacilityProduction (0x08066F10) & 11. purchaseAndDeployAiUnit (0x08067A48)
    {
        // purchaseAndDeployAiUnit insufficient gold / unit cap guards
        fillMap(ws, 0x01);
        setTile(ws, 2, 2, 0x09, 0x20, 0, 0, 0x7F);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 6, 1);
        rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "gold"), 100);
        rt.bus_write32(types.addr.ai_total_units, 2);
        ai_actions.purchaseAndDeployAiUnitNative();
        const r2 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 2));
        try std.testing.expectEqual(@as(u8, 0), rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, @as(u32, r2) +% 2)));

        rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "gold"), 10000);
        rt.bus_write32(types.addr.ai_total_units, 64);
        ai_actions.purchaseAndDeployAiUnitNative();
        try std.testing.expectEqual(@as(u8, 0), rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, @as(u32, r2) +% 2)));

        // Valid purchase & deploy
        rt.bus_write32(types.addr.ai_total_units, 2);
        rt.bus_write32(types.addr.rng_seed, 0x3344_5566);
        ai_actions.purchaseAndDeployAiUnitNative();
        const nat_gold = rt.bus_read32(e1 +% @offsetOf(types.UnitEntity, "gold"));
        const nat_tier = rt.bus_read8(types.addr.ai_scratch_50f0 +% 7);
        const nat_uid = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, @as(u32, r2) +% 2));
        const nat_tgt_x = rt.bus_read16(types.addr.unit_move_target);

        fillMap(ws, 0x01);
        setTile(ws, 2, 2, 0x09, 0x20, 0, 0, 0x7F);
        _ = writeUnitFull(unit_list, nat_uid, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
        rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "gold"), 10000);
        rt.bus_write32(types.addr.ai_total_units, 2);
        rt.bus_write32(types.addr.rng_seed, 0x3344_5566);
        _ = oracle.runInterp(0x08067A48, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read32(e1 +% @offsetOf(types.UnitEntity, "gold")), nat_gold);
        try std.testing.expectEqual(rt.bus_read8(types.addr.ai_scratch_50f0 +% 7), nat_tier);
        try std.testing.expectEqual(rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, @as(u32, r2) +% 2)), nat_uid);
        try std.testing.expectEqual(rt.bus_read16(types.addr.unit_move_target), nat_tgt_x);

        // planAiFacilityProduction (0x08066F10)
        fillMap(ws, 0x01);
        setTile(ws, 2, 2, 0x09, 0x20, 0, 0, 0x7F);
        _ = writeUnitFull(unit_list, 1, 1, 0, 4, 4, 100, 99, 0, 0, 0, 0);
        _ = writeUnitFull(unit_list, 2, 6, 0, 5, 4, 100, 70, 9, 0, 0, 0);
        _ = writeUnitFull(unit_list, 3, 5, 0, 6, 4, 100, 80, 9, 0, 0, 0);
        rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "gold"), 10000);
        rt.bus_write32(types.addr.rng_seed, 0x5566_7788);
        ai_actions.planAiFacilityProductionNative(30);
        const nat_tot = rt.bus_read32(types.addr.ai_total_units);
        const nat_cmb = rt.bus_read32(types.addr.ai_combat_unit_count_500c);
        const nat_den = rt.bus_read32(types.addr.ai_prod_denom_5104);
        const nat_bu = rt.bus_read8(types.addr.ai_scratch_50f0 +% 6);
        const nat_pgold = rt.bus_read32(e1 +% @offsetOf(types.UnitEntity, "gold"));

        fillMap(ws, 0x01);
        setTile(ws, 2, 2, 0x09, 0x20, 0, 0, 0x7F);
        for (4..10) |si| {
            _ = writeUnitFull(unit_list, @intCast(si), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
        }
        rt.bus_write32(e1 +% @offsetOf(types.UnitEntity, "gold"), 10000);
        rt.bus_write32(types.addr.rng_seed, 0x5566_7788);
        _ = oracle.runInterp(0x08066F10, .{ 30, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read32(types.addr.ai_total_units), nat_tot);
        try std.testing.expectEqual(rt.bus_read32(types.addr.ai_combat_unit_count_500c), nat_cmb);
        try std.testing.expectEqual(rt.bus_read32(types.addr.ai_prod_denom_5104), nat_den);
        try std.testing.expectEqual(rt.bus_read8(types.addr.ai_scratch_50f0 +% 6), nat_bu);
        try std.testing.expectEqual(rt.bus_read32(e1 +% @offsetOf(types.UnitEntity, "gold")), nat_pgold);
    }
}

extern var g_ret: u32;

test "9H.16b regression: exitVoidAbi(..., false) preserves rt.r[13] and g_ret" {
    oracle.resetWram();
    const sentinel_sp: u32 = 0x0300_7EC0;
    const sentinel_g_ret: u32 = 0x0806_4401;
    rt.r[13] = sentinel_sp;
    rt.r[14] = 0x0806_9999;
    g_ret = sentinel_g_ret;

    ai_actions.exitVoidAbi(27, false);

    try std.testing.expectEqual(sentinel_sp, rt.r[13]);
    try std.testing.expectEqual(sentinel_g_ret, g_ret);
}

fn setupAiTurnOracleEnv() struct { ws: u32, unit_list: u32, e1: u32, e2: u32, node_list: u32, max_loss_slot: u32, ai_prof: u32 } {
    oracle.resetWram();
    const ws = oracle.seedMapDimensions(10, 10);
    rt.bus_write32(types.addr.main_callback_slot, 0x0801_CD01);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off, 0);
    rt.bus_write8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off, 0);

    const node_list = ws +% 0x5200;
    const cand_buf = ws +% 0x5600;
    const max_loss_slot = ws +% 0x5700;
    const ai_prof = types.addr.ai_profile_active_buf;
    rt.bus_write32(types.addr.ai_node_list_ptr, node_list);
    rt.bus_write32(types.addr.ai_attack_candidates_ptr, cand_buf);
    rt.bus_write32(types.addr.ai_max_counter_loss_ptr, max_loss_slot);
    for (0..64) |i| rt.bus_write8(ai_prof +% @as(u32, @intCast(i)), 2);
    rt.bus_write8(ai_prof +% 0x0A, 1);
    rt.bus_write8(ai_prof +% 0x0B, 1);
    rt.bus_write8(ai_prof +% 0x0F, 6);
    rt.bus_write8(max_loss_slot +% 0, 100);
    rt.bus_write8(max_loss_slot +% 1, 100);

    rt.bus_write16(types.addr.active_army_owner_mask, 0x20);
    rt.bus_write16(types.addr.active_cursor_state, 1);
    rt.bus_write16(types.addr.active_army_unit_base, 0);
    rt.bus_write8(types.addr.menu_guard, 1);
    rt.bus_write8(types.addr.menu_guard +% 1, 0x13);
    rt.bus_write8(types.addr.menu_guard +% 8, 0xFF);

    const e1 = oracle.seedEntity(1, 0, 0, 0);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_id"), 1);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "ally_mask"), 0b0001);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0010);
    rt.bus_write8(e1 +% @offsetOf(types.UnitEntity, "active_flag"), 1);
    const e2 = oracle.seedEntity(2, 1, 0, 0);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "team_id"), 2);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "ally_mask"), 0b0010);
    rt.bus_write8(e2 +% @offsetOf(types.UnitEntity, "team_bit"), 0b0001);

    return .{
        .ws = ws,
        .unit_list = rt.bus_read32(types.addr.unit_list_ptr),
        .e1 = e1,
        .e2 = e2,
        .node_list = node_list,
        .max_loss_slot = max_loss_slot,
        .ai_prof = ai_prof,
    };
}

test "oracle 9H.17: empty/loaded APC and T-Copter planners match interpreter" {
    const env = setupAiTurnOracleEnv();
    const ws = env.ws;
    const unit_list = env.unit_list;
    const scratch_sentinel: [20]u8 = @splat(0xCC);
    var nat_scr: [20]u8 = undefined;
    var int_scr: [20]u8 = undefined;

    // 1. planEmptyApcUnitAction (0x080605AC)
    {
        // (a) Reachable pickup Infantry
        fillMap(ws, 0x01);
        const u_apc = writeUnitFull(unit_list, 1, 0x07, 0, 2, 2, 100, 70, 0, 0, 0, 0);
        _ = writeUnitFull(unit_list, 2, 1, 0, 4, 2, 100, 99, 0, 0, 0, 0x10);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        setTile(ws, 4, 2, 0x01, 0, 2, 0, 0x7F);
        rt.bus_write32(types.addr.active_unit_ptr, u_apc);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_2222);
        try std.testing.expect(ai_turn.planEmptyApcUnitActionNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_2222);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080605AC, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // (b) No pickup, hp_mod < max_loss[1], standing in threat -> retreatFromDangerOrPickCover
        fillMap(ws, 0x01);
        _ = writeUnitFull(unit_list, 1, 0x07, 0, 2, 2, 50, 70, 0, 0, 0, 0);
        _ = writeUnitFull(unit_list, 65, 6, 0, 4, 2, 100, 70, 9, 0, 0, 0);
        setTile(ws, 2, 2, 0x01, 0, 1, 0xFF, 0x7F);
        setTile(ws, 4, 2, 0x01, 0, 65, 0, 0x7F);
        rt.bus_write8(env.max_loss_slot +% 0, 50);
        rt.bus_write8(env.max_loss_slot +% 1, 80);
        rt.bus_write8(types.addr.ai_flags_5008, 0);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_2223);
        try std.testing.expect(ai_turn.planEmptyApcUnitActionNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_2223);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080605AC, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
        rt.bus_write8(env.max_loss_slot +% 0, 100);
        rt.bus_write8(env.max_loss_slot +% 1, 100);
    }

    // 2. planEmptyTCopterUnitAction (0x08060670)
    {
        // (a) Reachable pickup Infantry
        fillMap(ws, 0x01);
        const u_tcop = writeUnitFull(unit_list, 1, 0x14, 0, 2, 2, 100, 99, 0, 0, 0, 0);
        _ = writeUnitFull(unit_list, 2, 1, 0, 4, 2, 100, 99, 0, 0, 0, 0x10);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        setTile(ws, 4, 2, 0x01, 0, 2, 0, 0x7F);
        rt.bus_write32(types.addr.active_unit_ptr, u_tcop);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_3333);
        try std.testing.expect(ai_turn.planEmptyTCopterUnitActionNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_3333);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08060670, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // (b) No pickup -> approachNearestEnemyTransportOrProperty
        fillMap(ws, 0x01);
        _ = writeUnitFull(unit_list, 1, 0x14, 0, 2, 2, 100, 99, 0, 0, 0, 0);
        _ = writeUnitFull(unit_list, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        setTile(ws, 5, 2, 0x0A, 0x40, 0, 0, 0x7F);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_3334);
        try std.testing.expect(ai_turn.planEmptyTCopterUnitActionNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_3334);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08060670, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 3. planLoadedApcUnitAction (0x08060708)
    {
        // (a) Loaded APC with adjacent capturable city -> unloadCargoUnit
        fillMap(ws, 0x01);
        const u_apc = writeUnitFull(unit_list, 1, 0x07, 0, 2, 2, 100, 70, 0, 2, 0, 0x40);
        _ = writeUnitFull(unit_list, 2, 1, 8, 2, 2, 100, 99, 0, 0, 0, 0);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        setTile(ws, 3, 2, 0x0A, 0x40, 0, 0, 0x7F);
        rt.bus_write32(types.addr.active_unit_ptr, u_apc);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_4444);
        try std.testing.expect(ai_turn.planLoadedApcUnitActionNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        _ = writeUnitFull(unit_list, 1, 0x07, 0, 2, 2, 100, 70, 0, 2, 0, 0x40);
        _ = writeUnitFull(unit_list, 2, 1, 8, 2, 2, 100, 99, 0, 0, 0, 0);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_4444);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08060708, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // (b) No unload, reachable zone target (far enemy city)
        fillMap(ws, 0x01);
        _ = writeUnitFull(unit_list, 1, 0x07, 0, 2, 2, 100, 70, 0, 2, 0, 0x40);
        _ = writeUnitFull(unit_list, 2, 1, 8, 2, 2, 100, 99, 0, 0, 0, 0);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        setTile(ws, 8, 2, 0x0A, 0x40, 0, 0, 0x7F);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_4445);
        try std.testing.expect(ai_turn.planLoadedApcUnitActionNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        _ = writeUnitFull(unit_list, 1, 0x07, 0, 2, 2, 100, 70, 0, 2, 0, 0x40);
        _ = writeUnitFull(unit_list, 2, 1, 8, 2, 2, 100, 99, 0, 0, 0, 0);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_4445);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08060708, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // (c) No zone target, ai_flags_50e4 == 2 -> role_bits = 0x18 & pickBestCover fallback
        fillMap(ws, 0x01);
        _ = writeUnitFull(unit_list, 1, 0x07, 0, 2, 2, 100, 70, 0, 2, 0, 0x40);
        _ = writeUnitFull(unit_list, 2, 1, 8, 2, 2, 100, 99, 0, 0, 0, 0);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        rt.bus_write8(types.addr.ai_flags_50e4, 2);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_4446);
        try std.testing.expect(ai_turn.planLoadedApcUnitActionNative());
        const nat_role_b = rt.bus_read8(u_apc +% 9);
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        _ = writeUnitFull(unit_list, 1, 0x07, 0, 2, 2, 100, 70, 0, 2, 0, 0x40);
        _ = writeUnitFull(unit_list, 2, 1, 8, 2, 2, 100, 99, 0, 0, 0, 0);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_4446);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08060708, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqual(rt.bus_read8(u_apc +% 9), nat_role_b);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
        rt.bus_write8(types.addr.ai_flags_50e4, 0);
    }

    // 4. planLoadedTCopterUnitAction (0x080607C4)
    {
        // (a) Unload succeeds
        fillMap(ws, 0x01);
        const u_tcop = writeUnitFull(unit_list, 1, 0x14, 0, 2, 2, 100, 99, 0, 2, 0, 0x40);
        _ = writeUnitFull(unit_list, 2, 1, 8, 2, 2, 100, 99, 0, 0, 0, 0);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        setTile(ws, 3, 2, 0x0A, 0x40, 0, 0, 0x7F);
        rt.bus_write32(types.addr.active_unit_ptr, u_tcop);
        rt.bus_write8(types.addr.selected_unit_idx, 1);
        rt.bus_write16(types.addr.unit_move_origin, 2);
        rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_5555);
        try std.testing.expect(ai_turn.planLoadedTCopterUnitActionNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        _ = writeUnitFull(unit_list, 1, 0x14, 0, 2, 2, 100, 99, 0, 2, 0, 0x40);
        _ = writeUnitFull(unit_list, 2, 1, 8, 2, 2, 100, 99, 0, 0, 0, 0);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_5555);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080607C4, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // (b) No zone target -> pickBestCoverStopTileAndWait
        fillMap(ws, 0x01);
        _ = writeUnitFull(unit_list, 1, 0x14, 0, 2, 2, 100, 99, 0, 2, 0, 0x40);
        _ = writeUnitFull(unit_list, 2, 1, 8, 2, 2, 100, 99, 0, 0, 0, 0);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_5556);
        try std.testing.expect(ai_turn.planLoadedTCopterUnitActionNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        _ = writeUnitFull(unit_list, 1, 0x14, 0, 2, 2, 100, 99, 0, 2, 0, 0x40);
        _ = writeUnitFull(unit_list, 2, 1, 8, 2, 2, 100, 99, 0, 0, 0, 0);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x1111_5556);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080607C4, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }
}

test "oracle 9H.17: Lander dropoff evaluators and dispatcher match interpreter" {
    const env = setupAiTurnOracleEnv();
    const ws = env.ws;
    const unit_list = env.unit_list;
    const scratch_sentinel: [20]u8 = @splat(0xCC);
    const route_base = types.addr.ai_strategic_route_table +% 1 *% 0xC00;
    var nat_scr: [20]u8 = undefined;
    var int_scr: [20]u8 = undefined;

    const setupDropoffScene = struct {
        fn run(ws_a: u32, unit_l: u32, rb: u32, cargo_utype: u8, cargo_role: u8, lander_act: u8, tile_2_2: u8, tile_2_2_owner: u8) u32 {
            fillMap(ws_a, 0x07);
            for (0..0xC00) |off| rt.bus_write8(rb +% @as(u32, @intCast(off)), 0xFF);
            // Populate route groups 0, 1, 2: slot 0 -> entry 0 -> (2, 2)
            for (0..3) |g| {
                const gu: u32 = @intCast(g);
                rt.bus_write8(rb +% (gu << 5) +% 0, 0);
                rt.bus_write8(rb +% gu *% 0x3E0 +% 0x60 +% 0, 2);
                rt.bus_write8(rb +% gu *% 0x3E0 +% 0x60 +% 1, 2);
            }

            const u_ldr = writeUnitFull(unit_l, 1, 0x17, 0, 5, 2, 100, 99, 0, 2, 0, 0x40);
            rt.bus_write8(u_ldr +% 0xB, lander_act);
            const u_cgo = writeUnitFull(unit_l, 2, cargo_utype, 8, 5, 2, 100, 99, 0, 0, 0, 0);
            rt.bus_write8(u_cgo +% 0xB, cargo_role);

            setTile(ws_a, 2, 2, tile_2_2, tile_2_2_owner, 0, 0, 0);
            setTile(ws_a, 3, 2, 0x01, 0, 0, 0, 0);
            setTile(ws_a, 4, 2, 0x0D, 0, 0, 0, 0); // Shoal
            setTile(ws_a, 5, 2, 0x07, 0, 1, 0, 0);

            rt.bus_write32(types.addr.active_unit_ptr, u_ldr);
            rt.bus_write8(types.addr.selected_unit_idx, 1);
            rt.bus_write16(types.addr.unit_move_origin, 5);
            rt.bus_write16(types.addr.unit_move_origin +% 2, 2);
            rt.bus_write32(types.addr.ai_prod_denom_5104, cargo_utype);
            return u_ldr;
        }
    }.run;

    // 1. planLanderDropoffTerrain8 (0x08061EA8)
    {
        // (a) Found unallied HQ (0x08) at (2,2) -> marks Shoal (4,2) & calls planCargoUnloadAction
        _ = setupDropoffScene(ws, unit_list, route_base, 1, 0, 1, 0x08, 0x40);
        ai.scoring.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_dropoff_layer_off, 0);
        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2222_1111);
        try std.testing.expect(ai_turn.planLanderDropoffTerrain8Native());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);
        const r2 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 2));
        const nat_drop = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_dropoff_layer_off, @as(u32, r2) +% 4));

        _ = setupDropoffScene(ws, unit_list, route_base, 1, 0, 1, 0x08, 0x40);
        ai.scoring.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_dropoff_layer_off, 0);
        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2222_1111);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08061EA8, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
        try std.testing.expectEqual(rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_dropoff_layer_off, @as(u32, r2) +% 4)), nat_drop);

        // (b) No unallied terrain-8 -> pickBestCoverStopTileAndWait
        _ = setupDropoffScene(ws, unit_list, route_base, 1, 0, 1, 0x0A, 0x40);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(ai_turn.planLanderDropoffTerrain8Native());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08061EA8, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 2. planLanderDropoffReinforceArmed (0x08061FA4)
    {
        // (a) Allied Infantry in route -> allied_role2_armed(0) < allied_inf(1) -> marks Shoal & unloads
        _ = setupDropoffScene(ws, unit_list, route_base, 6, 0, 1, 0x01, 0);
        _ = writeUnitFull(unit_list, 3, 1, 0, 3, 2, 100, 99, 0, 0, 0, 0); // allied Infantry -> armed(0) < inf(1)
        setTile(ws, 3, 2, 0x01, 0, 3, 0, 0);
        ai.scoring.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_dropoff_layer_off, 0);
        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2222_2222);
        try std.testing.expect(ai_turn.planLanderDropoffReinforceArmedNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        _ = setupDropoffScene(ws, unit_list, route_base, 6, 0, 1, 0x01, 0);
        _ = writeUnitFull(unit_list, 3, 1, 0, 3, 2, 100, 99, 0, 0, 0, 0);
        setTile(ws, 3, 2, 0x01, 0, 3, 0, 0);
        ai.scoring.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_dropoff_layer_off, 0);
        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2222_2222);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08061FA4, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // (b) Empty route -> planTransportPickupOrApproach returns false
        _ = setupDropoffScene(ws, unit_list, route_base, 6, 0, 1, 0x01, 0);
        for (0..0xC00) |off| rt.bus_write8(route_base +% @as(u32, @intCast(off)), 0xFF);
        try std.testing.expect(!ai_turn.planLanderDropoffReinforceArmedNative());
    }

    // 3. planLanderDropoffAntiArmor (0x080621D0)
    {
        // (a) No enemy role 2 -> returns false
        _ = setupDropoffScene(ws, unit_list, route_base, 6, 0, 1, 0x01, 0);
        ai.scoring.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_dropoff_layer_off, 0);
        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        try std.testing.expect(!ai_turn.planLanderDropoffAntiArmorNative());
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        _ = oracle.runInterp(0x080621D0, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(@as(u8, 0xCC), rt.bus_read8(types.addr.ai_scratch_50f0));

        // (b) Enemy role2 Tank at (3,2) -> marks Shoal & calls planCargoUnloadAction
        _ = setupDropoffScene(ws, unit_list, route_base, 6, 0, 1, 0x01, 0);
        _ = writeUnitFull(unit_list, 65, 6, 0, 3, 2, 100, 70, 9, 0, 0, 0);
        setTile(ws, 3, 2, 0x01, 0, 65, 0, 0);
        ai.scoring.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_dropoff_layer_off, 0);
        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2222_3333);
        try std.testing.expect(ai_turn.planLanderDropoffAntiArmorNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        _ = setupDropoffScene(ws, unit_list, route_base, 6, 0, 1, 0x01, 0);
        _ = writeUnitFull(unit_list, 65, 6, 0, 3, 2, 100, 70, 9, 0, 0, 0);
        setTile(ws, 3, 2, 0x01, 0, 65, 0, 0);
        ai.scoring.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_dropoff_layer_off, 0);
        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2222_3333);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080621D0, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 4. planLanderDropoffCapture (0x080622F4)
    {
        // (a) Empty route -> returns false
        _ = setupDropoffScene(ws, unit_list, route_base, 1, 0, 1, 0x01, 0);
        for (0..0xC00) |off| rt.bus_write8(route_base +% @as(u32, @intCast(off)), 0xFF);
        try std.testing.expect(!ai_turn.planLanderDropoffCaptureNative());

        // (b) Unallied city at (2,2) -> marks Shoal & commits unload
        _ = setupDropoffScene(ws, unit_list, route_base, 1, 0, 1, 0x0A, 0x40);
        ai.scoring.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_dropoff_layer_off, 0);
        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2222_4444);
        try std.testing.expect(ai_turn.planLanderDropoffCaptureNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        _ = setupDropoffScene(ws, unit_list, route_base, 1, 0, 1, 0x0A, 0x40);
        ai.scoring.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_dropoff_layer_off, 0);
        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2222_4444);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x080622F4, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 5. planLanderDropoffArtillery (0x08062418)
    {
        _ = setupDropoffScene(ws, unit_list, route_base, 9, 0, 1, 0x01, 0);
        _ = writeUnitFull(unit_list, 3, 6, 0, 3, 2, 100, 70, 9, 0, 0, 1); // active unit with role_flags & 1 != 0
        setTile(ws, 3, 2, 0x01, 0, 3, 0, 0);
        ai.scoring.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_dropoff_layer_off, 0);
        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2222_5555);
        try std.testing.expect(ai_turn.planLanderDropoffArtilleryNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        _ = setupDropoffScene(ws, unit_list, route_base, 9, 0, 1, 0x01, 0);
        _ = writeUnitFull(unit_list, 3, 6, 0, 3, 2, 100, 70, 9, 0, 0, 1);
        setTile(ws, 3, 2, 0x01, 0, 3, 0, 0);
        ai.scoring.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_dropoff_layer_off, 0);
        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2222_5555);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08062418, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);
    }

    // 6. planLoadedLanderCargoDropoff (0x08062524)
    {
        // (a) lander_act = 9 (clamped to 1), cargo_role = 8 -> capture dropoff
        const u_ldr = setupDropoffScene(ws, unit_list, route_base, 6, 8, 9, 0x0A, 0x40);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2222_6666);
        try std.testing.expect(ai_turn.planLoadedLanderCargoDropoffNative());
        const nat_act = rt.bus_read8(u_ldr +% 0xB);
        const nat_denom = rt.bus_read32(types.addr.ai_prod_denom_5104);
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        _ = setupDropoffScene(ws, unit_list, route_base, 6, 8, 9, 0x0A, 0x40);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2222_6666);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08062524, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqual(@as(u8, 1), nat_act);
        try std.testing.expectEqual(rt.bus_read8(u_ldr +% 0xB), nat_act);
        try std.testing.expectEqual(rt.bus_read32(types.addr.ai_prod_denom_5104), nat_denom);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // (b) cargo_role = 0, unit_type = 1 -> lut[1] = 8 -> 0x080622F4 capture dropoff
        _ = setupDropoffScene(ws, unit_list, route_base, 1, 0, 1, 0x0A, 0x40);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2222_6667);
        try std.testing.expect(ai_turn.planLoadedLanderCargoDropoffNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        _ = setupDropoffScene(ws, unit_list, route_base, 1, 0, 1, 0x0A, 0x40);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2222_6667);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08062524, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // (c) cargo_role = 0, unit_type = 9 -> lut[9] = 9 -> 0x08062418 artillery dropoff
        _ = setupDropoffScene(ws, unit_list, route_base, 9, 0, 1, 0x01, 0);
        _ = writeUnitFull(unit_list, 3, 6, 0, 3, 2, 100, 70, 9, 0, 0, 1);
        setTile(ws, 3, 2, 0x01, 0, 3, 0, 0);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2222_6668);
        try std.testing.expect(ai_turn.planLoadedLanderCargoDropoffNative());
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);

        _ = setupDropoffScene(ws, unit_list, route_base, 9, 0, 1, 0x01, 0);
        _ = writeUnitFull(unit_list, 3, 6, 0, 3, 2, 100, 70, 9, 0, 0, 1);
        setTile(ws, 3, 2, 0x01, 0, 3, 0, 0);
        seedAiJmpBuf();
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        rt.bus_write32(types.addr.rng_seed, 0x2222_6668);
        try std.testing.expectEqual(@as(u32, 1), oracle.runInterp(0x08062524, .{ 0, 0, 0, 0 }));
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // (d) cargo_role = 0, unit_type = 6 -> lut[6] = 0 -> 0x08061EA4 no-op -> returns false
        _ = setupDropoffScene(ws, unit_list, route_base, 6, 0, 1, 0x0A, 0x40);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        try std.testing.expect(!ai_turn.planLoadedLanderCargoDropoffNative());
        try std.testing.expectEqual(@as(u32, 6), rt.bus_read32(types.addr.ai_prod_denom_5104));
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        seedAiJmpBuf();
        _ = oracle.runInterp(0x08062524, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(@as(u8, 0xCC), rt.bus_read8(types.addr.ai_scratch_50f0));
    }
}

test "oracle 9H.17: processAiUnitQueue, waitForFrameInputMask and renderAiDebugOverlay match interpreter" {
    const env = setupAiTurnOracleEnv();
    const ws = env.ws;
    const unit_list = env.unit_list;
    const scratch_sentinel: [20]u8 = @splat(0xCC);
    var nat_scr: [20]u8 = undefined;
    var int_scr: [20]u8 = undefined;

    // 1. processAiUnitQueue (0x080642C8)
    {
        // Case 1: ai_turn_flag_48c4 = 1 -> early return
        rt.bus_write8(types.addr.ai_turn_flag_48c4, 1);
        rt.bus_write16(types.addr.ai_state_51b0, 2);
        rt.bus_write8(types.addr.ai_unit_queue_buf, 0);
        rt.bus_write32(types.addr.ai_unit_queue_cursor, types.addr.ai_unit_queue_buf);
        ai_turn.processAiUnitQueueNative();
        try std.testing.expectEqual(@as(u16, 2), rt.bus_read16(types.addr.ai_state_51b0));
        _ = oracle.runInterp(0x080642C8, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(@as(u16, 2), rt.bus_read16(types.addr.ai_state_51b0));
        rt.bus_write8(types.addr.ai_turn_flag_48c4, 0);

        // Case 2: cursor[0] == 0 -> ai_state_51b0 = 1
        rt.bus_write16(types.addr.ai_state_51b0, 2);
        rt.bus_write8(types.addr.ai_unit_queue_buf, 0);
        rt.bus_write32(types.addr.ai_unit_queue_cursor, types.addr.ai_unit_queue_buf);
        ai_turn.processAiUnitQueueNative();
        try std.testing.expectEqual(@as(u16, 1), rt.bus_read16(types.addr.ai_state_51b0));
        rt.bus_write16(types.addr.ai_state_51b0, 2);
        _ = oracle.runInterp(0x080642C8, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(@as(u16, 1), rt.bus_read16(types.addr.ai_state_51b0));

        // Case 3: cursor[0] == 0x40 with 0x0806490D (CO power check not ready)
        const u_slot1 = writeUnitFull(unit_list, 1, 1, 0x04, 2, 2, 100, 99, 0, 0, 0, 0);
        rt.bus_write32(types.addr.active_unit_ptr, u_slot1);
        rt.bus_write8(types.addr.ai_unit_queue_buf, 0x40);
        rt.bus_write8(types.addr.ai_unit_queue_buf +% 1, 0);
        rt.bus_write32(types.addr.ai_unit_queue_cursor, types.addr.ai_unit_queue_buf);
        rt.bus_write32(types.addr.ai_phase_handler_ptr, 0x0806_490D);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 0x13, 1);
        rt.bus_write16(types.addr.ai_state_51b0, 2);
        ai_turn.processAiUnitQueueNative();
        const nat_cur3 = rt.bus_read32(types.addr.ai_unit_queue_cursor);
        const nat_st3 = rt.bus_read8(u_slot1 +% 1);
        const nat_s13 = rt.bus_read8(types.addr.ai_scratch_50f0 +% 0x13);

        rt.bus_write8(u_slot1 +% 1, 0x04);
        rt.bus_write32(types.addr.ai_unit_queue_cursor, types.addr.ai_unit_queue_buf);
        rt.bus_write8(types.addr.ai_scratch_50f0 +% 0x13, 1);
        _ = oracle.runInterp(0x080642C8, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(rt.bus_read32(types.addr.ai_unit_queue_cursor), nat_cur3);
        try std.testing.expectEqual(rt.bus_read8(u_slot1 +% 1), nat_st3);
        try std.testing.expectEqual(rt.bus_read8(types.addr.ai_scratch_50f0 +% 0x13), nat_s13);
        try std.testing.expectEqual(@as(u8, 0), nat_st3 & 0x04);

        // Case 4: already acted unit (status & 1 != 0) -> cursor advances, no planning
        _ = writeUnitFull(unit_list, 1, 1, 0x01, 2, 2, 100, 99, 0, 0, 0, 0);
        rt.bus_write8(types.addr.ai_unit_queue_buf, 1);
        rt.bus_write8(types.addr.ai_unit_queue_buf +% 1, 0);
        rt.bus_write32(types.addr.ai_unit_queue_cursor, types.addr.ai_unit_queue_buf);
        rt.bus_write32(types.addr.rng_seed, 0x3333_4444);
        ai_turn.processAiUnitQueueNative();
        try std.testing.expectEqual(types.addr.ai_unit_queue_buf +% 1, rt.bus_read32(types.addr.ai_unit_queue_cursor));
        try std.testing.expectEqual(@as(u32, 0x3333_4444), rt.bus_read32(types.addr.rng_seed));

        rt.bus_write32(types.addr.ai_unit_queue_cursor, types.addr.ai_unit_queue_buf);
        _ = oracle.runInterp(0x080642C8, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(types.addr.ai_unit_queue_buf +% 1, rt.bus_read32(types.addr.ai_unit_queue_cursor));
        try std.testing.expectEqual(@as(u32, 0x3333_4444), rt.bus_read32(types.addr.rng_seed));

        // Case 5: unit commits capture action (0x080646B1) -> ai_state_51b0 = 3, cursor incremented
        fillMap(ws, 0x01);
        _ = writeUnitFull(unit_list, 1, 1, 0, 2, 2, 100, 99, 0, 0, 0, 0);
        setTile(ws, 2, 2, 0x0A, 0x40, 1, 0, 0x7F);
        rt.bus_write8(types.addr.ai_unit_queue_buf, 1);
        rt.bus_write8(types.addr.ai_unit_queue_buf +% 1, 0);
        rt.bus_write32(types.addr.ai_unit_queue_cursor, types.addr.ai_unit_queue_buf);
        rt.bus_write32(types.addr.ai_phase_handler_ptr, 0x0806_46B1);
        rt.bus_write16(types.addr.ai_state_51b0, 2);
        rt.bus_write32(types.addr.rng_seed, 0x5555_6666);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        ai_turn.processAiUnitQueueNative();
        oracle.readBytes(types.addr.ai_scratch_50f0, &nat_scr);
        const nat_rng5 = rt.bus_read32(types.addr.rng_seed);
        const nat_fa5 = rt.bus_read8(u_slot1 +% 0x0A);
        const nat_st5 = rt.bus_read16(types.addr.ai_state_51b0);
        const nat_cur5 = rt.bus_read32(types.addr.ai_unit_queue_cursor);

        fillMap(ws, 0x01);
        _ = writeUnitFull(unit_list, 1, 1, 0, 2, 2, 100, 99, 0, 0, 0, 0);
        setTile(ws, 2, 2, 0x0A, 0x40, 1, 0, 0x7F);
        rt.bus_write32(types.addr.ai_unit_queue_cursor, types.addr.ai_unit_queue_buf);
        rt.bus_write16(types.addr.ai_state_51b0, 2);
        rt.bus_write32(types.addr.rng_seed, 0x5555_6666);
        oracle.writeBytes(types.addr.ai_scratch_50f0, &scratch_sentinel);
        _ = oracle.runInterp(0x080642C8, .{ 0, 0, 0, 0 });
        oracle.readBytes(types.addr.ai_scratch_50f0, &int_scr);
        try std.testing.expectEqual(@as(u16, 3), nat_st5);
        try std.testing.expectEqual(rt.bus_read16(types.addr.ai_state_51b0), nat_st5);
        try std.testing.expectEqual(rt.bus_read32(types.addr.ai_unit_queue_cursor), nat_cur5);
        try std.testing.expectEqual(rt.bus_read32(types.addr.rng_seed), nat_rng5);
        try std.testing.expectEqual(rt.bus_read8(u_slot1 +% 0x0A), nat_fa5);
        try std.testing.expectEqualSlices(u8, &int_scr, &nat_scr);

        // Case 6: unit performs NO action (0x080648A9, active_flag = 0, no enemies/props) -> unit_layer restored, status &= ~4
        fillMap(ws, 0x01);
        _ = writeUnitFull(unit_list, 1, 6, 0, 2, 2, 100, 70, 9, 0, 0, 0);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        rt.bus_write8(env.e1 +% @offsetOf(types.UnitEntity, "active_flag"), 0);
        rt.bus_write8(env.max_loss_slot +% 0, 0);
        rt.bus_write8(types.addr.ai_unit_queue_buf, 1);
        rt.bus_write8(types.addr.ai_unit_queue_buf +% 1, 0);
        rt.bus_write32(types.addr.ai_unit_queue_cursor, types.addr.ai_unit_queue_buf);
        rt.bus_write32(types.addr.ai_phase_handler_ptr, 0x0806_48A9);
        rt.bus_write16(types.addr.ai_state_51b0, 2);
        rt.bus_write32(types.addr.rng_seed, 0x7777_8888);
        ai_turn.processAiUnitQueueNative();
        const r2 = rt.bus_read16(types.MapWorkspace.rowEntryAddr(ws, 2));
        const nat_ul6 = rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, @as(u32, r2) +% 2));
        const nat_us6 = rt.bus_read8(u_slot1 +% 1);
        const nat_cur6 = rt.bus_read32(types.addr.ai_unit_queue_cursor);
        const nat_st6 = rt.bus_read16(types.addr.ai_state_51b0);

        fillMap(ws, 0x01);
        _ = writeUnitFull(unit_list, 1, 6, 0, 2, 2, 100, 70, 9, 0, 0, 0);
        setTile(ws, 2, 2, 0x01, 0, 1, 0, 0x7F);
        rt.bus_write32(types.addr.ai_unit_queue_cursor, types.addr.ai_unit_queue_buf);
        rt.bus_write16(types.addr.ai_state_51b0, 2);
        rt.bus_write32(types.addr.rng_seed, 0x7777_8888);
        _ = oracle.runInterp(0x080642C8, .{ 0, 0, 0, 0 });
        try std.testing.expectEqual(@as(u8, 1), nat_ul6);
        try std.testing.expectEqual(rt.bus_read8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, @as(u32, r2) +% 2)), nat_ul6);
        try std.testing.expectEqual(rt.bus_read8(u_slot1 +% 1), nat_us6);
        try std.testing.expectEqual(rt.bus_read32(types.addr.ai_unit_queue_cursor), nat_cur6);
        try std.testing.expectEqual(rt.bus_read16(types.addr.ai_state_51b0), nat_st6);
    }

    // 2. waitForFrameInputMask (0x080631F0)
    {
        rt.bus_write16(types.addr.frame_input_state +% 0x54, 0x0008);
        rt.bus_write16(types.addr.frame_input_state +% 0x50, 0x0004);
        rt.bus_write16(types.addr.frame_input_shadow_a, 0);
        rt.bus_write16(types.addr.frame_input_shadow_b, 0);
        ai_turn.waitForFrameInputMaskNative(@truncate(@as(u32, 0x0001_0008)));
        const nat_sa = rt.bus_read16(types.addr.frame_input_shadow_a);
        const nat_sb = rt.bus_read16(types.addr.frame_input_shadow_b);

        rt.bus_write16(types.addr.frame_input_shadow_a, 0);
        rt.bus_write16(types.addr.frame_input_shadow_b, 0);
        _ = oracle.runInterp(0x080631F0, .{ 0x0001_0008, 0, 0, 0 });
        try std.testing.expectEqual(@as(u16, 0x0008), nat_sa);
        try std.testing.expectEqual(@as(u16, 0x0004), nat_sb);
        try std.testing.expectEqual(rt.bus_read16(types.addr.frame_input_shadow_a), nat_sa);
        try std.testing.expectEqual(rt.bus_read16(types.addr.frame_input_shadow_b), nat_sb);
    }

    // 3. renderAiDebugOverlay (0x0806818C)
    {
        var nat_oam: [1024]u8 = undefined;
        var int_oam: [1024]u8 = undefined;

        // (a) Tank (unit_type = 6), negative ai_state_51b0 = -1
        const u_tank = writeUnitFull(unit_list, 1, 6, 0, 2, 2, 100, 70, 9, 0, 0, 0);
        rt.bus_write8(u_tank +% 0xB, 3);
        rt.bus_write32(types.addr.active_unit_ptr, u_tank);
        rt.bus_write8(types.addr.selected_unit_idx, 17);
        rt.bus_write16(types.addr.ai_state_51b0, 0xFFFF);
        rt.bus_write32(types.addr.ai_co_power_counter, 12);
        rt.bus_write16(types.addr.oam_debug_count_2f60, 0);
        for (0..1024) |i| rt.bus_write8(types.addr.oam_attr_table +% @as(u32, @intCast(i)), 0);
        ai_turn.renderAiDebugOverlayNative();
        const nat_cnt_a = rt.bus_read16(types.addr.oam_debug_count_2f60);
        oracle.readBytes(types.addr.oam_attr_table, &nat_oam);

        rt.bus_write16(types.addr.oam_debug_count_2f60, 0);
        for (0..1024) |i| rt.bus_write8(types.addr.oam_attr_table +% @as(u32, @intCast(i)), 0);
        _ = oracle.runInterp(0x0806818C, .{ 0, 0, 0, 0 });
        oracle.readBytes(types.addr.oam_attr_table, &int_oam);
        try std.testing.expectEqual(rt.bus_read16(types.addr.oam_debug_count_2f60), nat_cnt_a);
        try std.testing.expectEqualSlices(u8, &int_oam, &nat_oam);

        // (b) Lander (unit_type = 0x17) with cargo unit 2 (action_state = 7)
        const u_ldr = writeUnitFull(unit_list, 1, 0x17, 0, 5, 2, 100, 99, 0, 2, 0, 0x40);
        rt.bus_write8(u_ldr +% 0xB, 4);
        const u_cgo = writeUnitFull(unit_list, 2, 1, 8, 5, 2, 100, 99, 0, 0, 0, 0);
        rt.bus_write8(u_cgo +% 0xB, 7);
        rt.bus_write32(types.addr.active_unit_ptr, u_ldr);
        rt.bus_write16(types.addr.ai_state_51b0, 2);
        rt.bus_write32(types.addr.ai_co_power_counter, 5);
        rt.bus_write16(types.addr.oam_debug_count_2f60, 0);
        for (0..1024) |i| rt.bus_write8(types.addr.oam_attr_table +% @as(u32, @intCast(i)), 0);
        ai_turn.renderAiDebugOverlayNative();
        const nat_cnt_b = rt.bus_read16(types.addr.oam_debug_count_2f60);
        oracle.readBytes(types.addr.oam_attr_table, &nat_oam);

        rt.bus_write16(types.addr.oam_debug_count_2f60, 0);
        for (0..1024) |i| rt.bus_write8(types.addr.oam_attr_table +% @as(u32, @intCast(i)), 0);
        _ = oracle.runInterp(0x0806818C, .{ 0, 0, 0, 0 });
        oracle.readBytes(types.addr.oam_attr_table, &int_oam);
        try std.testing.expectEqual(rt.bus_read16(types.addr.oam_debug_count_2f60), nat_cnt_b);
        try std.testing.expectEqualSlices(u8, &int_oam, &nat_oam);
    }
}
