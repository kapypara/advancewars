//! Lifted Tactical AI core action-dispatch and unit-action planners (Phase 9H.15+).

const std = @import("std");
const rt = @import("runtime");
const abi = @import("../abi.zig");
const scoring = @import("scoring.zig");
const battle = @import("../battle.zig");
const co = @import("../co.zig");
const dispatch = @import("../dispatch.zig");
const hal = @import("../hal.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const pathfinding = @import("../pathfinding.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const unit = @import("../unit.zig");

const ActionDispatchResult = enum {
    no_action,
    committed_longjmp,
    already_unwound,
};

fn callAbiPreservingLr(func: *const fn () callconv(.c) void, ret_addr: u32) bool {
    const saved_lr = rt.r[14];
    const ok = abi.call(func, ret_addr);
    if (ok) rt.r[14] = saved_lr;
    return ok;
}

const RuntimeExternalAbiOps = struct {
    fn recompLookupFn(addr: u32) ?*const fn () callconv(.c) void {
        return dispatch.recompLookupFn(addr);
    }
    fn getLr() u32 {
        return rt.r[14];
    }
    fn setLr(val: u32) void {
        rt.r[14] = val;
    }
    fn call(func: *const fn () callconv(.c) void, ret_addr: u32) bool {
        return abi.call(func, ret_addr);
    }
};

fn callExternalVoidAbiWith(comptime Ops: type, addr_thumb: u32, ret_addr: u32) bool {
    const f = Ops.recompLookupFn(addr_thumb & ~@as(u32, 1)) orelse
        @panic("ai_actions: external ROM target missing from dispatch.bx_table");
    const saved_lr = Ops.getLr();
    const ok = Ops.call(f, ret_addr);
    if (ok) Ops.setLr(saved_lr);
    return ok;
}

fn callExternalAiLongjmpAbiWith(comptime Ops: type, addr_thumb: u32, ret_addr: u32) ActionDispatchResult {
    return if (callExternalVoidAbiWith(Ops, addr_thumb, ret_addr)) .no_action else .already_unwound;
}

fn callExternalVoidAbi(addr_thumb: u32, ret_addr: u32) bool {
    return callExternalVoidAbiWith(RuntimeExternalAbiOps, addr_thumb, ret_addr);
}

fn callExternalAiLongjmpAbi(addr_thumb: u32, ret_addr: u32) ActionDispatchResult {
    return callExternalAiLongjmpAbiWith(RuntimeExternalAbiOps, addr_thumb, ret_addr);
}

fn finishActionDispatchAbi(fetches_count: u32, outcome: ActionDispatchResult) void {
    switch (outcome) {
        .no_action => {
            if (comptime hal.config.is_native) {
                abi.retLr();
            } else {
                abi.fetches(fetches_count);
                abi.popReturn();
            }
        },
        .committed_longjmp => {
            if (comptime !hal.config.is_native) {
                abi.fetches(fetches_count);
                rt.r[13] +%= 4;
            }
            scoring.aiLongjmp(types.addr.ai_jmp_buf, 1);
        },
        .already_unwound => return,
    }
}

/// Execute `scoring.commitAiUnitActionNative` and return `true` (ROM `commitAiUnitAction` always exits via `longjmp`).
fn commitAiActionRunsLongjmp(dest_x: u16, dest_y: u16, action_id: u8, param_a: u8, param_b: u8) bool {
    scoring.commitAiUnitActionNative(dest_x, dest_y, action_id, param_a, param_b);
    return true;
}

fn finishAbiLongjmpOrReturn(fetches_count: u32, did_longjmp: bool) void {
    if (comptime !hal.config.is_native) abi.fetches(fetches_count);
    if (did_longjmp) {
        scoring.aiLongjmp(types.addr.ai_jmp_buf, 1);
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
    if (comptime hal.config.is_native) {
        clearAiMapOverlayBufferNative();
        abi.retLr();
        return;
    }
    abi.fetches(12);
    abi.pushLr();
    abi.pushReg(4);
    clearAiMapOverlayBufferNative();
    abi.fetches(1024 * 8);
    rt.r[1] = 0x0400;
    rt.r[2] = 0x03FF;
    rt.r[3] = 0;
    rt.r[4] = abi.popReg();
    abi.popReturn();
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
        scoring.rebuildAiEnemyDangerMapNative();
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
            if (scoring.canActiveUnitStopOnTileNative(@intCast(xi), @intCast(yi)) == 0) continue;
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
            if (scoring.retreatFromDangerOrPickCoverNative()) return true;
        }
    }
    scoring.pickBestCoverStopTileAndWaitNative();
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
    scoring.rebuildAiEnemyDangerMapNative();
    const is_indirect = scoring.buildActiveUnitAttackableGridNative();
    if (scoring.collectAiAttackCandidatesNative(is_indirect) == 0) return false;
    const cand = scoring.selectBestAiAttackCandidateNative();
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
        scoring.collectReachableFriendlyRepairFacilitiesNative(node_list);
        mem.writeU16(out_ptr, 0x270F);
        _ = scoring.popLowestScoreTileIntoOutNative(node_list, out_ptr);
        const px = mem.readU16(out_ptr);
        if (px == 0x270F) {
            mem.writeU8(max_loss_ptr +% 1, saved_loss);
            return false;
        }
        const py = mem.readU16(out_ptr +% 2);
        mem.writeU8(max_loss_ptr +% 1, saved_loss);

        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, py) << 2));
        const cost: i32 = mem.readI8(reach_row +% px);
        const move_range: i32 = @intCast(scoring.getUnitEffectiveMoveRangeNative(active_unit));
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
    scoring.collectReachableSupplyUnitsNative(node_list);

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const out_ptr = rt.r[13];
    const ws = mem.cameraStateAddr();
    const unit_list = mem.readU32(types.addr.unit_list_ptr);

    var attempt: i32 = 1;
    while (attempt >= 0) {
        mem.writeU16(out_ptr, 0x270F);
        _ = scoring.popLowestScoreTileIntoOutNative(node_list, out_ptr);
        const px = mem.readU16(out_ptr);
        if (px == 0x270F) {
            pathfinding.computeReachableTilesNative(mem.readU8(active_unit +% 2), mem.readU8(active_unit +% 3), mem.readU8(active_unit), 0x78, 1);
            node_list = mem.readU32(types.addr.ai_node_list_ptr);
            scoring.collectReachableFriendlyRepairOrCarrierTilesNative(node_list);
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
        const move_range: i32 = @intCast(scoring.getUnitEffectiveMoveRangeNative(active_unit));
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

    scoring.findReachableTransportToLoadActiveUnitNative(out_ptr);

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

/// Pick best-cover stop tile (`always longjmp`) helper matching `scoring.pickBestCoverStopTileAndWait` ABI.
fn pickBestCoverAlwaysLongjmp() bool {
    scoring.pickBestCoverStopTileAndWaitNative();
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
    if (scoring.collectActiveArmyAvailableLandersNative(node_list) == 0) {
        return pickBestCoverAlwaysLongjmp();
    }

    scoring.buildLanderDropoffDistanceLayerNative(node_list);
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
    const move_range: i32 = @intCast(scoring.getUnitEffectiveMoveRangeNative(active_unit));
    if (cost_to_best > move_range) {
        return moveToLowestThreatReachableTileNative(best_x, best_y);
    }

    pathfinding.computeUnitReachableTilesNative(mem.readU32(types.addr.active_unit_ptr));
    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const pos_ptr = rt.r[13];
    mem.writeU16(pos_ptr, best_x);
    mem.writeU16(pos_ptr +% 2, best_y);
    if (scoring.findAdjacentOpenNonPropertyTileNative(pos_ptr) == 0) {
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
    scoring.collectReachableDropoffLayerTilesNative();

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const out_ptr = rt.r[13];
    const node_list = mem.readU32(types.addr.ai_node_list_ptr);

    while (true) {
        mem.writeU16(out_ptr, 0x270F);
        _ = scoring.popLowestScoreTileIntoOutNative(node_list, out_ptr);
        const px = mem.readU16(out_ptr);
        if (px == 0x270F) {
            return pickBestCoverAlwaysLongjmp();
        }
        const py = mem.readU16(out_ptr +% 2);
        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, py) << 2));
        const cost: i32 = mem.readI8(reach_row +% px);
        const move_range: i32 = @intCast(scoring.getUnitEffectiveMoveRangeNative(mem.readU32(types.addr.active_unit_ptr)));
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

    if (scoring.findCargoUnloadTileAtNative(@as(i16, @bitCast(px)), @as(i16, @bitCast(py)), pos1_ptr) == 0) {
        return false;
    }

    const dir1 = dirFromDelta(px, py, mem.readU16(pos1_ptr), mem.readU16(pos1_ptr +% 2));
    mem.writeU32(types.addr.ai_build_cursor_5004, dir1);

    if (scoring.tryEvaluateSecondCargoUnloadAtTileNative(@as(i16, @bitCast(px)), @as(i16, @bitCast(py)), pos2_ptr) == 1) {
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
    scoring.collectReachableDropoffLayerTilesNative();

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const out_ptr = rt.r[13];
    if (scoring.findReachableLanderUnloadTileNative(out_ptr) == 1) {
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
    mem.writeU32(group_ptr, scoring.getAiTransportMoveDomainCategoryNative());

    const ws = mem.cameraStateAddr();
    while (true) {
        mem.writeU32(slot_ptr, mem.readU32(slot_ptr) +% 1);
        if (scoring.findNextUnalliedStrategicRouteTargetNative(group_ptr, slot_ptr, out_x_ptr, out_y_ptr) == 0) {
            return false;
        }
        const tx = mem.readU32(out_x_ptr);
        const ty = mem.readU32(out_y_ptr);
        const unit_type: u8 = @truncate(mem.readU32(types.addr.ai_prod_denom_5104));
        const profile = mem.readU32(types.addr.ai_profile_ptr);
        const move_cap = mem.readU8(profile +% 0x0F);
        pathfinding.computeReachableTilesNative(@truncate(tx), @truncate(ty), unit_type, move_cap, 0);

        const armed = scoring.countReachableAlliedRole2ArmedNative();
        const cap_score = scoring.scoreReachableCapturablePropertiesNative();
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
        0x0806_38A4 => scoring.queueAiPhaseInfantryCaptureNative(),
        0x0806_3964 => scoring.queueAiPhaseArtilleryHoldNative(),
        0x0806_3A1C => scoring.queueAiPhaseTransportLoadNative(),
        0x0806_3ADC => scoring.queueAiPhaseAirFightersBombersNative(),
        0x0806_3B8C => scoring.queueAiPhaseNavalCombatNative(),
        0x0806_3CAC => scoring.queueAiPhaseDirectCombatANative(),
        0x0806_3D6C => scoring.queueAiPhaseInfantryAdvanceNative(),
        0x0806_3E24 => scoring.queueAiPhaseDirectCombatBNative(),
        0x0806_3EE4 => scoring.queueAiPhaseDirectCombatCNative(),
        0x0806_3FA4 => scoring.queueAiPhaseTransportUnloadNative(),
        0x0806_4064 => scoring.queueAiPhaseLandersNative(),
        0x0806_411C => scoring.queueAiPhaseApcSupplyNative(),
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

fn computeCargoUnloadDir(src_x: i32, src_y: i32, dst_x: i32, dst_y: i32) u8 {
    if (src_x != dst_x) return @truncate(@as(u32, @bitCast(dst_x -% src_x +% 3)));
    if (src_y != dst_y) return @truncate(@as(u32, @bitCast(src_y -% dst_y +% 2)));
    return 0;
}

/// Resupply the best adjacent friendly unit in reachability range (`0x08064820`).
pub fn resupplyAdjacentUnitNative() bool {
    pathfinding.computeUnitReachableTilesNative(mem.readU32(types.addr.active_unit_ptr));
    pathfinding.expandReachableFrontierNative(0x79);

    rt.r[13] -%= 8;
    defer rt.r[13] +%= 8;
    const target_idx_ptr = rt.r[13];
    const pos_ptr = rt.r[13] +% 4;

    scoring.findBestResupplyTargetUnitNative(target_idx_ptr);
    const target_idx = mem.readU32(target_idx_ptr);
    if (target_idx == 0xFFFF_FFFF) return false;

    mem.writeU16(pos_ptr, 0x270F);
    _ = scoring.findBestAdjacentAttackTileNative(@truncate(target_idx), pos_ptr);
    const dest_x = mem.readU16(pos_ptr);
    if (dest_x == 0x270F) return false;
    const dest_y = mem.readU16(pos_ptr +% 2);

    const unit_ptr = mem.readU32(types.addr.unit_list_ptr) +% (target_idx *% 12);
    mem.writeU8(unit_ptr +% 0x9, mem.readU8(unit_ptr +% 0x9) & ~@as(u8, 7));
    return commitAiActionRunsLongjmp(dest_x, dest_y, 5, @truncate(target_idx), 0);
}

/// Resupply adjacent unit from GBA ABI (`0x08064820`).
pub fn resupplyAdjacentUnit() callconv(.c) void {
    if (!abi.enter(0x08064820)) return;
    const did_lj = resupplyAdjacentUnitNative();
    finishAbiLongjmpOrReturn(8, did_lj);
}

/// Resupply an adjacent unit or approach the best resupply target (`0x08065034`).
pub fn resupplyOrApproachUnitNative() bool {
    if (resupplyAdjacentUnitNative()) return true;

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeReachableTilesNative(
        mem.readU8(active_unit +% 0x2),
        mem.readU8(active_unit +% 0x3),
        mem.readU8(active_unit +% 0x0),
        0x78,
        1,
    );
    pathfinding.expandReachableFrontierNative(0x79);

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const target_idx_ptr = rt.r[13];
    scoring.findBestResupplyTargetUnitNative(target_idx_ptr);
    const target_idx = mem.readU32(target_idx_ptr);
    if (target_idx == 0xFFFF_FFFF) {
        return pickBestCoverAlwaysLongjmp();
    }

    const unit_ptr = mem.readU32(types.addr.unit_list_ptr) +% (target_idx *% 12);
    const tx: u16 = mem.readU8(unit_ptr +% 0x2);
    const ty: u16 = mem.readU8(unit_ptr +% 0x3);
    return moveToLowestThreatReachableTileNative(tx, ty);
}

/// Resupply or approach target unit from GBA ABI (`0x08065034`).
pub fn resupplyOrApproachUnit() callconv(.c) void {
    if (!abi.enter(0x08065034)) return;
    const did_lj = resupplyOrApproachUnitNative();
    finishAbiLongjmpOrReturn(6, did_lj);
}

/// Unload carried unit for APC (`7`) or T-Copter (`0x14`) onto best passable tile (`0x080649B0`).
pub fn unloadCargoUnitNative() bool {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    if ((mem.readU8(active_unit +% 0x9) & 0xC0) == 0) return false;
    const u_type = mem.readU8(active_unit +% 0x0);
    if (u_type != 7 and u_type != 0x14) return false;

    pathfinding.computeUnitReachableTilesNative(active_unit);
    pathfinding.expandReachableFrontierNative(0x79);

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const adj_pos_ptr = rt.r[13];

    const cam = mem.readU32(types.addr.camera_state_ptr);
    const map_w: i32 = mem.readU16(cam +% 0x0);
    const map_h: i32 = mem.readU16(cam +% 0x2);

    var best_cost: i32 = 0;
    var best_adj_x: i32 = -1;
    var best_adj_y: i32 = 0;
    var best_x: i32 = 0;
    var best_y: i32 = 0;

    var y: i32 = 0;
    while (y < map_h) : (y += 1) {
        const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) * 4));
        const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @intCast(y)) * 2));
        var x: i32 = 0;
        while (x < map_w) : (x += 1) {
            const reach: i32 = @as(i8, @bitCast(mem.readU8(row_ptr +% @as(u32, @intCast(x)))));
            if (reach < 0) continue;
            if (map.terrain.canActiveUnitCaptureTileNative(@intCast(x), @intCast(y)) != 1) continue;
            const tile_idx = @as(u32, row_off) +% @as(u32, @intCast(x));
            if (mem.readU8(cam +% types.MapWorkspace.unit_layer_off +% tile_idx) != 0) continue;
            if (reach <= best_cost) continue;
            if (scoring.findAdjacentPassableTileNative(x, y, adj_pos_ptr) == 0) {
                best_x = x;
                best_y = y;
                best_adj_x = mem.readU16(adj_pos_ptr);
                best_adj_y = mem.readU16(adj_pos_ptr +% 2);
                best_cost = reach;
            }
        }
    }

    if (best_adj_x > 0) {
        const dst_row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @intCast(best_adj_y)) * 2));
        const zone_idx: i32 = @as(i8, @bitCast(mem.readU8(cam +% types.MapWorkspace.ai_zone_layer_off +% @as(u32, dst_row_off) +% @as(u32, @intCast(best_adj_x)))));
        const zone_entry = mem.readU32(types.addr.ai_zone_table_ptr) +% @as(u32, @bitCast(zone_idx * 8));
        mem.writeU8(zone_entry +% 0x3, mem.readU8(zone_entry +% 0x3) +% 1);
        adjustActiveUnitCargoCount(-1);
        const dir = computeCargoUnloadDir(best_x, best_y, best_adj_x, best_adj_y);
        return commitAiActionRunsLongjmp(@intCast(best_adj_x), @intCast(best_adj_y), 7, dir, 0);
    }

    best_cost = 0;
    best_adj_x = -1;
    y = 0;
    while (y < map_h) : (y += 1) {
        const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) * 4));
        const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @intCast(y)) * 2));
        var x: i32 = 0;
        while (x < map_w) : (x += 1) {
            const reach: i32 = @as(i8, @bitCast(mem.readU8(row_ptr +% @as(u32, @intCast(x)))));
            if (reach < 0) continue;
            const tile_idx = @as(u32, row_off) +% @as(u32, @intCast(x));
            const supply_val: i32 = mem.readU8(cam +% types.MapWorkspace.ai_supply_layer_off +% tile_idx);
            if (supply_val <= best_cost) continue;
            if (mem.readU8(cam +% types.MapWorkspace.unit_layer_off +% tile_idx) != 0) continue;
            if (scoring.findAdjacentPassableTileNative(x, y, adj_pos_ptr) == 0) {
                best_x = x;
                best_y = y;
                best_adj_x = mem.readU16(adj_pos_ptr);
                best_adj_y = mem.readU16(adj_pos_ptr +% 2);
                best_cost = supply_val;
            }
        }
    }

    if (best_adj_x <= 0) return false;
    adjustActiveUnitCargoCount(-1);
    const dir = computeCargoUnloadDir(best_x, best_y, best_adj_x, best_adj_y);
    return commitAiActionRunsLongjmp(@intCast(best_adj_x), @intCast(best_adj_y), 7, dir, 0);
}

