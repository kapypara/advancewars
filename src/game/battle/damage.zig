//! Lifted Advance Wars battle damage computation, combat overlays & turn phase helpers (`0x08022220..0x0802C4B4`).

const std = @import("std");
const rt = @import("runtime");
const legacy_clusters = @import("../legacy_clusters.zig");
const link = @import("../link.zig");
const abi = @import("../abi.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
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
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

const facade = @import("../battle.zig");
const shared = @import("shared.zig");

/// Typed cross-module bridge resolving combat state (`battleCopyIconTilesAndReturnAreaAbi`).
pub inline fn resolveCombatStateCall(comptime ret_addr: u32) bool {
    return abi.call(facade.scene_ui.battleCopyIconTilesAndReturnAreaAbi, ret_addr);
}


/// [Phase 4 API — uncalled while GBA_VALIDATE requires bios.divAbi SWI 0x06 Div]
/// Compute raw scaled battle HP damage: `((100 - defense_pct) * base_damage) / 100`.
pub inline fn computeScaledDamage(defense_pct: i32, base_damage: i32) i32 {
    return @divTrunc((100 - defense_pct) * base_damage, 100);
}


/// [Phase 4 API — uncalled while GBA_VALIDATE requires bios.divAbi SWI 0x06 Div]
/// Compute scaled counterattack power from defender remaining HP and `counter_power`: `(max(remaining_hp, 0) * counter_power) / 100`.
pub inline fn computeCounterAttackPower(remaining_hp: i16, counter_power: i16) i16 {
    const eff_hp: i32 = if (remaining_hp < 0) 0 else remaining_hp;
    return @truncate(@divTrunc(eff_hp * @as(i32, counter_power), 100));
}


pub const CombatHpPair = struct {
    a: i16,
    b: i16,
};


/// Resolve post-combat remaining HP: clamp negatives to `0`, and on mutual KO award `1` HP to whichever side stayed higher (`a >= b` favors `a`).
pub fn clampCombatRemainingHp(a_hp: i16, b_hp: i16) CombatHpPair {
    if (a_hp <= 0 and b_hp <= 0) {
        return if (a_hp >= b_hp) .{ .a = 1, .b = 0 } else .{ .a = 0, .b = 1 };
    }
    return .{
        .a = if (a_hp < 0) 0 else a_hp,
        .b = if (b_hp < 0) 0 else b_hp,
    };
}


/// Compute weapon selection, CO-adjusted base damage, and ammo consumption (`0x08022BFC`).
pub fn computeWeaponBaseDamage() callconv(.c) void {
    if (!abi.enter(0x08022BFC)) return;
    if (comptime hal.config.is_native) {
        computeWeaponBaseDamageNative(
            rt.r[0],
            rt.r[1],
            @truncate(@as(i32, @bitCast(rt.r[2]))),
            @truncate(rt.r[3]),
        );
        abi.retLr();
        return;
    }
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(64);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x10;
            rt.r[9] = rt.r[0];
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 24);
            rt.r[12] = rt.r[3];
            rt.r[0] = abi.read32(0x08022CC8);
            rt.r[1] = rt.r[9];
            rt.r[4] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[4], rt.r[3], true);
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
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[0] = rt.r[10];
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[3], rt.r[5], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[1] = abi.read32(0x08022CCC);
            rt.cpuAdd(&rt.r[7], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08022CD0);
            rt.cpuSub(&rt.r[1], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            rt.r[4] = abi.read8(rt.r[7] +% 0x10);
            rt.cpuSub(null, rt.r[4], rt.r[2], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(5);
            rt.r[7] = abi.read8(rt.r[7] +% 0x10);
            rt.cpuSub(null, rt.r[7], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(18);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.r[1] = abi.read32(0x08022CD4);
            rt.r[12] = rt.r[1];
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[2] = abi.read32(0x08022CD8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[5] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x08022CDC);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 15;
        },
        9 => {
            abi.fetches(3);
            continue :blk 16;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[0] = abi.read8(rt.r[7] +% 0x11);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        11 => {
            abi.fetches(3);
            continue :blk 16;
        },
        12 => {
            abi.fetches(10);
            rt.r[2] = rt.r[9];
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[4] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        13 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 21;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 21;
        },
        15 => {
            abi.fetches(16);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[3] = abi.read32(0x08022D78);
            rt.r[2] = abi.read32(0x08022D7C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[4] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[5] << 7);
            rt.r[4] = abi.read32(0x08022D80);
            rt.r[0] = abi.read8(rt.r[4] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        16 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[8], rt.r[2], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        17 => {
            abi.fetches(17);
            rt.r[4] = abi.read8(rt.r[7] +% 0x11);
            rt.r[7] = abi.read32(0x08023038);
            abi.setRegNz(&rt.r[2], rt.r[3] << 2);
            rt.r[0] = abi.read32(0x0802303C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[3] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(0x08023040);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        18 => {
            abi.fetches(5);
            rt.r[7] = abi.read8(rt.r[7] +% 0x11);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        19 => {
            abi.fetches(3);
            continue :blk 16;
        },
        20 => {
            abi.fetches(10);
            rt.r[5] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[10] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        21 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x5);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x08022CFB)) return;
            continue :blk 32;
        },
        22 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 33;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x92);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            continue :blk 33;
        },
        24 => {
            abi.fetches(5);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 35;
        },
        25 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = rt.r[9];
            abi.write16(rt.r[1] +% 0x18, @truncate(rt.r[0]));
            rt.r[2] = rt.r[8];
            abi.write16(rt.r[1] +% 0x10, @truncate(rt.r[2]));
            rt.r[0] = abi.read16(rt.r[1] +% 0xA);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            continue :blk 34;
        },
        26 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 36;
        },
        27 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 36;
        },
        28 => {
            abi.fetches(3);
            continue :blk 16;
        },
        29 => {
            abi.fetches(10);
            rt.r[1] = rt.r[9];
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[2] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        30 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08022E60);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        31 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x08022EFC);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[4] = rt.r[10];
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        32 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x08022D24);
            rt.r[2] = abi.read32(0x08022D28);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[5] << 7);
            rt.r[5] = abi.read32(0x08022D2C);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        33 => {
            abi.fetches(23);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x08022DC4);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.r[5] = abi.read32(0x08022DC8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[5] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[5] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[5] = abi.read32(0x08022DCC);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        34 => {
            abi.fetches(10);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        35 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x5);
            rt.r[4] = rt.r[9];
            abi.write16(rt.r[4] +% 0x18, @truncate(rt.r[0]));
            abi.write16(rt.r[4] +% 0x10, @truncate(rt.r[2]));
            continue :blk 34;
        },
        36 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 47;
        },
        37 => {
            abi.fetches(3);
            continue :blk 16;
        },
        38 => {
            abi.fetches(5);
            rt.r[4] = rt.r[12];
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        39 => {
            abi.fetches(3);
            continue :blk 42;
        },
        40 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[7] = abi.read32(0x08022E64);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[2] = abi.read32(0x08022E68);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x08022E6C);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        41 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[7] = abi.read32(0x08022F00);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[2] = abi.read32(0x08022F04);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x08022F08);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        42 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 54;
        },
        43 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 55;
        },
        44 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 55;
        },
        45 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 56;
        },
        46 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 56;
        },
        47 => {
            abi.fetches(3);
            continue :blk 16;
        },
        48 => {
            abi.fetches(3);
            continue :blk 16;
        },
        49 => {
            abi.fetches(10);
            rt.r[5] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[10] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 58;
            }
            continue :blk 57;
        },
        50 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            continue :blk 59;
        },
        51 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x92);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            continue :blk 59;
        },
        52 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            continue :blk 60;
        },
        53 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x92);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            continue :blk 60;
        },
        54 => {
            abi.fetches(16);
            rt.r[8] = rt.r[0];
            rt.r[3] = abi.read32(0x08022FA4);
            rt.r[2] = abi.read32(0x08022FA8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[4] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[5] << 7);
            rt.r[4] = abi.read32(0x08022FAC);
            rt.r[0] = abi.read8(rt.r[4] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 61;
        },
        55 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x08022D45)) return;
            continue :blk 63;
        },
        56 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!bios.divSwiCall(0x08022DE9)) return;
            continue :blk 64;
        },
        57 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080230D0);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 66;
            }
            continue :blk 65;
        },
        58 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x0802316C);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[4] = rt.r[10];
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        59 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x08022E89)) return;
            continue :blk 69;
        },
        60 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x08022F25)) return;
            continue :blk 70;
        },
        61 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 71;
        },
        62 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x92);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            continue :blk 71;
        },
        63 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 15;
        },
        64 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!bios.divSwiCall(0x08022DF3)) return;
            continue :blk 72;
        },
        65 => {
            abi.fetches(3);
            continue :blk 68;
        },
        66 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[7] = abi.read32(0x080230D4);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[2] = abi.read32(0x080230D8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x080230DC);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 74;
            }
            continue :blk 73;
        },
        67 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[7] = abi.read32(0x08023170);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[2] = abi.read32(0x08023174);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x08023178);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 76;
            }
            continue :blk 75;
        },
        68 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 77;
        },
        69 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x08022EA4);
            rt.r[5] = abi.read32(0x08022EA8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[0] << 7);
            rt.r[5] = abi.read32(0x08022EAC);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 79;
            }
            continue :blk 78;
        },
        70 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x08022F50);
            rt.r[5] = abi.read32(0x08022F54);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[0] << 7);
            rt.r[5] = abi.read32(0x08022F58);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 80;
            }
            continue :blk 79;
        },
        71 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x08022FF0);
            rt.r[0] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.r[5] = abi.read32(0x08022FF4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[5] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[5] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[5] = abi.read32(0x08022FF8);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 82;
            }
            continue :blk 81;
        },
        72 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            continue :blk 6;
        },
        73 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            continue :blk 83;
        },
        74 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x92);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            continue :blk 83;
        },
        75 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            continue :blk 84;
        },
        76 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x92);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            continue :blk 84;
        },
        77 => {
            abi.fetches(16);
            rt.r[8] = rt.r[0];
            rt.r[3] = abi.read32(0x08023214);
            rt.r[2] = abi.read32(0x08023218);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[4] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[5] << 7);
            rt.r[4] = abi.read32(0x0802321C);
            rt.r[0] = abi.read8(rt.r[4] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 86;
            }
            continue :blk 85;
        },
        78 => {
            abi.fetches(3);
            continue :blk 80;
        },
        79 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 87;
        },
        80 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 87;
        },
        81 => {
            abi.fetches(3);
            continue :blk 88;
        },
        82 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 89;
        },
        83 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x080230F9)) return;
            continue :blk 90;
        },
        84 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x08023195)) return;
            continue :blk 91;
        },
        85 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 92;
        },
        86 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x92);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            continue :blk 92;
        },
        87 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x08022F71)) return;
            continue :blk 93;
        },
        88 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 89;
        },
        89 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!bios.divSwiCall(0x08023281)) return;
            continue :blk 94;
        },
        90 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x08023114);
            rt.r[5] = abi.read32(0x08023118);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[0] << 7);
            rt.r[5] = abi.read32(0x0802311C);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 96;
            }
            continue :blk 95;
        },
        91 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x080231C0);
            rt.r[5] = abi.read32(0x080231C4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[0] << 7);
            rt.r[5] = abi.read32(0x080231C8);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 97;
            }
            continue :blk 96;
        },
        92 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x0802325C);
            rt.r[0] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.r[5] = abi.read32(0x08023260);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[5] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[5] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[5] = abi.read32(0x08023264);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 88;
            }
            continue :blk 98;
        },
        93 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 54;
        },
        94 => {
            abi.fetches(8);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!bios.divSwiCall(0x0802328D)) return;
            continue :blk 99;
        },
        95 => {
            abi.fetches(3);
            continue :blk 97;
        },
        96 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 100;
        },
        97 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 100;
        },
        98 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 89;
        },
        99 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            continue :blk 16;
        },
        100 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x080231E1)) return;
            continue :blk 101;
        },
        101 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 77;
        },
        else => unreachable,
    }
}


/// Scale side attack power, defense %, deterministic preview damage, and luck roll (`0x080232C8`).
pub fn computeSidePowerAndLuck() callconv(.c) void {
    if (!abi.enter(0x080232C8)) return;
    if (comptime hal.config.is_native) {
        computeSidePowerAndLuckNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x4);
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
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x080232E5)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x080232F7)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x10);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            continue :blk 3;
        },
        5 => {
            abi.fetches(9);
            abi.write16(rt.r[4] +% 0xC, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08023311)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08023323)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x6);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            continue :blk 9;
        },
        11 => {
            abi.fetches(8);
            abi.write16(rt.r[4] +% 0xE, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[4] +% 0xC);
            abi.write16(rt.r[4] +% 0x14, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            rt.r[5] = abi.read32(0x08023388);
            rt.r[0] = abi.read8(rt.r[5] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        15 => {
            abi.fetches(3);
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(math.advanceRngAbi, 0x0802333F)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x5, true);
            abi.write16(rt.r[4] +% 0xC, @truncate(rt.r[0]));
            continue :blk 19;
        },
        18 => {
            abi.fetches(30);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[6] = abi.read32(0x0802338C);
            rt.r[0] = abi.read32(0x08023390);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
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
            rt.r[1] = abi.read32(0x08023394);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[0] << 7);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(3);
            abi.write16(rt.r[4] +% 0x16, @truncate(rt.r[0]));
            continue :blk 14;
        },
        20 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 22;
        },
        22 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2A, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(bios.modAbi, 0x080233AD)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(31);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x080233F8);
            rt.r[0] = abi.read32(0x080233FC);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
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
            rt.r[1] = abi.read32(0x08023400);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[0] << 7);
            rt.r[0] = abi.read32(0x08023404);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 26;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 26;
        },
        26 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[4] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write16(rt.r[4] +% 0xC, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        27 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0xC, @truncate(rt.r[0]));
            continue :blk 28;
        },
        28 => {
            abi.fetches(30);
            rt.r[3] = abi.read32(0x08023470);
            rt.r[0] = abi.read32(0x08023474);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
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
            rt.r[1] = abi.read32(0x08023478);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[0] << 7);
            rt.r[0] = abi.read32(0x0802347C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 31;
        },
        30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 31;
        },
        31 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2A, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.r[2] = abi.read16(rt.r[4] +% 0x14);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 19;
        },
        else => unreachable,
    }
}


/// Simulate full battle between attacker `i16(r0)` and defender `i16(r1)` from attack coords `r2` (`0x08023550`).
pub fn simulateCombat() callconv(.c) void {
    if (!abi.enter(0x08023550)) return;
    if (comptime hal.config.is_native) {
        simulateCombatNative(
            @truncate(@as(i32, @bitCast(rt.r[0]))),
            @truncate(@as(i32, @bitCast(rt.r[1]))),
            rt.r[2],
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(41);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[0] = abi.read32(0x08023648);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[8] = rt.r[0];
            rt.r[1] +%= rt.r[8];
            rt.r[0] = abi.read32(0x0802364C);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[1] +% 0x3);
            abi.setRegNz(&rt.r[5], rt.r[0] << 16);
            rt.r[0] = abi.read32(0x08023650);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[5]);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            abi.write8(rt.r[1] +% 0x3, @truncate(rt.r[0]));
            rt.r[7] = abi.read32(0x08023654);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(initBattleSideCtx, 0x0802359F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x08023658);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(initBattleSideCtx, 0x080235AD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x2);
            rt.r[3] = abi.read8(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[4], rt.r[2], rt.r[3], true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            continue :blk 3;
        },
        5 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(computeWeaponBaseDamage, 0x080235D7)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(computeWeaponBaseDamage, 0x080235E3)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(computeSidePowerAndLuck, 0x080235EB)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(computeSidePowerAndLuck, 0x080235F3)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(resolveCombatExchange, 0x080235FB)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0xE);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], 0x64);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x14);
            rt.r[1] = rt.sext16(abi.read16(rt.r[7] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!bios.divSwiCall(0x0802360F)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(12);
            abi.write16(rt.r[7] +% 0x14, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0xE);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[3]));
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x14);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!bios.divSwiCall(0x08023623)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            abi.write16(rt.r[5] +% 0x14, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(normalizeCombatRemainingHp, 0x0802362D)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(16);
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] +%= rt.r[8];
            abi.write8(rt.r[0] +% 0x2, @truncate(rt.r[6]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[6] >> 16);
            abi.write8(rt.r[0] +% 0x3, @truncate(rt.r[1]));
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}


