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
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state_mod = @import("../state.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const turn = @import("../turn.zig");

const facade = @import("../unit.zig");
const shared = @import("shared.zig");


/// Advance turn weather, save cursor, set `turn_phase = 1`, and reset active units (`0x08026750`).
pub fn advanceTurnWeatherAndResetUnits() callconv(.c) void {
    if (!abi.enter(0x08026750)) return;
    if (comptime hal.config.is_native) {
        facade.records.advanceTurnWeatherAndResetUnitsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            if (!abi.call(turn.cycle.stepRandomWeather, 0x08026757)) return;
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
            if (!abi.call(facade.records.resetActiveArmyUnitActedFlags, 0x080267A1)) return;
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
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            abi.popReturn();
        },
        else => unreachable,
    }
}


/// Destroy `unit_idx`, notify defeat tracking, increment army lost-unit count (cap 99), and recursively destroy cargo (`0x0802430C`).
pub fn destroyUnitAndCargoNative(unit_idx: u8) void {
    const unit_list = mem.unitListBase();
    const uptr = mem.unitRecordAddr(unit_list, unit_idx);
    battle.combat_flow.updateUnitDestroyDefeatFlagNative(uptr);

    const army_slot: u32 = (@as(u32, unit_idx) >> 6) +% 1;
    const utype = mem.readU8(uptr);
    const lost_addr = mem.entitySlotAddr(mem.entityTableBase(), army_slot) +% types.UnitEntity.units_lost_base_off +% utype;
    const next_lost = mem.readU8(lost_addr) +% 1;
    mem.writeU8(lost_addr, if (next_lost > 99) 99 else next_lost);

    const cargo_a = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "cargo_a"));
    if (cargo_a != 0) {
        facade.records.noopUnitHookNative();
        destroyUnitAndCargoNative(cargo_a);
    }
    const cargo_b = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "cargo_b"));
    if (cargo_b != 0) {
        facade.records.noopUnitHookNative();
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[6] = abi.read32(0x0802437C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(battle.combat_flow.updateUnitDestroyDefeatFlag, 0x08024323)) return;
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
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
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
            if (!abi.call(facade.records.noopUnitHook, 0x0802438D)) return;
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
            if (!abi.call(facade.records.noopUnitHook, 0x080243CD)) return;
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
    if (facade.records.spawnUnitAndRefreshMapNative(x, y, unit_type) == 0) return 0;
    facade.records.spendArmyFundsNative(mem.readU16(types.addr.active_cursor_state), total_cost);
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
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
            if (!abi.call(facade.records.spawnUnitAndRefreshMap, 0x080244D1)) return;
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
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            abi.popReturnR1();
        },
        12 => {
            abi.fetches(7);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(facade.records.spendArmyFunds, 0x080244E1)) return;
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
    _ = shared.callAbiPreservingLr(proc.winFrameTileApplyAbi, 0x08024711);
    const tmp_buf = rt.r[0];

    var i: u32 = 0;
    while (i < 256) : (i += 1) {
        const off = i *% @as(u32, types.unit_record_stride);
        mem.writeU32(tmp_buf +% off, mem.readU32(types.addr.backup_unit_list_buf +% off));
        mem.writeU32(tmp_buf +% off +% 4, mem.readU32(types.addr.backup_unit_list_buf +% off +% 4));
        mem.writeU32(tmp_buf +% off +% 8, mem.readU32(types.addr.backup_unit_list_buf +% off +% 8));
    }

    facade.records.copyArmyUnitSliceNative(tmp_buf, a0);
    facade.records.copyArmyUnitSliceNative(tmp_buf +% 0x300, a1);
    facade.records.copyArmyUnitSliceNative(tmp_buf +% 0x600, a2);
    facade.records.copyArmyUnitSliceNative(tmp_buf +% 0x900, a3);

    rt.r[0] = tmp_buf;
    _ = shared.callAbiPreservingLr(proc.winFrameAttrApplyAbi, 0x08024761);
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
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
            if (!abi.call(proc.winFrameTileApplyAbi, 0x08024711)) return;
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
            legacy_clusters.ldmRegs(0, &.{ 5, 6, 7 });
            legacy_clusters.stmRegs(1, &.{ 5, 6, 7 });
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
            if (!abi.call(facade.records.copyArmyUnitSlice, 0x08024733)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            abi.popReturn();
        },
        9 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            if (!abi.call(facade.records.copyArmyUnitSlice, 0x08024741)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[6], 0xC0);
            abi.setRegNz(&rt.r[6], rt.r[6] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            rt.r[1] = rt.r[8];
            if (!abi.call(facade.records.copyArmyUnitSlice, 0x0802474F)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], 0x90);
            abi.setRegNz(&rt.r[7], rt.r[7] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[7], true);
            rt.r[1] = rt.r[9];
            if (!abi.call(facade.records.copyArmyUnitSlice, 0x0802475B)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(proc.winFrameAttrApplyAbi, 0x08024761)) return;
            continue :blk 8;
        },
        else => unreachable,
    }
}


