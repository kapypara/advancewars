//! Lifted Advance Wars entity/unit overlay, palette & badge helpers (`0x08019970..0x08021DF8`).

const std = @import("std");
const rt = @import("runtime");
const abi = @import("abi.zig");
const battle = @import("battle.zig");
const bios = @import("bios.zig");
const co = @import("co.zig");
const dispatch = @import("dispatch.zig");
const dma = @import("dma.zig");
const hal = @import("hal.zig");
const hw = @import("hw.zig");
const low_peel_1 = @import("legacy/low_peel_1.zig");
const low_peel_10 = @import("legacy/low_peel_10.zig");
const low_peel_11 = @import("legacy/low_peel_11.zig");
const low_peel_12 = @import("legacy/low_peel_12.zig");
const low_peel_16 = @import("legacy/low_peel_16.zig");
const low_peel_18 = @import("legacy/low_peel_18.zig");
const low_peel_3 = @import("legacy/low_peel_3.zig");
const low_peel_4 = @import("legacy/low_peel_4.zig");
const low_peel_6 = @import("legacy/low_peel_6.zig");
const low_peel_8 = @import("legacy/low_peel_8.zig");
const low_peel_9 = @import("legacy/low_peel_9.zig");
const map = @import("map.zig");
const math = @import("math.zig");
const mem = @import("mem.zig");
const pathfinding = @import("pathfinding.zig");
const proc = @import("proc.zig");
const sound = @import("sound.zig");
const sprite_anim = @import("sprite_anim.zig");
const state_mod = @import("state.zig");
const tail_low = @import("legacy/tail_low.zig");
const types = @import("types.zig");
const ui = @import("ui.zig");
const turn = @import("turn.zig");

/// Typed cross-module bridge looking up a unit stats/data record (`func_0801B8D4`).
pub inline fn lookupUnitRecordCall(comptime ret_addr: u32) bool {
    return abi.call(func_0801B8D4, ret_addr);
}

/// Entity slot byte stride at `*[0x0828_2CBC]`.
pub const entity_stride: u32 = types.entity_stride;

/// Add `delta` to `cur` army gold and clamp to `types.max_army_funds` (`999,999`).
pub inline fn clampArmyFunds(cur: u32, delta: u32) u32 {
    const sum = cur +% delta;
    return if (sum > types.max_army_funds) types.max_army_funds else sum;
}

/// Native Zig helper to add clamped funds to an army entity slot.
pub fn addArmyFundsNative(slot_idx: u16, delta: u32) void {
    const entity_base = mem.entityTableBase();
    const slot_addr = entity_base +% @as(u32, slot_idx) *% @as(u32, types.entity_stride);
    const prev = mem.readU32(slot_addr +% @offsetOf(types.UnitEntity, "gold"));
    mem.writeU32(slot_addr +% @offsetOf(types.UnitEntity, "gold"), clampArmyFunds(prev, delta));
}

/// Add `r1` gold to army entity `u16(r0)` clamped to `types.max_army_funds` (`0x08024154`).
pub fn addArmyFunds() callconv(.c) void {
    if (!abi.enter(0x08024154)) return;
    if (comptime hal.config.is_native) {
        addArmyFundsNative(@truncate(rt.r[0]), rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(15);
    const slot_idx: u16 = @truncate(rt.r[0]);
    const entity_base = mem.entityTableBase();
    const stride: u32 = @intCast(types.entity_stride);
    rt.r[3] = entity_base;
    abi.setRegNz(&rt.r[0], @as(u32, slot_idx) *% stride);
    rt.cpuAdd(&rt.r[2], rt.r[0], entity_base, true);
    const prev = mem.readU32(rt.r[2] +% @offsetOf(types.UnitEntity, "gold"));
    const clamped = clampArmyFunds(prev, rt.r[1]);
    rt.cpuAdd(&rt.r[0], prev, rt.r[1], true);
    mem.writeU32(rt.r[2] +% @offsetOf(types.UnitEntity, "gold"), rt.r[0]);
    rt.r[1] = types.max_army_funds;
    rt.cpuSub(null, rt.r[0], rt.r[1], true);
    if (rt.CPU_C and !rt.CPU_Z) {
        abi.fetches(3);
        mem.writeU32(rt.r[2] +% @offsetOf(types.UnitEntity, "gold"), clamped);
    }
    abi.fetches(3);
    abi.retLr();
}

fn pushRegs(comptime regs: []const u5) void {
    inline for (0..regs.len) |i| {
        const idx = regs[regs.len - 1 - i];
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[idx]);
    }
}

fn popRegsSeq(comptime regs: []const u5) void {
    inline for (regs, 0..) |r, idx| {
        rt.r[r] = if (idx == 0) rt.bus_read32(rt.r[13]) else rt.bus_read32s(rt.r[13]);
        rt.r[13] +%= 4;
    }
}

fn stmRegs(comptime base: u5, comptime regs: []const u5) void {
    var addr: u32 = rt.r[base];
    inline for (regs) |r| {
        abi.write32(addr, rt.r[r]);
        addr +%= 4;
    }
    rt.r[base] = addr;
}

fn ldmRegs(comptime base: u5, comptime regs: []const u5) void {
    var addr: u32 = rt.r[base];
    inline for (regs, 0..) |r, idx| {
        rt.r[r] = if (idx == 0) rt.bus_read32(addr) else rt.bus_read32s(addr);
        addr +%= 4;
    }
    rt.r[base] = addr;
}

fn callAbiPreservingLr(func: *const fn () callconv(.c) void, ret_addr: u32) bool {
    const saved_lr = rt.r[14];
    const ok = abi.call(func, ret_addr);
    if (ok) rt.r[14] = saved_lr;
    return ok;
}

/// Compute property capture progress increment for unit `hp` and CO `capture_speed_shift`.
pub fn computeCaptureIncrement(hp: u8, co_capture_shift: i8) u8 {
    const vis: i32 = battle.visualHp(hp);
    const shift: u5 = @intCast(@as(u32, @bitCast(@as(i32, 8) -% @as(i32, co_capture_shift))) & 0x1F);
    return @truncate(@as(u32, @bitCast(vis +% (vis >> shift))));
}

/// Advance property capture points (20 threshold) returning new progress (`0` on capture) and completion flag.
pub fn advanceCaptureProgress(cur_pts: u8, inc: u8) struct { pts: u8, captured: bool } {
    const total: u8 = cur_pts +% inc;
    return if (total >= 20) .{ .pts = 0, .captured = true } else .{ .pts = total, .captured = false };
}

/// Spend `cost` gold from army entity `slot_idx`, saturating `total_spent` at `max_army_funds` (`0x08024128`).
pub fn spendArmyFundsNative(slot_idx: u16, cost: u32) void {
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), slot_idx);
    mem.writeU32(slot_addr +% @offsetOf(types.UnitEntity, "gold"), mem.readU32(slot_addr +% @offsetOf(types.UnitEntity, "gold")) -% cost);
    const spent = mem.readU32(slot_addr +% @offsetOf(types.UnitEntity, "total_spent")) +% cost;
    mem.writeU32(slot_addr +% @offsetOf(types.UnitEntity, "total_spent"), @min(spent, types.max_army_funds));
}

/// Consume `amount` fuel from `unit_ptr`, clamping at `0` while preserving bit 7 (`0x0802417C`).
pub fn consumeUnitFuelNative(unit_ptr: u32, amount: u8) void {
    const fuel_addr = unit_ptr +% @offsetOf(types.UnitRecord, "fuel");
    const raw = mem.readU8(fuel_addr);
    const cur = raw & 0x7F;
    const next: u8 = if (cur < amount) 0 else cur - amount;
    mem.writeU8(fuel_addr, (raw & 0x80) | (next & 0x7F));
}

/// Return true if army slot `army_slot` still owns an HQ (`hq_x` bit 7 clear) (`0x08025194`).
pub fn armyHasHqNative(army_slot: u8) bool {
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    return (mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "hq_x")) & 0x80) == 0;
}

/// Return true if `army_a` and `army_b` are hostile (`(ally_mask[a] & team_bit[b]) == 0`) (`0x080253D4`).
pub fn areArmiesHostileNative(army_a: u16, army_b: u16) bool {
    const base = mem.entityTableBase();
    const mask_a = mem.readU8(mem.entitySlotAddr(base, army_a) +% @offsetOf(types.UnitEntity, "ally_mask"));
    const bit_b = mem.readU8(mem.entitySlotAddr(base, army_b) +% @offsetOf(types.UnitEntity, "team_bit"));
    return (mask_a & bit_b) == 0;
}

/// Return true if unit `unit_idx` belongs to the same team as the active army (`0x08025410`).
pub fn isUnitAlliedWithActiveArmyNative(unit_idx: i16) bool {
    const base = mem.entityTableBase();
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const active_team = mem.readU8(mem.entitySlotAddr(base, active_army) +% @offsetOf(types.UnitEntity, "team_id"));
    const unit_slot: u32 = @as(u32, @bitCast(@as(i32, unit_idx) >> 6)) +% 1;
    const unit_team = mem.readU8(base +% unit_slot *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_id"));
    return active_team == unit_team;
}

/// Return true if units `unit_a_idx` and `unit_b_idx` share the same `team_id` (`0x0802544C`).
pub fn areUnitsSameTeamNative(unit_a_idx: i16, unit_b_idx: i16) bool {
    const base = mem.entityTableBase();
    const slot_a: u32 = @as(u32, @bitCast(@as(i32, unit_a_idx) >> 6)) +% 1;
    const slot_b: u32 = @as(u32, @bitCast(@as(i32, unit_b_idx) >> 6)) +% 1;
    const team_a = mem.readU8(base +% slot_a *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_id"));
    const team_b = mem.readU8(base +% slot_b *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_id"));
    return team_a == team_b;
}

/// Return true if unit `unit_idx` belongs to the same team as non-neutral tile `tile_byte` owner (`0x08025484`).
pub fn isUnitAlliedWithTileOwnerNative(unit_idx: u16, tile_byte: u8) bool {
    const owner = tile_byte >> 5;
    if (owner == 0) return false;
    const base = mem.entityTableBase();
    const unit_slot: u32 = @as(u32, @bitCast(@as(i32, @as(i16, @bitCast(unit_idx))) >> 6)) +% 1;
    const unit_team = mem.readU8(base +% unit_slot *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_id"));
    const owner_team = mem.readU8(mem.entitySlotAddr(base, owner) +% @offsetOf(types.UnitEntity, "team_id"));
    return unit_team == owner_team;
}

/// Resupply primary ammo on `unit_ptr` up to max ammo (charging active army if `paid != 0`), returning total cost (`0x08029C1C`).
pub fn resupplyUnitAmmoNative(unit_ptr: u32, paid: u8) u32 {
    const hp_addr = unit_ptr +% @offsetOf(types.UnitRecord, "hp_flags");
    const hp = mem.readU8(hp_addr) & 0x7F;
    const utype = mem.readU8(unit_ptr);
    const stats = types.UnitStats.entryAddr(utype);
    const unit_cost: u32 = if (hp == 0)
        0
    else
        @as(u16, @truncate(@as(u32, @intCast(battle.visualHp(hp))) *% mem.readU16(stats +% types.UnitStats.ammo_cost_off)));
    const max_ammo = mem.readU8(stats +% types.UnitStats.max_ammo_off);
    var total: u32 = 0;
    while (types.UnitRecord.primaryAmmo(mem.readU16(hp_addr)) != max_ammo) {
        if (paid != 0) {
            const active_army = mem.readU16(types.addr.active_cursor_state);
            const funds = mem.readU32(mem.entitySlotAddr(mem.entityTableBase(), active_army));
            if (funds < unit_cost) break;
            spendArmyFundsNative(active_army, unit_cost);
        }
        total +%= unit_cost;
        const word = mem.readU16(hp_addr);
        const next_ammo: u16 = (@as(u16, types.UnitRecord.primaryAmmo(word)) +% 1) & 0x0F;
        mem.writeU16(hp_addr, (word & 0xF87F) | (next_ammo << 7));
    }
    return total;
}

/// Resupply fuel on `unit_ptr` up to max fuel (charging active army if `paid != 0`), returning total cost (`0x08029CEC`).
pub fn resupplyUnitFuelNative(unit_ptr: u32, paid: u8) u32 {
    const hp = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "hp_flags")) & 0x7F;
    const unit_cost: u32 = if (hp == 0) 0 else @as(u16, @truncate(@as(u32, @intCast(battle.visualHp(hp)))));
    const max_fuel = mem.readU8(types.UnitStats.entryAddr(mem.readU8(unit_ptr)) +% types.UnitStats.max_fuel_off);
    var total: u32 = 0;
    const fuel_addr = unit_ptr +% @offsetOf(types.UnitRecord, "fuel");
    while ((mem.readU8(fuel_addr) & 0x7F) != max_fuel) {
        if (paid != 0) {
            const active_army = mem.readU16(types.addr.active_cursor_state);
            const funds = mem.readU32(mem.entitySlotAddr(mem.entityTableBase(), active_army));
            if (funds < unit_cost) break;
            spendArmyFundsNative(active_army, unit_cost);
        }
        total +%= unit_cost;
        const raw = mem.readU8(fuel_addr);
        mem.writeU8(fuel_addr, (raw & 0x80) | (((raw & 0x7F) +% 1) & 0x7F));
    }
    return total;
}

/// Repair up to `max_steps` visual HP (+10 internal HP each, charging active army if `paid != 0`), rounding up to 10 (`0x08029D9C`).
pub fn repairUnitHpNative(unit_ptr: u32, max_steps: u16, paid: u8) u32 {
    const utype = mem.readU8(unit_ptr);
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const base_1hp: i32 = mem.readU16(types.UnitStats.entryAddr(utype) +% types.UnitStats.repair_cost_1hp_off);
    const mod_delta: i32 = mem.readI16(co.unitModifierPtrNative(active_army, utype) +% types.CoPower.mod_repair_cost_delta_off);
    const off = co.armyCoTableOffsetNative(active_army);
    const cost_pct: i32 = mem.readU8(
        types.addr.co_data_table +% off.co_off +% off.active_off +% types.CoPower.cost_scale_pct_off,
    );
    const step_cost: u32 = @as(u16, @truncate(@as(u32, @bitCast(@divTrunc(cost_pct *% (base_1hp +% mod_delta), 100)))));

    var total: u32 = 0;
    var steps: u16 = max_steps;
    const hp_addr = unit_ptr +% @offsetOf(types.UnitRecord, "hp_flags");
    while (steps != 0) {
        const raw = mem.readU8(hp_addr);
        const hp = raw & 0x7F;
        if (hp != 0 and @divTrunc(@as(i32, hp) - 1, 10) == 9) break;
        if (paid != 0) {
            const cur_army = mem.readU16(types.addr.active_cursor_state);
            if (mem.readU32(mem.entitySlotAddr(mem.entityTableBase(), cur_army)) < step_cost) break;
            spendArmyFundsNative(cur_army, step_cost);
        }
        total +%= step_cost;
        var next_hp: u8 = (hp +% 10) & 0x7F;
        if (next_hp > 100) next_hp = 100;
        mem.writeU8(hp_addr, (raw & 0x80) | next_hp);
        steps -%= 1;
    }

    const raw_end = mem.readU8(hp_addr);
    const hp_end = raw_end & 0x7F;
    const final_hp: u8 = if (hp_end == 0) 0 else @truncate(@as(u32, @intCast(battle.visualHp(hp_end) * 10)));
    mem.writeU8(hp_addr, (raw_end & 0x80) | (final_hp & 0x7F));
    return total;
}

/// Resupply ammo and fuel for all cargo units carried in `transport_ptr`, returning combined cost (`0x0802A7A4`).
pub fn resupplyTransportCargoNative(transport_ptr: u32) u32 {
    const utype = mem.readU8(transport_ptr);
    const cap_tbl = mem.readU32(types.UnitStats.entryAddr(utype) +% types.UnitStats.transport_table_ptr_off);
    const cap = mem.readU8(cap_tbl);
    var total: u32 = 0;
    const list_base = mem.unitListBase();
    var slot: u32 = 0;
    while (slot < cap) : (slot += 1) {
        const cargo_idx = mem.readU8(transport_ptr +% @offsetOf(types.UnitRecord, "cargo_a") +% slot);
        if (cargo_idx != 0) {
            const cargo_ptr = mem.unitRecordAddr(list_base, cargo_idx);
            total +%= resupplyUnitAmmoNative(cargo_ptr, 0);
            total +%= resupplyUnitFuelNative(cargo_ptr, 0);
        }
    }
    return total;
}

/// Spend `r1` gold from army entity `u16(r0)` (`0x08024128`).
pub fn spendArmyFunds() callconv(.c) void {
    if (!abi.enter(0x08024128)) return;
    if (comptime hal.config.is_native) {
        spendArmyFundsNative(@truncate(rt.r[0]), rt.r[1]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[2] = abi.read32(0x0802414C);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[2] +% 0x4, rt.r[0]);
            rt.r[1] = abi.read32(0x08024150);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.write32(rt.r[2] +% 0x4, rt.r[1]);
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

/// Consume `u8(r1)` fuel from unit `r0`, clamping at `0` (`0x0802417C`).
pub fn consumeUnitFuel() callconv(.c) void {
    if (!abi.enter(0x0802417C)) return;
    if (comptime hal.config.is_native) {
        consumeUnitFuelNative(rt.r[0], @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[2] = abi.read8(rt.r[4] +% 0x6);
            abi.setRegNz(&rt.r[3], rt.r[2] << 25);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 25);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[4] +% 0x6, @truncate(rt.r[0]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(11);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[4] +% 0x6, @truncate(rt.r[1]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

/// Return `1` if army slot `u8(r0)` owns an HQ (`0x08025194`).
pub fn armyHasHq() callconv(.c) void {
    if (!abi.enter(0x08025194)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(armyHasHqNative(@truncate(rt.r[0])));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x080251B4);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x29, true);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

/// Return `1` if armies `u16(r0)` and `u16(r1)` are hostile (`0x080253D4`).
pub fn areArmiesHostile() callconv(.c) void {
    if (!abi.enter(0x080253D4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(areArmiesHostileNative(@truncate(rt.r[0]), @truncate(rt.r[1])));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[2] = abi.read32(0x08025404);
            rt.r[4] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x68);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x27, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

/// Return `1` if unit `i16(r0)` shares `team_id` with the active army (`0x08025410`).
pub fn isUnitAlliedWithActiveArmy() callconv(.c) void {
    if (!abi.enter(0x08025410)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isUnitAlliedWithActiveArmyNative(@truncate(@as(i32, @bitCast(rt.r[0])))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x0802543C);
            rt.r[1] = abi.read32(0x08025440);
            rt.r[4] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 22));
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8E, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

/// Return `1` if units `i16(r0)` and `i16(r1)` share the same `team_id` (`0x0802544C`).
pub fn areUnitsSameTeam() callconv(.c) void {
    if (!abi.enter(0x0802544C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(areUnitsSameTeamNative(@truncate(@as(i32, @bitCast(rt.r[0]))), @truncate(@as(i32, @bitCast(rt.r[1])))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 22));
            rt.r[2] = abi.read32(0x08025478);
            rt.r[4] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x68);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8E, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 22));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8E, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

/// Return `1` if unit `u16(r0)` shares `team_id` with non-neutral tile `u8(r1)` (`0x08025484`).
pub fn isUnitAlliedWithTileOwner() callconv(.c) void {
    if (!abi.enter(0x08025484)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isUnitAlliedWithTileOwnerNative(@truncate(rt.r[0]), @truncate(rt.r[1])));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 29);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 22));
            rt.r[0] = abi.read32(0x080254B4);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8E, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

/// Resupply primary ammo on unit `r0` (`paid=u8(r1)`), returning total cost (`0x08029C1C`).
pub fn resupplyUnitAmmo() callconv(.c) void {
    if (!abi.enter(0x08029C1C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = resupplyUnitAmmoNative(rt.r[0], @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08029C43)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[0] << 21);
            rt.r[2] = abi.read32(0x08029CDC);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 28);
            rt.r[0] = abi.read8(rt.r[0] +% 0xD);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[2] = abi.read32(0x08029C5C);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            continue :blk 3;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08029CE0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08029CE4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (!rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(25);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 21);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 28);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.r[3] = abi.read32(0x08029CE8);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            abi.write16(rt.r[4] +% 0x4, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[2] << 21);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 28);
            rt.r[0] = abi.read8(rt.r[0] +% 0xD);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(spendArmyFunds, 0x08029CA1)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

/// Resupply fuel on unit `r0` (`paid=u8(r1)`), returning total cost (`0x08029CEC`).
pub fn resupplyUnitFuel() callconv(.c) void {
    if (!abi.enter(0x08029CEC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = resupplyUnitFuelNative(rt.r[0], @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08029D11)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x6);
            abi.setRegNz(&rt.r[1], rt.r[0] << 25);
            rt.r[2] = abi.read32(0x08029D90);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 25);
            rt.r[0] = abi.read8(rt.r[0] +% 0x12);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            continue :blk 3;
        },
        5 => {
            abi.fetches(3);
            rt.r[8] = rt.r[2];
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08029D94);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08029D98);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (!rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(25);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[5], true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[2] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x80);
            rt.cpuSub(&rt.r[3], 0, rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            abi.write8(rt.r[4] +% 0x6, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[2] << 25);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[2] >> 25);
            rt.r[0] = abi.read8(rt.r[0] +% 0x12);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(spendArmyFunds, 0x08029D57)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

/// Repair up to `u16(r1)` steps (+10 HP each) on unit `r0` (`paid=u8(r2)`), returning cost (`0x08029D9C`).
pub fn repairUnitHp() callconv(.c) void {
    if (!abi.enter(0x08029D9C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = repairUnitHpNative(rt.r[0], @truncate(rt.r[1]), @truncate(rt.r[2]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(43);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[2] = abi.read32(0x08029DFC);
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x18);
            rt.r[12] = rt.r[0];
            rt.r[2] = abi.read32(0x08029E00);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[3] = abi.read32(0x08029E04);
            rt.r[4] = abi.read32(0x08029E08);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[6] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            rt.r[6] = abi.read8(rt.r[2] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[6] << 7);
            rt.cpuAdd(&rt.r[6], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x08029E0C);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.r[9] = rt.r[8];
            rt.r[10] = rt.r[4];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 3;
        },
        3 => {
            abi.fetches(24);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[0], true);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[2] = rt.r[12];
            rt.cpuAdd(&rt.r[4], rt.r[2], rt.r[0], true);
            rt.r[2] = rt.r[9];
            rt.r[6] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[3], rt.r[0] << 7);
            rt.r[6] = abi.read32(0x08029E50);
            rt.r[0] = abi.read8(rt.r[6] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x08029E69)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08029EE1)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08029EFB)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 19;
        },
        15 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08029F04);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08029F08);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(21);
            rt.r[6] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[4], true);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            rt.r[2] = abi.read8(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            abi.setRegNz(&rt.r[1], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x80);
            rt.cpuSub(&rt.r[3], 0, rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[5] +% 0x4, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        18 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            continue :blk 19;
        },
        19 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0x7F);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[5] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[13] +%= 0x8;
            continue :blk 23;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(spendArmyFunds, 0x08029E91)) return;
            continue :blk 16;
        },
        21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[5] +% 0x4, @truncate(rt.r[1]));
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            rt.r[1] = abi.read32(0x08029F0C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 8;
        },
        23 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

/// Resupply ammo & fuel for all cargo carried by transport `r0`, returning cost (`0x0802A7A4`).
pub fn resupplyTransportCargo() callconv(.c) void {
    if (!abi.enter(0x0802A7A4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = resupplyTransportCargoNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = abi.read32(0x0802A82C);
            rt.r[2] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0802A830);
            rt.r[8] = rt.r[0];
            rt.r[9] = rt.r[2];
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x7, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(12);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(resupplyUnitAmmo, 0x0802A7EF)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[9];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(resupplyUnitFuel, 0x0802A805)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            continue :blk 5;
        },
        else => unreachable,
    }
}
/// Spawn unit at `(i16(r0), i16(r1), type=i16(r2))`, clear active-wait bit, and refresh board (`0x080242DC`).
pub fn spawnMapUnit() callconv(.c) void {
    if (!abi.enter(0x080242DC)) return;
    abi.fetches(11);
    abi.pushLr();
    const x_s16: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const y_s16: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const id_s16: i16 = @bitCast(@as(u16, @truncate(rt.r[2])));
    abi.setRegNz(&rt.r[0], @bitCast(@as(i32, x_s16)));
    abi.setRegNz(&rt.r[1], @bitCast(@as(i32, y_s16)));
    abi.setRegNz(&rt.r[2], @bitCast(@as(i32, id_s16)));
    if (!abi.call(createAndRegisterUnit, 0x080242EF)) return;

    abi.fetches(5);
    const unit_ptr = rt.r[0];
    rt.r[1] = unit_ptr;
    rt.cpuSub(null, unit_ptr, 0, true);
    if (unit_ptr == 0) {
        abi.fetches(3);
        abi.setRegNz(&rt.r[0], 0);
    } else {
        abi.fetches(8);
        const flags = mem.readU8(unit_ptr +% 1);
        rt.r[2] = flags;
        abi.setRegNz(&rt.r[0], flags & 0xFE);
        mem.writeU8(unit_ptr +% 1, @truncate(rt.r[0]));
        if (!abi.call(map.refreshMapFogAndDisplay, 0x08024301)) return;
        abi.fetches(4);
        abi.setRegNz(&rt.r[0], 1);
    }

    abi.fetches(4);
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Native Zig helper clearing all 256 `UnitRecord` slots and `unit_active_count`.
pub fn clearAllUnitSlotsNative() void {
    const list_base = mem.unitListBase();
    for (0..types.unit_record_count) |idx| {
        mem.writeU8(mem.unitRecordAddr(list_base, idx), 0);
    }
    mem.writeU16(types.addr.unit_active_count, 0);
}

/// Native Zig helper counting active armies `1..4`.
pub fn countAliveArmiesNative() u8 {
    var count: u8 = 0;
    var army: u8 = 1;
    while (army <= 4) : (army += 1) {
        if (mem.readU8(types.addr.army_alive_table +% army) != 0) {
            count +%= 1;
        }
    }
    return count;
}

/// Native Zig helper reading unit descriptor entry from `addr.unit_data_table_9e88`.
pub fn getUnitDescriptorEntryNative(idx: i16) u32 {
    const off: u32 = @bitCast(@as(i32, idx) << 2);
    return mem.readU32(types.addr.unit_data_table_9e88 +% off);
}

/// Native Zig helper testing unit capability table entry.
pub fn hasUnitCapabilityNative(unit_ptr: u32) bool {
    const unit_type = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "unit_type"));
    return mem.readU8(types.addr.unit_cap_table_2ee5 +% unit_type) != 0;
}

/// Native Zig helper clearing active unit moved state flags above bit `0..2` when moved.
pub fn clearUnitMovedFlagsNative() void {
    const orig = mem.readU32(types.addr.unit_move_origin);
    const tgt = mem.readU32(types.addr.unit_move_target);
    if (orig != tgt) {
        const unit_ptr = mem.readU32(types.addr.active_unit_ptr);
        const prev = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "state_flags"));
        mem.writeU8(unit_ptr +% @offsetOf(types.UnitRecord, "state_flags"), prev & 0x7);
    }
}

/// Native Zig helper copying `unit_move_target` into `unit_move_origin`.
pub fn commitUnitMoveOriginNative() void {
    mem.writeU16(types.addr.unit_move_origin, mem.readU16(types.addr.unit_move_target));
    mem.writeU16(types.addr.unit_move_origin +% 2, mem.readU16(types.addr.unit_move_target +% 2));
}

/// Clear all 256 unit slots (`status = 0`) and reset `unit_active_count` (`0x080244FC`).
pub fn clearAllUnitSlots() callconv(.c) void {
    if (!abi.enter(0x080244FC)) return;
    if (comptime hal.config.is_native) {
        clearAllUnitSlotsNative();
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);

    const list_base = mem.unitListBase();
    var idx: usize = 0;
    while (idx < types.unit_record_count) : (idx += 1) {
        abi.fetches(9);
        mem.writeU8(mem.unitRecordAddr(list_base, idx), 0);
    }

    abi.fetches(7);
    mem.writeU16(types.addr.unit_active_count, 0);
    rt.r[1] = 0xFFFF_FFFF;
    rt.r[2] = types.unit_record_count * types.unit_record_stride;
    rt.r[3] = 0;
    rt.cpuSub(null, 0xFFFF_FFFF, 0, true);
    abi.setRegNz(&rt.r[0], 0);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturn();
}

/// Count active armies (`1..4`) with non-zero state in `army_alive_table` (`0x08024884`).
pub fn countAliveArmies() callconv(.c) void {
    if (!abi.enter(0x08024884)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = countAliveArmiesNative();
        abi.retLr();
        return;
    }
    abi.fetches(5);
    var count: u8 = 0;
    var army: u8 = 1;
    while (army <= 4) : (army += 1) {
        abi.fetches(6);
        const alive = mem.readU8(types.addr.army_alive_table +% army);
        rt.cpuSub(null, alive, 0, true);
        if (alive != 0) {
            abi.fetches(5);
            count +%= 1;
        }
        abi.fetches(7);
    }
    abi.fetches(4);
    rt.r[1] = 5;
    rt.r[2] = count;
    rt.r[3] = types.addr.army_alive_table;
    rt.cpuAdd(&rt.r[0], count, 0, true);
    abi.retLr();
}