/// Update post-combat fuel-byte bit 7 rank/damage parity bits on both sides (`0x0802365C`).
pub fn updateCombatUnitBit7() callconv(.c) void {
    if (!abi.enter(0x0802365C)) return;
    if (comptime hal.config.is_native) {
        updateCombatUnitBit7Native(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x4);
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
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08023683)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 7);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x1, true);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x0802369F)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[4], true);
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[4], 0x1, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[1], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            abi.setRegNz(&rt.r[1], 0x7F);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[3] = rt.r[8];
            rt.r[3] = abi.read8(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            rt.r[4] = rt.r[8];
            abi.write8(rt.r[4] +% 0x6, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x080236D5)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x1, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 7);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x080236F1)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[4], true);
            continue :blk 16;
        },
        15 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[4], 0x1, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            continue :blk 16;
        },
        16 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            abi.setRegNz(&rt.r[1], 0x7F);
            rt.r[3] = rt.r[8];
            rt.r[3] = abi.read8(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            rt.r[4] = rt.r[8];
            abi.write8(rt.r[4] +% 0x6, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read8(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 7);
            rt.cpuSub(null, rt.r[0], 0x63, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x6, @truncate(rt.r[0]));
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 7);
            rt.cpuSub(null, rt.r[0], 0x63, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}


/// Increment army kill counter (`+0x16`) and update max kill count (`+0x18`) on `u8(r0)` (`0x08024B88`).
pub fn recordArmyCombatKill() callconv(.c) void {
    if (!abi.enter(0x08024B88)) return;
    if (comptime hal.config.is_native) {
        recordArmyCombatKillNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x08024BAC);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x16);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x16, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[3] = abi.read16(rt.r[1] +% 0x18);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x18, @truncate(rt.r[2]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}


/// Write post-combat HP and ammo back to the unit record and spawn death animation on KO (`0x08023734`).
pub fn applyCombatOutcomeToUnit() callconv(.c) void {
    if (!abi.enter(0x08023734)) return;
    if (comptime hal.config.is_native) {
        const ctx_addr = rt.r[0];
        const uptr = mem.readU32(ctx_addr);
        if (applyCombatHpAmmoNative(ctx_addr)) {
            abi.pushLr();
            rt.r[0] = uptr;
            if (!abi.call(unit.overlay.unitFocusCursorAndSpawnSlotAbi, 0x080237B5)) return;
            abi.popReturn();
            return;
        }
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x4);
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
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08023751)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x1, true);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08023767)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[1], rt.r[4], 0x1, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            if (!abi.call(unit.records.noopUnitHook, 0x0802377B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(28);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7F);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xF);
            rt.r[0] = abi.read16(rt.r[5] +% 0xA);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.r[0] = abi.read32(0x080237BC);
            rt.r[3] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7F);
            rt.r[1] = abi.read8(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(unit.overlay.unitFocusCursorAndSpawnSlotAbi, 0x080237B5)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}


/// Commit post-combat bit-7 parity, kill counters, HP/ammo updates, and unit KO cleanup (`0x080237C0`).
pub fn commitCombatOutcome() callconv(.c) void {
    if (!abi.enter(0x080237C0)) return;
    if (comptime hal.config.is_native) {
        const atk_ctx = types.addr.battle_ctx_attacker;
        const def_ctx = types.addr.battle_ctx_defender;
        updateCombatUnitBit7Native(atk_ctx, def_ctx);
        const base = mem.unitListBase();
        if (mem.readI16(atk_ctx +% @offsetOf(types.BattleSideCtx, "remaining_hp")) <= 0) {
            recordArmyCombatKillNative(@truncate(types.UnitRecord.armySlotFromUnitOffset(mem.readU32(def_ctx) -% base)));
        }
        if (mem.readI16(def_ctx +% @offsetOf(types.BattleSideCtx, "remaining_hp")) <= 0) {
            recordArmyCombatKillNative(@truncate(types.UnitRecord.armySlotFromUnitOffset(mem.readU32(atk_ctx) -% base)));
        }
        if (applyCombatHpAmmoNative(atk_ctx)) {
            abi.pushLr();
            rt.r[0] = mem.readU32(atk_ctx);
            if (!abi.call(unit.overlay.unitFocusCursorAndSpawnSlotAbi, 0x080237B5)) return;
            if (applyCombatHpAmmoNative(def_ctx)) {
                rt.r[0] = mem.readU32(def_ctx);
                if (!abi.call(unit.overlay.unitFocusCursorAndSpawnSlotAbi, 0x080237B5)) return;
            }
            abi.popReturn();
            return;
        }
        if (applyCombatHpAmmoNative(def_ctx)) {
            abi.pushLr();
            rt.r[0] = mem.readU32(def_ctx);
            if (!abi.call(unit.overlay.unitFocusCursorAndSpawnSlotAbi, 0x080237B5)) return;
            abi.popReturn();
            return;
        }
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x0802387C);
            rt.r[5] = abi.read32(0x08023880);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(updateCombatUnitBit7, 0x080237CF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(37);
            rt.r[0] = abi.read32(0x08023884);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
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
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 16);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            if (!abi.call(recordArmyCombatKill, 0x0802381D)) return;
            continue :blk 2;
        },
        4 => {
            abi.fetches(37);
            rt.r[0] = abi.read32(0x08023884);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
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
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 16);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            if (!abi.call(recordArmyCombatKill, 0x0802386B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(applyCombatOutcomeToUnit, 0x08023871)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(applyCombatOutcomeToUnit, 0x08023877)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

/// Native Zig combat damage calculation: computes scaled damage, stores `dealt_damage` & `remaining_hp`.
pub fn applyScaledDamageNative(def_ctx_addr: u32, atk_ctx_addr: u32) void {
    const def_ctx = mem.readBattleSideCtx(def_ctx_addr);
    const atk_ctx = mem.readBattleSideCtx(atk_ctx_addr);
    const dmg = computeScaledDamage(def_ctx.defense_pct, atk_ctx.attack_power);
    mem.writeI16(def_ctx_addr +% @offsetOf(types.BattleSideCtx, "dealt_damage"), @truncate(dmg));
    const cur_hp: i32 = @intCast(mem.readUnitHp(def_ctx.unit_ptr));
    mem.writeI16(def_ctx_addr +% @offsetOf(types.BattleSideCtx, "remaining_hp"), @truncate(cur_hp -% dmg));
}


/// Native Zig full combat exchange without ARM register shuffling.
pub fn resolveCombatExchangeNative(atk_ctx_addr: u32, def_ctx_addr: u32) void {
    applyScaledDamageNative(def_ctx_addr, atk_ctx_addr);
    const rem_hp = mem.readI16(def_ctx_addr +% @offsetOf(types.BattleSideCtx, "remaining_hp"));
    const cpower = mem.readI16(def_ctx_addr +% @offsetOf(types.BattleSideCtx, "counter_power"));
    const counter_atk = computeCounterAttackPower(rem_hp, cpower);
    mem.writeI16(def_ctx_addr +% @offsetOf(types.BattleSideCtx, "attack_power"), counter_atk);
    applyScaledDamageNative(atk_ctx_addr, def_ctx_addr);
}


/// Native Zig post-combat HP clamping preventing mutual KO.
pub fn normalizeCombatRemainingHpNative(side_a: u32, side_b: u32) void {
    const rem_off = @offsetOf(types.BattleSideCtx, "remaining_hp");
    const a_hp = mem.readI16(side_a +% rem_off);
    const b_hp = mem.readI16(side_b +% rem_off);
    if (a_hp <= 0 or b_hp <= 0) {
        const resolved = clampCombatRemainingHp(a_hp, b_hp);
        if (a_hp <= 0) mem.writeI16(side_a +% rem_off, resolved.a);
        if (b_hp <= 0) mem.writeI16(side_b +% rem_off, resolved.b);
    }
}


/// Convert internal `0..100` HP to Advance Wars displayed `0..10` visual HP (`ceil(hp / 10)`).
pub fn visualHp(hp: u8) i32 {
    return if (hp == 0) 0 else @divTrunc(@as(i32, hp) - 1, 10) + 1;
}


/// Initialize combatant `BattleSideCtx` at `ctx_addr` for unit index `unit_idx` (`0x08022B6C`).
pub fn initBattleSideCtxNative(ctx_addr: u32, unit_idx: i16) void {
    const tbl_base = mem.unitListBase();
    const uptr = tbl_base +% @as(u32, @bitCast(@as(i32, unit_idx) *% @as(i32, types.unit_record_stride)));
    mem.writeU32(ctx_addr, uptr);

    const map_base = mem.cameraStateAddr();
    const ux = mem.readU8(uptr +% 2);
    const uy = mem.readU8(uptr +% 3);
    const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(map_base, uy));
    const tile_val = mem.readU8(
        types.MapWorkspace.tileAddrU8(map_base, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row_off) +% ux),
    );
    const terrain_id: u8 = tile_val & 0x1F;
    mem.writeU16(ctx_addr +% @offsetOf(types.BattleSideCtx, "terrain_id"), terrain_id);

    const army_idx: u16 = @truncate(types.UnitRecord.armySlotFromUnitOffset(uptr -% tbl_base));
    const stars = co.getTerrainDefenseStarsNative(army_idx, @as(i8, @bitCast(terrain_id)), mem.readU8(uptr));
    mem.writeI16(ctx_addr +% @offsetOf(types.BattleSideCtx, "terrain_stars"), stars);

    const hp_raw = mem.readU16(uptr +% @offsetOf(types.UnitRecord, "hp_flags"));
    mem.writeI16(ctx_addr +% @offsetOf(types.BattleSideCtx, "remaining_hp"), @intCast(hp_raw & 0x7F));
    mem.writeU16(ctx_addr +% @offsetOf(types.BattleSideCtx, "ammo"), types.UnitRecord.primaryAmmo(hp_raw));
    mem.writeU16(ctx_addr +% @offsetOf(types.BattleSideCtx, "weapon_used"), 0);
    mem.writeI16(ctx_addr +% @offsetOf(types.BattleSideCtx, "counter_power"), 0);
    mem.writeI16(ctx_addr +% @offsetOf(types.BattleSideCtx, "dealt_damage"), 0);
}


/// Select optimal weapon (`1` primary, `5` secondary), CO-adjusted base damage, and ammo consumption (`0x08022BFC`).
pub fn computeWeaponBaseDamageNative(atk_ctx_addr: u32, def_ctx_addr: u32, dist: i16, is_attacker: u8) void {
    const unit_list_base = mem.unitListBase();
    const atk_unit = mem.readU32(atk_ctx_addr);
    const def_unit = mem.readU32(def_ctx_addr);
    const atk_army: u16 = @truncate(types.UnitRecord.armySlotFromUnitOffset(atk_unit -% unit_list_base));
    const def_army: u16 = @truncate(types.UnitRecord.armySlotFromUnitOffset(def_unit -% unit_list_base));
    const atk_type = mem.readU8(atk_unit);
    const def_type = mem.readU8(def_unit);
    const atk_stats = types.UnitStats.entryAddr(atk_type);
    const min_range: i32 = mem.readU8(atk_stats +% types.UnitStats.min_range_off);
    const has_ammo = types.UnitRecord.hasPrimaryAmmo(mem.readU16(atk_unit +% @offsetOf(types.UnitRecord, "hp_flags")));

    var primary_dmg: u32 = 0;
    var secondary_dmg: u32 = 0;
    var sec_base_raw: u8 = 0;

    if (dist == 1) {
        sec_base_raw = mem.readU8(
            types.addr.secondary_damage_table +% ((@as(u32, atk_type) -% 1) *% types.damage_table_stride) +% (@as(u32, def_type) -% 1),
        );
        if (sec_base_raw != 0) {
            secondary_dmg = shared.scaleWeaponBaseByCo(sec_base_raw, atk_army, atk_type, def_army, def_type);
        }
        if (min_range == 1 and has_ammo) {
            primary_dmg = shared.computePrimaryWeaponDamage(def_unit, atk_army, def_army, atk_type, def_type);
        }
    } else if (min_range <= @as(i32, dist)) {
        const eff_max = co.effectiveMaxRangeNative(atk_unit);
        if (@as(i32, dist) <= eff_max and has_ammo and is_attacker == 1) {
            primary_dmg = shared.computePrimaryWeaponDamage(def_unit, atk_army, def_army, atk_type, def_type);
        }
    }

    if (primary_dmg > secondary_dmg) {
        mem.writeU16(atk_ctx_addr +% @offsetOf(types.BattleSideCtx, "weapon_used"), 1);
        mem.writeI16(atk_ctx_addr +% @offsetOf(types.BattleSideCtx, "counter_power"), @truncate(@as(i32, @bitCast(primary_dmg))));
        const ammo_addr = atk_ctx_addr +% @offsetOf(types.BattleSideCtx, "ammo");
        mem.writeU16(ammo_addr, mem.readU16(ammo_addr) -% 1);
    } else if (sec_base_raw != 0) {
        mem.writeU16(atk_ctx_addr +% @offsetOf(types.BattleSideCtx, "weapon_used"), 5);
        mem.writeI16(atk_ctx_addr +% @offsetOf(types.BattleSideCtx, "counter_power"), @truncate(@as(i32, @bitCast(secondary_dmg))));
    }
}


/// Scale `BattleSideCtx` attack power, defense %, deterministic preview damage, and luck roll (`0x080232C8`).
pub fn computeSidePowerAndLuckNative(ctx_addr: u32) void {
    const unit_ptr = mem.readU32(ctx_addr);
    const vis = visualHp(mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "hp_flags")) & 0x7F);
    const base_atk: i32 = mem.readI16(ctx_addr +% @offsetOf(types.BattleSideCtx, "counter_power"));
    const atk_scaled: i16 = @truncate(@divTrunc(vis *% base_atk, 10));
    mem.writeI16(ctx_addr +% @offsetOf(types.BattleSideCtx, "attack_power"), atk_scaled);

    const terrain_stars: i32 = mem.readI16(ctx_addr +% @offsetOf(types.BattleSideCtx, "terrain_stars"));
    const def_scaled: i16 = @truncate(@divTrunc(vis *% terrain_stars, 10));
    mem.writeI16(ctx_addr +% @offsetOf(types.BattleSideCtx, "defense_pct"), def_scaled);
    mem.writeI16(ctx_addr +% @offsetOf(types.BattleSideCtx, "preview_damage"), atk_scaled);

    if (atk_scaled == 0) return;

    const max_addr = ctx_addr +% @offsetOf(types.BattleSideCtx, "max_attack_power");
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fixed_luck_off) != 0) {
        const fixed_atk: i16 = atk_scaled +% 5;
        mem.writeI16(ctx_addr +% @offsetOf(types.BattleSideCtx, "attack_power"), fixed_atk);
        mem.writeI16(max_addr, fixed_atk);
        return;
    }

    const rng = math.nextRngNative();
    const army_slot: u16 = @truncate(types.UnitRecord.armySlotFromUnitOffset(unit_ptr -% mem.unitListBase()));
    const off = co.armyCoTableOffsetNative(army_slot);
    const co_entry = types.addr.co_data_table +% off.co_off +% off.active_off;
    const luck_bonus: i32 = mem.readU8(co_entry +% types.CoPower.luck_bonus_off);
    const bad_luck: i32 = mem.readU8(co_entry +% types.CoPower.bad_luck_off);
    const luck_span = luck_bonus + 10;
    const roll = @rem(@as(i32, @bitCast(rng)), luck_span);
    var new_atk: i16 = @truncate(@as(i32, mem.readU16(ctx_addr +% @offsetOf(types.BattleSideCtx, "attack_power"))) +% (roll - bad_luck));
    if (new_atk < 0) new_atk = 0;
    mem.writeI16(ctx_addr +% @offsetOf(types.BattleSideCtx, "attack_power"), new_atk);

    const max_atk: i16 = @truncate(@as(i32, mem.readU16(ctx_addr +% @offsetOf(types.BattleSideCtx, "preview_damage"))) +% luck_span);
    mem.writeI16(max_addr, max_atk);
}


/// Simulate full battle between `atk_unit_idx` (temporarily at `atk_pos_ptr`) and `def_unit_idx` (`0x08023550`).
pub fn simulateCombatNative(atk_unit_idx: i16, def_unit_idx: i16, atk_pos_ptr: u32) void {
    simulateCombatAtNative(atk_unit_idx, def_unit_idx, mem.readU16(atk_pos_ptr), mem.readU16(atk_pos_ptr +% 2));
}


