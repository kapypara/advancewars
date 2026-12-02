//! Lifted Tactical AI core action-dispatch and unit-action planners (Phase 9H.15+).

const std = @import("std");
const rt = @import("runtime");
const abi = @import("abi.zig");
const ai = @import("ai.zig");
const hal = @import("hal.zig");
const map = @import("map.zig");
const math = @import("math.zig");
const mem = @import("mem.zig");
const pathfinding = @import("pathfinding.zig");
const types = @import("types.zig");

/// Execute `ai.commitAiUnitActionNative` and return `true` (ROM `commitAiUnitAction` always exits via `longjmp`).
fn commitAiActionRunsLongjmp(dest_x: u16, dest_y: u16, action_id: u8, param_a: u8, param_b: u8) bool {
    ai.commitAiUnitActionNative(dest_x, dest_y, action_id, param_a, param_b);
    return true;
}

fn finishAbiLongjmpOrReturn(fetches_count: u32, did_longjmp: bool) void {
    if (comptime !hal.config.is_native) abi.fetches(fetches_count);
    if (did_longjmp) {
        ai.aiLongjmp(types.addr.ai_jmp_buf, 1);
    } else {
        abi.retLr();
    }
}

fn adjustActiveUnitCargoCount(delta: i8) void {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const flags = mem.readU8(active_unit +% 9);
    const count: i32 = @as(i32, flags >> 6) + @as(i32, delta);
    const next_bits: u8 = @truncate(@as(u32, @bitCast(count)) << 6);
    mem.writeU8(active_unit +% 9, (flags & 0x3F) | next_bits);
}

/// Zero the 1024-halfword AI map overlay buffer at `addr.ai_map_overlay_buf` (`0x08068164`).
pub fn clearAiMapOverlayBufferNative() void {
    var i: u32 = 0;
    while (i <= 0x3FF) : (i += 1) {
        mem.writeU16(types.addr.ai_map_overlay_buf +% (i << 1), 0);
    }
}

/// Clear AI map overlay buffer from GBA ABI (`0x08068164`).
pub fn clearAiMapOverlayBuffer() callconv(.c) void {
    if (!abi.enter(0x08068164)) return;
    if (comptime !hal.config.is_native) abi.fetches(12);
    clearAiMapOverlayBufferNative();
    abi.retLr();
}

/// Approach `(tx, ty)` via the lowest-threat reachable stop tile, falling back to retreat/cover; always `longjmp`s (`0x08060078`).
pub fn moveToLowestThreatReachableTileNative(tx: u16, ty: u16) bool {
    const ws = mem.cameraStateAddr();
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_target_dist_layer_off);

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeReachableTilesNative(@truncate(tx), @truncate(ty), mem.readU8(active_unit), 0x78, 0);

    const max_loss_ptr = mem.readU32(types.addr.ai_max_counter_loss_ptr);
    const max_loss = mem.readU8(max_loss_ptr +% 1);
    const hp_mod: u8 = @truncate(mem.readU8(active_unit +% 0x0A) % 100);
    var threat_mask: u32 = 0;
    if (max_loss >= hp_mod) {
        ai.rebuildAiEnemyDangerMapNative();
        threat_mask = mem.readU8(types.UnitStats.entryAddr(mem.readU8(active_unit)) +% types.UnitStats.threat_mask_off);
    }

    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
    pathfinding.computeUnitReachableTilesNative(active_unit);

    var best_score: i16 = if (mem.readU8(max_loss_ptr +% 1) == 0x64) 0x7FFF else blk: {
        const ux = mem.readU8(active_unit +% 2);
        const uy = mem.readU8(active_unit +% 3);
        const ucell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, uy))) +% ux;
        break :blk @as(i16, mem.readI8(ws +% types.MapWorkspace.ai_target_dist_layer_off +% ucell));
    };

    var best_x: i16 = -1;
    var best_y: i16 = 0;
    const map_w: usize = @intCast(mem.readU16(ws));
    const map_h: usize = @intCast(mem.readU16(ws +% 2));
    const move_dom = mem.readU8(types.UnitStats.entryAddr(mem.readU8(active_unit)) +% types.UnitStats.move_domain_off);

    for (0..map_h) |yi| {
        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(yi)) << 2));
        const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
        for (0..map_w) |xi| {
            if (mem.readI8(reach_row +% @as(u32, @intCast(xi))) < 0) continue;
            const cell = row_off +% @as(u32, @intCast(xi));
            const tile_dist: i32 = @intCast(mem.readU8(ws +% types.MapWorkspace.ai_target_dist_layer_off +% cell));
            if (tile_dist > best_score) continue;
            if ((threat_mask & mem.readU8(ws +% types.MapWorkspace.ai_threat_layer_off +% cell)) != 0) continue;
            if (ai.canActiveUnitStopOnTileNative(@intCast(xi), @intCast(yi)) == 0) continue;
            if (move_dom != 0x20) {
                const tid = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F;
                if (tid == 0x0B) continue;
            }
            best_score = @intCast(mem.readI8(ws +% types.MapWorkspace.ai_target_dist_layer_off +% cell));
            best_x = @intCast(xi);
            best_y = @intCast(yi);
        }
    }

    if (best_x >= 0) {
        if (commitAiActionRunsLongjmp(@bitCast(best_x), @bitCast(best_y), 2, 0, 0)) {
            return true;
        }
    }

    if ((mem.readU8(types.addr.ai_flags_5008) & 2) != 0) {
        const cur_hp_mod: u8 = @truncate(mem.readU8(mem.readU32(types.addr.active_unit_ptr) +% 0x0A) % 100);
        if (mem.readU8(mem.readU32(types.addr.ai_max_counter_loss_ptr) +% 1) > cur_hp_mod) {
            if (ai.retreatFromDangerOrPickCoverNative()) return true;
        }
    }
    ai.pickBestCoverStopTileAndWaitNative();
    return true;
}