/// Read `u32` entry from unit descriptor table `addr.unit_data_table_9e88` indexed by `i16(r0)` (`0x08024CC0`).
pub fn getUnitDescriptorEntry() callconv(.c) void {
    if (!abi.enter(0x08024CC0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getUnitDescriptorEntryNative(@bitCast(@as(u16, @truncate(rt.r[0]))));
        abi.retLr();
        return;
    }
    abi.fetches(8);
    rt.r[1] = types.addr.unit_data_table_9e88;
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    rt.r[0] = mem.readU32(rt.r[0]);
    abi.retLr();
}

/// Return `1` in `r0` if unit `r0` has non-zero capability byte in `addr.unit_cap_table_2ee5`, else `0` (`0x08025874`).
pub fn hasUnitCapability() callconv(.c) void {
    if (!abi.enter(0x08025874)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(hasUnitCapabilityNative(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(8);
    const unit_type = mem.readU8(rt.r[0] +% @offsetOf(types.UnitRecord, "unit_type"));
    rt.r[1] = types.addr.unit_cap_table_2ee5;
    rt.cpuAdd(&rt.r[1], unit_type, rt.r[1], true);
    const flag = mem.readU8(rt.r[1]);
    rt.cpuSub(null, flag, 0, true);
    if (!rt.CPU_Z) {
        abi.fetches(3);
        abi.setRegNz(&rt.r[0], 1);
    } else {
        abi.fetches(4);
        abi.setRegNz(&rt.r[0], 0);
    }
    abi.fetches(3);
    abi.retLr();
}

/// Clear active unit state flags above bit `0..2` when move target differs from origin (`0x08026020`).
pub fn clearUnitMovedFlags() callconv(.c) void {
    if (!abi.enter(0x08026020)) return;
    if (comptime hal.config.is_native) {
        clearUnitMovedFlagsNative();
        abi.retLr();
        return;
    }
    abi.fetches(8);
    const orig = mem.readU32(types.addr.unit_move_origin);
    const tgt = mem.readU32(types.addr.unit_move_target);
    rt.r[1] = orig;
    rt.r[0] = tgt;
    rt.cpuSub(null, orig, tgt, true);
    if (!rt.CPU_Z) {
        abi.fetches(8);
        const unit_ptr = mem.readU32(types.addr.active_unit_ptr);
        rt.r[1] = unit_ptr;
        const prev = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "state_flags"));
        rt.r[2] = prev;
        abi.setRegNz(&rt.r[0], 0x7 & prev);
        mem.writeU8(unit_ptr +% @offsetOf(types.UnitRecord, "state_flags"), @truncate(rt.r[0]));
    }
    abi.fetches(3);
    abi.retLr();
}

/// Copy `(x, y)` halfword pair from `addr.unit_move_target` into `addr.unit_move_origin` (`0x08026048`).
pub fn commitUnitMoveOrigin() callconv(.c) void {
    if (!abi.enter(0x08026048)) return;
    if (comptime hal.config.is_native) {
        commitUnitMoveOriginNative();
        abi.retLr();
        return;
    }
    abi.fetches(9);
    rt.r[2] = types.addr.unit_move_origin;
    rt.r[1] = types.addr.unit_move_target;
    const x = mem.readU16(rt.r[1]);
    mem.writeU16(rt.r[2], x);
    const y = mem.readU16(rt.r[1] +% 2);
    mem.writeU16(rt.r[2] +% 2, y);
    rt.r[0] = y;
    abi.retLr();
}

/// Load unit/army palette into palette RAM slot `0x160` size `0x20` for entity `u16(r0)` (`0x08019970`).
pub fn func_08019970() callconv(.c) void {
    if (!abi.enter(0x08019970)) return;
    abi.fetches(20);
    abi.pushLr();
    const slot_idx: u16 = @truncate(rt.r[0]);
    const entity_base = mem.entityTableBase();
    const army = mem.readU8(mem.entitySlotAddr(entity_base, slot_idx) +% @offsetOf(types.UnitEntity, "army_id"));
    const pal_base = abi.read32(0x0801999C);
    rt.r[0] = ((@as(u32, army) +% 4) << 5) +% pal_base;
    rt.r[1] = 0x160;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08019995)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear scroll offsets `0x0300_1D48`/`0x0300_0DBC`, mark active entity `+0x1E=1`, run `0x08021DF8` (`0x0801C150`).
pub fn func_0801C150() callconv(.c) void {
    if (!abi.enter(0x0801C150)) return;
    abi.fetches(19);
    abi.pushLr();
    abi.write16(abi.read32(0x0801C178), 0);
    abi.write16(abi.read32(0x0801C17C), 0);
    const active = abi.read16(abi.read32(0x0801C180));
    const entity_base = mem.entityTableBase();
    mem.writeU8(mem.entitySlotAddr(entity_base, active) +% @offsetOf(types.UnitEntity, "active_flag"), 1);
    rt.r[2] = active;
    if (!abi.call(func_08021DF8, 0x0801C173)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn spawnProcDefZero(comptime def_pool_ref: u32, comptime ret_addr: u32) bool {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(def_pool_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_6.func_0801320C, ret_addr)) return false;
    return true;
}

/// Spawn proc `0x0828_5954` with parent `0` (`0x0801C188`).
pub fn func_0801C188() callconv(.c) void {
    if (!abi.enter(0x0801C188)) return;
    if (!spawnProcDefZero(0x0801C198, 0x0801C193)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn unit overlay proc (`0x0801C544` -> `0x0801C188`).
pub fn func_0801C544() callconv(.c) void {
    if (!abi.enter(0x0801C544)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_0801C188, 0x0801C54B)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn unit overlay proc (`0x0801C550` -> `0x0801C188`).
pub fn func_0801C550() callconv(.c) void {
    if (!abi.enter(0x0801C550)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_0801C188, 0x0801C557)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Trigger effect at `(obj.+0x1E, obj.+0x20)` (`0x0801C5D8` -> `0x0802928C`).
pub fn func_0801C5D8() callconv(.c) void {
    if (!abi.enter(0x0801C5D8)) return;
    abi.fetches(10);
    abi.pushLr();
    const obj = rt.r[0];
    const x: u32 = @bitCast(abi.signExtend16(abi.read16(obj +% 0x1E)));
    const y: u32 = @bitCast(abi.signExtend16(abi.read16(obj +% 0x20)));
    rt.r[3] = 0x20;
    rt.r[2] = x;
    rt.r[1] = y;
    rt.r[0] = x;
    if (!abi.call(ui.focusCursorAndPanCamera, 0x0801C5E9)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn unit badge from `(u8(obj.+0x1E), u8(obj.+0x20))` (`0x0801C5EC` -> `0x0801CCD4`).
pub fn func_0801C5EC() callconv(.c) void {
    if (!abi.enter(0x0801C5EC)) return;
    abi.fetches(10);
    abi.pushLr();
    const obj = rt.r[0];
    const x: u32 = abi.read8(obj +% 0x1E);
    const y: u32 = abi.read8(obj +% 0x20) & 0xFF;
    rt.r[2] = x;
    abi.setRegNz(&rt.r[1], y);
    rt.r[0] = x;
    if (!abi.call(func_0801CCD4, 0x0801C5FD)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Initialize overlay `[+0x1E=1, +0x20=1, +0x22=0]` and place active entity marker (`0x0801C600`).
pub fn func_0801C600() callconv(.c) void {
    if (!abi.enter(0x0801C600)) return;
    abi.fetches(25);
    abi.pushLr();
    const obj = rt.r[0];
    abi.write16(obj +% 0x1E, 1);
    abi.write16(obj +% 0x20, 1);
    abi.write16(obj +% 0x22, 0);

    const pos_tbl = abi.read32(0x0801C634);
    const cursor_idx = abi.read16(abi.read32(0x0801C638));
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), cursor_idx);
    const icon_id = mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "co_id"));
    const entry = pos_tbl +% (@as(u32, icon_id) *% 12);

    rt.r[3] = pos_tbl;
    rt.r[2] = icon_id;
    rt.r[0] = abi.read8(entry);
    rt.r[1] = abi.read8(entry +% 1);
    if (!abi.call(func_0801CCB8, 0x0801C62F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn proc `0x0828_59DC` (`0x0801C928`).
pub fn func_0801C928() callconv(.c) void {
    if (!abi.enter(0x0801C928)) return;
    if (!spawnProcDefZero(0x0801C938, 0x0801C933)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn proc `0x0828_5A44` and set child `+0x1E = 0x50` (`0x0801CC88`).
pub fn func_0801CC88() callconv(.c) void {
    if (!abi.enter(0x0801CC88)) return;
    if (!spawnProcDefZero(0x0801CC9C, 0x0801CC93)) return;
    abi.fetches(6);
    abi.write16(rt.r[0] +% 0x1E, 0x50);
    abi.setRegNz(&rt.r[1], 0x50);
    abi.popReturn();
}

/// Spawn proc `0x0828_5A44` and set child `+0x1E = 0x28` (`0x0801CCA0`).
pub fn func_0801CCA0() callconv(.c) void {
    if (!abi.enter(0x0801CCA0)) return;
    if (!spawnProcDefZero(0x0801CCB4, 0x0801CCAB)) return;
    abi.fetches(6);
    abi.write16(rt.r[0] +% 0x1E, 0x28);
    abi.setRegNz(&rt.r[1], 0x28);
    abi.popReturn();
}

/// Forward to `0x0803BC48(u8(r0), u8(r1), 0x14D, 5)` (`0x0801CCB8`).
pub fn func_0801CCB8() callconv(.c) void {
    if (!abi.enter(0x0801CCB8)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    rt.r[1] &= 0xFF;
    rt.r[2] = abi.read32(0x0801CCD0);
    abi.setRegNz(&rt.r[3], 5);
    if (!abi.call(co.func_0803BC48, 0x0801CCCB)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Forward to `0x0803BCC0(u8(r0), u8(r1), 0x14D, 5)` (`0x0801CCD4`).
pub fn func_0801CCD4() callconv(.c) void {
    if (!abi.enter(0x0801CCD4)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    rt.r[1] &= 0xFF;
    rt.r[2] = abi.read32(0x0801CCEC);
    abi.setRegNz(&rt.r[3], 5);
    if (!abi.call(low_peel_11.func_0803BCC0, 0x0801CCE7)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Refresh unit/map overlay (`0x08021DF8` -> `0x08023EDC`).
pub fn func_08021DF8() callconv(.c) void {
    if (!abi.enter(0x08021DF8)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(map.refreshMapFogAndDisplay, 0x08021DFF)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn spawnProc131E0Zero(comptime def_pool_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(def_pool_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_3.func_080131E0, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn runScript18400FromPool(comptime def_pool_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(def_pool_ref);
    if (!abi.call(low_peel_6.func_08018400, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn proc `0x0828_AB58` (`0x08026724`).
pub fn func_08026724() callconv(.c) void {
    if (!abi.enter(0x08026724)) return;
    if (!spawnProcDefZero(0x08026734, 0x0802672F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn proc `0x0828_AB58` and set `+0x20 = 1` (`0x08026738`).
pub fn func_08026738() callconv(.c) void {
    if (!abi.enter(0x08026738)) return;
    if (!spawnProcDefZero(0x0802674C, 0x08026743)) return;
    abi.fetches(6);
    abi.write16(rt.r[0] +% 0x20, 1);
    abi.setRegNz(&rt.r[1], 1);
    abi.popReturn();
}

/// Dispatch `[0x0828_9EB0]` proc helper (`0x08026814`).
pub fn func_08026814() callconv(.c) void {
    if (!abi.enter(0x08026814)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08026820);
    if (!proc.killProcByCallbackCall(0x0802681D)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Query `u8(0x08013BA0(0x0828_9EC8))` returning `u8` in `r0` (`0x08026A1C`).
pub fn func_08026A1C() callconv(.c) void {
    if (!abi.enter(0x08026A1C)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08026A2C);
    if (!abi.call(proc.func_08013BA0, 0x08026A25)) return;
    abi.fetches(6);
    const val: u32 = @as(u8, @truncate(rt.r[0]));
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.setRegNz(&rt.r[0], val);
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Spawn proc `0x0828_A870` (`0x08027F58`).
pub fn func_08027F58() callconv(.c) void {
    if (!abi.enter(0x08027F58)) return;
    if (!spawnProcDefZero(0x08027F68, 0x08027F63)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn proc `0x0828_A910` (`0x08027FA0`).
pub fn func_08027FA0() callconv(.c) void {
    if (!abi.enter(0x08027FA0)) return;
    if (!spawnProcDefZero(0x08027FB0, 0x08027FAB)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn proc `0x0828_A910` and bind `proc.+0x18 = r1` (`0x08027FB4`).
pub fn func_08027FB4() callconv(.c) void {
    if (!abi.enter(0x08027FB4)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const saved = rt.r[1];
    rt.r[4] = saved;
    rt.r[0] = abi.read32(0x08027FC8);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x08027FC1)) return;
    abi.fetches(6);
    abi.write32(rt.r[0] +% 0x18, saved);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Spawn proc `0x0828_AA14` with coordinates `(u16(r0), u16(r1))` at `+0x1E/+0x20` (`0x080286F0`).
pub fn func_080286F0() callconv(.c) void {
    if (!abi.enter(0x080286F0)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const x: u16 = @truncate(rt.r[0]);
    const y: u16 = @truncate(rt.r[1]);
    rt.r[4] = x;
    rt.r[5] = y;
    rt.r[0] = abi.read32(0x08028710);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x08028707)) return;
    abi.fetches(7);
    abi.write16(rt.r[0] +% 0x1E, x);
    abi.write16(rt.r[0] +% 0x20, y);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Free proc pointed to by `[0x0300_0074]` via `0x08012E14` (`0x08028F80`).
pub fn func_08028F80() callconv(.c) void {
    if (!abi.enter(0x08028F80)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(abi.read32(0x08028F90));
    if (!abi.call(low_peel_3.func_08012E14, 0x08028F8B)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn proc `0x0828_AA54` via `0x080131E0` (`0x080290CC`).
pub fn func_080290CC() callconv(.c) void {
    if (!abi.enter(0x080290CC)) return;
    spawnProc131E0Zero(0x080290DC, 0x080290D7);
}

/// Forward to `0x080203E8` (`0x080290E0`).
pub fn func_080290E0() callconv(.c) void {
    if (!abi.enter(0x080290E0)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(map.func_080203E8, 0x080290E7)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn proc `0x0828_AAE8` and write `u16(r0)` into spawned `proc_slot.+0x22` (`0x08029BEC`).
pub fn func_08029BEC() callconv(.c) void {
    if (!abi.enter(0x08029BEC)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const val: u16 = @truncate(rt.r[0]);
    rt.r[4] = val;
    rt.r[0] = abi.read32(0x08029C14);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_3.func_080131E0, 0x08029BFD)) return;
    abi.fetches(13);
    const slot_idx = abi.signExtend8(@truncate(rt.r[0]));
    const proc_base = abi.read32(0x08029C18);
    const proc_off: u32 = @bitCast(slot_idx *% 0x60);
    const dst_slot = proc_base +% proc_off;
    abi.write16(dst_slot +% 0x22, val);
    rt.r[1] = dst_slot;
    rt.r[2] = proc_base;
    rt.updateNz(proc_off);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Spawn proc `0x0828_AB70` (param `1`) via `0x080131E0` (`0x0802A9B4`).
pub fn func_0802A9B4() callconv(.c) void {
    if (!abi.enter(0x0802A9B4)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0802A9C4);
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(low_peel_3.func_080131E0, 0x0802A9BF)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Dispatch `[0x0828_AB70]` via `0x0801329C` (`0x0802A9C8`).
pub fn func_0802A9C8() callconv(.c) void {
    if (!abi.enter(0x0802A9C8)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0802A9D4);
    if (!proc.killProcByCallbackCall(0x0802A9D1)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn proc `0x0828_AB90` via `0x080131E0` (`0x0802A9D8`).
pub fn func_0802A9D8() callconv(.c) void {
    if (!abi.enter(0x0802A9D8)) return;
    spawnProc131E0Zero(0x0802A9E8, 0x0802A9E3);
}

/// Spawn proc `0x0828_AC68` via `0x080131E0` (`0x0802ACF8`).
pub fn func_0802ACF8() callconv(.c) void {
    if (!abi.enter(0x0802ACF8)) return;
    spawnProc131E0Zero(0x0802AD08, 0x0802AD03);
}

/// Spawn proc `0x0828_AE3C` (`0x0802C318`).
pub fn func_0802C318() callconv(.c) void {
    if (!abi.enter(0x0802C318)) return;
    if (!spawnProcDefZero(0x0802C328, 0x0802C323)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn proc `0x0828_AE6C` (`0x0802C32C`).
pub fn func_0802C32C() callconv(.c) void {
    if (!abi.enter(0x0802C32C)) return;
    if (!spawnProcDefZero(0x0802C33C, 0x0802C337)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn proc `0x0828_AEA4` (`0x0802C340`).
pub fn func_0802C340() callconv(.c) void {
    if (!abi.enter(0x0802C340)) return;
    if (!spawnProcDefZero(0x0802C350, 0x0802C34B)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn proc `0x0828_AECC` (`0x0802C354`).
pub fn func_0802C354() callconv(.c) void {
    if (!abi.enter(0x0802C354)) return;
    if (!spawnProcDefZero(0x0802C364, 0x0802C35F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn proc `0x0828_AF34` (`0x0802C51C`).
pub fn func_0802C51C() callconv(.c) void {
    if (!abi.enter(0x0802C51C)) return;
    if (!spawnProcDefZero(0x0802C52C, 0x0802C527)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Run script `0x0828_AFB4` (`0x0802C530`).
pub fn func_0802C530() callconv(.c) void {
    if (!abi.enter(0x0802C530)) return;
    runScript18400FromPool(0x0802C53C, 0x0802C539);
}

/// Run script `0x0828_B074` (`0x0802C5A0`).
pub fn func_0802C5A0() callconv(.c) void {
    if (!abi.enter(0x0802C5A0)) return;
    runScript18400FromPool(0x0802C5AC, 0x0802C5A9);
}

/// Run script `0x0828_B144` (`0x0802C5B0`).
pub fn func_0802C5B0() callconv(.c) void {
    if (!abi.enter(0x0802C5B0)) return;
    runScript18400FromPool(0x0802C5BC, 0x0802C5B9);
}

/// Set VRAM tile offset `r0 + 0x28`, mark state active, and upload `0x500` bytes to BG VRAM (`0x0801B8D4`).
pub fn func_0801B8D4() callconv(.c) void {
    if (!abi.enter(0x0801B8D4)) return;
    abi.fetches(24);
    abi.pushLr();
    const state = abi.read32(0x0801B904);
    abi.write16(state +% (0x8B << 2), @truncate(rt.r[0] +% 0x28));
    abi.write8(state, 1);
    const slot_bits = (abi.read32(abi.read32(0x0801B90C)) << 28) >> 30;
    rt.r[0] = abi.read32(0x0801B908);
    rt.r[1] = (slot_bits << 14) +% 0x0600_0000;
    abi.setRegNz(&rt.r[2], 0x500);
    if (!dma.enqueueOrCopyAbiCall(0x0801B901)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Advance unit/sprite cursor step via `0x0801BAE4` and accumulate progress in `+0x32` / `+0x20` (`0x0801BAB4`).
pub fn func_0801BAB4() callconv(.c) void {
    if (!abi.enter(0x0801BAB4)) return;
    abi.fetches(15);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[0] = rt.r[1];
    rt.r[3] = rt.r[2] & 0xFFFF;
    const sum = (abi.read16(rt.r[4] +% 0x2C) +% abi.read16(rt.r[4] +% 0x2E)) & 0xFFFF;
    rt.r[2] = sum;
    rt.r[1] = abi.read32(rt.r[4] +% 0x20);
    if (!abi.call(low_peel_10.func_0801BAE4, 0x0801BACF)) return;

    abi.fetches(13);
    abi.write8(rt.r[4] +% 0x32, @truncate(abi.read8(rt.r[4] +% 0x32) +% rt.r[0]));
    abi.write32(rt.r[4] +% 0x20, abi.read32(rt.r[4] +% 0x20) +% rt.r[0]);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Reset hardware audio/display state and enable unit highlight blend layers (`0x0801C840`).
pub fn func_0801C840() callconv(.c) void {
    if (!abi.enter(0x0801C840)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.clearWindowShadows, 0x0801C847)) return;
    abi.fetches(29);
    const reg = abi.read32(0x0801C87C);
    abi.write8(reg, @truncate((abi.read8(reg) & 0x3F) | 0x41));
    abi.write8(reg +% 1, @truncate(abi.read8(reg +% 1) | 0x1E));
    abi.write16(abi.read32(0x0801C880), 0);
    abi.write16(abi.read32(0x0801C884), 0x10);
    abi.popReturn();
}

/// Save `[0x0801D95C] = r0`, invoke callback pointer `*[0x0801D960]` via `0x0807B45C`, then reload (`0x0801D930`).
pub fn func_0801D930() callconv(.c) void {
    if (!abi.enter(0x0801D930)) return;
    abi.fetches(17);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    const a2 = rt.r[3];
    const a3 = abi.read32(rt.r[13] +% 0x14);
    const a4 = abi.read32(rt.r[13] +% 0x18);
    rt.r[5] = abi.read32(0x0801D95C);
    abi.write16(rt.r[5], @truncate(rt.r[0]));
    abi.write32(rt.r[13], a4);
    rt.r[4] = abi.read32(abi.read32(0x0801D960));
    rt.r[0] = rt.r[1];
    rt.r[1] = rt.r[2];
    rt.r[2] = a2;
    rt.r[3] = a3;
    if (!tail_low.callViaR4Call(0x0801D94F)) return;

    abi.fetches(9);
    abi.write16(rt.r[5], abi.read16(abi.read32(0x0801D964)));
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Upload `0x1000` bytes of unit/map tileset `u8(r0)` to alternating VRAM bank (`0x0801F7B0`).
pub fn func_0801F7B0() callconv(.c) void {
    if (!abi.enter(0x0801F7B0)) return;
    abi.fetches(24);
    abi.pushLr();
    const id = rt.r[0] & 0xFF;
    const src = (id << 12) +% abi.read32(0x0801F7E0);
    const bank_bits = (abi.read32(abi.read32(0x0801F7E4)) << 28) >> 30;
    const dst = (bank_bits << 14) +% ((id & 1) << 12) +% abi.read32(0x0801F7E8);
    rt.r[0] = src;
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[2], 0x1000);
    if (!dma.copyAutoAbiCall(0x0801F7DD)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Update active proc's animator offset relative to camera via `0x08013550` (`0x08028D24`).
pub fn func_08028D24() callconv(.c) void {
    if (!abi.enter(0x08028D24)) return;
    abi.fetches(25);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const slot: u32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x08028D58))));
    const proc_addr = abi.read32(0x08028D5C) +% (slot * 96);
    const cam = abi.read32(abi.read32(0x08028D60));
    const dx: u16 = @truncate(abi.read16(proc_addr +% 0x1E) -% abi.read16(cam +% 4));
    const dy: u16 = @truncate(abi.read16(proc_addr +% 0x20) -% abi.read16(cam +% 6));
    rt.r[0] = slot;
    rt.r[1] = @bitCast(abi.signExtend16(dx));
    rt.r[2] = @bitCast(abi.signExtend16(dy));
    if (!sprite_anim.updateSpriteAnimCall(0x08028D53)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Dispatch unit action command packet `7` (`r0=slot, r1=x, r2=y`) via `0x08031BA0` (`0x08034904`).
pub fn func_08034904() callconv(.c) void {
    if (!abi.enter(0x08034904)) return;
    abi.fetches(24);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const slot = rt.r[0] & 0xFF;
    const entry = abi.read32(abi.read32(0x08034938)) +% (slot * 12);
    const pkt = abi.read32(0x0803493C);
    abi.write8(pkt, 7);
    abi.write8(pkt +% 1, @truncate(slot));
    abi.write8(pkt +% 6, @truncate(rt.r[1]));
    abi.write8(pkt +% 7, @truncate(rt.r[2]));
    abi.write8(pkt +% 0x12, abi.read8(entry +% 6) & 0x7F);
    rt.r[0] = pkt;
    if (!abi.call(turn.enqueueLocalActionCommandPacket, 0x08034931)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Refresh current unit/CO palette via `0x0801BE88(u16 *(0x0803BAF4))` (`0x0803BAE4`).
pub fn func_0803BAE4() callconv(.c) void {
    if (!abi.enter(0x0803BAE4)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read16(abi.read32(0x0803BAF4));
    if (!abi.call(co.func_0801BE88, 0x0803BAEF)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Center map cursor on current unit via `0x080199A0(u16 *(0x0803BB08))` (`0x0803BAF8`).
pub fn func_0803BAF8() callconv(.c) void {
    if (!abi.enter(0x0803BAF8)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read16(abi.read32(0x0803BB08));
    if (!abi.call(map.func_080199A0, 0x0803BB03)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Show unit dialogue/status script `r0` for current entity faction via `0x08018C1C` (`0x0803BB0C`).
pub fn func_0803BB0C() callconv(.c) void {
    if (!abi.enter(0x0803BB0C)) return;
    abi.fetches(14);
    abi.pushLr();
    const idx = abi.read16(abi.read32(0x0803BB28));
    const entities = abi.read32(abi.read32(0x0803BB2C));
    rt.r[1] = abi.read8(entities +% (@as(u32, idx) *% entity_stride) +% 0x1D);
    abi.setRegNz(&rt.r[2], 0);
    if (!abi.call(ui.func_08018C1C, 0x0803BB25)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Evaluate `[*(0x08043834) + 4 + i16(*(0x08043838)+0x1E)]` via `0x08022640` and set byte flag `+0x41 = 1` (`0x08043810`).
pub fn func_08043810() callconv(.c) void {
    if (!abi.enter(0x08043810)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const table = abi.read32(0x08043834);
    rt.r[4] = abi.read32(0x08043838);
    abi.setRegNz(&rt.r[2], 0x1E);
    const unit_idx = abi.signExtend16(abi.read16(abi.read32(rt.r[4]) +% 0x1E));
    rt.r[1] = table +% 4;
    rt.r[0] = abi.read8(@as(u32, @bitCast(unit_idx)) +% rt.r[1]);
    if (!abi.call(map.openTileInfoScreenOrMapTiles, 0x08043827)) return;

    abi.fetches(9);
    rt.r[0] = abi.read32(rt.r[4]) +% 0x41;
    abi.setRegNz(&rt.r[1], 1);
    abi.write8(rt.r[0], 1);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn popReturnR1Unit() void {
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

fn adjustMapFocusMetric(
    comptime tbl_ref: u32,
    comptime idx_ref: u32,
    comptime cam_ref: u32,
    comptime ret1: u32,
    comptime ret2: u32,
    comptime ret3: u32,
) void {
    abi.fetches(16);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const tbl = abi.read32(tbl_ref);
    const slot_idx: i32 = abi.signExtend16(abi.read16(abi.read32(idx_ref)));
    const slot_off: u32 = @bitCast((slot_idx *% 3) << 5);
    const saved = abi.read32(slot_off +% tbl +% 0x18);
    rt.r[4] = saved;
    rt.r[0] = saved;
    if (!abi.call(func_08028D64, ret1)) return;

    abi.fetches(17);
    const diff = saved -% abi.read32(abi.read32(cam_ref));
    rt.r[4] = diff;
    var scaled = (diff << 2) +% diff;
    scaled +%= scaled << 4;
    scaled +%= scaled << 8;
    scaled +%= scaled << 16;
    const neg_scaled = 0 -% scaled;
    const res: u32 = @bitCast(@as(i32, @bitCast(neg_scaled)) >> 2);
    abi.setRegNz(&rt.r[0], res);
    if (!abi.call(destroyUnitAndCargo, ret2)) return;

    abi.fetches(4);
    if (!abi.call(map.refreshMapFogAndDisplay, ret3)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Upload palette for entity `r0` (`0x68` stride, field `+0x1A`) to OBJ palette slot `15` and advance script slot `+0x10` (`0x08017B20`).
pub fn func_08017B20() callconv(.c) void {
    if (!abi.enter(0x08017B20)) return;
    abi.fetches(25);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const slot_id = rt.r[0] & 0xFFFF;
    abi.write8(abi.read32(0x08017B6C), 0xF);
    const ent_base = abi.read32(abi.read32(0x08017B74));
    const idx = abi.read16(abi.read32(0x08017B70));
    const pal_id = abi.read8(ent_base +% (@as(u32, idx) *% 0x68) +% 0x1A) -% 1;
    rt.r[0] = (pal_id << 5) +% abi.read32(0x08017B78);
    rt.r[1] = @as(u32, 0xF) << 5;
    abi.setRegNz(&rt.r[2], 0x20);
    rt.r[4] = slot_id;
    if (!dma.copyPaletteCall(0x08017B4F)) return;

    abi.fetches(17);
    const s_slot: i32 = abi.signExtend16(@truncate(slot_id));
    const slot_ptr = @as(u32, @bitCast((s_slot *% 3) << 3)) +% (abi.read32(0x08017B7C) +% 4);
    abi.write32(slot_ptr, abi.read32(slot_ptr) +% 0x10);
    rt.r[1] = slot_ptr;
    abi.setRegNz(&rt.r[0], 1);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnR1Unit();
}

/// Clear unit byte `+0x24` in `[0x0801C14C]` after `0x0801C0E4` and refresh via `0x0803BC2C` (`0x0801C120`).
pub fn func_0801C120() callconv(.c) void {
    if (!abi.enter(0x0801C120)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const unit_id = rt.r[0] & 0xFF;
    rt.r[4] = unit_id;
    rt.r[0] = unit_id;
    rt.updateNz(unit_id);
    if (!abi.call(co.func_0801C0E4, 0x0801C12F)) return;

    abi.fetches(13);
    const units = abi.read32(abi.read32(0x0801C14C));
    abi.write8(units +% (unit_id *% 0x68) +% 0x24, 0);
    rt.r[0] = unit_id;
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(ui.func_0803BC2C, 0x0801C145)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Scroll camera onto active map slot `*[0x0802AA34]` (`0x0802A9EC`).
pub fn func_0802A9EC() callconv(.c) void {
    if (!abi.enter(0x0802A9EC)) return;
    adjustMapFocusMetric(0x0802AA30, 0x0802AA34, 0x0802AA38, 0x0802AA09, 0x0802AA27, 0x0802AA2B);
}

/// Scroll camera onto active map slot `*[0x0802AAF0]` (`0x0802AAA8`).
pub fn func_0802AAA8() callconv(.c) void {
    if (!abi.enter(0x0802AAA8)) return;
    adjustMapFocusMetric(0x0802AAEC, 0x0802AAF0, 0x0802AAF4, 0x0802AAC5, 0x0802AAE3, 0x0802AAE7);
}

/// Move cursor to unit `(byte +2, byte +3)`, allocate slot via `0x080131E0`, and bind `r0` to slot (`0x0802AAF8`).
pub fn func_0802AAF8() callconv(.c) void {
    if (!abi.enter(0x0802AAF8)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const unit_ptr = rt.r[0];
    rt.r[4] = unit_ptr;
    rt.r[0] = abi.read8(unit_ptr +% 2);
    rt.r[1] = abi.read8(unit_ptr +% 3);
    if (!abi.call(ui.focusCursorAndPanCamera, 0x0802AB05)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x0802AB24);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_3.func_080131E0, 0x0802AB0D)) return;

    abi.fetches(14);
    const slot_idx: i32 = abi.signExtend8(@truncate(rt.r[0]));
    const tbl = abi.read32(0x0802AB28);
    const slot_off: u32 = @bitCast((slot_idx *% 3) << 5);
    abi.write32(slot_off +% (tbl +% 0x18), unit_ptr);
    rt.r[0] = @bitCast(slot_idx);
    rt.r[1] = slot_off +% (tbl +% 0x18);
    rt.r[2] = tbl +% 0x18;
    rt.updateNz(slot_off);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Finish unit menu phase `0x08038240` and update unit action flag `0x0802C4C0([0x0802C518])` (`0x0802C504`).
pub fn func_0802C504() callconv(.c) void {
    if (!abi.enter(0x0802C504)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(state_mod.func_08038240, 0x0802C50B)) return;
    abi.fetches(6);
    rt.r[0] = abi.read8(abi.read32(0x0802C518));
    if (!abi.call(battle.finalizeCombatModeSummary, 0x0802C513)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Dispatch unit action `0x0802C540([0x0802C570])` then finalize via `0x08028B80` (`0x0802C55C`).
pub fn func_0802C55C() callconv(.c) void {
    if (!abi.enter(0x0802C55C)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read8(abi.read32(0x0802C570));
    if (!abi.call(state_mod.func_0802C540, 0x0802C567)) return;
    abi.fetches(4);
    if (!abi.call(turn.enterBattlePhase0xD, 0x0802C56B)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Query `0x08015E3C` on `[0x0802C5DC]+1` and clear/update unit wait flag via `0x08015E70(..., 0)` (`0x0802C5C0`).
pub fn func_0802C5C0() callconv(.c) void {
    if (!abi.enter(0x0802C5C0)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read8(abi.read32(0x0802C5DC) +% 1);
    if (!abi.call(low_peel_6.func_08015E3C, 0x0802C5CB)) return;
    abi.fetches(8);
    const val: u16 = @bitCast(@as(i16, @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))))));
    abi.setRegNz(&rt.r[0], val);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_10.func_08015E70, 0x0802C5D7)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn spawnUnitAnimEffect(
    comptime tbl_ref: u32,
    comptime obj_ref: u32,
    init_mode: u32,
    scale_x: u32,
    tile_ref: u32,
    oam_layer: u32,
    comptime r0: u32,
    comptime r1: u32,
    comptime r2: u32,
    comptime r3: u32,
    comptime r4: u32,
) void {
    abi.fetches(17);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    const px = rt.r[0] & 0xFFFF;
    const py = rt.r[1] & 0xFFFF;
    rt.r[5] = px;
    rt.r[6] = py;
    abi.write32(rt.r[13], 0);
    rt.r[0] = abi.read32(tbl_ref);
    rt.r[2] = abi.read32(obj_ref);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[3], init_mode);
    if (!abi.call(low_peel_10.func_080133C0, r0)) return;

    abi.fetches(8);
    const slot_id: u32 = @bitCast(abi.signExtend8(@truncate(rt.r[0])));
    rt.r[4] = slot_id;
    rt.updateNz(slot_id);
    abi.copyRegFlags(&rt.r[0], slot_id);
    if (!abi.call(proc.func_080147B8, r1)) return;

    abi.fetches(if (scale_x >= 0x100) 8 else 7);
    abi.copyRegFlags(&rt.r[0], slot_id);
    abi.setRegNz(&rt.r[1], scale_x);
    abi.setRegNz(&rt.r[2], 0x10);
    if (!abi.call(sprite_anim.func_080137E4, r2)) return;

    abi.fetches(11);
    rt.r[5] = @bitCast(abi.signExtend16(@truncate(px)));
    rt.r[6] = @bitCast(abi.signExtend16(@truncate(py)));
    abi.copyRegFlags(&rt.r[0], slot_id);
    rt.r[1] = rt.r[5];
    rt.r[2] = rt.r[6];
    if (!abi.call(sprite_anim.func_08013550, r3)) return;

    abi.fetches(7);
    abi.copyRegFlags(&rt.r[0], slot_id);
    rt.r[1] = abi.read32(tile_ref);
    abi.setRegNz(&rt.r[2], oam_layer);
    if (!abi.call(proc.func_0801381C, r4)) return;

    abi.fetches(7);
    abi.copyRegFlags(&rt.r[0], slot_id);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnR1Unit();
}

/// Spawn unit effect variant A (layer `3`, `0x10x0x10`) at `(i16 r0, i16 r1)` (`0x08027018`).
pub fn func_08027018() callconv(.c) void {
    if (!abi.enter(0x08027018)) return;
    spawnUnitAnimEffect(0x08027074, 0x08027078, 0, 0x10, 0x0802707C, 3, 0x08027037, 0x08027043, 0x0802704D, 0x0802705F, 0x08027069);
}

/// Spawn unit effect variant B (layer `4`, init `1`, `0x10x0x10`) at `(i16 r0, i16 r1)` (`0x08027080`).
pub fn func_08027080() callconv(.c) void {
    if (!abi.enter(0x08027080)) return;
    spawnUnitAnimEffect(0x080270DC, 0x080270E0, 1, 0x10, 0x080270E4, 4, 0x0802709F, 0x080270AB, 0x080270B5, 0x080270C7, 0x080270D1);
}

/// Spawn unit effect variant C (layer `4`, init `0`, `0x10x0x10`) at `(i16 r0, i16 r1)` (`0x080270E8`).
pub fn func_080270E8() callconv(.c) void {
    if (!abi.enter(0x080270E8)) return;
    spawnUnitAnimEffect(0x08027144, 0x08027148, 0, 0x10, 0x0802714C, 4, 0x08027107, 0x08027113, 0x0802711D, 0x0802712F, 0x08027139);
}

/// Spawn unit effect variant D (layer `3`, init `3`, `0x100x0x10`) at `(i16 r0, i16 r1)` (`0x08027150`).
pub fn func_08027150() callconv(.c) void {
    if (!abi.enter(0x08027150)) return;
    spawnUnitAnimEffect(0x080271AC, 0x080271B0, 3, 0x100, 0x080271B4, 3, 0x0802716F, 0x0802717B, 0x08027187, 0x08027199, 0x080271A3);
}

/// Spawn map-overlay particle/status icon on entity `r0` (`0x08028D64`).
pub fn func_08028D64() callconv(.c) void {
    if (!abi.enter(0x08028D64)) return;
    abi.fetches(12);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0xC;

    rt.r[5] = rt.r[0];
    abi.write32(rt.r[13] +% 0x0, 0);
    rt.r[0] = abi.read32(0x08028DFC);
    rt.r[1] = 0;
    rt.r[2] = abi.read32(0x08028E00);
    rt.r[3] = 0;
    if (!abi.call(low_peel_10.func_080133C0, 0x08028D79)) return;

    abi.fetches(31);
    const slot_idx: u32 = @bitCast(abi.signExtend8(@truncate(rt.r[0])));
    rt.r[4] = slot_idx;
    const slot_ptr = (slot_idx *% 3 << 5) +% abi.read32(0x08028E04);
    const sx = (@as(u32, abi.read8(rt.r[5] +% 2)) << 4) +% 0x1C;
    const sy = (@as(u32, abi.read8(rt.r[5] +% 3)) << 4) +% 8;
    abi.write16(slot_ptr +% 0x1E, @truncate(sx));
    abi.write16(slot_ptr +% 0x20, @truncate(sy));

    const cam = abi.read32(abi.read32(0x08028E08));
    const dx: u32 = @bitCast(abi.signExtend16(@truncate(sx -% abi.read16(cam +% 4))));
    const dy: u32 = @bitCast(abi.signExtend16(@truncate(sy -% abi.read16(cam +% 6))));
    rt.r[0] = slot_idx;
    rt.r[1] = dx;
    rt.r[2] = dy;
    if (!sprite_anim.updateSpriteAnimCall(0x08028DB3)) return;

    abi.fetches(6);
    rt.r[0] = rt.r[13] +% 4;
    rt.r[1] = rt.r[4];
    if (!abi.call(sprite_anim.func_080135C8, 0x08028DBB)) return;

    abi.fetches(17);
    const attr0 = abi.read32(rt.r[13] +% 4);
    const attr1 = abi.read32(rt.r[13] +% 8);
    const merged = ((abi.read32(0x08028E0C) & attr1) | (0xA0 << 7)) & abi.read32(0x08028E10) | abi.read32(0x08028E14);
    rt.r[0] = rt.r[4];
    rt.r[1] = attr0;
    rt.r[2] = merged;
    if (!abi.call(sprite_anim.func_08013598, 0x08028DD9)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x08028E18);
    rt.r[1] = abi.read32(0x08028E1C);
    if (!dma.copyVramCheckedCall(0x08028DE1)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08028E20);
    rt.r[1] = 0x2A0;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08028DED)) return;

    abi.fetches(5);
    rt.r[0] = 0x10;
    if (!abi.call(sound.func_0803D880, 0x08028DF3)) return;

    abi.fetches(6);
    rt.r[13] +%= 0xC;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Configure map cursor overlay BG layers, saved camera bounds, and display flags (`0x0802C6B8`).
pub fn func_0802C6B8() callconv(.c) void {
    if (!abi.enter(0x0802C6B8)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;

    rt.r[4] = rt.r[0];
    if (!abi.call(func_08021DF8, 0x0802C6C3)) return;

    abi.fetches(11);
    const cam = abi.read32(abi.read32(0x0802C750));
    rt.r[5] = 0;
    abi.write16(rt.r[4] +% 0x20, abi.read16(cam +% 4));
    abi.write16(rt.r[4] +% 0x22, abi.read16(cam +% 6));
    if (!abi.call(snapshotArmyTeamIds, 0x0802C6D5)) return;

    abi.fetches(17);
    rt.r[4] = abi.read32(0x0802C754);
    const bg_slot = (abi.read32(rt.r[4]) << 28) >> 30;
    abi.write32(rt.r[13] +% 0, 9);
    rt.r[0] = (bg_slot << 14) +% (0xC0 << 19);
    rt.r[1] = 0;
    rt.r[2] = 0;
    rt.r[3] = 0;
    if (!abi.call(state_mod.func_0803902C, 0x0802C6F3)) return;

    abi.fetches(4);
    if (!abi.call(low_peel_3.func_080104D4, 0x0802C6F7)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x0802C6FB)) return;

    abi.fetches(28);
    const mask_clear4 = ~@as(u32, 4);
    abi.write8(rt.r[4], @truncate(@as(u32, abi.read8(rt.r[4])) & mask_clear4));
    const p1 = abi.read32(0x0802C758);
    abi.write8(p1, @truncate((@as(u32, abi.read8(p1)) & mask_clear4) | 2));
    const p2 = abi.read32(0x0802C75C);
    abi.write8(p2, @truncate((@as(u32, abi.read8(p2)) & mask_clear4) | 1));
    const p3 = abi.read32(0x0802C760);
    abi.write8(p3, @truncate(@as(u32, abi.read8(p3)) | 3));
    if (!abi.call(hw.clearWindowShadows, 0x0802C72F)) return;

    abi.fetches(18);
    const p4 = abi.read32(0x0802C764);
    abi.write8(p4, @truncate(@as(u32, abi.read8(p4)) | 0xDA));
    abi.write16(abi.read32(0x0802C768), 0);

    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn drawEntityPairMarker(unit_ptr: u32, hdr_base: u32, tile_off: u32, ret_addr: u32) bool {
    const oam_base = rt.r[13] +% 8;
    const idx_val: u32 = @bitCast(abi.signExtend16(abi.read16(hdr_base +% tile_off)));
    const tile_bits = ((idx_val << 2) +% abi.read32(0x0802CD24)) & abi.read32(0x0802CD28);
    const new_oam4 = (abi.read32(0x0802CD2C) & abi.read16(oam_base +% 4)) | tile_bits;
    abi.write16(oam_base +% 4, @truncate(new_oam4));
    abi.write8(oam_base +% 5, @truncate((@as(u32, abi.read8(oam_base +% 5)) & 0xF) | 0x20));

    const cam = abi.read32(abi.read32(0x0802CD30));
    const sx = (((@as(u32, abi.read8(unit_ptr +% 2)) << 1) +% 1) << 3) -% @as(u32, @bitCast(abi.signExtend16(abi.read16(cam +% 4))));
    const sy = (@as(u32, abi.read8(unit_ptr +% 3)) << 4) -% @as(u32, @bitCast(abi.signExtend16(abi.read16(cam +% 6))));
    abi.write32(rt.r[13] +% 4, 0);
    abi.write32(rt.r[13] +% 0, abi.read32(rt.r[13] +% 0xC));
    rt.r[0] = sx;
    rt.r[1] = sy;
    rt.r[2] = abi.read32(0x0802CD34);
    rt.r[3] = abi.read32(rt.r[13] +% 8);
    return abi.call(low_peel_1.func_080157E4, ret_addr);
}

/// Queue overlay markers for both active battle-pair entities (`0x0802CBDC`).
pub fn func_0802CBDC() callconv(.c) void {
    if (!abi.enter(0x0802CBDC)) return;
    abi.fetches(98);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[10]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[9]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[8]);
    rt.r[13] -%= 0x10;

    const unit_arr = abi.read32(abi.read32(0x0802CD10));
    const proc_idx: u32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x0802CD1C))));
    const hdr_base = (proc_idx *% 3 << 5) +% abi.read32(0x0802CD14);
    const id0: u32 = abi.read8(abi.read32(0x0802CD18));
    const id1: u32 = abi.read8(abi.read32(0x0802CD20));
    const unit0 = (abi.read32(hdr_base +% 0x28 +% (id0 << 2)) *% 12) +% unit_arr;
    const unit1 = (abi.read32(hdr_base +% 0x28 +% (id1 << 2)) *% 12) +% unit_arr;

    abi.write32(rt.r[13] +% 8, 0);
    abi.write32(rt.r[13] +% 0xC, 0);
    if (!drawEntityPairMarker(unit0, hdr_base, 0x1E, 0x0802CC9D)) return;

    abi.fetches(51);
    const hdr_base2 = (@as(u32, @bitCast(abi.signExtend16(abi.read16(abi.read32(0x0802CD1C))))) *% 3 << 5) +% abi.read32(0x0802CD14);
    if (!drawEntityPairMarker(unit1, hdr_base2, 0x20, 0x0802CCFF)) return;

    abi.fetches(10);
    rt.r[13] +%= 0x10;
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[7] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn lookupCoUnitTilePtr(
    slot_id: u32,
    co_tbl_pool: u32,
    co_meta_pool: u32,
    tile_tbl_pool: u32,
) u32 {
    const slot_base = abi.read32(co_tbl_pool) +% 2 +% (slot_id << 4);
    const co_idx = abi.read16(slot_base);
    const co_entry = (@as(u32, co_idx) *% 20) +% abi.read32(co_meta_pool);
    const row = abi.read16(co_entry +% 2);
    const entry_addr = (slot_id << 1) +% (@as(u32, row) << 1) +% abi.read32(tile_tbl_pool);
    return abi.read16(entry_addr);
}

fn uploadUnitCardTiles(
    pools: [5]u32,
    mode: enum { full_portrait, badge_icon, mini_icon },
    dma_len: u32,
    ret_addr: u32,
) void {
    abi.fetches(if (mode == .mini_icon) 54 else 61);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (mode != .mini_icon) {
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[8]);
    }

    const a0 = rt.r[0] & 0xFFFF;
    const a1 = rt.r[1] & 0xFFFF;
    const tile_off = switch (mode) {
        .full_portrait => (((rt.r[2] & 0xFFFF) *% 9) << 23) >> 16,
        .badge_icon => ((rt.r[2] << 24) +% (@as(u32, 0xB4) << 22)) >> 16,
        .mini_icon => (rt.r[2] << 25) >> 16,
    };

    const co_idx = abi.read16((a0 << 4) +% abi.read32(pools[0]) +% 2);
    const co_param = abi.read16((@as(u32, co_idx) *% 20) +% abi.read32(pools[1]) +% 0x12);
    const extra: u32 = if (mode == .badge_icon) 0x28 else 0;
    const dst_off = (((a0 << 8) +% (@as(u32, co_param) *% a1) +% extra) << 21) >> 16;

    const map_idx = abi.read8((a1 *% 0x24) +% (a0 *% 0xB4) +% abi.read32(pools[3]));
    const frame = abi.read16((@as(u32, map_idx) << 1) +% abi.read32(pools[2]));
    const base_ptr = abi.read32((@as(u32, frame) << 2) +% (a0 << 5) +% abi.read32(pools[4]) +% 0x18);

    rt.r[0] = base_ptr +% tile_off;
    rt.r[1] = dst_off +% abi.read32(pools[4] + 4);
    rt.r[2] = dma_len;
    if (!abi.call(dma.enqueueOrCopyVblank, ret_addr)) return;

    abi.fetches(if (mode == .mini_icon) 5 else 7);
    if (mode != .mini_icon) {
        rt.r[3] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
        rt.r[8] = rt.r[3];
    }
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[7] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Upload full-size unit portrait/card tileset block (`0x480` bytes) (`0x080559B8`).
pub fn func_080559B8() callconv(.c) void {
    if (!abi.enter(0x080559B8)) return;
    uploadUnitCardTiles(.{ 0x08055A38, 0x08055A3C, 0x08055A40, 0x08055A44, 0x08055A48 }, .full_portrait, 0x480, 0x08055A2F);
}

/// Upload secondary unit card badge/icon tileset (`0x100` bytes) (`0x08055A50`).
pub fn func_08055A50() callconv(.c) void {
    if (!abi.enter(0x08055A50)) return;
    uploadUnitCardTiles(.{ 0x08055AD0, 0x08055AD4, 0x08055AD8, 0x08055ADC, 0x08055AE0 }, .badge_icon, 0x100, 0x08055AC7);
}

/// Upload compact unit card icon tileset (`0x200` bytes) (`0x080573B4`).
pub fn func_080573B4() callconv(.c) void {
    if (!abi.enter(0x080573B4)) return;
    uploadUnitCardTiles(.{ 0x08057424, 0x08057428, 0x0805742C, 0x08057430, 0x08057434 }, .mini_icon, 0x200, 0x0805741D);
}

fn finishStackWindow12AndSetFlag(flag_pool: u32) void {
    abi.fetches(9);
    abi.write16(abi.read32(flag_pool), 1);
    rt.r[13] +%= 0xC;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[7] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Draw unit terrain/stat badge bar via `0x0805E5F0` and mark dirty (`0x0805E3A8`).
pub fn func_0805E3A8() callconv(.c) void {
    if (!abi.enter(0x0805E3A8)) return;
    abi.fetches(40);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0xC;

    const a0 = rt.r[0] & 0xFFFF;
    const sp = rt.r[13];
    abi.write16(sp +% 0x0, @truncate(rt.r[1]));
    abi.write16(sp +% 0x2, 4);
    abi.write16(sp +% 0x4, 2);
    abi.write16(sp +% 0x6, @truncate(lookupCoUnitTilePtr(a0, 0x0805E40C, 0x0805E408, 0x0805E404)));
    abi.write16(sp +% 0x8, 0xB);
    abi.write16(sp +% 0xA, 0);
    rt.r[0] = sp;
    if (!abi.call(low_peel_16.func_0805E5F0, 0x0805E3F5)) return;

    finishStackWindow12AndSetFlag(0x0805E410);
}

/// Draw CO portrait / status emblem strip via `0x0805E5F0` and mark dirty (`0x0805E558`).
pub fn func_0805E558() callconv(.c) void {
    if (!abi.enter(0x0805E558)) return;
    abi.fetches(54);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0xC;

    const a0 = rt.r[0] & 0xFFFF;
    const a2 = rt.r[2] & 0xFFFF;
    const sp = rt.r[13];
    const base_tile = abi.read16((a0 << 1) +% abi.read32(0x0805E5D0)) +% abi.read16((a2 << 1) +% abi.read32(0x0805E5D4));
    abi.write16(sp +% 0x0, @truncate(base_tile));
    abi.write16(sp +% 0x2, 5);
    abi.write16(sp +% 0x4, 5);
    abi.write16(sp +% 0x6, @truncate(lookupCoUnitTilePtr(a0, 0x0805E5E0, 0x0805E5DC, 0x0805E5D8)));
    abi.write16(sp +% 0x8, abi.read16((a0 << 1) +% abi.read32(0x0805E5E4)));
    abi.write16(sp +% 0xA, abi.read16((a0 << 1) +% abi.read32(0x0805E5E8)));
    rt.r[0] = sp;
    if (!abi.call(low_peel_16.func_0805E5F0, 0x0805E5C1)) return;

    finishStackWindow12AndSetFlag(0x0805E5EC);
}

/// DMA unit tactical overlay palettes and draw both active commander badges (`0x0805E808`).
pub fn func_0805E808() callconv(.c) void {
    if (!abi.enter(0x0805E808)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[0] = abi.read32(0x0805E83C);
    rt.r[1] = 0xC0 << 19;
    rt.r[2] = 0xB0 << 3;
    if (!abi.call(bios.func_080796C0, 0x0805E819)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x0805E840);
    rt.r[1] = 0xA0 << 19;
    rt.r[2] = 8;
    if (!abi.call(bios.func_080796C0, 0x0805E825)) return;

    abi.fetches(7);
    rt.r[4] = abi.read32(0x0805E844);
    rt.r[0] = abi.read16(rt.r[4] +% 0xA);
    rt.r[1] = 0;
    if (!abi.call(func_0805E848, 0x0805E82F)) return;

    abi.fetches(6);
    rt.r[0] = abi.read16(rt.r[4] +% 0x1A);
    rt.r[1] = 1;
    if (!abi.call(func_0805E848, 0x0805E837)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Draw unit-info panel badge slot `(u16 r0, u16 r1)` via `0x0805E8BC` (`0x0805E848`).
pub fn func_0805E848() callconv(.c) void {
    if (!abi.enter(0x0805E848)) return;
    abi.fetches(43);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0xC;

    const slot = rt.r[1] & 0xFFFF;
    const sp = rt.r[13];
    const hdr = abi.read16(((rt.r[0] << 16) >> 15) +% abi.read32(0x0805E8A8));
    abi.write16(sp +% 0x0, hdr);
    abi.write16(sp +% 0x2, 4);
    abi.write16(sp +% 0x4, 4);
    abi.write16(sp +% 0x6, @truncate(lookupCoUnitTilePtr(slot, 0x0805E8B4, 0x0805E8B0, 0x0805E8AC)));
    abi.write16(sp +% 0x8, 0);
    abi.write16(sp +% 0xA, 0);
    rt.r[0] = sp;
    if (!abi.call(low_peel_12.func_0805E8BC, 0x0805E89B)) return;

    finishStackWindow12AndSetFlag(0x0805E8B8);
}

/// Reset battle unit/status preview panels and upload clean OAM tiles (`0x0805E930`).
pub fn func_0805E930() callconv(.c) void {
    if (!abi.enter(0x0805E930)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = 0;
    if (!abi.call(low_peel_18.func_0805D580, 0x0805E939)) return;
    abi.fetches(5);
    rt.r[0] = 0;
    if (!abi.call(low_peel_16.func_08053068, 0x0805E93F)) return;
    abi.fetches(5);
    rt.r[0] = 1;
    if (!abi.call(low_peel_16.func_08053068, 0x0805E945)) return;
    abi.fetches(7);
    rt.r[0] = abi.read32(0x0805E954);
    rt.r[1] = abi.read32(0x0805E958);
    rt.r[2] = 0x10;
    if (!abi.call(bios.func_080796C0, 0x0805E94F)) return;
    abi.fetches(4);
    abi.popReturn();
}

const UnitDetailRowCfg = struct {
    x_pool: u32,
    lut_pool: u32,
    state_pool: u32,
    pal_pool: u32,
    tile_pool: u32,
    flag_pool: u32,
    state_off: u32,
    lut_x_off: u32,
    pal_off: u32,
    x_mul2_add1: bool,
    step0_is_offset8: bool,
    ret_addrs: [16]u32,
};

fn drawUnitDetailRowPairs(comptime cfg: UnitDetailRowCfg) void {
    abi.fetches(if (cfg.step0_is_offset8) 46 else 42);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r10);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r9);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);

    const a0 = rt.r[0] & 0xFFFF;
    const base_slot: u32 = if (cfg.step0_is_offset8)
        (((a0 >> 1) << 4) +% 8) & 0xFFFF
    else
        ((a0 >> 1) & 0xFFF) << 4;

    const x_base = abi.read32(cfg.x_pool);
    const lut_base = abi.read32(cfg.lut_pool);
    const state_val = abi.read16(abi.read32(cfg.state_pool) +% cfg.state_off);
    const lut_idx = abi.read16(lut_base +% (state_val *% 20) +% cfg.lut_x_off);
    var cur_x: u32 = abi.read16(x_base +% (lut_idx << 2) +% @as(u32, if (cfg.x_mul2_add1) 2 else 0));
    const pal: u32 = abi.read16(abi.read32(cfg.pal_pool) +% cfg.pal_off);
    const tile_base = abi.read32(cfg.tile_pool);

    inline for (0..8) |iter| {
        if (iter == 1) abi.fetches(18);
        if (iter >= 2 and iter <= 6) abi.fetches(19);
        if (iter == 7) abi.fetches(18);
        const slot_idx: u32 = if (iter == 0) base_slot else ((base_slot +% @as(u32, @intCast(iter))) & 0xFFFF);
        if (iter > 0) cur_x = (cur_x +% 1) & 0xFFFF;
        const tile_ptr = tile_base +% (slot_idx << 1);
        const flag: u32 = if (cfg.step0_is_offset8)
            (if (iter < 7) 1 else 0)
        else
            (if (iter == 0) 1 else 0);

        rt.r[0] = (abi.read16(tile_ptr) +% 0xDC) & 0xFFFF;
        rt.r[1] = cur_x;
        rt.r[2] = pal;
        rt.r[3] = flag;
        if (!abi.call(ui.func_0805E908, cfg.ret_addrs[iter * 2])) return;

        abi.fetches(14);
        rt.r[0] = (abi.read16(tile_ptr) +% 0xE5) & 0xFFFF;
        rt.r[1] = (cur_x +% 0x20) & 0xFFFF;
        rt.r[2] = pal;
        rt.r[3] = flag;
        if (!abi.call(ui.func_0805E908, cfg.ret_addrs[iter * 2 + 1])) return;
    }

    abi.fetches(12);
    abi.write16(abi.read32(cfg.flag_pool), 1);

    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Update unit combat preview gauge, store active combat unit coords & HP/terrain counter (`0x08057E7C`).
pub fn func_08057E7C() callconv(.c) void {
    if (!abi.enter(0x08057E7C)) return;
    abi.fetches(66);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);
    rt.r[13] -%= 4;

    const side = rt.r[0] & 0xFFFF;
    const col = rt.r[1] & 0xFFFF;
    abi.write16(abi.read32(0x08057F24), @truncate(side));
    abi.write16(abi.read32(0x08057F28), @truncate(col));

    const val_idx = abi.read16(abi.read32(0x08057F2C) +% (((side *% 5) +% col) << 1));
    const clamped_val = (val_idx *% 7 +% 1) & 0xFF;

    const opp_side = side ^ 1;
    const side_arr = abi.read32(0x08057F34) +% (opp_side << 4);
    const stat_idx = abi.read16(side_arr +% 2);
    const mult_w = abi.read16(side_arr +% 4);
    const tbl_w = abi.read16(abi.read32(0x08057F38) +% (stat_idx *% 20) +% 0x10);
    const obj_idx = abi.read16(abi.read32(0x08057F30) +% ((tbl_w *% mult_w) << 1));
    const ptr_tbl = abi.read32(0x08057F40);

    rt.r[0] = abi.read32(abi.read32(0x08057F3C) +% (obj_idx << 2));
    rt.r[2] = abi.read32(ptr_tbl +% (opp_side << 3));
    rt.r[3] = abi.read32(ptr_tbl +% 4 +% (opp_side << 3));
    abi.write32(rt.r[13], clamped_val);
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(low_peel_10.func_08013330, 0x08057EFD)) return;

    abi.fetches(22);
    const out_base = abi.read32(0x08057F44);
    const side_off = side *% 0x90;
    const slot_num = abi.read16(out_base +% side_off +% 0x16) -% 1;
    const sx: i32 = abi.signExtend8(@truncate(rt.r[0]));
    abi.write16(out_base +% side_off +% 2 +% (slot_num << 1), @truncate(@as(u32, @bitCast(sx))));

    rt.r[13] +%= 4;
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[7] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Draw 8 dual-row unit detail tiles for primary panel (`0x0805DE84`).
pub fn func_0805DE84() callconv(.c) void {
    if (!abi.enter(0x0805DE84)) return;
    drawUnitDetailRowPairs(.{
        .x_pool = 0x0805E094,
        .lut_pool = 0x0805E098,
        .state_pool = 0x0805E09C,
        .pal_pool = 0x0805E0A0,
        .tile_pool = 0x0805E0A4,
        .flag_pool = 0x0805E0A8,
        .state_off = 2,
        .lut_x_off = 2,
        .pal_off = 0,
        .x_mul2_add1 = false,
        .step0_is_offset8 = false,
        .ret_addrs = .{
            0x0805DED5, 0x0805DEED,
            0x0805DF0D, 0x0805DF25,
            0x0805DF47, 0x0805DF5F,
            0x0805DF81, 0x0805DF99,
            0x0805DFBB, 0x0805DFD3,
            0x0805DFF5, 0x0805E00D,
            0x0805E02F, 0x0805E047,
            0x0805E067, 0x0805E07F,
        },
    });
}

/// Draw 8 dual-row unit detail tiles for secondary panel (`0x0805E0AC`).
pub fn func_0805E0AC() callconv(.c) void {
    if (!abi.enter(0x0805E0AC)) return;
    drawUnitDetailRowPairs(.{
        .x_pool = 0x0805E2C4,
        .lut_pool = 0x0805E2C8,
        .state_pool = 0x0805E2CC,
        .pal_pool = 0x0805E2D0,
        .tile_pool = 0x0805E2D4,
        .flag_pool = 0x0805E2D8,
        .state_off = 0x12,
        .lut_x_off = 2,
        .pal_off = 2,
        .x_mul2_add1 = true,
        .step0_is_offset8 = true,
        .ret_addrs = .{
            0x0805E105, 0x0805E11D,
            0x0805E13D, 0x0805E155,
            0x0805E177, 0x0805E18F,
            0x0805E1B1, 0x0805E1C9,
            0x0805E1EB, 0x0805E203,
            0x0805E225, 0x0805E23D,
            0x0805E25F, 0x0805E277,
            0x0805E297, 0x0805E2AF,
        },
    });
}

/// Native Zig helper finding the first free `UnitRecord` slot among the active army's 50 slots.
pub fn allocArmyUnitSlotNative() u32 {
    const base_slot: u32 = mem.readU16(types.addr.active_army_unit_base);
    var slot_idx: u32 = base_slot +% 1;
    const end_slot: u32 = base_slot +% (types.army_unit_slot_count + 1);
    const list_base = mem.readU32(types.addr.unit_list_ptr);
    var ptr: u32 = list_base +% slot_idx *% @as(u32, types.unit_record_stride);
    while (slot_idx < end_slot) : ({
        slot_idx +%= 1;
        ptr +%= @as(u32, types.unit_record_stride);
    }) {
        if (mem.readU8(ptr +% @offsetOf(types.UnitRecord, "unit_type")) == 0) {
            return ptr;
        }
    }
    return 0;
}

/// Native Zig helper initializing a `UnitRecord` slot with max HP, stats fuel/ammo, and default flags.
pub fn initUnitRecordSupplyNative(slot_ptr: u32, unit_type: i8) void {
    const type_u: u32 = @bitCast(@as(i32, unit_type));
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "unit_type"), @truncate(type_u));
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "status"), 1);
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "fuel"), mem.readU8(slot_ptr +% @offsetOf(types.UnitRecord, "fuel")) & 0x7F);
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "hp_flags"), (mem.readU8(slot_ptr +% @offsetOf(types.UnitRecord, "hp_flags")) & 0x7F) | 0x64);

    const stats_addr = types.addr.unit_stats_table +% type_u *% types.unit_stats_stride;
    const max_fuel = mem.readU8(stats_addr +% 0x12) & 0x7F;
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "fuel"), max_fuel);

    const max_ammo: u32 = mem.readU8(stats_addr +% 0x0D) & 0xF;
    const prev_half = mem.readU16(slot_ptr +% @offsetOf(types.UnitRecord, "hp_flags"));
    mem.writeU16(slot_ptr +% @offsetOf(types.UnitRecord, "hp_flags"), @truncate((@as(u32, prev_half) & 0xFFFF_F87F) | (max_ammo << 7)));
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "state_flags"), mem.readU8(slot_ptr +% @offsetOf(types.UnitRecord, "state_flags")) & 0x7);

    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "cargo_a"), 0);
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "cargo_b"), 0);
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "capture_pts"), 0);
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "flags_a"), 0);
    const final_action: u8 = if (unit_type > 2 or unit_type < 1) 4 else 0;
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "action_state"), final_action);
}

/// Native Zig helper allocating, initializing, and registering a unit without register shuffling.
pub fn createAndRegisterUnitNative(x: u16, y: u16, unit_type: i16) u32 {
    const slot_ptr = allocArmyUnitSlotNative();
    if (slot_ptr == 0) return 0;
    initUnitRecordSupplyNative(slot_ptr, @truncate(unit_type));
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "tile_x"), @truncate(x));
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "tile_y"), @truncate(y));
    const active_army: u32 = mem.readU16(types.addr.active_cursor_state);
    const count_addr = mem.entitySlotAddr(mem.entityTableBase(), active_army) +% 0x36 +% @as(u32, @bitCast(@as(i32, unit_type)));
    const count = mem.readU8(count_addr);
    if (count <= 0xFE) {
        mem.writeU8(count_addr, count +% 1);
    }
    return slot_ptr;
}

/// Native Zig helper copying army team IDs (`+0x1A` for slots `0..4`) into `addr.ai_army_team_snapshot`.
pub fn snapshotArmyTeamIdsNative() void {
    const entity_base = mem.entityTableBase();
    for (0..5) |idx| {
        const slot_addr = mem.entitySlotAddr(entity_base, @intCast(idx));
        const team_id = mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "army_id"));
        mem.writeU8(types.addr.ai_army_team_snapshot +% @as(u32, @intCast(idx)), team_id);
    }
}

/// Find the first free `UnitRecord` slot among the active army's 50 slots (`0x080240EC`).
pub fn allocArmyUnitSlot() callconv(.c) void {
    if (!abi.enter(0x080240EC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = allocArmyUnitSlotNative();
        abi.retLr();
        return;
    }
    abi.fetches(9);
    const base_slot: u32 = mem.readU16(types.addr.active_army_unit_base);
    var slot_idx: u32 = base_slot +% 1;
    const end_slot: u32 = base_slot +% (types.army_unit_slot_count + 1);
    rt.r[2] = slot_idx;
    rt.r[3] = end_slot;
    rt.cpuSub(null, slot_idx, end_slot, true);
    if (rt.CPU_N == rt.CPU_V) {
        abi.fetches(3);
        abi.setRegNz(&rt.r[0], 0);
        abi.fetches(3);
        abi.retLr();
        return;
    }
    abi.fetches(8);
    const list_base = mem.readU32(types.addr.unit_list_ptr);
    var ptr: u32 = list_base +% slot_idx *% @as(u32, types.unit_record_stride);
    while (true) {
        abi.fetches(5);
        const unit_type = mem.readU8(ptr +% @offsetOf(types.UnitRecord, "unit_type"));
        rt.r[0] = unit_type;
        rt.cpuSub(null, unit_type, 0, true);
        if (unit_type == 0) {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], ptr);
            rt.r[1] = ptr;
            rt.r[2] = slot_idx;
            abi.fetches(3);
            abi.retLr();
            return;
        }
        abi.fetches(6);
        ptr +%= @as(u32, types.unit_record_stride);
        slot_idx +%= 1;
        rt.cpuSub(null, slot_idx, end_slot, true);
        if (rt.CPU_N == rt.CPU_V) {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0);
            rt.r[1] = ptr;
            rt.r[2] = slot_idx;
            abi.fetches(3);
            abi.retLr();
            return;
        }
    }
}

/// Initialize `UnitRecord` `r0` for unit type `i8(r1)` with max HP, stats fuel/ammo, and default flags (`0x080241DC`).
pub fn initUnitRecordSupply() callconv(.c) void {
    if (!abi.enter(0x080241DC)) return;
    if (comptime hal.config.is_native) {
        initUnitRecordSupplyNative(rt.r[0], @bitCast(@as(u8, @truncate(rt.r[1]))));
        abi.retLr();
        return;
    }
    abi.fetches(51);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const slot_ptr = rt.r[0];
    const type_i32: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[1]))));
    const type_u: u32 = @bitCast(type_i32);

    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "unit_type"), @truncate(type_u));
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "status"), 1);
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "fuel"), mem.readU8(slot_ptr +% @offsetOf(types.UnitRecord, "fuel")) & 0x7F);
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "hp_flags"), (mem.readU8(slot_ptr +% @offsetOf(types.UnitRecord, "hp_flags")) & 0x7F) | 0x64);

    const stats_addr = types.addr.unit_stats_table +% type_u *% types.unit_stats_stride;
    const max_fuel = mem.readU8(stats_addr +% 0x12) & 0x7F;
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "fuel"), max_fuel);

    const max_ammo: u32 = mem.readU8(stats_addr +% 0x0D) & 0xF;
    const prev_half = mem.readU16(slot_ptr +% @offsetOf(types.UnitRecord, "hp_flags"));
    mem.writeU16(slot_ptr +% @offsetOf(types.UnitRecord, "hp_flags"), @truncate((@as(u32, prev_half) & 0xFFFF_F87F) | (max_ammo << 7)));
    const pre_state_flags = mem.readU8(slot_ptr +% @offsetOf(types.UnitRecord, "state_flags"));
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "state_flags"), pre_state_flags & 0x7);

    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "cargo_a"), 0);
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "cargo_b"), 0);
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "capture_pts"), 0);
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "flags_a"), 0);

    var final_action: u8 = 0;
    rt.cpuSub(null, type_u, 2, true);
    if (type_i32 > 2 or type_i32 < 1) {
        if (type_i32 <= 2) {
            abi.fetches(4);
            rt.cpuSub(null, type_u, 1, true);
        }
        abi.fetches(4);
        final_action = 4;
        abi.setRegNz(&rt.r[0], 4);
    } else {
        abi.fetches(4);
        rt.cpuSub(null, type_u, 1, true);
        abi.fetches(4);
        final_action = 0;
    }
    mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "action_state"), final_action);
    rt.r[1] = pre_state_flags;
    rt.r[2] = prev_half;
    rt.r[3] = 1;
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}

/// Allocate and initialize a `UnitRecord` at `(r0, r1)` of type `r2` and bump active army unit tally (`0x0802425C`).
pub fn createAndRegisterUnit() callconv(.c) void {
    if (!abi.enter(0x0802425C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = createAndRegisterUnitNative(
            @truncate(rt.r[0]),
            @truncate(rt.r[1]),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    abi.fetches(11);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const x: u16 = @truncate(rt.r[0]);
    const y: u16 = @truncate(rt.r[1]);
    const unit_type_s16: i16 = @bitCast(@as(u16, @truncate(rt.r[2])));
    if (!abi.call(allocArmyUnitSlot, 0x0802426F)) return;
    abi.fetches(5);
    const slot_ptr = rt.r[0];
    if (slot_ptr == 0) {
        abi.fetches(4);
        abi.setRegNz(&rt.r[0], 0);
        rt.cpuSub(null, 0, 0, true);
    } else {
        abi.fetches(7);
        const type_byte: u8 = @truncate(@as(u16, @bitCast(unit_type_s16)));
        rt.r[0] = slot_ptr;
        rt.r[1] = type_byte;
        if (!abi.call(initUnitRecordSupply, 0x08024283)) return;
        abi.fetches(18);
        mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "tile_x"), @truncate(x));
        mem.writeU8(slot_ptr +% @offsetOf(types.UnitRecord, "tile_y"), @truncate(y));
        const active_army: u32 = mem.readU16(types.addr.active_cursor_state);
        const count_addr = mem.entitySlotAddr(mem.entityTableBase(), active_army) +% 0x36 +% @as(u32, @bitCast(@as(i32, unit_type_s16)));
        const count = mem.readU8(count_addr);
        rt.r[1] = count_addr;
        rt.r[2] = mem.entityTableBase();
        rt.cpuSub(null, count, 0xFE, true);
        if (count <= 0xFE) {
            abi.fetches(4);
            mem.writeU8(count_addr, count +% 1);
        }
        abi.fetches(3);
        abi.setRegNz(&rt.r[0], slot_ptr);
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}

/// Snapshot army team IDs (`+0x1A` for slots `0..4`) into `addr.ai_army_team_snapshot` (`0x0803FB18`).
pub fn snapshotArmyTeamIds() callconv(.c) void {
    if (!abi.enter(0x0803FB18)) return;
    if (comptime hal.config.is_native) {
        snapshotArmyTeamIdsNative();
        abi.retLr();
        return;
    }
    abi.fetches(7);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const entity_base = mem.entityTableBase();
    for (0..5) |idx| {
        abi.fetches(11);
        const slot_addr = mem.entitySlotAddr(entity_base, @intCast(idx));
        const team_id = mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "army_id"));
        mem.writeU8(types.addr.ai_army_team_snapshot +% @as(u32, @intCast(idx)), team_id);
        rt.r[0] = types.addr.ai_army_team_snapshot +% @as(u32, @intCast(idx));
        rt.r[1] = team_id;
    }
    rt.r[2] = 5;
    rt.r[3] = 5 * types.entity_stride;
    rt.cpuSub(null, 5, 4, true);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    const lr_val = abi.popReg();
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Return true if `unit_type` is an enabled transport unit for `army_slot`.
pub fn canArmyTransportUnitNative(unit_type: u8, army_slot: u16) bool {
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.transport_enabled_off) == 0) {
        return false;
    }
    const entity = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    if ((mem.readU8(entity +% @offsetOf(types.UnitEntity, "flags_1c")) & 2) != 0) {
        return false;
    }
    return mem.readU32(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.transport_table_ptr_off) != 0;
}

/// Return `1` in `r0` if `u8(r0)` unit type can transport units for army `u16(r2)` (`0x080254BC`).
pub fn canArmyTransportUnit() callconv(.c) void {
    if (!abi.enter(0x080254BC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(canArmyTransportUnitNative(@truncate(rt.r[0]), @truncate(rt.r[2])));
        abi.retLr();
        return;
    }
    abi.fetches(10);
    const unit_type: u8 = @truncate(rt.r[0]);
    const army_slot: u16 = @truncate(rt.r[2]);
    const enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.transport_enabled_off);
    rt.r[3] = unit_type;
    rt.r[1] = army_slot;
    rt.r[2] = @as(u32, army_slot) << 16;
    if (enabled == 0) {
        abi.fetches(6);
        abi.setRegNz(&rt.r[0], 0);
        abi.retLr();
        return;
    }
    abi.fetches(12);
    const entity = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    const flags = mem.readU8(entity +% @offsetOf(types.UnitEntity, "flags_1c"));
    rt.r[2] = mem.entityTableBase();
    if ((flags & 2) != 0) {
        abi.fetches(6);
        abi.setRegNz(&rt.r[0], 0);
        abi.retLr();
        return;
    }
    abi.fetches(11);
    const tbl = mem.readU32(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.transport_table_ptr_off);
    rt.r[1] = types.UnitStats.entryAddr(unit_type) +% types.UnitStats.transport_table_ptr_off;
    if (tbl == 0) {
        abi.fetches(6);
        abi.setRegNz(&rt.r[0], 0);
        abi.retLr();
        return;
    }
    abi.fetches(7);
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}

/// Return true if unit `transport_idx` can load unit `cargo_idx` (same army, allowed type, free slot).
pub fn canUnitLoadUnitNative(transport_idx: u32, cargo_idx: u32) bool {
    if ((transport_idx & 0xC0) != (cargo_idx & 0xC0)) return false;
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const stride: u32 = @intCast(types.unit_record_stride);
    const t_ptr = unit_list +% transport_idx *% stride;
    const tbl = mem.readU32(types.UnitStats.entryAddr(mem.readU8(t_ptr)) +% types.UnitStats.transport_table_ptr_off);
    if (tbl == 0) return false;
    const c_ptr = unit_list +% cargo_idx *% stride;
    if (mem.readU8(tbl +% 1 +% mem.readU8(c_ptr)) == 0) return false;
    const cap = mem.readU8(tbl);
    if (cap == 1 and mem.readU8(t_ptr +% @offsetOf(types.UnitRecord, "cargo_a")) != 0) return false;
    if (cap == 2 and mem.readU8(t_ptr +% @offsetOf(types.UnitRecord, "cargo_b")) != 0) return false;
    return true;
}

/// Return `1` in `r0` if unit index `r0` can load cargo unit index `r1` (`0x08024594`).
pub fn canUnitLoadUnit() callconv(.c) void {
    if (!abi.enter(0x08024594)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(canUnitLoadUnitNative(rt.r[0], rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(12);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const t_idx = rt.r[0];
    const c_idx = rt.r[1];
    var res: u32 = 0;
    if ((t_idx & 0xC0) != (c_idx & 0xC0)) {
        abi.fetches(4);
    } else {
        abi.fetches(19);
        const unit_list = mem.readU32(types.addr.unit_list_ptr);
        rt.r[12] = types.addr.unit_list_ptr;
        const stride: u32 = @intCast(types.unit_record_stride);
        const t_ptr = unit_list +% t_idx *% stride;
        const tbl = mem.readU32(types.UnitStats.entryAddr(mem.readU8(t_ptr)) +% types.UnitStats.transport_table_ptr_off);
        if (tbl == 0) {
            abi.fetches(4);
        } else {
            abi.fetches(12);
            const c_ptr = unit_list +% c_idx *% stride;
            const allowed = mem.readU8(tbl +% 1 +% mem.readU8(c_ptr));
            if (allowed == 0) {
                abi.fetches(4);
            } else {
                abi.fetches(6);
                const cap = mem.readU8(tbl);
                var slot_blocked = false;
                if (cap == 1) {
                    abi.fetches(5);
                    slot_blocked = mem.readU8(t_ptr +% @offsetOf(types.UnitRecord, "cargo_a")) != 0;
                }
                if (slot_blocked) {
                    abi.fetches(4);
                } else {
                    abi.fetches(4);
                    if (cap == 2) {
                        abi.fetches(10);
                        slot_blocked = mem.readU8(t_ptr +% @offsetOf(types.UnitRecord, "cargo_b")) != 0;
                    }
                    if (slot_blocked) {
                        abi.fetches(4);
                    } else {
                        abi.fetches(3);
                        res = 1;
                    }
                }
            }
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}

/// Return true if allied unit at map tile `(x, y)` can be resupplied by the active APC.
pub fn canSupplyUnitAtTileNative(x: i16, y: i16) bool {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const width: i16 = @bitCast(mem.readU16(ws));
    const height: i16 = @bitCast(mem.readU16(ws +% 2));
    if (x < 0 or x >= width or y < 0 or y >= height) return false;
    const cell_idx: u32 = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    const unit_idx = mem.readU8(ws +% types.MapWorkspace.unit_occupancy_layer_off +% cell_idx);
    if (unit_idx == 0) return false;
    if ((unit_idx & 0xC0) != mem.readU16(types.addr.active_army_unit_base)) return false;
    const uptr = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, unit_idx) *% @as(u32, types.unit_record_stride);
    if (uptr == mem.readU32(types.addr.active_unit_ptr)) return false;
    const unit_type = mem.readU8(uptr);
    if (mem.readU8(types.addr.supply_eligible_table +% unit_type) == 0) return false;
    const stats = types.UnitStats.entryAddr(unit_type);
    if (types.UnitRecord.primaryAmmo(mem.readU16(uptr +% 4)) != mem.readU8(stats +% types.UnitStats.max_ammo_off)) return true;
    return types.UnitRecord.fuelValue(mem.readU8(uptr +% 6)) != mem.readU8(stats +% types.UnitStats.max_fuel_off);
}

/// Return true if two units (`unit_a_ptr`, `unit_b_ptr`) can join (same type & army, unloaded, target HP <= 90).
pub fn canJoinUnitsNative(unit_a_ptr: u32, unit_b_ptr: u32) bool {
    if (mem.readU8(unit_a_ptr) != mem.readU8(unit_b_ptr)) return false;
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const army_a = types.UnitRecord.unitIndexFromOffset(unit_a_ptr -% unit_list) & 0xC0;
    const army_b = types.UnitRecord.unitIndexFromOffset(unit_b_ptr -% unit_list) & 0xC0;
    if (army_a != army_b) return false;
    if (mem.readU8(unit_a_ptr +% @offsetOf(types.UnitRecord, "cargo_a")) != 0) return false;
    if (mem.readU8(unit_b_ptr +% @offsetOf(types.UnitRecord, "cargo_a")) != 0) return false;
    const hp = mem.readU8(unit_b_ptr +% @offsetOf(types.UnitRecord, "hp_flags")) & 0x7F;
    if (hp == 0) return true;
    return ((hp - 1) / 10) != 9;
}

/// Return true if transport record `transport_ptr` can load cargo unit type `cargo_type`.
pub fn canTransportCarryTypeNative(transport_ptr: u32, cargo_type: u8) bool {
    const tbl = mem.readU32(types.UnitStats.entryAddr(mem.readU8(transport_ptr)) +% types.UnitStats.transport_table_ptr_off);
    if (tbl == 0) return false;
    if (mem.readU8(tbl +% 1 +% cargo_type) == 0) return false;
    const cap = mem.readU8(tbl);
    if (cap == 2 and mem.readU8(transport_ptr +% @offsetOf(types.UnitRecord, "cargo_b")) != 0) return false;
    if (cap == 1 and mem.readU8(transport_ptr +% @offsetOf(types.UnitRecord, "cargo_a")) != 0) return false;
    return true;
}

/// Count active units belonging to 1-based army slot `army_slot` across its 50-unit table slice.
pub fn countArmyUnitsNative(army_slot: u32) u32 {
    const base = mem.readU32(types.addr.unit_list_ptr) +% (army_slot *% 768) +% 12 -% 768;
    const stride: u32 = @intCast(types.unit_record_stride);
    var count: u32 = 0;
    for (0..types.army_unit_slot_count) |i| {
        if (mem.readU8(base +% @as(u32, @intCast(i)) *% stride) != 0) count += 1;
    }
    return count;
}

/// Clear the acted bit on active army non-carried units across slots `start .. start + 50`.
pub fn resetActiveArmyUnitActedFlagsNative() void {
    const start: u32 = mem.readU16(types.addr.active_army_unit_base);
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const stride: u32 = @intCast(types.unit_record_stride);
    var idx = start;
    while (idx < start +% 0x33) : (idx += 1) {
        const uptr = unit_list +% idx *% stride;
        if (mem.readU8(uptr) != 0) {
            const st = mem.readU8(uptr +% 1);
            if ((st & types.UnitRecord.status_carried_mask) == 0) {
                mem.writeU8(uptr +% 1, st & ~types.UnitRecord.status_acted_mask);
            }
        }
    }
}

/// Return `1` in `r0` if unit at tile `(i16 r0, i16 r1)` can be resupplied (`0x0802588C`).
pub fn canSupplyUnitAtTile() callconv(.c) void {
    if (!abi.enter(0x0802588C)) return;
    if (comptime hal.config.is_native) {
        const x: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
        const y: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
        rt.r[0] = @intFromBool(canSupplyUnitAtTileNative(x, y));
        abi.retLr();
        return;
    }
    abi.fetches(9);
    abi.pushLr();
    abi.pushReg(4);
    const x: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const y: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const res: u32 = blk: {
        if (x < 0) {
            abi.fetches(4);
            break :blk 0;
        }
        abi.fetches(7);
        const ws = mem.readU32(types.addr.camera_state_ptr);
        const width: i16 = @bitCast(mem.readU16(ws));
        if (x >= width) {
            abi.fetches(4);
            break :blk 0;
        }
        abi.fetches(6);
        if (y < 0) {
            abi.fetches(4);
            break :blk 0;
        }
        abi.fetches(5);
        const height: i16 = @bitCast(mem.readU16(ws +% 2));
        if (y >= height) {
            abi.fetches(4);
            break :blk 0;
        }
        abi.fetches(14);
        const cell_idx: u32 = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
        const unit_idx = mem.readU8(ws +% types.MapWorkspace.unit_occupancy_layer_off +% cell_idx);
        if (unit_idx == 0) {
            abi.fetches(4);
            break :blk 0;
        }
        abi.fetches(8);
        if ((unit_idx & 0xC0) != mem.readU16(types.addr.active_army_unit_base)) {
            abi.fetches(4);
            break :blk 0;
        }
        abi.fetches(12);
        const uptr = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, unit_idx) *% @as(u32, types.unit_record_stride);
        if (uptr == mem.readU32(types.addr.active_unit_ptr)) {
            abi.fetches(4);
            break :blk 0;
        }
        abi.fetches(8);
        const unit_type = mem.readU8(uptr);
        if (mem.readU8(types.addr.supply_eligible_table +% unit_type) == 0) {
            abi.fetches(4);
            break :blk 0;
        }
        abi.fetches(13);
        const stats = types.UnitStats.entryAddr(unit_type);
        const ammo = types.UnitRecord.primaryAmmo(mem.readU16(uptr +% 4));
        const max_ammo = mem.readU8(stats +% types.UnitStats.max_ammo_off);
        if (ammo != max_ammo) {
            abi.fetches(3);
            break :blk 1;
        }
        abi.fetches(8);
        const fuel = types.UnitRecord.fuelValue(mem.readU8(uptr +% 6));
        const max_fuel = mem.readU8(stats +% types.UnitStats.max_fuel_off);
        rt.r[1] = max_fuel;
        rt.r[2] = max_ammo;
        rt.r[3] = mem.readU8(uptr +% 6);
        if (fuel != max_fuel) {
            abi.fetches(3);
            break :blk 1;
        }
        abi.fetches(4);
        break :blk 0;
    };
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturnR1();
}

/// Return `1` in `r0` if unit pointers `r0` and `r1` can join (`0x08024664`).
pub fn canJoinUnits() callconv(.c) void {
    if (!abi.enter(0x08024664)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(canJoinUnitsNative(rt.r[0], rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(9);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const unit_a = rt.r[0];
    const unit_b = rt.r[1];
    var res: u32 = 0;
    if (mem.readU8(unit_a) != mem.readU8(unit_b)) {
        abi.fetches(4);
    } else {
        abi.fetches(31);
        const unit_list = mem.readU32(types.addr.unit_list_ptr);
        const army_a = types.UnitRecord.unitIndexFromOffset(unit_a -% unit_list) & 0xC0;
        const army_b = types.UnitRecord.unitIndexFromOffset(unit_b -% unit_list) & 0xC0;
        rt.r[1] = army_a;
        rt.r[2] = unit_b -% unit_list;
        rt.r[3] = 0xC0;
        if (army_a != army_b) {
            abi.fetches(4);
        } else {
            abi.fetches(5);
            if (mem.readU8(unit_a +% @offsetOf(types.UnitRecord, "cargo_a")) != 0) {
                abi.fetches(4);
            } else {
                abi.fetches(5);
                if (mem.readU8(unit_b +% @offsetOf(types.UnitRecord, "cargo_a")) != 0) {
                    abi.fetches(4);
                } else {
                    abi.fetches(7);
                    const hp_raw = mem.readU8(unit_b +% @offsetOf(types.UnitRecord, "hp_flags"));
                    const hp_val = hp_raw & 0x7F;
                    if (hp_val == 0) {
                        abi.fetches(3);
                        res = 1;
                    } else {
                        abi.fetches(8);
                        rt.r[0] = hp_val -% 1;
                        rt.r[1] = 0xA;
                        if (!bios.divSwiCall(0x080246CF)) return;
                        abi.fetches(4);
                        if (rt.r[0] != 9) {
                            abi.fetches(3);
                            res = 1;
                        } else {
                            abi.fetches(4);
                        }
                    }
                }
            }
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturnR1();
}

/// Return `1` in `r0` if transport `r0` can carry cargo type `u8(r1)` (`0x08024614`).
pub fn canTransportCarryType() callconv(.c) void {
    if (!abi.enter(0x08024614)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(canTransportCarryTypeNative(rt.r[0], @truncate(rt.r[1])));
        abi.retLr();
        return;
    }
    abi.fetches(16);
    abi.pushLr();
    abi.pushReg(4);
    const t_ptr = rt.r[0];
    const c_type: u8 = @truncate(rt.r[1]);
    var res: u32 = 0;
    const tbl = mem.readU32(types.UnitStats.entryAddr(mem.readU8(t_ptr)) +% types.UnitStats.transport_table_ptr_off);
    rt.r[2] = t_ptr;
    rt.r[3] = c_type;
    if (tbl == 0) {
        abi.fetches(4);
    } else {
        abi.fetches(7);
        if (mem.readU8(tbl +% 1 +% c_type) == 0) {
            abi.fetches(4);
        } else {
            abi.fetches(6);
            const cap = mem.readU8(tbl);
            var blocked = false;
            if (cap == 2) {
                abi.fetches(5);
                blocked = mem.readU8(t_ptr +% @offsetOf(types.UnitRecord, "cargo_b")) != 0;
            }
            if (blocked) {
                abi.fetches(4);
            } else {
                abi.fetches(4);
                if (cap == 1) {
                    abi.fetches(5);
                    blocked = mem.readU8(t_ptr +% @offsetOf(types.UnitRecord, "cargo_a")) != 0;
                }
                if (blocked) {
                    abi.fetches(4);
                } else {
                    abi.fetches(3);
                    res = 1;
                }
            }
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturnR1();
}

/// Count non-empty unit slots for 1-based army `r0` (`0x080238D0`).
pub fn countArmyUnits() callconv(.c) void {
    if (!abi.enter(0x080238D0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = countArmyUnitsNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(13);
    abi.pushLr();
    abi.pushReg(4);
    const base = mem.readU32(types.addr.unit_list_ptr) +% (rt.r[0] *% 768) +% 12 -% 768;
    const stride: u32 = @intCast(types.unit_record_stride);
    const end_ptr = base +% (types.army_unit_slot_count *% stride);
    var count: u32 = 0;
    for (0..types.army_unit_slot_count) |i| {
        abi.fetches(6);
        if (mem.readU8(base +% @as(u32, @intCast(i)) *% stride) != 0) {
            abi.fetches(3);
            count += 1;
        }
        abi.fetches(6);
    }
    rt.r[1] = end_ptr;
    rt.r[2] = 0xFFFF_FFFF;
    rt.r[3] = count;
    abi.fetches(6);
    rt.cpuAdd(&rt.r[0], count, 0, true);
    rt.r[4] = abi.popReg();
    abi.popReturnR1();
}

/// Clear acted flags on active army's non-carried units (`0x08024544`).
pub fn resetActiveArmyUnitActedFlags() callconv(.c) void {
    if (!abi.enter(0x08024544)) return;
    if (comptime hal.config.is_native) {
        resetActiveArmyUnitActedFlagsNative();
        abi.retLr();
        return;
    }
    abi.fetches(10);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const start: u32 = mem.readU16(types.addr.active_army_unit_base);
    const limit = start +% 0x33;
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const stride: u32 = @intCast(types.unit_record_stride);
    abi.fetches(7);
    var idx = start;
    while (idx < limit) : (idx += 1) {
        abi.fetches(7);
        const uptr = unit_list +% idx *% stride;
        if (mem.readU8(uptr) != 0) {
            abi.fetches(7);
            const st = mem.readU8(uptr +% 1);
            rt.r[2] = st;
            if ((st & types.UnitRecord.status_carried_mask) == 0) {
                abi.fetches(5);
                mem.writeU8(uptr +% 1, st & ~types.UnitRecord.status_acted_mask);
            }
        }
        abi.fetches(8);
    }
    rt.r[1] = unit_list +% ((limit -% 1) *% stride);
    rt.r[3] = limit;
    rt.cpuSub(null, limit, limit, true);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    const lr_val = abi.popReg();
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Return `1` if army slot `army_id` (`1..4`) has a non-zero controller and is not defeated (`0x08024CD0`).
pub fn isArmyAliveNative(army_id: u8) u8 {
    const ent = mem.entitySlotAddr(mem.entityTableBase(), army_id);
    if (mem.readU8(ent +% @offsetOf(types.UnitEntity, "controller_type")) == 0) return 0;
    return if (mem.readU16(ent +% @offsetOf(types.UnitEntity, "defeated_flag")) == 0) 1 else 0;
}

/// Return `1` in `r0` if army `u8(r0)` is alive (`0x08024CD0`).
pub fn isArmyAlive() callconv(.c) void {
    if (!abi.enter(0x08024CD0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isArmyAliveNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x08024CF0);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        else => unreachable,
    }
}

/// Return team relation between `army_a` and `army_b`: `0` if `army_b` inactive, `2` if same team, `1` if hostile (`0x0801E038`).
pub fn getArmyTeamRelationNative(army_a: u16, army_b: u16) u16 {
    const base = mem.entityTableBase();
    const ent_b = mem.entitySlotAddr(base, army_b);
    if (mem.readU8(ent_b +% @offsetOf(types.UnitEntity, "controller_type")) == 0) return 0;
    const ent_a = mem.entitySlotAddr(base, army_a);
    return if (mem.readU8(ent_a +% @offsetOf(types.UnitEntity, "team_id")) == mem.readU8(ent_b +% @offsetOf(types.UnitEntity, "team_id"))) 2 else 1;
}

/// Return team relation in `r0` for `u16(r0)` vs `u16(r1)` (`0x0801E038`).
pub fn getArmyTeamRelation() callconv(.c) void {
    if (!abi.enter(0x0801E038)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getArmyTeamRelationNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x0801E058);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

/// Return `1` if `army_id` has another human (`controller_type == 1`) teammate (`0x0801E07C`).
pub fn hasOtherHumanTeammateNative(army_id: u16) u8 {
    const base = mem.entityTableBase();
    var d: u16 = 1;
    while (d <= 3) : (d += 1) {
        var other: u16 = army_id +% d;
        if (other > 4) other -%= 4;
        if (getArmyTeamRelationNative(army_id, other) == 2) {
            const ent = mem.entitySlotAddr(base, other);
            if (mem.readU8(ent +% @offsetOf(types.UnitEntity, "controller_type")) == 1) return 1;
        }
    }
    return 0;
}

/// Return `1` in `r0` if `u16(r0)` has another human teammate (`0x0801E07C`).
pub fn hasOtherHumanTeammate() callconv(.c) void {
    if (!abi.enter(0x0801E07C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = hasOtherHumanTeammateNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.r[2] = abi.read32(0x0801E094);
            abi.setRegNz(&rt.r[7], 0x68);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[6], rt.r[5], true);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!abi.call(getArmyTeamRelation, 0x0801E0A7)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[7]);
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[7]);
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 12;
        },
        else => unreachable,
    }
}

/// Return `1` if active army is non-human and 2+ distinct hostile human teams are alive (`0x0801E0E4`).
pub fn hasMultipleHostileHumanTeamsNative(army_id: u32) u8 {
    const base = mem.entityTableBase();
    const active = mem.readU16(types.addr.active_cursor_state);
    if (mem.readU8(mem.entitySlotAddr(base, active) +% @offsetOf(types.UnitEntity, "controller_type")) == 1) {
        return 0;
    }
    const ta = mem.readU8(base +% army_id *% @as(u32, types.entity_stride) +% @offsetOf(types.UnitEntity, "team_id"));
    var found = false;
    var first_team: u8 = 0;
    var i: u32 = 1;
    while (i <= 4) : (i += 1) {
        if (i == army_id) continue;
        if (isArmyAliveNative(@truncate(i)) == 0) continue;
        const ent_i = mem.entitySlotAddr(base, @truncate(i));
        if (mem.readU8(ent_i +% @offsetOf(types.UnitEntity, "controller_type")) != 1) continue;
        const ti = mem.readU8(ent_i +% @offsetOf(types.UnitEntity, "team_id"));
        if (!found) {
            if (ti != ta) {
                first_team = ti;
                found = true;
            }
        } else {
            if (ti != first_team and ti != ta) return 1;
        }
    }
    return 0;
}

/// Return `1` in `r0` if 2+ distinct hostile human teams are alive while CPU/neutral active (`0x0801E0E4`).
pub fn hasMultipleHostileHumanTeams() callconv(.c) void {
    if (!abi.enter(0x0801E0E4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = hasMultipleHostileHumanTeamsNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x0801E144);
            rt.r[0] = abi.read32(0x0801E148);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(isArmyAlive, 0x0801E10D)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0801E148);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0801E184);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x26, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.r[6] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 6;
        },
        15 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Return first human army ID (`1..4`, `controller_type == 1`), or `0` (`0x08025540`).
pub fn findFirstHumanArmyNative() u8 {
    const base = mem.entityTableBase();
    var army: u8 = 1;
    while (army <= 4) : (army += 1) {
        if (mem.readU8(mem.entitySlotAddr(base, army) +% @offsetOf(types.UnitEntity, "controller_type")) == 1) {
            return army;
        }
    }
    return 0;
}

/// Return first human-controlled army ID (`1..4`), or `0` (`0x08025540`).
pub fn findFirstHumanArmy() callconv(.c) void {
    if (!abi.enter(0x08025540)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = findFirstHumanArmyNative();
        abi.retLr();
        return;
    }
    abi.fetches(6);
    const base = mem.entityTableBase();
    var army: u32 = 1;
    var cur = base +% @as(u32, entity_stride);
    while (army <= 4) : (army += 1) {
        abi.fetches(5);
        const ctrl = mem.readU8(cur +% @offsetOf(types.UnitEntity, "controller_type"));
        rt.r[2] = ctrl;
        rt.cpuSub(null, ctrl, 1, true);
        if (ctrl == 1) {
            abi.fetches(5);
            rt.r[1] = army;
            abi.setRegNz(&rt.r[0], army & 0xFF);
            abi.fetches(3);
            abi.retLr();
            return;
        }
        abi.fetches(6);
        cur +%= @as(u32, entity_stride);
    }
    rt.r[0] = cur;
    rt.r[1] = army;
    abi.fetches(3);
    abi.setRegNz(&rt.r[0], 0);
    abi.fetches(3);
    abi.retLr();
}

/// Clear `defeated_flag` on any allied non-empty army sharing `team_id` with a live army (`0x08025564`).
pub fn reviveAlliedDefeatedArmiesNative() void {
    const base = mem.entityTableBase();
    var army: u8 = 1;
    while (army <= 4) : (army += 1) {
        if (isArmyAliveNative(army) == 0) continue;
        const team_a = mem.readU8(mem.entitySlotAddr(base, army) +% @offsetOf(types.UnitEntity, "team_id"));
        var ally: u8 = 1;
        while (ally <= 4) : (ally += 1) {
            if (ally == army) continue;
            const slot_b = mem.entitySlotAddr(base, ally);
            if (mem.readU8(slot_b +% @offsetOf(types.UnitEntity, "controller_type")) == 0) continue;
            if (mem.readU8(slot_b +% @offsetOf(types.UnitEntity, "team_id")) == team_a) {
                mem.writeU16(slot_b +% types.UnitEntity.defeated_flag_off, 0);
            }
        }
    }
}

/// Clear `defeated_flag` on allied non-empty armies sharing a team with any surviving army (`0x08025564`).
pub fn reviveAlliedDefeatedArmies() callconv(.c) void {
    if (!abi.enter(0x08025564)) return;
    if (comptime hal.config.is_native) {
        reviveAlliedDefeatedArmiesNative();
        abi.retLr();
        return;
    }
    abi.fetches(4);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    var r6: u32 = 1;
    while (r6 <= 4) : (r6 += 1) {
        abi.fetches(6);
        rt.r[0] = r6 & 0xFF;
        if (!abi.call(isArmyAlive, 0x08025571)) return;
        abi.fetches(6);
        const alive = @as(u8, @truncate(rt.r[0]));
        const r7 = r6 +% 1;
        if (alive != 0) {
            abi.fetches(5);
            const entity_ptr = types.addr.entity_table_ptr;
            const base = mem.entityTableBase();
            rt.r[12] = entity_ptr;
            var r5: u32 = 1;
            while (r5 <= 4) : (r5 += 1) {
                abi.fetches(4);
                if (r5 != r6) {
                    abi.fetches(11);
                    const slot_b = mem.entitySlotAddr(base, r5);
                    if (mem.readU8(slot_b +% @offsetOf(types.UnitEntity, "controller_type")) != 0) {
                        abi.fetches(12);
                        const slot_a = mem.entitySlotAddr(base, r6);
                        if (mem.readU8(slot_b +% @offsetOf(types.UnitEntity, "team_id")) ==
                            mem.readU8(slot_a +% @offsetOf(types.UnitEntity, "team_id")))
                        {
                            abi.fetches(4);
                            abi.write16(slot_b +% types.UnitEntity.defeated_flag_off, 0);
                        }
                    }
                }
                abi.fetches(5);
            }
        }
        abi.fetches(5);
        _ = r7;
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Clear per-army production/build availability flags `+0x50..+0x67` for `army` (`0x080255C4`).
pub fn clearArmyProductionFlagsNative(army: u32) void {
    const base = mem.entitySlotAddr(mem.entityTableBase(), army) +% types.UnitEntity.prod_flags_base_off;
    var i: u32 = 1;
    while (i <= 0x18) : (i += 1) {
        mem.writeU8(base +% i, 0);
    }
}

/// Clear per-army production flags (`+0x50..+0x67`) for army `r0` (`0x080255C4`).
pub fn clearArmyProductionFlags() callconv(.c) void {
    if (!abi.enter(0x080255C4)) return;
    if (comptime hal.config.is_native) {
        clearArmyProductionFlagsNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(4);
    const army = rt.r[0];
    const slot_off = army *% @as(u32, entity_stride);
    const base = mem.entityTableBase() +% slot_off +% types.UnitEntity.prod_flags_base_off;
    var i: u32 = 1;
    while (i <= 0x18) : (i += 1) {
        abi.fetches(10);
        abi.write8(base +% i, 0);
    }
    rt.r[1] = slot_off;
    rt.r[2] = i;
    rt.r[3] = 0;
    abi.setRegNz(&rt.r[0], base +% 0x18);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}

/// Disembark cargo unit from `active_unit` slot `slot` (`0` or `1`) onto adjacent target tile (`0x08026400`).
pub fn unloadCargoSlotNative(slot: i16) void {
    const unit_base = mem.readU32(types.addr.unit_list_ptr);
    const active = mem.readU32(types.addr.active_unit_ptr);
    const slot_off: i32 = slot;
    const cargo_idx = mem.readU8(@as(u32, @bitCast(@as(i32, @bitCast(active)) + 7 + slot_off)));
    const cargo_ptr = unit_base +% @as(u32, cargo_idx) *% @as(u32, types.unit_record_stride);

    // Clear hidden (0x02) and carried (0x08) flags (`& 0xF5`).
    mem.writeU8(cargo_ptr +% 1, mem.readU8(cargo_ptr +% 1) & 0xF5);

    const dir: i32 = @as(i16, @bitCast(mem.readU16(types.addr.unload_dir_idx)));
    const delta_addr: u32 = @bitCast(@as(i32, @bitCast(types.addr.unload_dir_delta_table)) + dir * 4);
    const dx = mem.readU8(delta_addr);
    const dy = mem.readU8(delta_addr +% 2);
    const tx = mem.readU8(types.addr.unit_move_target);
    const ty = mem.readU8(types.addr.unit_move_target +% 2);
    mem.writeU8(cargo_ptr +% 2, tx +% dx);
    mem.writeU8(cargo_ptr +% 3, ty +% dy);

    mem.writeU8(@as(u32, @bitCast(@as(i32, @bitCast(active)) + 7 + slot_off)), 0);
    if (slot == 0) {
        const cargo_b = mem.readU8(active +% 8);
        if (cargo_b != 0) {
            mem.writeU8(active +% 7, cargo_b);
            mem.writeU8(active +% 8, 0);
        }
    }
    if (mem.readU8(active +% 7) == 0) {
        mem.writeU8(active +% 1, mem.readU8(active +% 1) & 0xEF);
    }
}

/// Disembark cargo unit from `active_unit` slot `i16(r0)` using `[0x0300_4200]` direction (`0x08026400`).
pub fn unloadCargoSlot() callconv(.c) void {
    if (!abi.enter(0x08026400)) return;
    if (comptime hal.config.is_native) {
        unloadCargoSlotNative(@bitCast(@as(u16, @truncate(rt.r[0]))));
        abi.retLr();
        return;
    }
    abi.fetches(52);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const slot_s16: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    unloadCargoSlotNative(slot_s16);
    if (slot_s16 == 0) abi.fetches(6);
    abi.fetches(6);
    if (mem.readU8(mem.readU32(types.addr.active_unit_ptr) +% 7) == 0) abi.fetches(6);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

fn joinUnitDispHp(hp7: u32) u32 {
    if (hp7 == 0) return 0;
    return @as(u32, @intCast(@divTrunc(@as(i32, @intCast(hp7)) - 1, 10) + 1));
}

/// Merge `active_unit` into damaged friendly unit at `unit_move_target`, refunding surplus HP (`0x0802649C`).
pub fn executeUnitJoinNative() void {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty))) +% tx;
    const target_idx = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell));
    const target_ptr = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, target_idx) *% @as(u32, types.unit_record_stride);
    const active_ptr = mem.readU32(types.addr.active_unit_ptr);

    var total_disp: u8 = @truncate(
        joinUnitDispHp(mem.readU8(target_ptr +% 4) & 0x7F) +%
            joinUnitDispHp(mem.readU8(active_ptr +% 4) & 0x7F),
    );
    if (total_disp > 10) {
        const active_army = mem.readU16(types.addr.active_cursor_state);
        const unit_type = mem.readU8(active_ptr);
        const base_cost: i32 = @intCast(mem.readU16(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.repair_cost_1hp_off));
        const mod_cost: i32 = @as(i16, @bitCast(mem.readU16(co.unitModifierPtrNative(active_army, unit_type))));
        const co_off = co.armyCoTableOffsetNative(active_army);
        const pct: i32 = @intCast(mem.readU8(types.addr.co_data_table +% co_off.co_off +% co_off.active_off +% types.CoPower.deploy_cost_scale_pct_off));
        const unit_cost: i32 = @divTrunc((base_cost +% mod_cost) *% pct, 100);
        const refund: u32 = @bitCast((@as(i32, total_disp) - 10) *% unit_cost);
        addArmyFundsNative(active_army, refund);
        total_disp = 10;
    }

    const hp7_new: u8 = @truncate((@as(u32, total_disp) *% 10) & 0x7F);
    mem.writeU8(active_ptr +% 4, (mem.readU8(active_ptr +% 4) & 0x80) | hp7_new);
    mem.writeU8(active_ptr +% 5, (mem.readU8(target_ptr +% 5) & 0xF8) | (mem.readU8(active_ptr +% 5) & 0x07));

    const a6 = mem.readU8(active_ptr +% 6);
    const t6 = mem.readU8(target_ptr +% 6);
    if ((a6 >> 7) < (t6 >> 7)) {
        mem.writeU8(active_ptr +% 6, (a6 & 0x7F) | ((t6 >> 7) << 7));
    }

    const a_hw = mem.readU16(active_ptr +% 4);
    const t_hw = mem.readU16(target_ptr +% 4);
    const unit_type = mem.readU8(active_ptr);
    const max_ammo = mem.readU8(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.max_ammo_off);
    const ammo_sum = ((a_hw >> 7) & 0xF) +% ((t_hw >> 7) & 0xF);
    const merged_ammo: u32 = if (ammo_sum <= max_ammo) (ammo_sum & 0xF) else (max_ammo & 0xF);
    mem.writeU16(active_ptr +% 4, @truncate((@as(u32, a_hw) & 0xFFFF_F87F) | (merged_ammo << 7)));

    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) == 0 and
        mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off) == 0)
    {
        consumeUnitFuelNative(active_ptr, mem.readU8(types.addr.move_fuel_cost));
        mem.writeU8(types.addr.move_fuel_cost, 0);
    }

    const a6_cur = mem.readU8(active_ptr +% 6);
    const t6_cur = mem.readU8(target_ptr +% 6);
    const fuel_sum = (a6_cur & 0x7F) +% (t6_cur & 0x7F);
    const max_fuel = mem.readU8(types.UnitStats.entryAddr(mem.readU8(active_ptr)) +% types.UnitStats.max_fuel_off);
    const merged_fuel: u32 = if (fuel_sum <= max_fuel) (fuel_sum & 0x7F) else (max_fuel & 0x7F);
    mem.writeU8(active_ptr +% 6, (a6_cur & 0x80) | @as(u8, @truncate(merged_fuel)));

    mem.writeU8(target_ptr, 0);
    commitUnitMoveOriginNative();
}

/// Merge `active_unit` into target unit at `unit_move_target` (`0x0802649C`).
pub fn executeUnitJoin() callconv(.c) void {
    if (!abi.enter(0x0802649C)) return;
    if (comptime hal.config.is_native) {
        executeUnitJoinNative();
        abi.retLr();
        return;
    }
    abi.fetches(35);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r10 = rt.r[10];
    const saved_r9 = rt.r[9];
    const saved_r8 = rt.r[8];
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty))) +% tx;
    const target_idx = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell));
    const target_ptr = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, target_idx) *% @as(u32, types.unit_record_stride);
    const active_ptr = mem.readU32(types.addr.active_unit_ptr);

    const t_hp7: u32 = mem.readU8(target_ptr +% 4) & 0x7F;
    var r4: u32 = 0;
    if (t_hp7 != 0) {
        abi.fetches(8);
        rt.r[0] = t_hp7 -% 1;
        rt.r[1] = 0xA;
        if (!bios.divSwiCall(0x080264EB)) return;
        abi.fetches(4);
        r4 = rt.r[0] +% 1;
    } else {
        abi.fetches(3);
    }
    abi.fetches(9);
    const a_hp7: u32 = mem.readU8(active_ptr +% 4) & 0x7F;
    var r6: u32 = 0;
    if (a_hp7 != 0) {
        abi.fetches(8);
        rt.r[0] = a_hp7 -% 1;
        rt.r[1] = 0xA;
        if (!bios.divSwiCall(0x08026521)) return;
        abi.fetches(7);
        r6 = (r4 +% 1 +% rt.r[0]) & 0xFF;
    } else {
        abi.fetches(4);
        r6 = r4 & 0xFF;
    }
    abi.fetches(5);
    if (r6 > 0xA) {
        abi.fetches(31);
        const active_army = mem.readU16(types.addr.active_cursor_state);
        const unit_type = mem.readU8(active_ptr);
        const base_cost: i32 = @intCast(mem.readU16(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.repair_cost_1hp_off));
        const mod_cost: i32 = @as(i16, @bitCast(mem.readU16(co.unitModifierPtrNative(active_army, unit_type))));
        const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
        abi.fetches(if (co_enabled) @as(u32, 32) else 19);
        const co_off = co.armyCoTableOffsetNative(active_army);
        const pct: i32 = @intCast(mem.readU8(types.addr.co_data_table +% co_off.co_off +% co_off.active_off +% types.CoPower.deploy_cost_scale_pct_off));
        abi.fetches(9);
        rt.r[0] = @as(u32, @bitCast(base_cost +% mod_cost)) *% @as(u32, @intCast(pct));
        rt.r[1] = 0x64;
        if (!math.divSigned32Call(0x080265F5)) return;
        abi.fetches(8);
        const unit_cost_val = @divTrunc((base_cost +% mod_cost) *% pct, 100);
        rt.r[1] = (r6 -% 0xA) *% @as(u32, @bitCast(unit_cost_val));
        rt.r[0] = active_army;
        if (!abi.call(addArmyFunds, 0x08026601)) return;
        abi.fetches(3);
        r6 = 0xA;
    }

    abi.fetches(34);
    const hp7_new: u8 = @truncate((r6 *% 10) & 0x7F);
    abi.write8(active_ptr +% 4, (mem.readU8(active_ptr +% 4) & 0x80) | hp7_new);
    abi.write8(active_ptr +% 5, (mem.readU8(target_ptr +% 5) & 0xF8) | (mem.readU8(active_ptr +% 5) & 0x07));
    const a6 = mem.readU8(active_ptr +% 6);
    const t6 = mem.readU8(target_ptr +% 6);
    if ((a6 >> 7) < (t6 >> 7)) {
        abi.fetches(8);
        abi.write8(active_ptr +% 6, (a6 & 0x7F) | ((t6 >> 7) << 7));
    }

    abi.fetches(20);
    const a_hw = mem.readU16(active_ptr +% 4);
    const t_hw = mem.readU16(target_ptr +% 4);
    const unit_type = mem.readU8(active_ptr);
    const max_ammo = mem.readU8(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.max_ammo_off);
    const ammo_sum = ((a_hw >> 7) & 0xF) +% ((t_hw >> 7) & 0xF);
    const merged_ammo: u32 = if (ammo_sum <= max_ammo) (ammo_sum & 0xF) else (max_ammo & 0xF);
    abi.write16(active_ptr +% 4, @truncate((@as(u32, a_hw) & 0xFFFF_F87F) | (merged_ammo << 7)));

    abi.fetches(12);
    const skip_fuel = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off);
    const fuel_rule = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off);
    if (skip_fuel == 0) abi.fetches(5);
    if (skip_fuel == 0 and fuel_rule == 0) {
        abi.fetches(8);
        rt.r[0] = active_ptr;
        rt.r[1] = mem.readU8(types.addr.move_fuel_cost);
        if (!abi.call(consumeUnitFuel, 0x080266B1)) return;
        abi.fetches(3);
        abi.write8(types.addr.move_fuel_cost, 0);
    }

    abi.fetches(21);
    const a6_cur = mem.readU8(active_ptr +% 6);
    const t6_cur = mem.readU8(target_ptr +% 6);
    const fuel_sum = (a6_cur & 0x7F) +% (t6_cur & 0x7F);
    const max_fuel = mem.readU8(types.UnitStats.entryAddr(mem.readU8(active_ptr)) +% types.UnitStats.max_fuel_off);
    const merged_fuel: u32 = if (fuel_sum <= max_fuel) (fuel_sum & 0x7F) else (max_fuel & 0x7F);
    abi.write8(active_ptr +% 6, (a6_cur & 0x80) | @as(u8, @truncate(merged_fuel)));
    abi.fetches(16);
    abi.write8(target_ptr, 0);
    if (!abi.call(commitUnitMoveOrigin, 0x08026713)) return;

    abi.fetches(10);
    rt.r[3] = saved_r8;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// OR `army_enemy_bit_table[other]` into `entity[army].team_bit` for every hostile active army (`0x08025000`).
pub fn rebuildArmyEnemyMasksNative() void {
    const base = mem.entityTableBase();
    for (1..5) |a| {
        const ea = mem.entitySlotAddr(base, a);
        if (mem.readU8(ea +% @offsetOf(types.UnitEntity, "controller_type")) == 0) continue;
        const team_a = mem.readU8(ea +% @offsetOf(types.UnitEntity, "team_id"));
        for (1..5) |b| {
            if (b == a) continue;
            const eb = mem.entitySlotAddr(base, b);
            if (mem.readU8(eb +% @offsetOf(types.UnitEntity, "team_id")) != team_a) {
                const bit = mem.readU8(types.addr.army_enemy_bit_table +% @as(u32, @intCast(b)));
                const cur = mem.readU8(ea +% @offsetOf(types.UnitEntity, "team_bit"));
                mem.writeU8(ea +% @offsetOf(types.UnitEntity, "team_bit"), cur | bit);
            }
        }
    }
}

/// Populate `team_bit` enemy masks for all active armies (`0x08025000`).
pub fn rebuildArmyEnemyMasks() callconv(.c) void {
    if (!abi.enter(0x08025000)) return;
    if (comptime hal.config.is_native) {
        rebuildArmyEnemyMasksNative();
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r8 = rt.r[8];
    var a: u32 = 1;
    while (a <= 4) : (a += 1) {
        abi.fetches(11);
        const base = mem.entityTableBase();
        const ea = mem.entitySlotAddr(base, a);
        const ctrl = mem.readU8(ea +% @offsetOf(types.UnitEntity, "controller_type"));
        rt.r[7] = a +% 1;
        if (ctrl == 0) {
            abi.fetches(6);
        } else {
            abi.fetches(8);
            var b: u32 = 1;
            while (b <= 4) : (b += 1) {
                abi.fetches(4);
                if (b != a) {
                    abi.fetches(17);
                    const b2 = mem.entityTableBase();
                    const ea2 = mem.entitySlotAddr(b2, a);
                    const eb2 = mem.entitySlotAddr(b2, b);
                    const ta = mem.readU8(ea2 +% @offsetOf(types.UnitEntity, "team_id"));
                    const tb = mem.readU8(eb2 +% @offsetOf(types.UnitEntity, "team_id"));
                    rt.r[1] = b2;
                    rt.r[2] = ta;
                    rt.r[3] = ea2;
                    if (ta != tb) {
                        abi.fetches(11);
                        const bit = mem.readU8(types.addr.army_enemy_bit_table +% b);
                        const cur = mem.readU8(ea2 +% @offsetOf(types.UnitEntity, "team_bit"));
                        abi.write8(ea2 +% @offsetOf(types.UnitEntity, "team_bit"), cur | bit);
                    }
                }
                abi.fetches(7);
            }
            abi.fetches(6);
        }
    }
    abi.fetches(7);
    rt.r[3] = saved_r8;
    rt.r[8] = saved_r8;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Reset all 5 `UnitEntity` slots (`0..4`) to clean initial values and seed `ally_mask` bits (`0x08025080`).
pub fn resetAllArmyEntitiesNative() void {
    const base = mem.entityTableBase();
    for (0..5) |slot| {
        const ea = mem.entitySlotAddr(base, slot);
        mem.writeU32(ea +% @offsetOf(types.UnitEntity, "gold"), 0);
        mem.writeU8(ea +% @offsetOf(types.UnitEntity, "army_id"), 0);
        mem.writeU32(ea +% @offsetOf(types.UnitEntity, "total_spent"), 0);
        mem.writeU8(ea +% 0x11, 0);
        mem.writeU8(ea +% types.UnitEntity.flag12_off, 0);
        mem.writeU16(ea +% types.UnitEntity.defeated_flag_off, 0);
        mem.writeU8(ea +% @offsetOf(types.UnitEntity, "controller_type"), 0);
        mem.writeU16(ea +% @offsetOf(types.UnitEntity, "kill_count"), 0);
        mem.writeU16(ea +% @offsetOf(types.UnitEntity, "max_kill_count"), 0);
        mem.writeU32(ea +% @offsetOf(types.UnitEntity, "funds"), 0);
        mem.writeU8(ea +% @offsetOf(types.UnitEntity, "counter25"), 0);
        mem.writeU8(ea +% @offsetOf(types.UnitEntity, "active_flag"), 0);
        mem.writeU8(ea +% types.UnitEntity.co_power_used_off, 0);
        mem.writeU8(ea +% 0x2D, 0);
        mem.writeU8(ea +% @offsetOf(types.UnitEntity, "team_id"), @intCast(slot));
        mem.writeU16(ea +% types.UnitEntity.total_score_off, 0);
        mem.writeU16(ea +% types.UnitEntity.bonus_score_off, 0);
        mem.writeU8(ea +% 0x10, 0);
        for (0..25) |i| {
            mem.writeU8(ea +% types.UnitEntity.units_built_base_off +% @as(u32, @intCast(i)), 0);
            mem.writeU8(ea +% types.UnitEntity.units_lost_base_off +% @as(u32, @intCast(i)), 0);
        }
    }
    const ally_off = @offsetOf(types.UnitEntity, "ally_mask");
    mem.writeU8(mem.entitySlotAddr(base, 1) +% ally_off, 1);
    mem.writeU8(mem.entitySlotAddr(base, 2) +% ally_off, 2);
    mem.writeU8(mem.entitySlotAddr(base, 3) +% ally_off, 4);
    mem.writeU8(mem.entitySlotAddr(base, 4) +% ally_off, 8);
}

/// Clear all 5 army entity slots and assign default single-army ally masks (`0x08025080`).
pub fn resetAllArmyEntities() callconv(.c) void {
    if (!abi.enter(0x08025080)) return;
    if (comptime hal.config.is_native) {
        resetAllArmyEntitiesNative();
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    var slot: u32 = 0;
    while (slot <= 4) : (slot += 1) {
        abi.fetches(48);
        const ea = mem.entitySlotAddr(mem.entityTableBase(), slot);
        abi.write32(ea +% @offsetOf(types.UnitEntity, "gold"), 0);
        abi.write8(ea +% @offsetOf(types.UnitEntity, "army_id"), 0);
        abi.write32(mem.entitySlotAddr(mem.entityTableBase(), slot) +% @offsetOf(types.UnitEntity, "total_spent"), 0);
        abi.write8(ea +% 0x11, 0);
        abi.write8(mem.entitySlotAddr(mem.entityTableBase(), slot) +% types.UnitEntity.flag12_off, 0);
        const ea4 = mem.entitySlotAddr(mem.entityTableBase(), slot);
        abi.write16(ea4 +% types.UnitEntity.defeated_flag_off, 0);
        abi.write8(ea4 +% @offsetOf(types.UnitEntity, "controller_type"), 0);
        const ea5 = mem.entitySlotAddr(mem.entityTableBase(), slot);
        abi.write16(ea5 +% @offsetOf(types.UnitEntity, "kill_count"), 0);
        abi.write16(ea5 +% @offsetOf(types.UnitEntity, "max_kill_count"), 0);
        abi.write32(ea5 +% @offsetOf(types.UnitEntity, "funds"), 0);
        abi.write8(mem.entitySlotAddr(mem.entityTableBase(), slot) +% @offsetOf(types.UnitEntity, "counter25"), 0);
        abi.write8(mem.entitySlotAddr(mem.entityTableBase(), slot) +% @offsetOf(types.UnitEntity, "active_flag"), 0);
        abi.write8(mem.entitySlotAddr(mem.entityTableBase(), slot) +% types.UnitEntity.co_power_used_off, 0);
        abi.write8(mem.entitySlotAddr(mem.entityTableBase(), slot) +% 0x2D, 0);
        abi.write8(mem.entitySlotAddr(mem.entityTableBase(), slot) +% @offsetOf(types.UnitEntity, "team_id"), @truncate(slot));
        const ea6 = mem.entitySlotAddr(mem.entityTableBase(), slot);
        abi.write16(ea6 +% types.UnitEntity.total_score_off, 0);
        abi.write16(ea6 +% types.UnitEntity.bonus_score_off, 0);
        abi.write8(ea6 +% 0x10, 0);
        var i: u32 = 0;
        while (i <= 24) : (i += 1) {
            abi.fetches(15);
            abi.write8(mem.entitySlotAddr(mem.entityTableBase(), slot) +% types.UnitEntity.units_built_base_off +% i, 0);
            abi.write8(mem.entitySlotAddr(mem.entityTableBase(), slot) +% types.UnitEntity.units_lost_base_off +% i, 0);
        }
        abi.fetches(4);
    }
    abi.fetches(23);
    const ally_off = @offsetOf(types.UnitEntity, "ally_mask");
    const tbl1 = mem.entityTableBase();
    abi.write8(mem.entitySlotAddr(tbl1, 1) +% ally_off, 1);
    abi.write8(mem.entitySlotAddr(mem.entityTableBase(), 2) +% ally_off, 2);
    abi.write8(mem.entitySlotAddr(mem.entityTableBase(), 3) +% ally_off, 4);
    const last_base = mem.entityTableBase();
    const last_addr = mem.entitySlotAddr(last_base, 4) +% ally_off;
    abi.write8(last_addr, 8);
    rt.r[1] = last_addr;
    rt.r[2] = 0x1C7;
    rt.r[3] = 0;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Return `1` if any active army (`1..4`) has bit `0x40` set in `entity[slot][+0x12]` (`0x08025508`).
pub fn hasAnyHumanArmyWithFlag40Native() u8 {
    const base = mem.entityTableBase();
    for (1..5) |slot| {
        const ea = mem.entitySlotAddr(base, slot);
        if (mem.readU8(ea +% @offsetOf(types.UnitEntity, "controller_type")) == 0) continue;
        if ((mem.readU8(ea +% types.UnitEntity.flag12_off) & 0x40) != 0) return 1;
    }
    return 0;
}

/// Return `1` in `r0` if any active army (`1..4`) has `flag12_off & 0x40` set (`0x08025508`).
pub fn hasAnyHumanArmyWithFlag40() callconv(.c) void {
    if (!abi.enter(0x08025508)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = hasAnyHumanArmyWithFlag40Native();
        abi.retLr();
        return;
    }
    abi.fetches(9);
    abi.pushLr();
    abi.pushReg(4);
    var ptr = mem.entitySlotAddr(mem.entityTableBase(), 1) +% types.UnitEntity.flag12_off;
    var res: u32 = 0;
    var slot: u32 = 1;
    while (slot <= 4) : (slot += 1) {
        abi.fetches(5);
        const ctrl = mem.readU8(ptr +% 0x9);
        if (ctrl != 0) {
            abi.fetches(7);
            const f12 = mem.readU8(ptr);
            if ((f12 & 0x40) != 0) {
                abi.fetches(4);
                res = 1;
                break;
            }
        }
        abi.fetches(6);
        ptr +%= @as(u32, types.entity_stride);
    }
    if (res == 0) abi.fetches(3);
    rt.r[1] = ptr;
    rt.r[2] = slot;
    rt.r[3] = 0x40;
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturnR1();
}

/// No-op unit hook (`0x08024124`).
pub fn noopUnitHookNative() void {}

/// No-op unit hook (`0x08024124`).
pub fn noopUnitHook() callconv(.c) void {
    if (!abi.enter(0x08024124)) return;
    if (comptime hal.config.is_native) {
        noopUnitHookNative();
        abi.retLr();
        return;
    }
    abi.fetches(3);
    rt.recompReturn(rt.r[14]);
}

/// Apply movement side-effects and consume active unit movement fuel if `battle_ui_state[+0xD] != 0` (`0x080241B0`).
pub fn consumeActiveUnitMoveFuelNative() void {
    _ = callAbiPreservingLr(low_peel_4.func_08036720, 0x080241B7);
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off) != 0) {
        consumeUnitFuelNative(mem.readU32(types.addr.active_unit_ptr), mem.readU8(types.addr.move_fuel_cost));
    }
}

/// Consume active unit movement fuel after movement commit (`0x080241B0`).
pub fn consumeActiveUnitMoveFuel() callconv(.c) void {
    if (!abi.enter(0x080241B0)) return;
    if (comptime hal.config.is_native) {
        consumeActiveUnitMoveFuelNative();
        abi.retLr();
        return;
    }
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(low_peel_4.func_08036720, 0x080241B7)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x080241D0);
    rt.r[0] = abi.read8(rt.r[0] +% 0xD);
    rt.cpuSub(null, rt.r[0], 0x0, true);
    if (rt.CPU_Z) {
        abi.fetches(4);
        abi.popReturn();
        return;
    }
    abi.fetches(8);
    rt.r[0] = abi.read32(0x080241D4);
    rt.r[0] = abi.read32(rt.r[0] +% 0x0);
    rt.r[1] = abi.read32(0x080241D8);
    rt.r[1] = abi.read8(rt.r[1] +% 0x0);
    if (!abi.call(consumeUnitFuel, 0x080241CB)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Create unit `(unit_type)` at `(x, y)` and refresh map fog/display on success (`0x080242B8`).
pub fn spawnUnitAndRefreshMapNative(x: i16, y: i16, unit_type: i16) u8 {
    if (createAndRegisterUnitNative(@bitCast(x), @bitCast(y), unit_type) == 0) return 0;
    map.refreshMapFogAndDisplayNative();
    return 1;
}

/// Spawn unit `(i16(r0), i16(r1), i16(r2))` and refresh map fog/display, returning `0` or `1` in `r0` (`0x080242B8`).
pub fn spawnUnitAndRefreshMap() callconv(.c) void {
    if (!abi.enter(0x080242B8)) return;
    if (comptime hal.config.is_native) {
        const res = spawnUnitAndRefreshMapNative(
            @truncate(@as(i32, @bitCast(rt.r[0]))),
            @truncate(@as(i32, @bitCast(rt.r[1]))),
            @truncate(@as(i32, @bitCast(rt.r[2]))),
        );
        rt.r[0] = res;
        abi.retLr();
        return;
    }
    abi.fetches(11);
    abi.pushLr();
    rt.r[0] = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    rt.updateNz(rt.r[0]);
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(rt.r[1])));
    rt.updateNz(rt.r[1]);
    rt.r[2] = @bitCast(abi.signExtend16(@truncate(rt.r[2])));
    rt.updateNz(rt.r[2]);
    if (!abi.call(createAndRegisterUnit, 0x080242CB)) return;
    abi.fetches(4);
    rt.cpuSub(null, rt.r[0], 0x0, true);
    if (rt.CPU_Z) {
        abi.fetches(3);
        abi.setRegNz(&rt.r[0], 0x0);
    } else {
        abi.fetches(4);
        if (!abi.call(map.refreshMapFogAndDisplay, 0x080242D3)) return;
        abi.fetches(4);
        abi.setRegNz(&rt.r[0], 0x1);
    }
    abi.fetches(4);
    abi.popReturnR1();
}

/// Copy `64` x `12`-byte unit records from `src_ptr` into `unit_list + (army_slot - 1) * 0x300` (`0x08024774`).
pub fn copyArmyUnitSliceNative(src_ptr: u32, army_slot: u32) void {
    const dst_base = mem.unitListBase() +% (army_slot -% 1) *% 0x300;
    var i: u32 = 0;
    while (i < 64) : (i += 1) {
        const off = i *% @as(u32, types.unit_record_stride);
        mem.writeU32(dst_base +% off, mem.readU32(src_ptr +% off));
        mem.writeU32(dst_base +% off +% 4, mem.readU32(src_ptr +% off +% 4));
        mem.writeU32(dst_base +% off +% 8, mem.readU32(src_ptr +% off +% 8));
    }
}

/// Copy `64` unit records from `r0` into `army_slot = r1` (`0x08024774`).
pub fn copyArmyUnitSlice() callconv(.c) void {
    if (!abi.enter(0x08024774)) return;
    if (comptime hal.config.is_native) {
        copyArmyUnitSliceNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(12);
    pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
    rt.r[2] = abi.read32(0x080247A0);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
    abi.setRegNz(&rt.r[0], rt.r[1] << 1);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    abi.setRegNz(&rt.r[0], rt.r[0] << 8);
    rt.r[1] = abi.read32(rt.r[2] +% 0x0);
    rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
    abi.setRegNz(&rt.r[4], 0x3F);
    while (true) {
        abi.fetches(11);
        rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
        rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
        ldmRegs(0, &.{ 5, 6, 7 });
        stmRegs(1, &.{ 5, 6, 7 });
        rt.cpuAdd(&rt.r[3], rt.r[3], 0xC, true);
        rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
        rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
        rt.cpuSub(null, rt.r[4], 0x0, true);
        if (!(rt.CPU_N == rt.CPU_V)) break;
    }
    abi.fetches(5);
    popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popReturn();
}

/// Pick a random CO ID from the `0xFF`-terminated `allowed_co_list_buf` (`0x080247A4`).
pub fn pickRandomAllowedCoIdNative() u8 {
    var count: u8 = 0;
    while (mem.readU8(types.addr.allowed_co_list_buf +% count) != 0xFF) {
        count +%= 1;
    }
    const rng = math.nextRngNative();
    const idx = math.modUnsigned32(rng, count);
    return mem.readU8(types.addr.allowed_co_list_buf +% idx);
}

/// Return a randomly selected allowed CO ID in `r0` (`0x080247A4`).
pub fn pickRandomAllowedCoId() callconv(.c) void {
    if (!abi.enter(0x080247A4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = pickRandomAllowedCoIdNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(0x080247D8);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0xFF, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(math.func_08010A84, 0x080247C7)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.modUnsigned32Call(0x080247CD)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 1;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            popRegsSeq(&.{ 4, 5 });
            abi.popReturnR1();
        },
        else => unreachable,
    }
}

/// No-op army score hook (`0x08024B4C`).
pub fn noopArmyScoreHookNative() void {}

/// No-op army score hook (`0x08024B4C`).
pub fn noopArmyScoreHook() callconv(.c) void {
    if (!abi.enter(0x08024B4C)) return;
    if (comptime hal.config.is_native) {
        noopArmyScoreHookNative();
        abi.retLr();
        return;
    }
    abi.fetches(3);
    rt.recompReturn(rt.r[14]);
}

/// Initialize active army turn state, income, fog viewer masks, and cursor (`0x08024D9C`).
pub fn beginActiveArmyTurnStateNative() void {
    const active_slot = mem.readU16(types.addr.active_cursor_state);
    mem.writeU16(types.addr.active_army_owner_mask, active_slot << 5);
    mem.writeU16(types.addr.active_army_unit_base, (active_slot -% 1) << 6);
    mem.writeU16(types.addr.active_army_slot_4870, active_slot);
    mem.writeU16(types.addr.unit_active_count, 0);

    const entity_addr = mem.entitySlotAddr(mem.entityTableBase(), active_slot);
    mem.writeU16(entity_addr +% @offsetOf(types.UnitEntity, "kill_count"), 0);
    mem.writeU8(entity_addr +% types.UnitEntity.co_power_used_off, 0);

    map.updateArmyFogViewerMasksNative();
    map.grantActiveArmyTurnIncomeNative();

    rt.r[0] = mem.readU16(types.addr.active_cursor_state);
    _ = callAbiPreservingLr(low_peel_6.func_0801990C, 0x08024DE9);
    rt.r[0] = mem.readU16(types.addr.active_cursor_state);
    _ = callAbiPreservingLr(func_08019970, 0x08024DEF);

    if (mem.readU16(types.addr.day_counter) == 1) {
        const cur_slot = mem.readU16(types.addr.active_cursor_state);
        if (armyHasHqNative(@truncate(cur_slot))) {
            const ea = mem.entitySlotAddr(mem.entityTableBase(), mem.readU16(types.addr.active_cursor_state));
            map.setMapCursorTileAndPixelNative(
                mem.readU8(ea +% types.UnitEntity.hq_x_off),
                mem.readU8(ea +% types.UnitEntity.hq_y_off),
            );
        } else {
            const cam = mem.readCameraState();
            const cx: i32 = (@as(i32, cam.cam_px_x) + (if (cam.cam_px_x < 0) @as(i32, 0xF) else 0)) >> 4;
            const cy: i32 = (@as(i32, cam.cam_px_y) + (if (cam.cam_px_y < 0) @as(i32, 0xF) else 0)) >> 4;
            map.setMapCursorTileAndPixelNative(
                @truncate(@as(u32, @bitCast(cx + 7))),
                @truncate(@as(u32, @bitCast(cy + 4))),
            );
        }
        const save_slot = mem.readU16(types.addr.active_cursor_state);
        const save_ea = mem.entitySlotAddr(mem.entityTableBase(), save_slot);
        mem.writeU8(save_ea +% types.UnitEntity.saved_cursor_x_off, @truncate(mem.readU16(types.addr.cursor_tile_x)));
        mem.writeU8(save_ea +% types.UnitEntity.saved_cursor_y_off, @truncate(mem.readU16(types.addr.cursor_tile_y)));
    }

    const end_slot = mem.readU16(types.addr.active_cursor_state);
    const end_ea = mem.entitySlotAddr(mem.entityTableBase(), end_slot);
    map.setMapCursorTileAndPixelNative(
        mem.readU8(end_ea +% types.UnitEntity.saved_cursor_x_off),
        mem.readU8(end_ea +% types.UnitEntity.saved_cursor_y_off),
    );
}

/// Begin active army turn state and position map cursor (`0x08024D9C`).
pub fn beginActiveArmyTurnState() callconv(.c) void {
    if (!abi.enter(0x08024D9C)) return;
    if (comptime hal.config.is_native) {
        beginActiveArmyTurnStateNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(35);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[1] = abi.read32(0x08024E1C);
            rt.r[4] = abi.read32(0x08024E20);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 5);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08024E24);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08024E28);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08024E2C);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[6] = abi.read32(0x08024E30);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x68);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x16, @truncate(rt.r[1]));
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            if (!abi.call(map.updateArmyFogViewerMasks, 0x08024DDF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.grantActiveArmyTurnIncome, 0x08024DE3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            if (!abi.call(low_peel_6.func_0801990C, 0x08024DE9)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            if (!abi.call(func_08019970, 0x08024DEF)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08024E34);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 5;
            continue :blk 6;
        },
        5 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08024EAC);
            rt.r[0] = abi.read32(0x08024EB0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2C, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(map.setMapCursorTileAndPixel, 0x08024EA3)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(armyHasHq, 0x08024DFD)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            abi.popReturn();
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 10;
            continue :blk 9;
        },
        9 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x29, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2A, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(map.setMapCursorTileAndPixel, 0x08024E1B)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08024EA8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 13;
            continue :blk 12;
        },
        11 => {
            abi.fetches(3);
            continue :blk 14;
        },
        12 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x7, true);
            abi.setRegNz(&rt.r[3], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 16;
            continue :blk 15;
        },
        14 => {
            abi.fetches(22);
            rt.r[5] = abi.read32(0x08024EAC);
            rt.r[4] = abi.read32(0x08024EB0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x68);
            rt.r[2] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x08024EB4);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2B, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        15 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 4));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(map.setMapCursorTileAndPixel, 0x08024E5F)) return;
            continue :blk 14;
        },
        else => unreachable,
    }
}

/// Initialize all 4 army entity slots from `battle_ui_state`, rebuild enemy masks, and count initial units (`0x08024EE8`).
pub fn initAllArmyEntitiesAndCountsNative() void {
    _ = callAbiPreservingLr(map.func_08022800, 0x08024EEF);
    const active_count: u8 = @truncate(rt.r[0]);
    var rem: i16 = 4 - @as(i16, active_count);
    while (rem > 0) : (rem -= 1) {
        mem.writeU8(types.addr.army_alive_table +% @as(u32, @intCast(5 - rem)), 0);
    }

    const entity_base = mem.entityTableBase();
    const ui_base = types.addr.battle_ui_state;
    var slot: u32 = 1;
    while (slot <= 4) : (slot += 1) {
        const ea = mem.entitySlotAddr(entity_base, slot);
        mem.writeU8(ea +% @offsetOf(types.UnitEntity, "controller_type"), mem.readU8(ui_base +% types.BattleUiState.controllers_base_off +% slot));
        mem.writeU8(ea +% @offsetOf(types.UnitEntity, "army_id"), mem.readU8(ui_base +% types.BattleUiState.army_ids_base_off +% slot));
        mem.writeU8(ea +% types.UnitEntity.co_id_off, mem.readU8(ui_base +% types.BattleUiState.co_ids_base_off +% slot));
        mem.writeU8(ea +% types.UnitEntity.team_id_off, mem.readU8(ui_base +% types.BattleUiState.team_ids_base_off +% slot));
        mem.writeU8(ea +% types.UnitEntity.team_bit_off, 0);
    }

    if (mem.readU8(ui_base +% types.BattleUiState.co_enabled_off) == 0) {
        mem.writeU8(ui_base +% types.BattleUiState.co_powers_enabled_off, 0);
    }

    rebuildArmyEnemyMasksNative();

    const unit_list = mem.unitListBase();
    const ent_base2 = mem.entityTableBase();
    var idx: u32 = 1;
    while (idx <= 255) : (idx += 1) {
        const uptr = mem.unitRecordAddr(unit_list, idx);
        const utype = mem.readU8(uptr);
        if (utype == 0) continue;
        const army_slot: u32 = (idx >> 6) +% 1;
        const built_addr = mem.entitySlotAddr(ent_base2, army_slot) +% types.UnitEntity.units_built_base_off +% utype;
        mem.writeU8(built_addr, mem.readU8(built_addr) +% 1);
    }
}

/// Populate all army entities from `battle_ui_state` and count starting units (`0x08024EE8`).
pub fn initAllArmyEntitiesAndCounts() callconv(.c) void {
    if (!abi.enter(0x08024EE8)) return;
    if (comptime hal.config.is_native) {
        initAllArmyEntitiesAndCountsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            if (!abi.call(map.func_08022800, 0x08024EEF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(39);
            rt.r[2] = abi.read32(0x08024FF4);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x08024FF8);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x39, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x83, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xD0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3A, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x1B, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x9C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3B, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x1B, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xD0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x1B, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.r[12] = rt.r[5];
            abi.setRegNz(&rt.r[7], 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x42, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x5);
            rt.r[3] = abi.read32(0x08024FF0);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 5;
        },
        4 => {
            abi.fetches(37);
            abi.setRegNz(&rt.r[2], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x1A, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x1D, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x28, true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[7]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 4;
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 5;
            continue :blk 2;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 8;
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            abi.write8(rt.r[5] +% 0x7, @truncate(rt.r[0]));
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(rebuildArmyEnemyMasks, 0x08024FAF)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 10;
        },
        10 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[2], rt.r[1] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[2], 16));
            rt.r[0] = abi.read32(0x08024FFC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 12;
            continue :blk 11;
        },
        11 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 22));
            rt.r[0] = abi.read32(0x08024FF4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9E, true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 10;
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            abi.popReturn();
        },
        else => unreachable,
    }
}

/// Scan `reachability_rows` (`>= 0`) for attackable enemy units and append to `ai_attack_candidates_ptr` (`0x08025C70`).
pub fn collectAttackTargetsInRangeNative() i32 {
    const base_ptr = mem.readU32(types.addr.ai_attack_candidates_ptr);
    var out_ptr = base_ptr;
    const ws = mem.cameraStateAddr();
    const width: i32 = @intCast(mem.readU16(ws));
    const height: i32 = @intCast(mem.readU16(ws +% 2));
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            if (mem.readReachability(@intCast(x), @intCast(y)) < 0) continue;
            const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
            const target_idx = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
            if (target_idx == 0) continue;
            const selected_idx: i16 = @intCast(mem.readU8(types.addr.selected_unit_idx));
            if (areUnitsSameTeamNative(selected_idx, @intCast(target_idx))) continue;
            battle.simulateCombatNative(selected_idx, @intCast(target_idx), types.addr.unit_move_target);
            if (mem.readI16(types.addr.battle_ctx_attacker +% 0x18) == 0) continue;
            mem.writeU16(out_ptr, target_idx);
            out_ptr +%= 8;
        }
    }
    mem.writeU16(out_ptr, 0);
    return @as(i32, @bitCast(out_ptr -% base_ptr)) >> 3;
}