/// Simulate full battle between `atk_unit_idx` (temporarily at `(atk_x, atk_y)`) and `def_unit_idx` (`0x08023550`).
pub fn simulateCombatAtNative(atk_unit_idx: i16, def_unit_idx: i16, atk_x: u16, atk_y: u16) void {
    const unit_list_base = mem.unitListBase();
    const atk_uptr = unit_list_base +% @as(u32, @bitCast(@as(i32, atk_unit_idx) *% @as(i32, types.unit_record_stride)));
    const orig_x = mem.readU8(atk_uptr +% @offsetOf(types.UnitRecord, "tile_x"));
    const orig_y = mem.readU8(atk_uptr +% @offsetOf(types.UnitRecord, "tile_y"));
    mem.writeU8(atk_uptr +% @offsetOf(types.UnitRecord, "tile_x"), @truncate(atk_x));
    mem.writeU8(atk_uptr +% @offsetOf(types.UnitRecord, "tile_y"), @truncate(atk_y));
    defer {
        mem.writeU8(atk_uptr +% @offsetOf(types.UnitRecord, "tile_x"), orig_x);
        mem.writeU8(atk_uptr +% @offsetOf(types.UnitRecord, "tile_y"), orig_y);
    }

    const atk_ctx = types.addr.battle_ctx_attacker;
    const def_ctx = types.addr.battle_ctx_defender;
    initBattleSideCtxNative(atk_ctx, atk_unit_idx);
    initBattleSideCtxNative(def_ctx, def_unit_idx);

    const def_uptr = mem.readU32(def_ctx);
    const dx = @abs(@as(i32, mem.readU8(atk_uptr +% 2)) - @as(i32, mem.readU8(def_uptr +% 2)));
    const dy = @abs(@as(i32, mem.readU8(atk_uptr +% 3)) - @as(i32, mem.readU8(def_uptr +% 3)));
    const dist: i16 = @intCast(dx + dy);

    computeWeaponBaseDamageNative(atk_ctx, def_ctx, dist, 1);
    computeWeaponBaseDamageNative(def_ctx, atk_ctx, dist, 0);
    computeSidePowerAndLuckNative(atk_ctx);
    computeSidePowerAndLuckNative(def_ctx);
    resolveCombatExchangeNative(atk_ctx, def_ctx);

    const prev_off = @offsetOf(types.BattleSideCtx, "preview_damage");
    const def_pct_off = @offsetOf(types.BattleSideCtx, "defense_pct");
    mem.writeI16(atk_ctx +% prev_off, @truncate(computeScaledDamage(mem.readI16(def_ctx +% def_pct_off), mem.readI16(atk_ctx +% prev_off))));
    mem.writeI16(def_ctx +% prev_off, @truncate(computeScaledDamage(mem.readI16(atk_ctx +% def_pct_off), mem.readI16(def_ctx +% prev_off))));
    normalizeCombatRemainingHpNative(atk_ctx, def_ctx);
}


/// Update post-combat fuel-byte bit 7 rank/damage parity bits on both combatants (`0x0802365C`).
pub fn updateCombatUnitBit7Native(side_a: u32, side_b: u32) void {
    inline for (.{ .{ side_a, side_b }, .{ side_b, side_a } }) |pair| {
        const target_ctx = pair[0];
        const opp_ctx = pair[1];
        const opp_uptr = mem.readU32(opp_ctx);
        const opp_vis_before = visualHp(mem.readU8(opp_uptr +% @offsetOf(types.UnitRecord, "hp_flags")) & 0x7F);
        const opp_rem: i32 = mem.readI16(opp_ctx +% @offsetOf(types.BattleSideCtx, "remaining_hp"));
        const lost_vis = if (opp_rem == 0)
            opp_vis_before
        else
            opp_vis_before - 1 - @divTrunc(opp_rem - 1, 10);

        const target_uptr = mem.readU32(target_ctx);
        const fuel_addr = target_uptr +% @offsetOf(types.UnitRecord, "fuel");
        const prev_byte = mem.readU8(fuel_addr);
        const new_bit = @as(u32, @bitCast(@as(i32, prev_byte >> 7) +% lost_vis)) << 7;
        mem.writeU8(fuel_addr, (prev_byte & 0x7F) | @as(u8, @truncate(new_bit)));
    }
}


/// Increment army kill counter (`+0x16`) and update max kill count (`+0x18`) on `killer_army` (`0x08024B88`).
pub fn recordArmyCombatKillNative(killer_army: u8) void {
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), killer_army);
    const kill_addr = slot_addr +% @offsetOf(types.UnitEntity, "kill_count");
    const max_addr = slot_addr +% @offsetOf(types.UnitEntity, "max_kill_count");
    const new_kills = mem.readU16(kill_addr) +% 1;
    mem.writeU16(kill_addr, new_kills);
    if (new_kills > mem.readU16(max_addr)) {
        mem.writeU16(max_addr, new_kills);
    }
}


/// Write surviving HP and primary ammo from `BattleSideCtx` back to the unit record; returns true if HP reached 0.
pub fn applyCombatHpAmmoNative(ctx_addr: u32) bool {
    const uptr = mem.readU32(ctx_addr);
    const hp_addr = uptr +% @offsetOf(types.UnitRecord, "hp_flags");
    const new_hp = mem.readU8(ctx_addr +% @offsetOf(types.BattleSideCtx, "remaining_hp")) & 0x7F;
    mem.writeU8(hp_addr, (mem.readU8(hp_addr) & 0x80) | new_hp);
    const ammo_bits: u16 = (mem.readU16(ctx_addr +% @offsetOf(types.BattleSideCtx, "ammo")) & 0x0F) << 7;
    mem.writeU16(hp_addr, (mem.readU16(hp_addr) & 0xF87F) | ammo_bits);
    return (mem.readU8(hp_addr) & 0x7F) == 0;
}


/// Initialize combatant `BattleSideCtx` at `r0` for unit index `i16(r1)` (`0x08022B6C`).
pub fn initBattleSideCtx() callconv(.c) void {
    if (!abi.enter(0x08022B6C)) return;
    if (comptime hal.config.is_native) {
        initBattleSideCtxNative(rt.r[0], @truncate(@as(i32, @bitCast(rt.r[1]))));
        abi.retLr();
        return;
    }
    abi.fetches(48);
    legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });

    const out = rt.r[0];
    const unit_idx = abi.signExtend16(@truncate(rt.r[1]));
    const tbl_base = abi.read32(abi.read32(0x08022BEC));
    const uptr = tbl_base +% @as(u32, @bitCast(unit_idx *% 12));
    abi.write32(out, uptr);

    const map_base = abi.read32(abi.read32(0x08022BF0));
    const ux = abi.read8(uptr +% 2);
    const uy = abi.read8(uptr +% 3);
    const row_off = abi.read16(map_base +% abi.read32(0x08022BF4) +% (@as(u32, uy) << 1));
    const tile_val = abi.read8(map_base +% abi.read32(0x08022BF8) +% row_off +% ux);
    const terrain_id: u32 = tile_val & 0x1F;
    abi.write16(out +% 4, @truncate(terrain_id));

    const byte_off = uptr -% tbl_base;
    const neg_prod = 0 -% (byte_off *% 0x5555_5555);
    const army_idx: u16 = @truncate(@as(u32, @bitCast(@as(i32, @bitCast(neg_prod)) >> 8)) +% 1);
    rt.r[4] = byte_off;
    rt.r[5] = out;
    rt.r[6] = 0;
    rt.r[0] = army_idx;
    rt.r[1] = terrain_id;
    rt.r[2] = abi.read8(uptr);
    if (!abi.call(co.getTerrainDefenseStars, 0x08022BC9)) return;

    abi.fetches(20);
    abi.write16(out +% 6, @truncate(@as(u32, @bitCast(abi.signExtend8(@truncate(rt.r[0]))))));
    const ptr2 = abi.read32(out);
    const hp_flags = abi.read8(ptr2 +% 4);
    abi.write16(out +% 8, hp_flags & 0x7F);
    const raw16 = abi.read16(ptr2 +% 4);
    const ammo = (@as(u32, raw16) << 21) >> 28;
    abi.write16(out +% 0xA, @truncate(ammo));
    abi.write16(out +% 0x18, 0);
    abi.write16(out +% 0x10, 0);
    abi.write16(out +% 0x12, 0);
    rt.r[1] = raw16;
    rt.r[2] = hp_flags;

    legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
    legacy_clusters.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}


/// Compute scaled battle damage `((100 - r0.0xE) * r1.0xC) / 100`, store in `r0.0x12`, subtract from target HP into `r0.0x8` (`0x080234A0`).
pub fn applyScaledBattleDamage() callconv(.c) void {
    if (!abi.enter(0x080234A0)) return;
    if (comptime hal.config.is_native) {
        applyScaledDamageNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(14);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const ctx = rt.r[0];
    rt.r[4] = ctx;
    const def_ctx = mem.readBattleSideCtx(ctx);
    const atk_ctx = mem.readBattleSideCtx(rt.r[1]);
    rt.r[0] = @bitCast((100 -% @as(i32, def_ctx.defense_pct)) *% @as(i32, atk_ctx.attack_power));
    rt.r[2] = 0xC;
    abi.setRegNz(&rt.r[1], 100);
    if (!bios.divSwiCall(0x080234B9)) return;

    abi.fetches(12);
    const dmg = rt.r[0];
    abi.write16(ctx +% @offsetOf(@import("../types.zig").BattleSideCtx, "dealt_damage"), @truncate(dmg));
    const cur_hp: u32 = mem.readUnitHp(def_ctx.unit_ptr);
    rt.cpuSub(&rt.r[1], cur_hp, dmg, true);
    abi.write16(ctx +% @offsetOf(@import("../types.zig").BattleSideCtx, "remaining_hp"), @truncate(rt.r[1]));

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


/// Resolve full combat exchange: attacker (`r0`) strikes defender (`r1`), scales defender counterattack power, and defender counterstrikes (`0x080234CC`).
pub fn resolveCombatExchange() callconv(.c) void {
    if (!abi.enter(0x080234CC)) return;
    if (comptime hal.config.is_native) {
        resolveCombatExchangeNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const atk = rt.r[0];
    const def = rt.r[1];
    rt.r[5] = atk;
    rt.r[4] = def;
    rt.r[0] = def;
    rt.r[1] = atk;
    if (!abi.call(applyScaledBattleDamage, 0x080234DB)) return;

    abi.fetches(7);
    const rem_off = @offsetOf(types.BattleSideCtx, "remaining_hp");
    const rem_hp: i32 = mem.readI16(def +% rem_off);
    var eff_hp: i32 = 0;
    rt.cpuSub(null, @bitCast(rem_hp), 0, true);
    if (rt.CPU_N == rt.CPU_V) {
        abi.fetches(3);
        eff_hp = rem_hp;
    }

    abi.fetches(10);
    const cp_off = @offsetOf(types.BattleSideCtx, "counter_power");
    const cpower: i32 = mem.readI16(def +% cp_off);
    abi.setRegNz(&rt.r[0], @bitCast(eff_hp *% cpower));
    abi.setRegNz(&rt.r[1], 100);
    if (!bios.divSwiCall(0x080234F7)) return;

    abi.fetches(7);
    mem.writeU16(def +% @offsetOf(types.BattleSideCtx, "attack_power"), @truncate(rt.r[0]));
    rt.r[0] = atk;
    rt.r[1] = def;
    if (!abi.call(applyScaledBattleDamage, 0x08023501)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


/// Normalize remaining HP on both battle sides (`r0`, `r1`), preventing mutual KO by keeping the higher side at `1` (`0x08023508`).
pub fn normalizeCombatRemainingHp() callconv(.c) void {
    if (!abi.enter(0x08023508)) return;
    if (comptime hal.config.is_native) {
        normalizeCombatRemainingHpNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const side_a = rt.r[0];
    const side_b = rt.r[1];
    const rem_off = @offsetOf(types.BattleSideCtx, "remaining_hp");
    rt.r[2] = side_a;
    rt.r[3] = side_b;
    rt.r[1] = rem_off;
    const a_i16 = mem.readI16(side_a +% rem_off);
    const a_hp: i32 = a_i16;
    const b_i16 = mem.readI16(side_b +% rem_off);
    const b_hp: i32 = b_i16;
    const resolved = clampCombatRemainingHp(a_i16, b_i16);
    rt.r[0] = @bitCast(a_hp);
    rt.cpuSub(null, rt.r[0], 0, true);

    var check_b_neg = false;
    if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) {
        check_b_neg = true;
    } else {
        abi.fetches(6);
        rt.r[4] = rem_off;
        rt.r[1] = @bitCast(b_hp);
        rt.cpuSub(null, rt.r[1], 0, true);
        if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) {
            abi.fetches(4);
            rt.cpuSub(null, @bitCast(a_hp), 0, true);
            if (rt.CPU_N != rt.CPU_V) {
                abi.fetches(4);
                abi.setRegNz(&rt.r[0], 0);
                mem.writeI16(side_a +% rem_off, resolved.a);
            }
            check_b_neg = true;
        } else {
            abi.fetches(4);
            rt.cpuSub(null, @bitCast(a_hp), @bitCast(b_hp), true);
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0);
            abi.setRegNz(&rt.r[0], 1);
            mem.writeI16(side_a +% rem_off, resolved.a);
            mem.writeI16(side_b +% rem_off, resolved.b);
        }
    }

    if (check_b_neg) {
        abi.fetches(6);
        rt.r[1] = rem_off;
        rt.r[0] = @bitCast(b_hp);
        rt.cpuSub(null, rt.r[0], 0, true);
        if (rt.CPU_N != rt.CPU_V) {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0);
            mem.writeI16(side_b +% rem_off, resolved.b);
        }
    }

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


/// Forward `(i16(r0), 0, cursor_state)` to `0x08026CA0` (`0x08026C88`).
pub fn setupBattlePreview() callconv(.c) void {
    if (!abi.enter(0x08026C88)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[0] = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    rt.r[2] = abi.read16(abi.read32(0x08026C9C));
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(showArmyHudOverlayCard, 0x08026C99)) return;
    abi.fetches(4);
    abi.popReturn();
}


/// Initialize left-side battle preview using `0x0808_1850[0]` and invoke `setupBattlePreview` (`0x08026F30`).
pub fn initLeftBattlePreview() callconv(.c) void {
    if (!abi.enter(0x08026F30)) return;
    shared.callWith26C88Arg(0, 0, 0x08026F48, 0x08026F4C, 0x08026F45);
}


/// Initialize right-side battle preview using `0x0808_1850[1]` and invoke `setupBattlePreview` (`0x08026F50`).
pub fn initRightBattlePreview() callconv(.c) void {
    if (!abi.enter(0x08026F50)) return;
    shared.callWith26C88Arg(1, 2, 0x08026F68, 0x08026F6C, 0x08026F65);
}


/// Apply Field Training day-2 map ID bonus (+4) when `battle_ui_state + 0x3E == 2` (`0x08022898`).
pub fn applyTrainingDay2BonusStateNative() void {
    const base = types.addr.battle_ui_state;
    if (mem.readU8(base +% 0x3E) == 2) {
        const map_id = mem.readU8(base +% types.BattleUiState.map_id_off);
        mem.writeU8(base +% types.BattleUiState.map_id_off, map_id +% 4);
    }
}


/// Apply Field Training day-2 map ID bonus (`0x08022898`).
pub fn applyTrainingDay2BonusState() callconv(.c) void {
    if (!abi.enter(0x08022898)) return;
    if (comptime hal.config.is_native) {
        applyTrainingDay2BonusStateNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.r[1] = types.addr.battle_ui_state;
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Advance `battle_ui_state.map_id` by `+6` or `+1` depending on campaign flag `1` (`0x080228B0`).
pub fn applyCampaignFlag1MapVariantNative() void {
    const flag = shared.callCampaignFlagQuery(1, 0x080228B9);
    const base = types.addr.battle_ui_state;
    const map_id = mem.readU8(base +% types.BattleUiState.map_id_off);
    mem.writeU8(base +% types.BattleUiState.map_id_off, map_id +% (if (flag == 0) @as(u8, 6) else 1));
}


/// Advance `map_id` by campaign flag `1` (`0x080228B0`).
pub fn applyCampaignFlag1MapVariant() callconv(.c) void {
    if (!abi.enter(0x080228B0)) return;
    if (comptime hal.config.is_native) {
        applyCampaignFlag1MapVariantNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus1DAbi, 0x080228B9)) return;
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
            abi.fetches(5);
            rt.r[1] = types.addr.battle_ui_state;
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[1] = types.addr.battle_ui_state;
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Advance `battle_ui_state.map_id` by `+4` if any of campaign flags `2, 3, 4` is `0`, else `+1` (`0x0802292C`).
pub fn applyCampaignFlags234MapVariantNative() void {
    const f2 = shared.callCampaignFlagQuery(2, 0x08022935);
    const f3 = shared.callCampaignFlagQuery(3, 0x08022941);
    const f4 = shared.callCampaignFlagQuery(4, 0x0802294B);
    const base = types.addr.battle_ui_state;
    const map_id = mem.readU8(base +% types.BattleUiState.map_id_off);
    const delta: u8 = if (f2 == 0 or f3 == 0 or f4 == 0) 4 else 1;
    mem.writeU8(base +% types.BattleUiState.map_id_off, map_id +% delta);
}


/// Advance `map_id` by campaign flags `2..4` (`0x0802292C`).
pub fn applyCampaignFlags234MapVariant() callconv(.c) void {
    if (!abi.enter(0x0802292C)) return;
    if (comptime hal.config.is_native) {
        applyCampaignFlags234MapVariantNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus1DAbi, 0x08022935)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus1DAbi, 0x08022941)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0x4);
            if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus1DAbi, 0x0802294B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[1] = types.addr.battle_ui_state;
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[1] = types.addr.battle_ui_state;
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 6;
        },
        else => unreachable,
    }
}


/// Advance `battle_ui_state.map_id` by `+2` if campaign flag `0x12` is `0`, else `+1` (`0x0802297C`).
pub fn applyCampaignFlag18MapVariantNative() void {
    const flag = shared.callCampaignFlagQuery(0x12, 0x08022985);
    const base = types.addr.battle_ui_state;
    const map_id = mem.readU8(base +% types.BattleUiState.map_id_off);
    mem.writeU8(base +% types.BattleUiState.map_id_off, map_id +% (if (flag == 0) @as(u8, 2) else 1));
}


/// Advance `map_id` by campaign flag `0x12` (`0x0802297C`).
pub fn applyCampaignFlag18MapVariant() callconv(.c) void {
    if (!abi.enter(0x0802297C)) return;
    if (comptime hal.config.is_native) {
        applyCampaignFlag18MapVariantNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], 0x12);
            if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus1DAbi, 0x08022985)) return;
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
            abi.fetches(5);
            rt.r[1] = types.addr.battle_ui_state;
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[1] = types.addr.battle_ui_state;
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Unlock campaign bonus maps when corresponding mission clear flags are set (`0x080229A8`).
pub fn unlockCampaignClearedBonusMapsNative() void {
    if (shared.callCampaignFlagQuery(0, 0x080229B1) != 0) {
        rt.r[0] = 1;
        rt.r[1] = 1;
        _ = shared.callAbiPreservingLr(campaign.scoring.campaignMissionFlagReadSlotAbi, 0x080229BF);
    }
    const flag_14 = shared.callCampaignFlagQuery(0x0E, 0x080229C5);
    const flag_15 = shared.callCampaignFlagQuery(0x0F, 0x080229CF);
    const flag_16 = shared.callCampaignFlagQuery(0x10, 0x080229D9);
    const flag_17 = shared.callCampaignFlagQuery(0x11, 0x080229E3);
    if (flag_14 != 0 and flag_15 != 0 and flag_16 != 0 and flag_17 != 0) {
        rt.r[0] = 5;
        rt.r[1] = 1;
        _ = shared.callAbiPreservingLr(campaign.scoring.campaignMissionFlagReadSlotAbi, 0x080229FF);
    }
    if (shared.callCampaignFlagQuery(5, 0x08022A05) != 0) {
        rt.r[0] = 3;
        rt.r[1] = 1;
        _ = shared.callAbiPreservingLr(campaign.scoring.campaignMissionFlagReadSlotAbi, 0x08022A13);
    }
    const flag_6 = shared.callCampaignFlagQuery(6, 0x08022A19);
    const flag_7 = shared.callCampaignFlagQuery(7, 0x08022A23);
    const flag_8 = shared.callCampaignFlagQuery(8, 0x08022A2D);
    const flag_9 = shared.callCampaignFlagQuery(9, 0x08022A37);
    if (flag_6 != 0 and flag_7 != 0 and flag_8 != 0 and flag_9 != 0) {
        rt.r[0] = 4;
        rt.r[1] = 1;
        _ = shared.callAbiPreservingLr(campaign.scoring.campaignMissionFlagReadSlotAbi, 0x08022A53);
    }
}