/// Approach target tile from GBA ABI `r0 = target_ptr`, exiting via `longjmp` (`0x08060078`).
pub fn moveToLowestThreatReachableTile() callconv(.c) void {
    if (!abi.enter(0x08060078)) return;
    const tx = mem.readU16(rt.r[0]);
    const ty = mem.readU16(rt.r[0] +% 2);
    const did_lj = moveToLowestThreatReachableTileNative(tx, ty);
    finishAbiLongjmpOrReturn(28, did_lj);
}

/// Evaluate attack candidates and commit the highest-scoring attack, returning `true` if `longjmp` occurred (`0x08065300`).
pub fn selectAndCommitBestAiAttackNative() bool {
    ai.rebuildAiEnemyDangerMapNative();
    const is_indirect = ai.buildActiveUnitAttackableGridNative();
    if (ai.collectAiAttackCandidatesNative(is_indirect) == 0) return false;
    const cand = ai.selectBestAiAttackCandidateNative();
    if (cand == 0) return false;
    const dx = mem.readU16(cand +% 4);
    const dy = mem.readU16(cand +% 6);
    const target_idx = mem.readU8(cand +% 0);
    return commitAiActionRunsLongjmp(dx, dy, 4, target_idx, 0);
}

/// Select and commit best AI attack from GBA ABI (`0x08065300`).
pub fn selectAndCommitBestAiAttack() callconv(.c) void {
    if (!abi.enter(0x08065300)) return;
    const did_lj = selectAndCommitBestAiAttackNative();
    finishAbiLongjmpOrReturn(20, did_lj);
}

/// Merge active unit into a reachable same-type friendly unit (`combined_hp <= 100`, uncargoed), preferring highest combined HP (`0x08065608`).
pub fn mergeActiveUnitWithAlliedUnitNative() bool {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const active_hp: i32 = @intCast(mem.readU8(active_unit +% 4) & 0x7F);
    if (active_hp > 50) return false;

    pathfinding.computeUnitReachableTilesNative(active_unit);

    const active_type = mem.readU8(active_unit);
    const active_cargo_sum = @as(u32, mem.readU8(active_unit +% 7));
    const unit_base: u32 = mem.readU16(types.addr.active_army_unit_base);
    const unit_list = mem.readU32(types.addr.unit_list_ptr);

    var best_cand_hp: i32 = 0;
    var best_x: i32 = -1;
    var best_y: i32 = 0;

    var i: u32 = 0;
    while (i < 0x40) : (i += 1) {
        const idx = unit_base +% i;
        const cand = unit_list +% idx *% @as(u32, types.unit_record_stride);
        if (mem.readU8(cand) != active_type) continue;
        const cand_hp: i32 = @intCast(mem.readU8(cand +% 4) & 0x7F);
        if (active_hp + cand_hp > 100) continue;
        if (@as(u32, mem.readU8(cand +% 7)) + active_cargo_sum != 0) continue;
        if (cand == active_unit) continue;
        if ((mem.readU8(cand +% 1) & 0x08) != 0) continue;
        if (cand_hp <= best_cand_hp) continue;

        const cx = mem.readU8(cand +% 2);
        const cy = mem.readU8(cand +% 3);
        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, cy) << 2));
        if (mem.readI8(reach_row +% @as(u32, cx)) <= 0) continue;

        best_x = @intCast(cx);
        best_y = @intCast(cy);
        best_cand_hp = cand_hp;
    }

    if (best_x == -1) return false;

    mem.writeU8(active_unit +% 9, mem.readU8(active_unit +% 9) & ~@as(u8, 0x07));
    return commitAiActionRunsLongjmp(@intCast(best_x), @intCast(best_y), 9, 0, 0);
}