/// Collect attackable enemy units within reachable range into `ai_attack_candidates_ptr`, returning count in `r0` (`0x08025C70`).
pub fn collectAttackTargetsInRange() callconv(.c) void {
    if (!abi.enter(0x08025C70)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(collectAttackTargetsInRangeNative());
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[0] = abi.read32(0x08025C84);
            rt.r[7] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08025D40);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 3;
            continue :blk 2;
        },
        2 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08025D44);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            abi.popReturnR1();
        },
        3 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[1] +%= rt.r[8];
            rt.r[10] = rt.r[1];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 5;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08025D2C);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[9] = rt.r[0];
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            rt.r[8] = rt.r[10];
            continue :blk 1;
        },
        6 => {
            abi.fetches(10);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 8;
            continue :blk 7;
        },
        7 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.r[3] = abi.read32(0x08025D30);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 9;
        },
        8 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.r[3] = abi.read32(0x08025D40);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 6;
            continue :blk 5;
        },
        9 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(0x08025D34);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(areUnitsSameTeam, 0x08025CD9)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x08025D38);
            if (!abi.call(battle.func_08023888, 0x08025CEB)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08025D3C);
            abi.setRegNz(&rt.r[1], 0x18);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x8, true);
            continue :blk 8;
        },
        else => unreachable,
    }
}