/// Unlock campaign bonus maps (`0x080229A8`).
pub fn unlockCampaignClearedBonusMaps() callconv(.c) void {
    if (!abi.enter(0x080229A8)) return;
    if (comptime hal.config.is_native) {
        unlockCampaignClearedBonusMapsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus1DAbi, 0x080229B1)) return;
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
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus1DAbi, 0x080229C5)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(campaign.scoring.campaignMissionFlagReadSlotAbi, 0x080229BF)) return;
            continue :blk 2;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0xF);
            if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus1DAbi, 0x080229CF)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0x10);
            if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus1DAbi, 0x080229D9)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0x11);
            if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus1DAbi, 0x080229E3)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus1DAbi, 0x08022A05)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(campaign.scoring.campaignMissionFlagReadSlotAbi, 0x08022A13)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x6);
            if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus1DAbi, 0x08022A19)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x5);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(campaign.scoring.campaignMissionFlagReadSlotAbi, 0x080229FF)) return;
            continue :blk 9;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0x7);
            if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus1DAbi, 0x08022A23)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0x8);
            if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus1DAbi, 0x08022A2D)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0x9);
            if (!abi.call(campaign.save_flags.campaignUnlockBitTestPlus1DAbi, 0x08022A37)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(campaign.scoring.campaignMissionFlagReadSlotAbi, 0x08022A53)) return;
            continue :blk 21;
        },
        else => unreachable,
    }
}


/// No-op battle hook stub (`0x080238B0`).
pub fn noopBattleHookNative() void {}


/// No-op battle hook stub (`0x080238B0`).
pub fn noopBattleHook() callconv(.c) void {
    if (!abi.enter(0x080238B0)) return;
    if (comptime hal.config.is_native) {
        noopBattleHookNative();
        abi.retLr();
        return;
    }
    abi.fetches(3);
    rt.recompReturn(rt.r[14]);
}


/// Consume daily fuel for `unit_ptr` and return `1` iff fuel reaches `0` and unit is air/sea (`0x08023978`).
pub fn consumeUnitDailyFuelAndCheckCrashNative(unit_ptr: u32) u8 {
    const utype = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "unit_type"));
    const status = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "status"));
    if ((status & types.UnitRecord.status_carried_mask) != 0) return 0;

    const tx = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
    const ty = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
    const ws = mem.cameraStateAddr();
    const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty));
    const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row_off) +% tx));
    const tid = tile_byte & 0x1F;

    if ((tile_byte & 0xE0) == mem.readU16(types.addr.active_army_owner_mask)) {
        if (mem.readU8(types.addr.unit_repair_terrain_table +% utype) == tid) return 0;
    }

    var base_drain: u8 = if ((status & types.UnitRecord.status_submerged_mask) != 0)
        5
    else
        mem.readU8(types.UnitStats.entryAddr(utype) +% types.UnitStats.daily_fuel_table_off +% tid);

    const active_army = mem.readU16(types.addr.active_cursor_state);
    const ent = mem.entitySlotAddr(mem.entityTableBase(), active_army);
    const active_flag = mem.readU8(ent +% @offsetOf(types.UnitEntity, "active_flag"));
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    const co_off = types.CoPower.coOffset(mem.readU8(ent +% @offsetOf(types.UnitEntity, "co_id")), co_enabled);
    const mod_ptr = mem.readU32(types.addr.co_data_table +% (@as(u32, active_flag) << 7) +% co_off +% types.CoPower.unit_mod_table_off +% (@as(u32, utype) << 2));
    const co_delta = mem.readU8(mod_ptr +% types.CoData.unit_mod_daily_fuel_off);

    const total_i8: i8 = @bitCast(@as(u8, co_delta +% base_drain));
    const drain: i8 = if (total_i8 < 0) 0 else total_i8;
    _ = &base_drain;

    const fuel_byte = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "fuel"));
    const cur_fuel: i32 = @intCast(fuel_byte & 0x7F);
    const next_fuel: u8 = if (cur_fuel > @as(i32, drain))
        (@as(u8, @truncate(@as(u32, @bitCast(cur_fuel -% @as(i32, drain))))) & 0x7F) | (fuel_byte & 0x80)
    else
        (fuel_byte & 0x80);
    mem.writeU8(unit_ptr +% @offsetOf(types.UnitRecord, "fuel"), next_fuel);

    if ((next_fuel & 0x7F) != 0) return 0;
    const move_domain = mem.readU8(types.UnitStats.entryAddr(utype) +% types.UnitStats.move_domain_off);
    return if ((move_domain & 0x30) != 0) 1 else 0;
}


/// Consume daily fuel for unit `r0` and return `1` in `r0` if air/sea unit crashes/sinks (`0x08023978`).
pub fn consumeUnitDailyFuelAndCheckCrash() callconv(.c) void {
    if (!abi.enter(0x08023978)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = consumeUnitDailyFuelAndCheckCrashNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(36);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = types.addr.camera_state_ptr;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[5] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[3] = types.MapWorkspace.row_table_off;
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[3] = types.MapWorkspace.fog_overlay_layer_off;
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.r[2] = types.addr.unit_stats_table;
            abi.setRegNz(&rt.r[7], 0x1F);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[3]);
            rt.r[4] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[5] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[12] = rt.r[2];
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
            abi.fetches(8);
            rt.r[1] = types.addr.active_army_owner_mask;
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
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
            abi.fetches(7);
            rt.r[0] = types.addr.unit_repair_terrain_table;
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[2] = abi.read8(rt.r[5] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x5);
            continue :blk 7;
        },
        7 => {
            abi.fetches(19);
            rt.r[7] = types.addr.co_data_table;
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[3] << 2);
            rt.r[2] = types.addr.active_cursor_state;
            rt.r[0] = types.addr.entity_table_ptr;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[0] = types.addr.battle_ui_state;
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 10;
        },
        10 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 12;
        },
        12 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[5] +% 0x6);
            abi.setRegNz(&rt.r[4], rt.r[2] << 25);
            abi.setRegNz(&rt.r[1], rt.r[4] >> 25);
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[5] +% 0x6, @truncate(rt.r[0]));
            continue :blk 15;
        },
        14 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[5] +% 0x6, @truncate(rt.r[1]));
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x7F);
            rt.r[5] = abi.read8(rt.r[5] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[12];
            abi.setRegNz(&rt.r[1], 0x30);
            rt.r[0] = abi.read8(rt.r[0] +% 0x14);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        else => unreachable,
    }
}


/// Find next un-acted unit in active army starting after `addr.unit_active_count`, wrapping at 50 (`0x08023AA8`).
pub fn findNextUnactedActiveArmyUnitNative() u32 {
    const cur_raw = mem.readU16(types.addr.unit_active_count);
    const base = mem.readU16(types.addr.active_army_unit_base);
    const unit_list = mem.unitListBase();

    var idx: u16 = cur_raw +% 1;
    while (idx <= 50) : (idx +%= 1) {
        const uptr = mem.unitRecordAddr(unit_list, @as(u32, base) +% idx);
        if (mem.readU8(uptr) != 0 and (mem.readU8(uptr +% 1) & types.UnitRecord.status_acted_mask) == 0) {
            mem.writeU16(types.addr.unit_active_count, if (@as(i16, @bitCast(idx)) > 49) 0 else idx);
            return mem.unitRecordAddr(mem.unitListBase(), @as(u32, mem.readU16(types.addr.active_army_unit_base)) +% idx);
        }
    }

    const cur_limit: i32 = @as(i32, @as(i16, @bitCast(cur_raw))) + 1;
    idx = 1;
    while (@as(i32, idx) < cur_limit) : (idx +%= 1) {
        const uptr = mem.unitRecordAddr(unit_list, @as(u32, base) +% idx);
        if (mem.readU8(uptr) != 0 and (mem.readU8(uptr +% 1) & types.UnitRecord.status_acted_mask) == 0) {
            mem.writeU16(types.addr.unit_active_count, if (@as(i16, @bitCast(idx)) > 49) 0 else idx);
            return mem.unitRecordAddr(mem.unitListBase(), @as(u32, mem.readU16(types.addr.active_army_unit_base)) +% idx);
        }
    }

    return 0;
}


/// Find next un-acted unit in active army and return its pointer in `r0` (`0x08023AA8`).
pub fn findNextUnactedActiveArmyUnit() callconv(.c) void {
    if (!abi.enter(0x08023AA8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = findNextUnactedActiveArmyUnitNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[1] = types.addr.unit_active_count;
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x32, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[4] = types.addr.active_army_unit_base;
            rt.r[5] = types.addr.unit_list_ptr;
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[5] = types.addr.active_army_unit_base;
            rt.r[6] = types.addr.unit_list_ptr;
            rt.r[12] = rt.r[4];
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 7;
        },
        5 => {
            abi.fetches(12);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(12);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], 0x32, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 4;
        },
        12 => {
            abi.fetches(7);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x31, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(8);
            rt.r[1] = rt.r[12];
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x31, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[2]));
            continue :blk 15;
        },
        15 => {
            abi.fetches(10);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 7;
        },
        16 => {
            abi.fetches(3);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[2]));
            continue :blk 17;
        },
        17 => {
            abi.fetches(10);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 7;
        },
        else => unreachable,
    }
}


/// Return `1` if `unit_ptr` at `(x, y)` is visible (non-submerged or spotted/revealed by allies) (`0x08023BFC`).
pub fn isUnitVisibleWithAlliesNative(unit_ptr: u32, x: u16, y: i16) u8 {
    if (unit_ptr == 0) return 1;
    if ((mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "status")) & types.UnitRecord.status_submerged_mask) == 0) return 1;

    const unit_idx = types.UnitRecord.unitIndexFromOffset(unit_ptr -% mem.unitListBase());
    const entity_base = mem.entityTableBase();
    const unit_ent = mem.entitySlotAddr(entity_base, ((unit_idx & 0xFFFF) >> 6) +% 1);
    if ((mem.readU8(unit_ent +% @offsetOf(types.UnitEntity, "flags_1c")) & 2) != 0) return 1;

    const sx: i16 = @bitCast(x);
    const sy: i16 = y;
    const ws = mem.cameraStateAddr();
    const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @as(u32, @intCast(sy))))));
    const cell: u32 = @bitCast(row_off +% @as(i32, sx));
    const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
    const prop_ent = mem.entitySlotAddr(entity_base, tile_byte >> 5);
    if ((mem.readU8(prop_ent +% @offsetOf(types.UnitEntity, "flags_1c")) & 2) != 0) return 1;

    var found: u16 = 0;
    if (sx > 0) found +%= map.cursor_fog.hasAlliedUnitAtTileNative(sx - 1, sy);
    if (sy > 0) found +%= map.cursor_fog.hasAlliedUnitAtTileNative(sx, sy - 1);
    const ws_cur = mem.cameraStateAddr();
    const width: i16 = @bitCast(mem.readU16(ws_cur));
    if (@as(i32, sx) < @as(i32, width) - 1) found +%= map.cursor_fog.hasAlliedUnitAtTileNative(sx + 1, sy);
    const height: i16 = @bitCast(mem.readU16(ws_cur +% 2));
    if (@as(i32, sy) < @as(i32, height) - 1) found +%= map.cursor_fog.hasAlliedUnitAtTileNative(sx, sy + 1);

    return if (found != 0) 1 else 0;
}


/// Return `1` in `r0` if `unit_ptr` (`r0`) at `(u16(r1), i16(r2))` is visible with allied detection (`0x08023BFC`).
pub fn isUnitVisibleWithAllies() callconv(.c) void {
    if (!abi.enter(0x08023BFC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isUnitVisibleWithAlliesNative(rt.r[0], @truncate(rt.r[1]), @bitCast(@as(u16, @truncate(rt.r[2]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = types.addr.unit_list_ptr;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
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
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[3], 0x0, true);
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
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[3] = abi.read8(rt.r[3] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 22);
            rt.r[0] = types.addr.entity_table_ptr;
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[8] = rt.r[0];
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[12] = rt.r[0];
            rt.r[1] = abi.read8(rt.r[1] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(28);
            rt.r[7] = types.addr.camera_state_ptr;
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.r[4] = types.MapWorkspace.row_table_off;
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = types.MapWorkspace.fog_overlay_layer_off;
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 5);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[0] = rt.r[12];
            rt.r[1] = abi.read8(rt.r[1] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.cursor_fog.hasAlliedUnitAtTile, 0x08023CA1)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            continue :blk 8;
        },
        10 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(map.cursor_fog.hasAlliedUnitAtTile, 0x08023CB5)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 11;
        },
        13 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.cursor_fog.hasAlliedUnitAtTile, 0x08023CD5)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 14;
        },
        16 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(map.cursor_fog.hasAlliedUnitAtTile, 0x08023CF5)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 17;
        },
        19 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        else => unreachable,
    }
}