/// Merge active unit with an allied unit from GBA ABI (`0x08065608`).
pub fn mergeActiveUnitWithAlliedUnit() callconv(.c) void {
    if (!abi.enter(0x08065608)) return;
    const did_lj = mergeActiveUnitWithAlliedUnitNative();
    finishAbiLongjmpOrReturn(24, did_lj);
}

/// Move active unit toward nearest friendly repair facility (ignoring threat on pass 0, zero threat on pass 1) (`0x08065338`).
pub fn moveActiveUnitToFriendlyRepairNative() bool {
    const max_loss_ptr = mem.readU32(types.addr.ai_max_counter_loss_ptr);
    const saved_loss = mem.readU8(max_loss_ptr +% 1);
    const node_list = mem.readU32(types.addr.ai_node_list_ptr);
    const ws = mem.cameraStateAddr();
    const active_unit = mem.readU32(types.addr.active_unit_ptr);

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const out_ptr = rt.r[13];

    mem.writeU8(max_loss_ptr +% 1, 0x64);
    var iter: i32 = 0;
    while (iter <= 1) : (iter += 1) {
        pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
        pathfinding.computeReachableTilesNative(mem.readU8(active_unit +% 2), mem.readU8(active_unit +% 3), mem.readU8(active_unit), 0x78, 1);
        ai.collectReachableFriendlyRepairFacilitiesNative(node_list);
        mem.writeU16(out_ptr, 0x270F);
        _ = ai.popLowestScoreTileIntoOutNative(node_list, out_ptr);
        const px = mem.readU16(out_ptr);
        if (px == 0x270F) {
            mem.writeU8(max_loss_ptr +% 1, saved_loss);
            return false;
        }
        const py = mem.readU16(out_ptr +% 2);
        mem.writeU8(max_loss_ptr +% 1, saved_loss);

        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, py) << 2));
        const cost: i32 = mem.readI8(reach_row +% px);
        const move_range: i32 = @intCast(ai.getUnitEffectiveMoveRangeNative(active_unit));
        if (cost <= move_range) {
            if (commitAiActionRunsLongjmp(px, py, 2, 0, 0)) {
                return true;
            }
        } else {
            return moveToLowestThreatReachableTileNative(px, py);
        }
        mem.writeU8(max_loss_ptr +% 1, 0);
    }
    mem.writeU8(max_loss_ptr +% 1, saved_loss);
    return false;
}

/// Move active unit toward friendly repair facility from GBA ABI (`0x08065338`).
pub fn moveActiveUnitToFriendlyRepair() callconv(.c) void {
    if (!abi.enter(0x08065338)) return;
    const did_lj = moveActiveUnitToFriendlyRepairNative();
    finishAbiLongjmpOrReturn(24, did_lj);
}

