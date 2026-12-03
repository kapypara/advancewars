//! Lifted Tactical AI turn queue driver, APC/T-Copter/Lander planners,
//! input-mask wait, and AI debug overlay (Phase 9H.17).

const std = @import("std");
const rt = @import("runtime");
const abi = @import("../abi.zig");
const scoring = @import("scoring.zig");
const actions = @import("actions.zig");
const dispatch = @import("../dispatch.zig");
const hal = @import("../hal.zig");
const main_loop = @import("../main_loop.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const pathfinding = @import("../pathfinding.zig");
const types = @import("../types.zig");

fn callExternalVoidAbi(addr_thumb: u32, ret_addr: u32) bool {
    const f = dispatch.recompLookupFn(addr_thumb & ~@as(u32, 1)) orelse
        @panic("ai_turn: external ROM target missing from dispatch.bx_table");
    const saved_lr = rt.r[14];
    const ok = abi.call(f, ret_addr);
    if (ok) rt.r[14] = saved_lr;
    return ok;
}

fn finishAbiLongjmpOrReturn(fetches_count: u32, did_longjmp: bool) void {
    if (comptime !hal.config.is_native) abi.fetches(fetches_count);
    if (did_longjmp) {
        scoring.aiLongjmp(types.addr.ai_jmp_buf, 1);
    } else {
        abi.retLr();
    }
}

fn enterVoidAbi(addr: u32) bool {
    if (!abi.enter(addr)) return false;
    if (comptime !hal.config.is_native) abi.pushLr();
    return true;
}

fn exitVoidAbi(fetches_count: u32, ok: bool) void {
    if (!ok) return;
    if (comptime hal.config.is_native) {
        abi.retLr();
    } else {
        abi.fetches(fetches_count);
        abi.popReturn();
    }
}

fn pushRegs(comptime regs: []const u5) void {
    inline for (0..regs.len) |i| {
        const idx = regs[regs.len - 1 - i];
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[idx]);
    }
}

fn popRegsSeq(comptime regs: []const u5) void {
    inline for (regs, 0..) |idx, i| {
        rt.r[idx] = if (i == 0) rt.bus_read32(rt.r[13]) else rt.bus_read32s(rt.r[13]);
        rt.r[13] +%= 4;
    }
}

fn callCheckJumpTarget(target: *const fn () callconv(.c) void, lr: u32, jump_pc: u32) enum { next, jumped, ret } {
    rt.r[14] = lr;
    rt.g_ret = 0;
    target();
    if (((rt.g_ret ^ jump_pc) & ~@as(u32, 1)) == 0) {
        rt.g_ret = 0;
        return .jumped;
    }
    if (!rt.recompCalled(lr)) return .ret;
    return .next;
}

fn markReachableShoalsAndPortsForDropoff(ws: u32) void {
    const map_w: usize = @intCast(mem.readU16(ws));
    const map_h: usize = @intCast(mem.readU16(ws +% 2));
    for (0..map_h) |y| {
        const reach_row = mem.readU32(types.addr.reachability_rows +% (@as(u32, @intCast(y)) << 2));
        const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)));
        for (0..map_w) |x| {
            if (mem.readI8(reach_row +% @as(u32, @intCast(x))) < 0) continue;
            const cell = row_off +% @as(u32, @intCast(x));
            const tid = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F;
            if (tid == 0x0D or tid == 0x0B) {
                const drop_addr = types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_dropoff_layer_off, cell);
                mem.writeU8(drop_addr, mem.readU8(drop_addr) +% 1);
            }
        }
    }
}

/// Plan empty APC (`0x07`) action: pick up nearest Infantry, else retreat/attack/wait in cover; always `longjmp`s (`0x080605AC`).
pub fn planEmptyApcUnitActionNative() bool {
    const ws = mem.cameraStateAddr();
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_target_dist_layer_off);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeReachableTilesNative(
        mem.readU8(active_unit +% 2),
        mem.readU8(active_unit +% 3),
        mem.readU8(active_unit +% 0),
        0x78,
        0xFFFF,
    );
    pathfinding.expandReachableFrontierNative(0x79);

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const out_ptr = rt.r[13];
    mem.writeU16(out_ptr, 0x270F);
    scoring.findNearestInfantryPickupTileForTransportNative(0, out_ptr);

    const px = mem.readU16(out_ptr);
    if (px != 0x270F) {
        if (actions.moveToLowestThreatReachableTileNative(px, mem.readU16(out_ptr +% 2))) return true;
    } else {
        const max_loss_ptr = mem.readU32(types.addr.ai_max_counter_loss_ptr);
        const cur_unit = mem.readU32(types.addr.active_unit_ptr);
        const hp_mod_1: u8 = @truncate(mem.readU8(cur_unit +% 0x0A) % 100);
        if (mem.readU8(max_loss_ptr +% 1) > hp_mod_1) {
            if (scoring.retreatFromDangerOrPickCoverNative()) return true;
        }

        const max_loss_0 = mem.readU8(mem.readU32(types.addr.ai_max_counter_loss_ptr));
        const hp_mod_0: u8 = @truncate(mem.readU8(mem.readU32(types.addr.active_unit_ptr) +% 0x0A) % 100);
        var try_attack = max_loss_0 > hp_mod_0;
        if (!try_attack) {
            const army_slot = mem.readU8(types.addr.active_cursor_state);
            const active_flag = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), army_slot) +% @offsetOf(types.UnitEntity, "active_flag"));
            try_attack = active_flag != 0;
        }
        if (try_attack) {
            if (actions.selectAndCommitBestAiAttackNative()) return true;
        }
    }

    scoring.pickBestCoverStopTileAndWaitNative();
    return true;
}