/// Scan `reachability_rows` (`>= 0`) for fog-hidden tiles (`fog_visibility_layer[0] == 0`), appending `(0, x, y)` to `ai_attack_candidates_ptr` (`0x08025D48`).
pub fn collectFogHiddenTargetsInRangeNative() i32 {
    const base_ptr = mem.readU32(types.addr.ai_attack_candidates_ptr);
    var out_ptr = base_ptr;
    const ws = mem.cameraStateAddr();
    const width: i32 = @intCast(mem.readU16(ws));
    const height: i32 = @intCast(mem.readU16(ws +% 2));
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            if (mem.readReachability(@intCast(x), @intCast(y)) < 0) continue;
            const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
            if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_visibility_layer_off, cell)) != 0) continue;
            mem.writeU16(out_ptr, 0);
            mem.writeU16(out_ptr +% 4, @truncate(@as(u32, @bitCast(x))));
            mem.writeU16(out_ptr +% 6, @truncate(@as(u32, @bitCast(y))));
            out_ptr +%= 8;
        }
    }
    mem.writeU16(out_ptr, 0);
    return @as(i32, @bitCast(out_ptr -% base_ptr)) >> 3;
}

/// Collect fog-hidden reachable tiles into `ai_attack_candidates_ptr`, returning count in `r0` (`0x08025D48`).
pub fn collectFogHiddenTargetsInRange() callconv(.c) void {
    if (!abi.enter(0x08025D48)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(collectFogHiddenTargetsInRangeNative());
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[1] = abi.read32(0x08025DE8);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(0x08025DEC);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[7] = abi.read32(0x08025DE8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            abi.popReturnR1();
        },
        2 => {
            abi.fetches(4);
            rt.r[8] = rt.r[9];
            rt.r[10] = rt.r[9];
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x1, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 5;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.r[1] = abi.read32(0x08025DF0);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], rt.r[4] << 1);
            rt.r[12] = rt.r[10];
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(rt.r[13] +% 0x0);
            rt.r[3] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 3;
            continue :blk 1;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 8;
            continue :blk 7;
        },
        7 => {
            abi.fetches(15);
            rt.r[7] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[7] = abi.read32(0x08025DF4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[7] = abi.read32(0x08025DF8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 8;
            continue :blk 9;
        },
        8 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 6;
            continue :blk 5;
        },
        9 => {
            abi.fetches(6);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[3]));
            abi.write16(rt.r[2] +% 0x6, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            continue :blk 8;
        },
        else => unreachable,
    }
}