/// Load onto reachable supply/carrier unit or approach friendly repair/carrier tile (`0x08065438`).
pub fn loadOrApproachSupplyOrRepairNative() bool {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    var node_list = mem.readU32(types.addr.ai_node_list_ptr);
    pathfinding.computeUnitReachableTilesNative(active_unit);
    pathfinding.expandReachableFrontierNative(0x79);
    ai.collectReachableSupplyUnitsNative(node_list);

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const out_ptr = rt.r[13];
    const ws = mem.cameraStateAddr();
    const unit_list = mem.readU32(types.addr.unit_list_ptr);

    var attempt: i32 = 1;
    while (attempt >= 0) {
        mem.writeU16(out_ptr, 0x270F);
        _ = ai.popLowestScoreTileIntoOutNative(node_list, out_ptr);
        const px = mem.readU16(out_ptr);
        if (px == 0x270F) {
            pathfinding.computeReachableTilesNative(mem.readU8(active_unit +% 2), mem.readU8(active_unit +% 3), mem.readU8(active_unit), 0x78, 1);
            node_list = mem.readU32(types.addr.ai_node_list_ptr);
            ai.collectReachableFriendlyRepairOrCarrierTilesNative(node_list);
            attempt -%= 1;
            continue;
        }
        const py = mem.readU16(out_ptr +% 2);
        const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, py));
        const uid = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, row_off +% px));
        if (uid == 0) {
            return moveToLowestThreatReachableTileNative(px, py);
        }
        const target_unit = unit_list +% @as(u32, uid) *% @as(u32, types.unit_record_stride);
        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, py) << 2));
        const cost: i32 = mem.readI8(reach_row +% px);
        const move_range: i32 = @intCast(ai.getUnitEffectiveMoveRangeNative(active_unit));
        if (cost > move_range) {
            return moveToLowestThreatReachableTileNative(px, py);
        }
        if (mem.readU8(target_unit) != 0x16) {
            return moveToLowestThreatReachableTileNative(px, py);
        }
        if ((mem.readU8(active_unit) -% 0x13) > 1) {
            return moveToLowestThreatReachableTileNative(px, py);
        }
        const tflags = mem.readU8(target_unit +% 9);
        const next_cargo: u8 = ((tflags >> 6) +% 1) << 6;
        mem.writeU8(target_unit +% 9, (tflags & 0x3F) | next_cargo);
        var aflags = mem.readU8(active_unit +% 9);
        aflags &= ~@as(u8, 0x38);
        aflags &= ~@as(u8, 0x07);
        mem.writeU8(active_unit +% 9, aflags);
        return commitAiActionRunsLongjmp(px, py, 6, 0, 0);
    }
    return false;
}

/// Load or approach supply/repair from GBA ABI (`0x08065438`).
pub fn loadOrApproachSupplyOrRepair() callconv(.c) void {
    if (!abi.enter(0x08065438)) return;
    const did_lj = loadOrApproachSupplyOrRepairNative();
    finishAbiLongjmpOrReturn(24, did_lj);
}

/// Dispatch active AI unit by its supply/repair role (`1` or `2`) after checking merge eligibility (`0x08065590`).
pub fn dispatchAiUnitByRoleNative() bool {
    const ws = mem.cameraStateAddr();
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    if ((mem.readU8(active_unit +% 5) & 0xF8) != 0) return false;
    const role = mem.readU8(active_unit +% 9) & 0x07;
    if (role == 0 or role > 2) return false;

    mem.writeU8(types.addr.ai_flags_5008, mem.readU8(types.addr.ai_flags_5008) | 0x02);
    if (mergeActiveUnitWithAlliedUnitNative()) return true;

    return switch (role) {
        1 => loadOrApproachSupplyOrRepairNative(),
        2 => moveActiveUnitToFriendlyRepairNative(),
        else => false,
    };
}

/// Dispatch AI unit by role from GBA ABI (`0x08065590`).
pub fn dispatchAiUnitByRole() callconv(.c) void {
    if (!abi.enter(0x08065590)) return;
    const did_lj = dispatchAiUnitByRoleNative();
    finishAbiLongjmpOrReturn(20, did_lj);
}

/// Find a reachable friendly transport for the active unit and commit Load (`6`) (`0x080665B8`).
pub fn findAndCommitTransportLoadNative() bool {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeUnitReachableTilesNative(active_unit);

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const out_ptr = rt.r[13];
    mem.writeU16(out_ptr, 0x270F);

    ai.findReachableTransportToLoadActiveUnitNative(out_ptr);

    const px = mem.readU16(out_ptr);
    if (px == 0x270F) return false;
    const py = mem.readU16(out_ptr +% 2);

    mem.writeU8(active_unit +% 9, mem.readU8(active_unit +% 9) & ~@as(u8, 0x38));

    const ws = mem.cameraStateAddr();
    const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, py));
    const uid = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, row_off +% px));
    const transport_ptr = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, uid) *% @as(u32, types.unit_record_stride);
    const tflags = mem.readU8(transport_ptr +% 9);
    const next_cargo: u8 = ((tflags >> 6) +% 1) << 6;
    mem.writeU8(transport_ptr +% 9, (tflags & 0x3F) | next_cargo);

    return commitAiActionRunsLongjmp(px, py, 6, 0, 0);
}

/// Find and commit transport load from GBA ABI (`0x080665B8`).
pub fn findAndCommitTransportLoad() callconv(.c) void {
    if (!abi.enter(0x080665B8)) return;
    const did_lj = findAndCommitTransportLoadNative();
    finishAbiLongjmpOrReturn(20, did_lj);
}