/// Unload cargo unit from GBA ABI (`0x080649B0`).
pub fn unloadCargoUnit() callconv(.c) void {
    if (!abi.enter(0x080649B0)) return;
    const did_lj = unloadCargoUnitNative();
    finishAbiLongjmpOrReturn(20, did_lj);
}

/// Merge active unit with an adjacent/reachable damaged friendly unit of same type (`0x080650B8`).
pub fn mergeDamagedUnitNative() bool {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeUnitReachableTilesNative(active_unit);

    const cam = mem.readU32(types.addr.camera_state_ptr);
    const map_w: i32 = mem.readU16(cam +% 0x0);
    const map_h: i32 = mem.readU16(cam +% 0x2);
    const army_base = mem.readU16(types.addr.active_army_unit_base);
    const unit_list = mem.readU32(types.addr.unit_list_ptr);

    var y: i32 = 0;
    while (y < map_h) : (y += 1) {
        const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) * 4));
        const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @intCast(y)) * 2));
        var x: i32 = 0;
        while (x < map_w) : (x += 1) {
            const reach: i32 = @as(i8, @bitCast(mem.readU8(row_ptr +% @as(u32, @intCast(x)))));
            if (reach < 0) continue;
            const u_idx = mem.readU8(cam +% types.MapWorkspace.unit_layer_off +% @as(u32, row_off) +% @as(u32, @intCast(x)));
            if (u_idx == 0) continue;
            if ((u_idx & 0xC0) != army_base) continue;
            if (map.terrain.canActiveUnitCaptureTileNative(@intCast(x), @intCast(y)) == 0) continue;

            const cur_active = mem.readU32(types.addr.active_unit_ptr);
            const other = unit_list +% (@as(u32, u_idx) *% 12);
            if (mem.readU8(other +% 0x0) != mem.readU8(cur_active +% 0x0)) continue;

            const other_hp: i32 = mem.readU8(other +% 0x4) & 0x7F;
            const active_hp: i32 = mem.readU8(cur_active +% 0x4) & 0x7F;
            if (other_hp + active_hp <= 0x78) {
                return commitAiActionRunsLongjmp(@intCast(x), @intCast(y), 9, 0, 0);
            }
        }
    }
    return false;
}

/// Merge damaged unit from GBA ABI (`0x080650B8`).
pub fn mergeDamagedUnit() callconv(.c) void {
    if (!abi.enter(0x080650B8)) return;
    const did_lj = mergeDamagedUnitNative();
    finishAbiLongjmpOrReturn(11, did_lj);
}

/// Wait on current non-production owned property if an enemy infantry is within 3 tiles (`0x080651AC`).
pub fn guardEmptyFriendlyPropertyNative() bool {
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const ux = mem.readU8(active_unit +% 0x2);
    const uy = mem.readU8(active_unit +% 0x3);
    const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, uy) * 2));
    const tile = mem.readU8(cam +% types.MapWorkspace.fog_overlay_layer_off +% @as(u32, row_off) +% @as(u32, ux));

    if ((tile & 0xE0) != mem.readU16(types.addr.active_army_owner_mask)) return false;
    if (mem.readU8(types.addr.ai_production_terrain_table +% (tile & 0x1F)) != 0) return false;

    pathfinding.computeReachableTilesNative(ux, uy, 1, 3, 0);

    const map_w: i32 = mem.readU16(cam +% 0x0);
    const map_h: i32 = mem.readU16(cam +% 0x2);
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const sel_idx: i16 = @intCast(mem.readU8(types.addr.selected_unit_idx));

    var y: i32 = 0;
    while (y < map_h) : (y += 1) {
        const r_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) * 4));
        const r_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @intCast(y)) * 2));
        var x: i32 = 0;
        while (x < map_w) : (x += 1) {
            const reach: i32 = @as(i8, @bitCast(mem.readU8(r_ptr +% @as(u32, @intCast(x)))));
            if (reach < 0) continue;
            const u_idx = mem.readU8(cam +% types.MapWorkspace.unit_layer_off +% @as(u32, r_off) +% @as(u32, @intCast(x)));
            if (u_idx == 0) continue;
            if (unit.records.areUnitsSameTeamNative(sel_idx, @intCast(u_idx))) continue;
            const other = unit_list +% (@as(u32, u_idx) *% 12);
            if (mem.readU8(other +% 0x0) == 1) {
                const cur_active = mem.readU32(types.addr.active_unit_ptr);
                return commitAiActionRunsLongjmp(
                    mem.readU8(cur_active +% 0x2),
                    mem.readU8(cur_active +% 0x3),
                    2,
                    0,
                    0,
                );
            }
        }
    }
    return false;
}

/// Guard empty friendly property from GBA ABI (`0x080651AC`).
pub fn guardEmptyFriendlyProperty() callconv(.c) void {
    if (!abi.enter(0x080651AC)) return;
    const did_lj = guardEmptyFriendlyPropertyNative();
    finishAbiLongjmpOrReturn(29, did_lj);
}

/// Guard, capture current tile, or move to highest-priority reachable capturable property (`0x080646B0`).
pub fn captureBestPropertyOrWaitNative() bool {
    if (guardEmptyFriendlyPropertyNative()) return true;

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const ux: i16 = mem.readU8(active_unit +% 0x2);
    const uy: i16 = mem.readU8(active_unit +% 0x3);
    if (map.terrain.canActiveUnitCaptureTileNative(ux, uy) == 1) {
        return commitAiActionRunsLongjmp(@intCast(ux), @intCast(uy), 3, 0, 0);
    }

    pathfinding.computeUnitReachableTilesNative(active_unit);

    const cam = mem.readU32(types.addr.camera_state_ptr);
    const map_w: i32 = mem.readU16(cam +% 0x0);
    const map_h: i32 = mem.readU16(cam +% 0x2);

    var best_x: i32 = -1;
    var best_y: i32 = 0;
    var best_score: i32 = 0;

    var y: i32 = 0;
    while (y < map_h) : (y += 1) {
        const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) * 4));
        const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @intCast(y)) * 2));
        var x: i32 = 0;
        while (x < map_w) : (x += 1) {
            const reach: i32 = @as(i8, @bitCast(mem.readU8(row_ptr +% @as(u32, @intCast(x)))));
            if (reach < 0) continue;
            if (map.terrain.canActiveUnitCaptureTileNative(@intCast(x), @intCast(y)) != 1) continue;
            const tile_idx = @as(u32, row_off) +% @as(u32, @intCast(x));
            if (mem.readU8(cam +% types.MapWorkspace.unit_layer_off +% tile_idx) != 0) continue;

            const tid = mem.readU8(cam +% types.MapWorkspace.fog_overlay_layer_off +% tile_idx) & 0x1F;
            if (tid == 8 and reach + 8 > best_score) {
                best_x = x;
                best_y = y;
                best_score = reach + 8;
                continue;
            }
            if (mem.readU8(types.addr.ai_facility_queue_type_table +% tid) != 0) {
                if (reach + 4 > best_score) {
                    best_x = x;
                    best_y = y;
                    best_score = reach + 4;
                    continue;
                }
            }
            if (reach > best_score) {
                best_x = x;
                best_y = y;
                best_score = reach;
            }
        }
    }

    if (best_x == -1) return false;
    return commitAiActionRunsLongjmp(@intCast(best_x), @intCast(best_y), 3, 0, 0);
}

/// Capture best property or wait from GBA ABI (`0x080646B0`).
pub fn captureBestPropertyOrWait() callconv(.c) void {
    if (!abi.enter(0x080646B0)) return;
    const did_lj = captureBestPropertyOrWaitNative();
    finishAbiLongjmpOrReturn(15, did_lj);
}