/// Plan empty APC action from GBA ABI (`0x080605AC`).
pub fn planEmptyApcUnitAction() callconv(.c) void {
    if (!abi.enter(0x080605AC)) return;
    const did_lj = planEmptyApcUnitActionNative();
    finishAbiLongjmpOrReturn(32, did_lj);
}

/// Plan empty T-Copter (`0x14`) action: pick up nearest Infantry, else retreat/approach enemy transportable tile; always `longjmp`s (`0x08060670`).
pub fn planEmptyTCopterUnitActionNative() bool {
    const ws = mem.cameraStateAddr();
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_target_dist_layer_off);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeReachableTilesNative(
        mem.readU8(active_unit +% 2),
        mem.readU8(active_unit +% 3),
        mem.readU8(active_unit +% 0),
        0x78,
        0,
    );
    pathfinding.expandReachableFrontierNative(0x79);

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const out_ptr = rt.r[13];
    mem.writeU16(out_ptr, 0x270F);
    scoring.findNearestInfantryPickupTileForTransportNative(1, out_ptr);

    const px = mem.readU16(out_ptr);
    if (px != 0x270F) {
        if (actions.moveToLowestThreatReachableTileNative(px, mem.readU16(out_ptr +% 2))) return true;
    } else {
        const max_loss_ptr = mem.readU32(types.addr.ai_max_counter_loss_ptr);
        const cur_unit = mem.readU32(types.addr.active_unit_ptr);
        const hp_mod: u8 = @truncate(mem.readU8(cur_unit +% 0x0A) % 100);
        if (mem.readU8(max_loss_ptr +% 1) > hp_mod) {
            if (scoring.retreatFromDangerOrPickCoverNative()) return true;
        }
    }

    return actions.approachNearestEnemyTransportOrPropertyNative();
}

/// Plan empty T-Copter action from GBA ABI (`0x08060670`).
pub fn planEmptyTCopterUnitAction() callconv(.c) void {
    if (!abi.enter(0x08060670)) return;
    const did_lj = planEmptyTCopterUnitActionNative();
    finishAbiLongjmpOrReturn(28, did_lj);
}

/// Plan loaded APC (`0x07`) action: unload cargo, advance to capturable zone target, board Lander if flagged, or wait in cover; always `longjmp`s (`0x08060708`).
pub fn planLoadedApcUnitActionNative() bool {
    const node_list = mem.readU32(types.addr.ai_node_list_ptr);
    if (actions.unloadCargoUnitNative()) return true;

    const ws = mem.cameraStateAddr();
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeReachableTilesNative(
        mem.readU8(active_unit +% 2),
        mem.readU8(active_unit +% 3),
        mem.readU8(active_unit +% 0),
        0x78,
        0,
    );
    _ = scoring.collectReachableCapturablePropertiesNative(node_list);
    const class1_cnt = scoring.countActiveArmyUnitsByClassNative(1);
    const target_cnt = mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 0x0B);

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const out_ptr = rt.r[13];
    mem.writeU16(out_ptr, 0x270F);
    scoring.assignAiZoneTargetFromNodeListNative(@bitCast(class1_cnt), @intCast(target_cnt), 0, node_list, out_ptr);

    const px = mem.readU16(out_ptr);
    if (px != 0x270F) {
        if (actions.moveToLowestThreatReachableTileNative(px, mem.readU16(out_ptr +% 2))) return true;
    } else if (mem.readU8(types.addr.ai_flags_50e4) == 2) {
        const cur_unit = mem.readU32(types.addr.active_unit_ptr);
        mem.writeU8(cur_unit +% 9, (mem.readU8(cur_unit +% 9) & 0xC7) | 0x18);
        if (actions.findAndCommitTransportLoadNative()) return true;
        if (actions.moveInfantryTowardAvailableLanderNative()) return true;
    }

    scoring.pickBestCoverStopTileAndWaitNative();
    return true;
}

/// Plan loaded APC action from GBA ABI (`0x08060708`).
pub fn planLoadedApcUnitAction() callconv(.c) void {
    if (!abi.enter(0x08060708)) return;
    const did_lj = planLoadedApcUnitActionNative();
    finishAbiLongjmpOrReturn(30, did_lj);
}

/// Plan loaded T-Copter (`0x14`) action: unload cargo, advance to capturable zone target, or wait in cover; always `longjmp`s (`0x080607C4`).
pub fn planLoadedTCopterUnitActionNative() bool {
    const node_list = mem.readU32(types.addr.ai_node_list_ptr);
    if (actions.unloadCargoUnitNative()) return true;

    const ws = mem.cameraStateAddr();
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    pathfinding.computeReachableTilesNative(
        mem.readU8(active_unit +% 2),
        mem.readU8(active_unit +% 3),
        mem.readU8(active_unit +% 0),
        0x78,
        0,
    );
    _ = scoring.collectReachableCapturablePropertiesNative(node_list);
    const class1_cnt = scoring.countActiveArmyUnitsByClassNative(1);
    const target_cnt = mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 0x0A);

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    const out_ptr = rt.r[13];
    mem.writeU16(out_ptr, 0x270F);
    scoring.assignAiZoneTargetFromNodeListNative(@bitCast(class1_cnt), @intCast(target_cnt), 0, node_list, out_ptr);

    const px = mem.readU16(out_ptr);
    if (px == 0x270F) {
        scoring.pickBestCoverStopTileAndWaitNative();
        return true;
    }
    return actions.moveToLowestThreatReachableTileNative(px, mem.readU16(out_ptr +% 2));
}

/// Plan loaded T-Copter action from GBA ABI (`0x080607C4`).
pub fn planLoadedTCopterUnitAction() callconv(.c) void {
    if (!abi.enter(0x080607C4)) return;
    const did_lj = planLoadedTCopterUnitActionNative();
    finishAbiLongjmpOrReturn(28, did_lj);
}

