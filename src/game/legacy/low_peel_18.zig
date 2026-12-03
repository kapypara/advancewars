//! Low-ROM (< 0x08080000) block-peeled wave 18 (>500 reachable lines, first 45).

const std = @import("std");
const rt = @import("runtime");
const ai = @import("../ai.zig");
const abi = @import("../abi.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const clusters_low = @import("clusters_low.zig");
const clusters_low_2 = @import("clusters_low_2.zig");
const co = @import("../co.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hw = @import("../hw.zig");
const low_peel_1 = @import("low_peel_1.zig");
const low_peel_10 = @import("low_peel_10.zig");
const low_peel_11 = @import("low_peel_11.zig");
const low_peel_12 = @import("low_peel_12.zig");
const low_peel_13 = @import("low_peel_13.zig");
const low_peel_14 = @import("low_peel_14.zig");
const low_peel_15 = @import("low_peel_15.zig");
const low_peel_16 = @import("low_peel_16.zig");
const low_peel_17 = @import("low_peel_17.zig");
const low_peel_2 = @import("low_peel_2.zig");
const low_peel_3 = @import("low_peel_3.zig");
const low_peel_4 = @import("low_peel_4.zig");
const low_peel_5 = @import("low_peel_5.zig");
const low_peel_6 = @import("low_peel_6.zig");
const low_peel_8 = @import("low_peel_8.zig");
const low_peel_9 = @import("low_peel_9.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
const tail_low = @import("tail_low.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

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

pub fn func_08040328() callconv(.c) void {
    if (!abi.enter(0x08040328)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[4] = abi.read32(0x08040394);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(unit.records.isArmyAlive, 0x08040337)) return;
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
            if (!abi.call(map.legacy_wrap.func_08022800, 0x0804034F)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x98);
            abi.setRegNz(&rt.r[1], 0x70);
            if (!abi.call(battle.damage.showArmyHudOverlayCard, 0x0804034B)) return;
            continue :blk 2;
        },
        4 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[2] = abi.read32(0x08040398);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xCC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x88);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(0x0804044C);
            rt.r[4] = abi.read32(0x08040448);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            abi.setRegNz(&rt.r[0], 0xAE);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!hw.drawDispatchCall(0x080403FF)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_C) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08040450);
            rt.r[3] = abi.read32(0x08040454);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!hw.drawDispatchCall(0x0804040B)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08040448);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(map.legacy_wrap.func_080199A0, 0x080403C9)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 16;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 16;
        },
        14 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5E, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 6;
        },
        16 => {
            abi.fetches(9);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08040448);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 11;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x7D);
            abi.setRegNz(&rt.r[1], 0x2F);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(map.legacy_wrap.func_08020414, 0x0804041F)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x7D);
            abi.setRegNz(&rt.r[1], 0x91);
            abi.setRegNz(&rt.r[2], 0x5);
            if (!abi.call(map.legacy_wrap.func_08020414, 0x08040433)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x56, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0804047C);
            rt.r[3] = abi.read32(0x08040480);
            continue :blk 25;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!hw.drawDispatchCall(0x08040479)) return;
            continue :blk 30;
        },
        26 => {
            abi.fetches(3);
            continue :blk 31;
        },
        27 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08040468);
            abi.setRegNz(&rt.r[3], 0xA3);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            continue :blk 25;
        },
        28 => {
            abi.fetches(3);
            continue :blk 31;
        },
        29 => {
            abi.fetches(21);
            rt.r[2] = abi.read32(0x08040584);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x62, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[4] = abi.read32(0x08040588);
            rt.r[3] = abi.read32(0x0804058C);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080404AB)) return;
            continue :blk 32;
        },
        30 => {
            abi.fetches(3);
            continue :blk 31;
        },
        31 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08040594);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x080404C5)) return;
            continue :blk 33;
        },
        32 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xD, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[3] = abi.read32(0x08040590);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080404BB)) return;
            continue :blk 31;
        },
        33 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x080404CD)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 15);
            rt.r[1] = abi.read32(0x08040598);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080404DF)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0804059C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(0x0804059C);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        38 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 39;
        },
        39 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 41;
        },
        41 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        42 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            abi.setRegNz(&rt.r[0], 0x8);
            continue :blk 46;
        },
        43 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 37;
        },
        44 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 45;
        },
        45 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x080405A0);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.r[5] = abi.read32(0x080405A4);
            rt.r[3] = abi.read32(0x080405A8);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x0804054F)) return;
            continue :blk 47;
        },
        46 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 43;
        },
        47 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x72, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.r[3] = abi.read32(0x080405AC);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x08040563)) return;
            continue :blk 48;
        },
        48 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        49 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        50 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x60, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        51 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 54;
        },
        52 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5F, true);
            rt.r[0] = abi.read32(0x080405D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(ui.legacy_wrap_2.func_08040778, 0x080405C5)) return;
            continue :blk 55;
        },
        53 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 1);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 54;
        },
        54 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x0804061C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[0] = abi.read32(0x08040620);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(campaign.save_flags.func_08040310, 0x080405FF)) return;
            continue :blk 56;
        },
        55 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x72, 0x080405CB)) return;
            continue :blk 57;
        },
        56 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            continue :blk 58;
        },
        57 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 54;
        },
        58 => {
            abi.fetches(12);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x83, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x08040624);
            rt.r[3] = abi.read32(0x08040628);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!hw.drawDispatchCall(0x08040617)) return;
            continue :blk 59;
        },
        59 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08040BDC() callconv(.c) void {
    if (!abi.enter(0x08040BDC)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            rt.r[0] = abi.read32(0x08040C1C);
            rt.r[10] = rt.r[0];
            rt.r[0] = abi.read32(0x08040C20);
            rt.r[1] = abi.read32(0x08040C24);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x08040BFD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08040C28);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!battle.damage.resolveCombatStateCall(0x08040C07)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3C);
            if (!battle.damage.resolveCombatStateCall(0x08040C15)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0xB0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(map.legacy_wrap.func_08022800, 0x08040C55)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08040CD4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!battle.damage.resolveCombatStateCall(0x08040C45)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0xB8);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x32);
            if (!battle.damage.resolveCombatStateCall(0x08040C69)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            continue :blk 4;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040CD8);
            rt.r[1] = abi.read32(0x08040CDC);
            if (!dma.copyVramCheckedCall(0x08040C71)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040CE0);
            rt.r[1] = abi.read32(0x08040CE4);
            if (!dma.copyVramCheckedCall(0x08040C79)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040CE8);
            rt.r[1] = abi.read32(0x08040CEC);
            if (!dma.copyVramCheckedCall(0x08040C81)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x08040CF0);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.r[5] = abi.read32(0x08040CF4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08040C95)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xCC, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xA8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08040CA9)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4C, true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xB0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08040CBB)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08040CC1)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(map.legacy_wrap.func_08022800, 0x08040CC5)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            continue :blk 23;
        },
        21 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 24;
        },
        22 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            rt.r[2] = abi.read32(0x08040D78);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08040EB4);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08040E11)) return;
            continue :blk 27;
        },
        24 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            rt.r[2] = abi.read32(0x08040EA4);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(15);
            rt.r[6] = abi.read32(0x08040D7C);
            rt.r[9] = rt.r[6];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[12] = rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x12, true);
            rt.r[6] = abi.read32(0x08040D78);
            abi.setRegNz(&rt.r[0], 0xCC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[8] = rt.r[0];
            continue :blk 30;
        },
        26 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 31;
        },
        27 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08040EB8);
            rt.r[1] = abi.read32(0x08040EBC);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.copyAutoAbiCall(0x08040E1D)) return;
            continue :blk 32;
        },
        28 => {
            abi.fetches(15);
            rt.r[6] = abi.read32(0x08040EA8);
            rt.r[9] = rt.r[6];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[12] = rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x12, true);
            rt.r[6] = abi.read32(0x08040EA4);
            abi.setRegNz(&rt.r[0], 0xCC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[8] = rt.r[0];
            continue :blk 33;
        },
        29 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 34;
        },
        30 => {
            abi.fetches(27);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.r[3] +%= rt.r[9];
            rt.r[5] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.r[0] +%= rt.r[8];
            rt.r[5] = abi.read32(0x08040D80);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 26;
        },
        31 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x08040D84);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08040D7C);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x10);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x08040D75)) return;
            continue :blk 35;
        },
        32 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08040EC0);
            rt.r[1] = abi.read32(0x08040EC4);
            abi.setRegNz(&rt.r[2], 0xE0);
            if (!dma.copyAutoAbiCall(0x08040E27)) return;
            continue :blk 36;
        },
        33 => {
            abi.fetches(27);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.r[3] +%= rt.r[9];
            rt.r[5] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.r[0] +%= rt.r[8];
            rt.r[5] = abi.read32(0x08040EAC);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 29;
        },
        34 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x08040EB0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08040EA8);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x12);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x08040E05)) return;
            continue :blk 23;
        },
        35 => {
            abi.fetches(3);
            continue :blk 23;
        },
        36 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08040EC8);
            rt.r[1] = abi.read32(0x08040ECC);
            abi.setRegNz(&rt.r[2], 0x90);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.copyAutoAbiCall(0x08040E33)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = abi.read32(0x08040ED0);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[8] = rt.r[3];
            continue :blk 38;
        },
        38 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x08040ED4);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 41;
        },
        40 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[5] << 16);
            rt.r[9] = rt.r[4];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(3);
            continue :blk 44;
        },
        42 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[3], 15));
            rt.r[6] = abi.read32(0x08040ED8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(0x08040EDC);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        43 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 44;
            }
            continue :blk 47;
        },
        44 => {
            abi.fetches(8);
            rt.r[5] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = rt.r[8];
            continue :blk 48;
        },
        45 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08040EE0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08040F34 => continue :blk 46,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        46 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 43;
        },
        47 => {
            abi.fetches(3);
            continue :blk 40;
        },
        48 => {
            abi.fetches(19);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[3] +% 0x24);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x24, rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 48;
            }
            continue :blk 49;
        },
        49 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.getMapWorkspaceMetaPtr, 0x08040F93)) return;
            continue :blk 50;
        },
        50 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x08040FD4);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x11);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x08040FAB)) return;
            continue :blk 51;
        },
        51 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1B);
            rt.r[1] = abi.read32(0x08040FD8);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x63, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        52 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1C);
            continue :blk 53;
        },
        53 => {
            abi.fetches(9);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimExCall(0x08040FC5)) return;
            continue :blk 54;
        },
        54 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x8);
            abi.write32(rt.r[13] +% 0xC, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 55;
        },
        55 => {
            abi.fetches(5);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            if (!abi.call(map.legacy_wrap.func_08022800, 0x08041263)) return;
            continue :blk 56;
        },
        56 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 57;
            }
            continue :blk 58;
        },
        57 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x080412B0);
            rt.r[0] = abi.read8(rt.r[1] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 59;
        },
        58 => {
            abi.fetches(3);
            continue :blk 61;
        },
        59 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x31, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[2]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 60;
        },
        60 => {
            abi.fetches(17);
            rt.r[6] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x080412AC);
            rt.r[0] = abi.read32(0x080412B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x10);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!sprite_anim.spawnSpriteAnimExCall(0x080412A7)) return;
            continue :blk 63;
        },
        61 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08041050);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[7] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[2], 0x68);
            abi.setRegNz(&rt.r[7], rt.r[7] *% rt.r[2]);
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[0], true);
            rt.r[6] = abi.read16(rt.r[2] +% 0x14);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 64;
        },
        62 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08041318);
            rt.r[3] = abi.read32(0x0804131C);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!sprite_anim.spawnSpriteAnimCall(0x080412D1)) return;
            continue :blk 66;
        },
        63 => {
            abi.fetches(3);
            continue :blk 66;
        },
        64 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[4], rt.r[5] << 17);
            abi.setRegNz(&rt.r[6], 0xC0);
            abi.setRegNz(&rt.r[6], rt.r[6] << 11);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041058);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041011)) return;
            continue :blk 67;
        },
        65 => {
            abi.fetches(5);
            rt.r[5] = abi.read8(rt.r[2] +% 0x1B);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 69;
            }
            continue :blk 68;
        },
        66 => {
            abi.fetches(4);
            if (!abi.call(map.legacy_wrap.func_08022800, 0x080412D5)) return;
            continue :blk 70;
        },
        67 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x0804105C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041060);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041039)) return;
            continue :blk 71;
        },
        68 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[4], rt.r[0] << 17);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 11);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804108B)) return;
            continue :blk 72;
        },
        69 => {
            abi.fetches(25);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[5], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x6, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(0x080411A4);
            rt.r[10] = rt.r[1];
            rt.r[1] = abi.read32(0x080411A8);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            rt.r[8] = rt.r[2];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimCall(0x08041113)) return;
            continue :blk 73;
        },
        70 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 7);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08041318);
            rt.r[3] = abi.read32(0x08041320);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!sprite_anim.spawnSpriteAnimCall(0x080412F7)) return;
            continue :blk 74;
        },
        71 => {
            abi.fetches(10);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041060);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041049)) return;
            continue :blk 75;
        },
        72 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x080410E0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410B3)) return;
            continue :blk 76;
        },
        73 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x080411AC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x3C, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[1] = abi.read32(rt.r[2] +% 0x24);
            if (!math.divUnsigned32Call(0x08041133)) return;
            continue :blk 77;
        },
        74 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08041324);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x24);
            if (!math.divUnsigned32Call(0x08041307)) return;
            continue :blk 78;
        },
        75 => {
            abi.fetches(5);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            continue :blk 79;
        },
        76 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[6], 0x80);
            abi.setRegNz(&rt.r[6], rt.r[6] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410C7)) return;
            continue :blk 80;
        },
        77 => {
            abi.fetches(8);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[3] = abi.read32(0x080411B0);
            rt.r[0] = abi.read8(rt.r[3] +% 0xD);
            abi.write32(rt.r[13] +% 0x10, rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 82;
            }
            continue :blk 81;
        },
        78 => {
            abi.fetches(11);
            abi.write32(rt.r[4] +% 0x3C, rt.r[0]);
            rt.r[13] +%= 0x14;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        79 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410D7)) return;
            continue :blk 83;
        },
        80 => {
            abi.fetches(4);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            continue :blk 79;
        },
        81 => {
            abi.fetches(17);
            rt.r[5] = abi.read32(0x080411B4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x26, true);
            rt.r[0] = abi.read32(0x080411B8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 84;
            }
            continue :blk 82;
        },
        82 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x080411B4);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x10);
            rt.r[4] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x08041179)) return;
            continue :blk 85;
        },
        83 => {
            abi.fetches(3);
            continue :blk 86;
        },
        84 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x31, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[1]);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 88;
            }
            continue :blk 87;
        },
        85 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(0x080411B4);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x8);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804118F)) return;
            continue :blk 89;
        },
        86 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 55;
        },
        87 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read8(rt.r[4] +% 0x10);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411E5)) return;
            continue :blk 90;
        },
        88 => {
            abi.fetches(14);
            rt.r[6] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[4] = abi.read32(0x080412A8);
            rt.r[0] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804121D)) return;
            continue :blk 91;
        },
        89 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411A3)) return;
            continue :blk 92;
        },
        90 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x08041200);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x8);
            rt.r[5] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411FD)) return;
            continue :blk 93;
        },
        91 => {
            abi.fetches(11);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804122F)) return;
            continue :blk 94;
        },
        92 => {
            abi.fetches(3);
            continue :blk 86;
        },
        93 => {
            abi.fetches(3);
            continue :blk 94;
        },
        94 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.r[2] = abi.read32(0x080412AC);
            rt.r[3] = abi.read32(0x080412A8);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804124B)) return;
            continue :blk 86;
        },
        else => unreachable,
    }
}

pub fn func_08040EB8() callconv(.c) void {
    if (!abi.enter(0x08040EB8)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(53);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[6], 0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x80, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 24);
            rt.cpu_undefined(0xB770);
            abi.setRegNz(&rt.r[6], 0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 24);
            rt.cpu_undefined(0xB850);
            abi.setRegNz(&rt.r[6], 0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0xE0, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 24);
            rt.r[3] = 0x080412A4;
            abi.setRegNz(&rt.r[6], 0);
            rt.cpuSub(null, rt.r[4], 0xB4, true);
            abi.setRegNz(&rt.r[0], 0);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[0]);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 27);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[4], rt.r[6] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[4], rt.r[6] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[4], rt.r[6] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[4], rt.r[6] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 28);
            abi.setRegNz(&rt.r[4], 0);
            rt.r[0] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 15));
            rt.r[6] = abi.read32(0x08040FCC);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08040FD0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x28, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 2;
        },
        2 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[3], 15));
            rt.r[6] = abi.read32(0x08040ED8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(0x08040EDC);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08040EE0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08040F34 => continue :blk 2,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        6 => {
            abi.fetches(3);
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            rt.r[5] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = rt.r[8];
            continue :blk 9;
        },
        8 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[5] << 16);
            rt.r[9] = rt.r[4];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        9 => {
            abi.fetches(19);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[3] +% 0x24);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x24, rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.getMapWorkspaceMetaPtr, 0x08040F93)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x08040FD4);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x11);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x08040FAB)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1B);
            rt.r[1] = abi.read32(0x08040FD8);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x63, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1C);
            continue :blk 14;
        },
        14 => {
            abi.fetches(9);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimExCall(0x08040FC5)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x8);
            abi.write32(rt.r[13] +% 0xC, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            if (!abi.call(map.legacy_wrap.func_08022800, 0x08041263)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x080412B0);
            rt.r[0] = abi.read8(rt.r[1] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(3);
            continue :blk 22;
        },
        20 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x31, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[2]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(17);
            rt.r[6] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x080412AC);
            rt.r[0] = abi.read32(0x080412B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x10);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!sprite_anim.spawnSpriteAnimExCall(0x080412A7)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08041050);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[7] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[2], 0x68);
            abi.setRegNz(&rt.r[7], rt.r[7] *% rt.r[2]);
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[0], true);
            rt.r[6] = abi.read16(rt.r[2] +% 0x14);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08041318);
            rt.r[3] = abi.read32(0x0804131C);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!sprite_anim.spawnSpriteAnimCall(0x080412D1)) return;
            continue :blk 27;
        },
        24 => {
            abi.fetches(3);
            continue :blk 27;
        },
        25 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[4], rt.r[5] << 17);
            abi.setRegNz(&rt.r[6], 0xC0);
            abi.setRegNz(&rt.r[6], rt.r[6] << 11);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041058);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041011)) return;
            continue :blk 28;
        },
        26 => {
            abi.fetches(5);
            rt.r[5] = abi.read8(rt.r[2] +% 0x1B);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(4);
            if (!abi.call(map.legacy_wrap.func_08022800, 0x080412D5)) return;
            continue :blk 31;
        },
        28 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x0804105C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041060);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041039)) return;
            continue :blk 32;
        },
        29 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[4], rt.r[0] << 17);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 11);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804108B)) return;
            continue :blk 33;
        },
        30 => {
            abi.fetches(25);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[5], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x6, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(0x080411A4);
            rt.r[10] = rt.r[1];
            rt.r[1] = abi.read32(0x080411A8);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            rt.r[8] = rt.r[2];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimCall(0x08041113)) return;
            continue :blk 34;
        },
        31 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 7);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08041318);
            rt.r[3] = abi.read32(0x08041320);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!sprite_anim.spawnSpriteAnimCall(0x080412F7)) return;
            continue :blk 35;
        },
        32 => {
            abi.fetches(10);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041060);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041049)) return;
            continue :blk 36;
        },
        33 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x080410E0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410B3)) return;
            continue :blk 37;
        },
        34 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x080411AC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x3C, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[1] = abi.read32(rt.r[2] +% 0x24);
            if (!math.divUnsigned32Call(0x08041133)) return;
            continue :blk 38;
        },
        35 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08041324);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x24);
            if (!math.divUnsigned32Call(0x08041307)) return;
            continue :blk 39;
        },
        36 => {
            abi.fetches(5);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            continue :blk 40;
        },
        37 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[6], 0x80);
            abi.setRegNz(&rt.r[6], rt.r[6] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410C7)) return;
            continue :blk 41;
        },
        38 => {
            abi.fetches(8);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[3] = abi.read32(0x080411B0);
            rt.r[0] = abi.read8(rt.r[3] +% 0xD);
            abi.write32(rt.r[13] +% 0x10, rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        39 => {
            abi.fetches(11);
            abi.write32(rt.r[4] +% 0x3C, rt.r[0]);
            rt.r[13] +%= 0x14;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        40 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410D7)) return;
            continue :blk 44;
        },
        41 => {
            abi.fetches(4);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            continue :blk 40;
        },
        42 => {
            abi.fetches(17);
            rt.r[5] = abi.read32(0x080411B4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x26, true);
            rt.r[0] = abi.read32(0x080411B8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 43;
        },
        43 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x080411B4);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x10);
            rt.r[4] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x08041179)) return;
            continue :blk 46;
        },
        44 => {
            abi.fetches(3);
            continue :blk 47;
        },
        45 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x31, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[1]);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        46 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(0x080411B4);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x8);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804118F)) return;
            continue :blk 50;
        },
        47 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 16;
        },
        48 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read8(rt.r[4] +% 0x10);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411E5)) return;
            continue :blk 51;
        },
        49 => {
            abi.fetches(14);
            rt.r[6] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[4] = abi.read32(0x080412A8);
            rt.r[0] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804121D)) return;
            continue :blk 52;
        },
        50 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411A3)) return;
            continue :blk 53;
        },
        51 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x08041200);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x8);
            rt.r[5] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411FD)) return;
            continue :blk 54;
        },
        52 => {
            abi.fetches(11);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804122F)) return;
            continue :blk 55;
        },
        53 => {
            abi.fetches(3);
            continue :blk 47;
        },
        54 => {
            abi.fetches(3);
            continue :blk 55;
        },
        55 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.r[2] = abi.read32(0x080412AC);
            rt.r[3] = abi.read32(0x080412A8);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804124B)) return;
            continue :blk 47;
        },
        else => unreachable,
    }
}

pub fn func_08040F1E() callconv(.c) void {
    if (!abi.enter(0x08040F1E)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08040FD0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x28, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[3], 15));
            rt.r[6] = abi.read32(0x08040ED8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(0x08040EDC);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08040EE0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08040F34 => continue :blk 1,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            rt.r[5] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = rt.r[8];
            continue :blk 8;
        },
        7 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[5] << 16);
            rt.r[9] = rt.r[4];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        8 => {
            abi.fetches(19);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[3] +% 0x24);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x24, rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.getMapWorkspaceMetaPtr, 0x08040F93)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x08040FD4);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x11);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x08040FAB)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1B);
            rt.r[1] = abi.read32(0x08040FD8);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x63, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1C);
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimExCall(0x08040FC5)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x8);
            abi.write32(rt.r[13] +% 0xC, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            if (!abi.call(map.legacy_wrap.func_08022800, 0x08041263)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 17;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x080412B0);
            rt.r[0] = abi.read8(rt.r[1] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            continue :blk 21;
        },
        19 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x31, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[2]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(17);
            rt.r[6] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x080412AC);
            rt.r[0] = abi.read32(0x080412B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x10);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!sprite_anim.spawnSpriteAnimExCall(0x080412A7)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08041050);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[7] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[2], 0x68);
            abi.setRegNz(&rt.r[7], rt.r[7] *% rt.r[2]);
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[0], true);
            rt.r[6] = abi.read16(rt.r[2] +% 0x14);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08041318);
            rt.r[3] = abi.read32(0x0804131C);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!sprite_anim.spawnSpriteAnimCall(0x080412D1)) return;
            continue :blk 26;
        },
        23 => {
            abi.fetches(3);
            continue :blk 26;
        },
        24 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[4], rt.r[5] << 17);
            abi.setRegNz(&rt.r[6], 0xC0);
            abi.setRegNz(&rt.r[6], rt.r[6] << 11);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041058);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041011)) return;
            continue :blk 27;
        },
        25 => {
            abi.fetches(5);
            rt.r[5] = abi.read8(rt.r[2] +% 0x1B);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(map.legacy_wrap.func_08022800, 0x080412D5)) return;
            continue :blk 30;
        },
        27 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x0804105C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041060);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041039)) return;
            continue :blk 31;
        },
        28 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[4], rt.r[0] << 17);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 11);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804108B)) return;
            continue :blk 32;
        },
        29 => {
            abi.fetches(25);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[5], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x6, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(0x080411A4);
            rt.r[10] = rt.r[1];
            rt.r[1] = abi.read32(0x080411A8);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            rt.r[8] = rt.r[2];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimCall(0x08041113)) return;
            continue :blk 33;
        },
        30 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 7);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08041318);
            rt.r[3] = abi.read32(0x08041320);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!sprite_anim.spawnSpriteAnimCall(0x080412F7)) return;
            continue :blk 34;
        },
        31 => {
            abi.fetches(10);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x08041054);
            rt.r[3] = abi.read32(0x08041060);
            if (!sprite_anim.spawnSpriteAnimCall(0x08041049)) return;
            continue :blk 35;
        },
        32 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x080410E0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410B3)) return;
            continue :blk 36;
        },
        33 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x080411AC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x3C, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[1] = abi.read32(rt.r[2] +% 0x24);
            if (!math.divUnsigned32Call(0x08041133)) return;
            continue :blk 37;
        },
        34 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08041324);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x24);
            if (!math.divUnsigned32Call(0x08041307)) return;
            continue :blk 38;
        },
        35 => {
            abi.fetches(5);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            continue :blk 39;
        },
        36 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[6], 0x80);
            abi.setRegNz(&rt.r[6], rt.r[6] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410C7)) return;
            continue :blk 40;
        },
        37 => {
            abi.fetches(8);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[3] = abi.read32(0x080411B0);
            rt.r[0] = abi.read8(rt.r[3] +% 0xD);
            abi.write32(rt.r[13] +% 0x10, rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        38 => {
            abi.fetches(11);
            abi.write32(rt.r[4] +% 0x3C, rt.r[0]);
            rt.r[13] +%= 0x14;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        39 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080410D8);
            rt.r[3] = abi.read32(0x080410DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080410D7)) return;
            continue :blk 43;
        },
        40 => {
            abi.fetches(4);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            continue :blk 39;
        },
        41 => {
            abi.fetches(17);
            rt.r[5] = abi.read32(0x080411B4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x26, true);
            rt.r[0] = abi.read32(0x080411B8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 42;
        },
        42 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x080411B4);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x10);
            rt.r[4] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x08041179)) return;
            continue :blk 45;
        },
        43 => {
            abi.fetches(3);
            continue :blk 46;
        },
        44 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x31, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[1]);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        45 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(0x080411B4);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x8);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804118F)) return;
            continue :blk 49;
        },
        46 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 15;
        },
        47 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read8(rt.r[4] +% 0x10);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411E5)) return;
            continue :blk 50;
        },
        48 => {
            abi.fetches(14);
            rt.r[6] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[4] = abi.read32(0x080412A8);
            rt.r[0] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804121D)) return;
            continue :blk 51;
        },
        49 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411A3)) return;
            continue :blk 52;
        },
        50 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x08041200);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x8);
            rt.r[5] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080411FD)) return;
            continue :blk 53;
        },
        51 => {
            abi.fetches(11);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x15);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804122F)) return;
            continue :blk 54;
        },
        52 => {
            abi.fetches(3);
            continue :blk 46;
        },
        53 => {
            abi.fetches(3);
            continue :blk 54;
        },
        54 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x1C);
            rt.r[2] = abi.read32(0x080412AC);
            rt.r[3] = abi.read32(0x080412A8);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804124B)) return;
            continue :blk 46;
        },
        else => unreachable,
    }
}