/// Fill empty army controller slots (`1..num_armies`) with AI controller `2` and unique random allowed CO IDs (`0x080247DC`).
pub fn fillEmptyArmySlotsWithRandomAiCosNative() void {
    const ui_base = types.addr.battle_ui_state;
    const num_armies = map.cursor_fog.getTileInfoCategoryByteNative(mem.readU8(ui_base +% types.BattleUiState.map_id_off));
    if (num_armies < 1) return;

    var slot: u8 = 1;
    while (slot <= num_armies) : (slot +%= 1) {
        if (mem.readU8(ui_base +% types.BattleUiState.controllers_base_off +% slot) == 0) {
            mem.writeU8(ui_base +% types.BattleUiState.controllers_base_off +% slot, 2);
            var chosen: u8 = 0;
            while (true) {
                chosen = facade.records.pickRandomAllowedCoIdNative();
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[0] = abi.read32(0x08024840);
            rt.r[0] = abi.read8(rt.r[0] +% 0x2);
            if (!abi.call(map.cursor_fog.getTileInfoCategoryByte, 0x080247EF)) return;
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
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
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
            if (!abi.call(facade.records.pickRandomAllowedCoId, 0x08024821)) return;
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
    facade.records.noopArmyScoreHookNative();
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
        if (!abi.call(facade.records.noopArmyScoreHook, 0x08024BCB)) return;
    } else {
        abi.fetches(5);
        abi.setRegNz(&rt.r[1], 0x5);
        if (!abi.call(facade.records.noopArmyScoreHook, 0x08024BC3)) return;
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
    facade.records.noopArmyScoreHookNative();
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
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
            if (!abi.call(facade.records.noopArmyScoreHook, 0x08024C97)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.fixdfsiAbi, 0x08024C15)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            continue :blk 12;
        },
        10 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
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
            if (!abi.call(math.adddf3Abi, 0x08024C21)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08024CB4);
            rt.r[3] = abi.read32(0x08024CB8);
            if (!abi.call(math.divdf3Abi, 0x08024C29)) return;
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
            if (!abi.call(math.div0HandlerAbi, 0x08024C2D)) return;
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
    const inc = facade.records.computeCaptureIncrement(mem.readU8(active_ptr0 +% @offsetOf(types.UnitRecord, "hp_flags")) & 0x7F, cap_shift);

    facade.records.clearUnitMovedFlagsNative();
    facade.records.commitUnitMoveOriginNative();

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
            battle.combat_flow.spawnPropertyCaptureAnimProcNative(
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
        _ = shared.callAbiPreservingLr(map.overlay.mapUpdatePropertyOwnershipAbi, 0x08026341);
    }
    turn.cycle.enterBattlePhase0xDNative();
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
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
            if (!abi.call(facade.records.clearUnitMovedFlags, 0x08026207)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(facade.records.commitUnitMoveOrigin, 0x0802620B)) return;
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
            if (!abi.call(battle.combat_flow.spawnPropertyCaptureAnimProc, 0x080262BD)) return;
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
            if (!abi.call(turn.cycle.enterBattlePhase0xD, 0x08026345)) return;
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
            if (!abi.call(map.overlay.mapUpdatePropertyOwnershipAbi, 0x08026341)) return;
            continue :blk 19;
        },
        21 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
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
    return facade.records.isUnitAlliedWithActiveArmyNative(occ);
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
            legacy_clusters.pushRegs(&.{ 4, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            if (!abi.call(facade.records.isUnitAlliedWithActiveArmy, 0x08029699)) return;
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
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08029B1D);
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
            legacy_clusters.popRegsSeq(&.{ 0 });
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
    return facade.records.hasUnitCapabilityNative(uptr);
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
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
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
            if (!abi.call(facade.records.hasUnitCapability, 0x0802A6DB)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            legacy_clusters.pushRegs(&.{ 4, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
        _ = shared.callAbiPreservingLr(target_fn, 0x0802A89B);
        return false;
    }

    rt.r[0] = unit_ptr;
    _ = shared.callAbiPreservingLr(target_fn, 0x0802A865);
    const delta = rt.r[0];
    if (delta == 0) return false;

    ui.hud.spawnFundsDeltaTickProcNative(tx, ty, delta, 0);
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
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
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
            if (!abi.call(math.callViaR3, 0x0802A89B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[5] = abi.read32(0x0802A890);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.callViaR3, 0x0802A865)) return;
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
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            if (!abi.call(ui.hud.spawnFundsDeltaTickProc, 0x0802A87F)) return;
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
        map.cursor_fog.refreshMapFogAndDisplayNative();
        return;
    }
    ui.hud.focusCursorAndPanCameraNative(
        mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x")),
        mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y")),
    );
    rt.r[0] = types.addr.unit_destroy_anim_proc_def;
    rt.r[1] = 0;
    _ = shared.callAbiPreservingLr(proc.procSpawnRootAbi, 0x0802AA89);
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
            legacy_clusters.pushRegs(&.{ 4, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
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
            if (!abi.call(ui.hud.focusCursorAndPanCamera, 0x0802AA81)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x0802AA73)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0802AAA0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.procSpawnRootAbi, 0x0802AA89)) return;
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
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x08028677);
    }
    rt.r[0] = types.addr.unit_destroy_anim_proc_def;
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x0802867D);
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
    _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x080286E5);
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
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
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
    _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x08029B37);

    const slot_addr = types.addr.proc_table +% @as(u32, @bitCast(proc_idx *% @as(i32, types.proc_slot_stride)));
    if (mem.readI16(slot_addr +% types.ProcSlot.param_24_off) == 0) {
        facade.records.unloadCargoSlotNative(mem.readI16(slot_addr +% types.ProcSlot.param_22_off));
    }

    mem.writeU8(types.addr.action_menu_done_flag, 1);
    _ = shared.callAbiPreservingLr(turn.phase_ui.turnDecrementRefLockAbi, 0x08029B5F);

    const cur_proc_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const cur_slot_addr = types.addr.proc_table +% @as(u32, @bitCast(cur_proc_idx *% @as(i32, types.proc_slot_stride)));
    if (mem.readI16(cur_slot_addr +% types.ProcSlot.param_24_off) == 0) {
        map.cursor_fog.refreshMapFogAndDisplayNative();
        if (menuCanUnloadCargoSlot0Native() == 0) {
            mem.writeU16(types.addr.cursor_tile_x, mem.readU16(types.addr.unit_move_target));
            mem.writeU16(types.addr.cursor_tile_x +% 2, mem.readU16(types.addr.unit_move_target +% 2));
            _ = shared.callAbiPreservingLr(battle.preview.openUnitActionMenu, 0x08029B91);
            mem.writeU16(types.addr.battle_substate, 5);
            return;
        }
    }

    mem.writeU16(types.addr.battle_substate, 0);
    facade.records.commitActiveUnitWaitActionNative();
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = mem.readU8(types.addr.selected_unit_idx);
        rt.r[1] = mem.readU8(types.addr.action_selected_dir_pair);
        rt.r[2] = mem.readU8(types.addr.action_selected_dir_pair +% 1);
        _ = shared.callAbiPreservingLr(facade.overlay.unitActionCommand7DispatchAbi, 0x08029BD7);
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
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08029B9C);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!abi.call(proc.procSlotReleaseAbi, 0x08029B37)) return;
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
            if (!abi.call(facade.records.unloadCargoSlot, 0x08029B55)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08029BA4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(turn.phase_ui.turnDecrementRefLockAbi, 0x08029B5F)) return;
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
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x08029B77)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08029BDC);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(facade.records.commitActiveUnitWaitAction, 0x08029BBF)) return;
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
            if (!abi.call(facade.overlay.unitActionCommand7DispatchAbi, 0x08029BD7)) return;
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
            if (!abi.call(battle.preview.openUnitActionMenu, 0x08029B91)) return;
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
        if (facade.records.canSupplyUnitAtTileNative(@truncate(target_x +% dx), @truncate(target_y +% dy))) {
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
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
            if (!abi.call(facade.records.canSupplyUnitAtTile, 0x0802A0C7)) return;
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
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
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
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x0802A153);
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
            const in_viewport = vis != 0 and ui.hud.isTileInViewportNative(ux, uy);
            if (!in_viewport) {
                _ = facade.records.resupplyUnitAmmoNative(target_uptr, 0);
                _ = facade.records.resupplyUnitFuelNative(target_uptr, 0);
            } else {
                const resupplied = facade.records.resupplyUnitAmmoNative(target_uptr, 0) +% facade.records.resupplyUnitFuelNative(target_uptr, 0);
                if (resupplied != 0) {
                    ui.hud.spawnFundsDeltaTickProcNative(@truncate(tx), @truncate(ty), resupplied, 0);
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
    _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x0802A18B);
    facade.records.commitActiveUnitWaitActionNative();
    if (param20 == 0 and mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) {
        rt.r[0] = 5;
        rt.r[1] = mem.readU8(types.addr.selected_unit_idx);
        rt.r[2] = 0;
        rt.r[3] = 0;
        _ = shared.callAbiPreservingLr(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802A1AF);
    }
    mem.writeU8(types.addr.action_menu_done_flag, 1);
    _ = shared.callAbiPreservingLr(turn.phase_ui.turnDecrementRefLockAbi, 0x0802A1B9);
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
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
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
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
            if (!abi.call(proc.procSlotReleaseAbi, 0x0802A18B)) return;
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
            if (!abi.call(ui.hud.isTileInViewport, 0x0802A25F)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0802A064, 0x0802A26B)) return;
            continue :blk 17;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(facade.records.commitActiveUnitWaitAction, 0x0802A18F)) return;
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
            if (!abi.call(ui.legacy_wrap_2.func_0802A064, 0x0802A291)) return;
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
            if (!abi.call(turn.phase_ui.turnDecrementRefLockAbi, 0x0802A1B9)) return;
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
            if (!abi.call(turn.phase_ui.turnPopulateSummaryAndCommitAbi, 0x0802A1AF)) return;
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
            if (!abi.call(ui.hud.spawnFundsDeltaTickProc, 0x0802A2E7)) return;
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
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x0802A347);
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
            _ = facade.records.resupplyUnitAmmoNative(uptr, 0);
            _ = facade.records.resupplyUnitFuelNative(uptr, 0);
            _ = facade.records.repairUnitHpNative(uptr, heal_amount, pay_flag);
            continue;
        }

        const prev_gold = mem.readU32(ent +% @offsetOf(types.UnitEntity, "gold"));
        const supply_cost = facade.records.resupplyUnitAmmoNative(uptr, 0) +% facade.records.resupplyUnitFuelNative(uptr, 0);
        const repair_cost = facade.records.repairUnitHpNative(uptr, heal_amount, pay_flag);
        if (supply_cost == 0 and repair_cost == 0) continue;

        var apply_to_army: u8 = 0;
        var delta: u32 = supply_cost;
        if (repair_cost != 0) {
            apply_to_army = 1;
            mem.writeU32(ent +% @offsetOf(types.UnitEntity, "gold"), prev_gold);
            delta = repair_cost;
        }
        ui.hud.spawnFundsDeltaTickProcNative(tx, ty, delta, apply_to_army);

        const cur_idx = mem.readI16(types.addr.active_proc_idx);
        const cur_slot = types.addr.proc_table +% @as(u32, @bitCast(@as(i32, cur_idx) *% @as(i32, types.proc_slot_stride)));
        mem.writeU16(cur_slot +% @offsetOf(types.ProcSlot, "state38"), idx +% 1);
        return;
    }

    if (idx == 0x33) {
        markActiveProcStateDoneNative();
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x0802A673);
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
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
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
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
            if (!abi.call(facade.records.resupplyUnitAmmo, 0x0802A3F5)) return;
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
            if (!abi.call(facade.records.resupplyUnitAmmo, 0x0802A507)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(facade.records.resupplyUnitFuel, 0x0802A3FD)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(facade.records.resupplyUnitFuel, 0x0802A511)) return;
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
            if (!abi.call(facade.records.repairUnitHp, 0x0802A4E9)) return;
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
            if (!abi.call(facade.records.repairUnitHp, 0x0802A5CB)) return;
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
            if (!abi.call(ui.hud.spawnFundsDeltaTickProc, 0x0802A61D)) return;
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
    _ = shared.callAbiPreservingLr(proc.procFindSlotByScriptDefAbi, 0x0802A8AD);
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
        _ = shared.callAbiPreservingLr(proc.procSlotFlagsClearBit1Abi, 0x0802A973);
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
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
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
    const target_id = shared.unitIdAtMoveTarget();
    if (target_id == 0) return 1;
    const target_unit = mem.unitRecordAddr(mem.unitListBase(), target_id);
    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    return if (facade.records.canJoinUnitsNative(active_unit, target_unit)) 0 else 1;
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
            legacy_clusters.pushRegs(&.{ 4, 14 });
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
            if (!abi.call(facade.records.canJoinUnits, 0x0802DAA5)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
    map.terrain.fillReachabilityGridNative(0xFF);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    const row_ptr = mem.readU32(types.addr.reachability_rows +% (@as(u32, ty) << 2));
    mem.writeU8(row_ptr +% tx, 0);
    return if (facade.records.collectCaptureTargetsInRangeNative() != 0) 0 else 1;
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
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            if (!abi.call(map.terrain.fillReachabilityGrid, 0x0802DAE9)) return;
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
            if (!abi.call(facade.records.collectCaptureTargetsInRange, 0x0802DB01)) return;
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
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            legacy_clusters.popRegsSeq(&.{ 1 });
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
    if (shared.unitIdAtMoveTarget() != 0) return 1;

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const min_range = mem.readU8(types.UnitStats.entryAddr(mem.readU8(active_unit)) +% types.UnitStats.min_range_off);
    if (mem.readU32(types.addr.unit_move_target) != mem.readU32(types.addr.unit_move_origin)) {
        if (min_range != 1) return 1;
    }
    if (min_range == 0) return 1;

    map.terrain.fillReachabilityGridNative(0xFF);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    pathfinding.markUnitAttackRangeRingNative(tx, ty, active_unit);
    return if (facade.records.collectAttackTargetsInRangeNative() == 0) 1 else 0;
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
            legacy_clusters.pushRegs(&.{ 4, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            if (!abi.call(map.terrain.fillReachabilityGrid, 0x0802DBFF)) return;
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
            if (!abi.call(facade.records.collectAttackTargetsInRange, 0x0802DC0F)) return;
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
    if (shared.unitIdAtMoveTarget() != 0) return 1;
    if (mem.readU32(types.addr.unit_move_target) != mem.readU32(types.addr.unit_move_origin)) return 1;
    if (min_range == 0) return 1;

    map.terrain.fillReachabilityGridNative(0xFF);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    pathfinding.markUnitAttackRangeRingNative(tx, ty, active_unit);
    return if (facade.records.collectAttackTargetsInRangeNative() == 0) 2 else 1;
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
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            if (!abi.call(map.terrain.fillReachabilityGrid, 0x0802DC89)) return;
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
            if (!abi.call(facade.records.collectAttackTargetsInRange, 0x0802DC97)) return;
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
    if (shared.unitIdAtMoveTarget() != 0) return 1;
    if (mem.readU32(types.addr.unit_move_target) != mem.readU32(types.addr.unit_move_origin)) return 1;

    const active_unit = mem.readU32(types.addr.active_unit_ptr);
    const min_range = mem.readU8(types.UnitStats.entryAddr(mem.readU8(active_unit)) +% types.UnitStats.min_range_off);
    if (min_range == 1) return 1;

    map.terrain.fillReachabilityGridNative(0xFF);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    pathfinding.markUnitAttackRangeRingNative(tx, ty, active_unit);
    return if (facade.records.collectFogHiddenTargetsInRangeNative() == 0) 1 else 0;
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
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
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
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            if (!abi.call(map.terrain.fillReachabilityGrid, 0x0802DD39)) return;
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
            if (!abi.call(facade.records.collectFogHiddenTargetsInRange, 0x0802DD47)) return;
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
    return if (map.terrain.canActiveUnitLoadAtTileNative(tx, ty) == 1) 0 else 1;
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
            if (!abi.call(map.terrain.canActiveUnitLoadAtTile, 0x0802DD6D)) return;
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
            legacy_clusters.popRegsSeq(&.{ 1 });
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
    return if (map.terrain.canTransportUnloadSlot0Native(active_unit, tx, ty) == 1) 0 else 1;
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
            if (!abi.call(map.terrain.canTransportUnloadSlot0, 0x0802DDA3)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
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
    return if (map.terrain.canTransportUnloadSlot1Native(active_unit, tx, ty) == 1) 0 else 1;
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
            if (!abi.call(map.terrain.canTransportUnloadSlot1, 0x0802DDDF)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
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
    if (!facade.records.hasUnitCapabilityNative(active_unit)) return 1;

    map.terrain.fillReachabilityGridNative(0xFF);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    pathfinding.markOrthogonalNeighborsReachableNative(tx, ty);
    return if (facade.records.collectSupplyTargetsInRangeNative() != 0) 0 else 1;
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
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            if (!abi.call(facade.records.hasUnitCapability, 0x0802DE1B)) return;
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
            if (!abi.call(map.terrain.fillReachabilityGrid, 0x0802DE27)) return;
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
            if (!abi.call(facade.records.collectSupplyTargetsInRange, 0x0802DE35)) return;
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
            legacy_clusters.popRegsSeq(&.{ 1 });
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
            legacy_clusters.popRegsSeq(&.{ 1 });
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
    try std.testing.expectEqual(@as(u32, 0x68), facade.records.entity_stride);
    try std.testing.expectEqual(@as(u32, 5000), facade.records.clampArmyFunds(2000, 3000));
    try std.testing.expectEqual(types.max_army_funds, facade.records.clampArmyFunds(999_000, 999));
    try std.testing.expectEqual(types.max_army_funds, facade.records.clampArmyFunds(999_500, 1000));
    try std.testing.expectEqual(@as(usize, 256), types.unit_record_count);
    try std.testing.expectEqual(@as(u32, 0x0300_3570), types.addr.unit_active_count);
    try std.testing.expectEqual(@as(u32, 0x0300_4348), types.addr.army_alive_table);
}


test "unit native-signature helpers have typed non-register Zig signatures" {
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(facade.records.addArmyFundsNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 0), @typeInfo(@TypeOf(facade.records.clearAllUnitSlotsNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 0), @typeInfo(@TypeOf(facade.records.countAliveArmiesNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.countAliveArmiesNative)).@"fn".return_type.? == u8);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.hasUnitCapabilityNative)).@"fn".return_type.? == bool);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.createAndRegisterUnitNative)).@"fn".return_type.? == u32);
    try std.testing.expectEqual(@as(usize, 3), @typeInfo(@TypeOf(facade.records.createAndRegisterUnitNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(facade.records.canArmyTransportUnitNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.canArmyTransportUnitNative)).@"fn".return_type.? == bool);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(facade.records.canUnitLoadUnitNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.canUnitLoadUnitNative)).@"fn".return_type.? == bool);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(facade.records.canSupplyUnitAtTileNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.canSupplyUnitAtTileNative)).@"fn".return_type.? == bool);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(facade.records.canJoinUnitsNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.canJoinUnitsNative)).@"fn".return_type.? == bool);
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(facade.records.canTransportCarryTypeNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.canTransportCarryTypeNative)).@"fn".return_type.? == bool);
    try std.testing.expectEqual(@as(usize, 1), @typeInfo(@TypeOf(facade.records.countArmyUnitsNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.countArmyUnitsNative)).@"fn".return_type.? == u32);
    try std.testing.expectEqual(@as(usize, 0), @typeInfo(@TypeOf(facade.records.resetActiveArmyUnitActedFlagsNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(facade.records.resetActiveArmyUnitActedFlagsNative)).@"fn".return_type.? == void);
    try std.testing.expectEqual(@as(u8, 10), facade.records.computeCaptureIncrement(100, 0));
    try std.testing.expectEqual(@as(u8, 15), facade.records.computeCaptureIncrement(100, 7)); // Sami 1.5x
    try std.testing.expectEqual(@as(u8, 7), facade.records.computeCaptureIncrement(50, 7));
    try std.testing.expect(!facade.records.advanceCaptureProgress(10, 9).captured);
    try std.testing.expectEqual(@as(u8, 19), facade.records.advanceCaptureProgress(10, 9).pts);
    try std.testing.expect(facade.records.advanceCaptureProgress(10, 10).captured);
    try std.testing.expectEqual(@as(u8, 0), facade.records.advanceCaptureProgress(10, 10).pts);
    try std.testing.expect(@TypeOf(facade.records.spendArmyFundsNative) == fn (u16, u32) void);
    try std.testing.expect(@TypeOf(facade.records.consumeUnitFuelNative) == fn (u32, u8) void);
    try std.testing.expect(@TypeOf(facade.records.armyHasHqNative) == fn (u8) bool);
    try std.testing.expect(@TypeOf(facade.records.areArmiesHostileNative) == fn (u16, u16) bool);
    try std.testing.expect(@TypeOf(facade.records.isUnitAlliedWithActiveArmyNative) == fn (i16) bool);
    try std.testing.expect(@TypeOf(facade.records.areUnitsSameTeamNative) == fn (i16, i16) bool);
    try std.testing.expect(@TypeOf(facade.records.isUnitAlliedWithTileOwnerNative) == fn (u16, u8) bool);
    try std.testing.expect(@TypeOf(facade.records.resupplyUnitAmmoNative) == fn (u32, u8) u32);
    try std.testing.expect(@TypeOf(facade.records.resupplyUnitFuelNative) == fn (u32, u8) u32);
    try std.testing.expect(@TypeOf(facade.records.repairUnitHpNative) == fn (u32, u16, u8) u32);
    try std.testing.expect(@TypeOf(facade.records.resupplyTransportCargoNative) == fn (u32) u32);
    try std.testing.expect(@TypeOf(facade.records.isArmyAliveNative) == fn (u8) u8);
    try std.testing.expect(@TypeOf(facade.records.getArmyTeamRelationNative) == fn (u16, u16) u16);
    try std.testing.expect(@TypeOf(facade.records.hasOtherHumanTeammateNative) == fn (u16) u8);
    try std.testing.expect(@TypeOf(facade.records.hasMultipleHostileHumanTeamsNative) == fn (u32) u8);
    try std.testing.expect(@TypeOf(facade.records.findFirstHumanArmyNative) == fn () u8);
    try std.testing.expect(@TypeOf(facade.records.reviveAlliedDefeatedArmiesNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.clearArmyProductionFlagsNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(facade.records.unloadCargoSlotNative) == fn (i16) void);
    try std.testing.expect(@TypeOf(facade.records.executeUnitJoinNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.rebuildArmyEnemyMasksNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.resetAllArmyEntitiesNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.hasAnyHumanArmyWithFlag40Native) == fn () u8);
    try std.testing.expect(@TypeOf(facade.records.noopUnitHookNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.consumeActiveUnitMoveFuelNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.spawnUnitAndRefreshMapNative) == fn (i16, i16, i16) u8);
    try std.testing.expect(@TypeOf(facade.records.copyArmyUnitSliceNative) == fn (u32, u32) void);
    try std.testing.expect(@TypeOf(facade.records.pickRandomAllowedCoIdNative) == fn () u8);
    try std.testing.expect(@TypeOf(facade.records.noopArmyScoreHookNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.beginActiveArmyTurnStateNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.initAllArmyEntitiesAndCountsNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.collectAttackTargetsInRangeNative) == fn () i32);
    try std.testing.expect(@TypeOf(facade.records.collectFogHiddenTargetsInRangeNative) == fn () i32);
    try std.testing.expect(@TypeOf(facade.records.collectCaptureTargetsInRangeNative) == fn () i32);
    try std.testing.expect(@TypeOf(facade.records.collectLoadableTransportsInRangeNative) == fn () i32);
    try std.testing.expect(@TypeOf(facade.records.collectSupplyTargetsInRangeNative) == fn () i32);
    try std.testing.expect(@TypeOf(facade.records.commitActiveUnitWaitActionNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.commitActiveUnitPostMoveFlagsNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.commitActiveUnitLoadActionNative) == fn () void);
    try std.testing.expect(@TypeOf(facade.records.advanceTurnWeatherAndResetUnitsNative) == fn () void);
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