/// Lander dropoff evaluator for unallied terrain-`0x08` strategic route targets (`0x08061EA8`).
pub fn planLanderDropoffTerrain8Native() bool {
    const group_idx = scoring.getAiTransportMoveDomainCategoryNative();
    rt.r[13] -%= 8;
    defer rt.r[13] +%= 8;
    const tx_ptr = rt.r[13];
    const ty_ptr = rt.r[13] +% 4;

    if (scoring.findUnalliedTerrain8InStrategicRouteNative(group_idx, tx_ptr, ty_ptr) == 0) {
        scoring.pickBestCoverStopTileAndWaitNative();
        return true;
    }

    const ws = mem.cameraStateAddr();
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);
    const unit_type: u8 = @truncate(mem.readU32(types.addr.ai_prod_denom_5104));
    const max_mp: i16 = @intCast(mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 0x0F));
    pathfinding.computeReachableTilesNative(
        @truncate(mem.readU32(tx_ptr)),
        @truncate(mem.readU32(ty_ptr)),
        unit_type,
        max_mp,
        0,
    );
    markReachableShoalsAndPortsForDropoff(ws);
    return actions.planCargoUnloadActionNative();
}

/// Lander dropoff terrain-8 evaluator from GBA ABI (`0x08061EA8`).
pub fn planLanderDropoffTerrain8() callconv(.c) void {
    if (!abi.enter(0x08061EA8)) return;
    const did_lj = planLanderDropoffTerrain8Native();
    finishAbiLongjmpOrReturn(30, did_lj);
}

/// Lander dropoff evaluator reinforcing routes where `allied_role2_armed < allied_infantry` using Infantry reach (`1`) (`0x08061FA4`).
pub fn planLanderDropoffReinforceArmedNative() bool {
    rt.r[13] -%= 16;
    defer rt.r[13] +%= 16;
    const group_ptr = rt.r[13];
    const slot_ptr = rt.r[13] +% 4;
    const tx_ptr = rt.r[13] +% 8;
    const ty_ptr = rt.r[13] +% 12;

    mem.writeU32(group_ptr, scoring.getAiTransportMoveDomainCategoryNative());
    mem.writeU32(slot_ptr, 0xFFFF_FFFF);

    const ws = mem.cameraStateAddr();
    while (true) {
        mem.writeU32(slot_ptr, mem.readU32(slot_ptr) +% 1);
        if (scoring.findNextUnalliedStrategicRouteTargetNative(group_ptr, slot_ptr, tx_ptr, ty_ptr) == 0) {
            return actions.planTransportPickupOrApproachNative();
        }
        const max_mp: i16 = @intCast(mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 0x0F));
        pathfinding.computeReachableTilesNative(
            @truncate(mem.readU32(tx_ptr)),
            @truncate(mem.readU32(ty_ptr)),
            1,
            max_mp,
            0,
        );
        const armed: i32 = @bitCast(scoring.countReachableAlliedRole2ArmedNative());
        const inf: i32 = @bitCast(scoring.countReachableAlliedInfantryNative());
        if (armed >= inf) continue;

        markReachableShoalsAndPortsForDropoff(ws);
        if (actions.planCargoUnloadActionNative()) return true;
    }
}

/// Lander dropoff armed-reinforcement evaluator from GBA ABI (`0x08061FA4`).
pub fn planLanderDropoffReinforceArmed() callconv(.c) void {
    if (!abi.enter(0x08061FA4)) return;
    const did_lj = planLanderDropoffReinforceArmedNative();
    finishAbiLongjmpOrReturn(32, did_lj);
}

/// Lander dropoff evaluator for anti-armor routes where `enemy_role2 != 0` and `allied_role2_low < enemy_role2 + 5` (`0x080621D0`).
pub fn planLanderDropoffAntiArmorNative() bool {
    rt.r[13] -%= 16;
    defer rt.r[13] +%= 16;
    const group_ptr = rt.r[13];
    const slot_ptr = rt.r[13] +% 4;
    const tx_ptr = rt.r[13] +% 8;
    const ty_ptr = rt.r[13] +% 12;

    mem.writeU32(group_ptr, scoring.getAiTransportMoveDomainCategoryNative());
    mem.writeU32(slot_ptr, 0xFFFF_FFFF);

    const ws = mem.cameraStateAddr();
    while (true) {
        mem.writeU32(slot_ptr, mem.readU32(slot_ptr) +% 1);
        if (scoring.readStrategicRouteWaypointNative(group_ptr, slot_ptr, tx_ptr, ty_ptr) == 0) {
            return false;
        }
        const unit_type: u8 = @truncate(mem.readU32(types.addr.ai_prod_denom_5104));
        const max_mp: i16 = @intCast(mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 0x0F));
        pathfinding.computeReachableTilesNative(
            @truncate(mem.readU32(tx_ptr)),
            @truncate(mem.readU32(ty_ptr)),
            unit_type,
            max_mp,
            0,
        );
        const enemy_role2: i32 = @bitCast(scoring.countReachableEnemyRole2Native());
        if (enemy_role2 == 0) continue;
        const allied_low: i32 = @bitCast(scoring.countReachableAlliedRole2LowTypeNative());
        if (allied_low >= enemy_role2 +% 5) continue;

        markReachableShoalsAndPortsForDropoff(ws);
        if (actions.planCargoUnloadActionNative()) return true;
    }
}

/// Lander dropoff anti-armor evaluator from GBA ABI (`0x080621D0`).
pub fn planLanderDropoffAntiArmor() callconv(.c) void {
    if (!abi.enter(0x080621D0)) return;
    const did_lj = planLanderDropoffAntiArmorNative();
    finishAbiLongjmpOrReturn(32, did_lj);
}