pub fn func_08043008() callconv(.c) void {
    if (!abi.enter(0x08043008)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(30);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x20;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[2]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x18, rt.r[1]);
            rt.r[1] = abi.read32(0x0804307C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x3E, true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x3E, true);
            rt.r[5] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[3] = rt.sext8(abi.read8(rt.r[2] +% rt.r[3]));
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08043080);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[7] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0x20;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(3);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.write32(rt.r[13] +% 0x10, rt.r[7]);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xFE);
            continue :blk 17;
        },
        13 => {
            abi.fetches(3);
            continue :blk 18;
        },
        14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x080431F8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08043240 => continue :blk 19,
                0x08043288 => continue :blk 20,
                0x080432EE => continue :blk 21,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        15 => {
            abi.fetches(3);
            continue :blk 22;
        },
        16 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(3);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 22;
        },
        18 => {
            abi.fetches(5);
            rt.r[5] = rt.r[8];
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            rt.r[1] = rt.r[13];
            rt.r[1] = abi.read8(rt.r[1] +% 0x8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3E, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x9, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[10] = rt.r[1];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        20 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[7] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        21 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x3E, true);
            abi.setRegNz(&rt.r[1], 0x1A);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[10] = rt.r[1];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        22 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            abi.setRegNz(&rt.r[1], 0xF);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            if (!hw.fillTileRectCall(0x080430BB)) return;
            continue :blk 33;
        },
        23 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 24;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            continue :blk 17;
        },
        25 => {
            abi.fetches(3);
            continue :blk 5;
        },
        26 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x08043460);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0x8);
            if (!hw.fillTileRectCall(0x0804335B)) return;
            continue :blk 34;
        },
        27 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[2] = rt.r[10];
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            continue :blk 35;
        },
        28 => {
            abi.fetches(4);
            rt.r[5] = rt.r[10];
            abi.write32(rt.r[13] +% 0x10, rt.r[5]);
            continue :blk 35;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x0804329F)) return;
            continue :blk 36;
        },
        30 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            if (!abi.call(low_peel_12.func_08042F08, 0x080432D5)) return;
            continue :blk 37;
        },
        31 => {
            abi.fetches(5);
            rt.r[0] = rt.r[10];
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            continue :blk 38;
        },
        32 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = rt.r[10];
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            continue :blk 38;
        },
        33 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            rt.r[2] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[2], true);
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        34 => {
            abi.fetches(5);
            rt.r[6] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        35 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[8] = rt.r[6];
            continue :blk 18;
        },
        36 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            abi.setRegNz(&rt.r[1], 0xE);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            if (!hw.fillTileRectCall(0x080432B7)) return;
            continue :blk 43;
        },
        37 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 44;
        },
        38 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3E, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        39 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_12.func_08042F08, 0x080430D1)) return;
            continue :blk 47;
        },
        40 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[6] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[5], rt.r[6], true);
            if (rt.CPU_C) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        41 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[10] = rt.r[7];
            continue :blk 42;
        },
        42 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        43 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            if (!abi.call(ui.legacy_wrap_2.func_08042FA8, 0x080432BD)) return;
            continue :blk 30;
        },
        44 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3E, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 18;
        },
        45 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 52;
        },
        46 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 52;
        },
        47 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 40;
        },
        48 => {
            abi.fetches(5);
            rt.r[7] = abi.read32(0x080431BC);
            rt.r[10] = rt.r[7];
            rt.r[4] = abi.read32(0x080431C0);
            continue :blk 53;
        },
        49 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080431C4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        50 => {
            abi.fetches(28);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[5] << 6);
            rt.r[12] = rt.r[1];
            rt.r[2] = abi.read32(0x08043464);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3C, true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[9] = rt.r[5];
            rt.r[5] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[3], rt.r[5], true);
            if (rt.CPU_C) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        51 => {
            abi.fetches(7);
            rt.r[4] = rt.r[10];
            rt.r[3] = abi.read32(rt.r[13] +% 0x10);
            rt.r[5] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[3], rt.r[5], true);
            if (rt.CPU_C) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        52 => {
            abi.fetches(5);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[8] = rt.r[2];
            continue :blk 18;
        },
        53 => {
            abi.fetches(26);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.r[2] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[12] = rt.r[0];
            rt.r[6] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[7], 0x20);
            rt.r[7] +%= rt.r[12];
            rt.r[8] = rt.r[7];
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[9] = rt.r[5];
            continue :blk 60;
        },
        54 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            if (!abi.call(ui.legacy_wrap_2.func_08042FA8, 0x08043169)) return;
            continue :blk 61;
        },
        55 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x080431CC);
            rt.r[2] = abi.read32(0x080431D0);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 11);
            rt.r[2] = abi.read32(0x080431D4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xF4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            if (!dma.enqueueOrCopyAbiCall(0x080431BB)) return;
            continue :blk 62;
        },
        56 => {
            abi.fetches(3);
            rt.r[5] = abi.read32(0x08043460);
            continue :blk 63;
        },
        57 => {
            abi.fetches(8);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if (!rt.CPU_C) {
                continue :blk 50;
            }
            continue :blk 51;
        },
        58 => {
            abi.fetches(4);
            rt.r[5] = abi.read32(0x08043460);
            rt.r[6] = abi.read32(0x08043464);
            continue :blk 64;
        },
        59 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[2] = abi.read32(0x0804346C);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 11);
            rt.r[0] = abi.read32(0x08043470);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0xF4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[0] = abi.read32(0x08043474);
            if (!dma.enqueueOrCopyAbiCall(0x0804344F)) return;
            continue :blk 5;
        },
        60 => {
            abi.fetches(29);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] = rt.r[10];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4A, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[7] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[5] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0xA, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 60;
            }
            continue :blk 65;
        },
        61 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[4] = abi.read32(0x080431C0);
            rt.r[5] = abi.read32(0x080431BC);
            continue :blk 66;
        },
        62 => {
            abi.fetches(3);
            continue :blk 5;
        },
        63 => {
            abi.fetches(33);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[7] = abi.read32(0x08043464);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[7] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4A, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 63;
            }
            continue :blk 57;
        },
        64 => {
            abi.fetches(32);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x81, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[7] = abi.read32(0x08043468);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 64;
            }
            continue :blk 59;
        },
        65 => {
            abi.fetches(8);
            rt.r[6] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[7] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[5], rt.r[7], true);
            if (!rt.CPU_C) {
                continue :blk 53;
            }
            continue :blk 49;
        },
        66 => {
            abi.fetches(28);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x81, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.r[6] = abi.read32(0x080431C8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 66;
            }
            continue :blk 55;
        },
        else => unreachable,
    }
}

pub fn func_08043F04() callconv(.c) void {
    if (!abi.enter(0x08043F04)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], 0xCE);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x08043F0F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08043FC4);
            if (!abi.call(low_peel_14.func_08010D00, 0x08043F15)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(dma.copyBgTilemapBlockA, 0x08043F19)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(state.legacy_wrap.func_08039154, 0x08043F1F)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x08043FC8);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            if (!abi.call(low_peel_8.func_08042E8C, 0x08043F31)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08043F37)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(38);
            rt.r[2] = abi.read32(0x08043FCC);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[3]));
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[3]));
            abi.write16(rt.r[0] +% 0x24, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[3]));
            abi.write16(rt.r[0] +% 0x3A, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x08043FD0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[7] = abi.read32(0x08043FD4);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xBA);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            continue :blk 8;
        },
        8 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x1F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            rt.r[7] = abi.read8(rt.r[7] +% 0x1);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08043FD8);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08044154);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08044158);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(low_peel_8.func_08043E28, 0x08044039)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(campaign.minimap.populateAvailableMapsForMode, 0x08043FBB)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0804415C);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011910, 0x08044043)) return;
            continue :blk 20;
        },
        18 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 21;
        },
        19 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08044024);
            rt.r[1] = abi.read32(0x08044020);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x08044028);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(low_peel_8.func_08043E28, 0x0804401D)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_0801193C, 0x08044047)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(3);
            continue :blk 17;
        },
        23 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08044160);
            rt.r[1] = abi.read32(0x08044164);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08044053)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(6);
            rt.r[5] = abi.read32(0x08044020);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!abi.call(campaign.minimap.populateAvailableMapsForMode, 0x08044001)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011968, 0x08044057)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 19;
        },
        27 => {
            abi.fetches(4);
            if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x0804405B)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x08044168);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[3] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08043A3C, 0x08044075)) return;
            continue :blk 32;
        },
        30 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 31;
        },
        31 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            continue :blk 21;
        },
        32 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0xA8);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x43);
            if (!battle.damage.resolveCombatStateCall(0x08044081)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0x44);
            if (!battle.damage.resolveCombatStateCall(0x0804408D)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x28);
            abi.setRegNz(&rt.r[1], 0x32);
            if (!battle.damage.resolveCombatStateCall(0x08044095)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x28, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x33);
            if (!battle.damage.resolveCombatStateCall(0x080440A5)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x46);
            if (!battle.damage.resolveCombatStateCall(0x080440B3)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x47);
            if (!battle.damage.resolveCombatStateCall(0x080440C1)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x48);
            if (!battle.damage.resolveCombatStateCall(0x080440CF)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x49);
            if (!battle.damage.resolveCombatStateCall(0x080440DD)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.setRegNz(&rt.r[1], 0x4C);
            if (!battle.damage.resolveCombatStateCall(0x080440E5)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0x4D);
            if (!battle.damage.resolveCombatStateCall(0x080440F1)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(15);
            rt.r[4] = abi.read32(0x0804416C);
            abi.setRegNz(&rt.r[1], 0xCA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[5] = abi.read32(0x08044170);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xA8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804410B)) return;
            continue :blk 43;
        },
        43 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[2], 0x8D);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08044121)) return;
            continue :blk 44;
        },
        44 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08044174);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804412D)) return;
            continue :blk 45;
        },
        45 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044178);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!proc.spawnProcCall(0x08044135)) return;
            continue :blk 46;
        },
        46 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804417C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        47 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[3], 0x99);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08044153)) return;
            continue :blk 49;
        },
        48 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044274);
            rt.r[1] = abi.read32(0x08044278);
            if (!dma.copyVramCheckedCall(0x08044189)) return;
            continue :blk 50;
        },
        49 => {
            abi.fetches(3);
            continue :blk 51;
        },
        50 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804427C);
            rt.r[1] = abi.read32(0x08044280);
            if (!dma.copyVramCheckedCall(0x08044191)) return;
            continue :blk 52;
        },
        51 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0xB8);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!abi.call(low_peel_8.func_08043CC4, 0x080441A7)) return;
            continue :blk 53;
        },
        52 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08044284);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804419D)) return;
            continue :blk 51;
        },
        53 => {
            abi.fetches(9);
            rt.r[7] = abi.read32(0x08044288);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080441B5)) return;
            continue :blk 54;
        },
        54 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804428C);
            abi.setRegNz(&rt.r[1], 0x60);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080441BF)) return;
            continue :blk 55;
        },
        55 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08044290);
            rt.r[1] = abi.read32(0x08044294);
            abi.setRegNz(&rt.r[6], 0x80);
            abi.setRegNz(&rt.r[6], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!dma.copyAutoAbiCall(0x080441CD)) return;
            continue :blk 56;
        },
        56 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08044298);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080441D7)) return;
            continue :blk 57;
        },
        57 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(low_peel_12.func_08043918, 0x080441DD)) return;
            continue :blk 58;
        },
        58 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x0804429C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            if (!abi.call(low_peel_12.func_08043478, 0x080441E7)) return;
            continue :blk 59;
        },
        59 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x26);
            rt.r[1] = abi.read16(rt.r[1] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(func_08043008, 0x080441FB)) return;
            continue :blk 60;
        },
        60 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080442A0);
            abi.setRegNz(&rt.r[1], 0xB0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08044207)) return;
            continue :blk 61;
        },
        61 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x080442A4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08044213)) return;
            continue :blk 62;
        },
        62 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804421F)) return;
            continue :blk 63;
        },
        63 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080442A8);
            rt.r[1] = abi.read32(0x080442AC);
            if (!hw.syncDisplayRegCall(0x08044227)) return;
            continue :blk 64;
        },
        64 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080442B0);
            rt.r[1] = abi.read32(0x080442B4);
            if (!hw.syncDisplayRegCall(0x0804422F)) return;
            continue :blk 65;
        },
        65 => {
            abi.fetches(12);
            rt.r[5] = abi.read32(0x080442B8);
            rt.r[1] = abi.read32(0x080442BC);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 7);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x08044243)) return;
            continue :blk 66;
        },
        66 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080442C0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        67 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080442C4);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!hw.copyTileRectCall(0x08044259)) return;
            continue :blk 69;
        },
        68 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08044328);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!hw.copyTileRectCall(0x080442DF)) return;
            continue :blk 70;
        },
        69 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080442C8);
            rt.r[1] = abi.read32(0x080442CC);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.copyAutoAbiCall(0x08044265)) return;
            continue :blk 71;
        },
        70 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0804432C);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x7);
            if (!hw.copyTileRectCall(0x080442ED)) return;
            continue :blk 72;
        },
        71 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08044271)) return;
            continue :blk 73;
        },
        72 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08044330);
            rt.r[1] = abi.read32(0x08044334);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x11);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x080442FF)) return;
            continue :blk 74;
        },
        73 => {
            abi.fetches(3);
            continue :blk 72;
        },
        74 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], 0x60);
            abi.setRegNz(&rt.r[2], 0x7);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(low_peel_12.func_080498C4, 0x0804430B)) return;
            continue :blk 75;
        },
        75 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804430F)) return;
            continue :blk 76;
        },
        76 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x08044313)) return;
            continue :blk 77;
        },
        77 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x08044317)) return;
            continue :blk 78;
        },
        78 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011834, 0x0804431B)) return;
            continue :blk 79;
        },
        79 => {
            abi.fetches(4);
            if (!abi.call(low_peel_12.func_080435A8, 0x0804431F)) return;
            continue :blk 80;
        },
        80 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08045670() callconv(.c) void {
    if (!abi.enter(0x08045670)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x080458A8);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(0x080458AC);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08045689)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x080458B0);
            rt.r[1] = abi.read32(0x080458B4);
            rt.r[2] = abi.read32(0x080458B8);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 3);
            rt.r[3] = abi.read32(0x080458BC);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x0804569D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x080456A1)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[6] = abi.read32(0x080458C0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x29);
            if (!battle.damage.resolveCombatStateCall(0x080456AB)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2A);
            if (!battle.damage.resolveCombatStateCall(0x080456BB)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2B);
            if (!battle.damage.resolveCombatStateCall(0x080456C9)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2C);
            if (!battle.damage.resolveCombatStateCall(0x080456D7)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2D);
            if (!battle.damage.resolveCombatStateCall(0x080456E5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2E);
            if (!battle.damage.resolveCombatStateCall(0x080456F3)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2F);
            if (!battle.damage.resolveCombatStateCall(0x08045701)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3F);
            if (!battle.damage.resolveCombatStateCall(0x0804570F)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x41);
            if (!battle.damage.resolveCombatStateCall(0x0804571D)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3D);
            if (!battle.damage.resolveCombatStateCall(0x0804572B)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4B, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x59);
            if (!battle.damage.resolveCombatStateCall(0x08045735)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5A);
            if (!battle.damage.resolveCombatStateCall(0x08045745)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5B);
            if (!battle.damage.resolveCombatStateCall(0x08045753)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5C);
            if (!battle.damage.resolveCombatStateCall(0x0804575D)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0x5D);
            if (!battle.damage.resolveCombatStateCall(0x08045769)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080458C4);
            rt.r[1] = abi.read32(0x080458C8);
            if (!dma.copyVramCheckedCall(0x08045771)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(16);
            rt.r[0] = rt.r[13] +% 0x4;
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(0x080458CC);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x080458D0);
            rt.r[8] = rt.r[0];
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x080458D4);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            rt.r[0] = abi.read32(0x080458D8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(map.terrain.getPropertyIncomeValue, 0x0804578D)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(14);
            rt.r[5] = abi.read32(0x080458EC);
            abi.setRegNz(&rt.r[1], 0xB9);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[4] = abi.read32(0x080458F0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x24, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804584B)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0xFA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divUnsigned32Call(0x080457A1)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[2], 0xA6);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08045861)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.modUnsigned32Call(0x080457AD)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], 0xB3);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08045877)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.modUnsigned32Call(0x080457B9)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(6);
            rt.r[5] = abi.read32(0x080458D8);
            rt.r[2] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        28 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        29 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x080458F4);
            rt.r[4] = abi.read32(0x080458F8);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x60);
            if (!dma.copyPaletteCall(0x08045895)) return;
            continue :blk 33;
        },
        30 => {
            abi.fetches(16);
            rt.r[4] = abi.read32(0x08045984);
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x60);
            if (!dma.copyPaletteCall(0x08045921)) return;
            continue :blk 34;
        },
        31 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080458DC);
            abi.setRegNz(&rt.r[1], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = rt.r[8];
            if (!dma.copyVramCheckedCall(0x080457D1)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divUnsigned32Call(0x080457D9)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x080458FC);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08045900);
            if (!hw.syncDisplayRegCall(0x080458A5)) return;
            continue :blk 36;
        },
        34 => {
            abi.fetches(12);
            rt.r[2] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08045988);
            if (!hw.syncDisplayRegCall(0x08045935)) return;
            continue :blk 37;
        },
        35 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        36 => {
            abi.fetches(3);
            continue :blk 37;
        },
        37 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x0804598C);
            rt.r[1] = abi.read32(0x08045990);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x60);
            if (!dma.copyAutoAbiCall(0x08045941)) return;
            continue :blk 40;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080458DC);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x080458E0);
            if (!dma.copyVramCheckedCall(0x080457F3)) return;
            continue :blk 42;
        },
        40 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[1] = abi.read32(0x08045994);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.copyAutoAbiCall(0x0804594D)) return;
            continue :blk 43;
        },
        41 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divUnsigned32Call(0x08045801)) return;
            continue :blk 44;
        },
        42 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 41;
        },
        43 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x60, true);
            rt.r[1] = abi.read32(0x08045998);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyAutoAbiCall(0x08045959)) return;
            continue :blk 45;
        },
        44 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        45 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0804599C);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyAutoAbiCall(0x08045963)) return;
            continue :blk 48;
        },
        46 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 47;
        },
        47 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080458DC);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x080458E4);
            if (!dma.copyVramCheckedCall(0x0804581B)) return;
            continue :blk 49;
        },
        48 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080459A0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x080459A4);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(low_peel_12.func_0804521C, 0x0804596F)) return;
            continue :blk 50;
        },
        49 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x080458DC);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modUnsigned32Call(0x08045825)) return;
            continue :blk 51;
        },
        50 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_080221D0, 0x08045973)) return;
            continue :blk 52;
        },
        51 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 14);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x080458E8);
            if (!dma.copyVramCheckedCall(0x08045833)) return;
            continue :blk 21;
        },
        52 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x65, 0x08045979)) return;
            continue :blk 53;
        },
        53 => {
            abi.fetches(8);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08045AC8() callconv(.c) void {
    if (!abi.enter(0x08045AC8)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x60;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            abi.write32(rt.r[13] +% 0x40, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x44, rt.r[1]);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x08045BF0);
            rt.r[10] = rt.r[2];
            rt.r[5] = abi.read32(0x08045BF4);
            rt.r[8] = rt.r[5];
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 24));
            rt.r[3] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            abi.write32(rt.r[13] +% 0x58, rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[2] = rt.sext8(abi.read8(rt.r[1] +% rt.r[2]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 17);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x18, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(3);
            abi.write32(rt.r[13] +% 0x48, rt.r[0]);
            continue :blk 15;
        },
        12 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08045C00);
            rt.r[1] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[6] = rt.r[9];
            rt.r[5] = abi.read32(rt.r[13] +% 0x58);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[6]));
            rt.r[7] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[5], rt.r[2] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[5], 24));
            rt.r[10] = rt.r[3];
            continue :blk 18;
        },
        14 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08045DA8);
            rt.r[1] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[6] = rt.r[9];
            rt.r[5] = abi.read32(rt.r[13] +% 0x58);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[6]));
            rt.r[7] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[5], rt.r[2] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[5], 24));
            rt.r[10] = rt.r[3];
            continue :blk 21;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        17 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 24;
        },
        18 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 24));
            rt.r[6] = abi.read32(0x08045D9C);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], rt.r[10], true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        20 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x64);
            continue :blk 29;
        },
        21 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 24));
            rt.r[6] = abi.read32(0x08045BF4);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], rt.r[10], true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        22 => {
            abi.fetches(3);
            continue :blk 32;
        },
        23 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x08045C00);
            continue :blk 33;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[6], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (rt.CPU_C) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        25 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[7] = abi.read32(0x08045DA0);
            rt.r[8] = rt.r[7];
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(0x08045DA4);
            rt.r[12] = rt.r[0];
            rt.r[7] = abi.read32(0x08045DA8);
            continue :blk 36;
        },
        26 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 17);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x18, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 37;
        },
        27 => {
            abi.fetches(3);
            continue :blk 32;
        },
        28 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x08045DA8);
            continue :blk 38;
        },
        29 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[6], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (rt.CPU_C) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        30 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[7] = abi.read32(0x08045BF8);
            rt.r[8] = rt.r[7];
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(0x08045BFC);
            rt.r[12] = rt.r[0];
            rt.r[7] = abi.read32(0x08045C00);
            continue :blk 41;
        },
        31 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 17);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x18, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 42;
        },
        32 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write32(rt.r[13] +% 0x44, rt.r[3]);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        33 => {
            abi.fetches(12);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 33;
            }
            continue :blk 45;
        },
        34 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08045C84);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x4C, rt.r[0]);
            rt.r[12] = rt.r[6];
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[6], 24));
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[8] = rt.r[1];
            rt.r[7] = abi.read32(0x08045C88);
            rt.r[0] = abi.read32(0x08045C8C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[10] = rt.r[0];
            continue :blk 46;
        },
        35 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 17);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 47;
        },
        36 => {
            abi.fetches(14);
            rt.r[2] = rt.r[12];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        37 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0xFF);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        38 => {
            abi.fetches(12);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 38;
            }
            continue :blk 50;
        },
        39 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x08045E2C);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x50, rt.r[1]);
            rt.r[12] = rt.r[6];
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[6], 24));
            abi.setRegNz(&rt.r[2], 0xF0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.r[8] = rt.r[2];
            rt.r[7] = abi.read32(0x08045E30);
            rt.r[3] = abi.read32(0x08045E34);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[10] = rt.r[3];
            continue :blk 51;
        },
        40 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 32;
        },
        41 => {
            abi.fetches(14);
            rt.r[2] = rt.r[12];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        42 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[3] = abi.read32(rt.r[13] +% 0x48);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 12;
        },
        43 => {
            abi.fetches(3);
            continue :blk 54;
        },
        44 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0xFF);
            rt.r[12] = rt.r[6];
            continue :blk 55;
        },
        45 => {
            abi.fetches(3);
            continue :blk 32;
        },
        46 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08045C90);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4C);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        47 => {
            abi.fetches(3);
            continue :blk 32;
        },
        48 => {
            abi.fetches(10);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[9] = rt.r[0];
            continue :blk 49;
        },
        49 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 36;
            }
            continue :blk 26;
        },
        50 => {
            abi.fetches(3);
            continue :blk 32;
        },
        51 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x08045E38);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[13] +% 0x50);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        52 => {
            abi.fetches(10);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[9] = rt.r[0];
            continue :blk 53;
        },
        53 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 41;
            }
            continue :blk 31;
        },
        54 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(rt.r[13] +% 0x44);
            rt.r[3] = abi.read32(0x08045FE8);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x60;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        55 => {
            abi.fetches(9);
            rt.r[7] = rt.r[13];
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[5], true);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            abi.write32(rt.r[13] +% 0x54, rt.r[5]);
            rt.cpuSub(null, rt.r[3], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 61;
            }
            continue :blk 60;
        },
        56 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 57;
        },
        57 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        58 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 59;
        },
        59 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        60 => {
            abi.fetches(3);
            continue :blk 68;
        },
        61 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x08045FE0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read32(0x08045FE4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[5] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 68;
            }
            continue :blk 69;
        },
        62 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 46;
            }
            continue :blk 35;
        },
        63 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 64;
        },
        64 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 71;
            }
            continue :blk 70;
        },
        65 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 51;
            }
            continue :blk 40;
        },
        66 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 67;
        },
        67 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 73;
            }
            continue :blk 72;
        },
        68 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[13] +% 0x54);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (rt.CPU_C) {
                continue :blk 54;
            }
            continue :blk 74;
        },
        69 => {
            abi.fetches(20);
            rt.r[6] = abi.read32(rt.r[13] +% 0x44);
            rt.r[7] = abi.read32(0x08045FE8);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[7], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = rt.r[12];
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x44, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[3] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 68;
            }
            continue :blk 75;
        },
        70 => {
            abi.fetches(6);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 77;
            }
            continue :blk 76;
        },
        71 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[13] +% 0x44);
            rt.r[0] +%= rt.r[13];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x44);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x44, rt.r[0]);
            continue :blk 62;
        },
        72 => {
            abi.fetches(6);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 79;
            }
            continue :blk 78;
        },
        73 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[13] +% 0x44);
            rt.r[0] +%= rt.r[13];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x44);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x44, rt.r[0]);
            continue :blk 65;
        },
        74 => {
            abi.fetches(3);
            continue :blk 55;
        },
        75 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08045FE0);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.r[6] = abi.read8(rt.r[2] +% 0x7);
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[2] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[9], true);
            if (rt.CPU_C) {
                continue :blk 68;
            }
            continue :blk 80;
        },
        76 => {
            abi.fetches(7);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 81;
        },
        77 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x64, true);
            if (!rt.CPU_Z) {
                continue :blk 83;
            }
            continue :blk 82;
        },
        78 => {
            abi.fetches(7);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 84;
        },
        79 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x64, true);
            if (!rt.CPU_Z) {
                continue :blk 86;
            }
            continue :blk 85;
        },
        80 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[8] = rt.r[0];
            continue :blk 87;
        },
        81 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 88;
        },
        82 => {
            abi.fetches(7);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 89;
        },
        83 => {
            abi.fetches(7);
            rt.r[2] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 21);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 28);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 71;
        },
        84 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 90;
        },
        85 => {
            abi.fetches(7);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 91;
        },
        86 => {
            abi.fetches(7);
            rt.r[2] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 21);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 28);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 73;
        },
        87 => {
            abi.fetches(7);
            rt.r[7] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[7], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[10], true);
            if (rt.CPU_Z) {
                continue :blk 93;
            }
            continue :blk 92;
        },
        88 => {
            abi.fetches(3);
            continue :blk 71;
        },
        89 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 94;
        },
        90 => {
            abi.fetches(3);
            continue :blk 73;
        },
        91 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 95;
        },
        92 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[8], true);
            if (!rt.CPU_Z) {
                continue :blk 96;
            }
            continue :blk 93;
        },
        93 => {
            abi.fetches(30);
            rt.r[2] = abi.read32(rt.r[13] +% 0x44);
            rt.r[5] = abi.read32(0x08045FE8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[6] = abi.read32(0x08045FE0);
            rt.r[6] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[7] = abi.read32(0x08045FE4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = rt.r[12];
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x44);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x44, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[3] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 96;
            }
            continue :blk 97;
        },
        94 => {
            abi.fetches(3);
            continue :blk 71;
        },
        95 => {
            abi.fetches(3);
            continue :blk 73;
        },
        96 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 87;
            }
            continue :blk 68;
        },
        97 => {
            abi.fetches(15);
            rt.r[6] = abi.read32(0x08045FE0);
            rt.r[1] = abi.read16(rt.r[6] +% 0x0);
            rt.r[7] = abi.read8(rt.r[2] +% 0x7);
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[2] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[9], true);
            if (rt.CPU_C) {
                continue :blk 96;
            }
            continue :blk 98;
        },
        98 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x5C, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            continue :blk 99;
        },
        99 => {
            abi.fetches(8);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            rt.r[6] = abi.read32(rt.r[13] +% 0x5C);
            rt.cpuSub(null, rt.r[2], rt.r[6], true);
            if (rt.CPU_Z) {
                continue :blk 101;
            }
            continue :blk 100;
        },
        100 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 102;
            }
            continue :blk 101;
        },
        101 => {
            abi.fetches(15);
            rt.r[7] = abi.read32(rt.r[13] +% 0x44);
            rt.r[6] = abi.read32(0x08045FE8);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[6], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = rt.r[12];
            rt.r[7] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[7]);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x44);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x44, rt.r[0]);
            continue :blk 102;
        },
        102 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 99;
            }
            continue :blk 96;
        },
        else => unreachable,
    }
}

