//! Differential oracle tests for lifted AI action planners (Phases 9H.15+).

const std = @import("std");
const rt = @import("runtime");
const game = @import("game");
const oracle = @import("oracle_test.zig");

const types = game.types;
const ai = game.ai;
const ai_actions = game.ai_actions;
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