/// Lander dropoff evaluator for capture routes where `cap_score != 0` and `allied_infantry < cap_score + 2` (`0x080622F4`).
pub fn planLanderDropoffCaptureNative() bool {
    rt.r[13] -%= 16;
    defer rt.r[13] +%= 16;
    const group_ptr = rt.r[13];
    const slot_ptr = rt.r[13] +% 4;
    const tx_ptr = rt.r[13] +% 8;
    const ty_ptr = rt.r[13] +% 12;

    mem.writeU32(group_ptr, scoring.getAiTransportMoveDomainCategoryNative());
    mem.writeU32(slot_ptr, 0xFFFF_FFFF);

    const ws = mem.cameraStateAddr();
    while (true) {
        mem.writeU32(slot_ptr, mem.readU32(slot_ptr) +% 1);
        if (scoring.findNextUnalliedStrategicRouteTargetNative(group_ptr, slot_ptr, tx_ptr, ty_ptr) == 0) {
            return false;
        }
        const unit_type: u8 = @truncate(mem.readU32(types.addr.ai_prod_denom_5104));
        const max_mp: i16 = @intCast(mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 0x0F));
        pathfinding.computeReachableTilesNative(
            @truncate(mem.readU32(tx_ptr)),
            @truncate(mem.readU32(ty_ptr)),
            unit_type,
            max_mp,
            0,
        );
        const cap_score: i32 = @bitCast(scoring.scoreReachableCapturablePropertiesNative());
        if (cap_score == 0) continue;
        const allied_inf: i32 = @bitCast(scoring.countReachableAlliedInfantryNative());
        if (allied_inf >= cap_score +% 2) continue;

        markReachableShoalsAndPortsForDropoff(ws);
        if (actions.planCargoUnloadActionNative()) return true;
    }
}

/// Lander dropoff capture evaluator from GBA ABI (`0x080622F4`).
pub fn planLanderDropoffCapture() callconv(.c) void {
    if (!abi.enter(0x080622F4)) return;
    const did_lj = planLanderDropoffCaptureNative();
    finishAbiLongjmpOrReturn(32, did_lj);
}

/// Lander dropoff evaluator for artillery routes where `countReachableActiveRole2Flag1 != 0` (`0x08062418`).
pub fn planLanderDropoffArtilleryNative() bool {
    rt.r[13] -%= 16;
    defer rt.r[13] +%= 16;
    const group_ptr = rt.r[13];
    const slot_ptr = rt.r[13] +% 4;
    const tx_ptr = rt.r[13] +% 8;
    const ty_ptr = rt.r[13] +% 12;

    mem.writeU32(group_ptr, scoring.getAiTransportMoveDomainCategoryNative());
    mem.writeU32(slot_ptr, 0xFFFF_FFFF);

    const ws = mem.cameraStateAddr();
    while (true) {
        mem.writeU32(slot_ptr, mem.readU32(slot_ptr) +% 1);
        if (scoring.readStrategicRouteWaypointNative(group_ptr, slot_ptr, tx_ptr, ty_ptr) == 0) {
            return actions.planTransportPickupOrApproachNative();
        }
        const unit_type: u8 = @truncate(mem.readU32(types.addr.ai_prod_denom_5104));
        const max_mp: i16 = @intCast(mem.readU8(mem.readU32(types.addr.ai_profile_ptr) +% 0x0F));
        pathfinding.computeReachableTilesNative(
            @truncate(mem.readU32(tx_ptr)),
            @truncate(mem.readU32(ty_ptr)),
            unit_type,
            max_mp,
            0,
        );
        if (scoring.countReachableActiveRole2Flag1Native() == 0) continue;

        markReachableShoalsAndPortsForDropoff(ws);
        if (actions.planCargoUnloadActionNative()) return true;
    }
}

/// Lander dropoff artillery evaluator from GBA ABI (`0x08062418`).
pub fn planLanderDropoffArtillery() callconv(.c) void {
    if (!abi.enter(0x08062418)) return;
    const did_lj = planLanderDropoffArtilleryNative();
    finishAbiLongjmpOrReturn(32, did_lj);
}

/// Dispatch loaded Lander (`0x17`) dropoff evaluation by cargo role or default unit-type LUT (`0x08062524`).
pub fn planLoadedLanderCargoDropoffNative() bool {
    var default_role_lut: [25]u8 = @splat(0);
    default_role_lut[1] = 8;
    default_role_lut[2] = 8;
    default_role_lut[7] = 8;
    default_role_lut[9] = 9;

    const ws = mem.cameraStateAddr();
    scoring.fillAiMapByteGridNative(ws +% types.MapWorkspace.ai_dropoff_layer_off, 0);
    pathfinding.bindReachabilityGridNative(ws +% types.MapWorkspace.ai_reach_layer_off);

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const cargo_idx = mem.readU8(active_unit +% 7);
    const cargo_ptr = mem.readU32(types.addr.unit_list_ptr) +% (@as(u32, cargo_idx) *% @as(u32, types.unit_record_stride));
    const cargo_type = mem.readU8(cargo_ptr +% 0);
    mem.writeU32(types.addr.ai_prod_denom_5104, cargo_type);

    if (mem.readU8(active_unit +% 0xB) > 7) {
        mem.writeU8(active_unit +% 0xB, 1);
    }

    const cargo_role = mem.readU8(cargo_ptr +% 0xB);
    const role_idx: u8 = if (cargo_role != 0)
        cargo_role
    else if (cargo_type < default_role_lut.len)
        default_role_lut[cargo_type]
    else
        0;

    const target = mem.readU32(types.addr.ai_transport_role_table +% (@as(u32, role_idx) << 2)) & ~@as(u32, 1);
    return switch (target) {
        0x0806_1EA4 => false,
        0x0806_1EA8 => planLanderDropoffTerrain8Native(),
        0x0806_1FA4 => planLanderDropoffReinforceArmedNative(),
        0x0806_20B0 => actions.planTransportPickupOrApproachNative(),
        0x0806_21D0 => planLanderDropoffAntiArmorNative(),
        0x0806_22F4 => planLanderDropoffCaptureNative(),
        0x0806_2418 => planLanderDropoffArtilleryNative(),
        0x0806_2EC8 => false,
        else => blk: {
            if (dispatch.recompLookupFn(target)) |f| {
                const saved_lr = rt.r[14];
                f();
                const did_lj = ((rt.g_ret ^ 0x0806_43CF) & ~@as(u32, 1)) == 0;
                if (did_lj) rt.g_ret = 0;
                rt.r[14] = saved_lr;
                break :blk did_lj;
            }
            break :blk false;
        },
    };
}