pub fn func_0804625C() callconv(.c) void {
    if (!abi.enter(0x0804625C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(0x08046284);
            rt.r[0] = rt.r[13] +% 0xC;
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(low_peel_5.func_0807A8A0, 0x08046275)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.r[1] = abi.read32(0x08046288);
            rt.r[5] = rt.r[10];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x20, true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            rt.r[13] +%= 0x14;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(3);
            continue :blk 5;
        },
        5 => {
            abi.fetches(20);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.r[7] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read32(0x08046314);
            rt.r[0] = abi.read32(0x08046318);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = rt.r[10];
            rt.r[1] = rt.r[8];
            if (!abi.call(low_peel_12.func_08045FEC, 0x080462BB)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 3;
        },
        8 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[6] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x10);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[9] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(14);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 16);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[0] = rt.r[10];
            rt.r[1] = rt.r[8];
            if (!abi.call(low_peel_15.func_08046088, 0x080462E9)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08046404);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            rt.r[0] = abi.read32(0x08046408);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 13;
        },
        13 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[4] = rt.r[9];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x7, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 16);
            rt.r[3] = abi.read8(rt.r[6] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[6] +% 0x7);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[7] = abi.read8(rt.r[6] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 3);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(0x080463FC);
            if (!abi.call(map.legacy_wrap.func_0801FD54, 0x080463B1)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            rt.r[2] = abi.read32(0x08046344);
            rt.r[3] = abi.read32(0x08046348);
            if (!sprite_anim.spawnSpriteAnimCall(0x08046343)) return;
            continue :blk 19;
        },
        16 => {
            abi.fetches(26);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 3);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[5]);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[1] = abi.read32(0x0804640C);
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.r[0] +%= rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x080463FC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080463E1)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            rt.r[2] = abi.read32(0x0804631C);
            rt.r[3] = abi.read32(0x08046320);
            if (!sprite_anim.spawnSpriteAnimCall(0x08046313)) return;
            continue :blk 21;
        },
        18 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 16));
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            rt.r[2] = abi.read32(0x080463FC);
            rt.r[3] = abi.read32(0x08046400);
            if (!sprite_anim.spawnSpriteAnimCall(0x08046369)) return;
            continue :blk 10;
        },
        19 => {
            abi.fetches(3);
            continue :blk 10;
        },
        20 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(3);
            continue :blk 10;
        },
        22 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x080463F7)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 25;
        },
        24 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x1, true);
            continue :blk 25;
        },
        25 => {
            abi.fetches(23);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            rt.r[0] = abi.read32(0x080464B4);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            rt.r[8] = rt.r[1];
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.r[4] = rt.r[13];
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xC, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804643D)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(14);
            rt.r[2] = abi.read8(rt.r[6] +% 0x6);
            abi.setRegNz(&rt.r[3], rt.r[2] << 25);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 25);
            rt.r[7] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x13);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!sprite_anim.spawnSpriteAnimExCall(0x08046455)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(11);
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x14);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            rt.r[3] = abi.read32(0x080464B8);
            if (!sprite_anim.spawnSpriteAnimCall(0x08046467)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(18);
            rt.r[7] = abi.read32(0x080464BC);
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x12);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x16);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!sprite_anim.spawnSpriteAnimExCall(0x08046487)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(10);
            rt.r[3] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        30 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(14);
            rt.r[1] = abi.read16(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[3], rt.r[1] << 21);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 28);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x18);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!sprite_anim.spawnSpriteAnimExCall(0x080464F9)) return;
            continue :blk 34;
        },
        32 => {
            abi.fetches(12);
            rt.r[7] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x19);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            rt.r[3] = abi.read32(0x080464C0);
            if (!sprite_anim.spawnSpriteAnimCall(0x080464B1)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(12);
            rt.r[0] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x19);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            rt.r[3] = abi.read32(0x080464DC);
            if (!sprite_anim.spawnSpriteAnimCall(0x080464D9)) return;
            continue :blk 36;
        },
        34 => {
            abi.fetches(12);
            rt.r[3] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x19);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            rt.r[3] = abi.read32(0x0804655C);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804650D)) return;
            continue :blk 37;
        },
        35 => {
            abi.fetches(3);
            continue :blk 38;
        },
        36 => {
            abi.fetches(3);
            continue :blk 38;
        },
        37 => {
            abi.fetches(17);
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0xD);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1B);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804652B)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08046560);
            rt.r[5] = rt.r[10];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x20, true);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_0804727C() callconv(.c) void {
    if (!abi.enter(0x0804727C)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            rt.r[0] = abi.read32(0x08047318);
            if (!abi.call(low_peel_14.func_08010D00, 0x08047287)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(clusters_low_2.func_08010A00, 0x0804728B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(low_peel_6.func_08010974, 0x0804728F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08047295)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x15);
            if (!abi.call(state.legacy_wrap.func_08039154, 0x0804729B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_080220F8, 0x0804729F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.legacy_wrap.func_080199A0, 0x080472A5)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(map.legacy_wrap.func_080204B4, 0x080472A9)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804731C);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080472B5)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011910, 0x080472B9)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_0801193C, 0x080472BD)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011968, 0x080472C1)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x080472C5)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(34);
            rt.r[1] = abi.read32(0x08047320);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[6] = abi.read32(0x08047324);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[7] = abi.read32(0x08047328);
            rt.r[0] = abi.read8(rt.r[7] +% 0x1F);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x0804732C);
            rt.r[3] = abi.read32(0x08047330);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x26, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read8(rt.r[7] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x29, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x29, true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x37, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            rt.r[7] = abi.read8(rt.r[7] +% 0x1E);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 14;
        },
        16 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            continue :blk 18;
        },
        17 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x29, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x08047508);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[1] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 23;
        },
        20 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[2]));
            continue :blk 18;
        },
        21 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[4]));
            continue :blk 22;
        },
        22 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[0] +% 0x24, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(0x0804750C);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x29, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        23 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            continue :blk 18;
        },
        24 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x08047510);
            rt.r[5] = abi.read32(0x08047514);
            continue :blk 26;
        },
        25 => {
            abi.fetches(15);
            rt.r[6] = abi.read32(0x08047508);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[2] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 20);
            abi.setRegNz(&rt.r[3], 0xA0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(ui.legacy_wrap_2.func_08046FBC, 0x080473C3)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[6], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(low_peel_10.func_0801B910, 0x08047397)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047518);
            abi.setRegNz(&rt.r[1], 0x43);
            if (!battle.damage.resolveCombatStateCall(0x080473CB)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x08047508);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x29, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        29 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0804751C);
            abi.setRegNz(&rt.r[1], 0x87);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[4] = abi.read32(0x08047520);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x24, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080473E3)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08047524);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!abi.call(low_peel_8.func_08043CC4, 0x080473ED)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xC0, true);
            abi.setRegNz(&rt.r[1], 0xE0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080473FB)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(ui.legacy_wrap_2.func_08046E24, 0x08047405)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08047528);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x60);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.copyPaletteCall(0x08047411)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804741D)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0804752C);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(low_peel_4.func_08042284, 0x08047427)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08047530);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[2], 0x6);
            if (!abi.call(ui.legacy_wrap_2.func_080422EC, 0x08047431)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08047534);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(low_peel_12.func_080498C4, 0x0804743D)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(11);
            rt.r[5] = abi.read32(0x08047538);
            rt.r[1] = abi.read32(0x0804753C);
            rt.r[4] = abi.read32(0x08047540);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x0804744F)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08047544);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!hw.copyTileRectCall(0x0804745D)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08047548);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x12);
            abi.setRegNz(&rt.r[3], 0xC);
            if (!hw.copyTileRectCall(0x0804746B)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804754C);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047475)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        43 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x29, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        44 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08047550);
            rt.r[1] = abi.read32(0x08047554);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            if (!dma.copyAutoAbiCall(0x080474AD)) return;
            continue :blk 47;
        },
        45 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            continue :blk 46;
        },
        46 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(low_peel_15.func_08046E8C, 0x080474A1)) return;
            continue :blk 44;
        },
        47 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08047558);
            abi.setRegNz(&rt.r[1], 0xA8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080474B9)) return;
            continue :blk 48;
        },
        48 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804755C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x2);
            if (!abi.call(map.cursor_fog.openTileInfoScreenOrMapTiles, 0x080474C1)) return;
            continue :blk 49;
        },
        49 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08047560);
            if (!abi.call(campaign.minimap.renderMinimapPreviewTiles, 0x080474C7)) return;
            continue :blk 50;
        },
        50 => {
            abi.fetches(4);
            if (!abi.call(battle.legacy_wrap.func_080226A4, 0x080474CB)) return;
            continue :blk 51;
        },
        51 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08047564);
            abi.setRegNz(&rt.r[1], 0xB8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080474D7)) return;
            continue :blk 52;
        },
        52 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047568);
            rt.r[1] = abi.read32(0x0804756C);
            if (!hw.syncDisplayRegCall(0x080474DF)) return;
            continue :blk 53;
        },
        53 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047570);
            rt.r[1] = abi.read32(0x08047574);
            if (!hw.syncDisplayRegCall(0x080474E7)) return;
            continue :blk 54;
        },
        54 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080474EB)) return;
            continue :blk 55;
        },
        55 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x080474EF)) return;
            continue :blk 56;
        },
        56 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x080474F3)) return;
            continue :blk 57;
        },
        57 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011834, 0x080474F7)) return;
            continue :blk 58;
        },
        58 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_1.func_0804723C, 0x080474FB)) return;
            continue :blk 59;
        },
        59 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xCE);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x08047501)) return;
            continue :blk 60;
        },
        60 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08047B64() callconv(.c) void {
    if (!abi.enter(0x08047B64)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08047B73)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08047C34);
            if (!abi.call(state.legacy_wrap.func_08038260, 0x08047B79)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08047C38);
            if (!abi.call(state.loop.setVBlankCallback, 0x08047B7F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08047C3C);
            if (!abi.call(low_peel_14.func_08010D00, 0x08047B85)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(36);
            rt.r[5] = abi.read32(0x08047C40);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x22, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x24, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x26, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x28, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x63, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x61, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x62, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.write16(rt.r[0] +% 0x2A, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x64, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.legacy_wrap.func_080199A0, 0x08047BC9)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(map.legacy_wrap.func_080204B4, 0x08047BCD)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08047C44);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047BD9)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(25);
            rt.r[2] = abi.read32(0x08047C48);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08047C4C);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08047C50);
            abi.setRegNz(&rt.r[1], 0x14);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[1] = abi.read32(0x08047C54);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x08047C07)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047C58);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x08047C5C);
            rt.r[3] = abi.read32(0x08047C60);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08047C64);
            abi.setRegNz(&rt.r[2], 0xEC);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.write16(rt.r[1] +% 0x2A, @truncate(rt.r[0]));
            continue :blk 11;
        },
        10 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 9;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011910, 0x08047C81)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08047E24);
            rt.r[3] = abi.read32(0x08047E28);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08047E2C);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.write16(rt.r[2] +% 0x2A, @truncate(rt.r[0]));
            continue :blk 11;
        },
        13 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08047E30);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x08047E34);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08047C8F)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011968, 0x08047C93)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x08047C97)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(14);
            rt.r[6] = abi.read32(0x08047E38);
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0x6);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x08047CAF)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(10);
            rt.r[3] = abi.read32(rt.r[6] +% 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x08047CBF)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(10);
            rt.r[3] = abi.read32(rt.r[6] +% 0x8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x08047CCF)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(10);
            rt.r[3] = abi.read32(rt.r[6] +% 0xC);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0xC);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x08047CDF)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(10);
            rt.r[3] = abi.read32(rt.r[6] +% 0x10);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0xE);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x08047CEF)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x08047E3C);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[5] = abi.read32(rt.r[0] +% 0x58);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            continue :blk 24;
        },
        23 => {
            abi.fetches(14);
            rt.r[5] = abi.read32(0x08047E3C);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x41, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            if (!abi.call(low_peel_3.func_080110DC, 0x08047D39)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x41, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_08047FCC, 0x08047D3D)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 29;
        },
        28 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x08047E3C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(low_peel_8.func_08048084, 0x08047D95)) return;
            continue :blk 30;
        },
        29 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            continue :blk 31;
        },
        30 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08046E24, 0x08047D9F)) return;
            continue :blk 32;
        },
        31 => {
            abi.fetches(22);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2C, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x41, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5F, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047E40);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(low_peel_3.func_080131E0, 0x08047DA7)) return;
            continue :blk 34;
        },
        33 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 28;
        },
        34 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047E44);
            rt.r[1] = abi.read32(0x08047E48);
            if (!dma.copyVramCheckedCall(0x08047DAF)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047E4C);
            rt.r[1] = abi.read32(0x08047E50);
            if (!dma.copyVramCheckedCall(0x08047DB7)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08047E54);
            abi.setRegNz(&rt.r[1], 0xB8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047DC5)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047DD1)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08047E58);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047DDF)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x88);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047DEB)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047DF7)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047E03)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xA8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08047E0F)) return;
            continue :blk 43;
        },
        43 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047E5C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        44 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        45 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x08047E60);
            continue :blk 47;
        },
        46 => {
            abi.fetches(3);
            rt.r[6] = abi.read32(0x08047F54);
            continue :blk 47;
        },
        47 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08047F58);
            rt.r[5] = abi.read32(0x08047F5C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[0] = abi.read32(0x08047F60);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x08047E83)) return;
            continue :blk 48;
        },
        48 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        49 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[0] = abi.read32(0x08047F60);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = abi.read32(0x08047F64);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x08047EA9)) return;
            continue :blk 51;
        },
        50 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08047F68);
            rt.r[5] = abi.read32(0x08047F5C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[4] = abi.read32(0x08047F60);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x08047EDB)) return;
            continue :blk 52;
        },
        51 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 49;
            }
            continue :blk 50;
        },
        52 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08047F6C);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x5);
            abi.setRegNz(&rt.r[3], 0x5);
            if (!hw.copyTileRectCall(0x08047EE9)) return;
            continue :blk 53;
        },
        53 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08047EED)) return;
            continue :blk 54;
        },
        54 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x08047EF1)) return;
            continue :blk 55;
        },
        55 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011834, 0x08047EF5)) return;
            continue :blk 56;
        },
        56 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x26);
            abi.setRegNz(&rt.r[2], 0x6);
            if (!abi.call(ui.legacy_wrap_2.func_080422EC, 0x08047EFF)) return;
            continue :blk 57;
        },
        57 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047F70);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(low_peel_3.func_080131E0, 0x08047F07)) return;
            continue :blk 58;
        },
        58 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 59;
        },
        59 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[1], 0x8C);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(ui.legacy_wrap_2.func_08047AB0, 0x08047F21)) return;
            continue :blk 60;
        },
        60 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x86);
            abi.setRegNz(&rt.r[1], 0x8C);
            abi.setRegNz(&rt.r[2], 0x8);
            abi.setRegNz(&rt.r[3], 0x2);
            if (!abi.call(ui.legacy_wrap_2.func_08047AB0, 0x08047F31)) return;
            continue :blk 61;
        },
        61 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xA8);
            abi.setRegNz(&rt.r[1], 0x8C);
            abi.setRegNz(&rt.r[2], 0x10);
            abi.setRegNz(&rt.r[3], 0x3);
            if (!abi.call(ui.legacy_wrap_2.func_08047AB0, 0x08047F41)) return;
            continue :blk 62;
        },
        62 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xCE);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x08047F47)) return;
            continue :blk 63;
        },
        63 => {
            abi.fetches(8);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804810C() callconv(.c) void {
    if (!abi.enter(0x0804810C)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[4] = abi.read32(0x08048144);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(low_peel_5.func_080478EC, 0x08048129)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x63, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08048164);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(rt.r[1] +% 0x58);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            if (!abi.call(low_peel_3.func_080110DC, 0x08048161)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(3);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[6]));
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 13;
        },
        9 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080481BC);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            continue :blk 9;
        },
        11 => {
            abi.fetches(3);
            continue :blk 9;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08048198);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 17;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(3);
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804819C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08048197)) return;
            continue :blk 22;
        },
        17 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            continue :blk 13;
        },
        18 => {
            abi.fetches(3);
            continue :blk 16;
        },
        19 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080482D0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        22 => {
            abi.fetches(3);
            continue :blk 29;
        },
        23 => {
            abi.fetches(3);
            continue :blk 29;
        },
        24 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(low_peel_2.func_08047FB4, 0x080482C1)) return;
            continue :blk 30;
        },
        25 => {
            abi.fetches(3);
            continue :blk 31;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x24, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        27 => {
            abi.fetches(3);
            continue :blk 31;
        },
        28 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080481D8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x5);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            continue :blk 34;
        },
        29 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(low_peel_8.func_08048084, 0x080482C7)) return;
            continue :blk 35;
        },
        31 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 37;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x24, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        33 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x65, 0x08048273)) return;
            continue :blk 40;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(low_peel_12.func_08048000, 0x080481D7)) return;
            continue :blk 41;
        },
        35 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x080482CD)) return;
            continue :blk 42;
        },
        36 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x0804833C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x30);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        37 => {
            abi.fetches(3);
            continue :blk 29;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x23, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 45;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x25, true);
            if (rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        40 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08048284);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x63, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08048288);
            if (!abi.call(low_peel_6.func_08018400, 0x08048283)) return;
            continue :blk 48;
        },
        41 => {
            abi.fetches(3);
            continue :blk 29;
        },
        42 => {
            abi.fetches(3);
            continue :blk 29;
        },
        43 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08048340);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(low_peel_5.func_080478EC, 0x0804830B)) return;
            continue :blk 49;
        },
        44 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[4] = abi.read32(0x08048400);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        45 => {
            abi.fetches(3);
            continue :blk 52;
        },
        46 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        47 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080482A4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 54;
        },
        48 => {
            abi.fetches(3);
            continue :blk 29;
        },
        49 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x23, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        50 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 58;
            }
            continue :blk 57;
        },
        51 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 59;
        },
        52 => {
            abi.fetches(17);
            rt.r[4] = abi.read32(0x08048240);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x65, true);
            rt.r[0] = abi.read32(0x08048244);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 54;
            }
            continue :blk 61;
        },
        53 => {
            abi.fetches(17);
            rt.r[3] = abi.read32(0x08048268);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x68, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x69, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 29;
        },
        54 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x080482A1)) return;
            continue :blk 62;
        },
        55 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        56 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 64;
        },
        57 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x20);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 66;
            }
            continue :blk 65;
        },
        58 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x20);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        59 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(low_peel_5.func_080478EC, 0x0804843F)) return;
            continue :blk 69;
        },
        60 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 70;
        },
        61 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5D, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 54;
            }
            continue :blk 71;
        },
        62 => {
            abi.fetches(3);
            continue :blk 29;
        },
        63 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 56;
        },
        64 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804833C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 73;
            }
            continue :blk 72;
        },
        65 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 74;
        },
        66 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 74;
        },
        67 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x5);
            continue :blk 74;
        },
        68 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 74;
        },
        69 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if (!rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 75;
        },
        70 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 77;
            }
            continue :blk 76;
        },
        71 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x65, 0x08048229)) return;
            continue :blk 78;
        },
        72 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08048340);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 80;
            }
            continue :blk 79;
        },
        73 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804835C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 82;
            }
            continue :blk 81;
        },
        74 => {
            abi.fetches(4);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[6], 0x1);
            continue :blk 51;
        },
        75 => {
            abi.fetches(3);
            continue :blk 36;
        },
        76 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x24, true);
            if (rt.CPU_Z) {
                continue :blk 77;
            }
            continue :blk 83;
        },
        77 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[5], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 85;
            }
            continue :blk 84;
        },
        78 => {
            abi.fetches(4);
            if (!abi.call(low_peel_8.func_08047F74, 0x0804822D)) return;
            continue :blk 86;
        },
        79 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 87;
        },
        80 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 87;
        },
        81 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xE);
            continue :blk 87;
        },
        82 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 87;
        },
        83 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x25, true);
            if (rt.CPU_Z) {
                continue :blk 77;
            }
            continue :blk 88;
        },
        84 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(null, rt.r[5], 0x24, true);
            if (rt.CPU_Z) {
                continue :blk 85;
            }
            continue :blk 89;
        },
        85 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08048498);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 21);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08048481)) return;
            continue :blk 90;
        },
        86 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(low_peel_8.func_08048084, 0x08048233)) return;
            continue :blk 91;
        },
        87 => {
            abi.fetches(15);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            rt.r[6] = abi.read32(0x080483AC);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(low_peel_5.func_080478EC, 0x0804837D)) return;
            continue :blk 92;
        },
        88 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x23, true);
            if (!rt.CPU_Z) {
                continue :blk 90;
            }
            continue :blk 77;
        },
        89 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x2);
            rt.cpuSub(null, rt.r[5], 0x25, true);
            if (rt.CPU_Z) {
                continue :blk 85;
            }
            continue :blk 93;
        },
        90 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0804849C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.write16(rt.r[1] +% 0x22, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            abi.write16(rt.r[1] +% 0x24, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x67, 0x08048493)) return;
            continue :blk 29;
        },
        91 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 29;
        },
        92 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 94;
        },
        93 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x3);
            continue :blk 85;
        },
        94 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(low_peel_5.func_080478EC, 0x0804839B)) return;
            continue :blk 95;
        },
        95 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if (rt.CPU_Z) {
                continue :blk 97;
            }
            continue :blk 96;
        },
        96 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 99;
            }
            continue :blk 98;
        },
        97 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x5);
            continue :blk 100;
        },
        98 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x23, true);
            if (rt.CPU_Z) {
                continue :blk 102;
            }
            continue :blk 101;
        },
        99 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if (rt.CPU_Z) {
                continue :blk 104;
            }
            continue :blk 103;
        },
        100 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 105;
        },
        101 => {
            abi.fetches(3);
            continue :blk 105;
        },
        102 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xD);
            continue :blk 100;
        },
        103 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (!rt.CPU_Z) {
                continue :blk 105;
            }
            continue :blk 106;
        },
        104 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            continue :blk 100;
        },
        105 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[1] = abi.read32(0x080483FC);
            continue :blk 44;
        },
        106 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 100;
        },
        else => unreachable,
    }
}

pub fn func_0804A4A0() callconv(.c) void {
    if (!abi.enter(0x0804A4A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            rt.r[2] = abi.read32(0x0804A4F8);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = abi.read32(0x0804A4FC);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0804A4F8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2D, true);
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2D, true);
            abi.setRegNz(&rt.r[0], 0x6);
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[12] = rt.r[3];
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0804A55C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0804A560);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x16, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[3] = abi.read32(0x0804A564);
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[4], 0x7F);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[7] = abi.read32(0x0804A568);
            rt.r[6] = abi.read32(0x0804A56C);
            rt.r[10] = rt.r[2];
            continue :blk 8;
        },
        7 => {
            abi.fetches(14);
            rt.r[3] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x0804A70C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 1);
            rt.r[8] = rt.r[0];
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[7] = abi.read32(0x0804A710);
            continue :blk 13;
        },
        10 => {
            abi.fetches(20);
            rt.r[3] = abi.read32(0x0804A70C);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2E, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 1);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[3], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            rt.r[0] +%= rt.r[8];
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[3], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            rt.r[0] +%= rt.r[8];
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2E, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x0804A70C);
            rt.r[7] = abi.read32(0x0804A710);
            continue :blk 21;
        },
        15 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0804A70C);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xD8);
            if (!math.divSigned32Call(0x0804A675)) return;
            continue :blk 22;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[12] = rt.r[3];
            continue :blk 18;
        },
        18 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], rt.r[10], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        19 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 20;
        },
        20 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x30, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 10;
        },
        21 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2E, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(7);
            abi.write16(rt.r[4] +% 0x26, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[6] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[6], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        23 => {
            abi.fetches(3);
            continue :blk 17;
        },
        24 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 25;
        },
        25 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x30, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 15;
        },
        26 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0804A70C);
            rt.r[8] = rt.r[1];
            rt.r[2] = abi.read32(0x0804A714);
            rt.r[10] = rt.r[2];
            continue :blk 28;
        },
        27 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x0804A774);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        28 => {
            abi.fetches(23);
            rt.r[3] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], 0x7F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[4], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[6] << 11);
            rt.r[2] = abi.read32(0x0804A718);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!hw.syncDisplayRegCall(0x0804A6B1)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(14);
            rt.r[4] +%= rt.r[10];
            rt.r[4] = abi.read8(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.r[1] = abi.read32(0x0804A71C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x16, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 21);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804A6C9)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(14);
            rt.r[0] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[3] +% 0x26);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0xB7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        31 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xD8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 32;
        },
        32 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[2], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x18, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[4]);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            abi.write32(rt.r[5] +% 0x0, rt.r[1]);
            rt.r[2] = rt.r[9];
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        34 => {
            abi.fetches(10);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[7], 14));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            continue :blk 37;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        36 => {
            abi.fetches(5);
            rt.r[3] = rt.r[9];
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        37 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[2], true);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        38 => {
            abi.fetches(3);
            continue :blk 37;
        },
        39 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 16);
            if (!abi.call(low_peel_8.func_0804A400, 0x0804A72F)) return;
            continue :blk 42;
        },
        40 => {
            abi.fetches(3);
            continue :blk 37;
        },
        41 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            continue :blk 34;
        },
        42 => {
            abi.fetches(3);
            continue :blk 37;
        },
        else => unreachable,
    }
}

pub fn func_0804A94C() callconv(.c) void {
    if (!abi.enter(0x0804A94C)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[1] = abi.read32(0x0804A974);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0804A978);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0804A9A4 => continue :blk 3,
                0x0804AB2C => continue :blk 4,
                0x0804AB90 => continue :blk 5,
                0x0804AC74 => continue :blk 6,
                0x0804AC9E => continue :blk 7,
                0x0804AD54 => continue :blk 8,
                0x0804AD84 => continue :blk 9,
                0x0804ADBC => continue :blk 10,
                0x0804AE80 => continue :blk 11,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        2 => {
            abi.fetches(3);
            continue :blk 12;
        },
        3 => {
            abi.fetches(12);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x28);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            abi.write16(rt.r[0] +% 0x28, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        4 => {
            abi.fetches(26);
            rt.r[4] = abi.read32(0x0804ABFC);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            rt.r[5] = abi.read32(0x0804AC00);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!abi.call(ui.legacy_wrap_2.func_0804A06C, 0x0804AB5D)) return;
            continue :blk 15;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = abi.read32(0x0804ABFC);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        6 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x0804AD44);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(campaign.legacy_wrap.func_0803E280, 0x0804AC89)) return;
            continue :blk 18;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = abi.read32(0x0804AD44);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        8 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x0804AD78);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0804AD7C);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[1], 0xC);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!abi.call(ui.legacy_wrap_2.func_0804A0F0, 0x0804AD6D)) return;
            continue :blk 21;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x6);
            rt.r[1] = abi.read32(0x0804AE68);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        10 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = abi.read32(0x0804AE74);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[8] = rt.r[3];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        11 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        12 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        13 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0804A9E4);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2C, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        14 => {
            abi.fetches(3);
            continue :blk 12;
        },
        15 => {
            abi.fetches(21);
            rt.r[2] = abi.read32(0x0804AC04);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x7F);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804AC08);
            if (!hw.syncDisplayRegCall(0x0804AB83)) return;
            continue :blk 30;
        },
        16 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x2F);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[5] = abi.read8(rt.r[3] +% rt.r[1]);
            rt.cpuSub(null, rt.r[2], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        17 => {
            abi.fetches(3);
            continue :blk 12;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(func_0804A4A0, 0x0804AC8F)) return;
            continue :blk 33;
        },
        19 => {
            abi.fetches(3);
            rt.r[8] = rt.r[1];
            continue :blk 34;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        21 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804AD80);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 12;
        },
        22 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0804AE6C);
            rt.r[0] = abi.read32(0x0804AE70);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0xA);
            continue :blk 23;
        },
        23 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0xB2);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(low_peel_12.func_080498C4, 0x0804ADB3)) return;
            continue :blk 37;
        },
        24 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            abi.setRegNz(&rt.r[5], 0xC0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.r[12] = rt.r[5];
            rt.r[0] = abi.read32(0x0804AE78);
            rt.r[10] = rt.r[0];
            continue :blk 38;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        26 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read32(rt.r[3] +% 0x0);
            rt.r[12] = rt.r[3];
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        27 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 43;
        },
        28 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[3], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 14));
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x50, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x0, true);
            continue :blk 44;
        },
        29 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 14));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[0], 0x4, true);
            abi.setRegNz(&rt.r[3], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.write32(rt.r[5] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0xD8, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 44;
            }
            continue :blk 45;
        },
        30 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0804AC0C);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        31 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        32 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read32(0x0804AC70);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 48;
        },
        33 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0804AD48);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x6);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        34 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 16);
            if (!abi.call(low_peel_8.func_0804A44C, 0x0804ACB9)) return;
            continue :blk 49;
        },
        35 => {
            abi.fetches(3);
            continue :blk 12;
        },
        36 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0804AD50);
            continue :blk 50;
        },
        37 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804AE74);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x9);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 10;
        },
        38 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 14));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        39 => {
            abi.fetches(3);
            continue :blk 12;
        },
        40 => {
            abi.fetches(4);
            if (!abi.call(campaign.legacy_wrap.func_0803E2F0, 0x0804AE55)) return;
            continue :blk 53;
        },
        41 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 15);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        42 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x3F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        43 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0804AF98);
            continue :blk 50;
        },
        44 => {
            abi.fetches(13);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xB8, true);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        45 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0804AA78);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            continue :blk 44;
        },
        46 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0xBF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 61;
            }
            continue :blk 60;
        },
        47 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xB8, true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xB8, true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 63;
            }
            continue :blk 62;
        },
        48 => {
            abi.fetches(3);
            continue :blk 12;
        },
        49 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[5] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[4], 14));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x38, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.r[5] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 64;
        },
        50 => {
            abi.fetches(4);
            if (!proc.killProcByCallbackCall(0x0804AF7D)) return;
            continue :blk 66;
        },
        51 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x0804AE7C);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        52 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[5], true);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 25;
        },
        53 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(func_0804A4A0, 0x0804AE5B)) return;
            continue :blk 69;
        },
        54 => {
            abi.fetches(3);
            continue :blk 70;
        },
        55 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 71;
        },
        56 => {
            abi.fetches(8);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xBF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 57;
            }
            continue :blk 72;
        },
        57 => {
            abi.fetches(26);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[6], 14));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[1], 1));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x68, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 70;
            }
            continue :blk 55;
        },
        58 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            continue :blk 59;
        },
        59 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[6] >> 16);
            if (!abi.call(low_peel_8.func_0804A400, 0x0804AA33)) return;
            continue :blk 73;
        },
        60 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 61;
        },
        61 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE0, true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xE0, true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 75;
            }
            continue :blk 74;
        },
        62 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xB8);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            continue :blk 76;
        },
        63 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 77;
        },
        64 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 79;
            }
            continue :blk 78;
        },
        65 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[5] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 20;
        },
        66 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_0804A1F0, 0x0804AF81)) return;
            continue :blk 80;
        },
        67 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 68;
        },
        68 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], 0xA0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 12);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], rt.r[12], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 82;
            }
            continue :blk 81;
        },
        69 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804AE74);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 12;
        },
        70 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 71;
        },
        71 => {
            abi.fetches(14);
            rt.r[2] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[6] >> 16);
            if (!abi.call(low_peel_8.func_0804A400, 0x0804AF5B)) return;
            continue :blk 83;
        },
        72 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 57;
        },
        73 => {
            abi.fetches(8);
            rt.r[5] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 84;
            }
            continue :blk 85;
        },
        74 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            continue :blk 76;
        },
        75 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 77;
        },
        76 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[6] >> 16);
            if (!abi.call(low_peel_8.func_0804A400, 0x0804AC49)) return;
            continue :blk 86;
        },
        77 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 76;
        },
        78 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7F, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 79;
            }
            continue :blk 87;
        },
        79 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            rt.r[1] = abi.read32(0x0804AD4C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 89;
            }
            continue :blk 88;
        },
        80 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804AF9C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 12;
        },
        81 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            continue :blk 82;
        },
        82 => {
            abi.fetches(10);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            abi.write32(rt.r[3] +% 0x0, rt.r[1]);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 90;
        },
        83 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 27;
        },
        84 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 92;
            }
            continue :blk 91;
        },
        85 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 94;
            }
            continue :blk 93;
        },
        86 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 95;
        },
        87 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 79;
        },
        88 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            continue :blk 89;
        },
        89 => {
            abi.fetches(12);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 14));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[5] << 23);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 23);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 96;
        },
        90 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 52;
        },
        91 => {
            abi.fetches(3);
            continue :blk 13;
        },
        92 => {
            abi.fetches(3);
            continue :blk 12;
        },
        93 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2C, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 98;
            }
            continue :blk 97;
        },
        94 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = abi.read32(0x0804AB14);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 100;
            }
            continue :blk 99;
        },
        95 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804AC70);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x5);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 32;
        },
        96 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 65;
        },
        97 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 102;
            }
            continue :blk 101;
        },
        98 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            rt.r[2] = abi.read32(0x0804AB10);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 102;
            }
            continue :blk 103;
        },
        99 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 104;
        },
        100 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_0804A1F0, 0x0804AB05)) return;
            continue :blk 105;
        },
        101 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 102;
        },
        102 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x50, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[6] >> 16);
            if (!abi.call(low_peel_8.func_0804A400, 0x0804AAB5)) return;
            continue :blk 106;
        },
        103 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            continue :blk 102;
        },
        104 => {
            abi.fetches(23);
            rt.r[4] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[3], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x68, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 104;
            }
            continue :blk 100;
        },
        105 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804AB14);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 12;
        },
        106 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 93;
            }
            continue :blk 94;
        },
        else => unreachable,
    }
}