/// Move toward nearest unoccupied unallied transportable tile (`0x080656FC`).
pub fn approachNearestEnemyTransportOrPropertyNative() bool {
    const cam = mem.readU32(types.addr.camera_state_ptr);
    pathfinding.bindReachabilityGridNative(cam +% types.MapWorkspace.ai_reach_layer_off);
    pathfinding.computeUnitReachableTilesNative(mem.readU32(types.addr.active_unit_ptr));

    const map_w: i32 = mem.readU16(cam +% 0x0);
    const map_h: i32 = mem.readU16(cam +% 0x2);
    const sel_idx: u16 = mem.readU8(types.addr.selected_unit_idx);

    var best_cost: i16 = 0x7FFF;
    var best_x: u16 = 0x270F;
    var best_y: u16 = 0;

    var y: i32 = 0;
    while (y < map_h) : (y += 1) {
        const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) * 4));
        const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @intCast(y)) * 2));
        var x: i32 = 0;
        while (x < map_w) : (x += 1) {
            const reach_i8 = @as(i8, @bitCast(mem.readU8(row_ptr +% @as(u32, @intCast(x)))));
            if (reach_i8 < 0) continue;
            const tile_idx = @as(u32, row_off) +% @as(u32, @intCast(x));
            if (mem.readU8(cam +% types.MapWorkspace.unit_layer_off +% tile_idx) != 0) continue;

            const tile = mem.readU8(cam +% types.MapWorkspace.fog_overlay_layer_off +% tile_idx);
            if (unit.records.isUnitAlliedWithTileOwnerNative(sel_idx, tile)) continue;

            const cur_active = mem.readU32(types.addr.active_unit_ptr);
            const u_type: u32 = mem.readU8(cur_active +% 0x0);
            const transport_tbl = mem.readU32(types.addr.unit_stats_table +% 0x20 +% (u_type * 0x70));
            if (mem.readU8(transport_tbl +% 0x1A +% (tile & 0x1F)) == 0) continue;

            const reach_i16: i16 = reach_i8;
            if (reach_i16 <= best_cost) {
                best_x = @intCast(x);
                best_y = @intCast(y);
                best_cost = reach_i16;
            }
        }
    }

    if (best_x == 0x270F) {
        return pickBestCoverAlwaysLongjmp();
    }
    return moveToLowestThreatReachableTileNative(best_x, best_y);
}

/// Approach nearest unallied transportable tile from GBA ABI (`0x080656FC`).
pub fn approachNearestEnemyTransportOrProperty() callconv(.c) void {
    if (!abi.enter(0x080656FC)) return;
    const did_lj = approachNearestEnemyTransportOrPropertyNative();
    finishAbiLongjmpOrReturn(16, did_lj);
}

/// Advance unit in AI role state 2 (transport pickup or infantry boarding) (`0x08065900`).
pub fn advanceUnitRole2TransportNative() bool {
    const node_list_ptr = mem.readU32(types.addr.ai_node_list_ptr);

    rt.r[13] -%= 8;
    defer rt.r[13] +%= 8;
    const max_mp_ptr = rt.r[13];
    const pos_ptr = rt.r[13] +% 4;

    scoring.initAiAttackRangeCapNative(max_mp_ptr);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const u_type = mem.readU8(active_unit +% 0x0);
    pathfinding.computeReachableTilesNative(
        mem.readU8(active_unit +% 0x2),
        mem.readU8(active_unit +% 0x3),
        u_type,
        mem.readU8(max_mp_ptr),
        0,
    );
    scoring.expandReachabilityByActiveUnitRangeNative();

    if (mem.readU8(types.addr.unit_stats_table +% (@as(u32, u_type) * 0x70) +% 0x14) == 0x20) {
        scoring.collectReachableActiveArmyLanderTilesNative(node_list_ptr);
    } else {
        scoring.collectReachableActiveArmyInfantryTilesNative(node_list_ptr);
    }

    mem.writeU16(pos_ptr, 0x270F);
    _ = scoring.popLowestScoreTileIntoOutNative(node_list_ptr, pos_ptr);
    const tx = mem.readU16(pos_ptr);
    if (tx == 0x270F) {
        if (moveInfantryTowardAvailableLanderNative()) return true;
    }

    const ty = mem.readU16(pos_ptr +% 2);
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, ty) * 2));
    const u_slot = mem.readU8(cam +% types.MapWorkspace.unit_layer_off +% @as(u32, row_off) +% @as(u32, tx)) & 0x3F;
    const flag_addr = types.addr.ai_unit_assigned_flags +% u_slot;
    mem.writeU8(flag_addr, mem.readU8(flag_addr) +% 1);

    if (moveToLowestThreatReachableTileNative(tx, ty)) return true;
    return pickBestCoverAlwaysLongjmp();
}

/// Advance unit role 2 from GBA ABI (`0x08065900`).
pub fn advanceUnitRole2Transport() callconv(.c) void {
    if (!abi.enter(0x08065900)) return;
    const did_lj = advanceUnitRole2TransportNative();
    finishAbiLongjmpOrReturn(9, did_lj);
}

fn pickZoneTargetFromCapturablesAndMove(node_list_ptr: u32) bool {
    _ = scoring.collectReachableCapturablePropertiesNative(node_list_ptr);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const u_type: u32 = mem.readU8(active_unit +% 0x0);
    const stat10 = mem.readU8(types.addr.unit_stats_table +% (u_type * 0x70) +% 0x10);
    const count: u32 = if (stat10 <= 1)
        scoring.countActiveArmyUnitsByClassNative(5)
    else
        scoring.countActiveArmyUnitsByClassNative(4);
    const role_val: u8 = if (stat10 <= 1) 2 else 1;
    const max_per_zone: i32 = mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 0xC);

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const pos_ptr = rt.r[13];
    mem.writeU16(pos_ptr, 0x270F);
    scoring.assignAiZoneTargetFromNodeListNative(@bitCast(count), max_per_zone, role_val, node_list_ptr, pos_ptr);

    const tx = mem.readU16(pos_ptr);
    if (tx == 0x270F) {
        if (moveInfantryTowardAvailableLanderNative()) return true;
    }
    const ty = mem.readU16(pos_ptr +% 2);
    if (moveToLowestThreatReachableTileNative(tx, ty)) return true;
    return pickBestCoverAlwaysLongjmp();
}

/// Advance unit in AI role state 3 (zone target capture/assault) (`0x080659D0`).
pub fn advanceUnitRole3CaptureNative() bool {
    const node_list_ptr = mem.readU32(types.addr.ai_node_list_ptr);

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const max_mp_ptr = rt.r[13];

    scoring.initAiAttackRangeCapNative(max_mp_ptr);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeReachableTilesNative(
        mem.readU8(active_unit +% 0x2),
        mem.readU8(active_unit +% 0x3),
        mem.readU8(active_unit +% 0x0),
        mem.readU8(max_mp_ptr),
        0,
    );
    scoring.expandReachabilityByActiveUnitRangeNative();
    return pickZoneTargetFromCapturablesAndMove(node_list_ptr);
}

/// Advance unit role 3 from GBA ABI (`0x080659D0`).
pub fn advanceUnitRole3Capture() callconv(.c) void {
    if (!abi.enter(0x080659D0)) return;
    const did_lj = advanceUnitRole3CaptureNative();
    finishAbiLongjmpOrReturn(9, did_lj);
}

/// Assign zone target from reachable capturable properties and approach (`0x08065A90`).
pub fn assignZoneTargetAndApproachNative() bool {
    const node_list_ptr = mem.readU32(types.addr.ai_node_list_ptr);
    return pickZoneTargetFromCapturablesAndMove(node_list_ptr);
}

/// Assign zone target and approach from GBA ABI (`0x08065A90`).
pub fn assignZoneTargetAndApproach() callconv(.c) void {
    if (!abi.enter(0x08065A90)) return;
    const did_lj = assignZoneTargetAndApproachNative();
    finishAbiLongjmpOrReturn(9, did_lj);
}

/// Advance unit in AI role state 5 (repair/supply approach, fallback zone target) (`0x08065BFC`).
pub fn advanceUnitRole5SupplyNative() bool {
    const node_list_ptr = mem.readU32(types.addr.ai_node_list_ptr);

    rt.r[13] -%= 8;
    defer rt.r[13] +%= 8;
    const max_mp_ptr = rt.r[13];
    const pos_ptr = rt.r[13] +% 4;

    scoring.initAiAttackRangeCapNative(max_mp_ptr);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeReachableTilesNative(
        mem.readU8(active_unit +% 0x2),
        mem.readU8(active_unit +% 0x3),
        mem.readU8(active_unit +% 0x0),
        mem.readU8(max_mp_ptr),
        0,
    );
    scoring.expandReachabilityByActiveUnitRangeNative();
    scoring.collectReachableFriendlyRepairOrSupplyTilesNative(node_list_ptr);

    mem.writeU16(pos_ptr, 0x270F);
    _ = scoring.popLowestScoreTileIntoOutNative(node_list_ptr, pos_ptr);
    const tx = mem.readU16(pos_ptr);
    if (tx == 0x270F) {
        if (assignZoneTargetAndApproachNative()) return true;
    }
    const ty = mem.readU16(pos_ptr +% 2);
    if (moveToLowestThreatReachableTileNative(tx, ty)) return true;
    return pickBestCoverAlwaysLongjmp();
}

/// Advance unit role 5 from GBA ABI (`0x08065BFC`).
pub fn advanceUnitRole5Supply() callconv(.c) void {
    if (!abi.enter(0x08065BFC)) return;
    const did_lj = advanceUnitRole5SupplyNative();
    finishAbiLongjmpOrReturn(9, did_lj);
}

/// Advance unit in AI role state 6 (highest-threat battle sector & best terrain defense) (`0x08065C74`).
pub fn advanceUnitRole6SectorNative() bool {
    var best_threat: u32 = 1;
    var best_def: i32 = 0;

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const max_mp_ptr = rt.r[13];

    scoring.initAiAttackRangeCapNative(max_mp_ptr);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeReachableTilesNative(
        mem.readU8(active_unit +% 0x2),
        mem.readU8(active_unit +% 0x3),
        mem.readU8(active_unit +% 0x0),
        mem.readU8(max_mp_ptr),
        0,
    );

    const cam = mem.readU32(types.addr.camera_state_ptr);
    const map_w: i32 = mem.readU16(cam +% 0x0);
    const map_h: i32 = mem.readU16(cam +% 0x2);
    const ai_flags = mem.readU8(types.addr.ai_flags_50e4);

    var best_x: u16 = 0x270F;
    var best_y: u16 = 0;

    var y: i32 = 0;
    while (y < map_h) : (y += 1) {
        const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) * 4));
        const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @intCast(y)) * 2));
        const sec_y: u32 = @intCast(@divTrunc(y, 4));
        var x: i32 = 0;
        while (x < map_w) : (x += 1) {
            const reach: i32 = @as(i8, @bitCast(mem.readU8(row_ptr +% @as(u32, @intCast(x)))));
            if (reach < 0) continue;

            const sec_x: u32 = @intCast(@divTrunc(x, 4));
            const sec_addr = types.addr.ai_battle_sector_grid +% (sec_y * 33 * 16) +% (sec_x * 44);
            var threat = mem.readU32(sec_addr +% 0x14) +% mem.readU32(sec_addr +% 0x18) +% mem.readU32(sec_addr +% 0x1C);
            if ((ai_flags & 1) != 0) threat +%= mem.readU32(sec_addr +% 0x20);
            if ((ai_flags & 2) != 0) threat +%= mem.readU32(sec_addr +% 0x24);
            if (best_threat > threat) continue;

            best_threat = threat;
            const cur_active = mem.readU32(types.addr.active_unit_ptr);
            const u_type: u32 = mem.readU8(cur_active +% 0x0);
            const def_bonus: i32 = if (mem.readU8(types.addr.unit_stats_table +% (u_type * 0x70) +% 0x14) == 0x10)
                0
            else blk: {
                const tid = mem.readU8(cam +% types.MapWorkspace.fog_overlay_layer_off +% @as(u32, row_off) +% @as(u32, @intCast(x))) & 0x1F;
                break :blk @as(i8, @bitCast(mem.readU8(types.addr.ai_terrain_defense_bonus_table +% tid)));
            };

            if (def_bonus > best_def) {
                best_def = def_bonus;
                best_x = @intCast(x);
                best_y = @intCast(y);
            }
        }
    }

    if (best_x == 0x270F) {
        if (moveInfantryTowardAvailableLanderNative()) return true;
    }
    if (moveToLowestThreatReachableTileNative(best_x, best_y)) return true;
    return pickBestCoverAlwaysLongjmp();
}

/// Advance unit role 6 from GBA ABI (`0x08065C74`).
pub fn advanceUnitRole6Sector() callconv(.c) void {
    if (!abi.enter(0x08065C74)) return;
    const did_lj = advanceUnitRole6SectorNative();
    finishAbiLongjmpOrReturn(15, did_lj);
}