/// Check if `(x, y)` is faster to reach via transport `target_unit_type` than on foot; if so, load onto transport (`0x080630B8`).
pub fn tryBoardTransportOrApproachNative(x: i32, y: i32, target_unit_type: u32, cargo_slot_bits: u32) bool {
    const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2));
    const foot_cost: i32 = mem.readI8(reach_row +% @as(u32, @intCast(x)));
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const active_move: i32 = @intCast(mem.readU8(types.UnitStats.entryAddr(mem.readU8(active_unit)) +% types.UnitStats.move_range_off));
    if (foot_cost <= (active_move << 1)) return false;

    pathfinding.computeReachableTilesNative(mem.readU8(active_unit +% 2), mem.readU8(active_unit +% 3), @truncate(target_unit_type), 0x78, 0);
    pathfinding.expandReachableFrontierNative(0x79);

    const tr_cost: i32 = mem.readI8(reach_row +% @as(u32, @intCast(x)));
    const tr_move: i32 = @intCast(mem.readU8(types.UnitStats.entryAddr(@truncate(target_unit_type)) +% types.UnitStats.move_range_off));
    const tr_turns: i16 = @truncate(math.divSigned32(tr_cost * 3, tr_move));
    const foot_turns: i32 = math.divSigned32(foot_cost << 2, active_move);
    if (foot_turns <= tr_turns) return false;

    const slot_mask: u8 = @truncate((cargo_slot_bits & 0x07) << 3);
    mem.writeU8(active_unit +% 9, (mem.readU8(active_unit +% 9) & ~@as(u8, 0x38)) | slot_mask);
    return findAndCommitTransportLoadNative();
}

/// Try boarding transport from GBA ABI `r0 = x, r1 = y, r2 = target_unit_type, r3 = cargo_slot_bits` (`0x080630B8`).
pub fn tryBoardTransportOrApproach() callconv(.c) void {
    if (!abi.enter(0x080630B8)) return;
    const did_lj = tryBoardTransportOrApproachNative(
        @bitCast(rt.r[0]),
        @bitCast(rt.r[1]),
        rt.r[2],
        rt.r[3],
    );
    finishAbiLongjmpOrReturn(24, did_lj);
}

/// Pick best-cover stop tile (`always longjmp`) helper matching `ai.pickBestCoverStopTileAndWait` ABI.
fn pickBestCoverAlwaysLongjmp() bool {
    ai.pickBestCoverStopTileAndWaitNative();
    return true;
}

/// Move transportable ground unit toward best Lander pickup shoal/port tile (`0x0806606C`).
pub fn moveInfantryTowardAvailableLanderNative() bool {
    if ((mem.readU8(types.addr.ai_flags_50e4) & 2) == 0) {
        return pickBestCoverAlwaysLongjmp();
    }
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const active_type = mem.readU8(active_unit);
    if (mem.readU8(types.addr.ai_ground_transportable_table +% (active_type -% 1)) == 0) {
        return pickBestCoverAlwaysLongjmp();
    }

    mem.writeU8(active_unit +% 9, (mem.readU8(active_unit +% 9) & ~@as(u8, 0x38)) | 0x18);
    if (findAndCommitTransportLoadNative()) return true;

    const node_list = mem.readU32(types.addr.ai_node_list_ptr);
    if (ai.collectActiveArmyAvailableLandersNative(node_list) == 0) {
        return pickBestCoverAlwaysLongjmp();
    }

    ai.buildLanderDropoffDistanceLayerNative(node_list);
    pathfinding.computeReachableTilesNative(mem.readU8(active_unit +% 2), mem.readU8(active_unit +% 3), active_type, 0x78, 0);

    const ws = mem.cameraStateAddr();
    const map_w: usize = @intCast(mem.readU16(ws));
    const map_h: usize = @intCast(mem.readU16(ws +% 2));

    var best_x: u16 = 0x270F;
    var best_y: u16 = 0;
    var best_score: i32 = 0x7F;

    for (0..map_h) |yi| {
        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(yi)) << 2));
        const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
        for (0..map_w) |xi| {
            const cost: i32 = mem.readI8(reach_row +% @as(u32, @intCast(xi)));
            if (cost < 0) continue;
            const cell = row_off +% @as(u32, @intCast(xi));
            const tid = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F;
            if (tid != 0x0D and tid != 0x0B) continue;
            const drop_dist = mem.readU8(ws +% types.MapWorkspace.ai_dropoff_layer_off +% cell);
            if (drop_dist == 0x7F) continue;
            const total = @as(i32, drop_dist) + cost;
            if (total >= best_score) continue;
            best_x = @intCast(xi);
            best_y = @intCast(yi);
            best_score = @intCast(@as(u8, @truncate(@as(u32, @bitCast(total)))));
        }
    }

    if (best_x == 0x270F) {
        return pickBestCoverAlwaysLongjmp();
    }

    const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, best_y) << 2));
    const cost_to_best: i32 = mem.readI8(reach_row +% best_x);
    const move_range: i32 = @intCast(ai.getUnitEffectiveMoveRangeNative(active_unit));
    if (cost_to_best > move_range) {
        return moveToLowestThreatReachableTileNative(best_x, best_y);
    }

    pathfinding.computeUnitReachableTilesNative(mem.readU32(types.addr.active_unit_ptr));
    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const pos_ptr = rt.r[13];
    mem.writeU16(pos_ptr, best_x);
    mem.writeU16(pos_ptr +% 2, best_y);
    if (ai.findAdjacentOpenNonPropertyTileNative(pos_ptr) == 0) {
        return pickBestCoverAlwaysLongjmp();
    }
    return commitAiActionRunsLongjmp(mem.readU16(pos_ptr), mem.readU16(pos_ptr +% 2), 2, 0, 0);
}