/// Plan loaded Lander cargo dropoff from GBA ABI (`0x08062524`).
pub fn planLoadedLanderCargoDropoff() callconv(.c) void {
    if (!abi.enter(0x08062524)) return;
    const did_lj = planLoadedLanderCargoDropoffNative();
    finishAbiLongjmpOrReturn(30, did_lj);
}

/// Poll `main_loop.snapshotFrameInputNative` until `(frame_input_shadow_a & mask) != 0` (`0x080631F0`).
pub fn waitForFrameInputMaskNative(mask: u16) void {
    while (true) {
        main_loop.snapshotFrameInputNative();
        if ((mem.readU16(types.addr.frame_input_shadow_a) & mask) != 0) break;
    }
}

/// Wait for frame input mask from GBA ABI (`0x080631F0`).
pub fn waitForFrameInputMask() callconv(.c) void {
    if (!abi.enter(0x080631F0)) return;
    const mask: u16 = @truncate(rt.r[0]);
    if (comptime hal.config.is_native) {
        waitForFrameInputMaskNative(mask);
        abi.retLr();
        return;
    }
    abi.fetches(7);
    abi.pushLr();
    abi.pushReg(4);
    abi.pushReg(5);
    rt.r[4] = mask;
    rt.r[5] = types.addr.frame_input_shadow_a;
    while (true) {
        abi.fetches(4);
        if (!abi.call(main_loop.snapshotFrameInput, 0x080631FD)) return;
        abi.fetches(6);
        const cur = mem.readU16(types.addr.frame_input_shadow_a);
        const masked = rt.r[4] & cur;
        rt.r[1] = cur;
        abi.setRegNz(&rt.r[0], masked);
        rt.cpuSub(null, masked, 0, true);
        if (masked != 0) break;
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturn();
}

/// Advance AI unit queue cursor by one unit/sentinel without `setjmp`/`longjmp` (`0x080642C8`).
pub fn processAiUnitQueueNative() void {
    if (mem.readU8(types.addr.ai_turn_flag_48c4) != 0) return;

    var cursor = mem.readU32(types.addr.ai_unit_queue_cursor);
    const opcode = mem.readU8(cursor);
    if (opcode == 0) {
        mem.writeU16(types.addr.ai_state_51b0, 1);
        return;
    }

    if (opcode == 0x40) {
        mem.writeU8(types.addr.ai_scratch_50f0 +% 0x13, 0);
    } else {
        mem.writeU8(types.addr.selected_unit_idx, opcode);
        const active_unit = mem.readU32(types.addr.unit_list_ptr) +% (@as(u32, opcode) *% @as(u32, types.unit_record_stride));
        mem.writeU32(types.addr.active_unit_ptr, active_unit);
        const u_type = mem.readU8(active_unit +% 0);
        mem.writeU32(types.addr.ai_max_counter_loss_ptr, mem.readU32(types.addr.ai_profile_ptr) +% 4 +% (@as(u32, u_type) *% 12));
        if ((mem.readU8(active_unit +% 1) & 1) != 0 or u_type == 0) {
            mem.writeU32(types.addr.ai_unit_queue_cursor, cursor +% 1);
            return;
        }

        mem.writeU16(types.addr.unit_move_origin, mem.readU8(active_unit +% 2));
        mem.writeU16(types.addr.unit_move_origin +% 2, mem.readU8(active_unit +% 3));
        mem.writeU8(types.addr.ai_flags_5008, mem.readU8(types.addr.ai_flags_5008) & ~@as(u8, 3));
        mem.writeU8(types.addr.ai_scratch_50f0 +% 0x00, 0);
        mem.writeU8(types.addr.ai_scratch_50f0 +% 0x13, 0);
        mem.writeU8(types.addr.ai_scratch_50f0 +% 0x06, 0);
        mem.writeU8(types.addr.ai_scratch_50f0 +% 0x07, 0);

        const ws = mem.cameraStateAddr();
        const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, mem.readU8(active_unit +% 3)));
        const cell = row_off +% mem.readU8(active_unit +% 2);
        mem.writeU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell), 0);
        mem.writeU8(active_unit +% 1, mem.readU8(active_unit +% 1) | 4);

        const rng = math.nextRngNative();
        mem.writeU8(active_unit +% 0x0A, @truncate(rng % 100));
        scoring.updateAiActiveUnitRoleNative();
    }

    var did_longjmp = false;
    if (mem.readU8(mem.readU32(types.addr.ai_unit_queue_cursor)) != 0x40) {
        did_longjmp = actions.dispatchAiUnitByRoleNative();
    }

    if (!did_longjmp) {
        mem.writeU8(types.addr.ai_flags_5008, mem.readU8(types.addr.ai_flags_5008) & ~@as(u8, 2));
        const handler_ptr = mem.readU32(types.addr.ai_phase_handler_ptr);
        switch (handler_ptr & ~@as(u32, 1)) {
            0x0806_46B0 => _ = actions.captureBestPropertyOrWaitNative(),
            0x0806_4820 => _ = actions.resupplyAdjacentUnitNative(),
            0x0806_48A8 => _ = actions.guardPropertyOrCommitAiAttackNative(),
            0x0806_48EC => _ = actions.guardEmptyFriendlyPropertyNative() or
                actions.selectAndCommitBestAiAttackNative() or
                actions.advanceAiUnitByStateNative(),
            0x0806_4900 => scoring.clearAiUnitAssignedFlagsNative(),
            0x0806_490C => actions.tryActivateAiCoPowerNative(),
            0x0806_4980 => _ = actions.planEmptyTransportUnitActionNative(),
            0x0806_49B0 => _ = actions.unloadCargoUnitNative(),
            0x0806_4C58 => _ = actions.planLoadedTransportUnitActionNative(),
            0x0806_4C88 => _ = actions.advanceAiUnitByStateNative(),
            0x0806_4C94 => _ = actions.planInfantryUnitActionNative(),
            0x0806_4DF4 => _ = actions.planLanderUnitActionNative(),
            0x0806_5034 => _ = actions.resupplyOrApproachUnitNative(),
            else => |addr| {
                if (addr != 0) {
                    if (dispatch.recompLookupFn(addr)) |f| {
                        const saved_lr = rt.r[14];
                        f();
                        if (((rt.g_ret ^ 0x0806_43CF) & ~@as(u32, 1)) == 0) rt.g_ret = 0;
                        rt.r[14] = saved_lr;
                    }
                }
            },
        }
    }

    if (mem.readU8(types.addr.ai_scratch_50f0 +% 0x13) != 0) {
        mem.writeU32(types.addr.ai_unit_queue_cursor, mem.readU32(types.addr.ai_unit_queue_cursor) +% 1);
        mem.writeU16(types.addr.ai_state_51b0, 3);
        return;
    }

    cursor = mem.readU32(types.addr.ai_unit_queue_cursor);
    if (mem.readU8(cursor) != 0x40) {
        const ws = mem.cameraStateAddr();
        const cur_unit = mem.readU32(types.addr.active_unit_ptr);
        const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, mem.readU8(cur_unit +% 3)));
        const cell = row_off +% mem.readU8(cur_unit +% 2);
        mem.writeU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell), mem.readU8(types.addr.selected_unit_idx));
    }
    const cur_unit = mem.readU32(types.addr.active_unit_ptr);
    mem.writeU8(cur_unit +% 1, mem.readU8(cur_unit +% 1) & 0xFB);
    mem.writeU32(types.addr.ai_unit_queue_cursor, cursor +% 1);
}