/// Spawn and position a unit action popup sprite (low fuel, alert, capture, supply) (`0x08026870`).
pub fn showUnitActionPopupSpriteNative(tile_x: u8, tile_y: u8, anim_slot: i16, side_dir: u8) void {
    const slot_arg: u32 = @bitCast(@as(i32, anim_slot));
    rt.r[0] = slot_arg;
    _ = shared.callAbiPreservingLr(proc.procOamPalettePriorityBindAbi, 0x08026895);

    rt.r[0] = slot_arg;
    _ = shared.callAbiPreservingLr(sprite_anim.animHideOamAbi, 0x0802689B);

    rt.r[0] = slot_arg;
    rt.r[1] = 0x14D;
    rt.r[2] = 3;
    _ = shared.callAbiPreservingLr(proc.procOamAttrTilePalUpdateAbi, 0x080268A5);

    const cam = mem.readCameraState();
    const cam_tile_x: i32 = @as(i32, cam.cam_px_x) >> 4;
    var x_off: i32 = undefined;
    if (@as(i32, tile_x) - cam_tile_x <= 7) {
        x_off = 0x28;
        rt.r[0] = slot_arg;
        rt.r[1] = side_dir;
        _ = shared.callAbiPreservingLr(proc.procAnimFrameSetAbi, 0x080268D7);
    } else {
        x_off = -24;
        rt.r[0] = slot_arg;
        rt.r[1] = @as(u32, side_dir) +% 1;
        _ = shared.callAbiPreservingLr(proc.procAnimFrameSetAbi, 0x080268BF);
    }

    const cam_cur = mem.readCameraState();
    const px: i16 = @truncate(x_off + (@as(i32, tile_x) << 4) - @as(i32, cam_cur.cam_px_x));
    const py: i16 = @truncate((@as(i32, tile_y) << 4) - @as(i32, cam_cur.cam_px_y) + 8);
    rt.r[0] = @bitCast(@as(i32, anim_slot));
    rt.r[1] = @bitCast(@as(i32, px));
    rt.r[2] = @bitCast(@as(i32, py));
    _ = shared.callAbiPreservingLr(sprite_anim.animSetProcSlotPosAbi, 0x080268FF);

    rt.r[0] = 0x080C_D11C;
    rt.r[1] = 0x0601_29A0;
    rt.r[2] = 0x80 << 5;
    _ = shared.callAbiPreservingLr(dma.copyAutoAbi, 0x0802690B);

    rt.r[0] = 0x080E_93A8;
    rt.r[1] = 0x98 << 2;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x08026917);
}


/// Spawn and position unit action popup sprite (`0x08026870`).
pub fn showUnitActionPopupSprite() callconv(.c) void {
    if (!abi.enter(0x08026870)) return;
    if (comptime hal.config.is_native) {
        showUnitActionPopupSpriteNative(
            @truncate(rt.r[0]),
            @truncate(rt.r[1]),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
            @truncate(rt.r[3]),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[5], rt.r[3] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 16);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(proc.procOamPalettePriorityBindAbi, 0x08026895)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animHideOamAbi, 0x0802689B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080268C0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(proc.procOamAttrTilePalUpdateAbi, 0x080268A5)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080268C4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[6], 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(proc.procAnimFrameSetAbi, 0x080268D7)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            rt.r[6] = abi.read32(0x080268C8);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(proc.procAnimFrameSetAbi, 0x080268BF)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(22);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[7] << 4);
            rt.r[2] = abi.read32(0x08026924);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.r[2] = abi.read16(rt.r[3] +% 0x4);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[4] << 4);
            rt.r[3] = abi.read16(rt.r[3] +% 0x6);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            if (!sprite_anim.updateSpriteAnimCall(0x080268FF)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 6;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08026928);
            rt.r[1] = abi.read32(0x0802692C);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            if (!dma.copyAutoAbiCall(0x0802690B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08026930);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08026917)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Spawn low-fuel/alert unit popup sprite if `(tile_x, tile_y)` is in viewport (`0x08026934`).
pub fn spawnLowFuelOrAlertPopupNative(tile_x: u8, tile_y: u8) void {
    const cam = mem.readCameraState();
    const cam_tx: i32 = @as(i32, cam.cam_px_x) >> 4;
    const cam_ty: i32 = @as(i32, cam.cam_px_y) >> 4;
    if (@as(i32, tile_x) < cam_tx or @as(i32, tile_y) < cam_ty or
        @as(i32, tile_x) > cam_tx + 14 or @as(i32, tile_y) > cam_ty + 9)
    {
        return;
    }

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    abi.write32(rt.r[13], 0);
    rt.r[0] = 0x0828_9EB0;
    rt.r[1] = 0;
    rt.r[2] = 0x0828_2C98;
    rt.r[3] = 2;
    _ = shared.callAbiPreservingLr(proc.procEntitySlotSpawnAbi, 0x08026977);
    const anim_slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));

    rt.r[0] = @bitCast(@as(i32, anim_slot));
    rt.r[1] = 0xC0 << 1;
    rt.r[2] = 0xC0 << 1;
    _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordXYAbi, 0x08026989);

    showUnitActionPopupSpriteNative(tile_x, tile_y, anim_slot, 2);
}


/// Spawn low-fuel/alert unit popup sprite if visible (`0x08026934`).
pub fn spawnLowFuelOrAlertPopup() callconv(.c) void {
    if (!abi.enter(0x08026934)) return;
    if (comptime hal.config.is_native) {
        spawnLowFuelOrAlertPopupNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 24);
            rt.r[0] = abi.read32(0x0802699C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 20));
            rt.cpuSub(null, rt.r[6], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 20));
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080269A0);
            rt.r[2] = abi.read32(0x080269A4);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x2);
            if (!abi.call(proc.procEntitySlotSpawnAbi, 0x08026977)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordXYAbi, 0x08026989)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x2);
            if (!abi.call(showUnitActionPopupSprite, 0x08026995)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Spawn capture/supply unit popup sprite if `(tile_x, tile_y)` is in viewport (`0x080269A8`).
pub fn spawnCaptureOrSupplyPopupNative(tile_x: u8, tile_y: u8) void {
    const cam = mem.readCameraState();
    const cam_tx: i32 = @as(i32, cam.cam_px_x) >> 4;
    const cam_ty: i32 = @as(i32, cam.cam_px_y) >> 4;
    if (@as(i32, tile_x) < cam_tx or @as(i32, tile_y) < cam_ty or
        @as(i32, tile_x) > cam_tx + 14 or @as(i32, tile_y) > cam_ty + 9)
    {
        return;
    }

    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    abi.write32(rt.r[13], 0);
    rt.r[0] = 0x0828_9EC8;
    rt.r[1] = 0;
    rt.r[2] = 0x0828_2C98;
    rt.r[3] = 0;
    _ = shared.callAbiPreservingLr(proc.procEntitySlotSpawnAbi, 0x080269EB);
    const anim_slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));

    rt.r[0] = @bitCast(@as(i32, anim_slot));
    rt.r[1] = 0x80 << 2;
    rt.r[2] = 0x80 << 2;
    _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordXYAbi, 0x080269FD);

    showUnitActionPopupSpriteNative(tile_x, tile_y, anim_slot, 0);
}


/// Spawn capture/supply unit popup sprite if visible (`0x080269A8`).
pub fn spawnCaptureOrSupplyPopup() callconv(.c) void {
    if (!abi.enter(0x080269A8)) return;
    if (comptime hal.config.is_native) {
        spawnCaptureOrSupplyPopupNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 24);
            rt.r[0] = abi.read32(0x08026A10);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 20));
            rt.cpuSub(null, rt.r[6], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 20));
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08026A14);
            rt.r[2] = abi.read32(0x08026A18);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(proc.procEntitySlotSpawnAbi, 0x080269EB)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordXYAbi, 0x080269FD)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(showUnitActionPopupSprite, 0x08026A09)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Draw the active army's CO status portrait card and enqueue its 5-row tile/palette DMA transfers (`0x08026A30`).
pub fn drawActiveCoStatusPortraitNative() void {
    const active_slot = mem.readU16(types.addr.active_cursor_state);
    const ea = mem.entitySlotAddr(mem.entityTableBase(), active_slot);
    const co_id = mem.readU8(ea +% types.UnitEntity.co_id_off);
    const idx = mem.readU8(types.addr.co_portrait_idx_table +% co_id);
    const tiles_src = mem.readU32(types.addr.co_portrait_entry_table +% (@as(u32, idx) << 3));
    const pal_src = mem.readU32(types.addr.co_portrait_entry_table +% (@as(u32, idx) << 3) +% 4);

    const hq_x = mem.readU8(ea +% types.UnitEntity.hq_x_off);
    const half_w = mem.readU16(mem.cameraStateAddr()) >> 1;
    if (hq_x >= half_w) {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.co_status_bar_oam_coords +% 4)));
        rt.r[1] = @bitCast(@as(i32, mem.readI16(types.addr.co_status_bar_oam_coords +% 6)));
        rt.r[2] = types.addr.co_status_portrait_oam_right;
        rt.r[3] = 0;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x08026AB3);
    } else {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.co_status_bar_oam_coords +% 0)));
        rt.r[1] = @bitCast(@as(i32, mem.readI16(types.addr.co_status_bar_oam_coords +% 2)));
        rt.r[2] = types.addr.co_status_portrait_oam_left;
        rt.r[3] = 0;
        _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x08026A81);
    }

    const row_rets = [_]u32{ 0x08026AC5, 0x08026ADB, 0x08026AF3, 0x08026B0B, 0x08026B25 };
    var row: u16 = 0;
    while (row < 5) : (row += 1) {
        const tile_off: u32 = @as(u32, row * 5) +% 0x14D;
        rt.r[0] = tiles_src +% (@as(u32, row) *% 0xA0);
        rt.r[1] = 0x0601_0000 +% (tile_off << 5);
        rt.r[2] = 0xA0;
        _ = shared.callAbiPreservingLr(dma.enqueueOrCopyVblank, row_rets[row]);
    }

    rt.r[0] = pal_src;
    rt.r[1] = 0xB8 << 2;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x08026B31);
}


/// Draw the active army's CO status portrait card (`0x08026A30`).
pub fn drawActiveCoStatusPortrait() callconv(.c) void {
    if (!abi.enter(0x08026A30)) return;
    if (comptime hal.config.is_native) {
        drawActiveCoStatusPortraitNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(33);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[3] = abi.read32(0x08026A84);
            rt.r[1] = abi.read32(0x08026A88);
            rt.r[2] = abi.read32(0x08026A8C);
            rt.r[0] = abi.read32(0x08026A90);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1D);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.r[7] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x29, true);
            rt.r[0] = abi.read32(0x08026A94);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08026B3C);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x6);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08026B40);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08026AB3)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08026A98);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08026A9C);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08026A81)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x08026B44);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[5] = abi.read32(0x08026B48);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xA0);
            if (!dma.enqueueOrCopyAbiCall(0x08026AC5)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        5 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x5, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[2], 0xA0);
            if (!dma.enqueueOrCopyAbiCall(0x08026ADB)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x5, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[2], 0xA0);
            if (!dma.enqueueOrCopyAbiCall(0x08026AF3)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x5, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], 0xF0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[2], 0xA0);
            if (!dma.enqueueOrCopyAbiCall(0x08026B0B)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x5, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[6], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xA0);
            if (!dma.enqueueOrCopyAbiCall(0x08026B25)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xB8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08026B31)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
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


/// Animate the CO Power gauge palette color at slot `0xBF` based on CO Power readiness (`0x08026B4C`).
pub fn animateCoPowerReadyGaugePaletteNative() void {
    const frame = mem.readU32(types.addr.frame_gate_mask);
    const army_slot = mem.readU16(types.addr.battle_preview_army_slot);
    if ((army_slot -% 1) > 3) return;
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_powers_enabled_off) == 0) return;

    if (co.isCoPowerReadyNative(@truncate(army_slot)) != 0) {
        const off = ((frame >> 1) & 0xF) << 1;
        rt.r[0] = 0x080C_D0FC +% off;
        rt.r[1] = 0xBF << 2;
        rt.r[2] = 2;
        _ = shared.callAbiPreservingLr(dma.copyPaletteShadowAndHw, 0x08026B93);
    } else {
        const slot_cur = mem.readU16(types.addr.battle_preview_army_slot);
        const ea = mem.entitySlotAddr(mem.entityTableBase(), slot_cur);
        const army_id = mem.readU8(ea +% @offsetOf(types.UnitEntity, "army_id"));
        const base_off = (@as(u32, army_id) -% 1) << 5;
        const off = ((frame >> 2) & 0xF) << 1;
        rt.r[0] = 0x080C_D05C +% base_off +% off;
        rt.r[1] = 0xBF << 2;
        rt.r[2] = 2;
        _ = shared.callAbiPreservingLr(dma.copyPaletteShadowAndHw, 0x08026BD1);
    }
}


/// Animate the CO Power gauge palette color (`0x08026B4C`).
pub fn animateCoPowerReadyGaugePalette() callconv(.c) void {
    if (!abi.enter(0x08026B4C)) return;
    if (comptime hal.config.is_native) {
        animateCoPowerReadyGaugePaletteNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x4;
            rt.r[0] = abi.read32(0x08026B94);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[4] = abi.read32(0x08026B98);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08026B9C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(co.isCoPowerReady, 0x08026B75)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08026BA0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xBF);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x08026B93)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(24);
            rt.r[0] = abi.read32(0x08026BD8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 2);
            abi.setRegNz(&rt.r[2], 0xF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[2] = abi.read32(0x08026BDC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xBF);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x08026BD1)) return;
            continue :blk 1;
        },
        7 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}


/// Clamp `army_slot` CO meter to power cost and enqueue 15 star-segment DMA transfers (`0x08026BE0`).
pub fn drawCoPowerStarMeterNative(army_slot: u8) void {
    const cur: i32 = @bitCast(co.getCoMeterNative(army_slot));
    const cost = co.getCoPowerCostNative(army_slot);
    if (cur > cost) {
        co.setCoMeterNative(army_slot, @bitCast(cost));
    }

    const cur2: i32 = @bitCast(co.getCoMeterNative(army_slot));
    var fill_tier: u32 = 0;
    if (cur2 >= 0) {
        const scaled = cur2 *% 0x76;
        const div_res = bios.div(scaled, co.getCoPowerCostNative(army_slot));
        fill_tier = @as(u8, @truncate(@as(u32, @bitCast(div_res))));
    }

    const row_base = types.addr.co_star_fill_pattern_table +% (fill_tier *% 14);
    var i: u32 = 0;
    while (i <= 14) : (i += 1) {
        const entry = types.addr.co_star_segment_table +% (i << 3);
        const tile_base = mem.readU16(entry +% 0);
        const tile_count = mem.readU16(entry +% 2);
        const vram_tile = mem.readU16(entry +% 4);
        const step = mem.readU8(row_base +% i);
        const src = 0x080C_931C +% ((@as(u32, tile_base) +% @as(u32, step) *% @as(u32, tile_count)) << 5);
        const dst = 0x0601_0000 +% (@as(u32, vram_tile) << 5);
        const size = (@as(u32, tile_count) << 21) >> 16;
        rt.r[0] = src;
        rt.r[1] = dst;
        rt.r[2] = size;
        _ = shared.callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x08026C69);
    }
}


/// Clamp CO meter and draw 15 CO Power star meter segments (`0x08026BE0`).
pub fn drawCoPowerStarMeter() callconv(.c) void {
    if (!abi.enter(0x08026BE0)) return;
    if (comptime hal.config.is_native) {
        drawCoPowerStarMeterNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(co.coEntityFundsReadAbi, 0x08026BEF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(co.getCoPowerCost, 0x08026BF7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(co.coEntityFundsReadAbi, 0x08026C0F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(co.getCoPowerCost, 0x08026C01)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(co.coEntityFundsSetAbi, 0x08026C09)) return;
            continue :blk 3;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(co.coEntityFundsReadAbi, 0x08026C1D)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.r[6] = abi.read32(0x08026C78);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], rt.r[0] << 1);
            continue :blk 11;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x76);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(co.getCoPowerCost, 0x08026C29)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(23);
            rt.r[0] = abi.read32(0x08026C7C);
            abi.setRegNz(&rt.r[3], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read16(rt.r[3] +% 0x2);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08026C80);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[3] << 5);
            rt.r[3] = abi.read32(0x08026C84);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 21);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            if (!dma.enqueueOrCopyAbiCall(0x08026C69)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!bios.divSwiCall(0x08026C31)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xE, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            continue :blk 9;
        },
        15 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Show the army HUD overlay card at `(x_px, y_px)` for `army_slot` (`0x08026CA0`).