/// Advance unit in AI role state 7 (approach target army's HQ) (`0x08065E38`).
pub fn advanceUnitRole7HqNative() bool {
    var best_def: i32 = 0;
    var best_hq_dist: i32 = 0xFF;

    const target_army = mem.readU16(types.addr.active_cursor_state);
    if (unit.records.isArmyAliveNative(@truncate(target_army)) == 0 or !unit.records.armyHasHqNative(@truncate(target_army))) {
        return pickBestCoverAlwaysLongjmp();
    }

    const army_ptr = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, target_army) * 0x68);
    const hq_x = mem.readU8(army_ptr +% 0x29);
    const hq_y = mem.readU8(army_ptr +% 0x2A);

    const cam = mem.readU32(types.addr.camera_state_ptr);
    pathfinding.bindReachabilityGridNative(cam +% types.MapWorkspace.ai_target_dist_layer_off);
    // ROM reads uninitialized r9 for unit_type before initAiAttackRangeCap; preserve register parity.
    pathfinding.computeReachableTilesNative(hq_x, hq_y, @truncate(rt.r[9]), 5, 0);

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const max_mp_ptr = rt.r[13];
    scoring.initAiAttackRangeCapNative(max_mp_ptr);

    pathfinding.bindReachabilityGridNative(cam +% types.MapWorkspace.ai_reach_layer_off);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeReachableTilesNative(
        mem.readU8(active_unit +% 0x2),
        mem.readU8(active_unit +% 0x3),
        mem.readU8(active_unit +% 0x0),
        mem.readU8(max_mp_ptr),
        0,
    );

    const map_w: i32 = mem.readU16(cam +% 0x0);
    const map_h: i32 = mem.readU16(cam +% 0x2);
    var best_x: u16 = 0x270F;
    var best_y: u16 = 0;

    var y: i32 = 0;
    while (y < map_h) : (y += 1) {
        const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) * 4));
        const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @intCast(y)) * 2));
        var x: i32 = 0;
        while (x < map_w) : (x += 1) {
            const reach: i32 = @as(i8, @bitCast(mem.readU8(row_ptr +% @as(u32, @intCast(x)))));
            if (reach < 0) continue;
            const tile_idx = @as(u32, row_off) +% @as(u32, @intCast(x));
            const hq_dist_s: i32 = @as(i8, @bitCast(mem.readU8(cam +% types.MapWorkspace.ai_target_dist_layer_off +% tile_idx)));
            if (hq_dist_s <= 0) continue;

            const cur_active = mem.readU32(types.addr.active_unit_ptr);
            const u_type: u32 = mem.readU8(cur_active +% 0x0);
            const def_bonus: i32 = if (mem.readU8(types.addr.unit_stats_table +% (u_type * 0x70) +% 0x14) == 0x10)
                0
            else blk: {
                const tid = mem.readU8(cam +% types.MapWorkspace.fog_overlay_layer_off +% tile_idx) & 0x1F;
                break :blk @as(i8, @bitCast(mem.readU8(types.addr.ai_terrain_defense_bonus_table +% tid)));
            };

            if (best_def > def_bonus) continue;
            if (hq_dist_s < best_hq_dist) {
                best_def = def_bonus;
                best_hq_dist = mem.readU8(cam +% types.MapWorkspace.ai_target_dist_layer_off +% tile_idx);
                best_x = @intCast(x);
                best_y = @intCast(y);
            }
        }
    }

    if (best_x == 0x270F) {
        return pickBestCoverAlwaysLongjmp();
    }
    if (moveToLowestThreatReachableTileNative(best_x, best_y)) return true;
    return pickBestCoverAlwaysLongjmp();
}

/// Advance unit role 7 from GBA ABI (`0x08065E38`).
pub fn advanceUnitRole7Hq() callconv(.c) void {
    if (!abi.enter(0x08065E38)) return;
    const did_lj = advanceUnitRole7HqNative();
    finishAbiLongjmpOrReturn(16, did_lj);
}

/// Move naval unit toward nearest coastal Port/Sea/Shoal tile reachable from `(pos_ptr.x, pos_ptr.y)` (`0x0805FF6C`).
pub fn moveToNearestCoastalPortOrShoalNative(pos_ptr: u32) bool {
    const px = mem.readU16(pos_ptr);
    const py = mem.readU16(pos_ptr +% 2);
    pathfinding.computeReachableTilesNative(@truncate(px), @truncate(py), 0x10, 7, 0);

    const cam = mem.readU32(types.addr.camera_state_ptr);
    const map_w: i32 = mem.readU16(cam +% 0x0);
    const map_h: i32 = mem.readU16(cam +% 0x2);

    var best_cost: i32 = 0x78;
    var best_x: u16 = 0x270F;
    var best_y: u16 = 0;

    var y: i32 = 0;
    while (y < map_h) : (y += 1) {
        const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) * 4));
        const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @intCast(y)) * 2));
        var x: i32 = 0;
        while (x < map_w) : (x += 1) {
            const reach: i32 = @as(i8, @bitCast(mem.readU8(row_ptr +% @as(u32, @intCast(x)))));
            if (reach < 0 or reach >= best_cost) continue;
            const tid = mem.readU8(cam +% types.MapWorkspace.fog_overlay_layer_off +% @as(u32, row_off) +% @as(u32, @intCast(x))) & 0x1F;
            if (tid == 0x0B or tid == 0x07 or tid == 0x0D) {
                best_cost = reach;
                best_x = @intCast(x);
                best_y = @intCast(y);
            }
        }
    }

    if (best_x == 0x270F) {
        return pickBestCoverAlwaysLongjmp();
    }
    return moveToLowestThreatReachableTileNative(best_x, best_y);
}

/// Move naval unit to coastal port or shoal from GBA ABI (`0x0805FF6C`).
pub fn moveToNearestCoastalPortOrShoal() callconv(.c) void {
    if (!abi.enter(0x0805FF6C)) return;
    const did_lj = moveToNearestCoastalPortOrShoalNative(rt.r[0]);
    finishAbiLongjmpOrReturn(27, did_lj);
}

/// Retreat or move toward lowest `ai_target_dist_layer` reachable safe stop tile (`0x080602D8`).
pub fn retreatOrMoveTowardTargetDistNative() bool {
    const max_loss_ptr = mem.readU32(types.addr.ai_max_counter_loss_ptr);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const hp_mod = mem.readU8(active_unit +% 0xA) % 100;
    const max_loss = mem.readU8(max_loss_ptr +% 1);

    var threat_mask: u8 = 0;
    if (max_loss >= hp_mod) {
        scoring.rebuildAiEnemyDangerMapNative();
        const u_type: u32 = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
        threat_mask = mem.readU8(types.addr.unit_stats_table +% (u_type * 0x70) +% 0x17);
    }

    const cam = mem.readU32(types.addr.camera_state_ptr);
    pathfinding.bindReachabilityGridNative(cam +% types.MapWorkspace.ai_reach_layer_off);
    pathfinding.computeUnitReachableTilesNative(mem.readU32(types.addr.active_unit_ptr));

    const cur_active = mem.readU32(types.addr.active_unit_ptr);
    const ux = mem.readU8(cur_active +% 0x2);
    const uy = mem.readU8(cur_active +% 0x3);
    const cur_row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, uy) * 2));
    var best_dist: i16 = @as(i8, @bitCast(mem.readU8(cam +% types.MapWorkspace.ai_target_dist_layer_off +% @as(u32, cur_row_off) +% ux)));
    var best_x: i16 = -1;
    var best_y: i16 = 0;

    const map_w: i32 = mem.readU16(cam +% 0x0);
    const map_h: i32 = mem.readU16(cam +% 0x2);

    var y: i32 = 0;
    while (y < map_h) : (y += 1) {
        const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) * 4));
        const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @intCast(y)) * 2));
        var x: i32 = 0;
        while (x < map_w) : (x += 1) {
            const reach: i32 = @as(i8, @bitCast(mem.readU8(row_ptr +% @as(u32, @intCast(x)))));
            if (reach < 0) continue;
            const tile_idx = @as(u32, row_off) +% @as(u32, @intCast(x));
            const cand_dist: i16 = mem.readU8(cam +% types.MapWorkspace.ai_target_dist_layer_off +% tile_idx);
            if (cand_dist > best_dist) continue;
            if ((mem.readU8(cam +% types.MapWorkspace.ai_threat_layer_off +% tile_idx) & threat_mask) != 0) continue;
            if (scoring.canActiveUnitStopOnTileNative(@intCast(x), @intCast(y)) == 0) continue;
            if ((mem.readU8(cam +% types.MapWorkspace.fog_overlay_layer_off +% tile_idx) & 0x1F) == 0x0B) continue;

            best_dist = @as(i8, @bitCast(mem.readU8(cam +% types.MapWorkspace.ai_target_dist_layer_off +% tile_idx)));
            best_x = @intCast(x);
            best_y = @intCast(y);
        }
    }

    if (best_x >= 0) {
        return commitAiActionRunsLongjmp(@intCast(best_x), @intCast(best_y), 2, 0, 0);
    }

    if ((mem.readU8(types.addr.ai_flags_5008) & 2) != 0) {
        const cur_max = mem.readU8(mem.readU32(types.addr.ai_max_counter_loss_ptr) +% 1);
        const cur_hp_mod = mem.readU8(mem.readU32(types.addr.active_unit_ptr) +% 0xA) % 100;
        if (cur_max > cur_hp_mod) {
            if (scoring.retreatFromDangerOrPickCoverNative()) return true;
        }
    }
    return pickBestCoverAlwaysLongjmp();
}

/// Retreat or move toward target distance from GBA ABI (`0x080602D8`).
pub fn retreatOrMoveTowardTargetDist() callconv(.c) void {
    if (!abi.enter(0x080602D8)) return;
    const did_lj = retreatOrMoveTowardTargetDistNative();
    finishAbiLongjmpOrReturn(18, did_lj);
}

/// Advance unit in AI role state 1 (nearest enemy HQ approach) (`0x08065870`).
pub fn advanceUnitRole1HqNative() bool {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const u_type = mem.readU8(active_unit +% 0x0);
    const is_naval = mem.readU8(types.addr.unit_stats_table +% (@as(u32, u_type) * 0x70) +% 0x14) == 0x20;
    const eff_type: u8 = if (is_naval) 0x11 else u_type;

    rt.r[13] -%= 8;
    defer rt.r[13] +%= 8;
    const max_mp_ptr = rt.r[13];
    const pos_ptr = rt.r[13] +% 4;

    scoring.initAiAttackRangeCapNative(max_mp_ptr);
    pathfinding.computeReachableTilesNative(
        mem.readU8(active_unit +% 0x2),
        mem.readU8(active_unit +% 0x3),
        eff_type,
        mem.readU8(max_mp_ptr),
        0,
    );
    scoring.expandReachabilityByActiveUnitRangeNative();

    if (scoring.findNearestEnemyHqTileNative(pos_ptr) == -1) {
        if (moveInfantryTowardAvailableLanderNative()) return true;
        return pickBestCoverAlwaysLongjmp();
    }

    const cur_type = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
    if (mem.readU8(types.addr.unit_stats_table +% (@as(u32, cur_type) * 0x70) +% 0x14) == 0x20) {
        if (moveToNearestCoastalPortOrShoalNative(pos_ptr)) return true;
    } else {
        if (moveToLowestThreatReachableTileNative(mem.readU16(pos_ptr), mem.readU16(pos_ptr +% 2))) return true;
    }
    return pickBestCoverAlwaysLongjmp();
}

/// Advance unit role 1 from GBA ABI (`0x08065870`).
pub fn advanceUnitRole1Hq() callconv(.c) void {
    if (!abi.enter(0x08065870)) return;
    const did_lj = advanceUnitRole1HqNative();
    finishAbiLongjmpOrReturn(16, did_lj);
}

/// Advance unit in AI role state 4 (high-damage targets & target-dist retreat/approach) (`0x08065B30`).
pub fn advanceUnitRole4AttackNative() bool {
    const node_list_ptr = mem.readU32(types.addr.ai_node_list_ptr);

    rt.r[13] -%= 8;
    defer rt.r[13] +%= 8;
    const max_mp_ptr = rt.r[13];
    const pos_ptr = rt.r[13] +% 4;

    scoring.initAiAttackRangeCapNative(max_mp_ptr);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeReachableTilesNative(
        mem.readU8(active_unit +% 0x2),
        mem.readU8(active_unit +% 0x3),
        mem.readU8(active_unit +% 0x0),
        mem.readU8(max_mp_ptr),
        0,
    );
    scoring.expandReachabilityByActiveUnitRangeNative();
    scoring.collectReachableHighDamageTargetsNative(node_list_ptr);

    mem.writeU16(pos_ptr, 0x270F);
    _ = scoring.popLowestScoreTileIntoOutNative(node_list_ptr, pos_ptr);
    const tx = mem.readU16(pos_ptr);
    const ty = mem.readU16(pos_ptr +% 2);
    if (tx == 0x270F) {
        if (moveInfantryTowardAvailableLanderNative()) return true;
    } else {
        const reach: i32 = @as(i8, @bitCast(mem.readU8(mem.readU32(types.addr.reachability_rows +% (@as(u32, ty) * 4)) +% tx)));
        if (reach <= 0x79) {
            if (moveToLowestThreatReachableTileNative(tx, ty)) return true;
        }
    }

    const cam = mem.readU32(types.addr.camera_state_ptr);
    pathfinding.bindReachabilityGridNative(cam +% types.MapWorkspace.ai_target_dist_layer_off);
    pathfinding.computeReachableTilesNative(@truncate(mem.readU16(pos_ptr)), @truncate(mem.readU16(pos_ptr +% 2)), 0x10, 0x78, 0);
    if (retreatOrMoveTowardTargetDistNative()) return true;
    return pickBestCoverAlwaysLongjmp();
}

/// Advance unit role 4 from GBA ABI (`0x08065B30`).
pub fn advanceUnitRole4Attack() callconv(.c) void {
    if (!abi.enter(0x08065B30)) return;
    const did_lj = advanceUnitRole4AttackNative();
    finishAbiLongjmpOrReturn(9, did_lj);
}

/// Dispatch AI unit movement/action planner by `active_unit.role_state` (`0..7`) (`0x08066040`).
pub fn advanceAiUnitByStateNative() bool {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    var state = mem.readU8(active_unit +% 0xB);
    if (state > 7) {
        state = 1;
        mem.writeU8(active_unit +% 0xB, 1);
    }
    return switch (state) {
        0 => false,
        1 => advanceUnitRole1HqNative(),
        2 => advanceUnitRole2TransportNative(),
        3 => advanceUnitRole3CaptureNative(),
        4 => advanceUnitRole4AttackNative(),
        5 => advanceUnitRole5SupplyNative(),
        6 => advanceUnitRole6SectorNative(),
        7 => advanceUnitRole7HqNative(),
        else => unreachable,
    };
}