pub fn func_0804AFA0() callconv(.c) void {
    if (!abi.enter(0x0804AFA0)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[1] = abi.read32(0x0804B040);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0804B044);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xB);
            rt.r[5] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 5;
        },
        3 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(0x0804B048);
            rt.r[4] = abi.read32(0x0804B04C);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x16, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            rt.r[5] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804B24C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0804B050);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(3);
            continue :blk 14;
        },
        9 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2F, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 1);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            if (!math.modSigned32Call(0x0804B0B9)) return;
            continue :blk 15;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(func_0804A94C, 0x0804B241)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(17);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x7F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0804B06D)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(low_peel_12.func_0804A27C, 0x0804B231)) return;
            continue :blk 5;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804B054);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write16(rt.r[0] +% 0x18, @truncate(rt.r[1]));
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x71, 0x0804B01D)) return;
            continue :blk 21;
        },
        18 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        19 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2F, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 1);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            if (!math.modSigned32Call(0x0804B0E1)) return;
            continue :blk 24;
        },
        20 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2F, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 1);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            if (!math.modSigned32Call(0x0804B179)) return;
            continue :blk 25;
        },
        21 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(campaign.legacy_wrap.func_0803E244, 0x0804B02F)) return;
            continue :blk 26;
        },
        22 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x7);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 11;
        },
        23 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2A, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 27;
        },
        24 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804B12C);
            rt.r[9] = rt.r[1];
            rt.r[1] = abi.read32(0x0804B130);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[7], rt.r[7] << 24);
            rt.r[12] = rt.r[7];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804B1C4);
            rt.r[9] = rt.r[1];
            rt.r[1] = abi.read32(0x0804B1C8);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[7], rt.r[7] << 24);
            rt.r[12] = rt.r[7];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        26 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        27 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_080124D4, 0x0804B08B)) return;
            continue :blk 34;
        },
        28 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0804B134);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            continue :blk 35;
        },
        29 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        30 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0804B1CC);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            continue :blk 38;
        },
        31 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        32 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0804B058);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 27;
        },
        33 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 11;
        },
        34 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804B094);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804B093)) return;
            continue :blk 41;
        },
        35 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        36 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 37;
        },
        37 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 44;
        },
        38 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        39 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 47;
        },
        40 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 47;
        },
        41 => {
            abi.fetches(3);
            continue :blk 11;
        },
        42 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 48;
        },
        43 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 29;
        },
        44 => {
            abi.fetches(23);
            rt.r[0] = rt.r[8];
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] +%= rt.r[9];
            rt.r[1] = abi.read32(0x0804B228);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x26);
            abi.write16(rt.r[1] +% 0x28, @truncate(rt.r[0]));
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[5] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            if (!abi.call(ui.legacy_wrap_2.func_0804A20C, 0x0804B221)) return;
            continue :blk 49;
        },
        45 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2E, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 50;
        },
        46 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 31;
        },
        47 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 44;
        },
        48 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 29;
        },
        49 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x0804B227)) return;
            continue :blk 51;
        },
        50 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 31;
        },
        51 => {
            abi.fetches(3);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_0804B924() callconv(.c) void {
    if (!abi.enter(0x0804B924)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[10] = rt.r[0];
            if (!unit.records.lookupUnitRecordCall(0x0804B939)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xCD);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x0804B93F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0804BA44);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[10];
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x26, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0804BA48);
            rt.r[2] = abi.read32(0x0804BA4C);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0804BA50);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(0x0804BA54);
            if (!abi.call(low_peel_14.func_08010D00, 0x0804B961)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.legacy_wrap.func_080199A0, 0x0804B967)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xE1);
            abi.setRegNz(&rt.r[1], 0xD);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(ui.legacy_wrap_2.func_08049870, 0x0804B971)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xE1);
            if (!abi.call(low_peel_8.func_0804912C, 0x0804B977)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(25);
            rt.r[2] = abi.read32(0x0804BA58);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0804BA5C);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0804BA60);
            rt.r[2] = rt.r[10];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x0804BA64);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(0x0804BA68);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x0804BA6C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0804BA70);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            if (!abi.call(low_peel_3.func_08011910, 0x0804B9A5)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_0801193C, 0x0804B9A9)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011968, 0x0804B9AD)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x0804B9B1)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804BA74);
            rt.r[1] = abi.read32(0x0804BA78);
            if (!dma.copyVramCheckedCall(0x0804B9B9)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xDC);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(ui.legacy_wrap_2.func_0804B72C, 0x0804B9C1)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804BA7C);
            rt.r[1] = abi.read32(0x0804BA80);
            if (!hw.syncDisplayRegCall(0x0804B9C9)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x0804BA84);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x1);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read32(0x0804BC44);
            rt.r[8] = rt.r[0];
            rt.r[7] = abi.read32(0x0804BC48);
            continue :blk 16;
        },
        15 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0804BA88);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(0x0804BC4C);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x0804BAC3)) return;
            continue :blk 19;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[2] << 24);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            continue :blk 20;
        },
        18 => {
            abi.fetches(5);
            rt.r[2] = rt.r[10];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0804BC50);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        20 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        21 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804BA8C);
            rt.r[1] = abi.read32(0x0804BA90);
            if (!hw.syncDisplayRegCall(0x0804BA39)) return;
            continue :blk 27;
        },
        22 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804BC3C);
            rt.r[1] = abi.read32(0x0804BC40);
            if (!hw.syncDisplayRegCall(0x0804BAA5)) return;
            continue :blk 14;
        },
        23 => {
            abi.fetches(9);
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(0x0804BC54);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x11);
            if (!hw.copyTileRectCall(0x0804BAE1)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[10] = rt.r[1];
            continue :blk 26;
        },
        26 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 17);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804BA94);
            rt.r[1] = abi.read32(0x0804BA98);
            if (!hw.syncDisplayRegCall(0x0804BA41)) return;
            continue :blk 30;
        },
        28 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x0804BC44);
            rt.r[1] = abi.read32(0x0804BC58);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!dma.copyAutoAbiCall(0x0804BAFB)) return;
            continue :blk 31;
        },
        29 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 18;
        },
        30 => {
            abi.fetches(3);
            continue :blk 14;
        },
        31 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0804BC5C);
            rt.r[6] = abi.read32(0x0804BC48);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x0804BB0B)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(9);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x1);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0804BC60);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x11);
            if (!hw.copyTileRectCall(0x0804BB27)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804BC64);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804BB31)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = rt.r[9];
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(4);
            rt.r[7] = abi.read32(0x0804BC68);
            rt.r[8] = rt.r[4];
            continue :blk 38;
        },
        37 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[3] = abi.read32(0x0804BC50);
            rt.r[0] = abi.read8(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        38 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[1] = rt.r[10];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        39 => {
            abi.fetches(6);
            rt.r[7] = abi.read32(0x0804BC68);
            rt.r[9] = rt.r[1];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4, true);
            rt.r[8] = rt.r[3];
            continue :blk 43;
        },
        40 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xD0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(clusters_low.func_08041F54, 0x0804BC0D)) return;
            continue :blk 44;
        },
        41 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 42;
        },
        42 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] *% rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1D);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(co.func_0801BEBC, 0x0804BB65)) return;
            continue :blk 45;
        },
        43 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[4], rt.r[6] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            abi.setRegNz(&rt.r[1], rt.r[4] << 20);
            abi.setRegNz(&rt.r[2], 0x90);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            if (!abi.call(co.func_0801BF00, 0x0804BBDD)) return;
            continue :blk 46;
        },
        44 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08043C64, 0x0804BC15)) return;
            continue :blk 47;
        },
        45 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[4], rt.r[6] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            abi.setRegNz(&rt.r[1], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.r[2] = abi.read32(0x0804BC6C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!dma.copyVramCheckedCall(0x0804BB77)) return;
            continue :blk 48;
        },
        46 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1D);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x6, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            if (!abi.call(co.func_0801BF2C, 0x0804BBED)) return;
            continue :blk 49;
        },
        47 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804BC70);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(low_peel_3.func_080131E0, 0x0804BC1D)) return;
            continue :blk 50;
        },
        48 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1D);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            if (!abi.call(co.func_0801BF2C, 0x0804BB87)) return;
            continue :blk 51;
        },
        49 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[6], rt.r[4] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 24));
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 52;
        },
        50 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804BC21)) return;
            continue :blk 53;
        },
        51 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[6], rt.r[4] >> 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 54;
        },
        52 => {
            abi.fetches(8);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 24));
            rt.cpuSub(null, rt.r[0], rt.r[9], true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 40;
        },
        53 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x0804BC25)) return;
            continue :blk 55;
        },
        54 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0804BC50);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[8], true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        55 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x0804BC29)) return;
            continue :blk 56;
        },
        56 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011834, 0x0804BC2D)) return;
            continue :blk 57;
        },
        57 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804BD94() callconv(.c) void {
    if (!abi.enter(0x0804BD94)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[1] = abi.read32(0x0804BDB8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0804BDBC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0804BDF8 => continue :blk 3,
                0x0804BE14 => continue :blk 4,
                0x0804BEFC => continue :blk 5,
                0x0804C066 => continue :blk 6,
                0x0804C084 => continue :blk 7,
                0x0804C090 => continue :blk 8,
                0x0804C09E => continue :blk 9,
                0x0804C0C8 => continue :blk 10,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        2 => {
            abi.fetches(3);
            continue :blk 11;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804BE08);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        4 => {
            abi.fetches(13);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1E);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 24);
            rt.r[0] = abi.read32(0x0804BE34);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x8);
            rt.r[0] = abi.read32(0x0804C000);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804C078);
            rt.r[0] = abi.read16(rt.r[0] +% 0xA);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(low_peel_8.func_0804BCAC, 0x0804C089)) return;
            continue :blk 20;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3C);
            if (!abi.call(low_peel_2.func_0804BC8C, 0x0804C097)) return;
            continue :blk 21;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(low_peel_8.func_0804BD24, 0x0804C0A3)) return;
            continue :blk 22;
        },
        10 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804C0F0);
            if (!proc.allocProcSlotCall(0x0804C0CF)) return;
            continue :blk 23;
        },
        11 => {
            abi.fetches(9);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(6);
            rt.r[4] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x6);
            continue :blk 24;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 24;
        },
        14 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0804BE38);
            rt.r[2] = abi.read32(0x0804BE3C);
            rt.r[8] = rt.r[2];
            rt.r[7] = abi.read32(0x0804BE40);
            continue :blk 25;
        },
        15 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0804BEE8);
            rt.r[0] = abi.read32(0x0804BEEC);
            rt.r[8] = rt.r[0];
            rt.r[7] = abi.read32(0x0804BEF0);
            continue :blk 25;
        },
        16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0xA);
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.getMapWorkspaceMetaPtr, 0x0804BF0F)) return;
            continue :blk 26;
        },
        18 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804C07C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804C077)) return;
            continue :blk 27;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(low_peel_2.func_0804BC74, 0x0804C085)) return;
            continue :blk 7;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 28;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 29;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 30;
        },
        23 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 31;
        },
        24 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            continue :blk 4;
        },
        25 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x0804BEF4);
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x1, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[6] = abi.read32(0x0804BEF8);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x7);
            if (!hw.copyTileRectCall(0x0804BE69)) return;
            continue :blk 32;
        },
        26 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[7] = abi.read32(0x0804C004);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x0804C008);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[6], 0x80);
            abi.setRegNz(&rt.r[6], rt.r[6] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804BF31)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(3);
            continue :blk 11;
        },
        28 => {
            abi.fetches(3);
            continue :blk 34;
        },
        29 => {
            abi.fetches(3);
            continue :blk 34;
        },
        30 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804C0C0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804C0F4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804C0E3)) return;
            continue :blk 11;
        },
        32 => {
            abi.fetches(16);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x11, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x7);
            if (!hw.copyTileRectCall(0x0804BE85)) return;
            continue :blk 37;
        },
        33 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x0804C00C);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804BF4B)) return;
            continue :blk 38;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(low_peel_2.func_0804BC74, 0x0804BEE7)) return;
            continue :blk 39;
        },
        35 => {
            abi.fetches(3);
            continue :blk 34;
        },
        36 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804C0C4);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(low_peel_3.func_080131E0, 0x0804C0BF)) return;
            continue :blk 40;
        },
        37 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        38 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[0] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        39 => {
            abi.fetches(3);
            continue :blk 11;
        },
        40 => {
            abi.fetches(3);
            continue :blk 34;
        },
        41 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            rt.r[5] = rt.r[9];
            continue :blk 45;
        },
        42 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x0804BEE3)) return;
            continue :blk 34;
        },
        43 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x0804C010);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x0804BF71)) return;
            continue :blk 46;
        },
        44 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804C01C);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(low_peel_3.func_080131E0, 0x0804BFCF)) return;
            continue :blk 47;
        },
        45 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x9, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0x7);
            if (!hw.copyTileRectCall(0x0804BEB3)) return;
            continue :blk 48;
        },
        46 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0x0);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804BF89)) return;
            continue :blk 49;
        },
        47 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804BFD3)) return;
            continue :blk 50;
        },
        48 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x9, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0x7);
            if (!hw.copyTileRectCall(0x0804BECD)) return;
            continue :blk 51;
        },
        49 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x0804C014);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimCall(0x0804BFA7)) return;
            continue :blk 52;
        },
        50 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x0804C004);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x0804C020);
            rt.r[3] = abi.read32(0x0804C018);
            rt.r[1] = abi.read8(rt.r[1] +% 0x14);
            rt.r[4] = abi.read8(rt.r[3] +% 0xA);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3D, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        51 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 45;
            }
            continue :blk 42;
        },
        52 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0804C018);
            rt.r[2] = abi.read16(rt.r[1] +% 0xC);
            rt.cpuSub(null, rt.r[2], 0x5, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 44;
            }
            continue :blk 55;
        },
        53 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[3] +% 0xA);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 56;
        },
        54 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804C058);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3D, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.r[9] = rt.r[0];
            continue :blk 57;
        },
        55 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read16(rt.r[1] +% 0xC);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[8];
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804BFC7)) return;
            continue :blk 44;
        },
        56 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[9] = rt.r[2];
            continue :blk 57;
        },
        57 => {
            abi.fetches(8);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        58 => {
            abi.fetches(3);
            continue :blk 34;
        },
        59 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x6);
            if (!abi.call(campaign.save_flags.func_0803F064, 0x0804C045)) return;
            continue :blk 60;
        },
        60 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 61;
        },
        61 => {
            abi.fetches(8);
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 34;
        },
        62 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(campaign.legacy_wrap.func_0803EFA0, 0x0804C065)) return;
            continue :blk 63;
        },
        63 => {
            abi.fetches(3);
            continue :blk 34;
        },
        else => unreachable,
    }
}

pub fn func_0804D240() callconv(.c) void {
    if (!abi.enter(0x0804D240)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0xC;
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0804D294);
            rt.r[0] = rt.r[13] +% 0x8;
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(low_peel_5.func_0807A8A0, 0x0804D251)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0804D298);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x0804D29C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read32(0x0804D2A4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_0804CCE0, 0x0804D263)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0804D2A8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0804D2DC => continue :blk 8,
                0x0804D398 => continue :blk 9,
                0x0804D3E8 => continue :blk 10,
                0x0804D4AC => continue :blk 11,
                0x0804D538 => continue :blk 12,
                0x0804D54C => continue :blk 13,
                0x0804D600 => continue :blk 14,
                0x0804D6F0 => continue :blk 15,
                0x0804D728 => continue :blk 16,
                0x0804D74C => continue :blk 17,
                0x0804D778 => continue :blk 18,
                0x0804D7E0 => continue :blk 19,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        7 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0804D840);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0804D844);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D300);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x0804D304);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_0804CCE0, 0x0804D39D)) return;
            continue :blk 26;
        },
        10 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D404);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_0801833C, 0x0804D4B1)) return;
            continue :blk 29;
        },
        12 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6B, 0x0804D53F)) return;
            continue :blk 30;
        },
        13 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804D5E8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[7], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_0804CC98, 0x0804D605)) return;
            continue :blk 33;
        },
        15 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D71C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_0804CC98, 0x0804D72D)) return;
            continue :blk 36;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_0804CCE0, 0x0804D751)) return;
            continue :blk 37;
        },
        18 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x0804D7C4);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read32(0x0804D7C8);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.r[5] = abi.read32(0x0804D7CC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        19 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D800);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804D804);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        20 => {
            abi.fetches(3);
            continue :blk 23;
        },
        21 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804D2A0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(ui.legacy_wrap_1.func_0804C680, 0x0804D273)) return;
            continue :blk 42;
        },
        22 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[4] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 20);
            abi.setRegNz(&rt.r[5], 0xA4);
            abi.setRegNz(&rt.r[5], rt.r[5] << 14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(low_peel_12.func_0804C714, 0x0804D839)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        24 => {
            abi.fetches(4);
            if (!abi.call(low_peel_12.func_0804CD1C, 0x0804D2EF)) return;
            continue :blk 43;
        },
        25 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D34C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        26 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        27 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_0804C69C, 0x0804D3FB)) return;
            continue :blk 48;
        },
        28 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_0801833C, 0x0804D415)) return;
            continue :blk 49;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        30 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D5E0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0804D5E4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 13;
        },
        31 => {
            abi.fetches(3);
            continue :blk 7;
        },
        32 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(0x0804D5E0);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read32(0x0804D5EC);
            rt.r[6] = abi.read32(0x0804D5F0);
            rt.r[4] = abi.read16(rt.r[3] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[6], true);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0804D5F4);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        33 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_0804C69C, 0x0804D703)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_0801833C, 0x0804D707)) return;
            continue :blk 56;
        },
        36 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 57;
        },
        37 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 58;
        },
        38 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_0804CCE0, 0x0804D791)) return;
            continue :blk 59;
        },
        39 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[6] = abi.read32(0x0804D7DC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], 0xB);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        40 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804D808);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(low_peel_3.func_080131E0, 0x0804D7F7)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804D80C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804D7FF)) return;
            continue :blk 60;
        },
        42 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x0804D2A4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0xB);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 2;
        },
        43 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D308);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 61;
        },
        44 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_0804C69C, 0x0804D31F)) return;
            continue :blk 45;
        },
        45 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_0801833C, 0x0804D323)) return;
            continue :blk 63;
        },
        46 => {
            abi.fetches(3);
            continue :blk 7;
        },
        47 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x0804D3D4);
            rt.r[1] = abi.read32(0x0804D3D8);
            rt.r[4] = abi.read32(0x0804D3DC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x14, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(ui.legacy_wrap_1.func_0804C680, 0x0804D3C3)) return;
            continue :blk 64;
        },
        48 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804D408);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804D40C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 65;
        },
        49 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        50 => {
            abi.fetches(3);
            continue :blk 7;
        },
        51 => {
            abi.fetches(28);
            rt.r[5] = abi.read32(0x0804D520);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read32(0x0804D524);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x2D);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read32(0x0804D528);
            rt.r[4] = abi.read32(0x0804D52C);
            rt.r[6] = abi.read16(rt.r[3] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[4], true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[3] +% 0x28);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x2C, rt.r[1]);
            rt.r[3] = abi.read16(rt.r[3] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(ui.legacy_wrap_1.func_0803EE30, 0x0804D4ED)) return;
            continue :blk 68;
        },
        52 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x2);
            continue :blk 53;
        },
        53 => {
            abi.fetches(12);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(rt.r[3] +% 0x28);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[3] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x2C);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 70;
            }
            continue :blk 69;
        },
        54 => {
            abi.fetches(3);
            continue :blk 7;
        },
        55 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0804D624);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0804D628);
            rt.cpuAdd(&rt.r[4], rt.r[2], rt.r[3], true);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 72;
            }
            continue :blk 71;
        },
        56 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 74;
            }
            continue :blk 73;
        },
        57 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_0804D1F4, 0x0804D739)) return;
            continue :blk 75;
        },
        58 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804D76C);
            if (!abi.call(ui.legacy_wrap_1.func_0804C680, 0x0804D75F)) return;
            continue :blk 76;
        },
        59 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 77;
        },
        60 => {
            abi.fetches(3);
            continue :blk 23;
        },
        61 => {
            abi.fetches(3);
            continue :blk 78;
        },
        62 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 80;
            }
            continue :blk 79;
        },
        63 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 78;
            }
            continue :blk 81;
        },
        64 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804D3E0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(low_peel_3.func_080131E0, 0x0804D3CB)) return;
            continue :blk 82;
        },
        65 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        66 => {
            abi.fetches(3);
            continue :blk 7;
        },
        67 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x0804D440);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x0804D444);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0804D448);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 84;
            }
            continue :blk 83;
        },
        68 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[0] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[2] = abi.read32(0x0804D530);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(ui.legacy_wrap_2.func_0804C7C0, 0x0804D50F)) return;
            continue :blk 85;
        },
        69 => {
            abi.fetches(13);
            abi.write32(rt.r[3] +% 0x28, rt.r[1]);
            rt.r[3] = abi.read16(rt.r[3] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[6], true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(low_peel_1.func_08016990, 0x0804D5A9)) return;
            continue :blk 86;
        },
        70 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read32(0x0804D5FC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            if (!hw.markDisplayDirtyCall(0x0804D5DD)) return;
            continue :blk 87;
        },
        71 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        72 => {
            abi.fetches(8);
            rt.r[3] = abi.read16(rt.r[2] +% 0x1E);
            rt.r[4] = abi.read32(0x0804D6AC);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 89;
            }
            continue :blk 88;
        },
        73 => {
            abi.fetches(3);
            continue :blk 7;
        },
        74 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804D720);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(0x0804D724);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            continue :blk 65;
        },
        75 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804D744);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804D748);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 7;
        },
        76 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804D770);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0804D774);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 7;
        },
        77 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x0804D7D0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[2] = abi.read32(0x0804D7D4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0804D7D8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(ui.legacy_wrap_1.func_0804C680, 0x0804D7B9)) return;
            continue :blk 39;
        },
        78 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 62;
        },
        79 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x0804D350);
            abi.setRegNz(&rt.r[0], 0x21);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0804D354);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(0x0804D358);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        80 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D388);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804D38C);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 91;
            }
            continue :blk 90;
        },
        81 => {
            abi.fetches(3);
            continue :blk 7;
        },
        82 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[6] = abi.read32(0x0804D3E4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            continue :blk 92;
        },
        83 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804D44C);
            if (!abi.call(ui.legacy_wrap_1.func_0804C680, 0x0804D437)) return;
            continue :blk 93;
        },
        84 => {
            abi.fetches(17);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x0804D484);
            rt.r[1] = abi.read32(0x0804D488);
            rt.r[5] = abi.read16(rt.r[3] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[3] +% 0x28);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 95;
            }
            continue :blk 94;
        },
        85 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804D513)) return;
            continue :blk 96;
        },
        86 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0804D5F8);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x7);
            abi.setRegNz(&rt.r[2], 0xF);
            abi.setRegNz(&rt.r[3], 0x17);
            if (!hw.fillTileRectCall(0x0804D5BF)) return;
            continue :blk 97;
        },
        87 => {
            abi.fetches(3);
            continue :blk 7;
        },
        88 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            continue :blk 98;
        },
        89 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0804D6E8);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x0804D6E4);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 100;
            }
            continue :blk 99;
        },
        90 => {
            abi.fetches(3);
            continue :blk 23;
        },
        91 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804D390);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 102;
            }
            continue :blk 101;
        },
        92 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        93 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read32(0x0804D450);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            continue :blk 103;
        },
        94 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804D48C);
            if (!abi.call(ui.legacy_wrap_1.func_0804C680, 0x0804D479)) return;
            continue :blk 104;
        },
        95 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804D4A4);
            if (!abi.call(ui.legacy_wrap_1.func_0804C680, 0x0804D49B)) return;
            continue :blk 105;
        },
        96 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(0x0804D534);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 92;
        },
        97 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6C, 0x0804D5C5)) return;
            continue :blk 106;
        },
        98 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0804D6B0);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 107;
            }
            continue :blk 108;
        },
        99 => {
            abi.fetches(3);
            continue :blk 22;
        },
        100 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(0x0804D6EC);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        101 => {
            abi.fetches(3);
            continue :blk 7;
        },
        102 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x0804D394);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        103 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x7);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        104 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x0804D490);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 103;
        },
        105 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x0804D4A8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 92;
        },
        106 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(0x0804D5E4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 70;
        },
        107 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[4] = abi.read32(0x0804D6E4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 98;
            }
            continue :blk 89;
        },
        108 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 110;
            }
            continue :blk 109;
        },
        109 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[4] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 110;
            }
            continue :blk 111;
        },
        110 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[2] = abi.read32(0x0804D6AC);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x1E);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 113;
            }
            continue :blk 112;
        },
        111 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[2] +% 0x20, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x1E);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 112;
            }
            continue :blk 114;
        },
        112 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 113;
        },
        113 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(low_peel_12.func_0804C8CC, 0x0804D69D)) return;
            continue :blk 115;
        },
        114 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 110;
        },
        115 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read32(0x0804D6B4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 89;
        },
        else => unreachable,
    }
}