pub fn showArmyHudOverlayCardNative(x_px: i16, y_px: u16, army_slot: u16) void {
    mem.writeU16(types.addr.battle_preview_army_slot, army_slot);
    const ui_base = types.addr.battle_ui_state;
    const x_u16: u16 = @bitCast(x_px);
    const x_i32: i32 = x_px;
    const y_i32: i32 = @as(i16, @bitCast(y_px));

    if (mem.readU8(ui_base +% types.BattleUiState.neutral_hq_flag_off) == 0) {
        const y9 = (@as(u32, y_px) +% 9) & 0xFFFF;
        rt.r[0] = @as(u32, @bitCast(x_i32 + 9)) & 0x1FF;
        rt.r[1] = y9;
        rt.r[2] = 0x0808_16FC;
        _ = shared.callAbiPreservingLr(hw.applyPaletteBrightnessAbi, 0x08026D47);

        var show_gold = mem.readU8(ui_base +% types.BattleUiState.fog_enabled_off) == 0;
        if (!show_gold) {
            const ea = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
            if ((mem.readU8(ea +% types.UnitEntity.flags_1c_off) & 2) != 0) {
                show_gold = true;
            }
        }
        if (show_gold) {
            const ea = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
            facade.combat_flow.drawHudDecimalDigitsNative(
                @truncate(@as(u32, @bitCast(x_i32 + 0x39)) & 0x1FF),
                @truncate((@as(u32, y_px) +% 8) & 0xFFFF),
                mem.readU32(ea +% @offsetOf(types.UnitEntity, "gold")),
            );
        } else {
            rt.r[0] = @as(u32, @bitCast(x_i32 + 0x39)) & 0x1FF;
            rt.r[1] = y9;
            rt.r[2] = 0x0808_1858;
            _ = shared.callAbiPreservingLr(hw.applyPaletteBrightnessAbi, 0x08026D75);
        }
    } else {
        rt.r[0] = @as(u32, @bitCast(x_i32 + 9)) & 0x1FF;
        rt.r[1] = (@as(u32, y_px) +% 9) & 0xFFFF;
        rt.r[2] = 0x0808_1854;
        _ = shared.callAbiPreservingLr(hw.applyPaletteBrightnessAbi, 0x08026CF1);

        facade.combat_flow.drawHudDecimalDigitsNative(
            @truncate(@as(u32, @bitCast(x_i32 + 0x39)) & 0x1FF),
            @truncate(@as(u32, @bitCast(y_i32 + 8)) & 0xFFFF),
            mem.readU16(types.addr.day_counter),
        );
    }

    rt.r[0] = @as(u32, x_u16) & 0x1FF;
    rt.r[1] = @bitCast(y_i32);
    rt.r[2] = types.addr.army_hud_card_oam_table;
    rt.r[3] = 0;
    _ = shared.callAbiPreservingLr(hw.callIwramHandler6725Abi, 0x08026DBD);

    const ent_base = mem.entityTableBase();
    const ea = mem.entitySlotAddr(ent_base, army_slot);
    const co_id = mem.readU8(ea +% types.UnitEntity.co_id_off);

    rt.r[0] = co_id;
    _ = shared.callAbiPreservingLr(co.coUnitPalettePtrAbi, 0x08026DCF);
    rt.r[1] = 0xF0 << 2;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x08026DD9);

    rt.r[0] = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), army_slot) +% types.UnitEntity.co_id_off);
    rt.r[1] = 0x2A;
    _ = shared.callAbiPreservingLr(link.linkFxUploadLargeCoPortraitAbi, 0x08026DE5);

    rt.r[0] = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), army_slot) +% types.UnitEntity.co_id_off);
    _ = shared.callAbiPreservingLr(co.coPortraitSmallPtrAbi, 0x08026DEF);
    rt.r[1] = 0x0601_0640;
    rt.r[2] = 0x80;
    _ = shared.callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x08026DF7);

    const slot_u8: u8 = @truncate(army_slot);
    drawCoPowerStarMeterNative(slot_u8);
    if (co.tryActivateCoPowerNative(slot_u8) != 0) {
        rt.r[0] = 0x75;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08026E15);
    }
}


/// Show the army HUD overlay card (`0x08026CA0`).
pub fn showArmyHudOverlayCard() callconv(.c) void {
    if (!abi.enter(0x08026CA0)) return;
    if (comptime hal.config.is_native) {
        showArmyHudOverlayCardNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @truncate(rt.r[1]),
            @truncate(rt.r[2]),
        );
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
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[10] = rt.r[2];
            rt.r[0] = abi.read32(0x08026D10);
            rt.r[2] = rt.r[10];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[6] = abi.read32(0x08026D14);
            rt.r[8] = rt.r[6];
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            rt.r[2] = abi.read32(0x08026D78);
            rt.r[9] = rt.r[2];
            rt.r[6] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.setRegNz(&rt.r[4], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], 0x90);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            rt.r[2] = abi.read32(0x08026D7C);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!dma.copyOamOrTilesCall(0x08026D47)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            rt.r[9] = rt.r[5];
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            rt.r[2] = abi.read32(0x08026D18);
            rt.r[8] = rt.r[2];
            rt.r[6] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.setRegNz(&rt.r[6], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[2], 0x90);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[2] = abi.read32(0x08026D1C);
            if (!dma.copyOamOrTilesCall(0x08026CF1)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read8(rt.r[1] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x39, true);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x8, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.r[0] = abi.read32(0x08026D20);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(facade.combat_flow.drawHudDecimalDigits, 0x08026D09)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08026D80);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x39, true);
            rt.r[6] = abi.read32(0x08026E24);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[2] = abi.read32(0x08026E28);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x68);
            rt.r[6] = rt.r[10];
            abi.setRegNz(&rt.r[6], rt.r[6] *% rt.r[2]);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            if (!abi.call(facade.combat_flow.drawHudDecimalDigits, 0x08026DAF)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            rt.r[5] = rt.r[9];
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            continue :blk 9;
        },
        8 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x39, true);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[2] = abi.read32(0x08026D84);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!dma.copyOamOrTilesCall(0x08026D75)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 7);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 23);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.r[2] = abi.read32(0x08026E2C);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08026DBD)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            continue :blk 9;
        },
        11 => {
            abi.fetches(11);
            rt.r[5] = abi.read32(0x08026E28);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(co.coUnitPalettePtrAbi, 0x08026DCF)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08026DD9)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            abi.setRegNz(&rt.r[1], 0x2A);
            if (!abi.call(link.linkFxUploadLargeCoPortraitAbi, 0x08026DE5)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1D);
            if (!abi.call(co.coPortraitSmallPtrAbi, 0x08026DEF)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08026E30);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x08026DF7)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(8);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[4], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(drawCoPowerStarMeter, 0x08026E03)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.tryActivateCoPower, 0x08026E09)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x75, 0x08026E15)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(9);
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
        else => unreachable,
    }
}


/// Ease battle preview HUD panel position right (`0x0300_33E0`, target `0xA0`, off-screen wrap `0xFA`) (`0x08026E34`).
pub fn slideBattlePreviewRightNative() void {
    const state = types.addr.battle_preview_slide_state;
    const cur = mem.readI32(state +% 4);
    if (cur <= 3) {
        mem.writeU8(state, 1);
        const nx = cur - @divTrunc(cur + 0x57, 2);
        mem.writeU32(state +% 4, @bitCast(if (nx <= -0x56) @as(i32, 0xFA) else nx));
    }
    const cur2 = mem.readI32(state +% 4);
    if (cur2 > 0xA0) {
        const nx2 = cur2 - @divTrunc(cur2 - 0xA0, 2);
        mem.writeU32(state +% 4, @bitCast(if (nx2 <= 0xA1) @as(i32, 0xA0) else nx2));
    }
}


/// Ease battle preview HUD panel position right (`0x08026E34`).
pub fn slideBattlePreviewRight() callconv(.c) void {
    if (!abi.enter(0x08026E34)) return;
    if (comptime hal.config.is_native) {
        slideBattlePreviewRightNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08026E7C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x57, true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x56);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0xA0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            continue :blk 2;
        },
        4 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA0, true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0xA1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            continue :blk 5;
        },
        else => unreachable,
    }
}


/// Ease battle preview HUD panel position left (`0x0300_33E0`, target `3`, off-screen wrap `-0x57`) (`0x08026E80`).
pub fn slideBattlePreviewLeftNative() void {
    const state = types.addr.battle_preview_slide_state;
    const cur = mem.readI32(state +% 4);
    if (cur > 0x9F) {
        mem.writeU8(state, 0);
        const nx = cur - @divTrunc(cur - 0xFA, 2);
        mem.writeU32(state +% 4, @bitCast(if (nx > 0xF8) @as(i32, -0x57) else nx));
    }
    const cur2 = mem.readI32(state +% 4);
    if (cur2 <= 2) {
        const nx2 = cur2 - @divTrunc(cur2 - 3, 2);
        mem.writeU32(state +% 4, @bitCast(if (nx2 > 1) @as(i32, 3) else nx2));
    }
}


/// Ease battle preview HUD panel position left (`0x08026E80`).
pub fn slideBattlePreviewLeft() callconv(.c) void {
    if (!abi.enter(0x08026E80)) return;
    if (comptime hal.config.is_native) {
        slideBattlePreviewLeftNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08026EC4);
            rt.r[2] = abi.read32(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x9F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xFA, true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0xF8, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(10);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x3, true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x57);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            continue :blk 1;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Update sliding battle preview proc based on cursor screen position (`0x08026EC8`).
pub fn updateSlidingBattlePreviewProcNative() void {
    const cam = mem.readCameraState();
    const cur_tx = mem.readU16(types.addr.cursor_tile_x);
    const cur_ty = mem.readU16(types.addr.cursor_tile_y);
    const rel_x: i16 = @truncate(@as(i32, cur_tx << 4) -% @as(i32, cam.cam_px_x));
    const rel_y: i16 = @truncate(@as(i32, cur_ty << 4) -% @as(i32, cam.cam_px_y));

    if (rel_y > 0x4F) {
        if (mem.readU8(types.addr.hud_panel_state) == 1) {
            slideBattlePreviewRightNative();
        } else {
            slideBattlePreviewLeftNative();
        }
    } else if (rel_x <= 0x7F) {
        slideBattlePreviewRightNative();
    } else {
        slideBattlePreviewLeftNative();
    }

    rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.hud_panel_state +% 4)));
    _ = shared.callAbiPreservingLr(setupBattlePreview, 0x08026F27);
}


/// Update sliding battle preview proc (`0x08026EC8`).
pub fn updateSlidingBattlePreviewProc() callconv(.c) void {
    if (!abi.enter(0x08026EC8)) return;
    if (comptime hal.config.is_native) {
        updateSlidingBattlePreviewProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            abi.pushLr();
            rt.r[2] = abi.read32(0x08026EFC);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.r[1] = abi.read32(0x08026F00);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[2] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[2] << 4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08026F14);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x7F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(slideBattlePreviewRight, 0x08026F11)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(slideBattlePreviewLeft, 0x08026F1D)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(slideBattlePreviewLeft, 0x08026EF9)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08026F2C);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(setupBattlePreview, 0x08026F27)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        9 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Update corner battle preview proc choosing left or right corner (`0x08026F70`).
pub fn updateCornerBattlePreviewProcNative() void {
    const cam = mem.readCameraState();
    const cur_tx = mem.readU16(types.addr.cursor_tile_x);
    const cur_ty = mem.readU16(types.addr.cursor_tile_y);
    const rel_x: i16 = @truncate(@as(i32, cur_tx << 4) -% @as(i32, cam.cam_px_x));
    const rel_y: i16 = @truncate(@as(i32, cur_ty << 4) -% @as(i32, cam.cam_px_y));

    if (rel_y > 0x4F) {
        if (mem.readU8(types.addr.hud_panel_state) == 0) {
            _ = shared.callAbiPreservingLr(initLeftBattlePreview, 0x08026FB9);
        } else {
            _ = shared.callAbiPreservingLr(initRightBattlePreview, 0x08026FC5);
        }
    } else if (rel_x > 0x7F) {
        _ = shared.callAbiPreservingLr(initLeftBattlePreview, 0x08026FB9);
    } else {
        _ = shared.callAbiPreservingLr(initRightBattlePreview, 0x08026FA1);
    }
}


/// Update corner battle preview proc (`0x08026F70`).
pub fn updateCornerBattlePreviewProc() callconv(.c) void {
    if (!abi.enter(0x08026F70)) return;
    if (comptime hal.config.is_native) {
        updateCornerBattlePreviewProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            abi.pushLr();
            rt.r[2] = abi.read32(0x08026FA4);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.r[1] = abi.read32(0x08026FA8);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[2] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[2] << 4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08026FBC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x7F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(initLeftBattlePreview, 0x08026FB9)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(initRightBattlePreview, 0x08026FC5)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(initRightBattlePreview, 0x08026FA1)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        else => unreachable,
    }
}


/// Attach a battle preview update callback (`mode`: `0`=sliding, `1`=left, `2`=right, `3`=corner) (`0x08026FC8`).
pub fn attachBattlePreviewModeProcNative(mode: u8) void {
    switch (mode) {
        0 => {
            rt.r[0] = 0x0802_6EC9;
            rt.r[1] = 0;
            _ = shared.callAbiPreservingLr(sprite_anim.oamQueuePushIndexedAbi, 0x08027001);
        },
        1 => {
            rt.r[0] = 0x0802_6F31;
            rt.r[1] = 0;
            _ = shared.callAbiPreservingLr(sprite_anim.oamQueuePushIndexedAbi, 0x08027001);
        },
        2 => {
            rt.r[0] = 0x0802_6F51;
            rt.r[1] = 0;
            _ = shared.callAbiPreservingLr(sprite_anim.oamQueuePushIndexedAbi, 0x08027001);
        },
        3 => {
            rt.r[0] = 0x0802_6F71;
            rt.r[1] = 0;
            _ = shared.callAbiPreservingLr(sprite_anim.oamQueuePushIndexedAbi, 0x08027011);
        },
        else => {},
    }
}


/// Attach battle preview update callback (`0x08026FC8`).
pub fn attachBattlePreviewModeProc() callconv(.c) void {
    if (!abi.enter(0x08026FC8)) return;
    if (comptime hal.config.is_native) {
        attachBattlePreviewModeProcNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08026FF4);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(sprite_anim.oamQueuePushIndexedAbi, 0x08027001)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(3);
            continue :blk 11;
        },
        7 => {
            abi.fetches(3);
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08026FEC);
            continue :blk 3;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x08027004);
            continue :blk 3;
        },
        11 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        12 => {
            abi.fetches(3);
            continue :blk 11;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08027014);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(sprite_anim.oamQueuePushIndexedAbi, 0x08027011)) return;
            continue :blk 11;
        },
        else => unreachable,
    }
}