/// Dispatch AI unit by state from GBA ABI (`0x08066040`).
pub fn advanceAiUnitByState() callconv(.c) void {
    if (!abi.enter(0x08066040)) return;
    const did_lj = advanceAiUnitByStateNative();
    finishAbiLongjmpOrReturn(8, did_lj);
}

fn enterVoidAbi(addr: u32) bool {
    if (!abi.enter(addr)) return false;
    if (comptime !hal.config.is_native) abi.pushLr();
    return true;
}

fn exitVoidAbiWith(comptime Ops: type, fetches_count: u32, ok: bool) void {
    if (!ok) return;
    if (comptime hal.config.is_native) {
        Ops.retLr();
    } else {
        Ops.fetches(fetches_count);
        Ops.popReturn();
    }
}

pub fn exitVoidAbi(fetches_count: u32, ok: bool) void {
    exitVoidAbiWith(abi, fetches_count, ok);
}

/// Copy `ai_scratch_50f0` into `action_cmd_packet_buf` and submit via `0x08031BA0` (`0x0806447C`).
fn submitAiActionPacketImpl() bool {
    const dst = types.addr.action_cmd_packet_buf;
    const src = types.addr.ai_scratch_50f0;
    mem.writeU8(dst +% 0x0, mem.readU8(src +% 0x0));
    mem.writeU8(dst +% 0x2, mem.readU8(src +% 0x2));
    mem.writeU8(dst +% 0x3, mem.readU8(src +% 0x3));
    mem.writeU8(dst +% 0x4, mem.readU8(src +% 0x4));
    mem.writeU8(dst +% 0x5, mem.readU8(src +% 0x5));
    mem.writeU8(dst +% 0x1, mem.readU8(src +% 0x1));
    mem.writeU32(dst +% 0x8, mem.readU32(src +% 0x8));
    mem.writeU8(dst +% 0x6, mem.readU8(src +% 0x6));
    mem.writeU8(dst +% 0x7, mem.readU8(src +% 0x7));
    mem.writeU8(dst +% 0x12, mem.readU8(src +% 0x12));
    var i: u32 = 0;
    while (i <= 5) : (i += 1) {
        mem.writeU8(dst +% 0xC +% i, mem.readU8(src +% 0xC +% i));
    }
    rt.r[0] = dst;
    return callExternalVoidAbi(0x0803_1BA1, 0x0806_44C9);
}

pub fn submitAiActionPacketNative() void {
    _ = submitAiActionPacketImpl();
}

/// Submit AI action packet from GBA ABI (`0x0806447C`).
pub fn submitAiActionPacket() callconv(.c) void {
    if (!enterVoidAbi(0x0806447C)) return;
    const ok = submitAiActionPacketImpl();
    exitVoidAbi(94, ok);
}

/// Guard friendly property if threatened or commit best attack when counter-loss/power allows (`0x080648A8`).
pub fn guardPropertyOrCommitAiAttackNative() bool {
    if (guardEmptyFriendlyPropertyNative()) return true;
    const max_loss_0 = mem.readU8(mem.readU32(types.addr.ai_max_counter_loss_ptr));
    const hp_mod: u8 = @truncate(mem.readU8(mem.readU32(types.addr.active_unit_ptr) +% 0x0A) % 100);
    if (max_loss_0 <= hp_mod) {
        const army_slot = mem.readU8(types.addr.active_cursor_state);
        const active_flag: u16 = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), army_slot) +% @offsetOf(types.UnitEntity, "active_flag"));
        if (active_flag == 0) return false;
    }
    return selectAndCommitBestAiAttackNative();
}

/// Guard property or commit AI attack from GBA ABI (`0x080648A8`).
pub fn guardPropertyOrCommitAiAttack() callconv(.c) void {
    if (!abi.enter(0x080648A8)) return;
    if (comptime !hal.config.is_native) abi.pushLr();
    const did_lj = guardPropertyOrCommitAiAttackNative();
    finishActionDispatchAbi(31, if (did_lj) .committed_longjmp else .no_action);
}

/// Evaluate CO-specific AI power readiness predicate and activate CO Power when ready (`0x0806490C`).
fn tryActivateAiCoPowerImpl() bool {
    const army_slot = mem.readU8(types.addr.active_cursor_state);
    if (co.isCoPowerReadyNative(army_slot) == 0) return true;

    const army_slot_u16 = mem.readU16(types.addr.active_cursor_state);
    const entity = mem.entitySlotAddr(mem.entityTableBase(), army_slot_u16);
    const co_id = mem.readU8(entity +% @offsetOf(types.UnitEntity, "co_id"));
    const handler_ptr = mem.readU32(types.CoPower.entryAddr(co_id) +% types.CoPower.ai_power_check_fn_off);
    if (handler_ptr == 0) return true;

    const check_ret: u8 = switch (handler_ptr & ~@as(u32, 1)) {
        0x0806_3298 => @intFromBool(mem.readU32(types.addr.ai_co_power_counter) <= 1),
        0x0806_32AC => scoring.consumeAiCoPowerDelayFlagNative(),
        0x0806_32C4 => scoring.shouldAiUseHealCoPowerNative(),
        0x0806_3324 => scoring.shouldAiUseWeatherCoPowerNative(),
        else => blk: {
            const saved_lr = rt.r[14];
            dispatch.awre_cpu_bx(handler_ptr);
            rt.r[14] = saved_lr;
            break :blk @as(u8, @truncate(rt.r[0]));
        },
    };
    if (check_ret != 1) return true;

    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = 0xE;
        rt.r[1] = 0;
        rt.r[2] = mem.readU8(types.addr.active_cursor_state);
        rt.r[3] = 0;
        if (!callAbiPreservingLr(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0806_4963)) return false;
    }

    rt.r[0] = mem.readU8(types.addr.active_cursor_state);
    return callAbiPreservingLr(unit.overlay.unitClearByte24AndRefreshAbi, 0x0806_4969);
}

pub fn tryActivateAiCoPowerNative() void {
    _ = tryActivateAiCoPowerImpl();
}

/// Try activating AI CO Power from GBA ABI (`0x0806490C`).
pub fn tryActivateAiCoPower() callconv(.c) void {
    if (!enterVoidAbi(0x0806490C)) return;
    const ok = tryActivateAiCoPowerImpl();
    exitVoidAbi(32, ok);
}

fn planEmptyTransportUnitActionImpl() ActionDispatchResult {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    if ((mem.readU8(active_unit +% 9) & 0xC0) != 0) return .no_action;
    return switch (mem.readU8(active_unit +% 0)) {
        0x07 => callExternalAiLongjmpAbi(0x0806_05AD, 0x0806_49A5),
        0x14 => callExternalAiLongjmpAbi(0x0806_0671, 0x0806_49AB),
        else => .no_action,
    };
}

/// Dispatch empty APC (`0x07`) or T-Copter (`0x14`) action planner (`0x08064980`).
pub fn planEmptyTransportUnitActionNative() bool {
    return planEmptyTransportUnitActionImpl() != .no_action;
}

/// Plan empty transport unit action from GBA ABI (`0x08064980`).
pub fn planEmptyTransportUnitAction() callconv(.c) void {
    if (!abi.enter(0x08064980)) return;
    if (comptime !hal.config.is_native) abi.pushLr();
    const outcome = planEmptyTransportUnitActionImpl();
    finishActionDispatchAbi(19, outcome);
}

fn planLoadedTransportUnitActionImpl() ActionDispatchResult {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    if ((mem.readU8(active_unit +% 9) & 0xC0) == 0) return .no_action;
    return switch (mem.readU8(active_unit +% 0)) {
        0x07 => callExternalAiLongjmpAbi(0x0806_0709, 0x0806_4C7D),
        0x14 => callExternalAiLongjmpAbi(0x0806_07C5, 0x0806_4C83),
        else => .no_action,
    };
}

/// Dispatch loaded APC (`0x07`) or T-Copter (`0x14`) action planner (`0x08064C58`).
pub fn planLoadedTransportUnitActionNative() bool {
    return planLoadedTransportUnitActionImpl() != .no_action;
}

/// Plan loaded transport unit action from GBA ABI (`0x08064C58`).
pub fn planLoadedTransportUnitAction() callconv(.c) void {
    if (!abi.enter(0x08064C58)) return;
    if (comptime !hal.config.is_native) abi.pushLr();
    const outcome = planLoadedTransportUnitActionImpl();
    finishActionDispatchAbi(19, outcome);
}

/// Plan Infantry/Mech action: merge, capture, attack, transport boarding, or Lander approach (`0x08064C94`).
pub fn planInfantryUnitActionNative() bool {
    if (mergeDamagedUnitNative()) return true;
    if (captureBestPropertyOrWaitNative()) return true;

    const max_loss_0 = mem.readU8(mem.readU32(types.addr.ai_max_counter_loss_ptr));
    const hp_mod: u8 = @truncate(mem.readU8(mem.readU32(types.addr.active_unit_ptr) +% 0x0A) % 100);
    var should_attack = max_loss_0 < hp_mod;
    if (!should_attack) {
        const army_slot = mem.readU8(types.addr.active_cursor_state);
        const active_flag: u16 = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), army_slot) +% @offsetOf(types.UnitEntity, "active_flag"));
        should_attack = active_flag != 0;
    }
    if (should_attack) {
        if (selectAndCommitBestAiAttackNative()) return true;
    }

    rt.r[13] -%= 8;
    defer rt.r[13] +%= 8;
    const max_mp_ptr = rt.r[13];
    const pos_ptr = rt.r[13] +% 4;

    scoring.initAiAttackRangeCapNative(max_mp_ptr);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeReachableTilesNative(
        mem.readU8(active_unit +% 2),
        mem.readU8(active_unit +% 3),
        mem.readU8(active_unit +% 0),
        mem.readU8(max_mp_ptr),
        0,
    );
    _ = callExternalVoidAbi(0x0802_5DFD, 0x0806_4CF1);

    const unit_cnt: i32 = @bitCast(scoring.countActiveArmyUnitsByClassNative(1));
    const denom: i32 = @intCast(mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 9));
    const limit = math.divSigned32(unit_cnt, denom);
    const target_ptr = scoring.popNextAvailableAiTargetGroupNative(limit, 0);

    if (target_ptr != 0) {
        const cur_unit = mem.readU32(types.addr.active_unit_ptr);
        mem.writeU8(cur_unit +% 9, mem.readU8(cur_unit +% 9) & ~@as(u8, 0x38));
        const tx = mem.readU8(target_ptr +% 1);
        const ty = mem.readU8(target_ptr +% 2);
        if ((mem.readU8(types.addr.ai_flags_50e4) & 1) != 0) {
            if (tryBoardTransportOrApproachNative(tx, ty, 0x14, 2)) return true;
        } else {
            if (tryBoardTransportOrApproachNative(tx, ty, 7, 1)) return true;
        }
        return moveToLowestThreatReachableTileNative(tx, ty);
    }

    if ((mem.readU8(types.addr.ai_flags_50e4) & 1) == 0) {
        return moveInfantryTowardAvailableLanderNative();
    }

    const cur_unit = mem.readU32(types.addr.active_unit_ptr);
    mem.writeU8(cur_unit +% 9, (mem.readU8(cur_unit +% 9) & ~@as(u8, 0x38)) | 0x10);
    if (findAndCommitTransportLoadNative()) return true;

    const u_for_air = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeReachableTilesNative(mem.readU8(u_for_air +% 2), mem.readU8(u_for_air +% 3), 0x14, 0x78, 0);
    if (scoring.collectReachableCapturablePropertiesNative(mem.readU32(types.addr.ai_node_list_ptr)) == 0) {
        return moveInfantryTowardAvailableLanderNative();
    }

    const u_for_tcopter = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeReachableTilesNative(
        mem.readU8(u_for_tcopter +% 2),
        mem.readU8(u_for_tcopter +% 3),
        mem.readU8(u_for_tcopter +% 0),
        0x78,
        0xFFFF,
    );
    mem.writeU16(pos_ptr, 0x270F);
    scoring.findReachableEmptyTransportCopterTileNative(pos_ptr);
    const px = mem.readU16(pos_ptr);
    if (px == 0x270F) {
        return moveInfantryTowardAvailableLanderNative();
    }
    return moveToLowestThreatReachableTileNative(px, mem.readU16(pos_ptr +% 2));
}

/// Plan Infantry unit action from GBA ABI (`0x08064C94`).
pub fn planInfantryUnitAction() callconv(.c) void {
    if (!abi.enter(0x08064C94)) return;
    if (comptime !hal.config.is_native) abi.pushLr();
    const did_lj = planInfantryUnitActionNative();
    finishActionDispatchAbi(27, if (did_lj) .committed_longjmp else .no_action);
}

