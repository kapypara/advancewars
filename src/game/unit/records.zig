//! Lifted Advance Wars entity/unit overlay, palette & badge helpers (`0x08019970..0x08021DF8`).

const std = @import("std");
const state = @import("../state.zig");
const rt = @import("runtime");
const legacy_clusters = @import("../legacy_clusters.zig");
const abi = @import("../abi.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const co = @import("../co.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const pathfinding = @import("../pathfinding.zig");
const proc = @import("../proc.zig");
const cutscene = @import("../cutscene.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state_mod = @import("../state.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const turn = @import("../turn.zig");

const facade = @import("../unit.zig");
const shared = @import("shared.zig");

/// Typed cross-module bridge looking up a unit stats/data record (`unitBgVramTilesUploadAbi`).
pub inline fn lookupUnitRecordCall(comptime ret_addr: u32) bool {
    return abi.call(facade.overlay.unitBgVramTilesUploadAbi, ret_addr);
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


/// Compute property capture progress increment for unit `hp` and CO `capture_speed_shift`.
pub fn computeCaptureIncrement(hp: u8, co_capture_shift: i8) u8 {
    const vis: i32 = battle.damage.visualHp(hp);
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
        @as(u16, @truncate(@as(u32, @intCast(battle.damage.visualHp(hp))) *% mem.readU16(stats +% types.UnitStats.ammo_cost_off)));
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
    const unit_cost: u32 = if (hp == 0) 0 else @as(u16, @truncate(@as(u32, @intCast(battle.damage.visualHp(hp)))));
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
    const final_hp: u8 = if (hp_end == 0) 0 else @truncate(@as(u32, @intCast(battle.damage.visualHp(hp_end) * 10)));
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
            legacy_clusters.pushRegs(&.{ 4, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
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
            legacy_clusters.pushRegs(&.{ 4, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            legacy_clusters.pushRegs(&.{ 4, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            legacy_clusters.pushRegs(&.{ 4, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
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
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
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
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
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
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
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
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
        if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x08024301)) return;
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
            legacy_clusters.pushRegs(&.{ 4, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
        shared.joinUnitDispHp(mem.readU8(target_ptr +% 4) & 0x7F) +%
            shared.joinUnitDispHp(mem.readU8(active_ptr +% 4) & 0x7F),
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
    _ = shared.callAbiPreservingLr(turn.missions.spawnBattleUnitAnimSlotProc, 0x080241B7);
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
    if (!abi.call(turn.missions.spawnBattleUnitAnimSlotProc, 0x080241B7)) return;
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
    map.cursor_fog.refreshMapFogAndDisplayNative();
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
        if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x080242D3)) return;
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
    legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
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
        legacy_clusters.ldmRegs(0, &.{ 5, 6, 7 });
        legacy_clusters.stmRegs(1, &.{ 5, 6, 7 });
        rt.cpuAdd(&rt.r[3], rt.r[3], 0xC, true);
        rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
        rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
        rt.cpuSub(null, rt.r[4], 0x0, true);
        if (!(rt.CPU_N == rt.CPU_V)) break;
    }
    abi.fetches(5);
    legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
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
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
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
            if (!abi.call(math.advanceRngAbi, 0x080247C7)) return;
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
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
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

    map.terrain.updateArmyFogViewerMasksNative();
    map.terrain.grantActiveArmyTurnIncomeNative();

    rt.r[0] = mem.readU16(types.addr.active_cursor_state);
    _ = shared.callAbiPreservingLr(state.init.stateUploadMapBgPaletteSlotAbi, 0x08024DE9);
    rt.r[0] = mem.readU16(types.addr.active_cursor_state);
    _ = shared.callAbiPreservingLr(facade.overlay.unitArmyPaletteUploadAbi, 0x08024DEF);

    if (mem.readU16(types.addr.day_counter) == 1) {
        const cur_slot = mem.readU16(types.addr.active_cursor_state);
        if (armyHasHqNative(@truncate(cur_slot))) {
            const ea = mem.entitySlotAddr(mem.entityTableBase(), mem.readU16(types.addr.active_cursor_state));
            map.terrain.setMapCursorTileAndPixelNative(
                mem.readU8(ea +% types.UnitEntity.hq_x_off),
                mem.readU8(ea +% types.UnitEntity.hq_y_off),
            );
        } else {
            const cam = mem.readCameraState();
            const cx: i32 = (@as(i32, cam.cam_px_x) + (if (cam.cam_px_x < 0) @as(i32, 0xF) else 0)) >> 4;
            const cy: i32 = (@as(i32, cam.cam_px_y) + (if (cam.cam_px_y < 0) @as(i32, 0xF) else 0)) >> 4;
            map.terrain.setMapCursorTileAndPixelNative(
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
    map.terrain.setMapCursorTileAndPixelNative(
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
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
            if (!abi.call(map.terrain.updateArmyFogViewerMasks, 0x08024DDF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.grantActiveArmyTurnIncome, 0x08024DE3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            if (!abi.call(state.init.stateUploadMapBgPaletteSlotAbi, 0x08024DE9)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            if (!abi.call(facade.overlay.unitArmyPaletteUploadAbi, 0x08024DEF)) return;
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
            if (!abi.call(map.terrain.setMapCursorTileAndPixel, 0x08024EA3)) return;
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
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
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
            if (!abi.call(map.terrain.setMapCursorTileAndPixel, 0x08024E1B)) return;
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
            if (!abi.call(map.terrain.setMapCursorTileAndPixel, 0x08024E5F)) return;
            continue :blk 14;
        },
        else => unreachable,
    }
}


/// Initialize all 4 army entity slots from `battle_ui_state`, rebuild enemy masks, and count initial units (`0x08024EE8`).
pub fn initAllArmyEntitiesAndCountsNative() void {
    _ = shared.callAbiPreservingLr(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08024EEF);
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            if (!abi.call(map.overlay.mapReadWorkspaceMetaFlagAbi, 0x08024EEF)) return;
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
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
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
            battle.damage.simulateCombatNative(selected_idx, @intCast(target_idx), types.addr.unit_move_target);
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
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
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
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
            if (!abi.call(battle.scene_ui.battleSimulateCombatPairAAbi, 0x08025CEB)) return;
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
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
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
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
            if (map.terrain.canActiveUnitCaptureTileNative(@intCast(x), @intCast(y)) != 1) continue;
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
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
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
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
            if (!abi.call(map.terrain.canActiveUnitCaptureTile, 0x08025E6D)) return;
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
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
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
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
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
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
    _ = shared.callAbiPreservingLr(cutscene.cutsceneNoopReturnAbi, 0x0802606B);
    const active_ptr = mem.readU32(types.addr.active_unit_ptr);
    mem.writeU8(active_ptr +% @offsetOf(types.UnitRecord, "tile_x"), @truncate(mem.readU16(types.addr.unit_move_target)));
    mem.writeU8(active_ptr +% @offsetOf(types.UnitRecord, "tile_y"), @truncate(mem.readU16(types.addr.unit_move_target +% 2)));
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off) == 0) {
        consumeUnitFuelNative(active_ptr, mem.readU8(types.addr.move_fuel_cost));
    }
    _ = shared.callAbiPreservingLr(turn.missions.spawnBattleUnitAnimSlotAndUnlock, 0x08026091);

    const active_ptr2 = mem.readU32(types.addr.active_unit_ptr);
    const st = mem.readU8(active_ptr2 +% @offsetOf(types.UnitRecord, "status")) | types.UnitRecord.status_acted_mask;
    mem.writeU8(active_ptr2 +% @offsetOf(types.UnitRecord, "status"), st);
    if ((st & types.UnitRecord.status_carried_mask) != 0) {
        mem.writeU8(active_ptr2 +% @offsetOf(types.UnitRecord, "status"), st | types.UnitRecord.status_hidden_mask);
    }
    map.cursor_fog.refreshMapFogAndDisplayNative();
    _ = shared.callAbiPreservingLr(state.init.stateInvokeR0AndStepCounterAbi, 0x080260B5);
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
            legacy_clusters.pushRegs(&.{ 4, 14 });
            if (!abi.call(clearUnitMovedFlags, 0x08026067)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(cutscene.cutsceneNoopReturnAbi, 0x0802606B)) return;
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
            if (!abi.call(turn.missions.spawnBattleUnitAnimSlotAndUnlock, 0x08026091)) return;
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
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x080260B1)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateInvokeR0AndStepCounterAbi, 0x080260B5)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            abi.popReturn();
        },
        else => unreachable,
    }
}


/// Commit active unit position and acted/hidden status flags without fuel/map refresh (`0x080260CC`).
pub fn commitActiveUnitPostMoveFlagsNative() void {
    clearUnitMovedFlagsNative();
    _ = shared.callAbiPreservingLr(cutscene.cutsceneNoopReturnAbi, 0x080260D7);
    const active_ptr = mem.readU32(types.addr.active_unit_ptr);
    mem.writeU8(active_ptr +% @offsetOf(types.UnitRecord, "tile_x"), @truncate(mem.readU16(types.addr.unit_move_target)));
    mem.writeU8(active_ptr +% @offsetOf(types.UnitRecord, "tile_y"), @truncate(mem.readU16(types.addr.unit_move_target +% 2)));
    _ = shared.callAbiPreservingLr(turn.missions.spawnBattleUnitAnimSlotAndUnlock, 0x080260EB);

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
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            if (!abi.call(clearUnitMovedFlags, 0x080260D3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(cutscene.cutsceneNoopReturnAbi, 0x080260D7)) return;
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
            if (!abi.call(turn.missions.spawnBattleUnitAnimSlotAndUnlock, 0x080260EB)) return;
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
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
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
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x080263F1);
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
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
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
    const next_weather = turn.cycle.stepRandomWeatherNative();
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