/// Initialize property capture animation GFX, palettes, and 3 sprite slots (`0x080271B8`).
pub fn initPropertyCaptureAnimNative() void {
    rt.r[0] = 0x080C_463C;
    rt.r[1] = 0x0601_5560;
    rt.r[2] = 0x88 << 2;
    _ = shared.callAbiPreservingLr(dma.copyAutoAbi, 0x080271C7);

    const ws = mem.cameraStateAddr();
    const cap = mem.readU32(types.addr.capture_anim_state_ptr);
    const tx = mem.readU16(cap +% 0xC);
    const ty = mem.readU16(cap +% 0xE);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty))) +% tx;
    const terrain_raw = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F;

    const gfx: u32 = switch (terrain_raw) {
        6 => 0x080C_11A8,
        14 => 0x080C_15A8,
        10 => 0x080C_19A8,
        11 => 0x080C_1DA8,
        8 => blk: {
            const prev_owner = mem.readI8(cap +% 6);
            const ea = mem.entityTableBase() +% @as(u32, @bitCast(@as(i32, prev_owner) *% @as(i32, types.entity_stride)));
            const army_id = mem.readU8(ea +% @offsetOf(types.UnitEntity, "army_id"));
            break :blk 0x080C_21A8 +% ((@as(u32, army_id) -% 1) << 10);
        },
        else => 0,
    };

    rt.r[0] = gfx;
    rt.r[1] = 0x0601_3A20;
    rt.r[2] = 0x80 << 3;
    _ = shared.callAbiPreservingLr(dma.copyAutoAbi, 0x08027285);

    rt.r[0] = 0x080C_0728;
    rt.r[1] = 0x0601_29A0;
    rt.r[2] = 0xA8 << 4;
    _ = shared.callAbiPreservingLr(dma.copyAutoAbi, 0x08027291);

    const cap2 = mem.readU32(types.addr.capture_anim_state_ptr);
    rt.r[0] = @bitCast(@as(i32, mem.readI8(cap2 +% 7)));
    _ = shared.callAbiPreservingLr(co.coLookupRosterSlotAAbi, 0x080272A1);
    const vram_idx: u32 = @as(u8, @truncate(rt.r[0]));
    rt.r[0] = mem.readU32(types.addr.capture_anim_table_a73c +% 4 +% (vram_idx << 2));
    rt.r[1] = 0x0601_3420;
    _ = shared.callAbiPreservingLr(hw.dispatchDmaCallbackAbi, 0x080272B1);

    const pal_base: u32 = 0x080C_35A8;
    rt.r[0] = pal_base;
    rt.r[1] = 0x98 << 2;
    rt.r[2] = 0x20;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitB, 0x080272BF);

    const cap3 = mem.readU32(types.addr.capture_anim_state_ptr);
    const prev_ea = mem.entityTableBase() +% @as(u32, @bitCast(@as(i32, mem.readI8(cap3 +% 6)) *% @as(i32, types.entity_stride)));
    const prev_army = mem.readU8(prev_ea +% @offsetOf(types.UnitEntity, "army_id"));
    rt.r[0] = pal_base +% ((@as(u32, prev_army) +% 1) << 5);
    rt.r[1] = 0xA0 << 2;
    rt.r[2] = 0xC;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitB, 0x080272E3);

    const cap4 = mem.readU32(types.addr.capture_anim_state_ptr);
    const new_ea = mem.entityTableBase() +% @as(u32, @bitCast(@as(i32, mem.readI8(cap4 +% 7)) *% @as(i32, types.entity_stride)));
    const new_army = mem.readU8(new_ea +% @offsetOf(types.UnitEntity, "army_id"));
    rt.r[0] = pal_base +% 0xC +% ((@as(u32, new_army) +% 1) << 5);
    rt.r[1] = 0xA3 << 2;
    rt.r[2] = 0x14;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitB, 0x08027305);

    const cap5 = mem.readU32(types.addr.capture_anim_state_ptr);
    const cam = mem.readCameraState();
    var sx: i16 = @truncate((@as(i32, mem.readU16(cap5 +% 0xC)) << 4) - @as(i32, cam.cam_px_x) + 8);
    var sy: i16 = @truncate((@as(i32, mem.readU16(cap5 +% 0xE)) << 4) - @as(i32, cam.cam_px_y));
    if (sx <= 0x17) sx = 0x18;
    if (sx > 0xD8) sx = 0xD8;
    if (sy <= 0x2F) sy = 0x30;
    if (sy > 0x80) sy = 0x80;

    const sx_u16: u16 = @bitCast(sx);
    const sy_u16: u16 = @bitCast(sy);
    const cur_pts_off: i16 = @truncate(@as(i32, sy) + 0xE - (@as(i32, mem.readI8(cap5 +% 4)) * 2));
    mem.writeU16(cap5 +% 0x10, sx_u16);
    mem.writeU16(cap5 +% 0x12, sy_u16);
    mem.writeU16(cap5 +% 0x14, sx_u16);
    mem.writeU16(cap5 +% 0x16, @bitCast(@as(i16, @truncate(@as(i32, sy) + 0xE))));
    mem.writeU16(cap5 +% 0x18, sx_u16);
    mem.writeU16(cap5 +% 0x1A, @bitCast(cur_pts_off));
    mem.writeU16(cap5 +% 0x1C, sx_u16);
    mem.writeU16(cap5 +% 0x1E, sy_u16);

    rt.r[0] = @bitCast(@as(i32, mem.readI16(cap5 +% 0x10)));
    rt.r[1] = @bitCast(@as(i32, mem.readI16(cap5 +% 0x12)));
    _ = shared.callAbiPreservingLr(unit.overlay.unitSpawnEffectVariantAAbi, 0x08027377);
    mem.writeU8(mem.readU32(types.addr.capture_anim_state_ptr) +% 8, @truncate(rt.r[0]));

    const cap6 = mem.readU32(types.addr.capture_anim_state_ptr);
    rt.r[0] = @bitCast(@as(i32, mem.readI16(cap6 +% 0x14)));
    rt.r[1] = @bitCast(@as(i32, mem.readI16(cap6 +% 0x16)));
    _ = shared.callAbiPreservingLr(unit.overlay.unitSpawnEffectVariantBAbi, 0x08027389);
    mem.writeU8(mem.readU32(types.addr.capture_anim_state_ptr) +% 9, @truncate(rt.r[0]));

    const cap7 = mem.readU32(types.addr.capture_anim_state_ptr);
    rt.r[0] = @bitCast(@as(i32, mem.readI16(cap7 +% 0x18)));
    rt.r[1] = @bitCast(@as(i32, mem.readI16(cap7 +% 0x1A)));
    _ = shared.callAbiPreservingLr(unit.overlay.unitSpawnEffectVariantCAbi, 0x0802739B);
    const cap8 = mem.readU32(types.addr.capture_anim_state_ptr);
    mem.writeU8(cap8 +% 0xA, @truncate(rt.r[0]));
    mem.writeU8(cap8 +% 0xB, 0xFF);
    mem.writeU16(cap8, 0);
}


/// Initialize property capture animation GFX, palettes, and 3 sprite slots (`0x080271B8`).
pub fn initPropertyCaptureAnim() callconv(.c) void {
    if (!abi.enter(0x080271B8)) return;
    if (comptime hal.config.is_native) {
        initPropertyCaptureAnimNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[0] = abi.read32(0x080271FC);
            rt.r[1] = abi.read32(0x08027200);
            abi.setRegNz(&rt.r[2], 0x88);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            if (!dma.copyAutoAbiCall(0x080271C7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(23);
            rt.r[0] = abi.read32(0x08027204);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08027208);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[3] +% 0xE);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[5] = abi.read32(0x0802720C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0xC);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read32(0x08027210);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080273BC);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!dma.copyAutoAbiCall(0x08027285)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08027214);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0802723C => continue :blk 5,
                0x08027278 => continue :blk 2,
                0x0802725C => continue :blk 9,
                0x0802724C => continue :blk 7,
                0x08027254 => continue :blk 8,
                0x08027244 => continue :blk 6,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080273C0);
            rt.r[1] = abi.read32(0x080273C4);
            abi.setRegNz(&rt.r[2], 0xA8);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08027291)) return;
            continue :blk 10;
        },
        5 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08027240);
            continue :blk 2;
        },
        6 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08027248);
            continue :blk 2;
        },
        7 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08027250);
            continue :blk 2;
        },
        8 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08027258);
            continue :blk 2;
        },
        9 => {
            abi.fetches(16);
            rt.r[4] = abi.read32(0x080273B0);
            rt.r[0] = abi.read32(0x080273B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x6);
            rt.r[2] = rt.sext8(abi.read8(rt.r[0] +% rt.r[2]));
            rt.r[0] = abi.read32(0x080273B8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 10);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[4], true);
            continue :blk 2;
        },
        10 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(0x080273C8);
            rt.r[7] = abi.read32(0x080273B4);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(co.coLookupRosterSlotAAbi, 0x080272A1)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 22);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x080273CC);
            if (!dma.copyVramCheckedCall(0x080272B1)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x080273D0);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080272BF)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[6] = abi.read32(0x080273B8);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080272E3)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xA3);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x14);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08027305)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(21);
            rt.r[3] = abi.read32(rt.r[7] +% 0x0);
            rt.r[4] = abi.read16(rt.r[3] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[4] << 4);
            rt.r[0] = abi.read32(0x080273D4);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.r[4] = abi.read16(rt.r[3] +% 0xE);
            abi.setRegNz(&rt.r[0], rt.r[4] << 4);
            rt.r[2] = abi.read16(rt.r[2] +% 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x17, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x18);
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0xD8, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0xD8);
            continue :blk 19;
        },
        19 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x2F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x30);
            continue :blk 21;
        },
        21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x80);
            continue :blk 23;
        },
        23 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write16(rt.r[3] +% 0x10, @truncate(rt.r[5]));
            abi.write16(rt.r[3] +% 0x12, @truncate(rt.r[2]));
            abi.write16(rt.r[3] +% 0x14, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xE, true);
            abi.write16(rt.r[3] +% 0x16, @truncate(rt.r[1]));
            abi.write16(rt.r[3] +% 0x18, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[3] +% 0x1A, @truncate(rt.r[1]));
            abi.write16(rt.r[3] +% 0x1C, @truncate(rt.r[5]));
            abi.write16(rt.r[3] +% 0x1E, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[5], 0x10);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[5]));
            abi.setRegNz(&rt.r[2], 0x12);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            if (!abi.call(unit.overlay.unitSpawnEffectVariantAAbi, 0x08027377)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.write8(rt.r[1] +% 0x8, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x14);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[5]));
            abi.setRegNz(&rt.r[2], 0x16);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(unit.overlay.unitSpawnEffectVariantBAbi, 0x08027389)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x18);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[5]));
            abi.setRegNz(&rt.r[2], 0x1A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(unit.overlay.unitSpawnEffectVariantCAbi, 0x0802739B)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.write8(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[1] +% 0xB, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Step capture lowering proc scaling 3 capture sprite slots from `capture_lower_scale_table` (`0x080273D8`).
pub fn stepCaptureLoweringProcNative(proc_ptr: u32) void {
    const cap = mem.readU32(types.addr.capture_anim_state_ptr);
    const frame = mem.readU16(cap) +% 1;
    mem.writeU16(cap, frame);

    const scale_tbl = types.addr.capture_lower_scale_table;
    const val0 = mem.readI16(scale_tbl +% (@as(u32, frame) << 2));
    rt.r[0] = @bitCast(@as(i32, mem.readI8(cap +% 8)));
    rt.r[1] = @bitCast(@as(i32, val0));
    rt.r[2] = @bitCast(@as(i32, val0));
    _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordXYAbi, 0x08027407);

    const cap2 = mem.readU32(types.addr.capture_anim_state_ptr);
    const frame2 = mem.readU16(cap2);
    const entry2 = scale_tbl +% (@as(u32, frame2) << 2);
    const val2: u32 = mem.readU32(entry2);
    const val0_2: i32 = mem.readI16(entry2);
    const cur_pts: i32 = mem.readI8(cap2 +% 4);
    const frac: i32 = @divTrunc(cur_pts *% 0xCCC, 256);
    const scale2: i16 = @truncate(@as(i32, @bitCast(@as(u32, @bitCast(@as(i32, @bitCast(val2 *% @as(u32, @bitCast(frac)))) << 8)))) >> 16);
    rt.r[0] = @bitCast(@as(i32, mem.readI8(cap2 +% 9)));
    rt.r[1] = @bitCast(val0_2);
    rt.r[2] = @bitCast(@as(i32, scale2));
    _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordXYAbi, 0x08027439);

    const cap3 = mem.readU32(types.addr.capture_anim_state_ptr);
    const frame3 = mem.readU16(cap3);
    const val0_3 = mem.readI16(scale_tbl +% (@as(u32, frame3) << 2));
    rt.r[0] = @bitCast(@as(i32, mem.readI8(cap3 +% 0xA)));
    rt.r[1] = @bitCast(@as(i32, val0_3));
    rt.r[2] = @bitCast(@as(i32, val0_3));
    _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordXYAbi, 0x0802744F);

    const cap4 = mem.readU32(types.addr.capture_anim_state_ptr);
    const frame4 = mem.readU16(cap4);
    if (mem.readU32(scale_tbl +% (@as(u32, frame4) << 2)) == 0x100) {
        mem.writeU32(proc_ptr +% 8, 0);
        mem.writeU16(cap4, 0);
    }
}


/// Step capture lowering proc (`0x080273D8`).
pub fn stepCaptureLoweringProc() callconv(.c) void {
    if (!abi.enter(0x080273D8)) return;
    if (comptime hal.config.is_native) {
        stepCaptureLoweringProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[9] = rt.r[0];
            rt.r[6] = abi.read32(0x08027474);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[8] = rt.r[2];
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.r[5] = abi.read32(0x08027478);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordXYAbi, 0x08027407)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x9);
            rt.r[4] = rt.sext8(abi.read8(rt.r[1] +% rt.r[4]));
            rt.r[7] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[0] +% rt.r[7]));
            rt.r[1] = abi.read8(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[0] = abi.read32(0x0802747C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordXYAbi, 0x08027439)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 2;
        },
        4 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xA);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordXYAbi, 0x0802744F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[7] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = rt.r[8];
            rt.r[1] = rt.r[9];
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Halve sprite scale for `anim_slot`, freeing it and returning `-1` once scaled below `16` (`0x08027480`).
pub fn fadeCaptureSpriteStepNative(anim_slot: i16) i8 {
    const slot_arg: u32 = @bitCast(@as(i32, anim_slot));
    rt.r[0] = slot_arg;
    _ = shared.callAbiPreservingLr(proc.procSlotActiveSetAbi, 0x0802748D);
    if (@as(u8, @truncate(rt.r[0])) == 0) return -1;

    rt.r[0] = slot_arg;
    _ = shared.callAbiPreservingLr(proc.procAnimPosXSetAbi, 0x0802749F);
    const sx: u16 = @truncate(rt.r[0]);
    const nx: u16 = sx -% (sx >> 1);

    rt.r[0] = slot_arg;
    _ = shared.callAbiPreservingLr(proc.procAnimPosYSetAbi, 0x080274B3);
    const sy: u16 = @truncate(rt.r[0]);
    const ny: u16 = sy -% (nx >> 1);

    if (nx > 0x10 and ny > 0x10) {
        rt.r[0] = slot_arg;
        rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(nx))));
        rt.r[2] = @bitCast(@as(i32, @as(i16, @bitCast(ny))));
        _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordXYAbi, 0x080274F1);
        return @truncate(anim_slot);
    }

    rt.r[0] = slot_arg;
    rt.r[1] = 1;
    _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordXAbi, 0x080274CF);

    rt.r[0] = slot_arg;
    rt.r[1] = 1;
    _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordYAbi, 0x080274D7);

    rt.r[0] = slot_arg;
    _ = shared.callAbiPreservingLr(proc.procSlotReleaseAbi, 0x080274DD);
    return -1;
}


/// Halve sprite scale for `anim_slot` (`i16 r0`) returning `i8` in `r0` (`0x08027480`).
pub fn fadeCaptureSpriteStep() callconv(.c) void {
    if (!abi.enter(0x08027480)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(@as(i32, fadeCaptureSpriteStepNative(@bitCast(@as(u16, @truncate(rt.r[0]))))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(proc.procSlotActiveSetAbi, 0x0802748D)) return;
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
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(proc.procAnimPosXSetAbi, 0x0802749F)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[6], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 17);
            rt.cpuSub(&rt.r[4], rt.r[6], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[6], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(proc.procAnimPosYSetAbi, 0x080274B3)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        6 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 17);
            rt.cpuSub(&rt.r[4], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 16);
            rt.cpuSub(null, rt.r[6], 0x10, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(sprite_anim.animSetCoordXAbi, 0x080274CF)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordXYAbi, 0x080274F1)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(sprite_anim.animSetCoordYAbi, 0x080274D7)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            continue :blk 5;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(proc.procSlotReleaseAbi, 0x080274DD)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        else => unreachable,
    }
}


/// Fade and clear all 4 capture anim sprite slots, clearing `proc_ptr + 8` when done (`0x080274F8`).
pub fn stepCaptureClearSpritesProcNative(proc_ptr: u32) void {
    const offsets = [_]u32{ 8, 9, 0xA, 0xB };
    inline for (offsets) |off| {
        const cap = mem.readU32(types.addr.capture_anim_state_ptr);
        const slot = mem.readI8(cap +% off);
        if (slot != -1) {
            const next = fadeCaptureSpriteStepNative(slot);
            mem.writeU8(mem.readU32(types.addr.capture_anim_state_ptr) +% off, @bitCast(next));
        }
    }
    const cap_end = mem.readU32(types.addr.capture_anim_state_ptr);
    const sum: i32 = @as(i32, mem.readI8(cap_end +% 8)) +
        @as(i32, mem.readI8(cap_end +% 9)) +
        @as(i32, mem.readI8(cap_end +% 0xA)) +
        @as(i32, mem.readI8(cap_end +% 0xB));
    if (sum == -4) {
        mem.writeU32(proc_ptr +% 8, 0);
    }
}