/// Move infantry toward available Lander from GBA ABI (`0x0806606C`).
pub fn moveInfantryTowardAvailableLander() callconv(.c) void {
    if (!abi.enter(0x0806606C)) return;
    const did_lj = moveInfantryTowardAvailableLanderNative();
    finishAbiLongjmpOrReturn(28, did_lj);
}

/// Select best unreachable dropoff target tile and approach it, otherwise Wait in best cover; always `longjmp`s (`0x080628A0`).
pub fn executeAiDropoffSelectionNative() bool {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeReachableTilesNative(mem.readU8(active_unit +% 2), mem.readU8(active_unit +% 3), mem.readU8(active_unit), 0x78, 0);
    ai.collectReachableDropoffLayerTilesNative();

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const out_ptr = rt.r[13];
    const node_list = mem.readU32(types.addr.ai_node_list_ptr);

    while (true) {
        mem.writeU16(out_ptr, 0x270F);
        _ = ai.popLowestScoreTileIntoOutNative(node_list, out_ptr);
        const px = mem.readU16(out_ptr);
        if (px == 0x270F) {
            return pickBestCoverAlwaysLongjmp();
        }
        const py = mem.readU16(out_ptr +% 2);
        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, py) << 2));
        const cost: i32 = mem.readI8(reach_row +% px);
        const move_range: i32 = @intCast(ai.getUnitEffectiveMoveRangeNative(mem.readU32(types.addr.active_unit_ptr)));
        if (cost > move_range) {
            return moveToLowestThreatReachableTileNative(px, py);
        }
    }
}

/// Execute AI dropoff selection from GBA ABI (`0x080628A0`).
pub fn executeAiDropoffSelection() callconv(.c) void {
    if (!abi.enter(0x080628A0)) return;
    const did_lj = executeAiDropoffSelectionNative();
    finishAbiLongjmpOrReturn(24, did_lj);
}

fn dirFromDelta(origin_x: u16, origin_y: u16, dst_x: u16, dst_y: u16) u8 {
    if (dst_x != origin_x) {
        return @truncate((origin_x -% dst_x) +% 3);
    }
    if (dst_y != origin_y) {
        return @truncate((dst_y -% origin_y) +% 2);
    }
    return 0;
}

/// Commit cargo Unload (`7`) at `(pos_x, pos_y)` for 1 or 2 carried units (`0x0806292C`).
pub fn commitCargoUnloadAtTileNative(pos_ptr: u32) bool {
    const px = mem.readU16(pos_ptr);
    const py = mem.readU16(pos_ptr +% 2);

    rt.r[13] -%= 8;
    defer rt.r[13] +%= 8;
    const pos1_ptr = rt.r[13];
    const pos2_ptr = rt.r[13] +% 4;

    if (ai.findCargoUnloadTileAtNative(@as(i16, @bitCast(px)), @as(i16, @bitCast(py)), pos1_ptr) == 0) {
        return false;
    }

    const dir1 = dirFromDelta(px, py, mem.readU16(pos1_ptr), mem.readU16(pos1_ptr +% 2));
    mem.writeU32(types.addr.ai_build_cursor_5004, dir1);

    if (ai.tryEvaluateSecondCargoUnloadAtTileNative(@as(i16, @bitCast(px)), @as(i16, @bitCast(py)), pos2_ptr) == 1) {
        const dir2 = dirFromDelta(px, py, mem.readU16(pos2_ptr), mem.readU16(pos2_ptr +% 2));
        adjustActiveUnitCargoCount(-2);
        return commitAiActionRunsLongjmp(px, py, 7, dir1, dir2);
    }

    if (dir1 == 0) return false;
    adjustActiveUnitCargoCount(-1);
    return commitAiActionRunsLongjmp(px, py, 7, dir1, 0);
}