/// Move empty Lander toward best coastal facility in production queue, else wait in best cover (`0x08064F30`).
pub fn moveLanderTowardTargetPropertyOrCoverNative() bool {
    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const pos_ptr = rt.r[13];

    var best_dist: i16 = 0x7FFF;
    mem.writeU16(pos_ptr, 0x270F);

    const cnt = scoring.buildAiProductionFacilityQueueNative();
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const ux = mem.readU8(active_unit +% 2);
    const uy = mem.readU8(active_unit +% 3);

    var i: i32 = 0;
    while (i < cnt) : (i += 1) {
        const queue_base = mem.readU32(types.addr.ai_build_queue_ptr);
        const entry = queue_base +% (@as(u32, @intCast(i)) << 2);
        if (mem.readU8(entry +% 2) != 6) continue;

        const ex = mem.readU8(entry +% 0);
        const ey = mem.readU8(entry +% 1);
        pathfinding.computeReachableTilesNative(ex, ey, 0x17, 0x78, 0);

        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, uy) << 2));
        const dist: i8 = mem.readI8(reach_row +% ux);
        if (dist < best_dist) {
            best_dist = dist;
            mem.writeU16(pos_ptr, ex);
            mem.writeU16(pos_ptr +% 2, ey);
        }
    }

    const best_x = mem.readU16(pos_ptr);
    if (best_x == 0x270F) {
        return pickBestCoverAlwaysLongjmp();
    }

    const ws = mem.cameraStateAddr();
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_target_dist_layer_off);
    pathfinding.computeReachableTilesNative(@truncate(best_x), @truncate(mem.readU16(pos_ptr +% 2)), 0x17, 0x78, 0);
    return retreatOrMoveTowardTargetDistNative();
}

/// Move Lander toward target property or cover from GBA ABI (`0x08064F30`).
pub fn moveLanderTowardTargetPropertyOrCover() callconv(.c) void {
    if (!abi.enter(0x08064F30)) return;
    if (comptime !hal.config.is_native) abi.pushLr();
    const did_lj = moveLanderTowardTargetPropertyOrCoverNative();
    finishActionDispatchAbi(30, if (did_lj) .committed_longjmp else .no_action);
}

fn planLanderUnitActionImpl() ActionDispatchResult {
    const ws = mem.cameraStateAddr();
    const node_list = mem.readU32(types.addr.ai_node_list_ptr);
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    if ((mem.readU8(active_unit +% 9) & 0xC0) != 0) {
        return callExternalAiLongjmpAbi(0x0806_2525, 0x0806_4F29);
    }

    pathfinding.computeReachableTilesNative(
        mem.readU8(active_unit +% 2),
        mem.readU8(active_unit +% 3),
        mem.readU8(active_unit +% 0),
        0x78,
        1,
    );
    pathfinding.expandReachableFrontierNative(0x79);
    scoring.collectReachableCargoPickupUnitsNative(node_list);

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const pos_ptr = rt.r[13];

    while (true) {
        mem.writeU16(pos_ptr, 0x270F);
        _ = scoring.popLowestScoreTileIntoOutNative(node_list, pos_ptr);
        const px = mem.readU16(pos_ptr);
        if (px == 0x270F) {
            _ = moveLanderTowardTargetPropertyOrCoverNative();
            return .committed_longjmp;
        }
        const py = mem.readU16(pos_ptr +% 2);
        const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, py));
        const uid = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, @as(u32, row_off) +% px));
        const assigned_addr = types.addr.ai_unit_assigned_flags +% (uid & 0x3F);
        mem.writeU8(assigned_addr, mem.readU8(assigned_addr) +% 1);

        const found = scoring.findAdjacentShoreOrPortTileNative(@intCast(px), @intCast(py), pos_ptr);
        if (found != 1) continue;

        const sx = mem.readU16(pos_ptr);
        const sy = mem.readU16(pos_ptr +% 2);
        const cur_unit = mem.readU32(types.addr.active_unit_ptr);
        pathfinding.computeReachableTilesNative(@truncate(sx), @truncate(sy), mem.readU8(cur_unit +% 0), 0x78, 1);
        const ux = mem.readU8(cur_unit +% 2);
        const uy = mem.readU8(cur_unit +% 3);
        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, uy) << 2));
        const reach_cost: i32 = mem.readI8(reach_row +% ux);
        const move_range: i32 = @intCast(scoring.getUnitEffectiveMoveRangeNative(cur_unit));
        if (reach_cost > move_range) {
            _ = moveToLowestThreatReachableTileNative(sx, sy);
        } else {
            _ = commitAiActionRunsLongjmp(sx, sy, 2, 0, 0);
        }
        return .committed_longjmp;
    }
}

/// Plan Lander unit action: loaded unload planner (`0x08062524`) or empty cargo pickup/approach (`0x08064DF4`).
pub fn planLanderUnitActionNative() bool {
    return planLanderUnitActionImpl() != .no_action;
}

/// Plan Lander unit action from GBA ABI (`0x08064DF4`).
pub fn planLanderUnitAction() callconv(.c) void {
    if (!abi.enter(0x08064DF4)) return;
    if (comptime !hal.config.is_native) abi.pushLr();
    const outcome = planLanderUnitActionImpl();
    finishActionDispatchAbi(33, outcome);
}

/// Focus camera on cargo-unload target unit if visible in fog layer 1, or advance substate (`0x08066BB4`).
fn focusAiActionTargetOrAdvanceSubstateImpl() bool {
    const ws = mem.cameraStateAddr();
    const uid = mem.readU8(types.addr.ai_scratch_50f0 +% 6);
    const u = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, uid) *% @as(u32, types.unit_record_stride);
    const ux = mem.readU8(u +% 2);
    const uy = mem.readU8(u +% 3);
    const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, uy));
    const vis = mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% row_off +% ux);
    if (vis == 0) {
        mem.writeU16(types.addr.ai_action_substate_5010, 3);
        return true;
    }
    rt.r[0] = ux;
    rt.r[1] = uy;
    if (!callExternalVoidAbi(0x0802_928D, 0x0806_6BEF)) return false;
    mem.writeU32(types.addr.ai_prod_denom_5104, 0);
    mem.writeU16(types.addr.ai_action_substate_5010, 4);
    return true;
}

pub fn focusAiActionTargetOrAdvanceSubstateNative() void {
    _ = focusAiActionTargetOrAdvanceSubstateImpl();
}

/// Focus AI action target or advance substate from GBA ABI (`0x08066BB4`).
pub fn focusAiActionTargetOrAdvanceSubstate() callconv(.c) void {
    if (!enterVoidAbi(0x08066BB4)) return;
    const ok = focusAiActionTargetOrAdvanceSubstateImpl();
    exitVoidAbi(47, ok);
}

/// Pan camera toward target unit and advance substate when timeout (>30) or button A pressed (`0x08066C28`).
fn panCameraToAiTargetUnitImpl() bool {
    const uid = mem.readU8(types.addr.ai_scratch_50f0 +% 6);
    const u = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, uid) *% @as(u32, types.unit_record_stride);
    mem.writeU16(types.addr.cursor_tile_x, mem.readU8(u +% 2));
    mem.writeU16(types.addr.cursor_tile_y, mem.readU8(u +% 3));
    rt.r[0] = 2;
    if (!callAbiPreservingLr(map.overlay.mapPanCameraTowardsCursorAbi, 0x0806_6C4B)) return false;

    const denom: i32 = @bitCast(mem.readU32(types.addr.ai_prod_denom_5104) +% 1);
    mem.writeU32(types.addr.ai_prod_denom_5104, @bitCast(denom));
    const key_ptr = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    if (denom > 0x1E or (mem.readU16(key_ptr) & 1) != 0) {
        mem.writeU16(types.addr.ai_action_substate_5010, 3);
    }
    return true;
}

pub fn panCameraToAiTargetUnitNative() void {
    _ = panCameraToAiTargetUnitImpl();
}

/// Pan camera to AI target unit from GBA ABI (`0x08066C28`).
pub fn panCameraToAiTargetUnit() callconv(.c) void {
    if (!enterVoidAbi(0x08066C28)) return;
    const ok = panCameraToAiTargetUnitImpl();
    exitVoidAbi(41, ok);
}

/// Finalize AI unit move substate once `battle_lock_b == 0`, clearing unload procs (`0x08066D00`).
fn finalizeAiUnitMoveSubstateImpl() bool {
    const lock = mem.readI16(types.addr.battle_lock_b);
    if (lock != 0) return true;

    const slot0 = mem.readI16(types.addr.ai_unload_proc_slots);
    if (slot0 != 0) {
        rt.r[0] = @bitCast(@as(i32, slot0));
        if (!callExternalVoidAbi(0x0803_6845, 0x0806_6D1B)) return false;
    }
    const slot1 = mem.readI16(types.addr.ai_unload_proc_slots +% 2);
    if (slot1 != 0) {
        rt.r[0] = @bitCast(@as(i32, slot1));
        if (!callExternalVoidAbi(0x0803_6845, 0x0806_6D27)) return false;
    }
    if (!callExternalVoidAbi(0x0802_6061, 0x0806_6D2B)) return false;

    mem.writeU16(types.addr.ai_state_51b0, 2);
    mem.writeU16(types.addr.ai_action_substate_5010, @truncate(@as(u16, @bitCast(lock))));
    return true;
}

pub fn finalizeAiUnitMoveSubstateNative() void {
    _ = finalizeAiUnitMoveSubstateImpl();
}

/// Finalize AI unit move substate from GBA ABI (`0x08066D00`).
pub fn finalizeAiUnitMoveSubstate() callconv(.c) void {
    if (!enterVoidAbi(0x08066D00)) return;
    const ok = finalizeAiUnitMoveSubstateImpl();
    exitVoidAbi(37, ok);
}

/// Spawn cargo unload animation or step animation for cargo slot `0..1` (`0x08066D64`).
fn spawnCargoSlotUnloadAnimImpl(slot: u8) bool {
    const slot_idx: u32 = slot;
    const proc_slot_addr = types.addr.ai_unload_proc_slots +% (slot_idx << 1);
    mem.writeU16(proc_slot_addr, 0);

    const param = mem.readU8(types.addr.ai_scratch_50f0 +% 6 +% slot_idx);
    if (param == 0) return true;

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const cargo_unit_idx = mem.readU8(active_unit +% 7 +% slot_idx);
    const cargo_unit = unit_list +% @as(u32, cargo_unit_idx) *% @as(u32, types.unit_record_stride);
    const cargo_type = mem.readU8(cargo_unit +% 0);
    const army_idx: u32 = (types.UnitRecord.unitIndexFromOffset(active_unit -% unit_list) & 0xC0) >> 6;
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);

    if (param == 5) {
        mem.writeU8(types.addr.path_step_buf +% 0, 0x0A);
        mem.writeU8(types.addr.path_step_buf +% 1, 0xFF);
        rt.r[13] -%= 4;
        defer rt.r[13] +%= 4;
        mem.writeU32(rt.r[13], types.addr.path_step_buf);
        rt.r[0] = tx;
        rt.r[1] = ty;
        rt.r[2] = army_idx;
        rt.r[3] = cargo_type;
        return callExternalVoidAbi(0x0803_67BD, 0x0806_6DD3);
    }

    const dir_idx: u16 = param -% 1;
    mem.writeU16(types.addr.unload_dir_idx, dir_idx);
    const steps_ptr = types.addr.ai_unload_dir_steps_table +% @as(u32, @intCast(@as(i32, @as(i16, @bitCast(dir_idx))) << 1));
    const proc_idx: u16 = blk: {
        rt.r[13] -%= 4;
        defer rt.r[13] +%= 4;
        mem.writeU32(rt.r[13], steps_ptr);
        rt.r[0] = tx;
        rt.r[1] = ty;
        rt.r[2] = army_idx;
        rt.r[3] = cargo_type;
        if (!callExternalVoidAbi(0x0803_67BD, 0x0806_6E43)) return false;
        break :blk @truncate(rt.r[0]);
    };

    mem.writeU16(proc_slot_addr, proc_idx);
    unit.records.unloadCargoSlotNative(@intCast(slot));
    mem.writeU32(types.addr.ai_cargo_unload_count_51a4, mem.readU32(types.addr.ai_cargo_unload_count_51a4) +% 1);
    rt.r[0] = cargo_type;
    return callExternalVoidAbi(0x0802_9B09, 0x0806_6E59);
}

pub fn spawnCargoSlotUnloadAnimNative(slot: u8) void {
    _ = spawnCargoSlotUnloadAnimImpl(slot);
}

/// Spawn cargo slot unload anim from GBA ABI `r0 = slot` (`0x08066D64`).
pub fn spawnCargoSlotUnloadAnim() callconv(.c) void {
    if (!enterVoidAbi(0x08066D64)) return;
    const ok = spawnCargoSlotUnloadAnimImpl(@truncate(rt.r[0]));
    exitVoidAbi(90, ok);
}

fn isScratchMetaAction(action: u8) bool {
    return switch (action) {
        1, 0xC, 0xD, 0xE, 0xF, 0x10, 0x11 => true,
        else => false,
    };
}