/// Process AI unit queue step from GBA ABI (`0x080642C8`).
/// Preserves exact `setjmp(0x0300_50B0)` + `r[0..13]` parity when `!hal.config.is_native` for `GBA_VALIDATE=1`.
pub fn processAiUnitQueue() callconv(.c) void {
    if (!abi.enter(0x080642C8)) return;
    if (comptime hal.config.is_native) {
        processAiUnitQueueNative();
        abi.retLr();
        return;
    }

    const setjmp_fn = dispatch.recompLookupFn(0x0807_96AC) orelse
        @panic("ai_turn: 0x080796AC missing from dispatch.bx_table");
    const call_via_r0_fn = dispatch.recompLookupFn(0x0807_B44C) orelse
        @panic("ai_turn: 0x0807B44C missing from dispatch.bx_table");

    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            const flag = abi.read8(abi.read32(0x080642E8));
            rt.r[0] = flag;
            rt.cpuAdd(&rt.r[1], flag, 0, true);
            rt.cpuSub(null, rt.r[1], 0, true);
            continue :blk if (rt.CPU_Z) @as(u32, 2) else 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 24;
        },
        2 => {
            abi.fetches(7);
            rt.r[6] = abi.read32(0x080642EC);
            rt.r[3] = abi.read32(rt.r[6]);
            rt.r[0] = abi.read8(rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0, true);
            continue :blk if (!rt.CPU_Z) @as(u32, 4) else 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080642F0);
            abi.setRegNz(&rt.r[0], 1);
            continue :blk 23;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            continue :blk if (rt.CPU_Z) @as(u32, 12) else 5;
        },
        5 => {
            abi.fetches(29);
            const p_unit = abi.read32(0x0806433C);
            const opcode: u32 = abi.read8(rt.r[3]);
            abi.write8(p_unit, @truncate(opcode));
            rt.r[5] = abi.read32(0x08064340);
            const p_base = abi.read32(0x08064344);
            var row_off = ((opcode << 1) +% @as(u32, abi.read8(p_unit)));
            rt.updateNz(opcode << 1);
            row_off <<= 2;
            const list_base = abi.read32(p_base);
            rt.cpuAdd(&rt.r[4], list_base, row_off, true);
            abi.write32(rt.r[5], rt.r[4]);

            const p_rec_ptr = abi.read32(0x08064348);
            const p_rec_tbl = abi.read32(0x0806434C);
            const unit_id: u32 = abi.read8(rt.r[4]);
            rt.r[7] = unit_id;
            var u_off = ((unit_id << 1) +% unit_id) << 2;
            rt.updateNz(unit_id << 1);
            rt.cpuAdd(&u_off, u_off, 4, true);
            var rec_addr: u32 = undefined;
            rt.cpuAdd(&rec_addr, abi.read32(p_rec_tbl), u_off, true);
            rt.r[1] = rec_addr;
            rt.r[2] = p_rec_ptr;
            abi.write32(p_rec_ptr, rec_addr);

            rt.r[1] = abi.read8(rt.r[4] +% 1);
            abi.setRegNz(&rt.r[0], 1 & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0, true);
            continue :blk if (!rt.CPU_Z) @as(u32, 7) else 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0, true);
            continue :blk if (!rt.CPU_Z) @as(u32, 8) else 7;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 1, true);
            abi.write32(rt.r[6], rt.r[0]);
            continue :blk 24;
        },
        8 => {
            abi.fetches(42);
            const dst_xy = abi.read32(0x080643B0);
            rt.r[3] = 0;
            abi.write16(dst_xy, abi.read8(rt.r[4] +% 2));
            abi.write16(dst_xy +% 2, abi.read8(rt.r[4] +% 3));
            const p_b4 = abi.read32(0x080643B4);
            var m0: u32 = 2;
            rt.updateNz(2);
            rt.cpuSub(&m0, 0, m0, true);
            var m1: u32 = 3;
            rt.updateNz(3);
            rt.cpuSub(&m1, 0, m1, true);
            rt.r[6] = abi.read8(p_b4);
            abi.setRegNz(&rt.r[0], (m0 & rt.r[6]) & m1);
            abi.write8(p_b4, @truncate(rt.r[0]));

            const p_b8 = abi.read32(0x080643B8);
            abi.write8(p_b8, 0);
            abi.write8(p_b8 +% 0x13, 0);
            abi.write8(p_b8 +% 6, 0);
            abi.write8(p_b8 +% 7, 0);

            const m_base = abi.read32(abi.read32(0x080643BC));
            const y_off = @as(u32, abi.read8(rt.r[4] +% 3)) << 1;
            var mp: u32 = undefined;
            rt.cpuAdd(&mp, m_base, abi.read32(0x080643C0), true);
            rt.cpuAdd(&mp, mp, y_off, true);
            var idx: u32 = undefined;
            rt.cpuAdd(&idx, abi.read8(rt.r[4] +% 2), abi.read16(mp), true);
            var cell: u32 = undefined;
            rt.cpuAdd(&cell, m_base, 0x12, true);
            rt.cpuAdd(&cell, cell, idx, true);
            abi.write8(cell, 0);

            const s_ptr = abi.read32(rt.r[5]);
            abi.setRegNz(&rt.r[0], 4 | abi.read8(s_ptr +% 1));
            abi.write8(s_ptr +% 1, @truncate(rt.r[0]));
            rt.r[1] = s_ptr;
            rt.r[2] = y_off;
            rt.r[4] = abi.read8(rt.r[4] +% 2);
            rt.r[6] = abi.read32(0x080643C0);
            rt.r[7] = abi.read8(s_ptr +% 1);
            switch (callCheckJumpTarget(math.func_08010A84, 0x080643A1, 0x080643CF)) {
                .jumped => continue :blk 14,
                .ret => return,
                .next => continue :blk 9,
            }
        },
        9 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(rt.r[5]);
            abi.setRegNz(&rt.r[1], 0x64);
            switch (callCheckJumpTarget(math.func_0807B6AC, 0x080643A9, 0x080643CF)) {
                .jumped => continue :blk 14,
                .ret => return,
                .next => continue :blk 10,
            }
        },
        10 => {
            abi.fetches(5);
            abi.write8(rt.r[4] +% 0xA, @truncate(rt.r[0]));
            switch (callCheckJumpTarget(scoring.updateAiActiveUnitRole, 0x080643AF, 0x080643CF)) {
                .jumped => continue :blk 14,
                .ret => return,
                .next => continue :blk 11,
            }
        },
        11 => {
            abi.fetches(3);
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0806443C);
            abi.write8(rt.r[0] +% 0x13, @truncate(rt.r[1]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08064440);
            switch (callCheckJumpTarget(setjmp_fn, 0x080643CF, 0x080643CF)) {
                .jumped, .next => continue :blk 14,
                .ret => return,
            }
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0, true);
            continue :blk if (!rt.CPU_Z) @as(u32, 18) else 15;
        },
        15 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(abi.read32(abi.read32(0x08064444)));
            rt.cpuSub(null, rt.r[0], 0x40, true);
            continue :blk if (rt.CPU_Z) @as(u32, 17) else 16;
        },
        16 => {
            abi.fetches(4);
            switch (callCheckJumpTarget(actions.dispatchAiUnitByRole, 0x080643E1, 0x080643CF)) {
                .jumped => continue :blk 14,
                .ret => return,
                .next => continue :blk 17,
            }
        },
        17 => {
            abi.fetches(12);
            const p_flag = abi.read32(0x08064448);
            var mask3: u32 = 3;
            rt.updateNz(3);
            rt.cpuSub(&mask3, 0, mask3, true);
            rt.r[2] = abi.read8(p_flag);
            abi.setRegNz(&rt.r[0], mask3 & rt.r[2]);
            abi.write8(p_flag, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(abi.read32(0x0806444C));
            switch (callCheckJumpTarget(call_via_r0_fn, 0x080643F5, 0x080643CF)) {
                .jumped => continue :blk 14,
                .ret => return,
                .next => continue :blk 18,
            }
        },
        18 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(abi.read32(0x0806443C) +% 0x13);
            rt.cpuSub(null, rt.r[0], 0, true);
            continue :blk if (!rt.CPU_Z) @as(u32, 22) else 19;
        },
        19 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read8(abi.read32(rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x40, true);
            continue :blk if (rt.CPU_Z) @as(u32, 21) else 20;
        },
        20 => {
            abi.fetches(19);
            const m_base = abi.read32(abi.read32(0x08064450));
            const pos = abi.read32(abi.read32(0x08064454));
            const y_off = @as(u32, abi.read8(pos +% 3)) << 1;
            var mp: u32 = undefined;
            rt.cpuAdd(&mp, m_base, abi.read32(0x08064458), true);
            rt.cpuAdd(&mp, mp, y_off, true);
            var idx: u32 = undefined;
            rt.cpuAdd(&idx, abi.read8(pos +% 2), abi.read16(mp), true);
            var cell: u32 = undefined;
            rt.cpuAdd(&cell, m_base, 0x12, true);
            rt.cpuAdd(&cell, cell, idx, true);
            const val = abi.read8(abi.read32(0x0806445C));
            abi.write8(cell, val);
            rt.r[0] = val;
            rt.r[1] = cell;
            rt.r[2] = y_off;
            rt.r[3] = abi.read8(pos +% 2);
            rt.r[5] = abi.read8(pos +% 3);
            rt.r[6] = abi.read32(0x08064458);
            continue :blk 21;
        },
        21 => {
            abi.fetches(12);
            const pos = abi.read32(abi.read32(0x08064454));
            const b1 = abi.read8(pos +% 1);
            rt.r[1] = pos;
            rt.r[7] = b1;
            abi.setRegNz(&rt.r[0], 0xFB & b1);
            abi.write8(pos +% 1, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], abi.read32(rt.r[4]), 1, true);
            abi.write32(rt.r[4], rt.r[0]);
            continue :blk 24;
        },
        22 => {
            abi.fetches(8);
            const p = abi.read32(0x08064474);
            rt.cpuAdd(&rt.r[0], abi.read32(p), 1, true);
            abi.write32(p, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 3);
            continue :blk 23;
        },
        23 => {
            abi.fetches(3);
            abi.write16(rt.r[1], @truncate(rt.r[0]));
            continue :blk 24;
        },
        24 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            const lr = abi.popReg();
            rt.r[0] = lr;
            rt.r[15] = lr;
            rt.recompReturn(lr);
        },
        else => unreachable,
    }
}