/// Commit cargo unload at tile from GBA ABI `r0 = pos_ptr` (`0x0806292C`).
pub fn commitCargoUnloadAtTile() callconv(.c) void {
    if (!abi.enter(0x0806292C)) return;
    const did_lj = commitCargoUnloadAtTileNative(rt.r[0]);
    finishAbiLongjmpOrReturn(24, did_lj);
}

/// Plan cargo unload: check reachable lander unload tile, commit unload if ready, otherwise pick dropoff tile (`0x0806286C`).
pub fn planCargoUnloadActionNative() bool {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeUnitReachableTilesNative(active_unit);
    ai.collectReachableDropoffLayerTilesNative();

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const out_ptr = rt.r[13];
    if (ai.findReachableLanderUnloadTileNative(out_ptr) == 1) {
        if (commitCargoUnloadAtTileNative(out_ptr)) return true;
    }
    return executeAiDropoffSelectionNative();
}

/// Plan cargo unload action from GBA ABI (`0x0806286C`).
pub fn planCargoUnloadAction() callconv(.c) void {
    if (!abi.enter(0x0806286C)) return;
    const did_lj = planCargoUnloadActionNative();
    finishAbiLongjmpOrReturn(20, did_lj);
}

/// Scan strategic route targets for unallied zones needing transport reinforcement, mark shore/port dropoff heatmap, and plan unload (`0x080620B0`).
pub fn planTransportPickupOrApproachNative() bool {
    rt.r[13] -%= 16;
    defer rt.r[13] +%= 16;
    const group_ptr = rt.r[13];
    const slot_ptr = rt.r[13] +% 4;
    const out_x_ptr = rt.r[13] +% 8;
    const out_y_ptr = rt.r[13] +% 12;

    mem.writeU32(slot_ptr, 0xFFFF_FFFF);
    mem.writeU32(group_ptr, ai.getAiTransportMoveDomainCategoryNative());

    const ws = mem.cameraStateAddr();
    while (true) {
        mem.writeU32(slot_ptr, mem.readU32(slot_ptr) +% 1);
        if (ai.findNextUnalliedStrategicRouteTargetNative(group_ptr, slot_ptr, out_x_ptr, out_y_ptr) == 0) {
            return false;
        }
        const tx = mem.readU32(out_x_ptr);
        const ty = mem.readU32(out_y_ptr);
        const unit_type: u8 = @truncate(mem.readU32(types.addr.ai_prod_denom_5104));
        const profile = mem.readU32(types.addr.ai_profile_ptr);
        const move_cap = mem.readU8(profile +% 0x0F);
        pathfinding.computeReachableTilesNative(@truncate(tx), @truncate(ty), unit_type, move_cap, 0);

        const armed = ai.countReachableAlliedRole2ArmedNative();
        const cap_score = ai.scoreReachableCapturablePropertiesNative();
        if (armed >= cap_score + 5) continue;

        const map_w: usize = @intCast(mem.readU16(ws));
        const map_h: usize = @intCast(mem.readU16(ws +% 2));
        for (0..map_h) |yi| {
            const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(yi)) << 2));
            const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(yi)));
            for (0..map_w) |xi| {
                if (mem.readI8(reach_row +% @as(u32, @intCast(xi))) < 0) continue;
                const cell = row_off +% @as(u32, @intCast(xi));
                const tid = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F;
                if (tid != 0x0D and tid != 0x0B) continue;
                const d_addr = ws +% types.MapWorkspace.ai_dropoff_layer_off +% cell;
                mem.writeU8(d_addr, mem.readU8(d_addr) +% 1);
            }
        }

        if (planCargoUnloadActionNative()) return true;
    }
}

/// Plan transport pickup or approach from GBA ABI (`0x080620B0`).
pub fn planTransportPickupOrApproach() callconv(.c) void {
    if (!abi.enter(0x080620B0)) return;
    const did_lj = planTransportPickupOrApproachNative();
    finishAbiLongjmpOrReturn(28, did_lj);
}