/// If active unit is Infantry/Mech, scan `reachability_rows` for capturable tiles into `ai_node_list_ptr` (`0x08025DFC`).
pub fn collectCaptureTargetsInRangeNative() i32 {
    var out_ptr = mem.readU32(types.addr.ai_node_list_ptr);
    const active_ptr = mem.readU32(types.addr.active_unit_ptr);
    const utype = mem.readU8(active_ptr);
    if (utype -% 1 > 1) return 0;

    var count: i32 = 0;
    const ws = mem.cameraStateAddr();
    const width: i32 = @intCast(mem.readU16(ws));
    const height: i32 = @intCast(mem.readU16(ws +% 2));
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            const reach = mem.readReachability(@intCast(x), @intCast(y));
            if (reach < 0) continue;
            if (map.canActiveUnitCaptureTileNative(@intCast(x), @intCast(y)) != 1) continue;
            count += 1;
            mem.writeU8(out_ptr, @truncate(@as(u32, @bitCast(x))));
            mem.writeU8(out_ptr +% 1, @truncate(@as(u32, @bitCast(y))));
            mem.writeI16(out_ptr +% 2, reach);
            out_ptr +%= 4;
        }
    }
    mem.writeU16(out_ptr +% 2, 0xFFFF);
    return count;
}