fn drawDebugDecimal(y: u32, val: u32, ret_addr: u32) bool {
    rt.r[0] = 8;
    rt.r[1] = y;
    rt.r[2] = val;
    return callExternalVoidAbi(0x0800_FB59, ret_addr);
}

fn renderAiDebugOverlayImpl() bool {
    const state_val: u32 = @bitCast(@as(i32, mem.readI16(types.addr.ai_state_51b0)));
    if (!drawDebugDecimal(0x28, state_val, 0x0806_819F)) return false;

    const co_cnt = mem.readU32(types.addr.ai_co_power_counter);
    if (!drawDebugDecimal(0x30, co_cnt, 0x0806_81AB)) return false;

    const u_type = mem.readU8(mem.readU32(types.addr.active_unit_ptr) +% 0);
    if (!drawDebugDecimal(0x38, u_type, 0x0806_81B9)) return false;

    const act_state = mem.readU8(mem.readU32(types.addr.active_unit_ptr) +% 0xB);
    if (!drawDebugDecimal(0x40, act_state, 0x0806_81C5)) return false;

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    if (mem.readU8(active_unit +% 0) == 0x17) {
        const cargo_idx = mem.readU8(active_unit +% 7);
        const cargo_ptr = mem.readU32(types.addr.unit_list_ptr) +% (@as(u32, cargo_idx) *% @as(u32, types.unit_record_stride));
        if (!drawDebugDecimal(0x48, mem.readU8(cargo_ptr +% 0xB), 0x0806_81E5)) return false;
    }

    return drawDebugDecimal(0x58, mem.readU8(types.addr.selected_unit_idx), 0x0806_81F1);
}