pub fn func_0804DCA8() callconv(.c) void {
    if (!abi.enter(0x0804DCA8)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], 0x44);
            if (!abi.call(sprite_anim.func_08012A14, 0x0804DCB3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804DD1C);
            if (!abi.call(low_peel_14.func_08010D00, 0x0804DCB9)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x0804DCBF)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(0x0804DD20);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x2C, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x2E, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x49, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x78, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            if (!abi.call(low_peel_3.func_08011910, 0x0804DCE1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_0801193C, 0x0804DCE5)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011968, 0x0804DCE9)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x0804DCED)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804DD24);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[6] = abi.read32(0x0804DD28);
            continue :blk 8;
        },
        8 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5A, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 8;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_0804F1F8, 0x0804DD31)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(low_peel_8.func_0804DB60, 0x0804DD35)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(23);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(0x0804DDE4);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 14;
        },
        14 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            rt.r[3] = abi.read8(rt.r[1] +% 0x2);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4F, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            if (!abi.call(low_peel_8.func_0804DAE0, 0x0804DD95)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(low_peel_2.func_0804DA58, 0x0804DD99)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4B, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(low_peel_2.func_0804DA48, 0x0804DDA9)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0804DDE8);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804DDB1)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(low_peel_2.func_0804DA48, 0x0804DDBB)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0804DDEC);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804DDC3)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(low_peel_2.func_0804DA48, 0x0804DDCD)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0804DDF0);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804DDD5)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x3);
            abi.setRegNz(&rt.r[4], 0x5);
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[4], 0x4);
            continue :blk 27;
        },
        27 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x28);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!abi.call(low_peel_12.func_080498C4, 0x0804DE03)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0804DEE0);
            rt.r[1] = abi.read32(0x0804DEE4);
            rt.r[2] = abi.read32(0x0804DEE8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x0804DE13)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804DEEC);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DE1D)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = abi.read32(0x0804DEF0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        31 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[6] = abi.read32(0x0804DEF4);
            continue :blk 33;
        },
        32 => {
            abi.fetches(12);
            rt.r[6] = abi.read32(0x0804DF00);
            rt.r[1] = abi.read8(rt.r[6] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.r[5] = abi.read32(0x0804DF04);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804DF08);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            if (!dma.copyAutoAbiCall(0x0804DE93)) return;
            continue :blk 34;
        },
        33 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4D, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(co.func_0801BEE4, 0x0804DE3B)) return;
            continue :blk 35;
        },
        34 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804DF0C);
            abi.setRegNz(&rt.r[1], 0xD8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DE9F)) return;
            continue :blk 36;
        },
        35 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[4] << 5);
            abi.setRegNz(&rt.r[2], 0xA8);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DE49)) return;
            continue :blk 37;
        },
        36 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0804DEF0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7D);
            if (!abi.call(co.func_0801BF00, 0x0804DEAD)) return;
            continue :blk 38;
        },
        37 => {
            abi.fetches(21);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4D, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0xB);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[1] = abi.read32(0x0804DEF8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 8);
            rt.r[2] = abi.read32(0x0804DEFC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.copyAutoAbiCall(0x0804DE6F)) return;
            continue :blk 39;
        },
        38 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0804DF10);
            rt.r[0] = abi.read32(0x0804DF14);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 5);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        39 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        40 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(low_peel_2.func_0804DA48, 0x0804DECB)) return;
            continue :blk 42;
        },
        41 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[6] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804E010);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804DF2B)) return;
            continue :blk 43;
        },
        42 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0804DF18);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804DED3)) return;
            continue :blk 44;
        },
        43 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804E014);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DF37)) return;
            continue :blk 45;
        },
        44 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!abi.call(co.func_0801BF2C, 0x0804DEDF)) return;
            continue :blk 46;
        },
        45 => {
            abi.fetches(10);
            rt.r[6] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804E018);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.copyAutoAbiCall(0x0804DF47)) return;
            continue :blk 47;
        },
        46 => {
            abi.fetches(3);
            continue :blk 48;
        },
        47 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804E01C);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DF53)) return;
            continue :blk 48;
        },
        48 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804E020);
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DF5F)) return;
            continue :blk 49;
        },
        49 => {
            abi.fetches(12);
            rt.r[6] = abi.read32(0x0804E024);
            rt.r[1] = abi.read8(rt.r[6] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.r[5] = abi.read32(0x0804E028);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804E02C);
            abi.setRegNz(&rt.r[2], 0xE0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.copyAutoAbiCall(0x0804DF73)) return;
            continue :blk 50;
        },
        50 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804E030);
            abi.setRegNz(&rt.r[1], 0xD0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DF7F)) return;
            continue :blk 51;
        },
        51 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[6] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804E034);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804DF8D)) return;
            continue :blk 52;
        },
        52 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[6] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804E038);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804DF9B)) return;
            continue :blk 53;
        },
        53 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804E03C);
            rt.r[1] = abi.read32(0x0804E040);
            if (!hw.syncDisplayRegCall(0x0804DFA3)) return;
            continue :blk 54;
        },
        54 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0804E044);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DFB1)) return;
            continue :blk 55;
        },
        55 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DFBD)) return;
            continue :blk 56;
        },
        56 => {
            abi.fetches(9);
            rt.r[6] = abi.read8(rt.r[6] +% 0xB);
            abi.setRegNz(&rt.r[0], rt.r[6] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804E048);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyAutoAbiCall(0x0804DFCB)) return;
            continue :blk 57;
        },
        57 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xA3);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0xD);
            if (!abi.call(low_peel_8.func_08043CC4, 0x0804DFD5)) return;
            continue :blk 58;
        },
        58 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804E04C);
            abi.setRegNz(&rt.r[1], 0xE8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804DFE1)) return;
            continue :blk 59;
        },
        59 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804DFE5)) return;
            continue :blk 60;
        },
        60 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x0804DFE9)) return;
            continue :blk 61;
        },
        61 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x0804DFED)) return;
            continue :blk 62;
        },
        62 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011834, 0x0804DFF1)) return;
            continue :blk 63;
        },
        63 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_1.func_0804DC68, 0x0804DFF5)) return;
            continue :blk 64;
        },
        64 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0804E050);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0804E054);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x20, true);
            if (!rt.CPU_Z) {
                continue :blk 66;
            }
            continue :blk 65;
        },
        65 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xDC);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x0804E00D)) return;
            continue :blk 67;
        },
        66 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xCE);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x0804E05F)) return;
            continue :blk 68;
        },
        67 => {
            abi.fetches(3);
            continue :blk 68;
        },
        68 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804E8E4() callconv(.c) void {
    if (!abi.enter(0x0804E8E4)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            abi.setRegNz(&rt.r[0], 0x28);
            abi.setRegNz(&rt.r[1], 0xC);
            if (!abi.call(low_peel_12.func_08049998, 0x0804E8F9)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(0x0804E9A4);
            rt.r[1] = abi.read32(0x0804E9A8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[8], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[3] = abi.read32(0x0804E9A8);
            rt.r[10] = rt.r[3];
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(40);
            rt.r[4] = rt.r[10];
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[5], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[1], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x50, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read32(0x0804E9AC);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[4] = abi.read32(0x0804E9A4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x48, true);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[3], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x6D, true);
            rt.r[4] = abi.read32(0x0804E9B0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x0804E9B4);
            if (!hw.drawDispatchCall(0x0804E96D)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804EBEC);
            abi.setRegNz(&rt.r[1], 0x7F);
            if (!abi.call(low_peel_6.func_08015824, 0x0804EB13)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(10);
            rt.r[0] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(9);
            rt.r[7] = abi.read32(0x0804EBE8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[5], 0x17, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(33);
            rt.r[5] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[7], 16));
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x0804EA2C);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.r[4] << 3);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[3], rt.r[6] << 3);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x5, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x0804EA30);
            if (!hw.drawDispatchCall(0x0804EA15)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x30, true);
            rt.r[5] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.divUnsigned32Call(0x0804EB33)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x56, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x6, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x79, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[5]));
            rt.r[6] = abi.read32(0x0804EBF0);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x3, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[5] = abi.read32(0x0804EBF4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804EBF8);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804EB53)) return;
            continue :blk 20;
        },
        16 => {
            abi.fetches(9);
            rt.r[3] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], 0x24);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 9;
        },
        17 => {
            abi.fetches(7);
            rt.r[4] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 9;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0804EA34);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            continue :blk 21;
        },
        20 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x7, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x0804EBFC);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804EB65)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(6);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[7], 16));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(23);
            rt.r[0] = abi.read32(0x0804EC00);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            rt.r[0] = abi.read32(0x0804EC04);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0804EC08);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[3] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x79, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.r[2] = abi.read32(0x0804EA74);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            continue :blk 29;
        },
        25 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x60);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        26 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            continue :blk 38;
        },
        30 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x68);
            continue :blk 31;
        },
        31 => {
            abi.fetches(29);
            rt.r[2] = abi.read32(0x0804EC0C);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] +%= rt.r[10];
            rt.r[3] = abi.read32(0x0804EBE0);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.r[1] +%= rt.r[9];
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x0804EC10);
            abi.setRegNz(&rt.r[5], 0xE0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 6);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[3]);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x0804EBD3)) return;
            continue :blk 39;
        },
        32 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], 0x3);
            abi.setRegNz(&rt.r[6], 0x60);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuSub(null, rt.r[8], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        33 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804ED7C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x0804EC97)) return;
            continue :blk 42;
        },
        34 => {
            abi.fetches(3);
            continue :blk 38;
        },
        35 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.r[1] = abi.read32(0x0804EA60);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            continue :blk 29;
        },
        36 => {
            abi.fetches(3);
            continue :blk 38;
        },
        37 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.r[3] = abi.read32(0x0804EBD8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            continue :blk 29;
        },
        38 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804EBDC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[9];
            if (!abi.call(low_peel_6.func_08015AB0, 0x0804EA99)) return;
            continue :blk 43;
        },
        39 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x0, true);
            continue :blk 44;
        },
        40 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 45;
            }
            continue :blk 41;
        },
        41 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x68);
            continue :blk 46;
        },
        42 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x0804EC9F)) return;
            continue :blk 47;
        },
        43 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x5, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        44 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        45 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x4);
            continue :blk 46;
        },
        46 => {
            abi.fetches(32);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[2] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x79, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.r[3] = abi.read32(0x0804ED70);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] +%= rt.r[10];
            rt.r[3] = abi.read32(0x0804ED74);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read16(rt.r[2] +% 0x2);
            rt.r[1] +%= rt.r[9];
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[2], rt.r[5] << 12);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[2]);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[6] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x0804ED78);
            if (!hw.drawDispatchCall(0x0804EC79)) return;
            continue :blk 52;
        },
        47 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 15);
            rt.r[1] = abi.read32(0x0804ED80);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xA7);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804ECB1)) return;
            continue :blk 53;
        },
        48 => {
            abi.fetches(35);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[7], 16));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1D, true);
            rt.r[2] = abi.read32(0x0804EBE0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], rt.r[4] << 3);
            rt.r[3] = abi.read32(0x0804EBE4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x5);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], 0xA3);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.setRegNz(&rt.r[3], 0xD);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(low_peel_12.func_08043D2C, 0x0804EAE3)) return;
            continue :blk 49;
        },
        49 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[5], 0xC0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 10);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[4] = abi.read32(0x0804EBE8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 54;
        },
        50 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0804ED84);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 51;
            }
            continue :blk 55;
        },
        51 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804ED7C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x0804ED03)) return;
            continue :blk 56;
        },
        52 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 16);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 33;
        },
        53 => {
            abi.fetches(4);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[7], rt.r[1] << 16);
            continue :blk 44;
        },
        54 => {
            abi.fetches(3);
            continue :blk 4;
        },
        55 => {
            abi.fetches(3);
            rt.r[5] = abi.read32(0x0804ED70);
            continue :blk 57;
        },
        56 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[8] = rt.r[4];
            continue :blk 58;
        },
        57 => {
            abi.fetches(23);
            rt.r[0] = abi.read32(0x0804ED88);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] +%= rt.r[10];
            rt.r[3] = abi.read32(0x0804ED74);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read16(rt.r[2] +% 0x2);
            rt.r[1] +%= rt.r[9];
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x0804ED78);
            rt.r[3] = abi.read32(0x0804ED8C);
            if (!hw.drawDispatchCall(0x0804ECF1)) return;
            continue :blk 59;
        },
        58 => {
            abi.fetches(9);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modSigned32Call(0x0804ED19)) return;
            continue :blk 60;
        },
        59 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 57;
            }
            continue :blk 51;
        },
        60 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x0804ED90);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 17);
            abi.setRegNz(&rt.r[2], 0xD0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 18);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0804ED31)) return;
            continue :blk 61;
        },
        61 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[3], rt.r[4] >> 16);
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuSub(null, rt.r[4], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 58;
            }
            continue :blk 62;
        },
        62 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x0804ED88);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0804ED94);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        63 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 64;
        },
        64 => {
            abi.fetches(10);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08051104() callconv(.c) void {
    if (!abi.enter(0x08051104)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08051124);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08051150 => continue :blk 3,
                0x08051264 => continue :blk 4,
                0x080512C8 => continue :blk 5,
                0x08051328 => continue :blk 6,
                0x080513F0 => continue :blk 7,
                0x0805147A => continue :blk 8,
                0x080514A4 => continue :blk 9,
                0x08051500 => continue :blk 10,
                0x08051638 => continue :blk 11,
                0x08051698 => continue :blk 12,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        2 => {
            abi.fetches(3);
            continue :blk 13;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(map.legacy_wrap.func_08022800, 0x08051155)) return;
            continue :blk 14;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        5 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x08051324);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = abi.read32(0x080513D8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        7 => {
            abi.fetches(8);
            rt.r[5] = abi.read32(0x08051460);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080514A0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        9 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x080514F4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x38);
            rt.cpuSub(null, rt.r[0], 0x18, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        10 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = abi.read32(0x08051620);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        11 => {
            abi.fetches(24);
            rt.r[4] = abi.read32(0x0805168C);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[5]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x30, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x5, true);
            rt.r[5] = abi.read32(0x08051690);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            rt.r[0] = abi.read32(0x08051694);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        12 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x08051830);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc.killProcByCallbackCall(0x080516A1)) return;
            continue :blk 31;
        },
        13 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[1] = abi.read32(0x08051838);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        14 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(0x08051244);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x45, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x18);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x3A, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x8);
            abi.write16(rt.r[0] +% 0x3C, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x20);
            abi.write16(rt.r[0] +% 0x3E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[7], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        15 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x72, 0x08051273)) return;
            continue :blk 36;
        },
        16 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08051298);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write16(rt.r[2] +% 0x38, @truncate(rt.r[0]));
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        19 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x080513DC);
            rt.r[8] = rt.r[2];
            rt.r[4] = abi.read32(0x080513E0);
            continue :blk 41;
        },
        20 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x080513C1)) return;
            continue :blk 42;
        },
        21 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08051464);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 22;
        },
        22 => {
            abi.fetches(18);
            rt.r[4] = abi.read32(0x08051464);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[2] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(0x08051468);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x10);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        23 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x78, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 45;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 46;
        },
        25 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x38, @truncate(rt.r[0]));
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x3A);
            rt.cpuSub(null, rt.r[0], 0x18, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        27 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08051624);
            rt.r[3] = abi.read32(0x08051628);
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[5], 0x2);
            rt.r[9] = rt.r[5];
            continue :blk 49;
        },
        28 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x080515FB)) return;
            continue :blk 50;
        },
        29 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x73, 0x0805166B)) return;
            continue :blk 51;
        },
        30 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 52;
        },
        31 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc.killProcByCallbackCall(0x080516A7)) return;
            continue :blk 53;
        },
        32 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            continue :blk 54;
        },
        33 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        34 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[4], 0xE0);
            continue :blk 57;
        },
        35 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08051248);
            abi.setRegNz(&rt.r[2], 0xC5);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[4] = abi.read32(0x0805124C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080511B9)) return;
            continue :blk 58;
        },
        36 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[6] +% 0x22);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x22, @truncate(rt.r[0]));
            continue :blk 16;
        },
        37 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 59;
        },
        38 => {
            abi.fetches(6);
            abi.write16(rt.r[6] +% 0x22, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 59;
        },
        39 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write16(rt.r[2] +% 0x3A, @truncate(rt.r[0]));
            continue :blk 40;
        },
        40 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x3C);
            abi.setRegNz(&rt.r[4], 0x3C);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 61;
            }
            continue :blk 60;
        },
        41 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[7] << 26);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 19);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 63;
            }
            continue :blk 62;
        },
        42 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x17, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 65;
            }
            continue :blk 64;
        },
        43 => {
            abi.fetches(6);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 44;
        },
        44 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        45 => {
            abi.fetches(3);
            continue :blk 13;
        },
        46 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 13;
        },
        47 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            continue :blk 48;
        },
        48 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x3C);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 69;
            }
            continue :blk 68;
        },
        49 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[7] << 26);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 71;
            }
            continue :blk 70;
        },
        50 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x17, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 72;
        },
        51 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 30;
        },
        52 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 13;
        },
        53 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc.killProcByCallbackCall(0x080516AD)) return;
            continue :blk 73;
        },
        54 => {
            abi.fetches(24);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x18, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[7] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1E, true);
            abi.setRegNz(&rt.r[3], rt.r[7] << 4);
            rt.r[5] = abi.read32(0x0805183C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[5], true);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xA, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x08051840);
            if (!hw.drawDispatchCall(0x080516FD)) return;
            continue :blk 74;
        },
        55 => {
            abi.fetches(3);
            continue :blk 75;
        },
        56 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 77;
            }
            continue :blk 76;
        },
        57 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x41, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 57;
            }
            continue :blk 35;
        },
        58 => {
            abi.fetches(10);
            rt.r[5] = abi.read8(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[5] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080511C9)) return;
            continue :blk 78;
        },
        59 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[4]));
            rt.r[0] = abi.read32(0x080512C4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 80;
            }
            continue :blk 79;
        },
        60 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x3C, @truncate(rt.r[0]));
            continue :blk 61;
        },
        61 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 82;
            }
            continue :blk 81;
        },
        62 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[2], 0x3);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(0x080513E4);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!hw.copyTileRectCall(0x08051365)) return;
            continue :blk 83;
        },
        63 => {
            abi.fetches(7);
            rt.r[2] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x16, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 85;
            }
            continue :blk 84;
        },
        64 => {
            abi.fetches(3);
            continue :blk 13;
        },
        65 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 46;
        },
        66 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 87;
            }
            continue :blk 86;
        },
        67 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 46;
        },
        68 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x3C, @truncate(rt.r[0]));
            continue :blk 69;
        },
        69 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x3E);
            rt.cpuSub(null, rt.r[0], 0x20, true);
            if (rt.CPU_Z) {
                continue :blk 89;
            }
            continue :blk 88;
        },
        70 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[3] = rt.r[9];
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.fillTileRectCall(0x08051547)) return;
            continue :blk 90;
        },
        71 => {
            abi.fetches(7);
            rt.r[2] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x15, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 92;
            }
            continue :blk 91;
        },
        72 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08051620);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 13;
        },
        73 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc.killProcByCallbackCall(0x080516B3)) return;
            continue :blk 93;
        },
        74 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 54;
            }
            continue :blk 33;
        },
        75 => {
            abi.fetches(9);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        76 => {
            abi.fetches(3);
            continue :blk 75;
        },
        77 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[2] = abi.read32(0x08051838);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 95;
            }
            continue :blk 94;
        },
        78 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08051250);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080511D3)) return;
            continue :blk 96;
        },
        79 => {
            abi.fetches(3);
            continue :blk 13;
        },
        80 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[1]));
            continue :blk 13;
        },
        81 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write16(rt.r[2] +% 0x3E, @truncate(rt.r[0]));
            continue :blk 82;
        },
        82 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x38);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 98;
            }
            continue :blk 97;
        },
        83 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[3] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(0x080513E8);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!hw.copyTileRectCall(0x0805137B)) return;
            continue :blk 63;
        },
        84 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(0x080513E8);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!hw.copyTileRectCall(0x08051397)) return;
            continue :blk 99;
        },
        85 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.r[0] = abi.read32(0x080513D8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 41;
            }
            continue :blk 20;
        },
        86 => {
            abi.fetches(3);
            continue :blk 13;
        },
        87 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 101;
            }
            continue :blk 100;
        },
        88 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x3E, @truncate(rt.r[0]));
            continue :blk 89;
        },
        89 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x38);
            rt.r[0] = abi.read32(0x080514F8);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 103;
            }
            continue :blk 102;
        },
        90 => {
            abi.fetches(13);
            rt.r[2] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[0] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = abi.read32(0x0805162C);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!hw.copyTileRectCall(0x0805155D)) return;
            continue :blk 104;
        },
        91 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], 0x1C);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[0] = rt.r[9];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.fillTileRectCall(0x08051599)) return;
            continue :blk 105;
        },
        92 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuSub(null, rt.r[2], 0x16, true);
            if (!rt.CPU_Z) {
                continue :blk 107;
            }
            continue :blk 106;
        },
        93 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc.killProcByCallbackCall(0x080516B9)) return;
            continue :blk 108;
        },
        94 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[2] = abi.read32(0x08051844);
            rt.r[8] = rt.r[2];
            continue :blk 109;
        },
        95 => {
            abi.fetches(4);
            if (!abi.call(low_peel_16.func_08050F4C, 0x08051821)) return;
            continue :blk 75;
        },
        96 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = abi.read32(0x08051244);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 111;
            }
            continue :blk 110;
        },
        97 => {
            abi.fetches(3);
            continue :blk 13;
        },
        98 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x3C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 113;
            }
            continue :blk 112;
        },
        99 => {
            abi.fetches(12);
            rt.r[2] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x6, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(0x080513EC);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!hw.copyTileRectCall(0x080513AB)) return;
            continue :blk 85;
        },
        100 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6F, 0x0805145F)) return;
            continue :blk 114;
        },
        101 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x80, 0x08051473)) return;
            continue :blk 115;
        },
        102 => {
            abi.fetches(3);
            continue :blk 13;
        },
        103 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[2] +% 0x3C);
            rt.r[0] = abi.read32(0x080514FC);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 116;
        },
        104 => {
            abi.fetches(13);
            rt.r[2] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x3, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = abi.read32(0x08051630);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!hw.copyTileRectCall(0x08051573)) return;
            continue :blk 71;
        },
        105 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[2], 0x1A);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[3] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = abi.read32(0x08051630);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!hw.copyTileRectCall(0x080515B1)) return;
            continue :blk 117;
        },
        106 => {
            abi.fetches(13);
            rt.r[3] = rt.r[9];
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08051624);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!hw.fillTileRectCall(0x080515E5)) return;
            continue :blk 107;
        },
        107 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.r[0] = abi.read32(0x08051620);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 49;
            }
            continue :blk 28;
        },
        108 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08051834);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080516C1)) return;
            continue :blk 13;
        },
        109 => {
            abi.fetches(29);
            abi.setRegNz(&rt.r[0], rt.r[7] << 29);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            rt.r[2] = abi.read32(0x08051848);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x68);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[7]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x68, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1A);
            abi.setRegNz(&rt.r[3], rt.r[2] << 2);
            rt.r[4] = abi.read32(0x0805184C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[4] = abi.read32(0x08051850);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = rt.r[8];
            if (!hw.drawDispatchCall(0x08051767)) return;
            continue :blk 118;
        },
        110 => {
            abi.fetches(3);
            rt.r[5] = abi.read32(0x08051254);
            continue :blk 119;
        },
        111 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_08050A54, 0x08051223)) return;
            continue :blk 120;
        },
        112 => {
            abi.fetches(3);
            continue :blk 13;
        },
        113 => {
            abi.fetches(3);
            continue :blk 46;
        },
        114 => {
            abi.fetches(3);
            continue :blk 13;
        },
        115 => {
            abi.fetches(3);
            continue :blk 13;
        },
        116 => {
            abi.fetches(3);
            continue :blk 13;
        },
        117 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[2], 0x1B);
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = abi.read32(0x08051634);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!hw.copyTileRectCall(0x080515C9)) return;
            continue :blk 92;
        },
        118 => {
            abi.fetches(24);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1A, true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x3C);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[3], rt.r[7] << 2);
            rt.r[2] = abi.read32(0x08051854);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            rt.r[4] = abi.read32(0x08051858);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = rt.r[8];
            if (!hw.drawDispatchCall(0x08051793)) return;
            continue :blk 121;
        },
        119 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[1], rt.r[7] << 20);
            rt.r[3] = abi.read32(0x08051258);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            if (!abi.call(co.func_0801BF00, 0x080511FD)) return;
            continue :blk 122;
        },
        120 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0805125C);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0805122F)) return;
            continue :blk 123;
        },
        121 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divUnsigned32Call(0x080517A3)) return;
            continue :blk 124;
        },
        122 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x68, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1D);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA, true);
            if (!abi.call(co.func_0801BF2C, 0x0805120D)) return;
            continue :blk 125;
        },
        123 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08051260);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyPaletteCall(0x0805123B)) return;
            continue :blk 126;
        },
        124 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 128;
            }
            continue :blk 127;
        },
        125 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.r[0] = abi.read32(0x08051244);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 119;
            }
            continue :blk 111;
        },
        126 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            abi.write16(rt.r[6] +% 0x22, @truncate(rt.r[0]));
            continue :blk 46;
        },
        127 => {
            abi.fetches(22);
            abi.setRegNz(&rt.r[0], 0x38);
            rt.r[4] = abi.read16(rt.r[4] +% 0x3E);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x0805185C);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x27, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 22));
            rt.r[4] = abi.read32(0x08051860);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[4] = abi.read32(0x08051864);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = rt.r[8];
            if (!hw.drawDispatchCall(0x080517D3)) return;
            continue :blk 128;
        },
        128 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modUnsigned32Call(0x080517E3)) return;
            continue :blk 129;
        },
        129 => {
            abi.fetches(23);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x44);
            rt.r[4] = abi.read16(rt.r[4] +% 0x3E);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x0805185C);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x27, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 22));
            rt.r[4] = abi.read32(0x08051860);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[5] = abi.read32(0x08051864);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = rt.r[8];
            if (!hw.drawDispatchCall(0x0805180D)) return;
            continue :blk 130;
        },
        130 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x45, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 109;
            }
            continue :blk 95;
        },
        else => unreachable,
    }
}