fn armEmptyQueuePhase(handler_addr: u32) void {
    mem.writeU8(types.addr.ai_unit_queue_buf, 0x40);
    mem.writeU8(types.addr.ai_unit_queue_buf +% 1, 0);
    mem.writeU32(types.addr.ai_unit_queue_cursor, types.addr.ai_unit_queue_buf);
    mem.writeU32(types.addr.ai_phase_handler_ptr, handler_addr);
    mem.writeU16(types.addr.ai_state_51b0, 2);
}

/// Advance `addr.ai_co_power_counter` through the active fog/clear phase-builder table (`0x08068584`).
pub fn dispatchAiPhaseQueueBuilderNative() void {
    const fog_on = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off) != 0;
    const table_base: u32 = if (fog_on) 0x083B_7D38 else 0x083B_7CEC;
    const idx = mem.readU32(types.addr.ai_co_power_counter);
    mem.writeU32(types.addr.ai_co_power_counter, idx +% 1);
    const entry = mem.readU32(table_base +% (idx << 2)) & ~@as(u32, 1);

    switch (entry) {
        0x0806_38A4 => ai.queueAiPhaseInfantryCaptureNative(),
        0x0806_3964 => ai.queueAiPhaseArtilleryHoldNative(),
        0x0806_3A1C => ai.queueAiPhaseTransportLoadNative(),
        0x0806_3ADC => ai.queueAiPhaseAirFightersBombersNative(),
        0x0806_3B8C => ai.queueAiPhaseNavalCombatNative(),
        0x0806_3CAC => ai.queueAiPhaseDirectCombatANative(),
        0x0806_3D6C => ai.queueAiPhaseInfantryAdvanceNative(),
        0x0806_3E24 => ai.queueAiPhaseDirectCombatBNative(),
        0x0806_3EE4 => ai.queueAiPhaseDirectCombatCNative(),
        0x0806_3FA4 => ai.queueAiPhaseTransportUnloadNative(),
        0x0806_4064 => ai.queueAiPhaseLandersNative(),
        0x0806_411C => ai.queueAiPhaseApcSupplyNative(),
        0x0806_3C4C => armEmptyQueuePhase(0x0806_4901),
        0x0806_3C7C => armEmptyQueuePhase(0x0806_490D),
        0x0806_41C0 => mem.writeU16(types.addr.ai_state_51b0, 5),
        else => {},
    }
}

/// Dispatch next AI phase queue builder from GBA ABI (`0x08068584`).
pub fn dispatchAiPhaseQueueBuilder() callconv(.c) void {
    if (!abi.enter(0x08068584)) return;
    if (comptime !hal.config.is_native) abi.fetches(14);
    dispatchAiPhaseQueueBuilderNative();
    abi.retLr();
}

test "ai_actions native-signature helpers preserve exact Zig types" {
    try std.testing.expect(@TypeOf(clearAiMapOverlayBufferNative) == fn () void);
    try std.testing.expect(@TypeOf(moveToLowestThreatReachableTileNative) == fn (u16, u16) bool);
    try std.testing.expect(@TypeOf(selectAndCommitBestAiAttackNative) == fn () bool);
    try std.testing.expect(@TypeOf(mergeActiveUnitWithAlliedUnitNative) == fn () bool);
    try std.testing.expect(@TypeOf(moveActiveUnitToFriendlyRepairNative) == fn () bool);
    try std.testing.expect(@TypeOf(loadOrApproachSupplyOrRepairNative) == fn () bool);
    try std.testing.expect(@TypeOf(dispatchAiUnitByRoleNative) == fn () bool);
    try std.testing.expect(@TypeOf(findAndCommitTransportLoadNative) == fn () bool);
    try std.testing.expect(@TypeOf(tryBoardTransportOrApproachNative) == fn (i32, i32, u32, u32) bool);
    try std.testing.expect(@TypeOf(moveInfantryTowardAvailableLanderNative) == fn () bool);
    try std.testing.expect(@TypeOf(executeAiDropoffSelectionNative) == fn () bool);
    try std.testing.expect(@TypeOf(commitCargoUnloadAtTileNative) == fn (u32) bool);
    try std.testing.expect(@TypeOf(planCargoUnloadActionNative) == fn () bool);
    try std.testing.expect(@TypeOf(planTransportPickupOrApproachNative) == fn () bool);
    try std.testing.expect(@TypeOf(dispatchAiPhaseQueueBuilderNative) == fn () void);
}