/// Collect capturable reachable tiles into `ai_node_list_ptr`, returning count in `r0` (`0x08025DFC`).
pub fn collectCaptureTargetsInRange() callconv(.c) void {
    if (!abi.enter(0x08025DFC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(collectCaptureTargetsInRangeNative());
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(0x08025E20);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08025E24);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[1] = abi.read32(0x08025EB8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[9] = rt.r[1];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 3;
            continue :blk 4;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08025EC0);
            abi.write16(rt.r[5] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x1, true);
            rt.r[8] = rt.r[1];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 7;
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            abi.popReturnR1();
        },
        6 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08025EBC);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(0x08025EB8);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[2], rt.r[7] << 16);
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            rt.r[7] = rt.r[8];
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 4;
            continue :blk 3;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 10;
            continue :blk 9;
        },
        9 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            if (!abi.call(map.canActiveUnitCaptureTile, 0x08025E6D)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(0x08025EB8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 8;
            continue :blk 7;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 10;
            continue :blk 12;
        },
        12 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[4]));
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[7]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.write16(rt.r[5] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x4, true);
            continue :blk 10;
        },
        else => unreachable,
    }
}

/// Scan `reachability_rows` (`>= 0`) for loadable friendly transports, appending to `ai_attack_candidates_ptr` (`0x08025EC4`).
pub fn collectLoadableTransportsInRangeNative() i32 {
    const base_ptr = mem.readU32(types.addr.ai_attack_candidates_ptr);
    var out_ptr = base_ptr;
    const ws = mem.cameraStateAddr();
    const width: i32 = @intCast(mem.readU16(ws));
    const height: i32 = @intCast(mem.readU16(ws +% 2));
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            if (mem.readReachability(@intCast(x), @intCast(y)) < 0) continue;
            const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
            const target_idx = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
            if (target_idx == 0) continue;
            if (!canUnitLoadUnitNative(target_idx, mem.readU8(types.addr.selected_unit_idx))) continue;
            mem.writeU16(out_ptr, target_idx);
            out_ptr +%= 8;
        }
    }
    mem.writeU16(out_ptr, 0);
    return @as(i32, @bitCast(out_ptr -% base_ptr)) >> 3;
}

/// Collect loadable transport units within reachable range into `ai_attack_candidates_ptr`, returning count in `r0` (`0x08025EC4`).
pub fn collectLoadableTransportsInRange() callconv(.c) void {
    if (!abi.enter(0x08025EC4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(collectLoadableTransportsInRangeNative());
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[0] = abi.read32(0x08025EDC);
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[2] = abi.read32(0x08025EE0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[10] = rt.r[2];
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 3;
            continue :blk 2;
        },
        2 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08025F7C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            abi.popReturnR1();
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x1, true);
            rt.r[9] = rt.r[1];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 5;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08025F6C);
            rt.r[10] = rt.r[2];
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[8] = rt.r[0];
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[7] = rt.r[9];
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            continue :blk 1;
        },
        6 => {
            abi.fetches(10);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 8;
            continue :blk 7;
        },
        7 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[3] = abi.read32(0x08025F70);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 9;
        },
        8 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[3] = abi.read32(0x08025F78);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 6;
            continue :blk 5;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08025F74);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(canUnitLoadUnit, 0x08025F31)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x8, true);
            continue :blk 8;
        },
        else => unreachable,
    }
}

/// Scan `reachability_rows` (`>= 0`) for tiles passing `canSupplyUnitAtTileNative`, appending to `ai_attack_candidates_ptr` (`0x08025F80`).
pub fn collectSupplyTargetsInRangeNative() i32 {
    const base_ptr = mem.readU32(types.addr.ai_attack_candidates_ptr);
    var out_ptr = base_ptr;
    const ws = mem.cameraStateAddr();
    const width: i32 = @intCast(mem.readU16(ws));
    const height: i32 = @intCast(mem.readU16(ws +% 2));
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            if (mem.readReachability(@intCast(x), @intCast(y)) < 0) continue;
            if (!canSupplyUnitAtTileNative(@intCast(x), @intCast(y))) continue;
            mem.writeU16(out_ptr, 0);
            out_ptr +%= 8;
        }
    }
    mem.writeU16(out_ptr, 0);
    return @as(i32, @bitCast(out_ptr -% base_ptr)) >> 3;
}

/// Collect suppliable reachable tiles into `ai_attack_candidates_ptr`, returning count in `r0` (`0x08025F80`).
pub fn collectSupplyTargetsInRange() callconv(.c) void {
    if (!abi.enter(0x08025F80)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(collectSupplyTargetsInRangeNative());
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[0] = abi.read32(0x08025F98);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = abi.read32(0x08025F9C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 3;
            continue :blk 2;
        },
        2 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0802601C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            abi.popReturnR1();
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x1, true);
            rt.r[8] = rt.r[1];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 5;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08026014);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[7], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(0x08026018);
            abi.setRegNz(&rt.r[6], rt.r[2] << 16);
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 1;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 8;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            if (!abi.call(canSupplyUnitAtTile, 0x08025FD3)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(0x08026018);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 6;
            continue :blk 5;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            rt.r[0] = rt.r[9];
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x8, true);
            continue :blk 8;
        },
        else => unreachable,
    }
}

/// Commit active unit position, fuel, acted/hidden status flags, and refresh map/UI (`0x08026060`).
pub fn commitActiveUnitWaitActionNative() void {
    clearUnitMovedFlagsNative();
    _ = callAbiPreservingLr(low_peel_1.func_08016934, 0x0802606B);
    const active_ptr = mem.readU32(types.addr.active_unit_ptr);
    mem.writeU8(active_ptr +% @offsetOf(types.UnitRecord, "tile_x"), @truncate(mem.readU16(types.addr.unit_move_target)));
    mem.writeU8(active_ptr +% @offsetOf(types.UnitRecord, "tile_y"), @truncate(mem.readU16(types.addr.unit_move_target +% 2)));
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off) == 0) {
        consumeUnitFuelNative(active_ptr, mem.readU8(types.addr.move_fuel_cost));
    }
    _ = callAbiPreservingLr(low_peel_8.func_080367F0, 0x08026091);

    const active_ptr2 = mem.readU32(types.addr.active_unit_ptr);
    const st = mem.readU8(active_ptr2 +% @offsetOf(types.UnitRecord, "status")) | types.UnitRecord.status_acted_mask;
    mem.writeU8(active_ptr2 +% @offsetOf(types.UnitRecord, "status"), st);
    if ((st & types.UnitRecord.status_carried_mask) != 0) {
        mem.writeU8(active_ptr2 +% @offsetOf(types.UnitRecord, "status"), st | types.UnitRecord.status_hidden_mask);
    }
    map.refreshMapFogAndDisplayNative();
    _ = callAbiPreservingLr(low_peel_3.func_08018CC8, 0x080260B5);
}

/// Commit active unit wait action (`0x08026060`).
pub fn commitActiveUnitWaitAction() callconv(.c) void {
    if (!abi.enter(0x08026060)) return;
    if (comptime hal.config.is_native) {
        commitActiveUnitWaitActionNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            pushRegs(&.{ 4, 14 });
            if (!abi.call(clearUnitMovedFlags, 0x08026067)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08016934, 0x0802606B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x080260BC);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x080260C0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            abi.write8(rt.r[1] +% 0x3, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080260C4);
            rt.r[0] = abi.read8(rt.r[0] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 3;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(low_peel_8.func_080367F0, 0x08026091)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x080260C8);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(consumeUnitFuel, 0x0802608D)) return;
            continue :blk 3;
        },
        5 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[2] = abi.read8(rt.r[0] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(map.refreshMapFogAndDisplay, 0x080260B1)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08018CC8, 0x080260B5)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            abi.popReturn();
        },
        else => unreachable,
    }
}

/// Commit active unit position and acted/hidden status flags without fuel/map refresh (`0x080260CC`).
pub fn commitActiveUnitPostMoveFlagsNative() void {
    clearUnitMovedFlagsNative();
    _ = callAbiPreservingLr(low_peel_1.func_08016934, 0x080260D7);
    const active_ptr = mem.readU32(types.addr.active_unit_ptr);
    mem.writeU8(active_ptr +% @offsetOf(types.UnitRecord, "tile_x"), @truncate(mem.readU16(types.addr.unit_move_target)));
    mem.writeU8(active_ptr +% @offsetOf(types.UnitRecord, "tile_y"), @truncate(mem.readU16(types.addr.unit_move_target +% 2)));
    _ = callAbiPreservingLr(low_peel_8.func_080367F0, 0x080260EB);

    const active_ptr2 = mem.readU32(types.addr.active_unit_ptr);
    const st = mem.readU8(active_ptr2 +% @offsetOf(types.UnitRecord, "status")) | types.UnitRecord.status_acted_mask;
    mem.writeU8(active_ptr2 +% @offsetOf(types.UnitRecord, "status"), st);
    if ((st & types.UnitRecord.status_carried_mask) != 0) {
        mem.writeU8(active_ptr2 +% @offsetOf(types.UnitRecord, "status"), st | types.UnitRecord.status_hidden_mask);
    }
}

/// Commit active unit post-move flags (`0x080260CC`).
pub fn commitActiveUnitPostMoveFlags() callconv(.c) void {
    if (!abi.enter(0x080260CC)) return;
    if (comptime hal.config.is_native) {
        commitActiveUnitPostMoveFlagsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            pushRegs(&.{ 4, 5, 14 });
            if (!abi.call(clearUnitMovedFlags, 0x080260D3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08016934, 0x080260D7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x08026110);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x08026114);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            abi.write8(rt.r[1] +% 0x3, @truncate(rt.r[0]));
            if (!abi.call(low_peel_8.func_080367F0, 0x080260EB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            abi.popReturn();
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1, @truncate(rt.r[0]));
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Load `selected_unit_idx` into the transport at `unit_move_target`, updating flags and playing foot SFX (`0x08026374`).
pub fn commitActiveUnitLoadActionNative() void {
    const ws = mem.cameraStateAddr();
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty))) +% tx;
    const transport_idx = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
    const transport_ptr = mem.unitRecordAddr(mem.unitListBase(), transport_idx);

    clearUnitMovedFlagsNative();

    const selected_idx = mem.readU8(types.addr.selected_unit_idx);
    if (mem.readU8(transport_ptr +% @offsetOf(types.UnitRecord, "cargo_a")) == 0) {
        mem.writeU8(transport_ptr +% @offsetOf(types.UnitRecord, "cargo_a"), selected_idx);
    } else {
        mem.writeU8(transport_ptr +% @offsetOf(types.UnitRecord, "cargo_b"), selected_idx);
    }

    const active_ptr = mem.readU32(types.addr.active_unit_ptr);
    mem.writeU8(active_ptr +% @offsetOf(types.UnitRecord, "status"), mem.readU8(active_ptr +% @offsetOf(types.UnitRecord, "status")) | types.UnitRecord.status_carried_mask);
    mem.writeU8(transport_ptr +% @offsetOf(types.UnitRecord, "status"), mem.readU8(transport_ptr +% @offsetOf(types.UnitRecord, "status")) | 0x10);

    const active_type = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
    if (active_type == 1 or active_type == 2) {
        rt.r[0] = 0x4F;
        _ = callAbiPreservingLr(sound.func_0803D880, 0x080263F1);
    }
}

/// Commit active unit load action (`0x08026374`).
pub fn commitActiveUnitLoadAction() callconv(.c) void {
    if (!abi.enter(0x08026374)) return;
    if (comptime hal.config.is_native) {
        commitActiveUnitLoadActionNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x080263B0);
            rt.r[0] = abi.read32(0x080263B4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x080263B8);
            rt.r[0] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[5] = abi.read32(0x080263BC);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            if (!abi.call(clearUnitMovedFlags, 0x080263A3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x7);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080263F8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[4] +% 0x7, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080263C0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[4] +% 0x8, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x080263FC);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[5] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[5]);
            abi.write8(rt.r[4] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 6;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 6;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            abi.popReturn();
        },
        7 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x4F, 0x080263F1)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
}

/// Step random weather, store RNG seed, save cursor if `skip_fuel == 0`, set `turn_phase = 1`, and reset active units (`0x08026750`).
pub fn advanceTurnWeatherAndResetUnitsNative() void {
    const next_weather = turn.stepRandomWeatherNative();
    const ui_base = types.addr.battle_ui_state;
    mem.writeU8(ui_base +% types.BattleUiState.pending_weather_off, next_weather);
    mem.writeU32(types.addr.action_cmd_packet_buf +% 8, mem.readU32(types.addr.rng_seed));
    if (mem.readU8(ui_base +% types.BattleUiState.skip_fuel_off) == 0) {
        const slot = mem.readU16(types.addr.active_cursor_state);
        const ea = mem.entitySlotAddr(mem.entityTableBase(), slot);
        mem.writeU8(ea +% types.UnitEntity.saved_cursor_x_off, @truncate(mem.readU16(types.addr.cursor_tile_x)));
        mem.writeU8(ea +% types.UnitEntity.saved_cursor_y_off, @truncate(mem.readU16(types.addr.cursor_tile_y)));
    }
    mem.writeU16(types.addr.turn_phase, 1);
    resetActiveArmyUnitActedFlagsNative();
}

/// Advance turn weather, save cursor, set `turn_phase = 1`, and reset active units (`0x08026750`).
pub fn advanceTurnWeatherAndResetUnits() callconv(.c) void {
    if (!abi.enter(0x08026750)) return;
    if (comptime hal.config.is_native) {
        advanceTurnWeatherAndResetUnitsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            pushRegs(&.{ 4, 5, 14 });
            if (!abi.call(turn.stepRandomWeather, 0x08026757)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x080267A8);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2E, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x080267AC);
            rt.r[0] = abi.read32(0x080267B0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080267C0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(resetActiveArmyUnitActedFlags, 0x080267A1)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(22);
            rt.r[5] = abi.read32(0x080267B4);
            rt.r[4] = abi.read32(0x080267B8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x68);
            rt.r[2] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x080267BC);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2B, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 2;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            abi.popReturn();
        },
        else => unreachable,
    }
}

/// Destroy `unit_idx`, notify defeat tracking, increment army lost-unit count (cap 99), and recursively destroy cargo (`0x0802430C`).
pub fn destroyUnitAndCargoNative(unit_idx: u8) void {
    const unit_list = mem.unitListBase();
    const uptr = mem.unitRecordAddr(unit_list, unit_idx);
    battle.updateUnitDestroyDefeatFlagNative(uptr);

    const army_slot: u32 = (@as(u32, unit_idx) >> 6) +% 1;
    const utype = mem.readU8(uptr);
    const lost_addr = mem.entitySlotAddr(mem.entityTableBase(), army_slot) +% types.UnitEntity.units_lost_base_off +% utype;
    const next_lost = mem.readU8(lost_addr) +% 1;
    mem.writeU8(lost_addr, if (next_lost > 99) 99 else next_lost);

    const cargo_a = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "cargo_a"));
    if (cargo_a != 0) {
        noopUnitHookNative();
        destroyUnitAndCargoNative(cargo_a);
    }
    const cargo_b = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "cargo_b"));
    if (cargo_b != 0) {
        noopUnitHookNative();
        destroyUnitAndCargoNative(cargo_b);
    }
    mem.writeU8(uptr, 0);
}

/// Destroy unit `u8(r0)` and any carried cargo (`0x0802430C`).
pub fn destroyUnitAndCargo() callconv(.c) void {
    if (!abi.enter(0x0802430C)) return;
    if (comptime hal.config.is_native) {
        destroyUnitAndCargoNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[6] = abi.read32(0x0802437C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(battle.updateUnitDestroyDefeatFlag, 0x08024323)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 6));
            rt.r[3] = abi.read32(0x08024380);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xB7, true);
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xB7, true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x63, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x7);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 5;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x63);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        4 => {
            abi.fetches(13);
            rt.r[1] = abi.read8(rt.r[5] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 9;
            continue :blk 8;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08024379)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 11;
        },
        8 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x080243C0);
            rt.r[2] = abi.read8(rt.r[5] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 13;
            continue :blk 12;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 4, 5, 6 });
            abi.popReturn();
        },
        10 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(noopUnitHook, 0x0802438D)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x080243BD)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 16;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x7);
            if (!abi.call(destroyUnitAndCargo, 0x08024393)) return;
            continue :blk 5;
        },
        15 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(noopUnitHook, 0x080243CD)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            if (!abi.call(destroyUnitAndCargo, 0x080243D3)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

/// Compute CO-adjusted deploy cost, check army gold, spawn `unit_type` at `(x, y)`, spend funds, and return cost or `0` (`0x080243DC`).
pub fn purchaseAndSpawnUnitAtTileNative(x: i16, y: i16, unit_type: i16) u32 {
    const utype_u8: u8 = @truncate(@as(u32, @bitCast(@as(i32, unit_type))));
    const base_cost: i32 = @intCast(mem.readU16(types.UnitStats.entryAddr(utype_u8) +% types.UnitStats.repair_cost_1hp_off));
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const mod_cost: i32 = mem.readI16(co.unitModifierPtrNative(active_army, utype_u8));
    const co_off = co.armyCoTableOffsetNative(active_army);
    const deploy_pct: i32 = @intCast(mem.readU8(types.addr.co_data_table +% co_off.co_off +% co_off.active_off +% types.CoPower.deploy_cost_scale_pct_off));
    const total_cost: u32 = @bitCast(math.divSigned32((base_cost +% mod_cost) *% deploy_pct, 100) *% 10);

    const entity_addr = mem.entitySlotAddr(mem.entityTableBase(), active_army);
    if (mem.readU32(entity_addr +% @offsetOf(types.UnitEntity, "gold")) < total_cost) return 0;
    if (spawnUnitAndRefreshMapNative(x, y, unit_type) == 0) return 0;
    spendArmyFundsNative(mem.readU16(types.addr.active_cursor_state), total_cost);
    return total_cost;
}

/// Purchase and spawn unit `i16(r2)` at `(i16(r0), i16(r1))`, returning cost or `0` in `r0` (`0x080243DC`).
pub fn purchaseAndSpawnUnitAtTile() callconv(.c) void {
    if (!abi.enter(0x080243DC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = purchaseAndSpawnUnitAtTileNative(
            @truncate(@as(i32, @bitCast(rt.r[0]))),
            @truncate(@as(i32, @bitCast(rt.r[1]))),
            @truncate(@as(i32, @bitCast(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(37);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[1] = abi.read32(0x08024434);
            abi.setRegNz(&rt.r[0], rt.r[6] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x18);
            rt.r[0] = abi.read32(0x08024438);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[4], rt.r[6] << 2);
            rt.r[2] = abi.read32(0x0802443C);
            rt.r[3] = abi.read32(0x08024440);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[5] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[5] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(0x08024444);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.r[9] = rt.r[12];
            rt.r[8] = rt.r[2];
            rt.r[10] = rt.r[0];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x92);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[2], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[5] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(23);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[0], true);
            rt.r[3] = rt.r[9];
            rt.r[5] = abi.read32(0x08024488);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[5] << 7);
            rt.r[5] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 5;
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x080244A1)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.r[2] = abi.read32(0x080244E4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[3] = rt.r[8];
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_C) continue :blk 9;
            continue :blk 8;
        },
        8 => {
            abi.fetches(12);
            rt.r[5] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], rt.r[6] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            if (!abi.call(spawnUnitAndRefreshMap, 0x080244D1)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 9;
            continue :blk 12;
        },
        11 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            abi.popReturnR1();
        },
        12 => {
            abi.fetches(7);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(spendArmyFunds, 0x080244E1)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 11;
        },
        else => unreachable,
    }
}

/// Reorder unit list slices from `backup_unit_list_buf` according to `(a0, a1, a2, a3)` unless already `(1, 2, 3, 4)` (`0x080246E4`).
pub fn reorderUnitsByArmyOrderNative(a0: u8, a1: u8, a2: u8, a3: u8) void {
    if (a0 == 1 and a1 == 2 and a2 == 3 and a3 == 4) return;
    rt.r[0] = 0xC00;
    _ = callAbiPreservingLr(low_peel_3.func_08012D8C, 0x08024711);
    const tmp_buf = rt.r[0];

    var i: u32 = 0;
    while (i < 256) : (i += 1) {
        const off = i *% @as(u32, types.unit_record_stride);
        mem.writeU32(tmp_buf +% off, mem.readU32(types.addr.backup_unit_list_buf +% off));
        mem.writeU32(tmp_buf +% off +% 4, mem.readU32(types.addr.backup_unit_list_buf +% off +% 4));
        mem.writeU32(tmp_buf +% off +% 8, mem.readU32(types.addr.backup_unit_list_buf +% off +% 8));
    }

    copyArmyUnitSliceNative(tmp_buf, a0);
    copyArmyUnitSliceNative(tmp_buf +% 0x300, a1);
    copyArmyUnitSliceNative(tmp_buf +% 0x600, a2);
    copyArmyUnitSliceNative(tmp_buf +% 0x900, a3);

    rt.r[0] = tmp_buf;
    _ = callAbiPreservingLr(low_peel_3.func_08012E14, 0x08024761);
}

/// Reorder unit slices by `(a0, a1, a2, a3)` in `r0..r3` (`0x080246E4`).
pub fn reorderUnitsByArmyOrder() callconv(.c) void {
    if (!abi.enter(0x080246E4)) return;
    if (comptime hal.config.is_native) {
        reorderUnitsByArmyOrderNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]), @truncate(rt.r[3]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[10] = rt.r[0];
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[8] = rt.r[2];
            rt.r[9] = rt.r[3];
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            if (!abi.call(low_peel_3.func_08012D8C, 0x08024711)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[4] = abi.read32(0x08024770);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], 0xFF);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 6;
        },
        5 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            ldmRegs(0, &.{ 5, 6, 7 });
            stmRegs(1, &.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xC, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 5;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 1;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = rt.r[10];
            if (!abi.call(copyArmyUnitSlice, 0x08024733)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            abi.popReturn();
        },
        9 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            if (!abi.call(copyArmyUnitSlice, 0x08024741)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[6], 0xC0);
            abi.setRegNz(&rt.r[6], rt.r[6] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            rt.r[1] = rt.r[8];
            if (!abi.call(copyArmyUnitSlice, 0x0802474F)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], 0x90);
            abi.setRegNz(&rt.r[7], rt.r[7] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[7], true);
            rt.r[1] = rt.r[9];
            if (!abi.call(copyArmyUnitSlice, 0x0802475B)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(low_peel_3.func_08012E14, 0x08024761)) return;
            continue :blk 8;
        },
        else => unreachable,
    }
}

/// Fill empty army controller slots (`1..num_armies`) with AI controller `2` and unique random allowed CO IDs (`0x080247DC`).
pub fn fillEmptyArmySlotsWithRandomAiCosNative() void {
    const ui_base = types.addr.battle_ui_state;
    const num_armies = map.getTileInfoCategoryByteNative(mem.readU8(ui_base +% types.BattleUiState.map_id_off));
    if (num_armies < 1) return;

    var slot: u8 = 1;
    while (slot <= num_armies) : (slot +%= 1) {
        if (mem.readU8(ui_base +% types.BattleUiState.controllers_base_off +% slot) == 0) {
            mem.writeU8(ui_base +% types.BattleUiState.controllers_base_off +% slot, 2);
            var chosen: u8 = 0;
            while (true) {
                chosen = pickRandomAllowedCoIdNative();
                var conflict = false;
                var k: u8 = 1;
                while (k <= num_armies) : (k +%= 1) {
                    if (k == slot) continue;
                    if (mem.readU8(ui_base +% types.BattleUiState.controllers_base_off +% k) != 0 and
                        mem.readU8(ui_base +% types.BattleUiState.co_ids_base_off +% k) == chosen)
                    {
                        conflict = true;
                        break;
                    }
                }
                if (!conflict) break;
            }
            mem.writeU8(ui_base +% types.BattleUiState.co_ids_base_off +% slot, chosen);
        }
    }
}

/// Fill empty army slots with AI controller and random non-duplicate COs (`0x080247DC`).
pub fn fillEmptyArmySlotsWithRandomAiCos() callconv(.c) void {
    if (!abi.enter(0x080247DC)) return;
    if (comptime hal.config.is_native) {
        fillEmptyArmySlotsWithRandomAiCosNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[0] = abi.read32(0x08024840);
            rt.r[0] = abi.read8(rt.r[0] +% 0x2);
            if (!abi.call(map.getTileInfoCategoryByte, 0x080247EF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(null, rt.r[5], rt.r[8], true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            abi.popReturn();
        },
        3 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x08024840);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x38, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x1, true);
            rt.r[9] = rt.r[4];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 5;
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x3D, true);
            rt.cpuAdd(&rt.r[7], rt.r[5], rt.r[6], true);
            rt.r[10] = rt.r[3];
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[8], true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 3;
            continue :blk 2;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(pickRandomAllowedCoId, 0x08024821)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 9;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if (!rt.CPU_Z) continue :blk 6;
            continue :blk 12;
        },
        10 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08024840);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x39, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 11;
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 9;
            continue :blk 14;
        },
        12 => {
            abi.fetches(3);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[3]));
            continue :blk 5;
        },
        13 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if (rt.CPU_Z) continue :blk 11;
            continue :blk 16;
        },
        15 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) continue :blk 11;
            continue :blk 9;
        },
        16 => {
            abi.fetches(7);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 11;
            continue :blk 17;
        },
        17 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            continue :blk 15;
        },
        else => unreachable,
    }
}

/// Award capture/turn score bonus (`10` if HQ, else `5`) via `noopArmyScoreHookNative` (`0x08024BB0`).
pub fn awardUnitCaptureOrTurnBonusNative(army_slot: u8, is_hq: u8) void {
    _ = army_slot;
    _ = is_hq;
    noopArmyScoreHookNative();
}

/// Award capture bonus (`0x08024BB0`).
pub fn awardUnitCaptureOrTurnBonus() callconv(.c) void {
    if (!abi.enter(0x08024BB0)) return;
    if (comptime hal.config.is_native) {
        awardUnitCaptureOrTurnBonusNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], rt.r[0] << 24);
    abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
    abi.setRegNz(&rt.r[1], rt.r[1] << 24);
    rt.cpuSub(null, rt.r[1], 0x0, true);
    if (!rt.CPU_Z) {
        abi.fetches(5);
        abi.setRegNz(&rt.r[1], 0xA);
        if (!abi.call(noopArmyScoreHook, 0x08024BCB)) return;
    } else {
        abi.fetches(5);
        abi.setRegNz(&rt.r[1], 0x5);
        if (!abi.call(noopArmyScoreHook, 0x08024BC3)) return;
        abi.fetches(3);
    }
    abi.fetches(4);
    abi.popReturn();
}

/// Award par-days speed score bonus (`500 * 1.2^(par - day)` or `500 - 150*(day - par)`) via `noopArmyScoreHookNative` (`0x08024BD0`).
pub fn awardArmyParDaysBonusNative(army_slot: u8, map_id: i8) void {
    _ = army_slot;
    const info_entry = types.addr.tile_info_table +% @as(u32, @bitCast(@as(i32, map_id) *% @as(i32, types.tile_info_stride)));
    const par_days = mem.readU16(info_entry +% types.tile_info_par_days_off);
    const day = mem.readU16(types.addr.day_counter);

    var score: i32 = 500;
    if (day < par_days) {
        const diff: i32 = @as(i32, par_days) - @as(i32, day);
        var i: i16 = 0;
        while (i < diff) : (i += 1) {
            const d: f64 = @floatFromInt(@as(u32, @bitCast(score)));
            const factor: f64 = @bitCast(@as(u64, 0x3FF3_3333_3333_3333));
            const next_u32: u32 = @intFromFloat(d * factor);
            if (next_u32 > 9999) {
                score = 9999;
                break;
            }
            score = @bitCast(next_u32);
        }
    } else if (day > par_days) {
        const diff: i32 = @as(i32, day) - @as(i32, par_days);
        var i: i16 = 0;
        while (i < diff) {
            score -= 150;
            i += 1;
            if (i < diff and score <= 149) {
                score = 0;
                break;
            }
        }
    }
    noopArmyScoreHookNative();
}

/// Award par-days bonus (`0x08024BD0`).
pub fn awardArmyParDaysBonus() callconv(.c) void {
    if (!abi.enter(0x08024BD0)) return;
    if (comptime hal.config.is_native) {
        awardArmyParDaysBonusNative(@truncate(rt.r[0]), @truncate(@as(i32, @bitCast(rt.r[1]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 24);
            rt.r[2] = abi.read32(0x08024CA4);
            rt.r[1] = abi.read32(0x08024CA8);
            abi.setRegNz(&rt.r[0], rt.r[6] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[8] = rt.r[2];
            rt.r[9] = rt.r[1];
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (rt.CPU_C) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[6] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[9];
            rt.r[2] = rt.r[8];
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0xFA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = rt.r[8];
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 1;
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0xFA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            continue :blk 8;
        },
        6 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[4], 0xFA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = rt.r[8];
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 7;
            continue :blk 9;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[0] = rt.r[10];
            if (!abi.call(noopArmyScoreHook, 0x08024C97)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_9.func_0807C384, 0x08024C15)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            continue :blk 12;
        },
        10 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            abi.popReturn();
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 14;
            continue :blk 13;
        },
        12 => {
            abi.fetches(11);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x96, true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 7;
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08024CAC);
            rt.r[3] = abi.read32(0x08024CB0);
            if (!abi.call(math.func_0807BBF8, 0x08024C21)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08024CB4);
            rt.r[3] = abi.read32(0x08024CB8);
            if (!abi.call(low_peel_18.func_0807BC60, 0x08024C29)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x95, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 12;
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_0807B520, 0x08024C2D)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 7;
        },
        18 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 1;
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08024CBC);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 8;
            continue :blk 20;
        },
        20 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Advance active unit property capture progress, spawning capture animation if visible and completing capture at 20 (`0x08026178`).