/// Fade and clear all 4 capture anim sprite slots (`0x080274F8`).
pub fn stepCaptureClearSpritesProc() callconv(.c) void {
    if (!abi.enter(0x080274F8)) return;
    if (comptime hal.config.is_native) {
        stepCaptureClearSpritesProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x08027574);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(&rt.r[5], 0, rt.r[5], true);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(fadeCaptureSpriteStep, 0x08027511)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(fadeCaptureSpriteStep, 0x08027523)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xA);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.write8(rt.r[1] +% 0x8, @truncate(rt.r[0]));
            continue :blk 1;
        },
        6 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            continue :blk 4;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(fadeCaptureSpriteStep, 0x08027535)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xB);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.write8(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            continue :blk 8;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(fadeCaptureSpriteStep, 0x08027547)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(18);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x9);
            rt.r[1] = rt.sext8(abi.read8(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[1] = rt.sext8(abi.read8(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xB);
            rt.r[1] = rt.sext8(abi.read8(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.write8(rt.r[1] +% 0xB, @truncate(rt.r[0]));
            continue :blk 11;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[6] +% 0x8, rt.r[0]);
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Step capture flash proc animating bounce offset table `capture_flash_offset_table` and SFX `0x6E` (`0x0802759C`).
pub fn stepCaptureFlashProcNative(proc_ptr: u32) void {
    rt.r[0] = proc_ptr;
    _ = shared.callAbiPreservingLr(facade.scene_ui.battleDispatchAltDigitsIndicatorAbi, 0x080275A5);

    const cap = mem.readU32(types.addr.capture_anim_state_ptr);
    const frame = mem.readU16(cap) +% 1;
    mem.writeU16(cap, frame);
    const val = mem.readU8(types.addr.capture_flash_offset_table +% frame);
    if (val == 0xFF) {
        mem.writeU32(proc_ptr +% 8, 0);
        mem.writeU16(cap, 0);
        rt.r[0] = 0x6E;
        _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x080275C7);
    } else {
        const y: i16 = @bitCast(@as(u16, @truncate(@as(u32, mem.readU16(cap +% 0x16)) +% val)));
        rt.r[0] = @bitCast(@as(i32, mem.readI8(cap +% 9)));
        rt.r[1] = @bitCast(@as(i32, mem.readI16(cap +% 0x14)));
        rt.r[2] = @bitCast(@as(i32, y));
        _ = shared.callAbiPreservingLr(sprite_anim.oamQueueSetFields6ToAAbi, 0x080275E7);
    }
}


/// Step capture flash proc (`0x0802759C`).
pub fn stepCaptureFlashProc() callconv(.c) void {
    if (!abi.enter(0x0802759C)) return;
    if (comptime hal.config.is_native) {
        stepCaptureFlashProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            if (!abi.call(facade.scene_ui.battleDispatchAltDigitsIndicatorAbi, 0x080275A5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x080275C8);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080275CC);
            rt.r[5] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x14);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.r[2] = abi.read16(rt.r[2] +% 0x16);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            if (!sprite_anim.updateSpriteAnimCall(0x080275E7)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            abi.write32(rt.r[4] +% 0x8, rt.r[1]);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            if (!sound.playSfxCall(0x6E, 0x080275C7)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(3);
            continue :blk 4;
        },
        else => unreachable,
    }
}


/// Step capture raising/lowering gauge proc toward target capture points (`0x08027620`).
pub fn stepCaptureRaisingProcNative(proc_ptr: u32) void {
    rt.r[0] = proc_ptr;
    _ = shared.callAbiPreservingLr(facade.scene_ui.battleDispatchAltDigitsIndicatorAbi, 0x0802762B);

    const cap = mem.readU32(types.addr.capture_anim_state_ptr);
    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    rt.r[0] = @bitCast(@as(i32, mem.readI8(cap +% 0xA)));
    rt.r[1] = rt.r[13];
    rt.r[2] = rt.r[13] +% 2;
    _ = shared.callAbiPreservingLr(sprite_anim.animStepProcSlotAbi, 0x08027641);

    const cur_y = mem.readI16(rt.r[13] +% 2);
    const cap2 = mem.readU32(types.addr.capture_anim_state_ptr);
    const diff = @as(i32, mem.readI8(cap2 +% 5)) - @as(i32, mem.readI8(cap2 +% 4));
    const next_y: i16 = if (diff > 0) cur_y -% 2 else if (diff < 0) cur_y +% 2 else cur_y;
    mem.writeU16(rt.r[13] +% 2, @bitCast(next_y));

    const cap3 = mem.readU32(types.addr.capture_anim_state_ptr);
    rt.r[0] = @bitCast(@as(i32, mem.readI8(cap3 +% 0xA)));
    rt.r[1] = @bitCast(@as(i32, mem.readI16(rt.r[13])));
    rt.r[2] = @bitCast(@as(i32, mem.readI16(rt.r[13] +% 2)));
    _ = shared.callAbiPreservingLr(sprite_anim.oamQueueSetFields6ToAAbi, 0x08027685);

    const cap4 = mem.readU32(types.addr.capture_anim_state_ptr);
    const cur_pts: i8 = mem.readI8(cap4 +% 4);
    const target_pts: i8 = mem.readI8(cap4 +% 5);
    const delta: i32 = @as(i32, target_pts) - @as(i32, cur_pts);
    const next_pts: i8 = if (delta > 0) cur_pts +% 1 else if (delta < 0) cur_pts -% 1 else cur_pts;
    mem.writeU8(cap4 +% 4, @bitCast(next_pts));

    const cap5 = mem.readU32(types.addr.capture_anim_state_ptr);
    const scaled = @divTrunc(@as(i32, mem.readI8(cap5 +% 4)) *% 0xCCC, 256);
    rt.r[0] = @bitCast(@as(i32, mem.readI8(cap5 +% 9)));
    rt.r[1] = @bitCast(scaled);
    _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordYAbi, 0x080276C7);

    const cap6 = mem.readU32(types.addr.capture_anim_state_ptr);
    if (mem.readU8(cap6 +% 4) == mem.readU8(cap6 +% 5)) {
        mem.writeU32(proc_ptr +% 8, 0);
    }
}


/// Step capture raising/lowering gauge proc (`0x08027620`).
pub fn stepCaptureRaisingProc() callconv(.c) void {
    if (!abi.enter(0x08027620)) return;
    if (comptime hal.config.is_native) {
        stepCaptureRaisingProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            if (!abi.call(facade.scene_ui.battleDispatchAltDigitsIndicatorAbi, 0x0802762B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(0x08027664);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[4] = rt.r[13];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animStepProcSlotAbi, 0x08027641)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x5);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.r[0] = abi.read8(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(15);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x080276A0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[3] +% rt.r[5]));
            if (!sprite_anim.updateSpriteAnimCall(0x08027685)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x2, true);
            continue :blk 5;
        },
        7 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[1] = rt.sext8(abi.read8(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x5);
            rt.r[0] = rt.sext8(abi.read8(rt.r[4] +% rt.r[0]));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[2], rt.r[1], 0x1, true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(13);
            abi.write8(rt.r[4] +% 0x4, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x080276DC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x9);
            rt.r[2] = rt.sext8(abi.read8(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.r[0] = abi.read32(0x080276E0);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordYAbi, 0x080276C7)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x4);
            rt.r[2] = abi.read8(rt.r[0] +% 0x5);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[6] +% 0x8, rt.r[0]);
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Hold capture animation for 30 frames before clearing `proc_ptr + 8` (`0x080276E4`).
pub fn stepCaptureHoldTimerProcNative(proc_ptr: u32) void {
    const cap = mem.readU32(types.addr.capture_anim_state_ptr);
    const t = mem.readU16(cap) +% 1;
    mem.writeU16(cap, t);
    if (t > 0x1E) {
        mem.writeU16(cap, 0);
        mem.writeU32(proc_ptr +% 8, 0);
    }
    rt.r[0] = proc_ptr;
    _ = shared.callAbiPreservingLr(facade.scene_ui.battleDispatchAltDigitsIndicatorAbi, 0x08027707);
}


/// Hold capture animation for 30 frames (`0x080276E4`).
pub fn stepCaptureHoldTimerProc() callconv(.c) void {
    if (!abi.enter(0x080276E4)) return;
    if (comptime hal.config.is_native) {
        stepCaptureHoldTimerProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            abi.pushLr();
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0802770C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1E, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(facade.scene_ui.battleDispatchAltDigitsIndicatorAbi, 0x08027707)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            abi.write32(rt.r[2] +% 0x8, rt.r[3]);
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}


/// Step capture owner flip animation over 20 frames, transitioning to `stepCaptureHoldTimerProc` (`0x08027710`).
pub fn stepCaptureFlipOwnerProcNative(proc_ptr: u32) void {
    rt.r[0] = proc_ptr;
    _ = shared.callAbiPreservingLr(facade.scene_ui.battleDispatchAltDigitsIndicatorAbi, 0x0802771B);

    const cap = mem.readU32(types.addr.capture_anim_state_ptr);
    rt.r[13] -%= 4;
    defer rt.r[13] +%= 4;
    rt.r[0] = @bitCast(@as(i32, mem.readI8(cap +% 0xA)));
    rt.r[1] = rt.r[13];
    rt.r[2] = rt.r[13] +% 2;
    _ = shared.callAbiPreservingLr(sprite_anim.animStepProcSlotAbi, 0x08027731);

    const cur_y = mem.readI16(rt.r[13] +% 2);
    mem.writeU16(rt.r[13] +% 2, @bitCast(cur_y -% 2));
    const cap2 = mem.readU32(types.addr.capture_anim_state_ptr);
    rt.r[0] = @bitCast(@as(i32, mem.readI8(cap2 +% 0xA)));
    rt.r[1] = @bitCast(@as(i32, mem.readI16(rt.r[13])));
    rt.r[2] = @bitCast(@as(i32, mem.readI16(rt.r[13] +% 2)));
    _ = shared.callAbiPreservingLr(sprite_anim.oamQueueSetFields6ToAAbi, 0x0802774D);

    const cap3 = mem.readU32(types.addr.capture_anim_state_ptr);
    const next_f = mem.readU8(cap3 +% 4) +% 1;
    mem.writeU8(cap3 +% 4, next_f);

    const scaled = @divTrunc(@as(i32, mem.readI8(cap3 +% 4)) *% 0xCCC, 256);
    rt.r[0] = @bitCast(@as(i32, mem.readI8(cap3 +% 9)));
    rt.r[1] = @bitCast(scaled);
    _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordYAbi, 0x08027771);

    const cap4 = mem.readU32(types.addr.capture_anim_state_ptr);
    if (mem.readU8(cap4 +% 4) == 0xC) {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(cap4 +% 0x1C)));
        rt.r[1] = @bitCast(@as(i32, mem.readI16(cap4 +% 0x1E)));
        _ = shared.callAbiPreservingLr(unit.overlay.unitSpawnEffectVariantDAbi, 0x08027785);
        mem.writeU8(mem.readU32(types.addr.capture_anim_state_ptr) +% 0xB, @truncate(rt.r[0]));
    }

    const cap5 = mem.readU32(types.addr.capture_anim_state_ptr);
    const f_i8 = mem.readI8(cap5 +% 4);
    if (f_i8 <= 0xB) {
        rt.r[0] = @bitCast(@as(i32, mem.readI8(cap5 +% 0xB)));
        rt.r[1] = @bitCast(@as(i32, mem.readI16(types.addr.capture_flip_scale_table +% (@as(u32, @bitCast(@as(i32, f_i8))) << 1))));
        _ = shared.callAbiPreservingLr(sprite_anim.animSetCoordYAbi, 0x080277AB);
    }

    const cap6 = mem.readU32(types.addr.capture_anim_state_ptr);
    if (mem.readU8(cap6 +% 4) == 0x14) {
        rt.r[0] = @bitCast(@as(i32, mem.readI8(cap6 +% 0xA)));
        rt.r[1] = 3;
        _ = shared.callAbiPreservingLr(proc.procAnimFrameSetAbi, 0x080277BF);
        mem.writeU32(proc_ptr +% 8, 0x0802_76E5);
    }
}


/// Step capture owner flip animation (`0x08027710`).
pub fn stepCaptureFlipOwnerProc() callconv(.c) void {
    if (!abi.enter(0x08027710)) return;
    if (comptime hal.config.is_native) {
        stepCaptureFlipOwnerProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            if (!abi.call(facade.scene_ui.battleDispatchAltDigitsIndicatorAbi, 0x0802771B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(0x080277CC);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[4] = rt.r[13];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animStepProcSlotAbi, 0x08027731)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(16);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            if (!sprite_anim.updateSpriteAnimCall(0x0802774D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x9);
            rt.r[2] = rt.sext8(abi.read8(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.r[0] = abi.read32(0x080277D0);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(sprite_anim.animSetCoordYAbi, 0x08027771)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 4;
        },
        6 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x1C);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            if (!abi.call(unit.overlay.unitSpawnEffectVariantDAbi, 0x08027785)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.write8(rt.r[1] +% 0xB, @truncate(rt.r[0]));
            continue :blk 8;
        },
        10 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xB);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.r[2] = abi.read32(0x080277D4);
            rt.r[1] = abi.read8(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(sprite_anim.animSetCoordYAbi, 0x080277AB)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x4);
            rt.cpuSub(null, rt.r[3], 0x14, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x3);
            if (!abi.call(proc.procAnimFrameSetAbi, 0x080277BF)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        14 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x080277D8);
            abi.write32(rt.r[6] +% 0x8, rt.r[0]);
            continue :blk 13;
        },
        else => unreachable,
    }
}


/// Initialize capture owner flip proc (copies new owner flag palette, plays SFX `0x6F`, chains to `0x08027711`) (`0x080277DC`).
pub fn initCaptureFlipOwnerProcNative(proc_ptr: u32) void {
    const cap = mem.readU32(types.addr.capture_anim_state_ptr);
    if (mem.readI8(cap +% 4) != 0) {
        rt.r[0] = proc_ptr;
        _ = shared.callAbiPreservingLr(facade.scene_ui.battleDispatchAltDigitsIndicatorAbi, 0x08027847);
        mem.writeU32(proc_ptr +% 8, 0);
        return;
    }

    const new_owner = mem.readI8(cap +% 7);
    const ea = mem.entityTableBase() +% @as(u32, @bitCast(@as(i32, new_owner) *% @as(i32, types.entity_stride)));
    const army_id = mem.readU8(ea +% @offsetOf(types.UnitEntity, "army_id"));
    rt.r[0] = 0x080C_35A8 +% ((@as(u32, army_id) +% 1) << 5);
    rt.r[1] = 0xA0 << 2;
    rt.r[2] = 0xC;
    _ = shared.callAbiPreservingLr(dma.copyMaskedPaletteAndCommitB, 0x0802780F);

    rt.r[0] = 0x6F;
    _ = shared.callAbiPreservingLr(sound.playSignedSfxAbi, 0x08027815);

    mem.writeU32(proc_ptr +% 8, 0x0802_7711);
    const cap2 = mem.readU32(types.addr.capture_anim_state_ptr);
    rt.r[0] = @bitCast(@as(i32, mem.readI8(cap2 +% 0xA)));
    rt.r[1] = 2;
    _ = shared.callAbiPreservingLr(proc.procAnimFrameSetAbi, 0x08027827);

    rt.r[0] = proc_ptr;
    rt.r[1] = mem.readU32(proc_ptr +% 8);
    _ = shared.callAbiPreservingLr(math.callViaR1, 0x0802782F);
}


/// Initialize capture owner flip proc (`0x080277DC`).
pub fn initCaptureFlipOwnerProc() callconv(.c) void {
    if (!abi.enter(0x080277DC)) return;
    if (comptime hal.config.is_native) {
        initCaptureFlipOwnerProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x08027830);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(facade.scene_ui.battleDispatchAltDigitsIndicatorAbi, 0x08027847)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[2], 0x7);
            rt.r[2] = rt.sext8(abi.read8(rt.r[1] +% rt.r[2]));
            rt.r[0] = abi.read32(0x08027834);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08027838);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0802780F)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6F, 0x08027815)) return;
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
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0802783C);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x2);
            if (!abi.call(proc.procAnimFrameSetAbi, 0x08027827)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.callViaR1, 0x0802782F)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            continue :blk 5;
        },
        else => unreachable,
    }
}