pub fn func_08052828() callconv(.c) void {
    if (!abi.enter(0x08052828)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(32);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[12] = rt.r[2];
            rt.r[3] = abi.read32(0x080528C4);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[6] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = abi.read32(0x080528C8);
            rt.r[0] = abi.read32(0x080528CC);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x080528D0);
            rt.r[9] = rt.r[1];
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.write16(rt.r[0] +% 0xA, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0xC, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0xE, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[2] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[12] = rt.r[0];
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 17);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.setRegNz(&rt.r[1], rt.r[1] << 13);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[12] = rt.r[0];
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[2] = rt.r[9];
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x080529A8);
            rt.r[2] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 11;
        },
        9 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080528D4);
            rt.r[2] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x080528F8);
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            abi.write32(rt.r[3] +% 0x14, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_8.func_080529D4, 0x08052929)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(9);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.r[9];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_8.func_080529D4, 0x08052931)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080528FC);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 17;
        },
        15 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08052904);
            continue :blk 17;
        },
        16 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x080529AC);
            rt.r[2] = abi.read32(0x080529B0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            abi.write32(rt.r[3] +% 0x14, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[14] = 0x08052929;
            rt.g_ret = 0; low_peel_8.func_080529D4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 21; }
            if (!rt.recompCalled(0x08052929)) return;
            continue :blk 20;
        },
        18 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080529B4);
            rt.r[0] = abi.read32(0x080529B8);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            continue :blk 19;
        },
        19 => {
            abi.fetches(10);
            rt.r[1] = abi.read16(rt.r[2] +% 0x12);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[14] = 0x08052931;
            rt.g_ret = 0; low_peel_8.func_080529D4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 21; }
            if (!rt.recompCalled(0x08052931)) return;
            continue :blk 24;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        22 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080529B4);
            rt.r[0] = abi.read32(0x080529B8);
            abi.write32(rt.r[1] +% 0x14, rt.r[0]);
            continue :blk 23;
        },
        23 => {
            abi.fetches(10);
            rt.r[1] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x080529AC);
            rt.r[2] = abi.read32(0x080529B0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        25 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        27 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080529B4);
            rt.r[0] = abi.read32(0x080529B8);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            continue :blk 28;
        },
        28 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0xA, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        29 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080529B4);
            rt.r[0] = abi.read32(0x080529B8);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            continue :blk 30;
        },
        30 => {
            abi.fetches(10);
            rt.r[1] = abi.read16(rt.r[2] +% 0x12);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        31 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 21; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08064448);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806444C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[14] = 0x080643F5;
            rt.g_ret = 0; tail_low.func_0807B44C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 21; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 26;
        },
        33 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        34 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 41;
        },
        35 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080529B4);
            rt.r[0] = abi.read32(0x080529B8);
            abi.write32(rt.r[1] +% 0x14, rt.r[0]);
            continue :blk 36;
        },
        36 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0xE, true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        37 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080529B4);
            rt.r[0] = abi.read32(0x080529B8);
            abi.write32(rt.r[1] +% 0x14, rt.r[0]);
            continue :blk 38;
        },
        38 => {
            abi.fetches(10);
            rt.r[1] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        39 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08064450);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[6] = abi.read32(0x08064458);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0806445C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 40;
        },
        40 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFB);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 46;
        },
        41 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 46;
        },
        42 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080529B4);
            rt.r[0] = abi.read32(0x080529B8);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            continue :blk 43;
        },
        43 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0xE, true);
            if (!rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        44 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080529B4);
            rt.r[0] = abi.read32(0x080529B8);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            continue :blk 45;
        },
        45 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0xA, true);
            if (!rt.CPU_Z) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        46 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        47 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080529B4);
            rt.r[0] = abi.read32(0x080529B8);
            abi.write32(rt.r[1] +% 0x14, rt.r[0]);
            continue :blk 48;
        },
        48 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        49 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080529B4);
            rt.r[0] = abi.read32(0x080529B8);
            abi.write32(rt.r[1] +% 0x14, rt.r[0]);
            continue :blk 50;
        },
        50 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0xE, true);
            if (!rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        51 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080529B4);
            rt.r[0] = abi.read32(0x080529B8);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            continue :blk 52;
        },
        52 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0xE, true);
            if (!rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        53 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080529B4);
            rt.r[0] = abi.read32(0x080529B8);
            abi.write32(rt.r[1] +% 0x14, rt.r[0]);
            continue :blk 54;
        },
        54 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08057F48() callconv(.c) void {
    if (!abi.enter(0x08057F48)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[6] = abi.read32(0x08058080);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[5] = rt.r[13];
            rt.r[1] = rt.r[13];
            if (!abi.call(sprite_anim.func_080135FC, 0x08057F63)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(128);
            rt.r[2] = abi.read32(0x08058084);
            rt.r[8] = rt.r[2];
            rt.r[4] = abi.read32(0x08058088);
            rt.r[3] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x16);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[7], 0x26);
            rt.r[7] +%= rt.r[8];
            rt.r[10] = rt.r[7];
            rt.r[0] +%= rt.r[10];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[12] = rt.r[1];
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[7], 0x1);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.r[3] = abi.read32(0x0805808C);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x16);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = rt.r[12];
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x08058090);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[2] = abi.read32(0x08058094);
            rt.r[0] = abi.read32(0x08058098);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 31);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            abi.setRegNz(&rt.r[1], rt.r[1] << 28);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0xD);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[5] +% 0x5);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.r[3] = abi.read8(rt.r[5] +% 0x3);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[5] +% 0x3, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            abi.write8(rt.r[5] +% 0x5, @truncate(rt.r[2]));
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] ^ rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[8];
            rt.r[3] = abi.read32(0x0805809C);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[0] = abi.read32(0x080580A0);
            rt.r[2] = abi.read16(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[5] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(sprite_anim.func_08013598, 0x0805805F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x080580A4);
            rt.r[0] = abi.read32(0x080580A8);
            rt.r[3] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08058114);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08058090);
            continue :blk 5;
        },
        5 => {
            abi.fetches(25);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] +%= rt.r[10];
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[7]));
            rt.r[2] = abi.read32(0x08058118);
            rt.r[1] = abi.read32(0x0805811C);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[6]);
            abi.setRegNz(&rt.r[3], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.r[7] = abi.read32(0x08058120);
            rt.r[10] = rt.r[7];
            rt.r[12] = rt.r[1];
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(69);
            rt.r[1] = abi.read32(0x08058234);
            rt.r[0] = abi.read32(0x08058238);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[8] = rt.r[12];
            rt.r[4] = rt.r[8];
            rt.r[5] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xB4);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.r[0] = abi.read32(0x0805823C);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[3] +% 0x8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x08058240);
            rt.r[9] = rt.r[0];
            rt.r[6] = abi.read32(0x08058244);
            abi.setRegNz(&rt.r[1], rt.r[5] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[2] +%= rt.r[9];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[6], rt.r[4] >> 16);
            rt.r[4] = abi.read32(0x08058248);
            abi.setRegNz(&rt.r[1], rt.r[5] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.r[1] +%= rt.r[10];
            rt.r[2] = abi.read16(rt.r[1] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0xA);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x18, @truncate(rt.r[2]));
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[4] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[7] = abi.read16(rt.r[1] +% 0x18);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(21);
            rt.r[1] = abi.read32(0x08058124);
            rt.r[2] = rt.r[12];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.r[3] = rt.r[12];
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.r[14] = 0x08058111;
            rt.g_ret = 0; sound.playBgmOrSpawnWait();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 13; }
            if (!rt.recompCalled(0x08058111)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(25);
            rt.r[3] = abi.read32(0x08058224);
            rt.r[7] = rt.r[12];
            rt.r[1] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            abi.setRegNz(&rt.r[1], rt.r[1] ^ rt.r[6]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.r[14] = 0x08058157;
            rt.g_ret = 0; sound.playBgmOrSpawnWait();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 13; }
            if (!rt.recompCalled(0x08058157)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x18, @truncate(rt.r[0]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(13);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(0x0805824C);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[6] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[14] = 0x08058213;
            rt.g_ret = 0; low_peel_8.func_080574BC();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 13; }
            if (!rt.recompCalled(0x08058213)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(3);
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(16);
            rt.r[3] = abi.read32(0x08058228);
            rt.r[2] = abi.read32(0x0805822C);
            rt.r[4] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8C, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[10] = rt.r[3];
            rt.r[12] = rt.r[2];
            rt.r[7] = abi.read32(0x08058230);
            continue :blk 18;
        },
        15 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        18 => {
            abi.fetches(69);
            rt.r[1] = abi.read32(0x08058234);
            rt.r[0] = abi.read32(0x08058238);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[8] = rt.r[12];
            rt.r[4] = rt.r[8];
            rt.r[5] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xB4);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.r[0] = abi.read32(0x0805823C);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[3] +% 0x8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x08058240);
            rt.r[9] = rt.r[0];
            rt.r[6] = abi.read32(0x08058244);
            abi.setRegNz(&rt.r[1], rt.r[5] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[2] +%= rt.r[9];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[6], rt.r[4] >> 16);
            rt.r[4] = abi.read32(0x08058248);
            abi.setRegNz(&rt.r[1], rt.r[5] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.r[1] +%= rt.r[10];
            rt.r[2] = abi.read16(rt.r[1] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0xA);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x18, @truncate(rt.r[2]));
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[4] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[7] = abi.read16(rt.r[1] +% 0x18);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        19 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 13; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08064448);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806444C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[14] = 0x080643F5;
            rt.g_ret = 0; tail_low.func_0807B44C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 13; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 17;
        },
        21 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 25;
        },
        23 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08064450);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[6] = abi.read32(0x08064458);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0806445C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 24;
        },
        24 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFB);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 26;
        },
        25 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 26;
        },
        26 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08058380() callconv(.c) void {
    if (!abi.enter(0x08058380)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[5] = abi.read32(0x080585F4);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.r[8] = rt.r[13];
            rt.r[1] = rt.r[13];
            if (!abi.call(sprite_anim.func_080135FC, 0x0805839B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(30);
            rt.r[2] = abi.read32(0x080585F8);
            rt.r[9] = rt.r[2];
            rt.r[7] = abi.read32(0x080585FC);
            rt.r[3] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x16);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x80, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 4);
            rt.r[4] +%= rt.r[9];
            rt.r[0] = abi.read32(0x08058600);
            rt.r[1] = abi.read32(0x08058604);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            if (!math.divUnsigned32Call(0x080583D3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(109);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x8A, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08058608);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[6]);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[7] +% 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[6]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[9];
            rt.r[0] = abi.read16(rt.r[0] +% 0x16);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[2] = abi.read32(0x0805860C);
            rt.r[0] = abi.read32(0x08058610);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[3] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read32(0x08058614);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x3);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            abi.setRegNz(&rt.r[4], 0xD);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            rt.r[10] = rt.r[4];
            rt.r[1] = rt.r[10];
            rt.r[5] = rt.r[8];
            rt.r[5] = abi.read8(rt.r[5] +% 0x5);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            rt.r[6] = rt.r[8];
            rt.r[3] = abi.read8(rt.r[6] +% 0x3);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[6] +% 0x3, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[6], 0xF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            rt.r[0] = rt.r[8];
            abi.write8(rt.r[0] +% 0x5, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08058618);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.r[2] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] ^ rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x58);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(0x0805861C);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[0] = abi.read32(0x08058620);
            rt.r[4] = rt.r[8];
            rt.r[4] = abi.read16(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08058624);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xE, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x0805862C);
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[5]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(18);
            rt.r[2] = abi.read32(0x08058628);
            rt.r[3] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.r[1] +%= rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8C, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(sound.playBgmOrSpawnWait, 0x080584C9)) return;
            continue :blk 3;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x17, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080585F4);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[6]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(sprite_anim.func_08013598, 0x08058533)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x11, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.r[14] = 0x080584F1;
            rt.g_ret = 0; hw.clearWindowShadows();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 12; }
            if (!rt.recompCalled(0x080584F1)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(33);
            rt.r[4] = abi.read32(0x0805863C);
            rt.r[3] = abi.read32(0x08058640);
            rt.r[7] = abi.read32(0x0805862C);
            rt.r[0] = abi.read32(0x08058624);
            rt.r[1] = abi.read32(0x080585FC);
            rt.r[8] = rt.r[1];
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] ^ rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[6] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x16);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1C);
            rt.r[9] = rt.r[0];
            rt.r[4] = rt.r[9];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080585F4);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[6]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            rt.r[14] = 0x08058533;
            rt.g_ret = 0; sprite_anim.func_08013598();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 12; }
            if (!rt.recompCalled(0x08058533)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(28);
            rt.r[2] = abi.read32(0x08058630);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[4] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.setRegNz(&rt.r[3], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08058634);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.r[1] = abi.read32(0x08058638);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[5] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[5] +% 0x1);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[0]));
            continue :blk 10;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            continue :blk 14;
        },
        14 => {
            abi.fetches(15);
            rt.r[0] = rt.r[8];
            rt.r[6] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.r[12] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(33);
            rt.r[4] = abi.read32(0x0805863C);
            rt.r[3] = abi.read32(0x08058640);
            rt.r[7] = abi.read32(0x0805862C);
            rt.r[0] = abi.read32(0x08058624);
            rt.r[1] = abi.read32(0x080585FC);
            rt.r[8] = rt.r[1];
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] ^ rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[6] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x16);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1C);
            rt.r[9] = rt.r[0];
            rt.r[4] = rt.r[9];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        18 => {
            abi.fetches(49);
            rt.r[1] = abi.read32(0x08058644);
            rt.r[0] = abi.read32(0x08058648);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            abi.setRegNz(&rt.r[0], 0xB4);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[5] = abi.read16(rt.r[2] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            rt.r[5] = abi.read32(0x0805864C);
            rt.r[4] = abi.read32(0x080585F8);
            abi.setRegNz(&rt.r[1], rt.r[6] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0xA);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[6] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write16(rt.r[1] +% 0x18, @truncate(rt.r[3]));
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x18);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        19 => {
            abi.fetches(39);
            rt.r[2] = abi.read32(0x080586F4);
            rt.r[0] = abi.read32(0x080586F8);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[0], 0xB4);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read16(rt.r[1] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0xA);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[2], true);
            rt.r[3] = abi.read32(0x080586FC);
            rt.r[4] = abi.read32(0x08058700);
            abi.setRegNz(&rt.r[1], rt.r[6] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x16);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            rt.r[0] = abi.read16(rt.r[1] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x18, @truncate(rt.r[0]));
            continue :blk 27;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            continue :blk 21;
        },
        21 => {
            abi.fetches(15);
            rt.r[0] = rt.r[8];
            rt.r[6] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.r[12] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        22 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 12; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08064448);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806444C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[14] = 0x080643F5;
            rt.g_ret = 0; tail_low.func_0807B44C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 12; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 17;
        },
        24 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        25 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 32;
        },
        26 => {
            abi.fetches(5);
            rt.r[6] = rt.r[12];
            abi.write16(rt.r[0] +% 0x18, @truncate(rt.r[6]));
            continue :blk 27;
        },
        27 => {
            abi.fetches(39);
            rt.r[2] = abi.read32(0x08058704);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x16);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.r[6] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[6] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x16);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4E, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x08058708);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[7] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[3], rt.r[5] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            if (!abi.call(low_peel_8.func_080574BC, 0x080586E5)) return;
            continue :blk 33;
        },
        28 => {
            abi.fetches(49);
            rt.r[1] = abi.read32(0x08058644);
            rt.r[0] = abi.read32(0x08058648);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            abi.setRegNz(&rt.r[0], 0xB4);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[5] = abi.read16(rt.r[2] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            rt.r[5] = abi.read32(0x0805864C);
            rt.r[4] = abi.read32(0x080585F8);
            abi.setRegNz(&rt.r[1], rt.r[6] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0xA);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[6] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write16(rt.r[1] +% 0x18, @truncate(rt.r[3]));
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x18);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        29 => {
            abi.fetches(39);
            rt.r[2] = abi.read32(0x080586F4);
            rt.r[0] = abi.read32(0x080586F8);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[0], 0xB4);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read16(rt.r[1] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0xA);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[2], true);
            rt.r[3] = abi.read32(0x080586FC);
            rt.r[4] = abi.read32(0x08058700);
            abi.setRegNz(&rt.r[1], rt.r[6] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x16);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            rt.r[0] = abi.read16(rt.r[1] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x18, @truncate(rt.r[0]));
            continue :blk 35;
        },
        30 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08064450);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[6] = abi.read32(0x08064458);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0806445C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 31;
        },
        31 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFB);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 36;
        },
        32 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 36;
        },
        33 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        34 => {
            abi.fetches(5);
            rt.r[6] = rt.r[12];
            abi.write16(rt.r[0] +% 0x18, @truncate(rt.r[6]));
            continue :blk 35;
        },
        35 => {
            abi.fetches(39);
            rt.r[2] = abi.read32(0x08058704);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x16);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.r[6] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[6] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x16);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4E, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x08058708);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[7] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[3], rt.r[5] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[14] = 0x080586E5;
            rt.g_ret = 0; low_peel_8.func_080574BC();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 12; }
            if (!rt.recompCalled(0x080586E5)) return;
            continue :blk 37;
        },
        36 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        37 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0805B5E0() callconv(.c) void {
    if (!abi.enter(0x0805B5E0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(41);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x44;
            rt.r[0] = abi.read32(0x0805B920);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0805B924);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0805B928);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0805B92C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0805B930);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0805B934);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = abi.read32(0x0805B938);
            rt.r[9] = rt.r[0];
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(0x0805B93C);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8C, true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[8] = rt.r[3];
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x16, true);
            rt.r[6] = abi.read32(0x0805B940);
            rt.r[12] = rt.r[6];
            rt.r[0] = abi.read32(0x0805B944);
            rt.r[10] = rt.r[0];
            continue :blk 1;
        },
        1 => {
            abi.fetches(69);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[1] = abi.read32(0x0805B948);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[6] = abi.read32(0x0805B94C);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(0x0805B950);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[6], rt.r[7] << 3);
            abi.write16(rt.r[5] +% 0x2, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[0], 0x58);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.r[0] +%= rt.r[12];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[0], 0x6C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.r[0] +%= rt.r[10];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            abi.write16(rt.r[0] +% 0x2E, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(0x0805B954);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(0x0805B958);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[3]));
            abi.write8(rt.r[1] +% 0x4, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.r[1] = abi.read32(0x0805B95C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[3]));
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = rt.r[8];
            rt.r[0] +%= rt.r[9];
            abi.write16(rt.r[0] +% 0x18, @truncate(rt.r[3]));
            abi.write8(rt.r[0] +% 0x1A, @truncate(rt.r[4]));
            abi.write8(rt.r[0] +% 0x1B, @truncate(rt.r[4]));
            rt.r[6] = abi.read32(rt.r[13] +% 0x40);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[4]));
            abi.write8(rt.r[6] +% 0x1, @truncate(rt.r[4]));
            abi.write8(rt.r[0] +% 0x1C, @truncate(rt.r[4]));
            rt.r[1] = abi.read32(0x0805B960);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[6] = abi.read32(0x0805B964);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(0x0805B968);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[6] = abi.read32(0x0805B96C);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x90, true);
            abi.write32(rt.r[13] +% 0x40, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x28);
            rt.r[8] +%= rt.r[1];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x90, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[2] = abi.read32(0x0805B93C);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[5], 0xFF);
            rt.r[3] = abi.read32(0x0805B944);
            rt.r[10] = rt.r[3];
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[8] = rt.r[6];
            continue :blk 3;
        },
        3 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1A, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], rt.r[0], true);
            rt.r[3] = abi.read32(0x0805B970);
            rt.r[3] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], 0x6C);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.r[0] = abi.read32(0x0805B974);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(15);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[5]));
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[5]));
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] +%= rt.r[0];
            rt.r[0] = rt.r[9];
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x28);
            rt.r[8] +%= rt.r[1];
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x90, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x0805B93C);
            abi.write32(rt.r[13] +% 0x8, rt.r[2]);
            rt.r[3] = abi.read32(0x0805B978);
            rt.r[8] = rt.r[3];
            rt.r[6] = abi.read32(0x0805B938);
            abi.write32(rt.r[13] +% 0x10, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x28, rt.r[1]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x2C, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write32(rt.r[13] +% 0x30, rt.r[3]);
            rt.r[6] = abi.read32(0x0805B944);
            abi.write32(rt.r[13] +% 0xC, rt.r[6]);
            continue :blk 7;
        },
        7 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1E, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x30);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x2C);
            rt.r[12] = rt.r[2];
            abi.write32(rt.r[13] +% 0x1C, rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write32(rt.r[13] +% 0x20, rt.r[3]);
            rt.r[6] = abi.read32(rt.r[13] +% 0x24);
            rt.r[0] = abi.read32(0x0805B97C);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x34, rt.r[6]);
            rt.r[6] = abi.read32(rt.r[13] +% 0x24);
            rt.r[1] = abi.read32(rt.r[13] +% 0x28);
            rt.r[2] = abi.read32(0x0805B980);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[10] = rt.r[1];
            rt.r[5] = abi.read32(rt.r[13] +% 0x28);
            continue :blk 8;
        },
        8 => {
            abi.fetches(140);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            abi.write32(rt.r[13] +% 0x3C, rt.r[3]);
            rt.r[0] = rt.r[10];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[1] = abi.read32(0x0805B984);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0xB4);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[3] = abi.read32(0x0805B988);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0xA, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0xC, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0xE, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x10, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x12, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x16, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x14, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x1C, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x22, @truncate(rt.r[4]));
            rt.r[2] = abi.read32(0x0805B98C);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[2], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[4]));
            rt.r[1] = rt.r[8];
            rt.r[3] = abi.read16(rt.r[0] +% 0x18);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write16(rt.r[0] +% 0x18, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x6C);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x3C);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = rt.r[8];
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[3] = abi.read32(0x0805B990);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[1] = rt.r[8];
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = rt.r[8];
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0805B994);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = rt.r[8];
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x58);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(0x0805B998);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0805B99C);
            rt.r[0] +%= rt.r[12];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[2] = abi.read32(0x0805B9A0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[1] = rt.r[8];
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0805B9A4);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[1] = rt.r[8];
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0xFF);
            rt.r[3] = abi.read32(rt.r[13] +% 0x18);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x34);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            abi.write32(rt.r[13] +% 0x18, rt.r[3]);
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[12] +%= rt.r[2];
            rt.r[3] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            abi.write32(rt.r[13] +% 0x1C, rt.r[3]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.write32(rt.r[13] +% 0x34, rt.r[1]);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x2, true);
            rt.r[10] +%= rt.r[2];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[9] +%= rt.r[1];
            rt.r[2] = rt.r[9];
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            continue :blk 8;
        },
        10 => {
            abi.fetches(17);
            rt.r[3] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x90, true);
            abi.write32(rt.r[13] +% 0x24, rt.r[3]);
            rt.r[6] = abi.read32(rt.r[13] +% 0x28);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0xA, true);
            abi.write32(rt.r[13] +% 0x28, rt.r[6]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            abi.write32(rt.r[13] +% 0x2C, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x30);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            abi.write32(rt.r[13] +% 0x30, rt.r[1]);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            continue :blk 7;
        },
        12 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0805B9A8);
            rt.r[0] = abi.read32(0x0805B9AC);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 4);
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[2] = abi.read32(0x0805B9B0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0xFF);
            rt.r[2] = abi.read32(0x0805B9A8);
            rt.r[1] = abi.read32(0x0805B9B4);
            rt.r[0] = abi.read32(0x0805B9B8);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 4);
            continue :blk 17;
        },
        16 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[1] = abi.read32(0x0805B9C0);
            rt.r[5] = abi.read32(0x0805B9BC);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.r[14] = 0x0805B8E7;
            rt.g_ret = 0; bios.func_080796C0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 19; }
            if (!rt.recompCalled(0x0805B8E7)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(9);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(9);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 18);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.r[14] = 0x0805B8F5;
            rt.g_ret = 0; bios.func_080796C0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 19; }
            if (!rt.recompCalled(0x0805B8F5)) return;
            continue :blk 21;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            rt.r[2] = abi.read32(0x0805B9BC);
            rt.r[0] = rt.r[13];
            rt.r[14] = 0x0805B8D7;
            rt.g_ret = 0; bios.func_080796C0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 19; }
            if (!rt.recompCalled(0x0805B8D7)) return;
            continue :blk 16;
        },
        21 => {
            abi.fetches(4);
            rt.r[14] = 0x0805B8F9;
            rt.g_ret = 0; clusters_low.func_0801A03C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 19; }
            if (!rt.recompCalled(0x0805B8F9)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0805B9B8);
            rt.r[1] = abi.read32(0x0805B9C4);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x0805B907;
            rt.g_ret = 0; bios.func_080796C0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 19; }
            if (!rt.recompCalled(0x0805B907)) return;
            continue :blk 29;
        },
        25 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 19; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08064448);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806444C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[14] = 0x080643F5;
            rt.g_ret = 0; tail_low.func_0807B44C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 19; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 23;
        },
        27 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 32;
        },
        29 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0805B9B4);
            rt.r[1] = abi.read32(0x0805B9C8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x0805B911;
            rt.g_ret = 0; bios.func_080796C0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 19; }
            if (!rt.recompCalled(0x0805B911)) return;
            continue :blk 33;
        },
        30 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08064450);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[6] = abi.read32(0x08064458);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0806445C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 31;
        },
        31 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFB);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 34;
        },
        32 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 34;
        },
        33 => {
            abi.fetches(10);
            rt.r[13] +%= 0x44;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        34 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0805C284() callconv(.c) void {
    if (!abi.enter(0x0805C284)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[1] = abi.read32(0x0805C2BC);
            rt.r[2] = abi.read16(rt.r[1] +% 0x6);
            rt.r[4] = abi.read16(rt.r[1] +% 0x16);
            abi.setRegNz(&rt.r[3], 0x1F);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write16(rt.r[1] +% 0x16, @truncate(rt.r[0]));
            rt.r[5] = abi.read32(0x0805C2C0);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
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
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 21);
            rt.r[0] = abi.read32(0x0805C2C4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 21);
            rt.r[0] = abi.read32(0x0805C2E8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 6;
        },
        6 => {
            abi.fetches(25);
            abi.write16(rt.r[5] +% 0x2, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0805C3C8);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x10);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0805C3CC);
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[6] = abi.read16(rt.r[3] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[3] +% 0x10, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0805C3D0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[3] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x12, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[3] +% 0x2);
            rt.cpuSub(null, rt.r[2], 0x17, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[3] +% 0x12);
            rt.cpuSub(null, rt.r[1], 0x12, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0805C3D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(5);
            rt.r[6] = abi.read16(rt.r[3] +% 0x12);
            rt.cpuSub(null, rt.r[6], 0x17, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write16(rt.r[3] +% 0x12, @truncate(rt.r[0]));
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[3] +% 0x2);
            rt.cpuSub(null, rt.r[2], 0x17, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        15 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x11);
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            continue :blk 12;
        },
        16 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0805C3D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x0805C3D8);
            rt.r[0] = abi.read16(rt.r[4] +% 0xA);
            rt.r[1] = abi.read16(rt.r[4] +% 0xC);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x11);
            abi.write16(rt.r[3] +% 0x12, @truncate(rt.r[0]));
            continue :blk 17;
        },
        19 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0805C3DC);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[0]));
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            rt.r[5] = abi.read16(rt.r[4] +% 0x1A);
            rt.r[2] = abi.read16(rt.r[4] +% 0x1C);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0805C3DC);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0xD, @truncate(rt.r[0]));
            continue :blk 22;
        },
        22 => {
            abi.fetches(32);
            rt.r[3] = abi.read32(0x0805C3E0);
            rt.r[2] = abi.read32(0x0805C3E4);
            rt.r[6] = abi.read16(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[6] << 1);
            rt.r[6] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xA, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.r[6] = abi.read16(rt.r[4] +% 0x12);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0805C3E8);
            rt.r[0] = abi.read16(rt.r[4] +% 0xA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[4] +% 0xA);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[14] = 0x0805C3C5;
            rt.g_ret = 0; bios.func_080796C8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 26; }
            if (!rt.recompCalled(0x0805C3C5)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 27;
        },
        25 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        27 => {
            abi.fetches(7);
            abi.write16(rt.r[4] +% 0xA, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x0805C408);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1A);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        29 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        30 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[14] = 0x0805C403;
            rt.g_ret = 0; bios.func_080796C8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 26; }
            if (!rt.recompCalled(0x0805C403)) return;
            continue :blk 36;
        },
        31 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 37;
        },
        32 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 26; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08064448);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806444C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[14] = 0x080643F5;
            rt.g_ret = 0; tail_low.func_0807B44C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 26; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 29;
        },
        34 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        35 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 40;
        },
        36 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 37;
        },
        37 => {
            abi.fetches(13);
            abi.write16(rt.r[4] +% 0x1A, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x0805C434);
            rt.r[2] = abi.read32(0x0805C438);
            rt.r[1] = abi.read16(rt.r[2] +% 0xC);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x1C);
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        38 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08064450);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[6] = abi.read32(0x08064458);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0806445C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 39;
        },
        39 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFB);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 43;
        },
        40 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 43;
        },
        41 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[4] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[14] = 0x0805C42F;
            rt.g_ret = 0; bios.func_080796C8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 26; }
            if (!rt.recompCalled(0x0805C42F)) return;
            continue :blk 44;
        },
        42 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 45;
        },
        43 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        44 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 45;
        },
        45 => {
            abi.fetches(7);
            abi.write16(rt.r[4] +% 0xC, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x0805C458);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        46 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1C);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[14] = 0x0805C453;
            rt.g_ret = 0; bios.func_080796C8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 26; }
            if (!rt.recompCalled(0x0805C453)) return;
            continue :blk 48;
        },
        47 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 49;
        },
        48 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 49;
        },
        49 => {
            abi.fetches(9);
            abi.write16(rt.r[4] +% 0x1C, @truncate(rt.r[0]));
            rt.r[6] = abi.read32(0x0805C4D4);
            rt.r[0] = abi.read16(rt.r[6] +% 0xA);
            rt.r[1] = abi.read16(rt.r[6] +% 0xC);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[14] = 0x0805C46D;
            rt.g_ret = 0; low_peel_12.func_0805E95C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 26; }
            if (!rt.recompCalled(0x0805C46D)) return;
            continue :blk 50;
        },
        50 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1A);
            rt.r[1] = abi.read16(rt.r[6] +% 0x1C);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[14] = 0x0805C477;
            rt.g_ret = 0; low_peel_12.func_0805E95C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 26; }
            if (!rt.recompCalled(0x0805C477)) return;
            continue :blk 51;
        },
        51 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(0x0805C4D8);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0805C481;
            rt.g_ret = 0; low_peel_8.func_0805C4E4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 26; }
            if (!rt.recompCalled(0x0805C481)) return;
            continue :blk 52;
        },
        52 => {
            abi.fetches(6);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[14] = 0x0805C489;
            rt.g_ret = 0; low_peel_8.func_0805C4E4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 26; }
            if (!rt.recompCalled(0x0805C489)) return;
            continue :blk 53;
        },
        53 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x0805C4DC);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.r[14] = 0x0805C493;
            rt.g_ret = 0; low_peel_16.func_0805C548();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 26; }
            if (!rt.recompCalled(0x0805C493)) return;
            continue :blk 54;
        },
        54 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.r[14] = 0x0805C49B;
            rt.g_ret = 0; low_peel_16.func_0805C82C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 26; }
            if (!rt.recompCalled(0x0805C49B)) return;
            continue :blk 55;
        },
        55 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.r[14] = 0x0805C4A3;
            rt.g_ret = 0; low_peel_16.func_0805CC24();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 26; }
            if (!rt.recompCalled(0x0805C4A3)) return;
            continue :blk 56;
        },
        56 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[2] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] ^ rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x15, true);
            if (!rt.CPU_Z) {
                continue :blk 58;
            }
            continue :blk 57;
        },
        57 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 58;
            }
            continue :blk 59;
        },
        58 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        59 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0805C4E0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 58;
        },
        else => unreachable,
    }
}