pub fn commitActiveUnitCaptureActionNative() void {
    const active_ptr0 = mem.readU32(types.addr.active_unit_ptr);
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const co_off = co.armyCoTableOffsetNative(active_army);
    const cap_shift = mem.readI8(types.addr.co_data_table +% co_off.co_off +% co_off.active_off +% types.CoPower.capture_speed_shift_off);
    const inc = computeCaptureIncrement(mem.readU8(active_ptr0 +% @offsetOf(types.UnitRecord, "hp_flags")) & 0x7F, cap_shift);

    clearUnitMovedFlagsNative();
    commitUnitMoveOriginNative();

    const ui_base = types.addr.battle_ui_state;
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    const ws = mem.cameraStateAddr();
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty))) +% tx;

    var check_vis = true;
    if (mem.readU8(ui_base +% types.BattleUiState.mode_flag_09_off) != 1) {
        if ((mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F) != 8) {
            check_vis = false;
        }
    }

    if (check_vis) {
        var should_spawn = mem.readU8(ui_base +% types.BattleUiState.fog_enabled_off) == 0;
        if (!should_spawn) {
            const cur_slot = mem.readU16(types.addr.active_cursor_state);
            const ea = mem.entitySlotAddr(mem.entityTableBase(), cur_slot);
            if ((mem.readU8(ea +% types.UnitEntity.flags_1c_off) & 2) != 0) {
                should_spawn = true;
            } else {
                const ws_vis = mem.cameraStateAddr();
                const cell_vis = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws_vis, ty))) +% tx;
                if (mem.readU8(types.MapWorkspace.tileAddrU8(ws_vis, types.MapWorkspace.fog_visibility_layer_off +% types.MapWorkspace.fog_layer_stride, cell_vis)) != 0) {
                    should_spawn = true;
                }
            }
        }
        if (should_spawn) {
            const ap = mem.readU32(types.addr.active_unit_ptr);
            const prev_pts: u16 = mem.readU8(ap +% @offsetOf(types.UnitRecord, "state_flags")) >> 3;
            const unit_off = ap -% mem.unitListBase();
            const owner_army: u16 = @truncate(types.UnitRecord.armySlotFromUnitOffset(unit_off) & 0xFF);
            battle.spawnPropertyCaptureAnimProcNative(
                mem.readU16(types.addr.unit_move_target),
                mem.readU16(types.addr.unit_move_target +% 2),
                prev_pts,
                prev_pts +% inc,
                owner_army,
            );
        }
    }

    const ap2 = mem.readU32(types.addr.active_unit_ptr);
    const old_state = mem.readU8(ap2 +% @offsetOf(types.UnitRecord, "state_flags"));
    var new_pts: u8 = inc +% (old_state >> 3);
    if (new_pts >= 20) new_pts = 20;
    mem.writeU8(ap2 +% @offsetOf(types.UnitRecord, "state_flags"), (old_state & 0x07) | (new_pts << 3));

    const ap3 = mem.readU32(types.addr.active_unit_ptr);
    if ((mem.readU8(ap3 +% @offsetOf(types.UnitRecord, "state_flags")) >> 3) >= 20) {
        const army_slot: u8 = @truncate(types.UnitRecord.armySlotFromUnitOffset(ap3 -% mem.unitListBase()));
        const ws2 = mem.cameraStateAddr();
        const tx2 = mem.readU16(types.addr.unit_move_target);
        const ty2 = mem.readU16(types.addr.unit_move_target +% 2);
        const cell2 = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws2, ty2))) +% tx2;
        const prop_owner = mem.readU8(types.MapWorkspace.tileAddrU8(ws2, types.MapWorkspace.fog_overlay_layer_off, cell2)) >> 5;
        awardUnitCaptureOrTurnBonusNative(army_slot, prop_owner);

        const ap4 = mem.readU32(types.addr.active_unit_ptr);
        mem.writeU8(ap4 +% @offsetOf(types.UnitRecord, "state_flags"), mem.readU8(ap4 +% @offsetOf(types.UnitRecord, "state_flags")) & 0x07);
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.unit_move_target)));
        rt.r[1] = @bitCast(@as(i32, mem.readI16(types.addr.unit_move_target +% 2)));
        _ = callAbiPreservingLr(map.func_08021ADC, 0x08026341);
    }
    turn.enterBattlePhase0xDNative();
}

/// Commit active unit property capture action (`0x08026178`).
pub fn commitActiveUnitCaptureAction() callconv(.c) void {
    if (!abi.enter(0x08026178)) return;
    if (comptime hal.config.is_native) {
        commitActiveUnitCaptureActionNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            rt.r[0] = abi.read32(0x080261A0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08026197)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[3] = abi.read32(0x080261D4);
            rt.r[2] = abi.read32(0x080261D8);
            rt.r[0] = abi.read32(0x080261DC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[0] << 7);
            rt.r[0] = abi.read32(0x080261E0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            continue :blk 3;
        },
        5 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[1] & 0xFF));
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            if (!abi.call(clearUnitMovedFlags, 0x08026207)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(commitUnitMoveOrigin, 0x0802620B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0802634C);
            rt.r[2] = abi.read8(rt.r[4] +% 0x9);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        10 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(0x08026350);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x08026354);
            rt.r[5] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[7] = abi.read32(0x08026358);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read32(0x0802635C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) continue :blk 12;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            rt.r[3] = abi.read32(0x08026354);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 14;
            continue :blk 13;
        },
        12 => {
            abi.fetches(11);
            rt.r[5] = abi.read32(0x0802636C);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read8(rt.r[3] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 3);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[6], 0x13, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 16;
            continue :blk 15;
        },
        13 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x08026360);
            rt.r[0] = abi.read32(0x08026364);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) continue :blk 14;
            continue :blk 17;
        },
        14 => {
            abi.fetches(36);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.r[1] = abi.read16(rt.r[3] +% 0x2);
            rt.r[2] = abi.read32(0x0802636C);
            rt.r[5] = abi.read32(rt.r[2] +% 0x0);
            rt.r[4] = abi.read8(rt.r[5] +% 0x5);
            abi.setRegNz(&rt.r[3], rt.r[4] << 24);
            abi.setRegNz(&rt.r[2], rt.r[3] >> 27);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[6], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[4] = abi.read32(0x08026370);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[5], rt.r[4] << 4);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[5], rt.r[4] << 8);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[5], rt.r[4] << 16);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 2));
            abi.setRegNz(&rt.r[5], 0xC0);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[5]);
            abi.setRegNz(&rt.r[4], rt.r[4] << 10);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            if (!abi.call(battle.spawnPropertyCaptureAnimProc, 0x080262BD)) return;
            continue :blk 12;
        },
        15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x14);
            continue :blk 16;
        },
        16 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[6] << 3);
            abi.setRegNz(&rt.r[6], 0x7);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[3] +% 0x5, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[7] = abi.read8(rt.r[2] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 3);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 19;
            continue :blk 18;
        },
        17 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x08026350);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[5] = abi.read32(0x08026358);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[7] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[2] = abi.read32(0x08026368);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 12;
            continue :blk 14;
        },
        18 => {
            abi.fetches(36);
            rt.r[0] = abi.read32(0x08026370);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x08026350);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = abi.read32(0x08026354);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[3], rt.r[1] << 1);
            rt.r[7] = abi.read32(0x08026358);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[3] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.r[7] = abi.read32(0x0802635C);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 5);
            if (!abi.call(awardUnitCaptureOrTurnBonus, 0x0802632B)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(turn.enterBattlePhase0xD, 0x08026345)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            abi.setRegNz(&rt.r[5], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[5]));
            if (!abi.call(map.func_08021ADC, 0x08026341)) return;
            continue :blk 19;
        },
        21 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            abi.popReturn();
        },
        else => unreachable,
    }
}

/// Return `true` if cursor tile is reachable (`ai_reach >= 0`) and either fog-hidden or occupied by an allied unit (`0x08029654`).
pub fn canSelectFreeTargetTileNative() bool {
    const ws = mem.cameraStateAddr();
    const tx = mem.readU16(types.addr.cursor_tile_x);
    const ty = mem.readU16(types.addr.cursor_tile_x +% 2);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty))) +% tx;
    if (mem.readI8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_reach_layer_off, cell)) < 0) return false;
    if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_visibility_layer_off, cell)) == 0) return true;
    const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
    if (occ == 0) return false;
    return isUnitAlliedWithActiveArmyNative(occ);
}

/// Return `1` in `r0` if cursor tile is valid for free target selection (`0x08029654`).
pub fn canSelectFreeTargetTile() callconv(.c) void {
    if (!abi.enter(0x08029654)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(canSelectFreeTargetTileNative());
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x080296A4);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x080296A8);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x080296AC);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read32(0x080296B0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x080296B4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(isUnitAlliedWithActiveArmy, 0x08029699)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        else => unreachable,
    }
}

/// Play foot unit unload SFX (`0x50`) when `unit_type` is Infantry (`1`) or Mech (`2`) (`0x08029B08`).
pub fn playFootUnitUnloadSfxNative(unit_type: u8) void {
    if (unit_type == 1 or unit_type == 2) {
        rt.r[0] = 0x50;
        _ = callAbiPreservingLr(sound.func_0803D880, 0x08029B1D);
    }
}

/// Play foot unit unload SFX (`0x50`) for `u8(r0)` (`0x08029B08`).
pub fn playFootUnitUnloadSfx() callconv(.c) void {
    if (!abi.enter(0x08029B08)) return;
    if (comptime hal.config.is_native) {
        playFootUnitUnloadSfxNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x50, 0x08029B1D)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Set active proc slot `state38 = 1` (`0x0802A314`).
pub fn markActiveProcStateDoneNative() void {
    const active_idx: i16 = mem.readI16(types.addr.active_proc_idx);
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, active_idx) *% @as(i32, types.proc_slot_stride)));
    mem.writeU16(slot_addr +% @offsetOf(types.ProcSlot, "state38"), 1);
}

/// Set active proc slot `state38 = 1` (`0x0802A314`).
pub fn markActiveProcStateDone() callconv(.c) void {
    if (!abi.enter(0x0802A314)) return;
    if (comptime hal.config.is_native) {
        markActiveProcStateDoneNative();
        abi.retLr();
        return;
    }
    abi.fetches(13);
    rt.r[2] = abi.read32(0x0802A32C);
    rt.r[0] = abi.read32(0x0802A330);
    abi.setRegNz(&rt.r[3], 0x0);
    rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
    abi.setRegNz(&rt.r[0], rt.r[1] << 1);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    abi.setRegNz(&rt.r[0], rt.r[0] << 5);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
    abi.setRegNz(&rt.r[1], 0x1);
    abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]);
}

/// Return `true` if tile `(x, y)` holds a unit belonging to the active army with supplier capability (`0x0802A688`).
pub fn hasActiveArmySupplierAtTileNative(x: i16, y: i16) bool {
    const ws = mem.cameraStateAddr();
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @bitCast(@as(i32, y))))) +% @as(u32, @bitCast(@as(i32, x)));
    const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
    const unit_list = mem.unitListBase();
    const uptr = mem.unitRecordAddr(unit_list, occ);
    const unit_base = types.UnitRecord.unitIndexFromOffset(uptr -% unit_list) & 0xC0;
    if (mem.readU16(types.addr.active_army_unit_base) != unit_base) return false;
    return hasUnitCapabilityNative(uptr);
}

/// Return `1` in `r0` if `(i16(r0), i16(r1))` has an active-army supplier unit (`0x0802A688`).
pub fn hasActiveArmySupplierAtTile() callconv(.c) void {
    if (!abi.enter(0x0802A688)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(hasActiveArmySupplierAtTileNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
        ));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(40);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x0802A6E4);
            rt.r[2] = abi.read32(0x0802A6E8);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 15));
            rt.r[5] = abi.read32(0x0802A6EC);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x12, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(0x0802A6F0);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(hasUnitCapability, 0x0802A6DB)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Return `true` if `unit_ptr` is supply-eligible and adjacent to an active-army supplier unit (`0x0802A6FC`).
pub fn hasAdjacentActiveArmySupplierNative(unit_ptr: u32) bool {
    const unit_type = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "unit_type"));
    if (mem.readU8(types.addr.supply_eligible_table +% unit_type) == 0) return false;
    const tx = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
    const ty = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
    if (tx != 0 and hasActiveArmySupplierAtTileNative(@as(i16, tx) - 1, @as(i16, ty))) return true;
    if (ty != 0 and hasActiveArmySupplierAtTileNative(@as(i16, tx), @as(i16, ty) - 1)) return true;
    const ws = mem.cameraStateAddr();
    const width: i32 = @intCast(mem.readU16(ws +% types.CameraState.width_off));
    if (@as(i32, tx) < width - 1 and hasActiveArmySupplierAtTileNative(@as(i16, tx) + 1, @as(i16, ty))) return true;
    const height: i32 = @intCast(mem.readU16(ws +% types.CameraState.height_off));
    if (@as(i32, ty) < height - 1 and hasActiveArmySupplierAtTileNative(@as(i16, tx), @as(i16, ty) + 1)) return true;
    return false;
}

/// Return `1` in `r0` if `unit_ptr` (`r0`) has an adjacent active-army supplier (`0x0802A6FC`).
pub fn hasAdjacentActiveArmySupplier() callconv(.c) void {
    if (!abi.enter(0x0802A6FC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(hasAdjacentActiveArmySupplierNative(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0802A774);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x3);
            if (!abi.call(hasActiveArmySupplierAtTile, 0x0802A71D)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x3);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 5;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            rt.r[1] = abi.read8(rt.r[4] +% 0x3);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            if (!abi.call(hasActiveArmySupplierAtTile, 0x0802A733)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[4] +% 0x2);
            rt.r[0] = abi.read32(0x0802A778);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x3);
            if (!abi.call(hasActiveArmySupplierAtTile, 0x0802A74F)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[4] +% 0x3);
            rt.r[0] = abi.read32(0x0802A778);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 12;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            if (!abi.call(hasActiveArmySupplierAtTile, 0x0802A76B)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 9;
        },
        else => unreachable,
    }
}

/// Call `fn_ptr(unit_ptr)` and, if visible in fog layer 1 with non-zero delta, spawn supply tick popup and return `true` (`0x0802A834`).
pub fn applyResupplyFnAndNotifyNative(unit_ptr: u32, fn_ptr: u32) bool {
    const target_fn = dispatch.recompLookupFn(fn_ptr) orelse
        @panic("unit: indirect resupply fn missing from dispatch.bx_table");
    const ws = mem.cameraStateAddr();
    const tx = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
    const ty = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty))) +% tx;

    if (mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell) == 0) {
        rt.r[0] = unit_ptr;
        _ = callAbiPreservingLr(target_fn, 0x0802A89B);
        return false;
    }

    rt.r[0] = unit_ptr;
    _ = callAbiPreservingLr(target_fn, 0x0802A865);
    const delta = rt.r[0];
    if (delta == 0) return false;

    ui.spawnFundsDeltaTickProcNative(tx, ty, delta, 0);
    return true;
}

/// Invoke `fn_ptr` (`r1`) on `unit_ptr` (`r0`) and spawn UI notify if visible and non-zero (`0x0802A834`).
pub fn applyResupplyFnAndNotify() callconv(.c) void {
    if (!abi.enter(0x0802A834)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(applyResupplyFnAndNotifyNative(rt.r[0], rt.r[1]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x0802A884);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[4] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[5] = abi.read32(0x0802A888);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[5] = abi.read32(0x0802A88C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(tail_low.func_0807B458, 0x0802A89B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[5] = abi.read32(0x0802A890);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(tail_low.func_0807B458, 0x0802A865)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        6 => {
            abi.fetches(12);
            rt.r[1] = abi.read8(rt.r[4] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            rt.r[4] = abi.read8(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(ui.spawnFundsDeltaTickProc, 0x0802A87F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        else => unreachable,
    }
}

/// Destroy `unit_ptr` immediately if carried, or pan camera and spawn destroy animation proc (`0x0802AA3C`).
pub fn destroyUnitWithAnimNative(unit_ptr: u32) void {
    if (mem.readU8(unit_ptr) == 0) return;
    if ((mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "status")) & types.UnitRecord.status_carried_mask) != 0) {
        const unit_idx = types.UnitRecord.unitIndexFromOffset(unit_ptr -% mem.unitListBase());
        destroyUnitAndCargoNative(@truncate(unit_idx));
        map.refreshMapFogAndDisplayNative();
        return;
    }
    ui.focusCursorAndPanCameraNative(
        mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x")),
        mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y")),
    );
    rt.r[0] = types.addr.unit_destroy_anim_proc_def;
    rt.r[1] = 0;
    _ = callAbiPreservingLr(low_peel_3.func_080131E0, 0x0802AA89);
    const slot_idx: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, slot_idx) *% @as(i32, types.proc_slot_stride)));
    mem.writeU32(slot_addr +% types.ProcSlot.data_18_off, unit_ptr);
}

/// Destroy `unit_ptr` (`r0`) with camera pan & animation (`0x0802AA3C`).
pub fn destroyUnitWithAnim() callconv(.c) void {
    if (!abi.enter(0x0802AA3C)) return;
    if (comptime hal.config.is_native) {
        destroyUnitWithAnimNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x0802AA74);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            if (!abi.call(destroyUnitAndCargo, 0x0802AA6F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            rt.r[1] = abi.read8(rt.r[4] +% 0x3);
            if (!abi.call(ui.focusCursorAndPanCamera, 0x0802AA81)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(map.refreshMapFogAndDisplay, 0x0802AA73)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0802AAA0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(low_peel_3.func_080131E0, 0x0802AA89)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 1;
        },
        8 => {
            abi.fetches(3);
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.r[2] = abi.read32(0x0802AAA4);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x18, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[4]);
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Step defeated-army unit destruction proc (`0x0828AA34`), destroying one unit at a time (`0x08028664`).
pub fn stepDefeatedArmyUnitDestroyProcNative(proc_ptr: u32) void {
    if (mem.readU16(proc_ptr +% types.ProcSlot.param_20_off) == 1) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x08028677);
    }
    rt.r[0] = types.addr.unit_destroy_anim_proc_def;
    _ = callAbiPreservingLr(proc.func_08013B70, 0x0802867D);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    var idx: i16 = mem.readI16(proc_ptr +% types.ProcSlot.param_22_off);
    while (idx <= 0x32) {
        const army_slot = mem.readI16(proc_ptr +% 0x1E);
        const base_idx: i32 = @as(i16, @bitCast(mem.readU16(types.addr.army_unit_base_idx_table +% @as(u32, @bitCast(@as(i32, army_slot))) *% 2)));
        const uptr = mem.unitListBase() +% @as(u32, @bitCast((base_idx +% @as(i32, idx)) *% @as(i32, types.unit_record_stride)));
        idx +%= 1;
        mem.writeU16(proc_ptr +% types.ProcSlot.param_22_off, @bitCast(idx));
        if (mem.readU8(uptr) != 0) {
            destroyUnitWithAnimNative(uptr);
            return;
        }
    }
    rt.r[0] = mem.readU8(types.addr.active_proc_idx);
    _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x080286E5);
}

/// Step defeated army unit destruction proc for `proc_ptr` (`r0`) (`0x08028664`).
pub fn stepDefeatedArmyUnitDestroyProc() callconv(.c) void {
    if (!abi.enter(0x08028664)) return;
    if (comptime hal.config.is_native) {
        stepDefeatedArmyUnitDestroyProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x20);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080286C8);
            if (!proc.allocProcSlotCall(0x0802867D)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080286C4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08028677)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(4);
            rt.r[5] = abi.read32(0x080286CC);
            rt.r[3] = abi.read32(0x080286D0);
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080286EC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080286E5)) return;
            continue :blk 5;
        },
        8 => {
            abi.fetches(22);
            abi.setRegNz(&rt.r[2], 0x22);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[4] +% 0x22);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.write16(rt.r[4] +% 0x22, @truncate(rt.r[2]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(destroyUnitWithAnim, 0x080286C3)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        11 => {
            abi.fetches(3);
            continue :blk 5;
        },
        else => unreachable,
    }
}

/// Commit cargo unload action, refreshing fog/ambush or finalizing transport wait (`0x08029B20`).
pub fn commitUnloadActionProcNative() void {
    if (mem.readI16(types.addr.battle_lock_b) != 0) return;
    const proc_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    rt.r[0] = @bitCast(proc_idx);
    _ = callAbiPreservingLr(low_peel_6.func_08013248, 0x08029B37);

    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(proc_idx *% @as(i32, types.proc_slot_stride)));
    if (mem.readI16(slot_addr +% types.ProcSlot.param_24_off) == 0) {
        unloadCargoSlotNative(mem.readI16(slot_addr +% types.ProcSlot.param_22_off));
    }

    mem.writeU8(types.addr.action_menu_done_flag, 1);
    _ = callAbiPreservingLr(turn.func_08035230, 0x08029B5F);

    const cur_proc_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const cur_slot_addr = types.addr.proc_table +% @as(u32, @bitCast(cur_proc_idx *% @as(i32, types.proc_slot_stride)));
    if (mem.readI16(cur_slot_addr +% types.ProcSlot.param_24_off) == 0) {
        map.refreshMapFogAndDisplayNative();
        if (menuCanUnloadCargoSlot0Native() == 0) {
            mem.writeU16(types.addr.cursor_tile_x, mem.readU16(types.addr.unit_move_target));
            mem.writeU16(types.addr.cursor_tile_x +% 2, mem.readU16(types.addr.unit_move_target +% 2));
            _ = callAbiPreservingLr(battle.openUnitActionMenu, 0x08029B91);
            mem.writeU16(types.addr.battle_substate, 5);
            return;
        }
    }

    mem.writeU16(types.addr.battle_substate, 0);
    commitActiveUnitWaitActionNative();
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = mem.readU8(types.addr.selected_unit_idx);
        rt.r[1] = mem.readU8(types.addr.action_selected_dir_pair);
        rt.r[2] = mem.readU8(types.addr.action_selected_dir_pair +% 1);
        _ = callAbiPreservingLr(func_08034904, 0x08029BD7);
    }
}

/// Commit cargo unload action proc (`0x08029B20`).
pub fn commitUnloadActionProc() callconv(.c) void {
    if (!abi.enter(0x08029B20)) return;
    if (comptime hal.config.is_native) {
        commitUnloadActionProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x08029B98);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08029B9C);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!abi.call(low_peel_6.func_08013248, 0x08029B37)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(0x08029BA0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[2], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(unloadCargoSlot, 0x08029B55)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08029BA4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(turn.func_08035230, 0x08029B5F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(map.refreshMapFogAndDisplay, 0x08029B77)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08029BDC);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(commitActiveUnitWaitAction, 0x08029BBF)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(menuCanUnloadCargoSlot0, 0x08029B7B)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08029BE0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08029BE4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x08029BE8);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1);
            if (!abi.call(func_08034904, 0x08029BD7)) return;
            continue :blk 1;
        },
        13 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x08029BA8);
            rt.r[1] = abi.read32(0x08029BAC);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(battle.openUnitActionMenu, 0x08029B91)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08029BB0);
            abi.setRegNz(&rt.r[0], 0x5);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Populate `unload_dir_idx` bitmask of adjacent suppliable targets around `unit_move_target` (`0x0802A084`).
pub fn initApcSupplyTargetsNative(proc_ptr: u32) void {
    mem.writeU16(types.addr.unload_dir_idx, 0);
    const target_x: i32 = @as(i16, @bitCast(mem.readU16(types.addr.unit_move_target)));
    const target_y: i32 = @as(i16, @bitCast(mem.readU16(types.addr.unit_move_target +% 2)));
    var dir: u32 = 0;
    while (dir <= 3) : (dir += 1) {
        const entry_addr = types.addr.apc_supply_targets_proc_def +% dir *% 6;
        const mask = mem.readU16(entry_addr);
        const dx: i32 = mem.readI16(entry_addr +% 2);
        const dy: i32 = mem.readI16(entry_addr +% 4);
        if (canSupplyUnitAtTileNative(@truncate(target_x +% dx), @truncate(target_y +% dy))) {
            mem.writeU16(types.addr.unload_dir_idx, mem.readU16(types.addr.unload_dir_idx) | mask);
        }
    }
    mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, 0);
}

/// Initialize APC manual supply target direction bitmask for `proc_ptr` (`r0`) (`0x0802A084`).
pub fn initApcSupplyTargets() callconv(.c) void {
    if (!abi.enter(0x0802A084)) return;
    if (comptime hal.config.is_native) {
        initApcSupplyTargetsNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x0802A0F8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.r[7] = abi.read32(0x0802A0FC);
            rt.r[6] = abi.read32(0x0802A100);
            continue :blk 1;
        },
        1 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[4], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read16(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[3] = abi.read16(rt.r[7] +% 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!abi.call(canSupplyUnitAtTile, 0x0802A0C7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = rt.r[8];
            abi.write16(rt.r[3] +% 0x1E, @truncate(rt.r[0]));
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Step APC manual resupply proc across 4 adjacent directions, spawning supply popups then committing wait (`0x0802A140`).
pub fn stepApcManualSupplyProcNative(proc_ptr: u32) void {
    rt.r[0] = types.addr.funds_delta_tick_proc_def;
    _ = callAbiPreservingLr(proc.func_08013B70, 0x0802A153);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    while (true) {
        const dir: i16 = mem.readI16(proc_ptr +% types.ProcSlot.timer_1e_off);
        if (dir > 3) break;
        const entry_addr = types.addr.apc_supply_targets_proc_def +% @as(u32, @bitCast(@as(i32, dir) *% 6));
        const mask = mem.readU16(entry_addr);
        if ((mask & mem.readU16(types.addr.unload_dir_idx)) != 0) {
            const ws = mem.cameraStateAddr();
            const base_x: i32 = @intCast(mem.readU16(types.addr.unit_move_target));
            const base_y: i32 = @intCast(mem.readU16(types.addr.unit_move_target +% 2));
            const dx: i32 = mem.readI16(entry_addr +% 2);
            const dy: i32 = mem.readI16(entry_addr +% 4);
            const tx: u32 = @bitCast(base_x +% dx);
            const ty: u32 = @bitCast(base_y +% dy);
            const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty))) +% tx;
            const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell));
            const target_uptr = mem.unitRecordAddr(mem.unitListBase(), occ);
            const ux = mem.readU8(target_uptr +% @offsetOf(types.UnitRecord, "tile_x"));
            const uy = mem.readU8(target_uptr +% @offsetOf(types.UnitRecord, "tile_y"));
            const ucell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, uy))) +% ux;
            const vis = mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% ucell);
            const in_viewport = vis != 0 and ui.isTileInViewportNative(ux, uy);
            if (!in_viewport) {
                _ = resupplyUnitAmmoNative(target_uptr, 0);
                _ = resupplyUnitFuelNative(target_uptr, 0);
            } else {
                const resupplied = resupplyUnitAmmoNative(target_uptr, 0) +% resupplyUnitFuelNative(target_uptr, 0);
                if (resupplied != 0) {
                    ui.spawnFundsDeltaTickProcNative(@truncate(tx), @truncate(ty), resupplied, 0);
                    mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, @as(u16, @bitCast(dir)) +% 1);
                    return;
                }
            }
        }
        mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, @as(u16, @bitCast(dir)) +% 1);
    }

    const param20 = mem.readI16(proc_ptr +% types.ProcSlot.param_20_off);
    if (param20 == 0) {
        mem.writeU16(types.addr.cursor_tile_x, mem.readU16(types.addr.unit_move_target));
        mem.writeU16(types.addr.cursor_tile_x +% 2, mem.readU16(types.addr.unit_move_target +% 2));
    }
    rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
    _ = callAbiPreservingLr(low_peel_6.func_08013248, 0x0802A18B);
    commitActiveUnitWaitActionNative();
    if (param20 == 0 and mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = 5;
        rt.r[1] = mem.readU8(types.addr.selected_unit_idx);
        rt.r[2] = 0;
        rt.r[3] = 0;
        _ = callAbiPreservingLr(turn.func_08034988, 0x0802A1AF);
    }
    mem.writeU8(types.addr.action_menu_done_flag, 1);
    _ = callAbiPreservingLr(turn.func_08035230, 0x0802A1B9);
}

/// Step APC manual resupply proc for `proc_ptr` (`r0`) (`0x0802A140`).
pub fn stepApcManualSupplyProc() callconv(.c) void {
    if (!abi.enter(0x0802A140)) return;
    if (comptime hal.config.is_native) {
        stepApcManualSupplyProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0802A1BC);
            if (!proc.allocProcSlotCall(0x0802A153)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0802A1C0);
            rt.r[9] = rt.r[0];
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x0802A26C);
            rt.r[7] = abi.read32(0x0802A270);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            continue :blk 12;
        },
        9 => {
            abi.fetches(50);
            rt.r[0] = abi.read32(0x0802A274);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0802A278);
            rt.r[8] = rt.r[2];
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.r[5] = rt.r[8];
            rt.r[5] = abi.read16(rt.r[5] +% 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[0] = abi.read32(0x0802A27C);
            rt.cpuAdd(&rt.r[4], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            rt.r[0] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.r[2] = abi.read32(0x0802A280);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[5] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x2);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[4] = abi.read32(0x0802A284);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x0802A1C4);
            rt.r[1] = abi.read32(0x0802A1C8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802A1CC);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            if (!abi.call(low_peel_6.func_08013248, 0x0802A18B)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 4;
        },
        13 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(ui.isTileInViewport, 0x0802A25F)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(ui.func_0802A064, 0x0802A26B)) return;
            continue :blk 17;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(commitActiveUnitWaitAction, 0x0802A18F)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 14;
        },
        17 => {
            abi.fetches(3);
            continue :blk 12;
        },
        18 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0802A2F0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(ui.func_0802A064, 0x0802A291)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802A1D0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0802A1D8);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(turn.func_08035230, 0x0802A1B9)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802A1D4);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x5);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(turn.func_08034988, 0x0802A1AF)) return;
            continue :blk 21;
        },
        24 => {
            abi.fetches(3);
            continue :blk 5;
        },
        25 => {
            abi.fetches(42);
            abi.setRegNz(&rt.r[5], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[1] = abi.read32(0x0802A2F4);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[5], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[7] = rt.r[8];
            rt.r[7] = abi.read16(rt.r[7] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.r[0] = abi.read32(0x0802A2F8);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[1]);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(ui.spawnFundsDeltaTickProc, 0x0802A2E7)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 5;
        },
        else => unreachable,
    }
}

/// Step turn-start property repair and resupply proc over active army units (`0x0802A334`).
pub fn stepTurnStartPropertyRepairProcNative() void {
    rt.r[0] = types.addr.funds_delta_tick_proc_def;
    _ = callAbiPreservingLr(proc.func_08013B70, 0x0802A347);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    const active_idx = mem.readI16(types.addr.active_proc_idx);
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, active_idx) *% @as(i32, types.proc_slot_stride)));
    var idx: u16 = mem.readU16(slot_addr +% @offsetOf(types.ProcSlot, "state38"));

    while (idx <= 0x32) : (idx +%= 1) {
        const u_idx = mem.readU16(types.addr.active_army_unit_base) +% idx;
        const uptr = mem.unitRecordAddr(mem.unitListBase(), u_idx);
        const utype = mem.readU8(uptr);
        if (utype == 0) continue;
        if ((mem.readU8(uptr +% @offsetOf(types.UnitRecord, "status")) & 0x9) != 0) continue;

        const ws = mem.cameraStateAddr();
        const tx = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_x"));
        const ty = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_y"));
        const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty))) +% tx;
        const fog_val = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
        if ((fog_val & 0xE0) != mem.readU16(types.addr.active_army_owner_mask)) continue;
        const terrain_id = fog_val & 0x1F;
        if (mem.readU8(types.UnitStats.entryAddr(utype) +% types.UnitStats.repair_terrain_mask_off +% terrain_id) == 0) continue;

        const active_army = mem.readU16(types.addr.active_cursor_state);
        const ent = mem.entitySlotAddr(mem.entityTableBase(), active_army);
        const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
        const co_off = types.CoPower.coOffset(mem.readU8(ent +% types.UnitEntity.co_id_off), co_enabled);
        const power_active_off = @as(u32, mem.readU8(ent +% types.UnitEntity.active_flag_off)) *% types.CoPower.power_active_stride;
        const mod_ptr = mem.readU32(types.addr.co_data_table +% types.CoPower.unit_mod_table_off +% co_off +% power_active_off +% @as(u32, utype) *% 4);
        const unit_heal_mod: i32 = mem.readI8(mod_ptr +% 0x4);
        const co_heal_bonus: i32 = mem.readU8(types.addr.co_data_table +% co_off +% power_active_off +% types.CoPower.heal_bonus_off);
        const heal_amount: u16 = @truncate(@as(u32, @bitCast(unit_heal_mod + co_heal_bonus + 2)));
        const pay_flag: u8 = @truncate(1 -% mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.neutral_hq_flag_off));

        if (mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell) == 0) {
            _ = resupplyUnitAmmoNative(uptr, 0);
            _ = resupplyUnitFuelNative(uptr, 0);
            _ = repairUnitHpNative(uptr, heal_amount, pay_flag);
            continue;
        }

        const prev_gold = mem.readU32(ent +% @offsetOf(types.UnitEntity, "gold"));
        const supply_cost = resupplyUnitAmmoNative(uptr, 0) +% resupplyUnitFuelNative(uptr, 0);
        const repair_cost = repairUnitHpNative(uptr, heal_amount, pay_flag);
        if (supply_cost == 0 and repair_cost == 0) continue;

        var apply_to_army: u8 = 0;
        var delta: u32 = supply_cost;
        if (repair_cost != 0) {
            apply_to_army = 1;
            mem.writeU32(ent +% @offsetOf(types.UnitEntity, "gold"), prev_gold);
            delta = repair_cost;
        }
        ui.spawnFundsDeltaTickProcNative(tx, ty, delta, apply_to_army);

        const cur_idx = mem.readI16(types.addr.active_proc_idx);
        const cur_slot = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, cur_idx) *% @as(i32, types.proc_slot_stride)));
        mem.writeU16(cur_slot +% @offsetOf(types.ProcSlot, "state38"), idx +% 1);
        return;
    }

    if (idx == 0x33) {
        markActiveProcStateDoneNative();
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x0802A673);
    }
}