/// Render AI debug overlay values via OAM decimal printer `0x0800FB58` (`0x0806818C`).
pub fn renderAiDebugOverlayNative() void {
    _ = renderAiDebugOverlayImpl();
}

/// Render AI debug overlay from GBA ABI (`0x0806818C`).
pub fn renderAiDebugOverlay() callconv(.c) void {
    if (!enterVoidAbi(0x0806818C)) return;
    const ok = renderAiDebugOverlayImpl();
    exitVoidAbi(26, ok);
}

test "ai_turn native-signature helpers preserve exact Zig types" {
    try std.testing.expect(@TypeOf(planEmptyApcUnitActionNative) == fn () bool);
    try std.testing.expect(@TypeOf(planEmptyTCopterUnitActionNative) == fn () bool);
    try std.testing.expect(@TypeOf(planLoadedApcUnitActionNative) == fn () bool);
    try std.testing.expect(@TypeOf(planLoadedTCopterUnitActionNative) == fn () bool);
    try std.testing.expect(@TypeOf(planLanderDropoffTerrain8Native) == fn () bool);
    try std.testing.expect(@TypeOf(planLanderDropoffReinforceArmedNative) == fn () bool);
    try std.testing.expect(@TypeOf(planLanderDropoffAntiArmorNative) == fn () bool);
    try std.testing.expect(@TypeOf(planLanderDropoffCaptureNative) == fn () bool);
    try std.testing.expect(@TypeOf(planLanderDropoffArtilleryNative) == fn () bool);
    try std.testing.expect(@TypeOf(planLoadedLanderCargoDropoffNative) == fn () bool);
    try std.testing.expect(@TypeOf(waitForFrameInputMaskNative) == fn (u16) void);
    try std.testing.expect(@TypeOf(processAiUnitQueueNative) == fn () void);
    try std.testing.expect(@TypeOf(renderAiDebugOverlayNative) == fn () void);
}