pub fn func_0805C908() callconv(.c) void {
    if (!abi.enter(0x0805C908)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(0x0805C998);
            rt.r[0] = abi.read32(0x0805C99C);
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read32(0x0805C9A0);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[6] << 3);
            rt.r[10] = rt.r[2];
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0805C934);
            abi.setRegNz(&rt.r[1], rt.r[6] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write16(rt.r[1] +% 0x1A, @truncate(rt.r[0]));
            continue :blk 5;
        },
        3 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(0x0805C9A4);
            rt.r[12] = rt.r[4];
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[4], rt.r[0] << 4);
            abi.setRegNz(&rt.r[0], 0x1A);
            rt.r[0] +%= rt.r[9];
            rt.r[8] = rt.r[0];
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0x10;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0xB4);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.r[8] = rt.r[1];
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            abi.setRegNz(&rt.r[2], rt.r[0] << 4);
            continue :blk 11;
        },
        8 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x0805CBA0);
            abi.setRegNz(&rt.r[0], 0xB4);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            continue :blk 12;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(17);
            rt.cpuSub(&rt.r[1], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[1] +%= rt.r[8];
            rt.r[2] = abi.read32(0x0805C9C8);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 8;
        },
        11 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.r[0] +%= rt.r[12];
            rt.r[4] = abi.read32(0x0805CB9C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[8];
            rt.r[4] = abi.read32(0x0805CBA0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(3);
            continue :blk 18;
        },
        14 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read32(0x0805CBA4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x5, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 21;
        },
        18 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x0805CBA0);
            abi.setRegNz(&rt.r[0], 0xB4);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            continue :blk 12;
        },
        19 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], rt.r[3], true);
            if (rt.CPU_C) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x0805CBA0);
            abi.setRegNz(&rt.r[0], 0xB4);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            continue :blk 25;
        },
        23 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = abi.read32(0x0805CBA0);
            abi.setRegNz(&rt.r[0], 0xB4);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            rt.r[1] = abi.read32(0x0805CBA8);
            rt.r[7] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            continue :blk 26;
        },
        24 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0805CBAC);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[2] = abi.read32(0x0805CBB0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[3] = abi.read32(0x0805CBB4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[12] = rt.r[10];
            rt.r[4] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        27 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[7], rt.r[6] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            rt.r[8] = rt.r[9];
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            continue :blk 33;
        },
        28 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0805CBC0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        29 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            continue :blk 30;
        },
        30 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 25;
            }
            continue :blk 36;
        },
        31 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x1A, @truncate(rt.r[5]));
            continue :blk 32;
        },
        32 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 26;
            }
            continue :blk 24;
        },
        33 => {
            abi.fetches(55);
            rt.r[1] = abi.read32(0x0805CBAC);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[3] = abi.read32(0x0805CBB8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[7] = rt.r[12];
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[6], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[3] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xC, true);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[3], true);
            abi.write32(rt.r[13] +% 0xC, rt.r[3]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[7] = abi.read32(rt.r[13] +% 0x8);
            rt.r[7] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[3] = abi.read32(0x0805CBBC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[7] = abi.read32(rt.r[13] +% 0xC);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read32(0x0805CBA4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 28;
        },
        34 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1A, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        35 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1A, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 39;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], rt.r[3], true);
            if (rt.CPU_C) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        37 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3A);
            rt.r[0] +%= rt.r[9];
            rt.r[8] = rt.r[0];
            continue :blk 42;
        },
        38 => {
            abi.fetches(10);
            rt.r[13] +%= 0x10;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        39 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x3A);
            rt.r[3] +%= rt.r[9];
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[7], 0xC);
            continue :blk 43;
        },
        40 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = abi.read32(0x0805CBA0);
            abi.setRegNz(&rt.r[0], 0xB4);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            rt.r[1] = abi.read32(0x0805CBA8);
            rt.r[7] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            continue :blk 44;
        },
        41 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0805CBAC);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[2] = abi.read32(0x0805CBB0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[3] = abi.read32(0x0805CBB4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[12] = rt.r[10];
            rt.r[4] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        42 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[7], true);
            continue :blk 47;
        },
        43 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            continue :blk 48;
        },
        44 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        45 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[7], rt.r[6] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            rt.r[8] = rt.r[9];
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            continue :blk 51;
        },
        46 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0805CBC0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        47 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        48 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        49 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x1A, @truncate(rt.r[5]));
            continue :blk 50;
        },
        50 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 44;
            }
            continue :blk 41;
        },
        51 => {
            abi.fetches(55);
            rt.r[1] = abi.read32(0x0805CBAC);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[3] = abi.read32(0x0805CBB8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[7] = rt.r[12];
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[6], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[3] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xC, true);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[3], true);
            abi.write32(rt.r[13] +% 0xC, rt.r[3]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[7] = abi.read32(rt.r[13] +% 0x8);
            rt.r[7] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[3] = abi.read32(0x0805CBBC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[7] = abi.read32(rt.r[13] +% 0xC);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read32(0x0805CBA4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 46;
        },
        52 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1A, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        53 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1A, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 60;
        },
        54 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] +%= rt.r[8];
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 55;
        },
        55 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 47;
            }
            continue :blk 61;
        },
        56 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            continue :blk 57;
        },
        57 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 48;
            }
            continue :blk 62;
        },
        58 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3A);
            rt.r[0] +%= rt.r[9];
            rt.r[8] = rt.r[0];
            continue :blk 63;
        },
        59 => {
            abi.fetches(10);
            rt.r[13] +%= 0x10;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        60 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x3A);
            rt.r[3] +%= rt.r[9];
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[7], 0xC);
            continue :blk 64;
        },
        61 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 65;
        },
        62 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 38;
        },
        63 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[7], true);
            continue :blk 66;
        },
        64 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            continue :blk 67;
        },
        65 => {
            abi.fetches(3);
            continue :blk 38;
        },
        66 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 69;
            }
            continue :blk 68;
        },
        67 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 71;
            }
            continue :blk 70;
        },
        68 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] +%= rt.r[8];
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 69;
        },
        69 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 66;
            }
            continue :blk 72;
        },
        70 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            continue :blk 71;
        },
        71 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 67;
            }
            continue :blk 73;
        },
        72 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 63;
            }
            continue :blk 74;
        },
        73 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 59;
        },
        74 => {
            abi.fetches(3);
            continue :blk 59;
        },
        else => unreachable,
    }
}

pub fn func_0805CF54() callconv(.c) void {
    if (!abi.enter(0x0805CF54)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x0805CFCC);
            rt.r[0] = abi.read32(0x0805CFD0);
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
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
            abi.fetches(16);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[6] << 2);
            rt.r[0] = abi.read32(0x0805CFD4);
            rt.r[10] = rt.r[0];
            rt.r[2] = abi.read32(0x0805CFD8);
            rt.r[9] = rt.r[2];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x6C);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            rt.r[4] = rt.r[10];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            continue :blk 6;
        },
        4 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[3], rt.r[6] << 2);
            abi.write32(rt.r[13] +% 0x10, rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[9] = rt.r[0];
            rt.r[4] = abi.read32(0x0805D11C);
            rt.r[12] = rt.r[4];
            abi.setRegNz(&rt.r[0], 0xB4);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            rt.r[8] = rt.r[2];
            rt.r[3] = abi.read32(0x0805D120);
            rt.r[10] = rt.r[3];
            abi.setRegNz(&rt.r[0], 0x6C);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            continue :blk 7;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0x14;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.r[0] +%= rt.r[8];
            rt.r[0] +%= rt.r[9];
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.r[0] +%= rt.r[9];
            rt.r[2] = abi.read32(0x0805D124);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[8];
            rt.r[0] +%= rt.r[12];
            rt.r[4] = abi.read8(rt.r[0] +% 0x1);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[1], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[2] = abi.read32(0x0805CFF0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        10 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.r[4] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] +%= rt.r[10];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(3);
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], rt.r[7], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], rt.r[5], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = abi.read32(0x0805D128);
            rt.r[10] = rt.r[2];
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[7], true);
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if (rt.CPU_C) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if (rt.CPU_C) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(22);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(0x0805D128);
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[0], 0x6C);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[3], 0x2);
            rt.r[10] +%= rt.r[3];
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0xB4);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[2] = abi.read32(0x0805D12C);
            rt.r[9] = rt.r[2];
            continue :blk 22;
        },
        18 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x6C);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            rt.r[4] = rt.r[10];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xE, true);
            abi.setRegNz(&rt.r[3], 0x1);
            continue :blk 23;
        },
        19 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 15);
            abi.setRegNz(&rt.r[1], 0x6C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xE, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[5], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 21;
        },
        20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x6C);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            rt.r[4] = abi.read32(0x0805D1E4);
            abi.setRegNz(&rt.r[3], 0x1);
            continue :blk 24;
        },
        21 => {
            abi.fetches(16);
            rt.r[4] = abi.read32(0x0805D1E8);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[5] = abi.read32(0x0805D1EC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0805D1F0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[7], true);
            if (rt.CPU_C) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        22 => {
            abi.fetches(15);
            rt.r[3] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0805D124);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.r[2] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        23 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if (!rt.CPU_C) {
                continue :blk 23;
            }
            continue :blk 19;
        },
        24 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if (!rt.CPU_C) {
                continue :blk 24;
            }
            continue :blk 21;
        },
        25 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], 0x6C);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            rt.r[8] = rt.r[2];
            rt.r[3] = abi.read32(0x0805D1F4);
            rt.r[12] = rt.r[3];
            rt.r[5] = abi.read32(0x0805D1F8);
            rt.r[10] = rt.r[5];
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x0805D1EC);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            continue :blk 29;
        },
        26 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[14] = 0x0805D1D5;
            rt.g_ret = 0; low_peel_12.func_0805D4F0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 31; }
            if (!rt.recompCalled(0x0805D1D5)) return;
            continue :blk 30;
        },
        27 => {
            abi.fetches(29);
            abi.setRegNz(&rt.r[2], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(0x0805D11C);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[0] +%= rt.r[9];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[9];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.r[0] +%= rt.r[12];
            rt.r[0] +%= rt.r[10];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 28;
        },
        28 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 22;
            }
            continue :blk 13;
        },
        29 => {
            abi.fetches(34);
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[2] +%= rt.r[8];
            rt.r[5] = abi.read32(0x0805D1FC);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[5], true);
            abi.write32(rt.r[13] +% 0x10, rt.r[2]);
            rt.r[1] = abi.read32(0x0805D1E8);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[12];
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[9];
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[10];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[5] = abi.read32(rt.r[13] +% 0x10);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], rt.r[7], true);
            if (!rt.CPU_C) {
                continue :blk 29;
            }
            continue :blk 26;
        },
        30 => {
            abi.fetches(10);
            rt.r[13] +%= 0x14;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        33 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        34 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 31; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08064448);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806444C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[14] = 0x080643F5;
            rt.g_ret = 0; tail_low.func_0807B44C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 31; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 33;
        },
        36 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 40;
        },
        38 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08064450);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[6] = abi.read32(0x08064458);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0806445C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 39;
        },
        39 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFB);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 41;
        },
        40 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 41;
        },
        41 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0805D580() callconv(.c) void {
    if (!abi.enter(0x0805D580)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(36);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x44;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            abi.write32(rt.r[13] +% 0x28, rt.r[1]);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            abi.write32(rt.r[13] +% 0x2C, rt.r[2]);
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xC, true);
            abi.write32(rt.r[13] +% 0x30, rt.r[3]);
            rt.r[4] = rt.r[13] +% 0x18;
            rt.r[9] = rt.r[4];
            rt.r[5] = rt.r[13];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1C, true);
            abi.write32(rt.r[13] +% 0x38, rt.r[5]);
            rt.r[7] = rt.r[13] +% 0x10;
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x14, true);
            abi.write32(rt.r[13] +% 0x34, rt.r[0]);
            rt.r[1] = abi.read32(0x0805D98C);
            rt.r[12] = rt.r[1];
            rt.r[2] = abi.read32(0x0805D990);
            rt.r[8] = rt.r[2];
            rt.r[6] = abi.read32(0x0805D994);
            abi.setRegNz(&rt.r[3], 0x8);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[6], true);
            rt.r[10] = rt.r[3];
            continue :blk 1;
        },
        1 => {
            abi.fetches(53);
            rt.r[4] = abi.read32(rt.r[13] +% 0x20);
            abi.setRegNz(&rt.r[3], rt.r[4] << 1);
            rt.r[5] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[4] << 4);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[2], rt.r[4], true);
            rt.r[5] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[5] = abi.read32(rt.r[13] +% 0x2C);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x30);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x6, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.r[2] +%= rt.r[10];
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[3], true);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0805D998);
            rt.r[3] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x18, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(31);
            rt.r[0] = abi.read16(rt.r[7] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] +%= rt.r[12];
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(rt.r[13] +% 0x34);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[2]));
            rt.r[4] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.r[0] = abi.read16(rt.r[7] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] +%= rt.r[12];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[1]));
            rt.r[5] = abi.read32(0x0805D99C);
            abi.write8(rt.r[5] +% 0x1C, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x30);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.r[3] = abi.read32(rt.r[13] +% 0x28);
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            if (!abi.call(low_peel_5.func_0805DBCC, 0x0805D697)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1A, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 3;
        },
        8 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(rt.r[13] +% 0x28);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[5] = abi.read32(rt.r[13] +% 0x30);
            rt.r[0] = abi.read16(rt.r[5] +% 0x2);
            rt.r[2] = abi.read32(rt.r[13] +% 0x34);
            rt.r[1] = abi.read16(rt.r[2] +% 0x2);
            rt.r[2] = abi.read16(rt.r[4] +% 0x2);
            if (!abi.call(low_peel_5.func_0805DBCC, 0x0805D6A9)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            abi.write16(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write32(rt.r[13] +% 0x20, rt.r[3]);
            rt.r[7] = abi.read32(0x0805D9A0);
            rt.r[4] = abi.read32(0x0805D9A4);
            abi.write32(rt.r[13] +% 0x24, rt.r[4]);
            continue :blk 10;
        },
        10 => {
            abi.fetches(99);
            rt.r[3] = abi.read32(0x0805D9A8);
            rt.r[2] = abi.read32(0x0805D9AC);
            rt.r[5] = abi.read32(rt.r[13] +% 0x20);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.r[10] = rt.r[5];
            rt.r[0] = abi.read32(rt.r[13] +% 0x38);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x30);
            rt.r[1] +%= rt.r[10];
            rt.r[4] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read32(rt.r[13] +% 0x20);
            abi.setRegNz(&rt.r[6], rt.r[5] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[6], rt.r[7], true);
            rt.r[5] = abi.read32(rt.r[13] +% 0x28);
            rt.r[5] +%= rt.r[10];
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.r[4] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.r[4] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x10, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x34);
            rt.r[0] +%= rt.r[10];
            rt.r[8] = rt.r[0];
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.r[4] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x14, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0805D9B0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x20);
            abi.setRegNz(&rt.r[4], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            if (!dma.copyVramCheckedCall(0x0805D777)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(224);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x18, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[3] = abi.read32(0x0805D9B4);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            rt.r[4] = abi.read32(rt.r[13] +% 0x20);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.r[9] = rt.r[4];
            rt.r[2] = abi.read32(0x0805D9B8);
            rt.r[2] +%= rt.r[9];
            rt.r[0] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.r[3] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[6] = rt.r[13];
            rt.r[6] +%= rt.r[10];
            rt.r[4] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[2] = abi.read32(0x0805D9BC);
            rt.r[2] +%= rt.r[9];
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[4] = abi.read32(0x0805D9C0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[3] = abi.read32(0x0805D9C4);
            rt.r[3] +%= rt.r[9];
            rt.r[2] = abi.read32(0x0805D9C8);
            rt.r[0] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.r[4] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            rt.r[3] = abi.read32(0x0805D9CC);
            rt.r[3] +%= rt.r[9];
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x58);
            rt.r[1] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] *% rt.r[0]);
            rt.r[8] = rt.r[5];
            rt.r[3] = abi.read32(0x0805D9D0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4, true);
            rt.r[3] +%= rt.r[8];
            abi.write32(rt.r[13] +% 0x3C, rt.r[3]);
            rt.r[5] = abi.read32(0x0805D9D4);
            rt.r[4] = abi.read32(rt.r[13] +% 0x2C);
            rt.r[4] +%= rt.r[10];
            rt.r[3] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[0] = abi.read32(0x0805D9D8);
            rt.r[12] = rt.r[0];
            rt.r[3] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.r[1] +%= rt.r[12];
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x3C);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[3] = abi.read32(0x0805D9D0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x8, true);
            rt.r[3] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[4] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.r[1] +%= rt.r[12];
            rt.r[4] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x8, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            rt.r[5] = abi.read32(0x0805D9D0);
            rt.r[8] +%= rt.r[5];
            rt.r[5] = abi.read32(0x0805D9DC);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.r[1] +%= rt.r[12];
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[8];
            abi.write16(rt.r[3] +% 0x16, @truncate(rt.r[0]));
            rt.r[4] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.r[1] +%= rt.r[12];
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[10] +%= rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x2, true);
            rt.r[10] +%= rt.r[0];
            rt.r[3] = rt.r[10];
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.r[4] = rt.r[8];
            abi.write16(rt.r[4] +% 0x18, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.r[1] +%= rt.r[12];
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x6);
            abi.write16(rt.r[4] +% 0x1A, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x0805D9E0);
            rt.r[4] = abi.read32(rt.r[13] +% 0x20);
            rt.r[9] +%= rt.r[4];
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[9] = rt.r[0];
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x18, true);
            rt.r[2] +%= rt.r[9];
            rt.r[4] = abi.read32(0x0805D9E4);
            rt.r[1] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1C, true);
            rt.r[2] +%= rt.r[9];
            rt.r[1] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.r[9] +%= rt.r[0];
            rt.r[2] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[4] = abi.read32(0x0805D9D0);
            rt.r[9] = rt.r[4];
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.r[5] = rt.r[12];
            rt.r[4] = rt.r[13];
            abi.setRegNz(&rt.r[0], 0xA6);
            rt.r[0] +%= rt.r[9];
            rt.r[12] = rt.r[0];
            rt.r[1] = abi.read32(0x0805D9E8);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[2], 0x76);
            rt.r[2] +%= rt.r[8];
            rt.r[10] = rt.r[2];
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            continue :blk 10;
        },
        14 => {
            abi.fetches(32);
            abi.setRegNz(&rt.r[3], rt.r[7] << 1);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x26, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0xC);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x30, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0xE);
            continue :blk 15;
        },
        15 => {
            abi.fetches(219);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x12);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4E, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x14);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x7E, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0xC);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x88, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0xE);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x9C, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x12);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[12];
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x14);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xE8, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x18);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xF2, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1A);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xFC, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x83);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[2] +%= rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x20);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x58, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x18);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x62, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x6C, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] +%= rt.r[10];
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x20);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[7], 0x4, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(3);
            continue :blk 14;
        },
        17 => {
            abi.fetches(9);
            rt.r[3] = abi.read32(rt.r[13] +% 0x30);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.r[4] = abi.read32(rt.r[13] +% 0x28);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(low_peel_8.func_0805DBE8, 0x0805DBAF)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(8);
            rt.r[5] = abi.read32(rt.r[13] +% 0x30);
            rt.r[1] = abi.read16(rt.r[5] +% 0x2);
            rt.r[2] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(low_peel_8.func_0805DBE8, 0x0805DBBB)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(10);
            rt.r[13] +%= 0x44;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08069B58() callconv(.c) void {
    if (!abi.enter(0x08069B58)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            if (!abi.call(low_peel_2.func_0806A078, 0x08069B69)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.r[10] = rt.r[0];
            rt.cpuSub(null, rt.r[1], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.r[1] = rt.r[10];
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 9;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08069BA8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], 0xFC);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.cpuSub(null, rt.r[4], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[6] +% 0x18);
            rt.cpuSub(null, rt.r[2], 0xDF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        10 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[14] = 0x08069BA3;
            rt.g_ret = 0; hw.func_08069B1C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 13; }
            if (!rt.recompCalled(0x08069BA3)) return;
            continue :blk 14;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_17.func_0806A088, 0x08069BB9)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[4]);
            continue :blk 20;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 22;
        },
        16 => {
            abi.fetches(3);
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        18 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        20 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 31;
        },
        22 => {
            abi.fetches(3);
            continue :blk 9;
        },
        23 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x49, true);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[12] = rt.r[2];
            rt.r[0] = abi.read32(0x08069D80);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(0x08069D84);
            rt.r[8] = rt.r[1];
            continue :blk 32;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 34;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xD0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        26 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; ai.actions.dispatchAiUnitByRole();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 13; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08064448);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806444C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[14] = 0x080643F5;
            rt.g_ret = 0; tail_low.func_0807B44C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 13; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 19;
        },
        28 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        29 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 39;
        },
        30 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_2.func_0806A078, 0x08069BE3)) return;
            continue :blk 40;
        },
        31 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0xE1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 30;
            }
            continue :blk 41;
        },
        32 => {
            abi.fetches(10);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[4] & 0xFF));
            rt.r[2] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[2], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        33 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[5], 0xE);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.r[0] = abi.read32(0x08069C68);
            rt.r[0] = abi.read16(rt.r[0] +% 0x6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08069C6C);
            rt.r[2] = abi.read8(rt.r[6] +% 0x1E);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        35 => {
            abi.fetches(3);
            continue :blk 48;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xD1, true);
            if (!rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 50;
        },
        37 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08064450);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[6] = abi.read32(0x08064458);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0806445C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 38;
        },
        38 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08064454);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFB);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 51;
        },
        39 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 51;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        41 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_2.func_0806A078, 0x08069BD7)) return;
            continue :blk 54;
        },
        42 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[0] +%= rt.r[8];
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[0] +%= rt.r[9];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 55;
        },
        43 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 56;
        },
        44 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.r[1] = abi.read32(0x08069C70);
            continue :blk 57;
        },
        45 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.write8(rt.r[6] +% 0x1D, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[4], 0x3);
            rt.r[0] = abi.read32(0x08069C68);
            rt.r[0] = abi.read16(rt.r[0] +% 0x6);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 3));
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        46 => {
            abi.fetches(3);
            continue :blk 60;
        },
        47 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x49, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x3);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[5] = abi.read32(0x08069D34);
            continue :blk 61;
        },
        48 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], 0x1);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x49, true);
            abi.setRegNz(&rt.r[0], 0x19);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[12] = rt.r[0];
            rt.r[1] = abi.read32(0x08069DEC);
            rt.r[8] = rt.r[1];
            continue :blk 62;
        },
        49 => {
            abi.fetches(3);
            continue :blk 60;
        },
        50 => {
            abi.fetches(3);
            continue :blk 63;
        },
        51 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        52 => {
            abi.fetches(3);
            continue :blk 6;
        },
        53 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[6] +% 0x16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 64;
        },
        54 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 66;
        },
        55 => {
            abi.fetches(6);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.armLsl(rt.r[0], rt.r[4] & 0xFF));
            abi.setRegNz(&rt.r[3], rt.r[3] ^ rt.r[0]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[3]));
            continue :blk 43;
        },
        56 => {
            abi.fetches(3);
            continue :blk 67;
        },
        57 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 1));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 68;
        },
        58 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08069C74);
            continue :blk 69;
        },
        59 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 71;
            }
            continue :blk 70;
        },
        60 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x49, true);
            rt.r[12] = rt.r[7];
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[8] = rt.r[2];
            continue :blk 72;
        },
        61 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[2] = abi.read32(0x08069D38);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 8));
            rt.cpuSub(&rt.r[2], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x72, true);
            if (!rt.CPU_Z) {
                continue :blk 74;
            }
            continue :blk 73;
        },
        62 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[2] = abi.read32(0x08069DF0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[4], 0x1, true);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read8(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.armAsr(rt.r[1], rt.r[4] & 0xFF));
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 76;
            }
            continue :blk 75;
        },
        63 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x49, true);
            rt.r[1] = abi.read8(rt.r[7] +% 0x0);
            rt.r[2] = abi.read32(0x08069E64);
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 77;
        },
        64 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(hw.func_08069B1C, 0x08069BF5)) return;
            continue :blk 78;
        },
        65 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x16, @truncate(rt.r[0]));
            continue :blk 6;
        },
        66 => {
            abi.fetches(3);
            continue :blk 79;
        },
        67 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 81;
            }
            continue :blk 80;
        },
        68 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 45;
        },
        69 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 82;
        },
        70 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[1] = abi.read32(0x08069CCC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[4] & 0xFF));
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 83;
        },
        71 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 85;
            }
            continue :blk 84;
        },
        72 => {
            abi.fetches(10);
            rt.r[0] = rt.r[12];
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[4] & 0xFF));
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 87;
            }
            continue :blk 86;
        },
        73 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.armLsl(rt.r[0], rt.r[4] & 0xFF));
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 74;
            }
            continue :blk 88;
        },
        74 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 61;
            }
            continue :blk 89;
        },
        75 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 8));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x72, true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 91;
            }
            continue :blk 90;
        },
        76 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 92;
        },
        77 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[4] & 0xFF));
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 94;
            }
            continue :blk 93;
        },
        78 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x71);
            continue :blk 9;
        },
        79 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_0806A18C, 0x08069F29)) return;
            continue :blk 95;
        },
        80 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(hw.func_08069B1C, 0x08069EE9)) return;
            continue :blk 96;
        },
        81 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[6] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write8(rt.r[6] +% 0x18, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0xC4, true);
            if (!rt.CPU_Z) {
                continue :blk 98;
            }
            continue :blk 97;
        },
        82 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 71;
        },
        83 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.armLsl(rt.r[0], rt.r[4] & 0xFF));
            abi.setRegNz(&rt.r[1], 0xE4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            continue :blk 69;
        },
        84 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[2] = rt.r[10];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 85;
        },
        85 => {
            abi.fetches(6);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 100;
            }
            continue :blk 99;
        },
        86 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[2] = abi.read32(0x08069ED8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[3], 8));
            rt.r[0] = abi.read8(rt.r[6] +% 0x18);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[0], 0x62);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.armLsl(rt.r[1], rt.r[4] & 0xFF));
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 102;
            }
            continue :blk 101;
        },
        87 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 72;
            }
            continue :blk 103;
        },
        88 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            continue :blk 74;
        },
        89 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[6] +% 0x1D);
            rt.r[2] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 104;
            }
            continue :blk 105;
        },
        90 => {
            abi.fetches(3);
            continue :blk 106;
        },
        91 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 76;
            }
            continue :blk 107;
        },
        92 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 109;
            }
            continue :blk 108;
        },
        93 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 8));
            rt.cpuSub(null, rt.r[0], 0x73, true);
            if (!rt.CPU_Z) {
                continue :blk 106;
            }
            continue :blk 94;
        },
        94 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 77;
            }
            continue :blk 110;
        },
        95 => {
            abi.fetches(3);
            continue :blk 4;
        },
        96 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x50);
            continue :blk 9;
        },
        97 => {
            abi.fetches(3);
            continue :blk 104;
        },
        98 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[6] +% 0x28);
            rt.r[1] = abi.read8(rt.r[6] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(&rt.r[1], rt.r[0], 0x3, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_5.func_08069F44, 0x08069F15)) return;
            continue :blk 111;
        },
        99 => {
            abi.fetches(6);
            rt.r[2] = abi.read8(rt.r[6] +% 0x1D);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1E);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 104;
            }
            continue :blk 112;
        },
        100 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = rt.r[10];
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 104;
        },
        101 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[0]);
            rt.cpuSub(null, rt.r[3], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 87;
            }
            continue :blk 102;
        },
        102 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], rt.r[5] ^ rt.r[1]);
            rt.r[1] = rt.r[12];
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            continue :blk 87;
        },
        103 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[6] +% 0x18);
            rt.cpuSub(null, rt.r[2], 0xC4, true);
            if (!rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 113;
        },
        104 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0xC4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[1] = abi.read8(rt.r[6] +% 0x1E);
            continue :blk 114;
        },
        105 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[6] +% 0x18, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xC2);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = abi.read8(rt.r[7] +% 0x0);
            continue :blk 114;
        },
        106 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(hw.func_08069B1C, 0x08069F31)) return;
            continue :blk 115;
        },
        107 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 76;
        },
        108 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0xC6);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[1] = abi.read8(rt.r[6] +% 0x1C);
            continue :blk 114;
        },
        109 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xD1);
            abi.write8(rt.r[6] +% 0x18, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x11);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            continue :blk 116;
        },
        110 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_2.func_080796E0, 0x08069E53)) return;
            continue :blk 117;
        },
        111 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 118;
        },
        112 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_5.func_08069F90, 0x08069CCB)) return;
            continue :blk 119;
        },
        113 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[7] = abi.read8(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.write8(rt.r[6] +% 0x18, @truncate(rt.r[4]));
            continue :blk 104;
        },
        114 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_5.func_08069F44, 0x08069DE9)) return;
            continue :blk 120;
        },
        115 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x60);
            continue :blk 9;
        },
        116 => {
            abi.fetches(8);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[5], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 116;
            }
            continue :blk 121;
        },
        117 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 123;
            }
            continue :blk 122;
        },
        118 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 79;
        },
        119 => {
            abi.fetches(3);
            continue :blk 47;
        },
        120 => {
            abi.fetches(3);
            continue :blk 9;
        },
        121 => {
            abi.fetches(13);
            abi.write8(rt.r[6] +% 0x14, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.setRegNz(&rt.r[2], 0xC8);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_5.func_08069F44, 0x08069E23)) return;
            continue :blk 124;
        },
        122 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.write8(rt.r[6] +% 0x18, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xB0, true);
            abi.write16(rt.r[6] +% 0x16, @truncate(rt.r[0]));
            continue :blk 6;
        },
        123 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(hw.func_08069B1C, 0x08069E6F)) return;
            continue :blk 125;
        },
        124 => {
            abi.fetches(3);
            continue :blk 9;
        },
        125 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.r[10];
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x70);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_08077C5E() callconv(.c) void {
    if (!abi.enter(0x08077C5E)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 0, 14 });
            rt.r[3] = abi.read32(rt.r[0] +% 0x38);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(13);
            popRegsSeq(&.{ 0 });
            pushRegs(&.{ 4, 5, 6, 7 });
            rt.r[4] = rt.r[8];
            rt.r[5] = rt.r[9];
            rt.r[6] = rt.r[10];
            rt.r[7] = rt.r[11];
            pushRegs(&.{ 4, 5, 6, 7 });
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[0] +% 0x3C);
            if (!abi.call(tail_low.func_08077EA0, 0x08077C6D)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08077EA8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_13.func_08078ADC, 0x08077C91)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08077EAC);
            abi.write32(rt.r[7] +% 0x34, rt.r[0]);
            popRegsSeq(&.{ 0, 1, 2, 3, 4, 5, 6, 7 });
            rt.r[8] = rt.r[0];
            rt.r[9] = rt.r[1];
            rt.r[10] = rt.r[2];
            rt.r[11] = rt.r[3];
            popRegsSeq(&.{ 3 });
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[7] +% 0x22);
            rt.r[1] = abi.read16(rt.r[7] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            rt.r[15] = rt.r[3]; rt.recompReturn(rt.r[3]); return;
        },
        8 => {
            abi.fetches(5);
            abi.write16(rt.r[7] +% 0x22, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x96, true);
            if (!rt.CPU_C) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.r[2] = abi.read8(rt.r[7] +% 0x8);
            rt.r[5] = abi.read32(rt.r[7] +% 0x2C);
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.updateNz(rt.r[1] & rt.r[0]);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            rt.r[6] = abi.read8(rt.r[7] +% 0x8);
            rt.r[5] = abi.read32(rt.r[7] +% 0x2C);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 15;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0xF);
            rt.updateNz(rt.r[1] & rt.r[0]);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.updateNz(rt.r[1] & rt.r[0]);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(7);
            rt.r[9] = rt.r[2];
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_13.func_08078B5C, 0x08077E05)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x50);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 5;
        },
        18 => {
            abi.fetches(3);
            continue :blk 21;
        },
        19 => {
            abi.fetches(8);
            rt.r[10] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[3]);
            rt.r[11] = rt.r[4];
            rt.r[4] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        22 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC7);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        23 => {
            abi.fetches(6);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.updateNz(rt.r[0] & rt.r[3]);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        24 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC7);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        25 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[9];
            continue :blk 14;
        },
        26 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x50);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            continue :blk 15;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[7] +% 0xC, rt.r[0]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        29 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sound.func_08078608, 0x08077CD9)) return;
            continue :blk 37;
        },
        30 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(sound.func_0807861C, 0x08077CED)) return;
            continue :blk 38;
        },
        31 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 40;
        },
        32 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sound.func_08078608, 0x08077E19)) return;
            continue :blk 41;
        },
        33 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[6], 0x7);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.updateNz(rt.r[0] & rt.r[3]);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        34 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.write32(rt.r[7] +% 0x4, rt.r[0]);
            continue :blk 5;
        },
        35 => {
            abi.fetches(5);
            abi.write32(rt.r[7] +% 0x4, rt.r[4]);
            rt.r[0] = abi.read16(rt.r[7] +% 0x22);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x96, true);
            continue :blk 8;
        },
        36 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x10, @truncate(rt.r[0]));
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 44;
        },
        37 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[4] +% 0x34);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 23;
        },
        38 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[5] +% 0xF, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x40);
            abi.write8(rt.r[5] +% 0x13, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x16);
            abi.write8(rt.r[5] +% 0x19, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x6, true);
            abi.write8(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 31;
        },
        39 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[5] +% 0x40);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x80, true);
            if (rt.CPU_C) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        40 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[5] +% 0x19);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        41 => {
            abi.fetches(3);
            continue :blk 49;
        },
        42 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_08077EF4, 0x08077E2D)) return;
            continue :blk 50;
        },
        43 => {
            abi.fetches(6);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC);
            rt.updateNz(rt.r[0] & rt.r[3]);
            if (rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 51;
        },
        44 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            continue :blk 37;
        },
        45 => {
            abi.fetches(4);
            rt.r[1] = abi.read8(rt.r[5] +% 0x7);
            continue :blk 52;
        },
        46 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.write32(rt.r[5] +% 0x40, rt.r[2]);
            rt.cpuSub(null, rt.r[1], 0xBD, true);
            if (!rt.CPU_C) {
                continue :blk 52;
            }
            continue :blk 53;
        },
        47 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x17);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 54;
        },
        48 => {
            abi.fetches(4);
            rt.r[3] = rt.r[10];
            rt.r[4] = rt.r[11];
            continue :blk 21;
        },
        49 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[4] +% 0x34);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 25;
        },
        50 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 55;
        },
        51 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            if (!rt.CPU_N) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        52 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xCF, true);
            if (!rt.CPU_C) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        53 => {
            abi.fetches(3);
            abi.write8(rt.r[5] +% 0x7, @truncate(rt.r[1]));
            continue :blk 52;
        },
        54 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 61;
            }
            continue :blk 60;
        },
        55 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 43;
        },
        56 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 57;
        },
        57 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 63;
            }
            continue :blk 62;
        },
        58 => {
            abi.fetches(10);
            rt.r[0] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[0] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xCF, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(tail_low.func_08077EA0, 0x08077D2F)) return;
            continue :blk 64;
        },
        59 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xB0, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 66;
            }
            continue :blk 65;
        },
        60 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x1C, @truncate(rt.r[0]));
            continue :blk 48;
        },
        61 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1A);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[5] +% 0x1A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x40, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            if (!rt.CPU_N) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        62 => {
            abi.fetches(9);
            rt.r[0] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[0] +% 0x30);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x9);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(tail_low.func_08077EA0, 0x08077E5F)) return;
            continue :blk 69;
        },
        63 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            if (!abi.call(clusters_low.func_080781B4, 0x08077E75)) return;
            continue :blk 70;
        },
        64 => {
            abi.fetches(3);
            continue :blk 31;
        },
        65 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xB1, true);
            abi.write8(rt.r[7] +% 0xA, @truncate(rt.r[0]));
            rt.r[3] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[3] +% 0x34);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[3] = abi.read32(rt.r[3] +% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(tail_low.func_08077EA0, 0x08077D4B)) return;
            continue :blk 71;
        },
        66 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08077EA4);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x80, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[0]));
            continue :blk 31;
        },
        67 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], rt.r[1] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            continue :blk 72;
        },
        68 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[1], true);
            continue :blk 72;
        },
        69 => {
            abi.fetches(8);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 49;
        },
        70 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 49;
        },
        71 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 73;
        },
        72 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[5] +% 0x17);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 6));
            rt.r[0] = abi.read8(rt.r[5] +% 0x16);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 74;
        },
        73 => {
            abi.fetches(3);
            continue :blk 31;
        },
        74 => {
            abi.fetches(7);
            abi.write8(rt.r[5] +% 0x16, @truncate(rt.r[2]));
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[5] +% 0x18);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 76;
            }
            continue :blk 75;
        },
        75 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0xC);
            continue :blk 77;
        },
        76 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x3);
            continue :blk 77;
        },
        77 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 48;
        },
        else => unreachable,
    }
}