/// Initialize AI action execution from `ai_scratch_50f0` and pan camera to acting unit (`0x08066818`).
fn startAiUnitActionExecutionImpl() bool {
    const scratch = types.addr.ai_scratch_50f0;
    mem.writeU32(types.addr.rng_seed, mem.readU32(scratch +% 8));
    const action = mem.readU8(scratch +% 0);

    if (isScratchMetaAction(action)) {
        if (action == 0xF) {
            const unit_idx = mem.readU8(scratch +% 1);
            mem.writeU8(types.addr.selected_unit_idx, unit_idx);
            const active_unit = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, unit_idx) *% @as(u32, types.unit_record_stride);
            mem.writeU32(types.addr.active_unit_ptr, active_unit);
            const cur_fuel = mem.readU8(active_unit +% 6);
            mem.writeU8(active_unit +% 6, (cur_fuel & 0x80) | (mem.readU8(scratch +% 0x12) & 0x7F));
        } else if (action == 0x10) {
            const unit_idx = mem.readU8(scratch +% 1);
            mem.writeU8(types.addr.selected_unit_idx, unit_idx);
            const active_unit = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, unit_idx) *% @as(u32, types.unit_record_stride);
            mem.writeU32(types.addr.active_unit_ptr, active_unit);
            rt.r[0] = mem.readU8(active_unit +% 2);
            rt.r[1] = mem.readU8(active_unit +% 3);
            if (!callExternalVoidAbi(0x0802_928D, 0x0806_689D)) return false;
        }
        mem.writeU16(types.addr.ai_action_substate_5010, 2);
        return true;
    }

    const unit_idx = mem.readU8(scratch +% 1);
    mem.writeU8(types.addr.selected_unit_idx, unit_idx);
    const active_unit = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, unit_idx) *% @as(u32, types.unit_record_stride);
    mem.writeU32(types.addr.active_unit_ptr, active_unit);

    mem.writeU16(types.addr.unit_move_origin, mem.readU8(scratch +% 4));
    mem.writeU16(types.addr.unit_move_origin +% 2, mem.readU8(scratch +% 5));
    mem.writeU16(types.addr.unit_move_target, mem.readU8(scratch +% 2));
    mem.writeU16(types.addr.unit_move_target +% 2, mem.readU8(scratch +% 3));
    mem.writeU8(active_unit +% 1, mem.readU8(active_unit +% 1) & 0xFB);

    if (mem.readU16(types.addr.turn_phase) == 0x10) {
        mem.writeU8(types.addr.move_fuel_cost, 0);
        const cur_fuel = mem.readU8(active_unit +% 6);
        mem.writeU8(active_unit +% 6, (cur_fuel & 0x80) | (mem.readU8(scratch +% 0x12) & 0x7F));
        mem.writeU16(types.addr.ai_action_substate_5010, 1);
    }

    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) == 0 or
        mem.readU16(types.addr.battle_ui_mode_4220) != 4)
    {
        const cur_unit = mem.readU32(types.addr.active_unit_ptr);
        rt.r[0] = mem.readU8(cur_unit +% 2);
        rt.r[1] = mem.readU8(cur_unit +% 3);
        if (!callExternalVoidAbi(0x0802_928D, 0x0806_6931)) return false;
    }

    mem.writeU16(types.addr.ai_action_substate_5010, 1);
    return true;
}

pub fn startAiUnitActionExecutionNative() void {
    _ = startAiUnitActionExecutionImpl();
}

/// Start AI unit action execution from GBA ABI (`0x08066818`).
pub fn startAiUnitActionExecution() callconv(.c) void {
    if (!enterVoidAbi(0x08066818)) return;
    const ok = startAiUnitActionExecutionImpl();
    exitVoidAbi(29, ok);
}

/// Commit the active unit's action encoded in `ai_scratch_50f0[0]` (`0x080669A0`).
fn executeAiScratchActionPhaseImpl() bool {
    const action = mem.readU8(types.addr.ai_scratch_50f0);
    if (!isScratchMetaAction(action)) {
        const active_unit = mem.readU32(types.addr.active_unit_ptr);
        mem.writeU8(active_unit +% 1, mem.readU8(active_unit +% 1) | 0x01);
        mem.writeU8(active_unit +% 2, @truncate(mem.readU16(types.addr.unit_move_target)));
        mem.writeU8(active_unit +% 3, @truncate(mem.readU16(types.addr.unit_move_target +% 2)));
        if (!callExternalVoidAbi(0x0802_3EDD, 0x0806_69E1)) return false;
    }

    if (action == 0 or action > 0x11) {
        mem.writeU16(types.addr.ai_state_51b0, 2);
        mem.writeU16(types.addr.ai_action_substate_5010, 0);
        return true;
    }

    switch (action) {
        1 => {
            if (!callAbiPreservingLr(battle.scene_ui.battleAiSpawnUnitAndSetPhase6Abi, 0x0806_6A4D)) return false;
        },
        2 => {
            if (!callExternalVoidAbi(0x0802_6061, 0x0806_6A69)) return false;
        },
        3 => {
            if (!callExternalVoidAbi(0x0802_6179, 0x0806_6A65)) return false;
            if (!callExternalVoidAbi(0x0802_6061, 0x0806_6A69)) return false;
        },
        4 => return focusAiActionTargetOrAdvanceSubstateImpl(),
        5 => {
            if (!callAbiPreservingLr(unit.overlay.unitCursorProcSpawnFlaggedAbi, 0x0806_6A97)) return false;
        },
        6 => {
            if (!callExternalVoidAbi(0x0802_6375, 0x0806_6A75)) return false;
            if (!callExternalVoidAbi(0x0802_6061, 0x0806_6A69)) return false;
        },
        7 => {
            if (!spawnCargoSlotUnloadAnimImpl(1)) return false;
            if (!spawnCargoSlotUnloadAnimImpl(0)) return false;
            mem.writeU16(types.addr.ai_action_substate_5010, 5);
            return true;
        },
        8 => {},
        9 => {
            unit.records.executeUnitJoinNative();
            if (!callExternalVoidAbi(0x0802_6061, 0x0806_6A69)) return false;
        },
        0xA => {
            if (!callAbiPreservingLr(battle.scene_ui.battleAiEnableOverlayBit20Abi, 0x0806_6A9D)) return false;
            if (!callExternalVoidAbi(0x0802_6061, 0x0806_6A69)) return false;
        },
        0xB => {
            if (!callAbiPreservingLr(battle.scene_ui.battleAiDisableOverlayBit20Abi, 0x0806_6AA3)) return false;
            if (!callExternalVoidAbi(0x0802_6061, 0x0806_6A69)) return false;
        },
        0xC => scoring.restoreAiTurnScratchAndResetActedNative(),
        0xD => {
            if (!callAbiPreservingLr(battle.scene_ui.battleAiApplyPreviewAndSetMode6Abi, 0x0806_6A53)) return false;
        },
        0xE => {
            if (!callAbiPreservingLr(battle.scene_ui.battleAiRefreshUnitByte24Abi, 0x0806_6A5F)) return false;
        },
        0xF => {},
        0x10 => {
            if (!callAbiPreservingLr(battle.scene_ui.battleAiAdvanceFocusSlotAbi, 0x0806_6AA9)) return false;
        },
        0x11 => {
            if (!callAbiPreservingLr(unit.overlay.unitDispatchActionAndFinalizeAbi, 0x0806_6AAF)) return false;
        },
        else => unreachable,
    }

    mem.writeU16(types.addr.ai_state_51b0, 2);
    mem.writeU16(types.addr.ai_action_substate_5010, 0);
    return true;
}

pub fn executeAiScratchActionPhaseNative() void {
    _ = executeAiScratchActionPhaseImpl();
}

/// Execute AI scratch action phase from GBA ABI (`0x080669A0`).
pub fn executeAiScratchActionPhase() callconv(.c) void {
    if (!enterVoidAbi(0x080669A0)) return;
    const ok = executeAiScratchActionPhaseImpl();
    exitVoidAbi(35, ok);
}

/// Dispatch current AI unit action substate (`0..6`) (`0x080667A4`).
fn dispatchAiUnitActionSubstateImpl() bool {
    mem.writeU32(types.addr.ai_cargo_unload_count_51a4, 0);
    const substate = mem.readI16(types.addr.ai_action_substate_5010);
    if (@as(u32, @bitCast(@as(i32, substate))) > 6) return true;
    return switch (substate) {
        0 => startAiUnitActionExecutionImpl(),
        1 => callAbiPreservingLr(battle.scene_ui.battlePrepareResultTransitionMode2Abi, 0x0806_67F7),
        2 => executeAiScratchActionPhaseImpl(),
        3 => callAbiPreservingLr(battle.scene_ui.battleAiClearUnitSelectionAbi, 0x0806_6803),
        4 => panCameraToAiTargetUnitImpl(),
        5 => finalizeAiUnitMoveSubstateImpl(),
        6 => blk: {
            scoring.finishAiUnitActionSubstateNative();
            break :blk true;
        },
        else => unreachable,
    };
}

pub fn dispatchAiUnitActionSubstateNative() void {
    _ = dispatchAiUnitActionSubstateImpl();
}

/// Dispatch AI unit action substate from GBA ABI (`0x080667A4`).
pub fn dispatchAiUnitActionSubstate() callconv(.c) void {
    if (!enterVoidAbi(0x080667A4)) return;
    const ok = dispatchAiUnitActionSubstateImpl();
    exitVoidAbi(30, ok);
}

/// Compute deploy cost for `unit_type`, check army gold & unit cap, roll tier, pick facility & spawn unit (`0x08067A48`).
fn purchaseAndDeployAiUnitImpl() bool {
    const scratch = types.addr.ai_scratch_50f0;
    const u_type = mem.readU8(scratch +% 6);
    const base_cost: i32 = @intCast(mem.readU16(types.UnitStats.entryAddr(u_type) +% types.UnitStats.repair_cost_1hp_off));

    const army_slot = mem.readU16(types.addr.active_cursor_state);
    const entity = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    const co_off = types.CoPower.coOffset(mem.readU8(entity +% @offsetOf(types.UnitEntity, "co_id")), co_enabled);
    const active_off = @as(u32, mem.readU8(entity +% @offsetOf(types.UnitEntity, "active_flag"))) *% types.CoPower.power_active_stride;

    const mod_ptr = mem.readU32(types.addr.co_data_table +% co_off +% active_off +% types.CoPower.unit_mod_table_off +% (@as(u32, u_type) << 2));
    const cost_delta: i32 = mem.readI16(mod_ptr);
    const deploy_pct: i32 = @intCast(mem.readU8(types.addr.co_data_table +% co_off +% active_off +% types.CoPower.deploy_cost_scale_pct_off));
    const total_cost: u32 = @bitCast(math.divSigned32((base_cost +% cost_delta) *% deploy_pct, 100) *% 10);

    if (total_cost > mem.readU32(entity +% @offsetOf(types.UnitEntity, "gold"))) return true;
    if (@as(i32, @bitCast(mem.readU32(types.addr.ai_total_units))) > 63) return true;

    const tier = scoring.rollAiProductionTierNative(u_type -% 1);
    mem.writeU8(scratch +% 7, tier);

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const pos_ptr = rt.r[13];
    if (scoring.pickAiProductionFacilityForSelectedUnitNative(pos_ptr) == 0) return true;

    const fx = mem.readU16(pos_ptr);
    const fy = mem.readU16(pos_ptr +% 2);
    rt.r[0] = fx;
    rt.r[1] = fy;
    rt.r[2] = u_type;
    if (!callExternalVoidAbi(0x0802_43DD, 0x0806_7B51)) return false;

    const ws = mem.cameraStateAddr();
    const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, fy));
    const uid = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, @as(u32, row_off) +% fx));
    const spawned = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, uid) *% @as(u32, types.unit_record_stride);
    mem.writeU8(spawned +% 0x9, 0);
    mem.writeU8(spawned +% 0xA, 0);
    mem.writeU8(spawned +% 0xB, tier);

    mem.writeU16(types.addr.unit_move_target, fx);
    mem.writeU16(types.addr.unit_move_target +% 2, fy);

    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = 0xD;
        rt.r[1] = mem.readU8(scratch +% 6);
        rt.r[2] = mem.readU8(scratch +% 7);
        rt.r[3] = 0;
        return callAbiPreservingLr(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0806_7BA7);
    }
    return true;
}

pub fn purchaseAndDeployAiUnitNative() void {
    _ = purchaseAndDeployAiUnitImpl();
}

/// Purchase and deploy AI unit from GBA ABI (`0x08067A48`).
pub fn purchaseAndDeployAiUnit() callconv(.c) void {
    if (!enterVoidAbi(0x08067A48)) return;
    const ok = purchaseAndDeployAiUnitImpl();
    exitVoidAbi(112, ok);
}

/// Count army units/combat units, evaluate production needs, and purchase/deploy chosen unit (`0x08066F10`).
fn planAiFacilityProductionImpl(mech_chance: i16) bool {
    mem.writeU8(types.addr.ai_scratch_50f0 +% 6, 0);
    mem.writeU32(types.addr.ai_combat_unit_count_500c, 0);
    mem.writeU32(types.addr.ai_total_units, 0);

    const base_idx: u32 = mem.readU16(types.addr.active_army_unit_base);
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    var idx: u32 = base_idx;
    while (idx < base_idx +% 0x40) : (idx += 1) {
        const u = unit_list +% idx *% @as(u32, types.unit_record_stride);
        const utype = mem.readU8(u +% 0);
        if (utype != 0) {
            mem.writeU32(types.addr.ai_total_units, mem.readU32(types.addr.ai_total_units) +% 1);
        }
        if (mem.readU8(types.addr.ai_combat_unit_type_table +% utype) != 0) {
            mem.writeU32(types.addr.ai_combat_unit_count_500c, mem.readU32(types.addr.ai_combat_unit_count_500c) +% 1);
        }
    }

    mem.writeU32(types.addr.ai_prod_denom_5104, scoring.countActiveArmyUnitsByClassNative(1));
    scoring.evaluateAiInfantryNeedNative(mech_chance);
    scoring.evaluateAiTransportProductionNeedsNative();
    scoring.evaluateAiCounterUnitProductionNative();
    scoring.evaluateAiSubmarineNeedNative();
    scoring.chooseAiCompositionBuildUnitNative();

    if (mem.readU8(types.addr.ai_scratch_50f0 +% 6) != 0) {
        return purchaseAndDeployAiUnitImpl();
    }
    return true;
}

pub fn planAiFacilityProductionNative(mech_chance: i16) void {
    _ = planAiFacilityProductionImpl(mech_chance);
}

/// Plan AI facility production from GBA ABI `r0 = mech_chance` (`0x08066F10`).
pub fn planAiFacilityProduction() callconv(.c) void {
    if (!enterVoidAbi(0x08066F10)) return;
    const mech_chance: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const ok = planAiFacilityProductionImpl(mech_chance);
    exitVoidAbi(50, ok);
}