/// Step turn-start property repair proc (`0x0802A334`).
pub fn stepTurnStartPropertyRepairProc() callconv(.c) void {
    if (!abi.enter(0x0802A334)) return;
    if (comptime hal.config.is_native) {
        stepTurnStartPropertyRepairProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[0] = abi.read32(0x0802A430);
            if (!proc.allocProcSlotCall(0x0802A347)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x0802A434);
            rt.r[0] = abi.read32(0x0802A438);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x38);
            rt.r[8] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.r[5] = abi.read32(0x0802A43C);
            rt.r[10] = rt.r[5];
            continue :blk 8;
        },
        6 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(5);
            rt.r[5] = rt.r[8];
            rt.cpuSub(null, rt.r[5], 0x33, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x0802A440);
            rt.r[0] = abi.read32(0x0802A444);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(markActiveProcStateDone, 0x0802A66B)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[6] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802A684);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0802A673)) return;
            continue :blk 6;
        },
        13 => {
            abi.fetches(9);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            continue :blk 13;
        },
        15 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x0802A448);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read8(rt.r[4] +% 0x3);
            abi.setRegNz(&rt.r[1], rt.r[7] << 1);
            rt.r[2] = abi.read32(0x0802A44C);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[4] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read32(0x0802A450);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xE0);
            rt.r[1] = abi.read32(0x0802A454);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(3);
            continue :blk 8;
        },
        17 => {
            abi.fetches(3);
            continue :blk 13;
        },
        18 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x0802A458);
            abi.setRegNz(&rt.r[1], 0x1F);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x24, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(3);
            continue :blk 13;
        },
        20 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x0802A45C);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(3);
            continue :blk 23;
        },
        22 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(resupplyUnitAmmo, 0x0802A3F5)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x0802A548);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = rt.r[10];
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[9] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(resupplyUnitAmmo, 0x0802A507)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(resupplyUnitFuel, 0x0802A3FD)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(resupplyUnitFuel, 0x0802A511)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(20);
            rt.r[3] = abi.read32(0x0802A460);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.r[5] = abi.read32(0x0802A464);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[6] = rt.r[10];
            rt.r[6] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[7], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[5] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(0x0802A468);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        27 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[6] = abi.read32(0x0802A54C);
            rt.r[12] = rt.r[6];
            rt.r[7] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 2);
            rt.r[0] = abi.read32(0x0802A548);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[10];
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[7] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(0x0802A550);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            continue :blk 32;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[6], 0x92);
            abi.setRegNz(&rt.r[6], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            continue :blk 32;
        },
        30 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 33;
        },
        31 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 33;
        },
        32 => {
            abi.fetches(26);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[6] = abi.read32(0x0802A4B4);
            rt.r[7] = abi.read32(0x0802A4B8);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[2] = rt.r[10];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read8(rt.r[3] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[7] << 7);
            rt.r[0] = abi.read32(0x0802A4BC);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.r[12] = rt.r[0];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        33 => {
            abi.fetches(26);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x0802A598);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = rt.r[10];
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[7], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[0] << 7);
            rt.r[0] = abi.read32(0x0802A59C);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.r[12] = rt.r[0];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        34 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[3] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 38;
        },
        35 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 38;
        },
        36 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[3] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 39;
        },
        37 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 39;
        },
        38 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(repairUnitHp, 0x0802A4E9)) return;
            continue :blk 40;
        },
        39 => {
            abi.fetches(20);
            rt.r[2] = abi.read32(0x0802A634);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(repairUnitHp, 0x0802A5CB)) return;
            continue :blk 41;
        },
        40 => {
            abi.fetches(3);
            continue :blk 13;
        },
        41 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        42 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 43;
        },
        43 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[12] = rt.r[6];
            rt.r[6] = abi.read32(0x0802A638);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        44 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.r[12] = rt.r[7];
            rt.r[0] = abi.read32(0x0802A63C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[10];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[7] = rt.r[9];
            abi.write32(rt.r[0] +% 0x0, rt.r[7]);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 45;
        },
        45 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(0x0802A640);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read8(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[4] = abi.read8(rt.r[4] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            rt.r[1] = abi.read32(0x0802A644);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[5], true);
            rt.r[0] = rt.r[13];
            rt.r[3] = rt.r[12];
            if (!abi.call(ui.spawnFundsDeltaTickProc, 0x0802A61D)) return;
            continue :blk 46;
        },
        46 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x0802A648);
            rt.r[0] = abi.read32(0x0802A64C);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[1]));
            continue :blk 7;
        },
        else => unreachable,
    }
}

/// Step turn-start APC cargo/adjacent resupply proc over active army units (`0x0802A8A4`).
pub fn stepTurnStartApcResupplyProcNative() void {
    rt.r[0] = types.addr.funds_delta_tick_proc_def;
    _ = callAbiPreservingLr(proc.func_08013B70, 0x0802A8AD);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    const active_idx = mem.readI16(types.addr.active_proc_idx);
    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, active_idx) *% @as(i32, types.proc_slot_stride)));
    var idx: u16 = mem.readU16(slot_addr +% @offsetOf(types.ProcSlot, "state38"));

    while (idx <= 0x32) : (idx +%= 1) {
        const u_idx = mem.readU16(types.addr.active_army_unit_base) +% idx;
        const uptr = mem.unitRecordAddr(mem.unitListBase(), u_idx);
        const utype = mem.readU8(uptr);
        if (utype == 0 or (mem.readU8(uptr +% @offsetOf(types.UnitRecord, "status")) & 0x9) != 0) continue;

        if (utype == 0x16 and applyResupplyFnAndNotifyNative(uptr, 0x0802A7A5)) {
            const cur_idx = mem.readI16(types.addr.active_proc_idx);
            const cur_slot = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, cur_idx) *% @as(i32, types.proc_slot_stride)));
            mem.writeU16(cur_slot +% @offsetOf(types.ProcSlot, "state38"), idx +% 1);
            return;
        }
        if (hasAdjacentActiveArmySupplierNative(uptr) and applyResupplyFnAndNotifyNative(uptr, 0x0802A785)) {
            const cur_idx = mem.readI16(types.addr.active_proc_idx);
            const cur_slot = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, cur_idx) *% @as(i32, types.proc_slot_stride)));
            mem.writeU16(cur_slot +% @offsetOf(types.ProcSlot, "state38"), idx +% 1);
            return;
        }
    }

    if (idx == 0x33) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x0802A973);
    }
}

/// Step turn-start APC resupply proc (`0x0802A8A4`).
pub fn stepTurnStartApcResupplyProc() callconv(.c) void {
    if (!abi.enter(0x0802A8A4)) return;
    if (comptime hal.config.is_native) {
        stepTurnStartApcResupplyProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[0] = abi.read32(0x0802A90C);
            if (!proc.allocProcSlotCall(0x0802A8AD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0802A910);
            rt.r[0] = abi.read32(0x0802A914);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[5] = abi.read16(rt.r[0] +% 0x38);
            rt.cpuSub(null, rt.r[5], 0x32, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.r[7] = abi.read32(0x0802A918);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x33, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0802A91C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802A978);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0802A973)) return;
            continue :blk 2;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x32, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x16, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = abi.read32(0x0802A920);
            if (!abi.call(applyResupplyFnAndNotify, 0x0802A8FF)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(hasAdjacentActiveArmySupplier, 0x0802A92B)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802A914);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            continue :blk 17;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = abi.read32(0x0802A954);
            if (!abi.call(applyResupplyFnAndNotify, 0x0802A939)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[1]));
            continue :blk 5;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0802A958);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            continue :blk 17;
        },
        else => unreachable,
    }
}

/// Save `unit_move_origin` (`0x0300_41DC`) 4-byte coordinates into `saved_unit_move_origin` (`0x0802D6F4`).
pub fn saveUnitMoveOriginNative() void {
    const src = types.addr.unit_move_origin;
    const dst = types.addr.saved_unit_move_origin;
    mem.writeU16(dst, mem.readU16(src));
    mem.writeU16(dst +% 2, mem.readU16(src +% 2));
}

/// Save `unit_move_origin` into `saved_unit_move_origin` (`0x0802D6F4`).
pub fn saveUnitMoveOrigin() callconv(.c) void {
    if (!abi.enter(0x0802D6F4)) return;
    if (comptime hal.config.is_native) {
        saveUnitMoveOriginNative();
        abi.retLr();
        return;
    }
    abi.fetches(9);
    rt.r[2] = abi.read32(0x0802D704);
    rt.r[1] = abi.read32(0x0802D708);
    rt.r[0] = abi.read16(rt.r[1] +% 0x0);
    abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
    rt.r[0] = abi.read16(rt.r[1] +% 0x2);
    abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]);
}

/// Restore `unit_move_origin` (`0x0300_41DC`) 4-byte coordinates from `saved_unit_move_origin` (`0x0802D70C`).
pub fn restoreUnitMoveOriginNative() void {
    const src = types.addr.saved_unit_move_origin;
    const dst = types.addr.unit_move_origin;
    mem.writeU16(dst, mem.readU16(src));
    mem.writeU16(dst +% 2, mem.readU16(src +% 2));
}

/// Restore `unit_move_origin` from `saved_unit_move_origin` (`0x0802D70C`).
pub fn restoreUnitMoveOrigin() callconv(.c) void {
    if (!abi.enter(0x0802D70C)) return;
    if (comptime hal.config.is_native) {
        restoreUnitMoveOriginNative();
        abi.retLr();
        return;
    }
    abi.fetches(9);
    rt.r[2] = abi.read32(0x0802D71C);
    rt.r[1] = abi.read32(0x0802D720);
    rt.r[0] = abi.read16(rt.r[1] +% 0x0);
    abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
    rt.r[0] = abi.read16(rt.r[1] +% 0x2);
    abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]);
}

inline fn unitIdAtMoveTarget() u8 {
    const ws = mem.cameraStateAddr();
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty));
    return mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, @as(u32, row_off) +% tx));
}

/// Return `0` if active army has at least one unit in slots `1..50`, else `2` (`0x0802D9D4`).
pub fn menuHasActiveArmyUnitsNative() u8 {
    const unit_list = mem.unitListBase();
    const base: u32 = mem.readU16(types.addr.active_army_unit_base);
    var idx: u32 = 1;
    while (idx <= types.army_unit_slot_count) : (idx += 1) {
        if (mem.readU8(mem.unitRecordAddr(unit_list, base +% idx)) != 0) return 0;
    }
    return 2;
}

/// Menu predicate: active army has units (`0x0802D9D4`).
pub fn menuHasActiveArmyUnits() callconv(.c) void {
    if (!abi.enter(0x0802D9D4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuHasActiveArmyUnitsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[3] = abi.read32(0x0802DA20);
            rt.r[4] = abi.read32(0x0802DA24);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x33, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        7 => {
            abi.fetches(12);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Return `0` if active unit can join with unit at `unit_move_target`, else `1` (`0x0802DA6C`).
pub fn menuCanJoinAtTargetTileNative() u8 {
    const target_id = unitIdAtMoveTarget();
    if (target_id == 0) return 1;
    const target_unit = mem.unitRecordAddr(mem.unitListBase(), target_id);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    return if (canJoinUnitsNative(active_unit, target_unit)) 0 else 1;
}

/// Menu predicate: Join action at target tile (`0x0802DA6C`).
pub fn menuCanJoinAtTargetTile() callconv(.c) void {
    if (!abi.enter(0x0802DA6C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanJoinAtTargetTileNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x0802DAB0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0802DAB4);
            rt.r[0] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0802DAB8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0802DABC);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0802DAC0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(canJoinUnits, 0x0802DAA5)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Return `0` if active unit can capture at `unit_move_target` (and is not joining or loading), else `1` (`0x0802DACC`).
pub fn menuCanCaptureAtTargetTileNative() u8 {
    if (menuCanJoinAtTargetTileNative() == 0) return 1;
    if (menuCanLoadAtTargetTileNative() == 0) return 1;
    map.fillReachabilityGridNative(0xFF);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, ty) << 2));
    mem.writeU8(row_ptr +% tx, 0);
    return if (collectCaptureTargetsInRangeNative() != 0) 0 else 1;
}

/// Menu predicate: Capture action at target tile (`0x0802DACC`).
pub fn menuCanCaptureAtTargetTile() callconv(.c) void {
    if (!abi.enter(0x0802DACC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanCaptureAtTargetTileNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(menuCanJoinAtTargetTile, 0x0802DAD3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(menuCanLoadAtTargetTile, 0x0802DADD)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            if (!abi.call(map.fillReachabilityGrid, 0x0802DAE9)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x0802DB08);
            rt.r[1] = abi.read32(0x0802DB0C);
            rt.r[3] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(collectCaptureTargetsInRange, 0x0802DB01)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 2;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Return `0` when `co_enabled != 0`, capture is available, and active army `co_id == 4` (Sami), else `1` (`0x0802DB18`).
pub fn menuCanCaptureSamiNative() u8 {
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) == 0) return 1;
    if (menuCanCaptureAtTargetTileNative() != 0) return 1;
    const army_slot = mem.readU16(types.addr.active_cursor_state);
    const co_id = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), army_slot) +% types.UnitEntity.co_id_off);
    return if (co_id == 4) 0 else 1;
}

/// Menu predicate: Sami Capture action (`0x0802DB18`).
pub fn menuCanCaptureSami() callconv(.c) void {
    if (!abi.enter(0x0802DB18)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanCaptureSamiNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0802DB44);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(menuCanCaptureAtTargetTile, 0x0802DB27)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0802DB48);
            rt.r[0] = abi.read32(0x0802DB4C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Return `0` when capture is available and (`co_enabled == 0` or `co_id != 4`), else `1` (`0x0802DB58`).
pub fn menuCanCaptureNonSamiNative() u8 {
    if (menuCanCaptureAtTargetTileNative() != 0) return 1;
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) == 0) return 0;
    const army_slot = mem.readU16(types.addr.active_cursor_state);
    const co_id = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), army_slot) +% types.UnitEntity.co_id_off);
    return if (co_id == 4) 1 else 0;
}

/// Menu predicate: Non-Sami Capture action (`0x0802DB58`).
pub fn menuCanCaptureNonSami() callconv(.c) void {
    if (!abi.enter(0x0802DB58)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanCaptureNonSamiNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(menuCanCaptureAtTargetTile, 0x0802DB5F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802DB84);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0802DB88);
            rt.r[0] = abi.read32(0x0802DB8C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Return `0` if active unit can attack from `unit_move_target` (enabled Fire), else `1` (`0x0802DB98`).
pub fn menuCanDirectAttackFromTargetTileNative() u8 {
    const dir_sum: u32 = @as(u32, mem.readU8(types.addr.action_selected_dir_pair +% 1)) +%
        @as(u32, mem.readU8(types.addr.action_selected_dir_pair));
    if (dir_sum != 0) return 1;
    if (unitIdAtMoveTarget() != 0) return 1;

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const min_range = mem.readU8(types.UnitStats.entryAddr(mem.readU8(active_unit)) +% types.UnitStats.min_range_off);
    if (mem.readU32(types.addr.unit_move_target) != mem.readU32(types.addr.unit_move_origin)) {
        if (min_range != 1) return 1;
    }
    if (min_range == 0) return 1;

    map.fillReachabilityGridNative(0xFF);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    pathfinding.markUnitAttackRangeRingNative(tx, ty, active_unit);
    return if (collectAttackTargetsInRangeNative() == 0) 1 else 0;
}

/// Menu predicate: Fire action from target tile (`0x0802DB98`).
pub fn menuCanDirectAttackFromTargetTile() callconv(.c) void {
    if (!abi.enter(0x0802DB98)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanDirectAttackFromTargetTileNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x0802DC18);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0802DC1C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0802DC20);
            rt.r[4] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[4] = abi.read32(0x0802DC24);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[1] = abi.read32(0x0802DC28);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(0x0802DC2C);
            rt.r[4] = abi.read32(0x0802DC30);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            if (!abi.call(map.fillReachabilityGrid, 0x0802DBFF)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0802DC20);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            if (!abi.call(pathfinding.markUnitAttackRangeRing, 0x0802DC0B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(collectAttackTargetsInRange, 0x0802DC0F)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Return `2` (greyed) for unmoved indirect unit (`min_range > 1`) on empty tile with no targets, else `1` (`0x0802DC3C`).
pub fn menuCanIndirectAttackFromOriginNative() u8 {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const min_range = mem.readU8(types.UnitStats.entryAddr(mem.readU8(active_unit)) +% types.UnitStats.min_range_off);
    if (min_range == 1) return 1;
    if (unitIdAtMoveTarget() != 0) return 1;
    if (mem.readU32(types.addr.unit_move_target) != mem.readU32(types.addr.unit_move_origin)) return 1;
    if (min_range == 0) return 1;

    map.fillReachabilityGridNative(0xFF);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    pathfinding.markUnitAttackRangeRingNative(tx, ty, active_unit);
    return if (collectAttackTargetsInRangeNative() == 0) 2 else 1;
}

/// Menu predicate: disabled indirect Fire from origin (`0x0802DC3C`).
pub fn menuCanIndirectAttackFromOrigin() callconv(.c) void {
    if (!abi.enter(0x0802DC3C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanIndirectAttackFromOriginNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[2] = abi.read32(0x0802DCA0);
            rt.r[5] = abi.read32(0x0802DCA4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x10);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0802DCA8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x0802DCAC);
            rt.r[6] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[6] = abi.read32(0x0802DCB0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x0802DCB4);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            if (!abi.call(map.fillReachabilityGrid, 0x0802DC89)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            if (!abi.call(pathfinding.markUnitAttackRangeRing, 0x0802DC93)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(collectAttackTargetsInRange, 0x0802DC97)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 1;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Return `0` for unmoved unit (`min_range != 1`) on empty tile when fog-hidden targets exist in range, else `1` (`0x0802DCC0`).
pub fn menuCanIndirectAttackFogTargetNative() u8 {
    if (unitIdAtMoveTarget() != 0) return 1;
    if (mem.readU32(types.addr.unit_move_target) != mem.readU32(types.addr.unit_move_origin)) return 1;

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const min_range = mem.readU8(types.UnitStats.entryAddr(mem.readU8(active_unit)) +% types.UnitStats.min_range_off);
    if (min_range == 1) return 1;

    map.fillReachabilityGridNative(0xFF);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    pathfinding.markUnitAttackRangeRingNative(tx, ty, active_unit);
    return if (collectFogHiddenTargetsInRangeNative() == 0) 1 else 0;
}

/// Menu predicate: indirect Fire on fog-hidden target (`0x0802DCC0`).
pub fn menuCanIndirectAttackFogTarget() callconv(.c) void {
    if (!abi.enter(0x0802DCC0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanIndirectAttackFogTargetNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x0802DD04);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x0802DD08);
            rt.r[0] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[3] = abi.read32(0x0802DD0C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x0802DD10);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x0802DD14);
            rt.r[0] = abi.read32(0x0802DD18);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x10);
            continue :blk 1;
        },
        5 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0802DD54);
            rt.r[5] = abi.read32(0x0802DD58);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            if (!abi.call(map.fillReachabilityGrid, 0x0802DD39)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            if (!abi.call(pathfinding.markUnitAttackRangeRing, 0x0802DD43)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(collectFogHiddenTargetsInRange, 0x0802DD47)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Return `0` if active unit can load into transport at `unit_move_target`, else `1` (`0x0802DD5C`).
pub fn menuCanLoadAtTargetTileNative() u8 {
    const tx = mem.readI16(types.addr.unit_move_target);
    const ty = mem.readI16(types.addr.unit_move_target +% 2);
    return if (map.canActiveUnitLoadAtTileNative(tx, ty) == 1) 0 else 1;
}

/// Menu predicate: Load action at target tile (`0x0802DD5C`).
pub fn menuCanLoadAtTargetTile() callconv(.c) void {
    if (!abi.enter(0x0802DD5C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanLoadAtTargetTileNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0802DD78);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(map.canActiveUnitLoadAtTile, 0x0802DD6D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

/// Return `0` if active transport can unload cargo slot 0 at `unit_move_target`, else `1` (`0x0802DD84`).
pub fn menuCanUnloadCargoSlot0Native() u8 {
    if (menuCanLoadAtTargetTileNative() == 0) return 1;
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const tx = mem.readI16(types.addr.unit_move_target);
    const ty = mem.readI16(types.addr.unit_move_target +% 2);
    return if (map.canTransportUnloadSlot0Native(active_unit, tx, ty) == 1) 0 else 1;
}

/// Menu predicate: Unload cargo slot 0 (`0x0802DD84`).
pub fn menuCanUnloadCargoSlot0() callconv(.c) void {
    if (!abi.enter(0x0802DD84)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanUnloadCargoSlot0Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(menuCanLoadAtTargetTile, 0x0802DD8B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0802DDB0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0802DDB4);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[3], 0x2);
            rt.r[2] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            if (!abi.call(map.canTransportUnloadSlot0, 0x0802DDA3)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 2;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Return `0` if active transport can unload cargo slot 1 at `unit_move_target`, else `1` (`0x0802DDC0`).
pub fn menuCanUnloadCargoSlot1Native() u8 {
    if (menuCanLoadAtTargetTileNative() == 0) return 1;
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const tx = mem.readI16(types.addr.unit_move_target);
    const ty = mem.readI16(types.addr.unit_move_target +% 2);
    return if (map.canTransportUnloadSlot1Native(active_unit, tx, ty) == 1) 0 else 1;
}

/// Menu predicate: Unload cargo slot 1 (`0x0802DDC0`).
pub fn menuCanUnloadCargoSlot1() callconv(.c) void {
    if (!abi.enter(0x0802DDC0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanUnloadCargoSlot1Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(menuCanLoadAtTargetTile, 0x0802DDC7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0802DDEC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0802DDF0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[3], 0x2);
            rt.r[2] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            if (!abi.call(map.canTransportUnloadSlot1, 0x0802DDDF)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 2;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Return `0` if active unit can supply adjacent allies from `unit_move_target`, else `1` (`0x0802DDFC`).
pub fn menuCanSupplyFromTargetTileNative() u8 {
    if (menuCanJoinAtTargetTileNative() == 0) return 1;
    if (menuCanLoadAtTargetTileNative() == 0) return 1;
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    if (!hasUnitCapabilityNative(active_unit)) return 1;

    map.fillReachabilityGridNative(0xFF);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    pathfinding.markOrthogonalNeighborsReachableNative(tx, ty);
    return if (collectSupplyTargetsInRangeNative() != 0) 0 else 1;
}

/// Menu predicate: Supply action at target tile (`0x0802DDFC`).
pub fn menuCanSupplyFromTargetTile() callconv(.c) void {
    if (!abi.enter(0x0802DDFC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanSupplyFromTargetTileNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(menuCanJoinAtTargetTile, 0x0802DE03)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(menuCanLoadAtTargetTile, 0x0802DE0D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0802DE3C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(hasUnitCapability, 0x0802DE1B)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            if (!abi.call(map.fillReachabilityGrid, 0x0802DE27)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0802DE40);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            if (!abi.call(pathfinding.markOrthogonalNeighborsReachable, 0x0802DE31)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(collectSupplyTargetsInRange, 0x0802DE35)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 2;
        },
        12 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Return `0` if active unit is a surfaced Submarine (`unit_type == 0x18`, not submerged, not joining/loading), else `1` (`0x0802DE4C`).
pub fn menuCanSubmergeSubmarineNative() u8 {
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    if (mem.readU8(active_unit) != 0x18) return 1;
    if ((mem.readU8(active_unit +% @offsetOf(types.UnitRecord, "status")) & types.UnitRecord.status_submerged_mask) != 0) return 1;
    if (menuCanJoinAtTargetTileNative() == 0) return 1;
    if (menuCanLoadAtTargetTileNative() == 0) return 1;
    return 0;
}

/// Menu predicate: Submerge (Dive) action (`0x0802DE4C`).
pub fn menuCanSubmergeSubmarine() callconv(.c) void {
    if (!abi.enter(0x0802DE4C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanSubmergeSubmarineNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0802DE7C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x18, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(menuCanJoinAtTargetTile, 0x0802DE67)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(menuCanLoadAtTargetTile, 0x0802DE71)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Return `0` if active unit has submerged bit `0x20` set and is not joining or loading, else `1` (`0x0802DE88`).
pub fn menuCanSurfaceSubmarineNative() u8 {
    if (menuCanJoinAtTargetTileNative() == 0) return 1;
    if (menuCanLoadAtTargetTileNative() == 0) return 1;
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    return if ((mem.readU8(active_unit +% @offsetOf(types.UnitRecord, "status")) & types.UnitRecord.status_submerged_mask) != 0) 0 else 1;
}

/// Menu predicate: Surface (Rise) action (`0x0802DE88`).
pub fn menuCanSurfaceSubmarine() callconv(.c) void {
    if (!abi.enter(0x0802DE88)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = menuCanSurfaceSubmarineNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(menuCanJoinAtTargetTile, 0x0802DE8F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(menuCanLoadAtTargetTile, 0x0802DE99)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0802DEB0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 2;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}

test "entity table stride matches unit palette offset math" {
    try std.testing.expectEqual(@as(u32, 0x68), entity_stride);
    try std.testing.expectEqual(@as(u32, 5000), clampArmyFunds(2000, 3000));
    try std.testing.expectEqual(types.max_army_funds, clampArmyFunds(999_000, 999));
    try std.testing.expectEqual(types.max_army_funds, clampArmyFunds(999_500, 1000));
    try std.testing.expectEqual(@as(usize, 256), types.unit_record_count);
    try std.testing.expectEqual(@as(u32, 0x0300_3570), types.addr.unit_active_count);
    try std.testing.expectEqual(@as(u32, 0x0300_4348), types.addr.army_alive_table);
}

test "unit native-signature helpers have typed non-register Zig signatures" {
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(addArmyFundsNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 0), @typeInfo(@TypeOf(clearAllUnitSlotsNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 0), @typeInfo(@TypeOf(countAliveArmiesNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(countAliveArmiesNative)).@"fn".return_type.? == u8);
    try std.testing.expect(@typeInfo(@TypeOf(hasUnitCapabilityNative)).@"fn".return_type.? == bool);
    try std.testing.expect(@typeInfo(@TypeOf(createAndRegisterUnitNative)).@"fn".return_type.? == u32);
    try std.testing.expectEqual(@as(usize, 3), @typeInfo(@TypeOf(createAndRegisterUnitNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(canArmyTransportUnitNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(canArmyTransportUnitNative)).@"fn".return_type.? == bool);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(canUnitLoadUnitNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(canUnitLoadUnitNative)).@"fn".return_type.? == bool);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(canSupplyUnitAtTileNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(canSupplyUnitAtTileNative)).@"fn".return_type.? == bool);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(canJoinUnitsNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(canJoinUnitsNative)).@"fn".return_type.? == bool);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(canTransportCarryTypeNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(canTransportCarryTypeNative)).@"fn".return_type.? == bool);
    try std.testing.expectEqual(@as(usize, 1), @typeInfo(@TypeOf(countArmyUnitsNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(countArmyUnitsNative)).@"fn".return_type.? == u32);
    try std.testing.expectEqual(@as(usize, 0), @typeInfo(@TypeOf(resetActiveArmyUnitActedFlagsNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(resetActiveArmyUnitActedFlagsNative)).@"fn".return_type.? == void);
    try std.testing.expectEqual(@as(u8, 10), computeCaptureIncrement(100, 0));
    try std.testing.expectEqual(@as(u8, 15), computeCaptureIncrement(100, 7)); // Sami 1.5x
    try std.testing.expectEqual(@as(u8, 7), computeCaptureIncrement(50, 7));
    try std.testing.expect(!advanceCaptureProgress(10, 9).captured);
    try std.testing.expectEqual(@as(u8, 19), advanceCaptureProgress(10, 9).pts);
    try std.testing.expect(advanceCaptureProgress(10, 10).captured);
    try std.testing.expectEqual(@as(u8, 0), advanceCaptureProgress(10, 10).pts);
    try std.testing.expect(@TypeOf(spendArmyFundsNative) == fn (u16, u32) void);
    try std.testing.expect(@TypeOf(consumeUnitFuelNative) == fn (u32, u8) void);
    try std.testing.expect(@TypeOf(armyHasHqNative) == fn (u8) bool);
    try std.testing.expect(@TypeOf(areArmiesHostileNative) == fn (u16, u16) bool);
    try std.testing.expect(@TypeOf(isUnitAlliedWithActiveArmyNative) == fn (i16) bool);
    try std.testing.expect(@TypeOf(areUnitsSameTeamNative) == fn (i16, i16) bool);
    try std.testing.expect(@TypeOf(isUnitAlliedWithTileOwnerNative) == fn (u16, u8) bool);
    try std.testing.expect(@TypeOf(resupplyUnitAmmoNative) == fn (u32, u8) u32);
    try std.testing.expect(@TypeOf(resupplyUnitFuelNative) == fn (u32, u8) u32);
    try std.testing.expect(@TypeOf(repairUnitHpNative) == fn (u32, u16, u8) u32);
    try std.testing.expect(@TypeOf(resupplyTransportCargoNative) == fn (u32) u32);
    try std.testing.expect(@TypeOf(isArmyAliveNative) == fn (u8) u8);
    try std.testing.expect(@TypeOf(getArmyTeamRelationNative) == fn (u16, u16) u16);
    try std.testing.expect(@TypeOf(hasOtherHumanTeammateNative) == fn (u16) u8);
    try std.testing.expect(@TypeOf(hasMultipleHostileHumanTeamsNative) == fn (u32) u8);
    try std.testing.expect(@TypeOf(findFirstHumanArmyNative) == fn () u8);
    try std.testing.expect(@TypeOf(reviveAlliedDefeatedArmiesNative) == fn () void);
    try std.testing.expect(@TypeOf(clearArmyProductionFlagsNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(unloadCargoSlotNative) == fn (i16) void);
    try std.testing.expect(@TypeOf(executeUnitJoinNative) == fn () void);
    try std.testing.expect(@TypeOf(rebuildArmyEnemyMasksNative) == fn () void);
    try std.testing.expect(@TypeOf(resetAllArmyEntitiesNative) == fn () void);
    try std.testing.expect(@TypeOf(hasAnyHumanArmyWithFlag40Native) == fn () u8);
    try std.testing.expect(@TypeOf(noopUnitHookNative) == fn () void);
    try std.testing.expect(@TypeOf(consumeActiveUnitMoveFuelNative) == fn () void);
    try std.testing.expect(@TypeOf(spawnUnitAndRefreshMapNative) == fn (i16, i16, i16) u8);
    try std.testing.expect(@TypeOf(copyArmyUnitSliceNative) == fn (u32, u32) void);
    try std.testing.expect(@TypeOf(pickRandomAllowedCoIdNative) == fn () u8);
    try std.testing.expect(@TypeOf(noopArmyScoreHookNative) == fn () void);
    try std.testing.expect(@TypeOf(beginActiveArmyTurnStateNative) == fn () void);
    try std.testing.expect(@TypeOf(initAllArmyEntitiesAndCountsNative) == fn () void);
    try std.testing.expect(@TypeOf(collectAttackTargetsInRangeNative) == fn () i32);
    try std.testing.expect(@TypeOf(collectFogHiddenTargetsInRangeNative) == fn () i32);
    try std.testing.expect(@TypeOf(collectCaptureTargetsInRangeNative) == fn () i32);
    try std.testing.expect(@TypeOf(collectLoadableTransportsInRangeNative) == fn () i32);
    try std.testing.expect(@TypeOf(collectSupplyTargetsInRangeNative) == fn () i32);
    try std.testing.expect(@TypeOf(commitActiveUnitWaitActionNative) == fn () void);
    try std.testing.expect(@TypeOf(commitActiveUnitPostMoveFlagsNative) == fn () void);
    try std.testing.expect(@TypeOf(commitActiveUnitLoadActionNative) == fn () void);
    try std.testing.expect(@TypeOf(advanceTurnWeatherAndResetUnitsNative) == fn () void);
    try std.testing.expect(@TypeOf(destroyUnitAndCargoNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(purchaseAndSpawnUnitAtTileNative) == fn (i16, i16, i16) u32);
    try std.testing.expect(@TypeOf(reorderUnitsByArmyOrderNative) == fn (u8, u8, u8, u8) void);
    try std.testing.expect(@TypeOf(fillEmptyArmySlotsWithRandomAiCosNative) == fn () void);
    try std.testing.expect(@TypeOf(awardUnitCaptureOrTurnBonusNative) == fn (u8, u8) void);
    try std.testing.expect(@TypeOf(awardArmyParDaysBonusNative) == fn (u8, i8) void);
    try std.testing.expect(@TypeOf(commitActiveUnitCaptureActionNative) == fn () void);
    try std.testing.expect(@TypeOf(canSelectFreeTargetTileNative) == fn () bool);
    try std.testing.expect(@TypeOf(playFootUnitUnloadSfxNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(markActiveProcStateDoneNative) == fn () void);
    try std.testing.expect(@TypeOf(hasActiveArmySupplierAtTileNative) == fn (i16, i16) bool);
    try std.testing.expect(@TypeOf(hasAdjacentActiveArmySupplierNative) == fn (u32) bool);
    try std.testing.expect(@TypeOf(applyResupplyFnAndNotifyNative) == fn (u32, u32) bool);
    try std.testing.expect(@TypeOf(destroyUnitWithAnimNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stepDefeatedArmyUnitDestroyProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(commitUnloadActionProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initApcSupplyTargetsNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stepApcManualSupplyProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stepTurnStartPropertyRepairProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepTurnStartApcResupplyProcNative) == fn () void);
    try std.testing.expect(@TypeOf(saveUnitMoveOriginNative) == fn () void);
    try std.testing.expect(@TypeOf(restoreUnitMoveOriginNative) == fn () void);
    try std.testing.expect(@TypeOf(menuHasActiveArmyUnitsNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanJoinAtTargetTileNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanCaptureAtTargetTileNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanCaptureSamiNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanCaptureNonSamiNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanDirectAttackFromTargetTileNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanIndirectAttackFromOriginNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanIndirectAttackFogTargetNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanLoadAtTargetTileNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanUnloadCargoSlot0Native) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanUnloadCargoSlot1Native) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanSupplyFromTargetTileNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanSubmergeSubmarineNative) == fn () u8);
    try std.testing.expect(@TypeOf(menuCanSurfaceSubmarineNative) == fn () u8);
}