pub fn func_08078D70() callconv(.c) void {
    if (!abi.enter(0x08078D70)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x20;
            rt.r[0] = abi.read32(0x08078D90);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            abi.write8(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.write8(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[4] = abi.read32(rt.r[0] +% 0x1C);
            continue :blk 4;
        },
        4 => {
            abi.fetches(12);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x1, true);
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[2], 0x40);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.r[6] = rt.r[9];
            rt.r[4] = rt.r[8];
            rt.cpuSub(null, rt.r[6], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08078DF4);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[7] = abi.read32(0x08078DF8);
            rt.r[2] = abi.read32(0x08078DFC);
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            continue :blk 4;
        },
        11 => {
            abi.fetches(10);
            rt.r[13] +%= 0x20;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(6);
            abi.write32(rt.r[13] +% 0xC, rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xB, true);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            continue :blk 19;
        },
        15 => {
            abi.fetches(3);
            continue :blk 20;
        },
        16 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08078DDC);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[7] = abi.read32(0x08078DE0);
            rt.r[2] = abi.read32(0x08078DE4);
            abi.write32(rt.r[13] +% 0xC, rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            continue :blk 19;
        },
        17 => {
            abi.fetches(3);
            continue :blk 20;
        },
        18 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08078E14);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[7] = abi.read32(0x08078E18);
            rt.r[2] = abi.read32(0x08078E1C);
            abi.write32(rt.r[13] +% 0xC, rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            continue :blk 19;
        },
        19 => {
            abi.fetches(12);
            abi.write32(rt.r[13] +% 0x14, rt.r[2]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08078E7C);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[7] = abi.read32(0x08078E80);
            rt.r[2] = abi.read32(0x08078E84);
            continue :blk 14;
        },
        21 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[3], 0x40);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x1, true);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[2], 0x40);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.write32(rt.r[13] +% 0x1C, rt.r[3]);
            if (!abi.call(low_peel_9.func_08078D08, 0x08078E6B)) return;
            continue :blk 27;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(low_peel_9.func_08078CB8, 0x08078F57)) return;
            continue :blk 28;
        },
        25 => {
            abi.fetches(15);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x1, true);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[2], 0x40);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x1, true);
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[2], 0x40);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(5);
            rt.r[3] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuSub(null, rt.r[6], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        28 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 34;
        },
        29 => {
            abi.fetches(3);
            continue :blk 35;
        },
        30 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 36;
        },
        31 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0xB);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        33 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            continue :blk 41;
        },
        34 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 7;
        },
        35 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        36 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0xFC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x7);
            abi.write8(rt.r[4] +% 0xB, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        38 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[4] +% 0xB);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0xB, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 48;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        41 => {
            abi.fetches(11);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        42 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        43 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 57;
        },
        44 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 58;
        },
        45 => {
            abi.fetches(13);
            rt.r[2] = abi.read8(rt.r[4] +% 0xC);
            rt.r[1] = abi.read8(rt.r[4] +% 0xA);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[4] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 59;
        },
        46 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 47;
        },
        47 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_9.func_08078D08, 0x08078FB5)) return;
            continue :blk 60;
        },
        48 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            continue :blk 31;
        },
        49 => {
            abi.fetches(3);
            continue :blk 61;
        },
        50 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1F);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 33;
        },
        51 => {
            abi.fetches(3);
            continue :blk 61;
        },
        52 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[4] +% 0x24);
            rt.r[0] = abi.read32(rt.r[4] +% 0x28);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 63;
            }
            continue :blk 62;
        },
        53 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x40);
            continue :blk 54;
        },
        54 => {
            abi.fetches(3);
            abi.write8(rt.r[4] +% 0x1A, @truncate(rt.r[0]));
            continue :blk 64;
        },
        55 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 56;
            }
            continue :blk 65;
        },
        56 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        57 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0807915C);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[0] & ~rt.r[2]);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1B);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 69;
            }
            continue :blk 68;
        },
        58 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[4] +% 0x7);
            abi.write32(rt.r[13] +% 0x18, rt.r[2]);
            continue :blk 38;
        },
        59 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 35;
        },
        60 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 71;
            }
            continue :blk 70;
        },
        61 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 41;
        },
        62 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(0x08078EE0);
            rt.r[2] = abi.read32(rt.r[4] +% 0x24);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x4);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0xC);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.write32(rt.r[4] +% 0x28, rt.r[2]);
            continue :blk 63;
        },
        63 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 73;
            }
            continue :blk 72;
        },
        64 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[4] +% 0xB, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x1, true);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[1], 0x40);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 75;
            }
            continue :blk 74;
        },
        65 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080790C4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x3F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 77;
            }
            continue :blk 76;
        },
        66 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x20);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 78;
        },
        67 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[13] +% 0x10);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 78;
        },
        68 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08079160);
            rt.r[1] = abi.read8(rt.r[4] +% 0x9);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x80);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 79;
        },
        69 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read8(rt.r[4] +% 0x9);
            abi.setRegNz(&rt.r[1], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x80);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 80;
        },
        70 => {
            abi.fetches(10);
            rt.r[0] = abi.read8(rt.r[4] +% 0x9);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 81;
            }
            continue :blk 45;
        },
        71 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 83;
            }
            continue :blk 82;
        },
        72 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.write8(rt.r[4] +% 0x1A, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            continue :blk 64;
        },
        73 => {
            abi.fetches(6);
            rt.r[2] = rt.r[10];
            abi.write8(rt.r[4] +% 0x1A, @truncate(rt.r[2]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            continue :blk 64;
        },
        74 => {
            abi.fetches(3);
            continue :blk 84;
        },
        75 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0x9, @truncate(rt.r[2]));
            continue :blk 38;
        },
        76 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.r[1] = abi.read32(0x080790C8);
            continue :blk 85;
        },
        77 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x7F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 86;
        },
        78 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x21, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[4] +% 0x1A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 43;
        },
        79 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x1A);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7F);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[4] +% 0x1A, @truncate(rt.r[0]));
            continue :blk 34;
        },
        80 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 87;
        },
        81 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[4] +% 0x7);
            continue :blk 88;
        },
        82 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x19);
            abi.write8(rt.r[4] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            continue :blk 88;
        },
        83 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 90;
            }
            continue :blk 89;
        },
        84 => {
            abi.fetches(12);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x5);
            abi.write8(rt.r[4] +% 0xB, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 91;
            }
            continue :blk 92;
        },
        85 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 56;
        },
        86 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read32(0x080790E8);
            continue :blk 85;
        },
        87 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 34;
        },
        88 => {
            abi.fetches(3);
            abi.write8(rt.r[4] +% 0xB, @truncate(rt.r[0]));
            continue :blk 38;
        },
        89 => {
            abi.fetches(12);
            rt.r[0] = abi.read8(rt.r[4] +% 0x9);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.r[2] = abi.read8(rt.r[4] +% 0x19);
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 93;
            }
            continue :blk 91;
        },
        90 => {
            abi.fetches(10);
            rt.r[0] = abi.read8(rt.r[4] +% 0x9);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read8(rt.r[4] +% 0xA);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_C) {
                continue :blk 94;
            }
            continue :blk 84;
        },
        91 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 96;
            }
            continue :blk 95;
        },
        92 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[4] +% 0xA);
            abi.write8(rt.r[4] +% 0x9, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 97;
        },
        93 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[4] +% 0x5);
            continue :blk 88;
        },
        94 => {
            abi.fetches(3);
            rt.r[0] = abi.read8(rt.r[4] +% 0x4);
            continue :blk 88;
        },
        95 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xFC);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 45;
        },
        96 => {
            abi.fetches(11);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 82;
            }
            continue :blk 98;
        },
        97 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[4] +% 0x5);
            abi.write32(rt.r[13] +% 0x18, rt.r[2]);
            continue :blk 38;
        },
        98 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            continue :blk 82;
        },
        else => unreachable,
    }
}

pub fn func_0807B98C() callconv(.c) void {
    if (!abi.enter(0x0807B98C)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.r[10] = rt.r[2];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 5;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[3] +% 0x4);
            rt.r[0] = abi.read32(rt.r[4] +% 0x4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0807B9E4);
            continue :blk 5;
        },
        21 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 26;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 28;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 9;
        },
        29 => {
            abi.fetches(14);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            ldmRegs(0, &.{ 2, 5, 6 });
            stmRegs(1, &.{ 2, 5, 6 });
            ldmRegs(0, &.{ 2, 5 });
            stmRegs(1, &.{ 2, 5 });
            rt.r[0] = abi.read32(rt.r[3] +% 0x4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[6] = rt.r[10];
            abi.write32(rt.r[6] +% 0x4, rt.r[0]);
            continue :blk 31;
        },
        30 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[3] +% 0x8);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[4] +% 0x8);
            rt.r[8] = rt.r[1];
            rt.r[6] = abi.read32(rt.r[3] +% 0xC);
            rt.r[7] = abi.read32(rt.r[3] +% 0x10);
            rt.r[0] = abi.read32(rt.r[4] +% 0xC);
            rt.r[1] = abi.read32(rt.r[4] +% 0x10);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[8];
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(3);
            rt.r[0] = rt.r[10];
            continue :blk 5;
        },
        32 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(rt.r[3] +% 0x4);
            rt.r[12] = rt.r[3];
            rt.r[4] = abi.read32(rt.r[4] +% 0x4);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            rt.cpuSub(null, rt.r[9], rt.r[8], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[9], rt.r[8], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        36 => {
            abi.fetches(6);
            rt.r[3] = rt.r[9];
            rt.r[4] = rt.r[8];
            rt.cpuSub(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[8] = rt.r[3];
            continue :blk 40;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[8], rt.r[9], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        38 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            continue :blk 43;
        },
        39 => {
            abi.fetches(5);
            rt.r[9] = rt.r[8];
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 43;
        },
        40 => {
            abi.fetches(26);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(&rt.r[5], 0, rt.r[5], true);
            rt.r[8] +%= rt.r[5];
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[5], rt.r[1] << 31);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[4] >> 1);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[5] = rt.r[8];
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 44;
        },
        41 => {
            abi.fetches(6);
            rt.r[0] = rt.r[8];
            rt.r[1] = rt.r[9];
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[9] = rt.r[0];
            continue :blk 45;
        },
        42 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[12], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        43 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(rt.r[3] +% 0x4);
            rt.r[12] = rt.r[3];
            rt.r[4] = abi.read32(rt.r[4] +% 0x4);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            continue :blk 42;
        },
        44 => {
            abi.fetches(3);
            rt.r[8] = rt.r[9];
            continue :blk 37;
        },
        45 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[9] +%= rt.r[2];
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[6]);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[5], rt.r[7] << 31);
            abi.setRegNz(&rt.r[4], rt.r[6] >> 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.setRegNz(&rt.r[1], rt.r[7] >> 1);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[7], rt.r[7] | rt.r[1]);
            rt.r[3] = rt.r[9];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 48;
        },
        46 => {
            abi.fetches(5);
            rt.r[2] = rt.r[12];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        47 => {
            abi.fetches(14);
            rt.r[0] = rt.r[12];
            rt.r[1] = rt.r[10];
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[2] = rt.r[9];
            abi.write32(rt.r[1] +% 0x8, rt.r[2]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.r[4] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[3], true);
            rt.cpuAdc(&rt.r[7], rt.r[7], rt.r[4], true);
            rt.r[4] = rt.r[10];
            abi.write32(rt.r[4] +% 0xC, rt.r[6]);
            abi.write32(rt.r[4] +% 0x10, rt.r[7]);
            continue :blk 51;
        },
        48 => {
            abi.fetches(4);
            rt.r[9] = rt.r[8];
            continue :blk 42;
        },
        49 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_5.func_0807CEF8, 0x0807BB05)) return;
            continue :blk 52;
        },
        50 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuSbc(&rt.r[3], rt.r[3], rt.r[1], true);
            continue :blk 53;
        },
        51 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[5] = rt.r[10];
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[5] +% 0x10);
            rt.r[0] = abi.read32(0x0807BBF4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 31;
            }
            continue :blk 54;
        },
        52 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(rt.r[13] +% 0x0);
            rt.r[5] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.cpuAdc(&rt.r[3], rt.r[3], rt.r[5], true);
            continue :blk 53;
        },
        53 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        54 => {
            abi.fetches(22);
            rt.r[4] = abi.read32(rt.r[5] +% 0xC);
            rt.r[5] = abi.read32(rt.r[5] +% 0x10);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[6], rt.r[5] << 31);
            rt.r[8] = rt.r[6];
            abi.setRegNz(&rt.r[6], rt.r[4] >> 1);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[6]);
            abi.setRegNz(&rt.r[3], rt.r[5] >> 1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            rt.r[2] = rt.r[10];
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            abi.write32(rt.r[2] +% 0x10, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            continue :blk 31;
        },
        55 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.r[10];
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[4] = rt.r[9];
            abi.write32(rt.r[1] +% 0x8, rt.r[4]);
            rt.r[5] = rt.r[10];
            abi.write32(rt.r[5] +% 0xC, rt.r[2]);
            abi.write32(rt.r[5] +% 0x10, rt.r[3]);
            continue :blk 57;
        },
        56 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[6] = rt.r[10];
            abi.write32(rt.r[6] +% 0x4, rt.r[0]);
            rt.r[0] = rt.r[9];
            abi.write32(rt.r[6] +% 0x8, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(low_peel_5.func_0807CEF8, 0x0807BB47)) return;
            continue :blk 58;
        },
        57 => {
            abi.fetches(8);
            rt.r[4] = rt.r[10];
            rt.r[2] = abi.read32(rt.r[4] +% 0xC);
            rt.r[3] = abi.read32(rt.r[4] +% 0x10);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 31));
            continue :blk 59;
        },
        58 => {
            abi.fetches(5);
            rt.r[2] = rt.r[10];
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            abi.write32(rt.r[2] +% 0x10, rt.r[1]);
            continue :blk 57;
        },
        59 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdc(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.r[0] = abi.read32(0x0807BB94);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 51;
            }
            continue :blk 60;
        },
        60 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 61;
        },
        61 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 51;
            }
            continue :blk 62;
        },
        62 => {
            abi.fetches(20);
            rt.r[5] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[5] +% 0xC);
            rt.r[1] = abi.read32(rt.r[5] +% 0x10);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 31);
            abi.setRegNz(&rt.r[2], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[6] = rt.r[10];
            abi.write32(rt.r[6] +% 0xC, rt.r[0]);
            abi.write32(rt.r[6] +% 0x10, rt.r[1]);
            rt.r[2] = abi.read32(rt.r[6] +% 0x8);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            abi.write32(rt.r[6] +% 0x8, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[2], 31));
            continue :blk 59;
        },
        else => unreachable,
    }
}

pub fn func_0807BC60() callconv(.c) void {
    if (!abi.enter(0x0807BC60)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x74;
            abi.write32(rt.r[13] +% 0x3C, rt.r[0]);
            abi.write32(rt.r[13] +% 0x40, rt.r[1]);
            abi.write32(rt.r[13] +% 0x44, rt.r[2]);
            abi.write32(rt.r[13] +% 0x48, rt.r[3]);
            rt.r[0] = rt.r[13] +% 0x3C;
            rt.r[1] = rt.r[13];
            if (!abi.call(low_peel_13.func_0807B8B4, 0x0807BC7D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x44;
            rt.r[4] = rt.r[13] +% 0x14;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_13.func_0807B8B4, 0x0807BC87)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[8] = rt.r[13];
            rt.r[0] = rt.r[13] +% 0x28;
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            rt.cpuSub(&rt.r[1], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 31);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[0] = rt.r[13];
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(low_peel_13.func_0807B76C, 0x0807BEEB)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            continue :blk 13;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(8);
            rt.r[13] +%= 0x74;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        13 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            rt.cpuSub(&rt.r[1], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 31);
            abi.write32(rt.r[13] +% 0x18, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 9;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(3);
            continue :blk 6;
        },
        23 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0807BCE4);
            continue :blk 9;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 27;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 23;
        },
        28 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 29;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 6;
        },
        30 => {
            abi.fetches(5);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x4);
            continue :blk 13;
        },
        31 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x4);
            continue :blk 13;
        },
        35 => {
            abi.fetches(22);
            rt.r[4] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[4] +% 0xC);
            rt.r[1] = abi.read32(rt.r[4] +% 0x10);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.write32(rt.r[13] +% 0x4C, rt.r[1]);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write32(rt.r[13] +% 0x50, rt.r[5]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.write32(rt.r[13] +% 0x54, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x58, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_9.func_0807CE88, 0x0807BD55)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(10);
            abi.write32(rt.r[13] +% 0x5C, rt.r[0]);
            abi.write32(rt.r[13] +% 0x60, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x54);
            rt.r[1] = abi.read32(rt.r[13] +% 0x58);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_9.func_0807CE88, 0x0807BD65)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4C);
            rt.r[3] = abi.read32(rt.r[13] +% 0x50);
            if (!abi.call(low_peel_9.func_0807CE88, 0x0807BD75)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x54);
            rt.r[1] = abi.read32(rt.r[13] +% 0x58);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4C);
            rt.r[3] = abi.read32(rt.r[13] +% 0x50);
            if (!abi.call(low_peel_9.func_0807CE88, 0x0807BD85)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(14);
            abi.write32(rt.r[13] +% 0x64, rt.r[0]);
            abi.write32(rt.r[13] +% 0x68, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x6C, rt.r[1]);
            abi.write32(rt.r[13] +% 0x70, rt.r[2]);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.cpuAdc(&rt.r[3], rt.r[3], rt.r[5], true);
            rt.cpuSub(null, rt.r[7], rt.r[3], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(6);
            rt.r[5] = abi.read32(0x0807BEFC);
            rt.r[4] = abi.read32(0x0807BEF8);
            abi.write32(rt.r[13] +% 0x6C, rt.r[4]);
            abi.write32(rt.r[13] +% 0x70, rt.r[5]);
            continue :blk 43;
        },
        42 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 43;
            }
            continue :blk 41;
        },
        43 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x5C);
            rt.r[1] = abi.read32(rt.r[13] +% 0x60);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            rt.cpuAdc(&rt.r[7], rt.r[7], rt.r[1], true);
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        44 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x60);
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        45 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = abi.read32(rt.r[13] +% 0x6C);
            rt.r[5] = abi.read32(rt.r[13] +% 0x70);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdc(&rt.r[5], rt.r[5], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x6C, rt.r[4]);
            abi.write32(rt.r[13] +% 0x70, rt.r[5]);
            continue :blk 47;
        },
        46 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 47;
            }
            continue :blk 45;
        },
        47 => {
            abi.fetches(33);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x64);
            rt.r[1] = abi.read32(rt.r[13] +% 0x68);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdc(&rt.r[5], rt.r[5], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x6C);
            rt.r[2] = abi.read32(rt.r[13] +% 0x70);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdc(&rt.r[5], rt.r[5], rt.r[2], true);
            rt.r[0] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[0] +% 0x8);
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x30, rt.r[2]);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[1], rt.r[1] ^ rt.r[0]);
            rt.cpuSub(&rt.r[0], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            abi.write32(rt.r[13] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            abi.write32(rt.r[13] +% 0x30, rt.r[2]);
            rt.r[0] = abi.read32(0x0807BF00);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        48 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[9] = rt.r[1];
            rt.r[8] = rt.r[0];
            rt.r[12] = rt.r[2];
            continue :blk 50;
        },
        49 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807BF04);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        50 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[12] +%= rt.r[2];
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        51 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.r[9] = rt.r[1];
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read32(rt.r[13] +% 0x30);
            rt.r[12] = rt.r[2];
            continue :blk 55;
        },
        52 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xFF);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[1], 0x80, true);
            if (!rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        53 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[3], rt.r[7] << 31);
            abi.setRegNz(&rt.r[2], rt.r[6] >> 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[7] >> 1);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[7]);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            continue :blk 54;
        },
        54 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[3], rt.r[5] << 31);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[5] >> 1);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], rt.r[8], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 50;
            }
            continue :blk 58;
        },
        55 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[12] +%= rt.r[0];
            abi.setRegNz(&rt.r[3], rt.r[4] >> 31);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[7]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 59;
        },
        56 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 61;
        },
        57 => {
            abi.fetches(8);
            abi.write32(rt.r[13] +% 0x34, rt.r[4]);
            abi.write32(rt.r[13] +% 0x38, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[2] = rt.r[10];
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[13] +% 0x28;
            continue :blk 9;
        },
        58 => {
            abi.fetches(4);
            rt.r[0] = rt.r[12];
            abi.write32(rt.r[13] +% 0x30, rt.r[0]);
            continue :blk 49;
        },
        59 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 60;
        },
        60 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[3], rt.r[6] >> 31);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], rt.r[8], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 55;
            }
            continue :blk 62;
        },
        61 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        62 => {
            abi.fetches(4);
            rt.r[1] = rt.r[12];
            abi.write32(rt.r[13] +% 0x30, rt.r[1]);
            continue :blk 52;
        },
        63 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 64;
        },
        64 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdc(&rt.r[5], rt.r[5], rt.r[1], true);
            continue :blk 57;
        },
        else => unreachable,
    }
}


test "low_peel_18 exports are callable" {
    try std.testing.expect(@TypeOf(func_0807BC60) == fn () callconv(.c) void);
}