/// Evaluate AI production queue across all friendly production facilities (`0x08066EC8`).
fn evaluateAiProductionQueueImpl() bool {
    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const score_ptr = rt.r[13];
    mem.writeU16(score_ptr, 0);
    scoring.addAiDayAggressionBonusNative(score_ptr);

    var count = scoring.buildAiProductionFacilityQueueNative();
    mem.writeU32(types.addr.ai_sub_target_count_5014, scoring.countEnemyUnitsByTypeNative(0x15));

    while (count > 0) : (count -= 1) {
        if (!planAiFacilityProductionImpl(mem.readI16(score_ptr))) return false;
    }
    mem.writeU16(types.addr.ai_state_51b0, 4);
    return true;
}

pub fn evaluateAiProductionQueueNative() void {
    _ = evaluateAiProductionQueueImpl();
}

/// Evaluate AI production queue from GBA ABI (`0x08066EC8`).
pub fn evaluateAiProductionQueue() callconv(.c) void {
    if (!enterVoidAbi(0x08066EC8)) return;
    const ok = evaluateAiProductionQueueImpl();
    exitVoidAbi(34, ok);
}

/// Advance AI turn end and apply random weather change if `skip_fuel_off != 0` (`0x08068548`).
fn advanceAiTurnEndOrWeatherImpl() bool {
    if (mem.readU8(types.addr.ai_turn_flag_48c4) == 1) return true;
    if (!callExternalVoidAbi(0x0802_6751, 0x0806_8557)) return false;
    mem.writeU16(types.addr.ai_state_51b0, 0);
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.pending_weather_off);
        return callExternalVoidAbi(0x0803_4941, 0x0806_8573);
    }
    return true;
}

pub fn advanceAiTurnEndOrWeatherNative() void {
    _ = advanceAiTurnEndOrWeatherImpl();
}

/// Advance AI turn end or weather from GBA ABI (`0x08068548`).
pub fn advanceAiTurnEndOrWeather() callconv(.c) void {
    if (!enterVoidAbi(0x08068548)) return;
    const ok = advanceAiTurnEndOrWeatherImpl();
    exitVoidAbi(26, ok);
}

/// Step top-level AI turn state machine (`ai_state_51b0` in `0..5`) (`0x0806820C`).
fn stepAiTurnStateMachineImpl() bool {
    const state_val = mem.readI16(types.addr.ai_state_51b0);
    if (@as(u32, @bitCast(@as(i32, state_val))) > 5) return true;
    return switch (state_val) {
        0 => blk: {
            scoring.initAiTurnStateNative();
            break :blk true;
        },
        1 => blk: {
            dispatchAiPhaseQueueBuilderNative();
            break :blk true;
        },
        2 => callExternalVoidAbi(0x0806_42C9, 0x0806_8255),
        3 => dispatchAiUnitActionSubstateImpl(),
        4 => advanceAiTurnEndOrWeatherImpl(),
        5 => evaluateAiProductionQueueImpl(),
        else => unreachable,
    };
}

pub fn stepAiTurnStateMachineNative() void {
    _ = stepAiTurnStateMachineImpl();
}

/// Step AI turn state machine from GBA ABI (`0x0806820C`).
pub fn stepAiTurnStateMachine() callconv(.c) void {
    if (!enterVoidAbi(0x0806820C)) return;
    const ok = stepAiTurnStateMachineImpl();
    exitVoidAbi(27, ok);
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
    try std.testing.expect(@TypeOf(resupplyAdjacentUnitNative) == fn () bool);
    try std.testing.expect(@TypeOf(resupplyOrApproachUnitNative) == fn () bool);
    try std.testing.expect(@TypeOf(unloadCargoUnitNative) == fn () bool);
    try std.testing.expect(@TypeOf(mergeDamagedUnitNative) == fn () bool);
    try std.testing.expect(@TypeOf(guardEmptyFriendlyPropertyNative) == fn () bool);
    try std.testing.expect(@TypeOf(captureBestPropertyOrWaitNative) == fn () bool);
    try std.testing.expect(@TypeOf(approachNearestEnemyTransportOrPropertyNative) == fn () bool);
    try std.testing.expect(@TypeOf(advanceUnitRole2TransportNative) == fn () bool);
    try std.testing.expect(@TypeOf(advanceUnitRole3CaptureNative) == fn () bool);
    try std.testing.expect(@TypeOf(assignZoneTargetAndApproachNative) == fn () bool);
    try std.testing.expect(@TypeOf(advanceUnitRole5SupplyNative) == fn () bool);
    try std.testing.expect(@TypeOf(advanceUnitRole6SectorNative) == fn () bool);
    try std.testing.expect(@TypeOf(advanceUnitRole7HqNative) == fn () bool);
    try std.testing.expect(@TypeOf(moveToNearestCoastalPortOrShoalNative) == fn (u32) bool);
    try std.testing.expect(@TypeOf(retreatOrMoveTowardTargetDistNative) == fn () bool);
    try std.testing.expect(@TypeOf(advanceUnitRole1HqNative) == fn () bool);
    try std.testing.expect(@TypeOf(advanceUnitRole4AttackNative) == fn () bool);
    try std.testing.expect(@TypeOf(advanceAiUnitByStateNative) == fn () bool);
    try std.testing.expect(@TypeOf(submitAiActionPacketNative) == fn () void);
    try std.testing.expect(@TypeOf(guardPropertyOrCommitAiAttackNative) == fn () bool);
    try std.testing.expect(@TypeOf(tryActivateAiCoPowerNative) == fn () void);
    try std.testing.expect(@TypeOf(planEmptyTransportUnitActionNative) == fn () bool);
    try std.testing.expect(@TypeOf(planLoadedTransportUnitActionNative) == fn () bool);
    try std.testing.expect(@TypeOf(planInfantryUnitActionNative) == fn () bool);
    try std.testing.expect(@TypeOf(planLanderUnitActionNative) == fn () bool);
    try std.testing.expect(@TypeOf(moveLanderTowardTargetPropertyOrCoverNative) == fn () bool);
    try std.testing.expect(@TypeOf(dispatchAiUnitActionSubstateNative) == fn () void);
    try std.testing.expect(@TypeOf(startAiUnitActionExecutionNative) == fn () void);
    try std.testing.expect(@TypeOf(executeAiScratchActionPhaseNative) == fn () void);
    try std.testing.expect(@TypeOf(focusAiActionTargetOrAdvanceSubstateNative) == fn () void);
    try std.testing.expect(@TypeOf(panCameraToAiTargetUnitNative) == fn () void);
    try std.testing.expect(@TypeOf(finalizeAiUnitMoveSubstateNative) == fn () void);
    try std.testing.expect(@TypeOf(spawnCargoSlotUnloadAnimNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(evaluateAiProductionQueueNative) == fn () void);
    try std.testing.expect(@TypeOf(planAiFacilityProductionNative) == fn (i16) void);
    try std.testing.expect(@TypeOf(purchaseAndDeployAiUnitNative) == fn () void);
    try std.testing.expect(@TypeOf(stepAiTurnStateMachineNative) == fn () void);
    try std.testing.expect(@TypeOf(advanceAiTurnEndOrWeatherNative) == fn () void);
}

test "exitVoidAbiWith returns early on ok=false without touching SP or g_ret" {
    const MockAbi = struct {
        var sp: u32 = 0x0300_7F00;
        var g_ret: u32 = 0x0806_0001;
        var fetches_calls: u32 = 0;
        var ret_lr_calls: u32 = 0;
        var pop_ret_calls: u32 = 0;

        fn reset() void {
            sp = 0x0300_7F00;
            g_ret = 0x0806_0001;
            fetches_calls = 0;
            ret_lr_calls = 0;
            pop_ret_calls = 0;
        }

        pub fn retLr() void {
            ret_lr_calls += 1;
            g_ret = 0xDEAD_BEEF;
        }

        pub fn fetches(_: u32) void {
            fetches_calls += 1;
        }

        pub fn popReturn() void {
            pop_ret_calls += 1;
            sp +%= 4;
            g_ret = 0xDEAD_BEEF;
        }
    };

    MockAbi.reset();
    exitVoidAbiWith(MockAbi, 94, false);
    try std.testing.expectEqual(@as(u32, 0x0300_7F00), MockAbi.sp);
    try std.testing.expectEqual(@as(u32, 0x0806_0001), MockAbi.g_ret);
    try std.testing.expectEqual(@as(u32, 0), MockAbi.fetches_calls);
    try std.testing.expectEqual(@as(u32, 0), MockAbi.ret_lr_calls);
    try std.testing.expectEqual(@as(u32, 0), MockAbi.pop_ret_calls);

    MockAbi.reset();
    exitVoidAbiWith(MockAbi, 94, true);
    if (comptime hal.config.is_native) {
        try std.testing.expectEqual(@as(u32, 1), MockAbi.ret_lr_calls);
        try std.testing.expectEqual(@as(u32, 0), MockAbi.pop_ret_calls);
        try std.testing.expectEqual(@as(u32, 0x0300_7F00), MockAbi.sp);
        try std.testing.expectEqual(@as(u32, 0xDEAD_BEEF), MockAbi.g_ret);
    } else {
        try std.testing.expectEqual(@as(u32, 0), MockAbi.ret_lr_calls);
        try std.testing.expectEqual(@as(u32, 1), MockAbi.fetches_calls);
        try std.testing.expectEqual(@as(u32, 1), MockAbi.pop_ret_calls);
        try std.testing.expectEqual(@as(u32, 0x0300_7F04), MockAbi.sp);
        try std.testing.expectEqual(@as(u32, 0xDEAD_BEEF), MockAbi.g_ret);
    }
}

test "callExternalVoidAbiWith and callExternalAiLongjmpAbiWith mask Thumb bit, preserve LR, and propagate unwind" {
    const MockOps = struct {
        var lr: u32 = 0x0806_44B1;
        var last_lookup_addr: u32 = 0;
        var last_ret_addr: u32 = 0;
        var call_count: u32 = 0;
        var next_ok: bool = true;
        var callee_lr_override: u32 = 0x0806_9999;

        fn dummyTarget() callconv(.c) void {}

        fn reset(initial_lr: u32, ok: bool, override_lr: u32) void {
            lr = initial_lr;
            last_lookup_addr = 0;
            last_ret_addr = 0;
            call_count = 0;
            next_ok = ok;
            callee_lr_override = override_lr;
        }

        pub fn recompLookupFn(addr: u32) ?*const fn () callconv(.c) void {
            last_lookup_addr = addr;
            return &dummyTarget;
        }

        pub fn getLr() u32 {
            return lr;
        }

        pub fn setLr(val: u32) void {
            lr = val;
        }

        pub fn call(func: *const fn () callconv(.c) void, ret_addr: u32) bool {
            std.debug.assert(func == &dummyTarget);
            call_count += 1;
            last_ret_addr = ret_addr;
            lr = callee_lr_override;
            return next_ok;
        }
    };

    const external_targets = [_]u32{
        0x0802_3EDD,
        0x0802_43DD,
        0x0802_5DFD,
        0x0802_6061,
        0x0802_6179,
        0x0802_6375,
        0x0802_6751,
        0x0802_928D,
        0x0802_9B09,
        0x0803_1BA1,
        0x0803_4941,
        0x0803_67BD,
        0x0803_6845,
        0x0806_05AD,
        0x0806_0671,
        0x0806_0709,
        0x0806_07C5,
        0x0806_2525,
        0x0806_42C9,
    };
    try std.testing.expectEqual(@as(usize, 19), external_targets.len);

    for (external_targets) |addr_thumb| {
        MockOps.reset(0x0806_44B1, true, 0x0806_9999);
        const ok = callExternalVoidAbiWith(MockOps, addr_thumb, 0x0806_44C9);
        try std.testing.expect(ok);
        try std.testing.expectEqual(addr_thumb & ~@as(u32, 1), MockOps.last_lookup_addr);
        try std.testing.expectEqual(@as(u32, 0x0806_44C9), MockOps.last_ret_addr);
        try std.testing.expectEqual(@as(u32, 1), MockOps.call_count);
        try std.testing.expectEqual(@as(u32, 0x0806_44B1), MockOps.lr);
    }

    // Normal return via callExternalAiLongjmpAbiWith -> .no_action and LR restored
    MockOps.reset(0x0806_4981, true, 0xDEAD_0001);
    try std.testing.expectEqual(
        ActionDispatchResult.no_action,
        callExternalAiLongjmpAbiWith(MockOps, 0x0806_05AD, 0x0806_49A5),
    );
    try std.testing.expectEqual(@as(u32, 0x0806_05AC), MockOps.last_lookup_addr);
    try std.testing.expectEqual(@as(u32, 0x0806_4981), MockOps.lr);

    // Unwind (aiLongjmp or soft_reset_pending) -> ok=false / .already_unwound, LR preserved from callee
    MockOps.reset(0x0806_4981, false, 0x0806_43CF);
    try std.testing.expect(!callExternalVoidAbiWith(MockOps, 0x0803_1BA1, 0x0806_44C9));
    try std.testing.expectEqual(@as(u32, 0x0806_43CF), MockOps.lr);

    MockOps.reset(0x0806_4981, false, 0x0806_43CF);
    try std.testing.expectEqual(
        ActionDispatchResult.already_unwound,
        callExternalAiLongjmpAbiWith(MockOps, 0x0806_05AD, 0x0806_49A5),
    );
    try std.testing.expectEqual(@as(u32, 0x0806_43CF), MockOps.lr);
}
