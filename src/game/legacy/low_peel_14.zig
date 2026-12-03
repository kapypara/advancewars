//! Low-ROM (< 0x08080000) block-peeled wave 14 (251..500 reachable lines, first 87).

const std = @import("std");
const rt = @import("runtime");
const ui = @import("../ui.zig");
const abi = @import("../abi.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const clusters_low_2 = @import("clusters_low_2.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hw = @import("../hw.zig");
const low_peel_1 = @import("low_peel_1.zig");
const low_peel_10 = @import("low_peel_10.zig");
const low_peel_12 = @import("low_peel_12.zig");
const low_peel_13 = @import("low_peel_13.zig");
const low_peel_17 = @import("low_peel_17.zig");
const low_peel_19 = @import("low_peel_19.zig");
const low_peel_2 = @import("low_peel_2.zig");
const low_peel_3 = @import("low_peel_3.zig");
const low_peel_5 = @import("low_peel_5.zig");
const low_peel_6 = @import("low_peel_6.zig");
const low_peel_8 = @import("low_peel_8.zig");
const low_peel_9 = @import("low_peel_9.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const menu = @import("../menu.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
const tail_low = @import("tail_low.zig");
const unit = @import("../unit.zig");
const turn = @import("../turn.zig");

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

pub fn func_08000340() callconv(.c) void {
    if (!abi.enter(0x08000340)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x8;
            rt.r[4] = abi.read32(0x08000390);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x50, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[2] +% 0x6, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            if (!abi.call(low_peel_1.func_0800199C, 0x0800035D)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x50, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[2] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_080036F0, 0x08000361)) return;
            continue :blk 10;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x5A, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x5A);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(campaign.save_flags.func_0803F2BC, 0x0800042F)) return;
            continue :blk 15;
        },
        9 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[1] +% 0xC, rt.r[0]);
            if (!abi.call(menu.func_08003778, 0x0800036B)) return;
            continue :blk 16;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080003F8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 19;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0800048C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 22;
        },
        15 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08000454);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xF);
            if (!hw.fillTileRectCall(0x08000445)) return;
            continue :blk 23;
        },
        16 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x76, 0x08000371)) return;
            continue :blk 1;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        19 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080003FC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x46);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(campaign.legacy_wrap.func_0803F244, 0x080003E5)) return;
            continue :blk 28;
        },
        20 => {
            abi.fetches(3);
            continue :blk 29;
        },
        21 => {
            abi.fetches(3);
            continue :blk 9;
        },
        22 => {
            abi.fetches(23);
            rt.r[1] = abi.read32(0x08000490);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08000494);
            abi.setRegNz(&rt.r[1], 0x41);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[4] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08000498);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0800049C);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            if (!abi.call(unit.legacy_wrap.func_08021DF8, 0x0800048B)) return;
            continue :blk 30;
        },
        23 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08000449)) return;
            continue :blk 31;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        25 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[2] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        26 => {
            abi.fetches(3);
            continue :blk 9;
        },
        27 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08000418);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            continue :blk 36;
        },
        28 => {
            abi.fetches(3);
            continue :blk 9;
        },
        29 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x28);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(low_peel_1.func_0800198C, 0x080004A9)) return;
            continue :blk 37;
        },
        30 => {
            abi.fetches(3);
            continue :blk 9;
        },
        31 => {
            abi.fetches(4);
            if (!abi.call(menu.func_08003764, 0x0800044D)) return;
            continue :blk 38;
        },
        32 => {
            abi.fetches(3);
            continue :blk 9;
        },
        33 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x080003E8);
            rt.r[3] = abi.read32(0x080003EC);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080003F0);
            rt.r[4] = abi.read32(0x080003F4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x3C);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            continue :blk 12;
        },
        34 => {
            abi.fetches(3);
            continue :blk 9;
        },
        35 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x32);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            continue :blk 9;
        },
        36 => {
            abi.fetches(6);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 39;
        },
        37 => {
            abi.fetches(4);
            if (!abi.call(menu.func_080036C8, 0x080004AD)) return;
            continue :blk 40;
        },
        38 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x08000453)) return;
            continue :blk 41;
        },
        39 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            continue :blk 9;
        },
        40 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(low_peel_1.func_080001FC, 0x080004B3)) return;
            continue :blk 9;
        },
        41 => {
            abi.fetches(3);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0800060E() callconv(.c) void {
    if (!abi.enter(0x0800060E)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0]);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], rt.r[0]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(map.legacy_wrap.func_08020D14, 0x0800067F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x6);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x080006BC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08000764);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(func_080085A4, 0x080006C5)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(menu.func_0800856C, 0x0800075F)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x080007A8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(func_080082C8, 0x0800069D)) return;
            continue :blk 18;
        },
        13 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08000740);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(low_peel_6.func_08000874, 0x08000763)) return;
            continue :blk 23;
        },
        16 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[0]);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        18 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.redrawFullViewportTerrain, 0x080006A1)) return;
            continue :blk 26;
        },
        19 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x08000713)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x08000744);
            continue :blk 27;
        },
        21 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6A, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[8] = rt.r[1];
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x3F);
            rt.r[3] = abi.read16(rt.r[3] +% 0x24);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            if (!abi.call(ui.menus.spawnMapAnimSlotProc, 0x080006E9)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        23 => {
            abi.fetches(3);
            continue :blk 17;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(low_peel_1.func_080001FC, 0x08000795)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080007A8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6A, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(unit.legacy_wrap.func_08021DF8, 0x080006A5)) return;
            continue :blk 32;
        },
        27 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x59, true);
            abi.setRegNz(&rt.r[1], 0xC);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x31, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 33;
        },
        28 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[4]);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 29;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 13;
        },
        30 => {
            abi.fetches(4);
            if (!abi.call(sound.func_0803D880, 0x080007A7)) return;
            continue :blk 34;
        },
        31 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        32 => {
            abi.fetches(3);
            continue :blk 29;
        },
        33 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(menu.func_08004B08, 0x0800073D)) return;
            continue :blk 37;
        },
        34 => {
            abi.fetches(3);
            continue :blk 36;
        },
        35 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            if (!sound.playSfxCall(rt.asrConst(rt.r[0], 16), 0x080007BB)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08000814);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = abi.read8(rt.r[3] +% 0x11);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(3);
            continue :blk 17;
        },
        38 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.write8(rt.r[3] +% 0x11, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 40;
        },
        39 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0800081C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read16(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 42;
        },
        40 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000818);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 39;
        },
        41 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        42 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08000820);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08000824);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 43;
        },
        43 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000828);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 44;
        },
        44 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        45 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(low_peel_1.func_080001FC, 0x08000813)) return;
            continue :blk 47;
        },
        46 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08000840);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        47 => {
            abi.fetches(3);
            continue :blk 41;
        },
        48 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write8(rt.r[0] +% 0x7, @truncate(rt.r[4]));
            continue :blk 50;
        },
        49 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        50 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(low_peel_1.func_080001FC, 0x08000859)) return;
            continue :blk 53;
        },
        51 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 50;
        },
        52 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x08000870);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            continue :blk 41;
        },
        53 => {
            abi.fetches(3);
            continue :blk 41;
        },
        else => unreachable,
    }
}

pub fn func_08000AC4() callconv(.c) void {
    if (!abi.enter(0x08000AC4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[6] = abi.read32(0x08000C1C);
            rt.r[1] = abi.read32(0x08000C20);
            abi.write32(rt.r[6] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9C, true);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(state.legacy_wrap.func_08035240, 0x08000AFB)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xB0);
            if (!abi.call(low_peel_1.func_08000D34, 0x08000AE5)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x08000C28);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(0x08000C2C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(0x08000C30);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x08000C34);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(unit.records.resetAllArmyEntities, 0x08000B15)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08000C24);
            abi.setRegNz(&rt.r[1], 0x9A);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!abi.call(low_peel_1.func_08000D34, 0x08000AEF)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(turn.missions.resetBattleUiStateDefaults, 0x08000B19)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(low_peel_10.func_080075D4, 0x08000AF7)) return;
            continue :blk 1;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(unit.records.initAllArmyEntitiesAndCounts, 0x08000B1D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08000C38);
            abi.write8(rt.r[0] +% 0x4, @truncate(rt.r[7]));
            rt.r[0] = abi.read32(0x08000C3C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(0x08000C40);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(turn.cycle.advanceActiveArmyAndDay, 0x08000B2F)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_08000A74, 0x08000B35)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(unit.records.clearAllUnitSlots, 0x08000B39)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(battle.legacy_wrap.func_08024EB8, 0x08000B3D)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x08000B41)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(map.legacy_wrap.func_08020D6C, 0x08000B45)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x28, @truncate(rt.r[4]));
            abi.write8(rt.r[1] +% 0x12, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0xFF);
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(campaign.legacy_wrap.func_080381C4, 0x08000BA5)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x17, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1B, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08000C44);
            if (!abi.call(state.loop.setVBlankCallback, 0x08000BAB)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6B, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], 0xFC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            abi.setRegNz(&rt.r[0], 0x91);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[2] +% 0x3E, @truncate(rt.r[0]));
            continue :blk 16;
        },
        20 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08000C48);
            if (!abi.call(state.legacy_wrap.func_08038260, 0x08000BB1)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08000BB7)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            if (!abi.call(menu.func_08002CC0, 0x08000BBB)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!abi.call(map.terrain.setMapCursorTileAndPixel, 0x08000BC3)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(28);
            rt.r[2] = abi.read32(0x08000C1C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4E, true);
            rt.r[0] = abi.read32(0x08000C4C);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], 0xB8);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x6, true);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[3] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(low_peel_3.func_08007028, 0x08000BF7)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(low_peel_1.func_080001FC, 0x08000BFD)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08000C50);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(low_peel_3.func_080131E0, 0x08000C05)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x28);
            if (!abi.call(low_peel_10.func_08000948, 0x08000C0B)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(4);
            if (!abi.call(menu.func_080036A4, 0x08000C0F)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xD8);
            if (!abi.call(sound.switchBgmAndSyncVolume, 0x08000C15)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08001F10() callconv(.c) void {
    if (!abi.enter(0x08001F10)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
            if (!abi.call(low_peel_1.func_0800C2C8, 0x08001F1B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[1], 0x1E);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        4 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x08001F90);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x64, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x50, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        13 => {
            abi.fetches(3);
            continue :blk 23;
        },
        14 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x60, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.r[1] = abi.read32(0x080020B0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x080020B4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 24;
        },
        15 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
            if (!abi.call(low_peel_1.func_0800C2C8, 0x0800201D)) return;
            continue :blk 25;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[1], 0x50);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 23;
        },
        17 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[2] +% 0x24);
            rt.cpuSub(null, rt.r[2], 0x19, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        19 => {
            abi.fetches(3);
            continue :blk 23;
        },
        20 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x60, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0xBF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 26;
        },
        21 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2A);
            if (!abi.call(low_peel_1.func_0800C2C8, 0x08001FA9)) return;
            continue :blk 27;
        },
        22 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[2] +% 0x24);
            rt.cpuSub(null, rt.r[2], 0x19, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        23 => {
            abi.fetches(19);
            rt.r[4] = abi.read32(0x080020B8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 20));
            rt.r[2] = abi.read32(0x080020BC);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 16));
            rt.r[2] = abi.read32(0x080020C0);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x0800208F)) return;
            continue :blk 30;
        },
        24 => {
            abi.fetches(8);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 16;
        },
        26 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x46);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        28 => {
            abi.fetches(3);
            continue :blk 35;
        },
        29 => {
            abi.fetches(9);
            rt.r[3] = abi.read32(0x08001FD8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        30 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[4] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        31 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x32);
            continue :blk 32;
        },
        32 => {
            abi.fetches(3);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            continue :blk 23;
        },
        33 => {
            abi.fetches(3);
            continue :blk 35;
        },
        34 => {
            abi.fetches(3);
            continue :blk 29;
        },
        35 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        36 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x3C);
            continue :blk 37;
        },
        37 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x64, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[1] = abi.read32(0x08001FDC);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 23;
        },
        38 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1A, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[1], rt.r[6] >> 16);
            abi.setRegNz(&rt.r[3], 0x12);
            rt.r[3] = rt.sext8(abi.read8(rt.r[4] +% rt.r[3]));
            abi.setRegNz(&rt.r[2], 0x3C);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[3], true);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080020AD)) return;
            continue :blk 40;
        },
        39 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1A, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[1], rt.r[6] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2F, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[3], 0x12);
            rt.r[3] = rt.sext8(abi.read8(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[2], 0x32);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[3], true);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080020E5)) return;
            continue :blk 35;
        },
        40 => {
            abi.fetches(3);
            continue :blk 35;
        },
        else => unreachable,
    }
}

pub fn func_080020EC() callconv(.c) void {
    if (!abi.enter(0x080020EC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.r[0] = abi.read32(0x08002110);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x5A);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[12] = rt.r[1];
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0xD6);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x14, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(7);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x14);
            rt.r[2] = rt.r[12];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x5A, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(low_peel_10.func_0800C4C8, 0x08002123)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1E, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(low_peel_10.func_0800C4C8, 0x08002179)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(low_peel_10.func_0800C4C8, 0x08002271)) return;
            continue :blk 20;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        15 => {
            abi.fetches(3);
            continue :blk 7;
        },
        16 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x95);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x08002204);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x50, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        21 => {
            abi.fetches(3);
            continue :blk 32;
        },
        22 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x32);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        23 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x87);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(low_peel_10.func_0800C4C8, 0x080021C9)) return;
            continue :blk 35;
        },
        24 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 36;
        },
        25 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0800219C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5A, true);
            abi.setRegNz(&rt.r[2], 0x1E);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 7;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        27 => {
            abi.fetches(4);
            if (!abi.call(low_peel_10.func_0800C4C8, 0x08002213)) return;
            continue :blk 39;
        },
        28 => {
            abi.fetches(3);
            continue :blk 40;
        },
        29 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.r[1] = abi.read32(0x08002318);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x0800231C);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 41;
        },
        30 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 42;
        },
        31 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08002294);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5A, true);
            abi.setRegNz(&rt.r[2], 0x50);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 40;
        },
        32 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        33 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0xA);
            continue :blk 34;
        },
        34 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[1], 0x8C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        36 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 25;
        },
        37 => {
            abi.fetches(3);
            continue :blk 40;
        },
        38 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x08002268);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 45;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        40 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 23);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08002320);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x080022F3)) return;
            continue :blk 48;
        },
        41 => {
            abi.fetches(5);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(low_peel_10.func_0800C4C8, 0x080022BD)) return;
            continue :blk 49;
        },
        42 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 31;
        },
        43 => {
            abi.fetches(3);
            continue :blk 32;
        },
        44 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 50;
        },
        45 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xD0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x46);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 40;
        },
        46 => {
            abi.fetches(3);
            continue :blk 32;
        },
        47 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        48 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08002324);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xEC);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!dma.copyPaletteCall(0x08002313)) return;
            continue :blk 32;
        },
        49 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 53;
        },
        50 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        51 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x3C);
            continue :blk 52;
        },
        52 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[1] = abi.read32(0x08002238);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 40;
        },
        53 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 56;
        },
        54 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x32);
            continue :blk 55;
        },
        55 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 7;
        },
        56 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 58;
            }
            continue :blk 57;
        },
        57 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x32);
            continue :blk 58;
        },
        58 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 40;
        },
        else => unreachable,
    }
}

pub fn func_080020FA() callconv(.c) void {
    if (!abi.enter(0x080020FA)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[12] = rt.r[1];
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0xD6);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x14, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        5 => {
            abi.fetches(7);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x14);
            rt.r[2] = rt.r[12];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x5A, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(3);
            continue :blk 6;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(low_peel_10.func_0800C4C8, 0x08002123)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1E, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(low_peel_10.func_0800C4C8, 0x08002179)) return;
            continue :blk 16;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(low_peel_10.func_0800C4C8, 0x08002271)) return;
            continue :blk 19;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        14 => {
            abi.fetches(3);
            continue :blk 6;
        },
        15 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x95);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x08002204);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 22;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x50, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        20 => {
            abi.fetches(3);
            continue :blk 31;
        },
        21 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x32);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        22 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x87);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(low_peel_10.func_0800C4C8, 0x080021C9)) return;
            continue :blk 34;
        },
        23 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 35;
        },
        24 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0800219C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5A, true);
            abi.setRegNz(&rt.r[2], 0x1E);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 6;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(low_peel_10.func_0800C4C8, 0x08002213)) return;
            continue :blk 38;
        },
        27 => {
            abi.fetches(3);
            continue :blk 39;
        },
        28 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.r[1] = abi.read32(0x08002318);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x0800231C);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 40;
        },
        29 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 41;
        },
        30 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08002294);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5A, true);
            abi.setRegNz(&rt.r[2], 0x50);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 39;
        },
        31 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        32 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0xA);
            continue :blk 33;
        },
        33 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[1], 0x8C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 6;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        35 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 24;
        },
        36 => {
            abi.fetches(3);
            continue :blk 39;
        },
        37 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x08002268);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 44;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        39 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 23);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08002320);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x080022F3)) return;
            continue :blk 47;
        },
        40 => {
            abi.fetches(5);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(low_peel_10.func_0800C4C8, 0x080022BD)) return;
            continue :blk 48;
        },
        41 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 30;
        },
        42 => {
            abi.fetches(3);
            continue :blk 31;
        },
        43 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 49;
        },
        44 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xD0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x46);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 39;
        },
        45 => {
            abi.fetches(3);
            continue :blk 31;
        },
        46 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        47 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08002324);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xEC);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!dma.copyPaletteCall(0x08002313)) return;
            continue :blk 31;
        },
        48 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 52;
        },
        49 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        50 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x3C);
            continue :blk 51;
        },
        51 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[1] = abi.read32(0x08002238);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 39;
        },
        52 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 55;
        },
        53 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x32);
            continue :blk 54;
        },
        54 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 6;
        },
        55 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        56 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x32);
            continue :blk 57;
        },
        57 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 39;
        },
        else => unreachable,
    }
}

pub fn func_080021A0() callconv(.c) void {
    if (!abi.enter(0x080021A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x95);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x08002204);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x87);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(low_peel_10.func_0800C4C8, 0x080021C9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x5A, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(low_peel_10.func_0800C4C8, 0x08002271)) return;
            continue :blk 10;
        },
        6 => {
            abi.fetches(3);
            continue :blk 11;
        },
        7 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x50, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        11 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(low_peel_10.func_0800C4C8, 0x08002213)) return;
            continue :blk 23;
        },
        15 => {
            abi.fetches(3);
            continue :blk 24;
        },
        16 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.r[1] = abi.read32(0x08002318);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x0800231C);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 25;
        },
        17 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 26;
        },
        18 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08002294);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5A, true);
            abi.setRegNz(&rt.r[2], 0x50);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 24;
        },
        19 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x32);
            continue :blk 20;
        },
        20 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 2;
        },
        21 => {
            abi.fetches(3);
            continue :blk 24;
        },
        22 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x08002268);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 27;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 23);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08002320);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x080022F3)) return;
            continue :blk 30;
        },
        25 => {
            abi.fetches(5);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(low_peel_10.func_0800C4C8, 0x080022BD)) return;
            continue :blk 31;
        },
        26 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 18;
        },
        27 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xD0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x46);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 24;
        },
        28 => {
            abi.fetches(3);
            continue :blk 11;
        },
        29 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        30 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08002324);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xEC);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!dma.copyPaletteCall(0x08002313)) return;
            continue :blk 11;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 34;
        },
        32 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x3C);
            continue :blk 33;
        },
        33 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.r[1] = abi.read32(0x08002238);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 24;
        },
        34 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x32);
            continue :blk 37;
        },
        37 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 24;
        },
        else => unreachable,
    }
}

pub fn func_08002328() callconv(.c) void {
    if (!abi.enter(0x08002328)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[9] = rt.r[1];
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x48, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x6);
            continue :blk 9;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x48, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 12;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.r[5] << 2);
            rt.r[0] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x68, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.r[5] << 2);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        13 => {
            abi.fetches(3);
            continue :blk 25;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x5);
            continue :blk 9;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x7);
            continue :blk 25;
        },
        17 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[4] << 8);
            rt.r[1] = abi.read32(0x080023F0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x080023F4);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x080023F8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xC0);
            if (!dma.enqueueOrCopyAbiCall(0x080023ED)) return;
            continue :blk 28;
        },
        18 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x8, true);
            continue :blk 24;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x28, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        20 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x4);
            continue :blk 12;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x88, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        22 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x2);
            continue :blk 12;
        },
        23 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[4] << 8);
            rt.r[1] = abi.read32(0x08002394);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08002398);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x0800239C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.enqueueOrCopyAbiCall(0x08002393)) return;
            continue :blk 33;
        },
        24 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 9;
        },
        26 => {
            abi.fetches(3);
            continue :blk 25;
        },
        27 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0xC);
            continue :blk 9;
        },
        28 => {
            abi.fetches(3);
            continue :blk 37;
        },
        29 => {
            abi.fetches(3);
            continue :blk 12;
        },
        30 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 12;
        },
        31 => {
            abi.fetches(3);
            continue :blk 12;
        },
        32 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x3);
            continue :blk 12;
        },
        33 => {
            abi.fetches(3);
            continue :blk 24;
        },
        34 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08002470);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        35 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080024B8);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        36 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            if (!abi.call(low_peel_3.func_08000E40, 0x08002403)) return;
            continue :blk 42;
        },
        37 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 43;
        },
        38 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 5);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            continue :blk 44;
        },
        39 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 44;
        },
        40 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 5);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            continue :blk 45;
        },
        41 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 45;
        },
        42 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[6], rt.r[5] << 2);
            rt.r[0] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 46;
        },
        43 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08002468);
            rt.r[1] = abi.read32(0x08002460);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x0800246C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.enqueueOrCopyAbiCall(0x0800243F)) return;
            continue :blk 18;
        },
        44 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[0]);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[7], rt.r[7] | rt.r[0]);
            rt.r[0] = abi.read32(0x080024A0);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[8];
            if (!abi.call(low_peel_1.func_08001904, 0x0800248F)) return;
            continue :blk 47;
        },
        45 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[7], rt.r[7] | rt.r[0]);
            rt.r[0] = abi.read32(0x080024F4);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[8];
            if (!abi.call(low_peel_1.func_08001904, 0x080024D7)) return;
            continue :blk 48;
        },
        46 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[4] << 8);
            rt.r[1] = abi.read32(0x0800245C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08002460);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x08002464);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xC0);
            if (!dma.enqueueOrCopyAbiCall(0x08002425)) return;
            continue :blk 37;
        },
        47 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 28);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x0800249F)) return;
            continue :blk 49;
        },
        48 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 28);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080024E7)) return;
            continue :blk 50;
        },
        49 => {
            abi.fetches(3);
            continue :blk 50;
        },
        50 => {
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

pub fn func_080024F8() callconv(.c) void {
    if (!abi.enter(0x080024F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[8] = rt.r[1];
            rt.r[9] = rt.r[2];
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x0, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x28);
            rt.r[0] = abi.read32(0x08002570);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            rt.cpuSub(null, rt.r[6], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08002574);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            abi.setRegNz(&rt.r[1], 0x32);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[4]);
            continue :blk 9;
        },
        6 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x08002584);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08002588);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xB0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0800256F)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(31);
            rt.r[3] = abi.read32(0x08002600);
            abi.setRegNz(&rt.r[4], 0xD4);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08002604);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08002608);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[7] = abi.read32(0x0800260C);
            rt.cpuAdd(&rt.r[7], rt.r[7], rt.r[1], true);
            rt.r[10] = rt.r[7];
            abi.setRegNz(&rt.r[1], 0xD5);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x3, true);
            rt.r[1] = abi.read8(rt.r[4] +% rt.r[3]);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[7], rt.r[7] *% rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 21);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[1] = rt.r[10];
            if (!dma.enqueueOrCopyAbiCall(0x080025CD)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x08002600);
            abi.setRegNz(&rt.r[4], 0xD6);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08002610);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080025E7)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.r[1] = abi.read32(0x08002578);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0800257C);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[2] = abi.read32(0x08002580);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x08002551)) return;
            continue :blk 6;
        },
        10 => {
            abi.fetches(3);
            continue :blk 11;
        },
        11 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[7], 0x8);
            rt.r[9] +%= rt.r[7];
            rt.r[1] = abi.read32(0x08002614);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[1]);
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(12);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            continue :blk 17;
        },
        16 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08002648);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[3], rt.r[0] << 12);
            continue :blk 20;
        },
        19 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0xE0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            continue :blk 20;
        },
        20 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08002657)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(9);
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

pub fn func_080027DC() callconv(.c) void {
    if (!abi.enter(0x080027DC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[4] = abi.read32(0x08002840);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08002954);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x9);
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[8] = rt.r[0];
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08002844);
            rt.r[2] = abi.read32(0x08002848);
            abi.setRegNz(&rt.r[0], 0x78);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08002801)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08002958);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[6], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x1C);
            rt.r[8] +%= rt.r[2];
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x33, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0800295C);
            rt.r[8] +%= rt.r[0];
            rt.cpuSub(&rt.r[7], rt.r[7], 0xA, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x3A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x3, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08007860, 0x08002899)) return;
            continue :blk 1;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[9] +%= rt.r[0];
            rt.r[1] = rt.r[9];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x4, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[1], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read32(rt.r[6] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[2] = abi.read32(rt.r[6] +% 0x10);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 8));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x21, true);
            rt.r[3] = abi.read16(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[4], 0x20);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[4]);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x8);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            if (!abi.call(low_peel_10.func_08002664, 0x080028FB)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(9);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[7], rt.r[7], 0xA, true);
            continue :blk 17;
        },
        17 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0800284C);
            abi.setRegNz(&rt.r[1], rt.r[7] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[2], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read32(rt.r[6] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            rt.r[2] = abi.read32(rt.r[6] +% 0x10);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 8));
            rt.r[3] = abi.read16(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[4], 0x10);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[4]);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x8);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[5]);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            if (!abi.call(func_08002328, 0x08002931)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x9);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            continue :blk 10;
        },
        20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08002850);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08002878 => continue :blk 21,
                0x08002898 => { continue :blk 1; },
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        21 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08002890);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6B, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            if (!abi.call(menu.func_08007840, 0x0800288F)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_08002EE0() callconv(.c) void {
    if (!abi.enter(0x08002EE0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x08002F0C);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x8);
            if (!abi.call(low_peel_5.func_0807A8A0, 0x08002EF1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x08002F10);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[12] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x72, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7A, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(20);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x82, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], 0xBE);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0xCC);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08003020);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x72, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x14, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        8 => {
            abi.fetches(6);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x14);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], rt.r[5] << 1);
            continue :blk 5;
        },
        12 => {
            abi.fetches(8);
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[3], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            abi.setRegNz(&rt.r[1], 0x32);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1E, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        14 => {
            abi.fetches(7);
            rt.r[2] = rt.r[12];
            abi.setRegNz(&rt.r[3], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x50, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        17 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 29;
        },
        19 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0xA);
            continue :blk 20;
        },
        20 => {
            abi.fetches(20);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x82, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x8C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7A, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], rt.r[5] << 1);
            continue :blk 5;
        },
        22 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x82, true);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x8C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x0800301C);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 32;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.r[5] << 1);
            rt.r[0] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], rt.r[5] << 1);
            continue :blk 5;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        26 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        27 => {
            abi.fetches(3);
            continue :blk 29;
        },
        28 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x82, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.r[0] = abi.read32(0x08003108);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x0800310C);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 37;
        },
        29 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x82, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 20));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x6A);
            if (!abi.call(low_peel_19.func_08003110, 0x080030FF)) return;
            continue :blk 38;
        },
        30 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x4, true);
            continue :blk 31;
        },
        31 => {
            abi.fetches(7);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        32 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x87);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[12];
            rt.r[2] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 39;
        },
        33 => {
            abi.fetches(3);
            continue :blk 29;
        },
        34 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 40;
        },
        35 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x3C);
            continue :blk 36;
        },
        36 => {
            abi.fetches(17);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x82, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read32(0x08003060);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7A, true);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        37 => {
            abi.fetches(6);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read16(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 43;
        },
        38 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        39 => {
            abi.fetches(8);
            rt.r[3] = rt.r[12];
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        40 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x82, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 46;
        },
        41 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x4, true);
            continue :blk 42;
        },
        42 => {
            abi.fetches(7);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 29;
        },
        43 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        44 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x32);
            continue :blk 45;
        },
        45 => {
            abi.fetches(3);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        46 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x46);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 29;
        },
        47 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x32);
            continue :blk 48;
        },
        48 => {
            abi.fetches(3);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[1]));
            continue :blk 29;
        },
        else => unreachable,
    }
}

pub fn func_08003276() callconv(.c) void {
    if (!abi.enter(0x08003276)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = rt.r[8];
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[4] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8A, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[7] = abi.read32(0x080033C4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x76, true);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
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
            abi.fetches(13);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x38, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x92, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            if (!math.cosDegCall(0x080032C3)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            rt.r[13] +%= 0x3C;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!math.divSigned32Call(0x080032D9)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(14);
            rt.r[9] = rt.r[0];
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[9] = rt.r[3];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x92, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!math.sinDegCall(0x080032F1)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            if (!math.divSigned32Call(0x08003309)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(13);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x92, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            if (!math.sinDegCall(0x0800331F)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!math.divSigned32Call(0x08003335)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(3);
            continue :blk 15;
        },
        15 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x92, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!math.cosDegCall(0x08003349)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8A, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            if (!math.divSigned32Call(0x0800335D)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08003373)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(35);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[0] = rt.r[13];
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[4] = abi.read32(rt.r[13] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x080033C8);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = rt.r[13];
            rt.r[1] +%= rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[4] = abi.read32(rt.r[13] +% 0x30);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[3] << 2);
            rt.r[2] +%= rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            if (!hw.drawDispatchCall(0x080033B5)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_080039F8() callconv(.c) void {
    if (!abi.enter(0x080039F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(unit.records.clearAllUnitSlots, 0x08003A13)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(low_peel_10.func_08003938, 0x08003A0D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08003A78);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x13, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x08003A7C);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[3] = abi.read32(0x08003A80);
            continue :blk 8;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x08003A7C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[4]);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.r[10] = rt.r[7];
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.rebuildMapPropertyLists, 0x08003B3B)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[1] +%= rt.r[8];
            rt.r[9] = rt.r[1];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(low_peel_10.func_0800C3AC, 0x08003B3F)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(5);
            rt.r[7] = abi.read32(0x08003A7C);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[6], rt.r[0] << 1);
            continue :blk 16;
        },
        14 => {
            abi.fetches(8);
            rt.r[8] = rt.r[9];
            rt.r[1] = abi.read32(0x08003B64);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_0800C348, 0x08003B43)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08003B68);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x12, @truncate(rt.r[0]));
            continue :blk 7;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x3);
            if (!map.terrain.readTileGridCall(0x08003AEF)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        22 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            if (!abi.call(func_0800AB58, 0x08003AF7)) return;
            continue :blk 27;
        },
        23 => {
            abi.fetches(3);
            continue :blk 28;
        },
        24 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read32(0x08003AD8);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[12] = rt.r[1];
            rt.r[1] = abi.read32(0x08003ADC);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] +%= rt.r[12];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read32(0x08003AE0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = rt.r[10];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 28;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read32(0x08003B58);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[6], true);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08003B5C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[12] = rt.r[1];
            rt.r[12] +%= rt.r[0];
            abi.setRegNz(&rt.r[0], 0x87);
            continue :blk 30;
        },
        27 => {
            abi.fetches(3);
            continue :blk 28;
        },
        28 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 14;
        },
        29 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read32(0x08003AA8);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[6], true);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08003AAC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[12] = rt.r[1];
            rt.r[12] +%= rt.r[0];
            abi.setRegNz(&rt.r[0], 0x2A);
            continue :blk 30;
        },
        30 => {
            abi.fetches(10);
            rt.r[1] = rt.r[12];
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read32(0x08003B60);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[5]));
            continue :blk 28;
        },
        else => unreachable,
    }
}

pub fn func_08004302() callconv(.c) void {
    if (!abi.enter(0x08004302)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            if (!math.nextRngCall(0x08004307)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x08004313)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_10.func_08003DAC, 0x08004323)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x080042F3)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[1], 0x5A);
            if (!math.nextRngCall(0x08004331)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x080042FD)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            rt.r[8] = rt.r[0];
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.setRegNz(&rt.r[1], 0x4);
            continue :blk 0;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], 0x64);
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1D);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x0800433F)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x13);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x08004349)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0800448C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08004490);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x08004498);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!map.terrain.readTileGridCall(0x08004371)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!abi.call(low_peel_6.func_08007C3C, 0x0800437B)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0x7);
            if (!math.nextRngCall(0x0800438F)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 14;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[8] = rt.r[7];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x0800439F)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xC);
            rt.r[3] = rt.r[8];
            rt.cpuSub(&rt.r[7], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043A9)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043E7)) return;
            continue :blk 26;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[1], 0x50);
            if (!math.nextRngCall(0x08004425)) return;
            continue :blk 27;
        },
        25 => {
            abi.fetches(3);
            continue :blk 28;
        },
        26 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043F1)) return;
            continue :blk 29;
        },
        27 => {
            abi.fetches(5);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], 0x64);
            continue :blk 30;
        },
        28 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043B3)) return;
            continue :blk 31;
        },
        29 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043FB)) return;
            continue :blk 32;
        },
        30 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1A);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x08004433)) return;
            continue :blk 33;
        },
        31 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043BF)) return;
            continue :blk 34;
        },
        32 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x08004407)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x0800443D)) return;
            continue :blk 36;
        },
        34 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_10.func_08003DAC, 0x080043CF)) return;
            continue :blk 37;
        },
        35 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_10.func_08003DAC, 0x08004417)) return;
            continue :blk 38;
        },
        36 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0800448C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08004490);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x08004498);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        37 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 21;
        },
        38 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 24;
        },
        39 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!map.terrain.readTileGridCall(0x08004465)) return;
            continue :blk 41;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!abi.call(low_peel_6.func_08007C3C, 0x0800446F)) return;
            continue :blk 44;
        },
        42 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 43;
        },
        43 => {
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
        44 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 40;
        },
        else => unreachable,
    }
}

pub fn func_08004332() callconv(.c) void {
    if (!abi.enter(0x08004332)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], 0x64);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1D);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x0800433F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x13);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!math.nextRngCall(0x08004349)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0800448C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08004490);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x08004498);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!map.terrain.readTileGridCall(0x08004371)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!abi.call(low_peel_6.func_08007C3C, 0x0800437B)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0x7);
            if (!math.nextRngCall(0x0800438F)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 5;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[8] = rt.r[7];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x0800439F)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xC);
            rt.r[3] = rt.r[8];
            rt.cpuSub(&rt.r[7], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043A9)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1C);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043E7)) return;
            continue :blk 17;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[1], 0x50);
            if (!math.nextRngCall(0x08004425)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(3);
            continue :blk 19;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043F1)) return;
            continue :blk 20;
        },
        18 => {
            abi.fetches(5);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], 0x64);
            continue :blk 21;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043B3)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043FB)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1A);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x08004433)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x080043BF)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!math.nextRngCall(0x08004407)) return;
            continue :blk 26;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!math.nextRngCall(0x0800443D)) return;
            continue :blk 27;
        },
        25 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_10.func_08003DAC, 0x080043CF)) return;
            continue :blk 28;
        },
        26 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_10.func_08003DAC, 0x08004417)) return;
            continue :blk 29;
        },
        27 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0800448C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08004490);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x08004498);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        29 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        30 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!map.terrain.readTileGridCall(0x08004465)) return;
            continue :blk 32;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x87);
            if (!abi.call(low_peel_6.func_08007C3C, 0x0800446F)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 34;
        },
        34 => {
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
        35 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 31;
        },
        else => unreachable,
    }
}

pub fn func_080058C4() callconv(.c) void {
    if (!abi.enter(0x080058C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x8;
            rt.r[4] = abi.read32(0x08005924);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08005934);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[2] +% 0x6, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08005928);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0800592C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[2], 0x1A);
            abi.setRegNz(&rt.r[3], 0xF);
            if (!abi.call(low_peel_10.func_080197D8, 0x080058F1)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x5A);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x080058F7)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08005998);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08005930);
            if (!abi.call(sprite_anim.func_0801253C, 0x080058FD)) return;
            continue :blk 1;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x0800599C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080059A0);
            abi.setRegNz(&rt.r[1], 0x14);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x08005987)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08005AA0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x5A, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        13 => {
            abi.fetches(3);
            continue :blk 12;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08005949)) return;
            continue :blk 20;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x080059AB)) return;
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0800598B)) return;
            continue :blk 24;
        },
        18 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08005A9C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x48, true);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08005AF8);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x08005AEF)) return;
            continue :blk 27;
        },
        20 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(menu.func_08005794, 0x08005955)) return;
            continue :blk 28;
        },
        21 => {
            abi.fetches(3);
            continue :blk 12;
        },
        22 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08005A9C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        23 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(menu.func_08005840, 0x080059B7)) return;
            continue :blk 31;
        },
        24 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08005D14, 0x0800598F)) return;
            continue :blk 32;
        },
        25 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08005ABC);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 26;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08005D14, 0x08005A63)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        28 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(low_peel_3.func_08005CE8, 0x0800595B)) return;
            continue :blk 7;
        },
        29 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x08005AA0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08005AA4);
            abi.setRegNz(&rt.r[1], 0x14);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x080059E9)) return;
            continue :blk 34;
        },
        30 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], 0x84);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[2] = abi.read32(0x08005AA8);
            abi.setRegNz(&rt.r[4], 0xD0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 8);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08005A09)) return;
            continue :blk 35;
        },
        31 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(low_peel_3.func_08005CE8, 0x080059BD)) return;
            continue :blk 22;
        },
        32 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08005995)) return;
            continue :blk 36;
        },
        33 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08005AA4);
            abi.setRegNz(&rt.r[4], 0x14);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x08005A79)) return;
            continue :blk 37;
        },
        34 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080059ED)) return;
            continue :blk 38;
        },
        35 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x86);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[2] = abi.read32(0x08005AAC);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08005A17)) return;
            continue :blk 39;
        },
        36 => {
            abi.fetches(3);
            continue :blk 12;
        },
        37 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08005AC0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[1] = abi.read32(0x08005AC4);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x08005A8B)) return;
            continue :blk 40;
        },
        38 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08005D14, 0x080059F1)) return;
            continue :blk 41;
        },
        39 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x88);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[2] = abi.read32(0x08005AB0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08005A25)) return;
            continue :blk 42;
        },
        40 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08005A8F)) return;
            continue :blk 43;
        },
        41 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x080059F7)) return;
            continue :blk 30;
        },
        42 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x8A);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[2] = abi.read32(0x08005AB4);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08005A33)) return;
            continue :blk 44;
        },
        43 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x08005A93)) return;
            continue :blk 45;
        },
        44 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x8C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[2] = abi.read32(0x08005AB8);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08005A41)) return;
            continue :blk 12;
        },
        45 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08005AC8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08005A9B)) return;
            continue :blk 46;
        },
        46 => {
            abi.fetches(3);
            continue :blk 27;
        },
        else => unreachable,
    }
}

pub fn func_080070F8() callconv(.c) void {
    if (!abi.enter(0x080070F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x18;
            rt.r[12] = rt.r[0];
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0x88, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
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
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08007124);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0800734C => continue :blk 7,
                0x0800737E => { continue :blk 6; },
                0x08007356 => continue :blk 8,
                0x08007360 => continue :blk 9,
                0x0800736A => continue :blk 10,
                0x08007374 => continue :blk 11,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x2);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x080073AC);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 12;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.r[10] = rt.r[1];
            continue :blk 5;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            continue :blk 5;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[7], 0x20);
            rt.r[10] = rt.r[7];
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            continue :blk 5;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x40);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[7], 0x2);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            continue :blk 5;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x60);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x3);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            continue :blk 5;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[7], 0x80);
            rt.r[10] = rt.r[7];
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            continue :blk 5;
        },
        12 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            rt.r[7] = abi.read32(0x080073B0);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[7] = rt.r[12];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            continue :blk 16;
        },
        15 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            continue :blk 16;
        },
        16 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[1] = rt.r[12];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[7], 0xA);
            abi.write32(rt.r[13] +% 0x8, rt.r[7]);
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.r[1] = rt.r[12];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[7], 0x9);
            abi.write32(rt.r[13] +% 0xC, rt.r[7]);
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(0x0800743C);
            rt.r[9] = rt.r[1];
            rt.r[7] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.r[0] +%= rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[8] = rt.r[0];
            rt.r[0] +%= rt.r[9];
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.r[0] +%= rt.r[8];
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.r[1] = abi.read32(0x08007440);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            continue :blk 23;
        },
        22 => {
            abi.fetches(5);
            rt.r[1] = rt.r[12];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        23 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08007444);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.write16(rt.r[2] +% 0x6, @truncate(rt.r[6]));
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x82);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[2] +% 0x10, rt.r[0]);
            rt.r[7] = abi.read32(0x08007448);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(5);
            rt.r[7] = rt.r[10];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(10);
            rt.r[13] +%= 0x18;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        26 => {
            abi.fetches(11);
            rt.r[7] = abi.read32(rt.r[13] +% 0x10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            rt.r[7] = abi.read32(rt.r[13] +% 0x14);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.write16(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            abi.write32(rt.r[2] +% 0x14, rt.r[1]);
            continue :blk 29;
        },
        27 => {
            abi.fetches(13);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x0);
            abi.write32(rt.r[2] +% 0x14, rt.r[7]);
            continue :blk 29;
        },
        28 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(low_peel_10.func_080074D8, 0x080074C5)) return;
            continue :blk 30;
        },
        29 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = rt.r[12];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08007860, 0x080074C9)) return;
            continue :blk 25;
        },
        31 => {
            abi.fetches(5);
            rt.r[1] = rt.r[10];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = rt.r[12];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        33 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[7] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            continue :blk 32;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0xD, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x12, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 38;
        },
        36 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x38, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0xE, true);
            continue :blk 37;
        },
        37 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x4C, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x13, true);
            continue :blk 37;
        },
        39 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[1], true);
            continue :blk 40;
        },
        40 => {
            abi.fetches(9);
            rt.r[7] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x4, true);
            abi.write32(rt.r[13] +% 0x14, rt.r[7]);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        else => unreachable,
    }
}

pub fn func_08007B08() callconv(.c) void {
    if (!abi.enter(0x08007B08)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[5], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B59)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B65)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B27)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B31)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 4;
        },
        8 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[0] = abi.read32(0x08007BEC);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[0] << 8);
            continue :blk 6;
        },
        10 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[0] = abi.read32(0x08007BEC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B7F)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(8);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B49)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 12;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x08007BEC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[3] = abi.read32(0x08007BF0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x08007BF4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 1;
        },
        18 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B9D)) return;
            continue :blk 22;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007BA9)) return;
            continue :blk 23;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_19.func_0800B12C, 0x08007BE7)) return;
            continue :blk 24;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        22 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 19;
        },
        23 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            continue :blk 27;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 28;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 28;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(3);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 31;
        },
        28 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_3.func_08008818, 0x08007C0F)) return;
            continue :blk 32;
        },
        30 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08007C38);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            continue :blk 28;
        },
        31 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007BC1)) return;
            continue :blk 33;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 34;
        },
        33 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 16;
        },
        34 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08007C20);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            continue :blk 28;
        },
        else => unreachable,
    }
}

pub fn func_08007B1E() callconv(.c) void {
    if (!abi.enter(0x08007B1E)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B27)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[0] << 8);
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B31)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[0] = abi.read32(0x08007BEC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B49)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 5;
        },
        7 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B59)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B65)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 8;
        },
        10 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[0] = abi.read32(0x08007BEC);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B7F)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(8);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 12;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x08007BEC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[3] = abi.read32(0x08007BF0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x08007BF4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B9D)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007BA9)) return;
            continue :blk 21;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_19.func_0800B12C, 0x08007BE7)) return;
            continue :blk 22;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        20 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 17;
        },
        21 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            continue :blk 25;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 26;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 26;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(3);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_3.func_08008818, 0x08007C0F)) return;
            continue :blk 30;
        },
        28 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08007C38);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            continue :blk 26;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007BC1)) return;
            continue :blk 31;
        },
        30 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 15;
        },
        32 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08007C20);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            continue :blk 26;
        },
        else => unreachable,
    }
}

pub fn func_08007CC4() callconv(.c) void {
    if (!abi.enter(0x08007CC4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[5], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(func_08007B08, 0x08007D4B)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08007E0C);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_08007B08, 0x08007CE3)) return;
            continue :blk 10;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_08007B08, 0x08007CFF)) return;
            continue :blk 11;
        },
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007D57)) return;
            continue :blk 12;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(func_08007B08, 0x08007D77)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(8);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007CEF)) return;
            continue :blk 16;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007D0B)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_08007E10, 0x08007D5F)) return;
            continue :blk 4;
        },
        13 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007D83)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_08007E10, 0x08007CF7)) return;
            continue :blk 6;
        },
        17 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_08007E10, 0x08007D13)) return;
            continue :blk 21;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_08007E10, 0x08007D8B)) return;
            continue :blk 9;
        },
        19 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_08007B08, 0x08007DA7)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_08007B08, 0x08007DC3)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08007E0C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007DB3)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007DCF)) return;
            continue :blk 26;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_08007B08, 0x08007D29)) return;
            continue :blk 27;
        },
        25 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_08007E10, 0x08007DBB)) return;
            continue :blk 20;
        },
        26 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_08007E10, 0x08007DD7)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007D35)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(8);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_08007E10, 0x08007D3D)) return;
            continue :blk 1;
        },
        30 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_08007B08, 0x08007DED)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007DF9)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_08007E10, 0x08007E01)) return;
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn func_08007EF8() callconv(.c) void {
    if (!abi.enter(0x08007EF8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[5], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[5], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007FBB)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x080080D4);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[7], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007F17)) return;
            continue :blk 10;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007F47)) return;
            continue :blk 11;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007FF9)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x080080D4);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 16;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x080080D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x080080D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080080DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x08007FE3)) return;
            continue :blk 4;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        15 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x080080D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080080D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080080DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x08007F3F)) return;
            continue :blk 6;
        },
        17 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x080080D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080080D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080080DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x08007F6D)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(9);
            rt.r[3] = abi.read32(0x080080D4);
            rt.r[8] = rt.r[3];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 22;
        },
        19 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x080080D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080080DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x0800801F)) return;
            continue :blk 9;
        },
        20 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[6], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800803B)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08008069)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007F85)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080080D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080080DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x08008061)) return;
            continue :blk 21;
        },
        27 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x080080D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080080D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080080DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x0800808F)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x080080D4);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(20);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080080D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080080DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x08007FAD)) return;
            continue :blk 1;
        },
        30 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x080080A5)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080080D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080080DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x080080CB)) return;
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn func_080080E0() callconv(.c) void {
    if (!abi.enter(0x080080E0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[5], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[5], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x080081A3)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x080082BC);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[7], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x080080FF)) return;
            continue :blk 10;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800812F)) return;
            continue :blk 11;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x080081E1)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x080082BC);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 16;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x080082BC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x080082C0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080082C4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x080081CB)) return;
            continue :blk 4;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        15 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x080082BC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080082C0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080082C4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x08008127)) return;
            continue :blk 6;
        },
        17 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x080082BC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080082C0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080082C4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x08008155)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(9);
            rt.r[3] = abi.read32(0x080082BC);
            rt.r[8] = rt.r[3];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 22;
        },
        19 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x080082C0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080082C4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x08008207)) return;
            continue :blk 9;
        },
        20 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[6], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08008223)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08008251)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800816D)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080082C0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080082C4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x08008249)) return;
            continue :blk 21;
        },
        27 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x080082BC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080082C0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080082C4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x08008277)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x080082BC);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(20);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080082C0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080082C4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x08008195)) return;
            continue :blk 1;
        },
        30 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800828D)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080082C0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080082C4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x080082B3)) return;
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn func_080082C8() callconv(.c) void {
    if (!abi.enter(0x080082C8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(33);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[4] = abi.read32(0x08008318);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[5] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[6] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.r[0] = abi.read32(0x0800831C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[7] = abi.read32(0x08008320);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x08008324);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[3] +% 0x20, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[3] = abi.read16(rt.r[3] +% 0x2A);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x12, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08008328);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08008516 => continue :blk 15,
                0x0800841C => continue :blk 8,
                0x08008488 => continue :blk 10,
                0x080084D4 => continue :blk 12,
                0x080083D6 => continue :blk 7,
                0x080084FA => continue :blk 14,
                0x08008378 => continue :blk 5,
                0x080084DE => continue :blk 13,
                0x08008560 => { continue :blk 4; },
                0x08008468 => continue :blk 9,
                0x08008398 => continue :blk 6,
                0x080084BA => continue :blk 11,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_080079D8, 0x08008381)) return;
            continue :blk 16;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800B038, 0x080083A1)) return;
            continue :blk 17;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(menu.func_0800C314, 0x080083DF)) return;
            continue :blk 18;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(menu.func_0800C314, 0x08008425)) return;
            continue :blk 19;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_19.func_08008B34, 0x08008471)) return;
            continue :blk 20;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(menu.func_0800C314, 0x08008491)) return;
            continue :blk 21;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_0800BA6C, 0x080084C3)) return;
            continue :blk 22;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800CA04, 0x080084DD)) return;
            continue :blk 23;
        },
        13 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_0800BF24, 0x080084EB)) return;
            continue :blk 24;
        },
        14 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_0800BF24, 0x08008507)) return;
            continue :blk 25;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(menu.func_0800C314, 0x0800851F)) return;
            continue :blk 26;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_080087A4, 0x08008389)) return;
            continue :blk 27;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_080087A4, 0x08008479)) return;
            continue :blk 34;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 37;
        },
        23 => {
            abi.fetches(3);
            continue :blk 38;
        },
        24 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_080087A4, 0x080084F3)) return;
            continue :blk 39;
        },
        25 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_080087A4, 0x0800850F)) return;
            continue :blk 40;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08008394);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6A, true);
            abi.setRegNz(&rt.r[1], 0x8A);
            continue :blk 43;
        },
        28 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(menu.func_0800C314, 0x080083AD)) return;
            continue :blk 44;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800B5B0, 0x080083D5)) return;
            continue :blk 45;
        },
        30 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800C0DC, 0x080083EB)) return;
            continue :blk 46;
        },
        31 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800F00C, 0x08008407)) return;
            continue :blk 47;
        },
        32 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800C0DC, 0x08008431)) return;
            continue :blk 48;
        },
        33 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_08009AA0, 0x0800844D)) return;
            continue :blk 49;
        },
        34 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08008484);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6A, true);
            abi.setRegNz(&rt.r[1], 0x89);
            continue :blk 43;
        },
        35 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800C0DC, 0x0800849D)) return;
            continue :blk 50;
        },
        36 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_0800AA84, 0x080084B9)) return;
            continue :blk 51;
        },
        37 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080084D0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6A, true);
            abi.setRegNz(&rt.r[1], 0x8A);
            continue :blk 43;
        },
        38 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_080087A4, 0x08008557)) return;
            continue :blk 52;
        },
        39 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6A, true);
            abi.setRegNz(&rt.r[1], 0x88);
            continue :blk 43;
        },
        40 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6A, true);
            abi.setRegNz(&rt.r[1], 0x87);
            continue :blk 43;
        },
        41 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800C0DC, 0x0800852B)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!map.terrain.readTileGridCall(0x08008535)) return;
            continue :blk 53;
        },
        43 => {
            abi.fetches(3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        44 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 54;
        },
        45 => {
            abi.fetches(3);
            continue :blk 38;
        },
        46 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!map.terrain.readTileGridCall(0x080083F5)) return;
            continue :blk 55;
        },
        47 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_080087A4, 0x0800840F)) return;
            continue :blk 56;
        },
        48 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!map.terrain.readTileGridCall(0x0800843B)) return;
            continue :blk 57;
        },
        49 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        50 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!map.terrain.readTileGridCall(0x080084A7)) return;
            continue :blk 60;
        },
        51 => {
            abi.fetches(3);
            continue :blk 38;
        },
        52 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08008568);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6A, true);
            abi.setRegNz(&rt.r[1], 0x4B);
            continue :blk 43;
        },
        53 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08007C3C, 0x0800853F)) return;
            continue :blk 61;
        },
        54 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800C0DC, 0x080083B9)) return;
            continue :blk 62;
        },
        55 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08007C3C, 0x080083FF)) return;
            continue :blk 31;
        },
        56 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08008418);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6A, true);
            abi.setRegNz(&rt.r[1], 0x89);
            continue :blk 43;
        },
        57 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08007C3C, 0x08008445)) return;
            continue :blk 33;
        },
        58 => {
            abi.fetches(3);
            continue :blk 4;
        },
        59 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_080087A4, 0x0800845B)) return;
            continue :blk 63;
        },
        60 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08007C3C, 0x080084B1)) return;
            continue :blk 36;
        },
        61 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_19.func_0800E75C, 0x08008547)) return;
            continue :blk 64;
        },
        62 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!map.terrain.readTileGridCall(0x080083C3)) return;
            continue :blk 65;
        },
        63 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08008464);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6A, true);
            abi.setRegNz(&rt.r[1], 0x2D);
            continue :blk 43;
        },
        64 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800B9DC, 0x0800854F)) return;
            continue :blk 38;
        },
        65 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08007C3C, 0x080083CD)) return;
            continue :blk 29;
        },
        else => unreachable,
    }
}

pub fn func_080085A4() callconv(.c) void {
    if (!abi.enter(0x080085A4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            rt.r[2] = abi.read32(0x080085F4);
            rt.r[4] = abi.read32(0x080085F8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x080085FC);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[6] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], 0xA);
            rt.r[7] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.r[1] = abi.read16(rt.r[1] +% 0x24);
            rt.cpuSub(null, rt.r[1], 0x19, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_3.func_0800875C, 0x08008609)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_6.func_08008708, 0x080085E5)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x24);
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(5);
            rt.r[1] = rt.r[9];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(3);
            continue :blk 6;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(unit.legacy_wrap.func_08021DF8, 0x080085EF)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(unit.records.countArmyUnits, 0x08008623)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(&rt.r[5], 0, rt.r[5], true);
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(menu.func_0800856C, 0x080086F9)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            rt.r[0] = rt.r[9];
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[9] = rt.r[0];
            continue :blk 11;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x31, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(39);
            rt.r[4] = abi.read32(0x080086D0);
            rt.r[0] = abi.read32(0x080086D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[3] = abi.read32(0x080086D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x080086DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.r[3] = abi.read32(0x080086E0);
            rt.r[0] = abi.read32(0x080086E4);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3F);
            rt.r[10] = rt.r[1];
            rt.r[0] = abi.read16(rt.r[0] +% 0x24);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        17 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 6));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[9] = rt.r[0];
            continue :blk 6;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 16;
        },
        21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_6.func_08008708, 0x0800869B)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(10);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(unit.records.countArmyUnits, 0x080086AB)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x31, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[2] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.r[2] = rt.r[10];
            rt.r[3] = abi.read16(rt.r[3] +% 0x24);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            if (!abi.call(unit.records.spawnMapUnit, 0x080086C1)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[9] = rt.r[3];
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn func_08008ED4() callconv(.c) void {
    if (!abi.enter(0x08008ED4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x08008F1C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[3] = abi.read32(0x08008F20);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[7] = abi.read32(0x08008F24);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x7, true);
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
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_080088F8, 0x08008F0D)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 4;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_080096F4, 0x08008F89)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08008F28);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08008F64 => continue :blk 16,
                0x080090AC => continue :blk 17,
                0x0800909A => { continue :blk 5; },
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_10.func_08008954, 0x08008F77)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(3);
            continue :blk 17;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_0800889C, 0x08008F99)) return;
            continue :blk 19;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_0800889C, 0x08008F6D)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 8;
        },
        18 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        20 => {
            abi.fetches(3);
            continue :blk 5;
        },
        21 => {
            abi.fetches(3);
            continue :blk 5;
        },
        22 => {
            abi.fetches(3);
            continue :blk 17;
        },
        23 => {
            abi.fetches(3);
            continue :blk 25;
        },
        24 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08008FA8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08008FD4 => continue :blk 26,
                0x08009096 => continue :blk 25,
                0x0800903C => continue :blk 27,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 5;
        },
        26 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_080088F8, 0x08008FDD)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_080088F8, 0x08009045)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(5);
            rt.r[3] = abi.read32(0x08009030);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(5);
            rt.r[3] = abi.read32(0x080090A0);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        32 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[7] = abi.read32(0x08009034);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = abi.read32(0x08009038);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0xC, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 36;
        },
        34 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[7] = abi.read32(0x080090A4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x080090A8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0xC, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 38;
        },
        36 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.r[3] = abi.read32(0x08009034);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[7] = abi.read32(0x08009038);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 39;
        },
        37 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x16);
            continue :blk 25;
        },
        38 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[3] = abi.read32(0x080090A4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            rt.r[7] = abi.read32(0x080090A8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 37;
        },
        39 => {
            abi.fetches(3);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_08009100() callconv(.c) void {
    if (!abi.enter(0x08009100)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = abi.read32(0x08009134);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x08009138);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[3] = abi.read32(0x0800913C);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0xFD, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xFD, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 7;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x080091D5)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xFC, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8E);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        8 => {
            abi.fetches(5);
            rt.r[8] = rt.r[4];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        9 => {
            abi.fetches(3);
            continue :blk 7;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 21;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 22;
        },
        17 => {
            abi.fetches(3);
            continue :blk 7;
        },
        18 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08009163)) return;
            continue :blk 23;
        },
        19 => {
            abi.fetches(3);
            continue :blk 24;
        },
        20 => {
            abi.fetches(3);
            continue :blk 7;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08009213)) return;
            continue :blk 25;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        23 => {
            abi.fetches(5);
            rt.r[8] = rt.r[4];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 30;
        },
        25 => {
            abi.fetches(5);
            rt.r[8] = rt.r[4];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        26 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x080091EF)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 34;
        },
        28 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 29;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        30 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08009277)) return;
            continue :blk 37;
        },
        31 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 32;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 38;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        34 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080092E0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 41;
        },
        35 => {
            abi.fetches(3);
            continue :blk 7;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        37 => {
            abi.fetches(5);
            rt.r[8] = rt.r[4];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        39 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x080091FB)) return;
            continue :blk 48;
        },
        40 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 7;
        },
        41 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x080092BD)) return;
            continue :blk 49;
        },
        42 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            if (!map.terrain.queryTileAttrCall(0x0800917F)) return;
            continue :blk 50;
        },
        43 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        44 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 45;
        },
        45 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 53;
        },
        46 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            if (!map.terrain.queryTileAttrCall(0x0800922D)) return;
            continue :blk 54;
        },
        47 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 55;
        },
        48 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 56;
        },
        49 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 57;
        },
        50 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        51 => {
            abi.fetches(3);
            continue :blk 7;
        },
        52 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080091BC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 61;
            }
            continue :blk 60;
        },
        53 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 62;
        },
        54 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 63;
        },
        55 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08009264);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 64;
        },
        56 => {
            abi.fetches(3);
            continue :blk 40;
        },
        57 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 65;
        },
        58 => {
            abi.fetches(3);
            continue :blk 40;
        },
        59 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800918D)) return;
            continue :blk 66;
        },
        60 => {
            abi.fetches(3);
            continue :blk 7;
        },
        61 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            if (!map.terrain.queryTileAttrCall(0x080091B1)) return;
            continue :blk 67;
        },
        62 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08009291)) return;
            continue :blk 68;
        },
        63 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08009239)) return;
            continue :blk 69;
        },
        64 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[8];
            if (!map.terrain.queryTileAttrCall(0x08009259)) return;
            continue :blk 70;
        },
        65 => {
            abi.fetches(4);
            if (!map.terrain.queryTileAttrCall(0x080092C9)) return;
            continue :blk 71;
        },
        66 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 72;
        },
        67 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 74;
            }
            continue :blk 73;
        },
        68 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 75;
        },
        69 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 76;
        },
        70 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 77;
        },
        71 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 40;
        },
        72 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 43;
        },
        73 => {
            abi.fetches(3);
            continue :blk 40;
        },
        74 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            continue :blk 65;
        },
        75 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800929D)) return;
            continue :blk 78;
        },
        76 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 47;
        },
        77 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            continue :blk 65;
        },
        78 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 79;
        },
        79 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 27;
        },
        else => unreachable,
    }
}

pub fn func_08009340() callconv(.c) void {
    if (!abi.enter(0x08009340)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = abi.read32(0x08009410);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[6], rt.r[5] << 1);
            rt.r[2] = abi.read32(0x08009414);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[2] = abi.read32(0x08009418);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[9] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x08009379)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(19);
            rt.cpuSub(&rt.r[1], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 31);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x08009414);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800941C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x16, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[5] = rt.r[9];
            rt.cpuSub(null, rt.r[5], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x36, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080092E4, 0x080093AB)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08009410);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        13 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_080092E4, 0x0800942D)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080094C0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 21;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080092E4, 0x080093C5)) return;
            continue :blk 22;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 23;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 24;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_080092E4, 0x08009447)) return;
            continue :blk 25;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 26;
        },
        21 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 11;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 27;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[6] = abi.read32(0x08009410);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 14;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 30;
        },
        26 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[6] = abi.read32(0x080094C0);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        27 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 17;
        },
        28 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read32(0x08009414);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x08009418);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 33;
        },
        29 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        30 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 20;
        },
        31 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[8] = rt.r[1];
            rt.r[1] = abi.read32(0x080094C4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read32(0x080094C8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 36;
        },
        32 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 37;
        },
        33 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x1);
            continue :blk 29;
        },
        34 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.r[5] = abi.read32(0x08009414);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            continue :blk 38;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 39;
        },
        36 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x1);
            continue :blk 32;
        },
        37 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[5] = abi.read32(0x080094C4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            continue :blk 38;
        },
        38 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x080094C8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 40;
        },
        39 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 4;
        },
        40 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            continue :blk 35;
        },
        else => unreachable,
    }
}

pub fn func_080094CC() callconv(.c) void {
    if (!abi.enter(0x080094CC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            rt.r[7] = abi.read32(0x080095E0);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[6], rt.r[5] << 1);
            rt.r[2] = abi.read32(0x080095E4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[3] = abi.read32(0x080095E8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[9] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_080098A4, 0x08009507)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(19);
            rt.cpuSub(&rt.r[1], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 31);
            rt.r[8] = rt.r[1];
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[7] = abi.read32(0x080095E4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080095EC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x16, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[7] = rt.r[9];
            rt.cpuSub(null, rt.r[7], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x36, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            rt.r[1] = rt.r[8];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080092E4, 0x08009539)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080095E0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        13 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_080092E4, 0x080095FD)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080096E4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 21;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080092E4, 0x08009555)) return;
            continue :blk 22;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_080092E4, 0x08009619)) return;
            continue :blk 26;
        },
        20 => {
            abi.fetches(5);
            rt.r[3] = rt.r[8];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 27;
        },
        21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[8] = rt.r[3];
            continue :blk 11;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 28;
        },
        23 => {
            abi.fetches(3);
            continue :blk 4;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[7] = abi.read32(0x080095E0);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        25 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[8] = rt.r[1];
            continue :blk 14;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 31;
        },
        27 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[7] = abi.read32(0x080096E4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        28 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[8] = rt.r[7];
            continue :blk 17;
        },
        29 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080095E4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[3] = abi.read32(0x080095E8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 34;
        },
        30 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        31 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[8] = rt.r[2];
            continue :blk 20;
        },
        32 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080096E8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[10] = rt.r[2];
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            rt.r[3] = abi.read32(0x080096EC);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.r[12] = rt.r[3];
            rt.r[12] +%= rt.r[2];
            rt.r[0] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 37;
        },
        33 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        34 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[3] = abi.read32(0x080095EC);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x16, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        35 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.r[7] = abi.read32(0x080095E4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[3] = abi.read32(0x080095E8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 42;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 43;
        },
        37 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[2] = abi.read32(0x080096F0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        38 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[3] = abi.read32(0x080096E8);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[4], true);
            rt.r[7] = abi.read32(0x080096EC);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 46;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 47;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x36, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 41;
        },
        41 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x1);
            continue :blk 30;
        },
        42 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[7] = abi.read32(0x080095EC);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x16, true);
            if (rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        43 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            continue :blk 4;
        },
        44 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x14, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 45;
        },
        45 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x1);
            continue :blk 33;
        },
        46 => {
            abi.fetches(14);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080096F0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        47 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[8] = rt.r[3];
            continue :blk 4;
        },
        48 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x36, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 49;
        },
        49 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            continue :blk 36;
        },
        50 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x14, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 51;
        },
        51 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            continue :blk 39;
        },
        else => unreachable,
    }
}

pub fn func_08009AA0() callconv(.c) void {
    if (!abi.enter(0x08009AA0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A224, 0x08009AAF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A4AC, 0x08009AC5)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A224, 0x08009B37)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!map.terrain.readTileGridCall(0x08009B67)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A3DC, 0x08009B43)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0xFE);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[8] = rt.r[0];
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[4]);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08009B71)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!map.terrain.readTileGridCall(0x08009AED)) return;
            continue :blk 19;
        },
        16 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_0800A100, 0x08009B79)) return;
            continue :blk 22;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A4AC, 0x08009B51)) return;
            continue :blk 23;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08009AF7)) return;
            continue :blk 16;
        },
        20 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!map.terrain.readTileGridCall(0x08009B09)) return;
            continue :blk 24;
        },
        21 => {
            abi.fetches(5);
            rt.r[3] = rt.r[8];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 25;
        },
        22 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x08009B81)) return;
            continue :blk 26;
        },
        23 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08009B13)) return;
            continue :blk 21;
        },
        25 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!map.terrain.readTileGridCall(0x08009B23)) return;
            continue :blk 29;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            continue :blk 28;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 10;
        },
        29 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08009B2D)) return;
            continue :blk 32;
        },
        30 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_08009C24, 0x08009B8D)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(3);
            continue :blk 17;
        },
        33 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08000DAC, 0x08009B9D)) return;
            continue :blk 35;
        },
        34 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08009C18);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 38;
        },
        36 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08000DAC, 0x08009BEF)) return;
            continue :blk 39;
        },
        37 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_08007CC4, 0x08009C05)) return;
            continue :blk 40;
        },
        38 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!map.terrain.writeTileGridCall(0x08009BAB)) return;
            continue :blk 41;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 42;
        },
        40 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_19.func_0800E75C, 0x08009C0D)) return;
            continue :blk 43;
        },
        41 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_08007AA8, 0x08009BB3)) return;
            continue :blk 44;
        },
        42 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08007C3C, 0x08009BFD)) return;
            continue :blk 37;
        },
        43 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 6;
        },
        44 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x08009C18);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x08009C1C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = abi.read32(0x08009C20);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 45;
        },
        45 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_0800AA84, 0x08009BD7)) return;
            continue :blk 34;
        },
        else => unreachable,
    }
}

pub fn func_08009C24() callconv(.c) void {
    if (!abi.enter(0x08009C24)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x08009E5C);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[7], rt.r[5] << 1);
            rt.r[1] = abi.read32(0x08009E60);
            rt.r[9] = rt.r[1];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[2] = abi.read32(0x08009E64);
            rt.r[10] = rt.r[2];
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x39, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x18, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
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
        5 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[6], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_3.func_0800124C, 0x08009C69)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x08009E5C);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[6], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_3.func_0800124C, 0x08009D65)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x08009E5C);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_3.func_0800124C, 0x08009CE7)) return;
            continue :blk 14;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_3.func_0800124C, 0x08009DE7)) return;
            continue :blk 16;
        },
        13 => {
            abi.fetches(15);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x39, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(19);
            rt.r[7] = abi.read32(0x08009E5C);
            rt.r[8] = rt.r[7];
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[7] = abi.read32(0x08009E60);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x08009E64);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x18, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(func_0800A578, 0x08009C91)) return;
            continue :blk 21;
        },
        18 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08009E60);
            rt.r[8] = rt.r[3];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x08009E64);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x39, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 22;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(func_0800A578, 0x08009D95)) return;
            continue :blk 23;
        },
        20 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[5] = abi.read32(0x08009E60);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x08009E64);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x18, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 24;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 25;
        },
        22 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(func_0800A578, 0x08009D13)) return;
            continue :blk 26;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(func_0800A578, 0x08009E11)) return;
            continue :blk 28;
        },
        25 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!map.terrain.readTileGridCall(0x08009C9F)) return;
            continue :blk 29;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!map.terrain.readTileGridCall(0x08009DA3)) return;
            continue :blk 31;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 32;
        },
        29 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08009E68);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08009CA9)) return;
            continue :blk 33;
        },
        30 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!map.terrain.readTileGridCall(0x08009D21)) return;
            continue :blk 34;
        },
        31 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xFC);
            if (!map.terrain.writeTileGridCall(0x08009DAD)) return;
            continue :blk 35;
        },
        32 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!map.terrain.readTileGridCall(0x08009E1F)) return;
            continue :blk 36;
        },
        33 => {
            abi.fetches(18);
            rt.r[3] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[3], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.r[7] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x08009E6C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 37;
        },
        34 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xFD);
            if (!map.terrain.writeTileGridCall(0x08009D2B)) return;
            continue :blk 38;
        },
        35 => {
            abi.fetches(16);
            rt.r[3] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[7] = abi.read32(0x08009E6C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 39;
        },
        36 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x8E);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08009E2B)) return;
            continue :blk 40;
        },
        37 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(low_peel_10.func_0800B5B0, 0x08009CD1)) return;
            continue :blk 6;
        },
        38 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuSub(&rt.r[3], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x08009E6C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 41;
        },
        39 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800B5B0, 0x08009DD1)) return;
            continue :blk 8;
        },
        40 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[3] = abi.read32(0x08009E6C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(low_peel_10.func_0800B5B0, 0x08009D51)) return;
            continue :blk 1;
        },
        42 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800B5B0, 0x08009E4D)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_08009F54() callconv(.c) void {
    if (!abi.enter(0x08009F54)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08009FF8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[5], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080096F4, 0x08009F67)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080096F4, 0x08009FD1)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[5], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_6.func_080096F4, 0x0800A037)) return;
            continue :blk 13;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800A0C8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_08009740, 0x08009F73)) return;
            continue :blk 16;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x08009F97)) return;
            continue :blk 17;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_08009740, 0x08009FDD)) return;
            continue :blk 18;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A005)) return;
            continue :blk 19;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        14 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_6.func_080096F4, 0x0800A0A1)) return;
            continue :blk 22;
        },
        15 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 24;
        },
        18 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 26;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_08009740, 0x0800A043)) return;
            continue :blk 27;
        },
        21 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A067)) return;
            continue :blk 28;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        23 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!map.terrain.readTileGridCall(0x08009F83)) return;
            continue :blk 31;
        },
        24 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x08009FA3)) return;
            continue :blk 32;
        },
        25 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!map.terrain.readTileGridCall(0x08009FED)) return;
            continue :blk 33;
        },
        26 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A011)) return;
            continue :blk 34;
        },
        27 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 35;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 36;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_08009740, 0x0800A0AD)) return;
            continue :blk 37;
        },
        30 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A0D5)) return;
            continue :blk 38;
        },
        31 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08009F8D)) return;
            continue :blk 39;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 40;
        },
        33 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08009FF7)) return;
            continue :blk 41;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 42;
        },
        35 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!map.terrain.readTileGridCall(0x0800A053)) return;
            continue :blk 43;
        },
        36 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A073)) return;
            continue :blk 44;
        },
        37 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 45;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 46;
        },
        39 => {
            abi.fetches(3);
            continue :blk 1;
        },
        40 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x08009FB1)) return;
            continue :blk 47;
        },
        41 => {
            abi.fetches(3);
            continue :blk 4;
        },
        42 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A01F)) return;
            continue :blk 48;
        },
        43 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800A05D)) return;
            continue :blk 49;
        },
        44 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 50;
        },
        45 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!map.terrain.readTileGridCall(0x0800A0BD)) return;
            continue :blk 51;
        },
        46 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A0E1)) return;
            continue :blk 52;
        },
        47 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x08009FBB)) return;
            continue :blk 1;
        },
        48 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A029)) return;
            continue :blk 4;
        },
        49 => {
            abi.fetches(3);
            continue :blk 8;
        },
        50 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A081)) return;
            continue :blk 53;
        },
        51 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800A0C7)) return;
            continue :blk 54;
        },
        52 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 55;
        },
        53 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A08B)) return;
            continue :blk 8;
        },
        54 => {
            abi.fetches(3);
            continue :blk 15;
        },
        55 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A0EF)) return;
            continue :blk 56;
        },
        56 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A0F9)) return;
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn func_0800A100() callconv(.c) void {
    if (!abi.enter(0x0800A100)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800A178);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_080096F4, 0x0800A113)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_080096F4, 0x0800A15B)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_080096F4, 0x0800A19F)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800A204);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A4AC, 0x0800A11F)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A4AC, 0x0800A167)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_080096F4, 0x0800A1E7)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A4AC, 0x0800A1AB)) return;
            continue :blk 22;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 23;
        },
        18 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08007C90, 0x0800A12F)) return;
            continue :blk 24;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 25;
        },
        20 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08007C90, 0x0800A177)) return;
            continue :blk 26;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 27;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        23 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A4AC, 0x0800A1F3)) return;
            continue :blk 30;
        },
        24 => {
            abi.fetches(3);
            continue :blk 1;
        },
        25 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800A13D)) return;
            continue :blk 31;
        },
        26 => {
            abi.fetches(3);
            continue :blk 4;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800A189)) return;
            continue :blk 32;
        },
        28 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08007C90, 0x0800A1BB)) return;
            continue :blk 33;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 34;
        },
        30 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        31 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_08009C24, 0x0800A145)) return;
            continue :blk 1;
        },
        32 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_08009C24, 0x0800A191)) return;
            continue :blk 4;
        },
        33 => {
            abi.fetches(3);
            continue :blk 8;
        },
        34 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800A1C9)) return;
            continue :blk 37;
        },
        35 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08007C90, 0x0800A203)) return;
            continue :blk 38;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 39;
        },
        37 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_08009C24, 0x0800A1D1)) return;
            continue :blk 8;
        },
        38 => {
            abi.fetches(3);
            continue :blk 13;
        },
        39 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800A215)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_08009C24, 0x0800A21D)) return;
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn func_0800A578() callconv(.c) void {
    if (!abi.enter(0x0800A578)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0800A658);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        7 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800A615)) return;
            continue :blk 15;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800A61F)) return;
            continue :blk 16;
        },
        9 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800A643)) return;
            continue :blk 17;
        },
        10 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800A658);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        11 => {
            abi.fetches(3);
            continue :blk 19;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        15 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            continue :blk 8;
        },
        16 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 26;
        },
        17 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            continue :blk 10;
        },
        18 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 27;
        },
        19 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        20 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        22 => {
            abi.fetches(3);
            continue :blk 19;
        },
        23 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0800A6F4);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 32;
        },
        24 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[7], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        26 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800A635)) return;
            continue :blk 37;
        },
        27 => {
            abi.fetches(4);
            if (!map.terrain.queryTileAttrCall(0x0800A6E5)) return;
            continue :blk 38;
        },
        28 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800A5AF)) return;
            continue :blk 39;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800A5B9)) return;
            continue :blk 40;
        },
        30 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800A5DD)) return;
            continue :blk 41;
        },
        31 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800A5F4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        32 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        33 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800A66F)) return;
            continue :blk 46;
        },
        34 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800A679)) return;
            continue :blk 47;
        },
        35 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800A6CF)) return;
            continue :blk 48;
        },
        36 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800A6F4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 49;
        },
        37 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            continue :blk 4;
        },
        38 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            continue :blk 19;
        },
        39 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            continue :blk 29;
        },
        40 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            rt.r[0] = abi.read32(0x0800A5F4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 50;
        },
        41 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            continue :blk 31;
        },
        42 => {
            abi.fetches(3);
            continue :blk 19;
        },
        43 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 27;
        },
        44 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800A6A1)) return;
            continue :blk 51;
        },
        45 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800A6AB)) return;
            continue :blk 52;
        },
        46 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            continue :blk 34;
        },
        47 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            rt.r[0] = abi.read32(0x0800A680);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 53;
        },
        48 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            continue :blk 36;
        },
        49 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            continue :blk 27;
        },
        50 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800A5CF)) return;
            continue :blk 54;
        },
        51 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            continue :blk 45;
        },
        52 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 53;
        },
        53 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 55;
        },
        54 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            continue :blk 21;
        },
        55 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800A6C1)) return;
            continue :blk 56;
        },
        56 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            continue :blk 25;
        },
        else => unreachable,
    }
}

pub fn func_0800A800() callconv(.c) void {
    if (!abi.enter(0x0800A800)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A813)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A913)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800A9B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A821)) return;
            continue :blk 11;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 14;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A96D)) return;
            continue :blk 15;
        },
        10 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A867)) return;
            continue :blk 18;
        },
        13 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800A9B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A91F)) return;
            continue :blk 20;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 21;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A82D)) return;
            continue :blk 22;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A847)) return;
            continue :blk 23;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 24;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A8C1)) return;
            continue :blk 25;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        21 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A979)) return;
            continue :blk 28;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 29;
        },
        23 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A851)) return;
            continue :blk 30;
        },
        24 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A873)) return;
            continue :blk 31;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 32;
        },
        26 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A92B)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A945)) return;
            continue :blk 34;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_08009100, 0x0800A839)) return;
            continue :blk 37;
        },
        30 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_08009F54, 0x0800A859)) return;
            continue :blk 7;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        32 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A8CD)) return;
            continue :blk 40;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 41;
        },
        34 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A94F)) return;
            continue :blk 42;
        },
        35 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A985)) return;
            continue :blk 43;
        },
        36 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A99F)) return;
            continue :blk 44;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 17;
        },
        38 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A87F)) return;
            continue :blk 45;
        },
        39 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A899)) return;
            continue :blk 46;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        41 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(func_08009100, 0x0800A937)) return;
            continue :blk 49;
        },
        42 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(func_08009F54, 0x0800A957)) return;
            continue :blk 5;
        },
        43 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 50;
        },
        44 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A9A9)) return;
            continue :blk 51;
        },
        45 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 52;
        },
        46 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A8A3)) return;
            continue :blk 53;
        },
        47 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A8D9)) return;
            continue :blk 54;
        },
        48 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A8F3)) return;
            continue :blk 55;
        },
        49 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 27;
        },
        50 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(func_08009100, 0x0800A991)) return;
            continue :blk 56;
        },
        51 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(func_08009F54, 0x0800A9B1)) return;
            continue :blk 10;
        },
        52 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_08009100, 0x0800A88B)) return;
            continue :blk 57;
        },
        53 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_08009F54, 0x0800A8AB)) return;
            continue :blk 13;
        },
        54 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 58;
        },
        55 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 59;
        },
        56 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 36;
        },
        57 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 39;
        },
        58 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_08009100, 0x0800A8E5)) return;
            continue :blk 60;
        },
        59 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A8FD)) return;
            continue :blk 61;
        },
        60 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 48;
        },
        61 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_08009F54, 0x0800A905)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_0800AB58() callconv(.c) void {
    if (!abi.enter(0x0800AB58)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08000DAC, 0x0800AB69)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08000DAC, 0x0800ABBD)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(low_peel_6.func_08000DAC, 0x0800AB77)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_3.func_0800AADC, 0x0800ABC9)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[7], rt.r[6], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(low_peel_6.func_08000DAC, 0x0800AC45)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(low_peel_6.func_08000DAC, 0x0800AB87)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x43);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x3);
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800ABD9)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08000DAC, 0x0800AC53)) return;
            continue :blk 19;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x22);
            if (!map.terrain.writeTileGridCall(0x0800AC6D)) return;
            continue :blk 20;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            continue :blk 21;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!map.terrain.writeTileGridCall(0x0800ABAF)) return;
            continue :blk 22;
        },
        18 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(low_peel_6.func_08000DAC, 0x0800ABE3)) return;
            continue :blk 23;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 24;
        },
        20 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(low_peel_6.func_08000DAC, 0x0800AC79)) return;
            continue :blk 25;
        },
        21 => {
            abi.fetches(4);
            if (!map.terrain.writeTileGridCall(0x0800AB95)) return;
            continue :blk 26;
        },
        22 => {
            abi.fetches(3);
            continue :blk 27;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!map.terrain.writeTileGridCall(0x0800AC61)) return;
            continue :blk 30;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        26 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(low_peel_6.func_08000DAC, 0x0800AB9F)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x0800ACF8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        28 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[7], rt.r[6], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(low_peel_6.func_08000DAC, 0x0800ABF3)) return;
            continue :blk 36;
        },
        29 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(low_peel_6.func_08000DAC, 0x0800AC27)) return;
            continue :blk 37;
        },
        30 => {
            abi.fetches(3);
            continue :blk 20;
        },
        31 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x22);
            if (!map.terrain.writeTileGridCall(0x0800AC87)) return;
            continue :blk 38;
        },
        32 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x23);
            if (!map.terrain.writeTileGridCall(0x0800ACB7)) return;
            continue :blk 27;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        34 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08000DAC, 0x0800ACCF)) return;
            continue :blk 41;
        },
        35 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        38 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(low_peel_6.func_08000DAC, 0x0800AC91)) return;
            continue :blk 46;
        },
        39 => {
            abi.fetches(3);
            continue :blk 47;
        },
        40 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x22);
            if (!map.terrain.writeTileGridCall(0x0800AC9F)) return;
            continue :blk 48;
        },
        41 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 49;
        },
        42 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08000DAC, 0x0800AC01)) return;
            continue :blk 50;
        },
        43 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x22);
            if (!map.terrain.writeTileGridCall(0x0800AC1B)) return;
            continue :blk 29;
        },
        44 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x22);
            continue :blk 21;
        },
        45 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            continue :blk 51;
        },
        46 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 40;
        },
        47 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 51;
        },
        48 => {
            abi.fetches(3);
            continue :blk 27;
        },
        49 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 52;
        },
        50 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 53;
        },
        51 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x23);
            if (!map.terrain.writeTileGridCall(0x0800ACAB)) return;
            continue :blk 54;
        },
        52 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(low_peel_6.func_08000DAC, 0x0800ACE7)) return;
            continue :blk 55;
        },
        53 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!map.terrain.writeTileGridCall(0x0800AC0F)) return;
            continue :blk 56;
        },
        54 => {
            abi.fetches(3);
            continue :blk 27;
        },
        55 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 58;
            }
            continue :blk 57;
        },
        56 => {
            abi.fetches(3);
            continue :blk 29;
        },
        57 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!map.terrain.writeTileGridCall(0x0800ACF5)) return;
            continue :blk 59;
        },
        58 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x21);
            if (!map.terrain.writeTileGridCall(0x0800AD07)) return;
            continue :blk 35;
        },
        59 => {
            abi.fetches(3);
            continue :blk 35;
        },
        else => unreachable,
    }
}

pub fn func_0800B22A() callconv(.c) void {
    if (!abi.enter(0x0800B22A)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        5 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B2F7)) return;
            continue :blk 11;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xB6);
            continue :blk 12;
        },
        7 => {
            abi.fetches(3);
            continue :blk 13;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800B324);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 18;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xB6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        12 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0800B5AC);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            continue :blk 21;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 12;
        },
        14 => {
            abi.fetches(3);
            continue :blk 22;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B319)) return;
            continue :blk 23;
        },
        16 => {
            abi.fetches(3);
            continue :blk 24;
        },
        17 => {
            abi.fetches(3);
            continue :blk 13;
        },
        18 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B335)) return;
            continue :blk 25;
        },
        19 => {
            abi.fetches(3);
            continue :blk 13;
        },
        20 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xF3);
            continue :blk 12;
        },
        21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 26;
        },
        22 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xB7);
            continue :blk 12;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xB7);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0800B0D0, 0x0800B509)) return;
            continue :blk 29;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xB6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        26 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        27 => {
            abi.fetches(3);
            continue :blk 13;
        },
        28 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xF2);
            continue :blk 12;
        },
        29 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        30 => {
            abi.fetches(3);
            continue :blk 13;
        },
        31 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xD2);
            continue :blk 12;
        },
        32 => {
            abi.fetches(3);
            continue :blk 28;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xA, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 36;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 37;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 40;
        },
        38 => {
            abi.fetches(3);
            continue :blk 28;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        40 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            if (!map.terrain.queryTileAttrCall(0x0800B545)) return;
            continue :blk 43;
        },
        41 => {
            abi.fetches(3);
            continue :blk 28;
        },
        42 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            if (!map.terrain.queryTileAttrCall(0x0800B52D)) return;
            continue :blk 44;
        },
        43 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xD3);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 22;
        },
        44 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x31);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 45;
        },
        45 => {
            abi.fetches(3);
            continue :blk 28;
        },
        else => unreachable,
    }
}

pub fn func_0800B640() callconv(.c) void {
    if (!abi.enter(0x0800B640)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[7], 0x2A);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[4], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B655)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B695)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800B708);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B6DD)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800B754);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_19.func_0800B12C, 0x0800B661)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_19.func_0800B12C, 0x0800B6A1)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B72B)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_19.func_0800B12C, 0x0800B6E9)) return;
            continue :blk 22;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 23;
        },
        18 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800B673)) return;
            continue :blk 24;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800B687)) return;
            continue :blk 1;
        },
        20 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800B6B3)) return;
            continue :blk 25;
        },
        21 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800B6C7)) return;
            continue :blk 4;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        23 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_19.func_0800B12C, 0x0800B737)) return;
            continue :blk 28;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800B67D)) return;
            continue :blk 29;
        },
        25 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800B6BD)) return;
            continue :blk 30;
        },
        26 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800B6FB)) return;
            continue :blk 31;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800B715)) return;
            continue :blk 8;
        },
        28 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        29 => {
            abi.fetches(3);
            continue :blk 1;
        },
        30 => {
            abi.fetches(3);
            continue :blk 4;
        },
        31 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800B705)) return;
            continue :blk 34;
        },
        32 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800B749)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800B761)) return;
            continue :blk 13;
        },
        34 => {
            abi.fetches(3);
            continue :blk 8;
        },
        35 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800B753)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(3);
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn func_0800B7DC() callconv(.c) void {
    if (!abi.enter(0x0800B7DC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = abi.read32(0x0800B814);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[6] = abi.read32(0x0800B818);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x0800B81C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        7 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.r[12] = rt.r[0];
            rt.r[2] = abi.read32(0x0800B9A4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x0800B9A8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.r[12] = rt.r[0];
            rt.r[2] = abi.read32(0x0800B9A4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x0800B9A8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[6] = abi.read32(0x0800B9A4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x0800B9A8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 21;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 22;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 23;
        },
        19 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], rt.r[7] << 1);
            rt.r[6] = abi.read32(0x0800B9A4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[6] = abi.read32(0x0800B9A8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        20 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 8);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            continue :blk 10;
        },
        22 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[1] << 7);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 28;
        },
        23 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            continue :blk 12;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 29;
        },
        26 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x0800B9AC);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        28 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], rt.r[6] << 1);
            rt.r[6] = abi.read32(0x0800B9A4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[6] = abi.read32(0x0800B9A8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        29 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            continue :blk 20;
        },
        30 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], rt.r[6] << 1);
            rt.r[7] = abi.read32(0x0800B9A4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[7] = abi.read32(0x0800B9A8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        31 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[7] = abi.read32(0x0800B9A4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x0800B9A8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        32 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 33;
        },
        33 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 6;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 40;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 37;
        },
        37 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 41;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 42;
        },
        40 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 6);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            continue :blk 8;
        },
        41 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            continue :blk 31;
        },
        42 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            rt.r[3] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 43;
        },
        43 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], rt.r[6] << 1);
            rt.r[6] = abi.read32(0x0800B9A4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[7] = abi.read32(0x0800B9A8);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        44 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        45 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 46;
        },
        46 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[1]);
            continue :blk 27;
        },
        else => unreachable,
    }
}

pub fn func_0800BA6C() callconv(.c) void {
    if (!abi.enter(0x0800BA6C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B7A4, 0x0800BA77)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(menu.func_0800C314, 0x0800BA87)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800C0DC, 0x0800BA93)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(23);
            rt.r[0] = abi.read32(0x0800BBEC);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read32(0x0800BBF0);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[5] = abi.read32(0x0800BBF4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800BBF8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[3] +% 0x20, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x13);
            if (!map.terrain.readTileGridCall(0x0800BABD)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0xB4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800BAC9)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_19.func_0800E75C, 0x0800BAD1)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[5], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800BBFC, 0x0800BAE3)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800BBFC, 0x0800BAEB)) return;
            continue :blk 17;
        },
        15 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800BBFC, 0x0800BB09)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x0800BBF0);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800BBFC, 0x0800BB1D)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800BBFC, 0x0800BAFD)) return;
            continue :blk 12;
        },
        21 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800BBFC, 0x0800BB35)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800BBFC, 0x0800BB3D)) return;
            continue :blk 27;
        },
        25 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[5], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 32;
        },
        28 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800BD04, 0x0800BB61)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800BD04, 0x0800BB69)) return;
            continue :blk 33;
        },
        30 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800BD04, 0x0800BB89)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x0800BBF0);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        32 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800BBFC, 0x0800BB4F)) return;
            continue :blk 22;
        },
        33 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800BBF0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 36;
        },
        34 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800BD04, 0x0800BB9D)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        36 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800BD04, 0x0800BB7D)) return;
            continue :blk 26;
        },
        37 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        38 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x13);
            if (!map.terrain.readTileGridCall(0x0800BBD9)) return;
            continue :blk 41;
        },
        39 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800BD04, 0x0800BBB5)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800BD04, 0x0800BBBD)) return;
            continue :blk 42;
        },
        41 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0xB4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800BBE5)) return;
            continue :blk 43;
        },
        42 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 44;
        },
        43 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        44 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800BD04, 0x0800BBCF)) return;
            continue :blk 38;
        },
        else => unreachable,
    }
}

pub fn func_0800BDA4() callconv(.c) void {
    if (!abi.enter(0x0800BDA4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[8] = rt.r[2];
            rt.r[0] = abi.read32(0x0800BEB4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x0800BEB8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[4] = abi.read32(0x0800BEBC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_08007B08, 0x0800BDD5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x2A, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x2A);
            continue :blk 2;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800BDF5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800BDFF)) return;
            continue :blk 5;
        },
        9 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(0x0800BEB4);
            rt.r[10] = rt.r[1];
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[3], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.r[4] = abi.read32(0x0800BEB8);
            rt.r[8] = rt.r[4];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = abi.read32(0x0800BEBC);
            rt.r[9] = rt.r[2];
            rt.r[1] +%= rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_19.func_0800A6F8, 0x0800BEA3)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(func_08009AA0, 0x0800BE31)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(16);
            rt.r[3] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] +%= rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(func_08009AA0, 0x0800BE55)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(16);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[6] << 1);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[0] +%= rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08007C3C, 0x0800BEB1)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x5, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        18 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_08009AA0, 0x0800BE79)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(15);
            rt.r[3] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[0] +%= rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 23;
        },
        20 => {
            abi.fetches(3);
            continue :blk 24;
        },
        21 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_10.func_0800EF54, 0x0800BECD)) return;
            continue :blk 25;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        23 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_08009AA0, 0x0800BE9B)) return;
            continue :blk 10;
        },
        24 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        25 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800BED9)) return;
            continue :blk 28;
        },
        26 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(func_0800AB58, 0x0800BEFB)) return;
            continue :blk 29;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(menu.func_080012D0, 0x0800BEE1)) return;
            continue :blk 31;
        },
        29 => {
            abi.fetches(3);
            continue :blk 24;
        },
        30 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(menu.func_080012D0, 0x0800BF09)) return;
            continue :blk 32;
        },
        31 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800BEED)) return;
            continue :blk 33;
        },
        32 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800BF15)) return;
            continue :blk 24;
        },
        33 => {
            abi.fetches(3);
            continue :blk 24;
        },
        else => unreachable,
    }
}

pub fn func_0800BF24() callconv(.c) void {
    if (!abi.enter(0x0800BF24)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(0x0800C034);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x3B, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[2] = rt.r[13] +% 0x4;
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = rt.r[13];
            if (!abi.call(low_peel_6.func_0800C1BC, 0x0800BF51)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(menu.func_0800C314, 0x0800BF43)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 1;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_0800C278, 0x0800BF5B)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menu.func_0800C314, 0x0800BF7F)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(low_peel_10.func_0800C0DC, 0x0800BF63)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!map.terrain.readTileGridCall(0x0800BF6D)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0800C038);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x0800C03C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x0800C040);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(low_peel_6.func_0800C278, 0x0800BF9F)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_3.func_08000EE4, 0x0800BFA5)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_6.func_08007C3C, 0x0800BF77)) return;
            continue :blk 6;
        },
        14 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menu.func_0800C314, 0x0800BFB1)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0800C038);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x0800C03C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x0800C040);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!map.terrain.readTileGridCall(0x0800BFE3)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800C0DC, 0x0800BFD9)) return;
            continue :blk 17;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_6.func_08007C3C, 0x0800BFED)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_0800C044, 0x0800BFF7)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.rebuildMapPropertyLists, 0x0800BFFB)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0800C230, 0x0800C005)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_0800A100, 0x0800C00D)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_19.func_0800A6F8, 0x0800C015)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_08007CC4, 0x0800C01D)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800B9DC, 0x0800C025)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_19.func_0800E75C, 0x0800C02D)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_0800C632() callconv(.c) void {
    if (!abi.enter(0x0800C632)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = ~rt.r[0]; rt.updateNz(rt.r[0]);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 31));
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x48);
            if (!abi.call(low_peel_10.func_0800C438, 0x0800C643)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x68);
            if (!abi.call(low_peel_10.func_0800C438, 0x0800C651)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x88);
            if (!abi.call(low_peel_10.func_0800C438, 0x0800C65F)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 10;
        },
        10 => {
            abi.fetches(48);
            rt.r[3] = abi.read32(0x0800C6C4);
            rt.r[2] = abi.read32(0x0800C6C8);
            rt.r[0] = abi.read32(0x0800C6CC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0800C6D0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x35, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0800C6D4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0800C6D8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[10] = rt.r[2];
            rt.r[1] = abi.read32(0x0800C718);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[8] = rt.r[1];
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[10], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        14 => {
            abi.fetches(3);
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(3);
            continue :blk 19;
        },
        18 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[10] = rt.r[0];
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 12;
        },
        19 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[3] = abi.read32(0x0800C754);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[3] = abi.read32(0x0800C758);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.r[12] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[1], 0x1F);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            rt.r[2] = abi.read32(0x0800C808);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[0]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x20, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x60, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800C80C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0800C83C => continue :blk 31,
                0x0800C8C8 => continue :blk 25,
                0x0800C834 => continue :blk 30,
                0x0800C84C => continue :blk 33,
                0x0800C944 => continue :blk 34,
                0x0800C844 => continue :blk 32,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            continue :blk 35;
        },
        26 => {
            abi.fetches(3);
            continue :blk 35;
        },
        27 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[1], 0x1F);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            rt.r[2] = abi.read32(0x0800C794);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[0]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        28 => {
            abi.fetches(3);
            continue :blk 38;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        30 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C838);
            continue :blk 41;
        },
        31 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C840);
            continue :blk 41;
        },
        32 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C848);
            continue :blk 41;
        },
        33 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C850);
            continue :blk 41;
        },
        34 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x0800C958);
            continue :blk 41;
        },
        35 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 16;
        },
        36 => {
            abi.fetches(3);
            continue :blk 25;
        },
        37 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800C798);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0800C7C8 => continue :blk 43,
                0x0800C8C8 => continue :blk 25,
                0x0800C7C0 => continue :blk 42,
                0x0800C7D8 => continue :blk 45,
                0x0800C944 => continue :blk 34,
                0x0800C7D0 => continue :blk 44,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        38 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[1], 0x1F);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            rt.r[2] = abi.read32(0x0800C87C);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[0]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 25;
            }
            continue :blk 46;
        },
        39 => {
            abi.fetches(3);
            continue :blk 47;
        },
        40 => {
            abi.fetches(3);
            continue :blk 35;
        },
        41 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 48;
        },
        42 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C7C4);
            continue :blk 41;
        },
        43 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C7CC);
            continue :blk 41;
        },
        44 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C7D4);
            continue :blk 41;
        },
        45 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C7DC);
            continue :blk 41;
        },
        46 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800C880);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0800C8B0 => continue :blk 50,
                0x0800C8C8 => continue :blk 25,
                0x0800C8A8 => continue :blk 49,
                0x0800C8C0 => continue :blk 52,
                0x0800C944 => continue :blk 34,
                0x0800C8B8 => continue :blk 51,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        47 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[1], 0x1F);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            rt.r[2] = abi.read32(0x0800C8F8);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[0]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        48 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 55;
        },
        49 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C8AC);
            continue :blk 41;
        },
        50 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C8B4);
            continue :blk 41;
        },
        51 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C8BC);
            continue :blk 41;
        },
        52 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C8C4);
            continue :blk 41;
        },
        53 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800C8FC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0800C92C => continue :blk 57,
                0x0800C95C => continue :blk 54,
                0x0800C924 => continue :blk 56,
                0x0800C93C => continue :blk 59,
                0x0800C944 => continue :blk 34,
                0x0800C934 => continue :blk 58,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        54 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            continue :blk 48;
        },
        55 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(0x0800C9AC);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.r[1] +%= rt.r[12];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[3] = abi.read32(0x0800C9B0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 35;
        },
        56 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C928);
            continue :blk 41;
        },
        57 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C930);
            continue :blk 41;
        },
        58 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C938);
            continue :blk 41;
        },
        59 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C940);
            continue :blk 41;
        },
        else => unreachable,
    }
}

pub fn func_08010144() callconv(.c) void {
    if (!abi.enter(0x08010144)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x08010188);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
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
            abi.fetches(14);
            rt.r[2] = abi.read32(0x0801018C);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(clusters_low_2.func_0800FD54, 0x080102E5)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            continue :blk 10;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08010190);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080101AC => continue :blk 11,
                0x080101EC => continue :blk 12,
                0x0801022C => continue :blk 13,
                0x0801025C => continue :blk 14,
                0x08010298 => continue :blk 15,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        10 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x080102F4);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 16;
        },
        11 => {
            abi.fetches(30);
            rt.r[3] = abi.read32(0x080101E8);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x8);
            if (!dma.copyAutoAbiCall(0x080101E5)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(11);
            rt.r[3] = abi.read32(0x08010228);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 18;
        },
        13 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(0x08010258);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!dma.copyVramCheckedCall(0x08010255)) return;
            continue :blk 19;
        },
        14 => {
            abi.fetches(29);
            rt.r[1] = rt.r[13];
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08010294);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 1);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 17);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            rt.r[0] = rt.r[13];
            if (!abi.call(bios.func_080796C4, 0x08010293)) return;
            continue :blk 20;
        },
        15 => {
            abi.fetches(28);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[3] = abi.read32(0x080102F4);
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x8);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 2);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 17);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
            if (!abi.call(bios.func_080796C0, 0x080102CD)) return;
            continue :blk 10;
        },
        16 => {
            abi.fetches(3);
            continue :blk 4;
        },
        17 => {
            abi.fetches(3);
            continue :blk 10;
        },
        18 => {
            abi.fetches(22);
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x8);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 1);
            if (!abi.call(bios.func_080796C4, 0x08010227)) return;
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            continue :blk 10;
        },
        20 => {
            abi.fetches(3);
            continue :blk 10;
        },
        21 => {
            abi.fetches(3);
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn func_080101FE() callconv(.c) void {
    if (!abi.enter(0x080101FE)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x8);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 1);
            if (!abi.call(bios.func_080796C4, 0x08010227)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x080102F4);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(clusters_low_2.func_0800FD54, 0x080102E5)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x0801018C);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            continue :blk 2;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08010190);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080101AC => continue :blk 10,
                0x080101EC => continue :blk 11,
                0x0801022C => continue :blk 12,
                0x0801025C => continue :blk 13,
                0x08010298 => continue :blk 14,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        9 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(30);
            rt.r[3] = abi.read32(0x080101E8);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x8);
            if (!dma.copyAutoAbiCall(0x080101E5)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(11);
            rt.r[3] = abi.read32(0x08010228);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 0;
        },
        12 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(0x08010258);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!dma.copyVramCheckedCall(0x08010255)) return;
            continue :blk 16;
        },
        13 => {
            abi.fetches(29);
            rt.r[1] = rt.r[13];
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08010294);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 1);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 17);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            rt.r[0] = rt.r[13];
            if (!abi.call(bios.func_080796C4, 0x08010293)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(28);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[3] = abi.read32(0x080102F4);
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x8);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 2);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 17);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
            if (!abi.call(bios.func_080796C0, 0x080102CD)) return;
            continue :blk 2;
        },
        15 => {
            abi.fetches(3);
            continue :blk 2;
        },
        16 => {
            abi.fetches(3);
            continue :blk 2;
        },
        17 => {
            abi.fetches(3);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_08010D00() callconv(.c) void {
    if (!abi.enter(0x08010D00)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            if (!abi.call(hw.clearBgScrollShadows, 0x08010D13)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08010EB0);
            rt.r[8] = rt.r[0];
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            if (!abi.call(low_peel_1.func_08010CD8, 0x08010D1D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[0] = rt.r[8];
            if (!abi.call(low_peel_1.func_08010CC4, 0x08010D25)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0xC);
            rt.r[0] = rt.r[8];
            if (!abi.call(low_peel_1.func_08010CF0, 0x08010D2D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[6] = abi.read32(0x08010EB4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_1.func_08010CD8, 0x08010D37)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x14);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_1.func_08010CC4, 0x08010D3F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_1.func_08010CF0, 0x08010D47)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(0x08010EB8);
            rt.r[1] = abi.read32(rt.r[7] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_1.func_08010CD8, 0x08010D51)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_1.func_08010CC4, 0x08010D59)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_1.func_08010CF0, 0x08010D61)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08010EBC);
            rt.r[10] = rt.r[1];
            rt.r[1] = abi.read32(rt.r[7] +% 0x30);
            rt.r[0] = rt.r[10];
            if (!abi.call(low_peel_1.func_08010CD8, 0x08010D6D)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x34);
            rt.r[0] = rt.r[10];
            if (!abi.call(low_peel_1.func_08010CC4, 0x08010D75)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x3C);
            rt.r[0] = rt.r[10];
            if (!abi.call(low_peel_1.func_08010CF0, 0x08010D7D)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(50);
            rt.r[2] = abi.read32(0x08010EC0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] = rt.r[0];
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[4] = rt.r[8];
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[4]);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = rt.r[10];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.r[2] = rt.r[10];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(low_peel_6.func_08010974, 0x08010DDD)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = abi.read32(0x08010EC4);
            rt.r[9] = rt.r[4];
            rt.r[4] = abi.read32(rt.r[7] +% 0x8);
            rt.r[6] = abi.read32(rt.r[7] +% 0x18);
            rt.r[0] = abi.read32(rt.r[7] +% 0x28);
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[7] +% 0x38);
            rt.r[12] = rt.r[1];
            rt.r[2] = abi.read32(0x08010EC8);
            rt.r[8] = rt.r[2];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            continue :blk 16;
        },
        16 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(0x08010ECC);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[7] +% 0x18);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08010ED0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[7] +% 0x28);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08010ED4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x38);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[1], rt.r[4] << 5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[6] << 5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[8] = rt.r[0];
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[2] << 5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x20);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.r[0] << 5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x30);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[10] = rt.r[1];
            rt.r[2] = abi.read32(0x08010ED8);
            rt.r[12] = rt.r[2];
            continue :blk 18;
        },
        18 => {
            abi.fetches(22);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08010EC8);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08010E7D)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08010ECC);
            rt.r[1] = abi.read32(rt.r[7] +% 0x14);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08010E89)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08010ED0);
            rt.r[1] = abi.read32(rt.r[7] +% 0x24);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08010E95)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08010ED4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x34);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08010EA1)) return;
            continue :blk 23;
        },
        23 => {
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

pub fn func_08010D16() callconv(.c) void {
    if (!abi.enter(0x08010D16)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            if (!abi.call(low_peel_1.func_08010CD8, 0x08010D1D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[0] = rt.r[8];
            if (!abi.call(low_peel_1.func_08010CC4, 0x08010D25)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0xC);
            rt.r[0] = rt.r[8];
            if (!abi.call(low_peel_1.func_08010CF0, 0x08010D2D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[6] = abi.read32(0x08010EB4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_1.func_08010CD8, 0x08010D37)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x14);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_1.func_08010CC4, 0x08010D3F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_1.func_08010CF0, 0x08010D47)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(0x08010EB8);
            rt.r[1] = abi.read32(rt.r[7] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_1.func_08010CD8, 0x08010D51)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_1.func_08010CC4, 0x08010D59)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_1.func_08010CF0, 0x08010D61)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08010EBC);
            rt.r[10] = rt.r[1];
            rt.r[1] = abi.read32(rt.r[7] +% 0x30);
            rt.r[0] = rt.r[10];
            if (!abi.call(low_peel_1.func_08010CD8, 0x08010D6D)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x34);
            rt.r[0] = rt.r[10];
            if (!abi.call(low_peel_1.func_08010CC4, 0x08010D75)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x3C);
            rt.r[0] = rt.r[10];
            if (!abi.call(low_peel_1.func_08010CF0, 0x08010D7D)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(50);
            rt.r[2] = abi.read32(0x08010EC0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] = rt.r[0];
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[4] = rt.r[8];
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[4]);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = rt.r[10];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.r[2] = rt.r[10];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(low_peel_6.func_08010974, 0x08010DDD)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = abi.read32(0x08010EC4);
            rt.r[9] = rt.r[4];
            rt.r[4] = abi.read32(rt.r[7] +% 0x8);
            rt.r[6] = abi.read32(rt.r[7] +% 0x18);
            rt.r[0] = abi.read32(rt.r[7] +% 0x28);
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[7] +% 0x38);
            rt.r[12] = rt.r[1];
            rt.r[2] = abi.read32(0x08010EC8);
            rt.r[8] = rt.r[2];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(0x08010ECC);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[7] +% 0x18);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08010ED0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[7] +% 0x28);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08010ED4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x38);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[1], rt.r[4] << 5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[6] << 5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[8] = rt.r[0];
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[2] << 5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x20);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.r[0] << 5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x30);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[10] = rt.r[1];
            rt.r[2] = abi.read32(0x08010ED8);
            rt.r[12] = rt.r[2];
            continue :blk 16;
        },
        16 => {
            abi.fetches(22);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08010EC8);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08010E7D)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08010ECC);
            rt.r[1] = abi.read32(rt.r[7] +% 0x14);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08010E89)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08010ED0);
            rt.r[1] = abi.read32(rt.r[7] +% 0x24);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08010E95)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08010ED4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x34);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08010EA1)) return;
            continue :blk 21;
        },
        21 => {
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

pub fn func_080119F4() callconv(.c) void {
    if (!abi.enter(0x080119F4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x1C;
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            rt.r[10] = rt.r[2];
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x3C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            rt.r[13] +%= 0x1C;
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
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x43, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            rt.r[1] = abi.read8(rt.r[6] +% 0x1);
            rt.cpuSub(null, rt.r[1], 0x31, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x4D, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            continue :blk 1;
        },
        11 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x08011A64);
            rt.r[0] = abi.read32(0x08011A68);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x32, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(31);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[6] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[2] = abi.read32(0x08011B58);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read8(rt.r[6] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x40, true);
            rt.r[3] = abi.read8(rt.r[6] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[3] = abi.read32(0x08011B5C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[2] = abi.read8(rt.r[6] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 18;
        },
        14 => {
            abi.fetches(24);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1);
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[1] << 8);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[7], rt.r[0] << 8);
            abi.setRegNz(&rt.r[7], rt.r[7] | rt.r[1]);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x2, true);
            rt.r[0] = abi.read32(0x08011B94);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x08011B98);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[12] = rt.r[2];
            rt.r[0] = abi.read32(0x08011B9C);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08011A5B)) return;
            continue :blk 21;
        },
        16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 22;
        },
        17 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x08011AD0);
            rt.r[0] = abi.read32(0x08011AD4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        18 => {
            abi.fetches(9);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x2, true);
            continue :blk 1;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08011BA0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 25;
        },
        20 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08011BC0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x08011BC4);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        21 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 22;
        },
        22 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[10];
            rt.r[2] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[1], rt.r[2] << 6);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x08011A98);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.r[3] = abi.read8(rt.r[4] +% 0x7);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            if (!abi.call(map.terrain.drawUnitMapMetaTile, 0x08011A95)) return;
            continue :blk 28;
        },
        23 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08011AC9)) return;
            continue :blk 29;
        },
        24 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 30;
        },
        25 => {
            abi.fetches(4);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[3] << 1);
            continue :blk 31;
        },
        26 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08011BC8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[2] << 1);
            continue :blk 31;
        },
        27 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x08011BEC);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        28 => {
            abi.fetches(3);
            continue :blk 18;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 30;
        },
        30 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[10];
            rt.r[2] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[1], rt.r[2] << 6);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x08011B04);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.r[3] = abi.read8(rt.r[4] +% 0x7);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            if (!abi.call(map.terrain.drawUnitMapMetaTile, 0x08011B01)) return;
            continue :blk 34;
        },
        31 => {
            abi.fetches(7);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[2] << 1);
            rt.r[5] = rt.r[8];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            continue :blk 35;
        },
        32 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08011BF0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x8);
            continue :blk 25;
        },
        33 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[12] = rt.r[3];
            rt.r[0] = abi.read32(0x08011C64);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[1] << 1);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[2] << 1);
            rt.r[5] = rt.r[8];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[2] = abi.read32(0x08011C68);
            continue :blk 36;
        },
        34 => {
            abi.fetches(3);
            continue :blk 18;
        },
        35 => {
            abi.fetches(21);
            rt.r[3] +%= rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            continue :blk 1;
        },
        36 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        37 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_C) {
                continue :blk 36;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 35;
        },
        else => unreachable,
    }
}

pub fn func_08012078() callconv(.c) void {
    if (!abi.enter(0x08012078)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x080120F0);
            if (!proc.allocProcSlotCall(0x08012083)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080120F4);
            if (!proc.allocProcSlotCall(0x08012097)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[5], rt.r[6], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(3);
            continue :blk 5;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080120F8);
            if (!proc.allocProcSlotCall(0x080120A7)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            continue :blk 5;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(low_peel_10.func_08012BB8, 0x080120B5)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080120FC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0801216C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08012100);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_08011CF0, 0x0801211D)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x39, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_1.func_080119DC, 0x080120DB)) return;
            continue :blk 20;
        },
        18 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x3C);
            if (!abi.call(tail_low.func_0807B44C, 0x0801214D)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(low_peel_6.func_08016F68, 0x080120DF)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_1.func_080119C4, 0x08012153)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x3C);
            if (!abi.call(tail_low.func_0807B44C, 0x080120E5)) return;
            continue :blk 26;
        },
        24 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        25 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_19.func_08011D00, 0x0801215B)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08012104);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(low_peel_6.func_08013248, 0x080120EF)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        28 => {
            abi.fetches(3);
            continue :blk 5;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x40, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 37;
        },
        33 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(low_peel_6.func_08012C7C, 0x080121AF)) return;
            continue :blk 38;
        },
        35 => {
            abi.fetches(3);
            continue :blk 30;
        },
        36 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08012188);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            if (!abi.call(low_peel_6.func_08013248, 0x08012185)) return;
            continue :blk 39;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        38 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(rt.r[4] +% 0x20);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08012228);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 28);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 30);
            abi.setRegNz(&rt.r[1], rt.r[1] << 14);
            rt.r[3] = abi.read16(rt.r[4] +% 0x34);
            abi.setRegNz(&rt.r[2], rt.r[3] << 5);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 19);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x0);
            rt.r[3] = abi.read16(rt.r[4] +% 0x2E);
            if (!abi.call(low_peel_12.func_08052230, 0x080121D1)) return;
            continue :blk 42;
        },
        39 => {
            abi.fetches(3);
            continue :blk 5;
        },
        40 => {
            abi.fetches(3);
            continue :blk 30;
        },
        41 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[7] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 5;
        },
        42 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        43 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_1.func_080119C4, 0x080121DF)) return;
            continue :blk 45;
        },
        44 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_08012C7C, 0x080121EF)) return;
            continue :blk 46;
        },
        45 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_1.func_08012064, 0x080121E7)) return;
            continue :blk 44;
        },
        46 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        47 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_1.func_080119C4, 0x080121FB)) return;
            continue :blk 49;
        },
        48 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        49 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_1.func_08012064, 0x08012203)) return;
            continue :blk 48;
        },
        50 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x70, 0x08012213)) return;
            continue :blk 51;
        },
        51 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 41;
        },
        else => unreachable,
    }
}

pub fn func_08012F28() callconv(.c) void {
    if (!abi.enter(0x08012F28)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[12] = rt.r[0];
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = abi.read32(0x08012F60);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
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
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[1] = rt.r[12];
            rt.cpuSub(null, rt.r[1], 0x10, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_3.func_08012D8C, 0x08012F5F)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0xF, true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[9] = rt.r[3];
            rt.r[10] = rt.r[3];
            rt.r[0] = rt.r[12];
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            continue :blk 10;
        },
        8 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        9 => {
            abi.fetches(3);
            continue :blk 8;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            rt.r[5] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(11);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[6], true);
            rt.r[4] = abi.read32(rt.r[2] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            continue :blk 10;
        },
        15 => {
            abi.fetches(5);
            rt.r[3] = rt.r[9];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[9], rt.r[4], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08012FE0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[8], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(5);
            rt.r[0] = rt.r[9];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            rt.r[8] = rt.r[2];
            rt.r[9] = rt.r[4];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[10] = rt.r[1];
            rt.r[5] = rt.r[10];
            continue :blk 12;
        },
        20 => {
            abi.fetches(6);
            rt.r[3] = rt.r[8];
            rt.cpuSub(&rt.r[1], rt.r[7], rt.r[3], true);
            rt.cpuSub(null, rt.r[1], 0x20, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(9);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuSub(&rt.r[1], rt.r[7], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 2));
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            continue :blk 24;
        },
        22 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 2));
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x10, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x20, true);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(3);
            rt.r[2] = rt.r[8];
            continue :blk 27;
        },
        24 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x20, true);
            abi.write32(rt.r[2] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[2] +% 0x8, rt.r[1]);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x20, true);
            continue :blk 26;
        },
        25 => {
            abi.fetches(3);
            continue :blk 28;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[9], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            continue :blk 24;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 31;
        },
        29 => {
            abi.fetches(21);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[6], true);
            abi.write32(rt.r[3] +% 0x0, rt.r[1]);
            abi.write32(rt.r[3] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.r[0] = rt.r[10];
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[3] = rt.r[9];
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[6], true);
            rt.r[3] = rt.r[8];
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[2] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            continue :blk 32;
        },
        30 => {
            abi.fetches(9);
            rt.r[0] = rt.r[10];
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            continue :blk 32;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[8], true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 34;
        },
        32 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            continue :blk 8;
        },
        33 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            continue :blk 28;
        },
        34 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x40, true);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[2] +% 0x4, rt.r[0]);
            continue :blk 26;
        },
        else => unreachable,
    }
}

pub fn func_08014540() callconv(.c) void {
    if (!abi.enter(0x08014540)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(27);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(0x08014754);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[10];
            abi.setRegNz(&rt.r[7], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[4] = rt.r[13];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.r[0] = rt.r[10];
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_08013578, 0x08014583)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            rt.r[6] = rt.r[9];
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x3C, true);
            rt.cpuAdd(&rt.r[6], rt.r[7], rt.r[6], true);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            if (!abi.call(low_peel_9.func_0807CD24, 0x08014593)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(18);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[0] +%= rt.r[10];
            abi.setRegNz(&rt.r[7], rt.r[0] << 5);
            abi.setRegNz(&rt.r[2], 0x3C);
            rt.r[2] +%= rt.r[9];
            rt.r[8] = rt.r[2];
            rt.r[8] +%= rt.r[7];
            rt.r[5] = rt.r[9];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x4C, true);
            rt.cpuAdd(&rt.r[5], rt.r[7], rt.r[5], true);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            if (!abi.call(math.func_0807C7B8, 0x08014697)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(11);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!abi.call(low_peel_9.func_0807CD24, 0x080145A5)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[6] = rt.r[9];
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x40, true);
            rt.cpuAdd(&rt.r[6], rt.r[7], rt.r[6], true);
            rt.r[4] = rt.r[9];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            if (!abi.call(math.func_0807C7B8, 0x080146AF)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[5] = rt.r[9];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x44, true);
            rt.cpuAdd(&rt.r[5], rt.r[7], rt.r[5], true);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            if (!abi.call(math.func_0807C7B8, 0x080145B9)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(10);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x54, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(math.func_0807C7B8, 0x080146BF)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(13);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x4);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            if (!abi.call(math.func_0807C7B8, 0x080145CF)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(10);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(math.func_0807C7B8, 0x080146CF)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(26);
            rt.r[3] = abi.read32(rt.r[13] +% 0xC);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            rt.r[4] = rt.r[9];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4C, true);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[4], true);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[1] = abi.read32(0x08014758);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[2] +% 0xC);
            rt.r[8] = rt.r[2];
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            if (!abi.call(math.func_0807C7E4, 0x080145FF)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            if (!abi.call(low_peel_13.func_0807CD84, 0x080146D9)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            if (!abi.call(low_peel_17.func_0807C97C, 0x08014605)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            if (!abi.call(low_peel_13.func_0807CD84, 0x080146E5)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(low_peel_13.func_0807CD84, 0x08014609)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x080146F3)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(11);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 20;
        },
        20 => {
            abi.fetches(8);
            rt.r[6] = rt.r[9];
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x50, true);
            rt.cpuAdd(&rt.r[6], rt.r[7], rt.r[6], true);
            rt.r[0] = rt.r[8];
            if (!abi.call(low_peel_5.func_0807CDEC, 0x08014625)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(17);
            rt.r[3] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[3], true);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[2]));
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(low_peel_13.func_0807CD84, 0x08014723)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[13] +%= 0x10;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        23 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            if (!abi.call(low_peel_9.func_0807CD24, 0x08014631)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(low_peel_13.func_0807CD84, 0x08014735)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_17.func_0807C818, 0x08014639)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!sprite_anim.updateSpriteAnimCall(0x08014743)) return;
            continue :blk 22;
        },
        27 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0801475C);
            if (!abi.call(low_peel_17.func_0807C818, 0x0801463F)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(9);
            rt.r[8] = rt.r[0];
            rt.r[3] = abi.read32(rt.r[13] +% 0xC);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            if (!abi.call(math.func_0807C7E4, 0x0801464D)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_9.func_0807CD24, 0x08014655)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_17.func_0807C97C, 0x0801465D)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = rt.r[8];
            if (!abi.call(math.func_0807C7B8, 0x08014665)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(11);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[5]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            rt.r[0] = abi.read16(rt.r[3] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x38, @truncate(rt.r[0]));
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_08018768() callconv(.c) void {
    if (!abi.enter(0x08018768)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[2] = abi.read32(0x080187A0);
            rt.r[1] = abi.read32(0x080187A4);
            rt.r[3] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080187A8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1C);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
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
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x08018953)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080187D0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0801897C);
            rt.r[5] = rt.r[13];
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(0x08018980);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[2], 0x8);
            abi.setRegNz(&rt.r[3], 0x2);
            if (!abi.call(low_peel_6.func_08018734, 0x080187C9)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080187F8);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(0x080187FC);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08018800);
            rt.r[0] = abi.read8(rt.r[6] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[10] = rt.r[5];
            continue :blk 14;
        },
        12 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[3] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            continue :blk 15;
        },
        14 => {
            abi.fetches(13);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[2] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[2] = abi.read32(0x08018974);
            rt.r[1] = abi.read32(0x08018978);
            rt.r[3] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            continue :blk 3;
        },
        15 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[6] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[10] = rt.r[5];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuSub(&rt.r[1], rt.r[0], 0x1, true);
            continue :blk 18;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[8] = rt.r[2];
            continue :blk 19;
        },
        18 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[9] = rt.r[0];
            continue :blk 22;
        },
        20 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        24 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(low_peel_6.func_08018734, 0x08018901)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            continue :blk 29;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.r[1] = abi.read8(rt.r[7] +% 0x1);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(unit.records.createAndRegisterUnit, 0x08018863)) return;
            continue :blk 30;
        },
        28 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x2);
            if (!abi.call(low_peel_6.func_08018734, 0x08018923)) return;
            continue :blk 31;
        },
        29 => {
            abi.fetches(7);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 14;
        },
        30 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            continue :blk 32;
        },
        31 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 29;
        },
        32 => {
            abi.fetches(3);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(28);
            rt.r[0] = rt.r[8];
            rt.r[5] = abi.read8(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            abi.setRegNz(&rt.r[1], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x63);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0xF0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[5] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[5]);
            abi.write16(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[3] +% 0x1, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[3] +% 0x9, @truncate(rt.r[0]));
            abi.write8(rt.r[3] +% 0xA, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 36;
        },
        35 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write8(rt.r[3] +% 0xB, @truncate(rt.r[0]));
            continue :blk 37;
        },
        36 => {
            abi.fetches(4);
            abi.write8(rt.r[3] +% 0xB, @truncate(rt.r[1]));
            continue :blk 37;
        },
        37 => {
            abi.fetches(14);
            rt.r[6] = abi.read8(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 25);
            rt.r[2] = abi.read32(0x08018908);
            rt.r[5] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x12);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x7F);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x6, @truncate(rt.r[0]));
            continue :blk 39;
        },
        39 => {
            abi.fetches(8);
            rt.r[2] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 21);
            rt.r[1] = abi.read8(rt.r[5] +% 0xD);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 28);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        40 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.r[5] = abi.read32(0x0801890C);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            continue :blk 41;
        },
        41 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 22;
        },
        else => unreachable,
    }
}

pub fn func_08018866() callconv(.c) void {
    if (!abi.enter(0x08018866)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(28);
            rt.r[0] = rt.r[8];
            rt.r[5] = abi.read8(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            abi.setRegNz(&rt.r[1], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x63);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0xF0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[5] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[5]);
            abi.write16(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[3] +% 0x1, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[3] +% 0x9, @truncate(rt.r[0]));
            abi.write8(rt.r[3] +% 0xA, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write8(rt.r[3] +% 0xB, @truncate(rt.r[0]));
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[9] = rt.r[0];
            continue :blk 9;
        },
        6 => {
            abi.fetches(13);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[2] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[2] = abi.read32(0x08018974);
            rt.r[1] = abi.read32(0x08018978);
            rt.r[3] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            abi.write8(rt.r[3] +% 0xB, @truncate(rt.r[1]));
            continue :blk 8;
        },
        8 => {
            abi.fetches(14);
            rt.r[6] = abi.read8(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 25);
            rt.r[2] = abi.read32(0x08018908);
            rt.r[5] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x12);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1C);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x7F);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x6, @truncate(rt.r[0]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.r[2] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 21);
            rt.r[1] = abi.read8(rt.r[5] +% 0xD);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 28);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(low_peel_6.func_08018734, 0x08018901)) return;
            continue :blk 19;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 21;
        },
        15 => {
            abi.fetches(3);
            continue :blk 22;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x08018953)) return;
            continue :blk 23;
        },
        17 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.r[5] = abi.read32(0x0801890C);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 9;
        },
        19 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            continue :blk 2;
        },
        20 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.r[1] = abi.read8(rt.r[7] +% 0x1);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(unit.records.createAndRegisterUnit, 0x08018863)) return;
            continue :blk 24;
        },
        21 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x2);
            if (!abi.call(low_peel_6.func_08018734, 0x08018923)) return;
            continue :blk 25;
        },
        22 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080187D0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        23 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0801897C);
            rt.r[5] = rt.r[13];
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(0x08018980);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 28;
        },
        24 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            continue :blk 0;
        },
        25 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 2;
        },
        26 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[2], 0x8);
            abi.setRegNz(&rt.r[3], 0x2);
            if (!abi.call(low_peel_6.func_08018734, 0x080187C9)) return;
            continue :blk 29;
        },
        27 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080187F8);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(0x080187FC);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08018800);
            rt.r[0] = abi.read8(rt.r[6] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        28 => {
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
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[10] = rt.r[5];
            continue :blk 6;
        },
        30 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[3] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            continue :blk 32;
        },
        31 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            continue :blk 32;
        },
        32 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[6] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[10] = rt.r[5];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuSub(&rt.r[1], rt.r[0], 0x1, true);
            continue :blk 35;
        },
        34 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[8] = rt.r[2];
            continue :blk 5;
        },
        35 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 37;
        },
        37 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 35;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 34;
        },
        else => unreachable,
    }
}

pub fn func_08019424() callconv(.c) void {
    if (!abi.enter(0x08019424)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(30);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x2C;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[5], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x10);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            rt.r[10] = rt.r[0];
            rt.r[0] = abi.read32(0x0801946C);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0801945D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08019474);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0xC, rt.r[0]);
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x080194D0);
            continue :blk 4;
        },
        7 => {
            abi.fetches(31);
            abi.write32(rt.r[4] +% 0x20, rt.r[7]);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x3E, true);
            abi.write32(rt.r[13] +% 0x14, rt.r[2]);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x3F, true);
            abi.write32(rt.r[13] +% 0x18, rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x41, true);
            abi.write32(rt.r[13] +% 0x20, rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            abi.write32(rt.r[13] +% 0x1C, rt.r[2]);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x3, true);
            abi.write32(rt.r[13] +% 0x10, rt.r[3]);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x48, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x9, true);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.write32(rt.r[13] +% 0x28, rt.r[2]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write32(rt.r[13] +% 0xC, rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!abi.call(menu.func_08018B68, 0x080194BD)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(26);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = abi.read32(rt.r[13] +% 0x14);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[6]));
            rt.r[1] = rt.r[9];
            rt.r[5] = abi.read32(rt.r[13] +% 0x18);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[13] +% 0x20);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            rt.r[5] = abi.read32(rt.r[13] +% 0x1C);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[13];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[2]));
            rt.r[3] = rt.r[13];
            rt.r[5] = abi.read16(rt.r[3] +% 0x4);
            rt.r[3] = abi.read32(rt.r[13] +% 0x24);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(0x080195A8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0801955D)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(14);
            abi.write32(rt.r[4] +% 0x44, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x28);
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            abi.write16(rt.r[0] +% 0x24, @truncate(rt.r[1]));
            rt.r[3] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[3] << 3);
            abi.write16(rt.r[0] +% 0x26, @truncate(rt.r[1]));
            rt.r[5] = rt.r[8];
            abi.write16(rt.r[0] +% 0x22, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_10.func_08019074, 0x08019575)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 15;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x4);
            if (!abi.call(tail_low.func_0807B44C, 0x080194DB)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            rt.r[2] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[3], rt.r[5] >> 3);
            if (!abi.call(low_peel_10.func_080197D8, 0x0801958F)) return;
            continue :blk 17;
        },
        15 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[6] << 5);
            rt.r[1] = abi.read32(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        16 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x24, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x65, 0x08019595)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(18);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x1C);
            if (!abi.call(proc.func_080192DC, 0x0801950B)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[13] +%= 0x2C;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[10], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(3);
            rt.r[10] = rt.r[0];
            continue :blk 22;
        },
        22 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn func_0801A420() callconv(.c) void {
    if (!abi.enter(0x0801A420)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[9] = rt.r[0];
            rt.r[8] = rt.r[1];
            rt.r[0] = abi.read32(0x0801A470);
            rt.r[1] = rt.r[9];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x4C);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.r[0] = abi.read32(0x0801A474);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[5] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[3] = abi.read32(0x0801A478);
            rt.r[10] = rt.r[3];
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            rt.r[2] = abi.read16(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(0x0801A47C);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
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
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[5] = abi.read32(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(5);
            rt.r[3] = rt.r[8];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        13 => {
            abi.fetches(8);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            abi.write32(rt.r[4] +% 0x8, rt.r[5]);
            continue :blk 9;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 21;
        },
        15 => {
            abi.fetches(3);
            continue :blk 4;
        },
        16 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[4] +% 0x1C);
            abi.setRegNz(&rt.r[3], 0x1C);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        17 => {
            abi.fetches(3);
            continue :blk 9;
        },
        18 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.r[3] = rt.r[8];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        19 => {
            abi.fetches(3);
            continue :blk 9;
        },
        20 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0xF0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        21 => {
            abi.fetches(3);
            continue :blk 3;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            continue :blk 28;
        },
        23 => {
            abi.fetches(5);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 28;
        },
        24 => {
            abi.fetches(3);
            continue :blk 9;
        },
        25 => {
            abi.fetches(11);
            rt.r[3] = abi.read32(rt.r[4] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 27);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        27 => {
            abi.fetches(5);
            abi.write8(rt.r[4] +% 0x1E, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            continue :blk 9;
        },
        28 => {
            abi.fetches(7);
            abi.write16(rt.r[4] +% 0x1C, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x1C);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        29 => {
            abi.fetches(3);
            continue :blk 9;
        },
        30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[1] << 26);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        31 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x90);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        32 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        33 => {
            abi.fetches(3);
            continue :blk 4;
        },
        34 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x2, true);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 4;
        },
        35 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0801A53C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 41;
        },
        36 => {
            abi.fetches(8);
            rt.r[7] = abi.read8(rt.r[4] +% 0x1E);
            rt.r[1] = abi.read32(rt.r[4] +% 0x14);
            rt.r[0] = abi.read32(rt.r[4] +% 0xC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        37 => {
            abi.fetches(3);
            continue :blk 9;
        },
        38 => {
            abi.fetches(7);
            abi.write32(rt.r[4] +% 0x8, rt.r[5]);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 9;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 44;
        },
        40 => {
            abi.fetches(5);
            rt.r[3] = rt.r[8];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 45;
        },
        41 => {
            abi.fetches(3);
            continue :blk 9;
        },
        42 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 43;
        },
        43 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[1], 8));
            rt.r[1] = abi.read32(rt.r[4] +% 0x18);
            rt.r[0] = abi.read32(rt.r[4] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        44 => {
            abi.fetches(6);
            abi.write32(rt.r[4] +% 0x8, rt.r[5]);
            rt.r[3] = rt.r[8];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 48;
        },
        45 => {
            abi.fetches(5);
            rt.r[0] = rt.r[9];
            if (!abi.call(low_peel_3.func_08019FA8, 0x0801A5ED)) return;
            continue :blk 49;
        },
        46 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 47;
        },
        47 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[1], 8));
            rt.r[3] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x30);
            rt.r[1] = abi.read32(rt.r[4] +% 0x34);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_0801574C, 0x0801A53B)) return;
            continue :blk 50;
        },
        48 => {
            abi.fetches(12);
            rt.r[3] = abi.read32(rt.r[4] +% 0x20);
            rt.r[1] = abi.read16(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 27);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 51;
        },
        49 => {
            abi.fetches(3);
            continue :blk 4;
        },
        50 => {
            abi.fetches(3);
            continue :blk 9;
        },
        51 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[1] << 26);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        52 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0801A5DC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 53;
        },
        53 => {
            abi.fetches(8);
            rt.r[6] = abi.read8(rt.r[4] +% 0x1E);
            rt.r[1] = abi.read32(rt.r[4] +% 0x14);
            rt.r[0] = abi.read32(rt.r[4] +% 0xC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        54 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 55;
        },
        55 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[1], 8));
            rt.r[1] = abi.read32(rt.r[4] +% 0x18);
            rt.r[0] = abi.read32(rt.r[4] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        56 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 57;
        },
        57 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[1], 8));
            rt.r[3] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x30);
            rt.r[1] = abi.read32(rt.r[4] +% 0x34);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0801574C, 0x0801A5DB)) return;
            continue :blk 58;
        },
        58 => {
            abi.fetches(3);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_0801AD94() callconv(.c) void {
    if (!abi.enter(0x0801AD94)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[0] = abi.read32(0x0801ADFC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0801AE00);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(low_peel_3.func_0801B654, 0x0801ADAD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0801AE04);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x0801AE08);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(tail_low.func_0807B44C, 0x0801ADBB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0801AE0C);
            rt.r[0] = abi.read32(0x0801AE10);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(tail_low.func_0807B450, 0x0801ADC7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x0801AE14);
            abi.setRegNz(&rt.r[3], 0xF7);
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            if (!abi.call(func_0801B0F0, 0x0801ADE5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x0801AE18);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0801AE10);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_19.func_0801A7A4, 0x0801ADF9)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0801AEC8);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            abi.setRegNz(&rt.r[6], 0x10);
            abi.setRegNz(&rt.r[4], 0x8);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[5], 0xF);
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 11;
        },
        10 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(func_0801B0F0, 0x0801AE4F)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[1], 0xEF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 15;
        },
        15 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0801AEC8);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x18);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[6] = abi.read32(0x0801AEC8);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[9] = rt.r[0];
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            rt.r[0] = abi.read32(0x0801AECC);
            rt.r[10] = rt.r[0];
            rt.cpuAdd(&rt.r[6], rt.r[5], rt.r[1], true);
            continue :blk 20;
        },
        19 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 21;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            if (!abi.call(low_peel_6.func_0801B6B8, 0x0801AE8B)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0801AF64);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_0801AFEC, 0x0801AE91)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0801AF64);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x0801AFC4);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x10, true);
            abi.setRegNz(&rt.r[3], 0xFF);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x20, true);
            continue :blk 31;
        },
        28 => {
            abi.fetches(27);
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0801AED0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[6]);
            continue :blk 17;
        },
        29 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 17;
        },
        30 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[9] = rt.r[0];
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            rt.r[6] = abi.read32(0x0801AF68);
            rt.r[10] = rt.r[6];
            rt.cpuAdd(&rt.r[6], rt.r[5], rt.r[1], true);
            continue :blk 32;
        },
        31 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            if (!abi.call(low_peel_6.func_0801B6B8, 0x0801AF25)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 36;
        },
        34 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 37;
        },
        35 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_0801AFEC, 0x0801AF2B)) return;
            continue :blk 38;
        },
        36 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 34;
        },
        37 => {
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
        38 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(27);
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0801AF6C);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[6]);
            continue :blk 24;
        },
        40 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 24;
        },
        else => unreachable,
    }
}

pub fn func_0801ADAC() callconv(.c) void {
    if (!abi.enter(0x0801ADAC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0801AE04);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x0801AE08);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(tail_low.func_0807B44C, 0x0801ADBB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0801AE0C);
            rt.r[0] = abi.read32(0x0801AE10);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(tail_low.func_0807B450, 0x0801ADC7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x0801AE14);
            abi.setRegNz(&rt.r[3], 0xF7);
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            if (!abi.call(func_0801B0F0, 0x0801ADE5)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x0801AE18);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0801AE10);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_19.func_0801A7A4, 0x0801ADF9)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0801AEC8);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            abi.setRegNz(&rt.r[6], 0x10);
            abi.setRegNz(&rt.r[4], 0x8);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[5], 0xF);
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(func_0801B0F0, 0x0801AE4F)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[1], 0xEF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 14;
        },
        14 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0801AEC8);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x18);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            rt.r[6] = abi.read32(0x0801AEC8);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[9] = rt.r[0];
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            rt.r[0] = abi.read32(0x0801AECC);
            rt.r[10] = rt.r[0];
            rt.cpuAdd(&rt.r[6], rt.r[5], rt.r[1], true);
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 20;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            if (!abi.call(low_peel_6.func_0801B6B8, 0x0801AE8B)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0801AF64);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_0801AFEC, 0x0801AE91)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0801AF64);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x0801AFC4);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x10, true);
            abi.setRegNz(&rt.r[3], 0xFF);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x20, true);
            continue :blk 30;
        },
        27 => {
            abi.fetches(27);
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0801AED0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[6]);
            continue :blk 16;
        },
        28 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 16;
        },
        29 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[9] = rt.r[0];
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            rt.r[6] = abi.read32(0x0801AF68);
            rt.r[10] = rt.r[6];
            rt.cpuAdd(&rt.r[6], rt.r[5], rt.r[1], true);
            continue :blk 31;
        },
        30 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            if (!abi.call(low_peel_6.func_0801B6B8, 0x0801AF25)) return;
            continue :blk 34;
        },
        32 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 35;
        },
        33 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 36;
        },
        34 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_0801AFEC, 0x0801AF2B)) return;
            continue :blk 37;
        },
        35 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 33;
        },
        36 => {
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
        37 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(27);
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0801AF6C);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[6]);
            continue :blk 23;
        },
        39 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 23;
        },
        else => unreachable,
    }
}

pub fn func_0801B0F0() callconv(.c) void {
    if (!abi.enter(0x0801B0F0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x28;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[8] = rt.r[1];
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x10, true);
            abi.write32(rt.r[13] +% 0x24, rt.r[2]);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[2] = abi.read32(0x0801B190);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x20, true);
            abi.setRegNz(&rt.r[5], 0xEF);
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0801B194);
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(0x0801B198);
            rt.r[9] = rt.r[1];
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[6] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[0], rt.r[8], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[12], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[12], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(7);
            rt.r[12] = rt.r[3];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x1, true);
            rt.r[4] = abi.read32(0x0801B19C);
            abi.setRegNz(&rt.r[5], 0xEF);
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[12], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(11);
            rt.r[0] = rt.r[12];
            rt.r[0] +%= rt.r[9];
            abi.setRegNz(&rt.r[2], 0xF);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0801B210);
            continue :blk 20;
        },
        16 => {
            abi.fetches(14);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 21;
        },
        17 => {
            abi.fetches(11);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.r[1] +%= rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[0] +%= rt.r[10];
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 22;
        },
        18 => {
            abi.fetches(4);
            rt.r[0] = rt.r[13];
            continue :blk 23;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        20 => {
            abi.fetches(10);
            rt.r[13] +%= 0x28;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        21 => {
            abi.fetches(3);
            continue :blk 26;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 27;
        },
        23 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 19;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        25 => {
            abi.fetches(12);
            rt.r[7] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.r[0] +%= rt.r[10];
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(0x0801B2A0);
            rt.r[12] = rt.r[0];
            rt.r[4] = abi.read32(0x0801B2A4);
            rt.r[5] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[7], 0xFF);
            continue :blk 31;
        },
        26 => {
            abi.fetches(16);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 4);
            rt.r[0] +%= rt.r[13];
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(0x0801B20C);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x10);
            rt.r[6] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[6]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 8;
        },
        27 => {
            abi.fetches(6);
            rt.r[12] = rt.r[3];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(0x0801B20C);
            abi.setRegNz(&rt.r[5], 0xEF);
            continue :blk 32;
        },
        28 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 33;
        },
        29 => {
            abi.fetches(5);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            continue :blk 34;
        },
        30 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x10, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 35;
        },
        31 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[8], true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        32 => {
            abi.fetches(14);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 26;
        },
        33 => {
            abi.fetches(4);
            rt.r[7] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[3], true);
            continue :blk 23;
        },
        34 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 30;
        },
        35 => {
            abi.fetches(6);
            rt.r[6] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 20;
        },
        36 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 39;
        },
        37 => {
            abi.fetches(12);
            rt.r[2] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0xEF);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 40;
        },
        38 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 41;
        },
        39 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[7]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            continue :blk 37;
        },
        40 => {
            abi.fetches(3);
            continue :blk 5;
        },
        41 => {
            abi.fetches(4);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            continue :blk 34;
        },
        else => unreachable,
    }
}

pub fn func_0801B2B8() callconv(.c) void {
    if (!abi.enter(0x0801B2B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[8] = rt.r[0];
            rt.r[5] = abi.read32(0x0801B3B0);
            rt.r[0] = abi.read32(0x0801B3B4);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0xF);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7C, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[7] = abi.read32(0x0801B3B8);
            rt.r[1] = abi.read32(0x0801B3BC);
            rt.r[10] = rt.r[1];
            continue :blk 4;
        },
        4 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[6], rt.r[4], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(low_peel_6.func_0801AFEC, 0x0801B315)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x1, true);
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(0x0801B3B4);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.r[1] +%= rt.r[12];
            rt.r[2] = abi.read32(0x0801B3BC);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[2] +% 0xD);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0xD);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x30, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0xC);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x0801B3C0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[2], true);
            rt.r[2] = abi.read32(0x0801B3C4);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = rt.r[9];
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(12);
            rt.r[8] = rt.r[4];
            rt.r[5] = abi.read32(0x0801B3B0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x1, true);
            rt.r[9] = rt.r[2];
            rt.r[1] = abi.read32(0x0801B3B4);
            rt.r[0] = abi.read32(0x0801B3BC);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            abi.setRegNz(&rt.r[2], 0xF);
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(9);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 9;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(7);
            ldmRegs(3, &.{ 0 });
            stmRegs(1, &.{ 0 });
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(func_0801B0F0, 0x0801B3CF)) return;
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(6);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            continue :blk 7;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(func_0801AD94, 0x0801B3AF)) return;
            continue :blk 21;
        },
        18 => {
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
        19 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x0801B400);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(8);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0xC);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        21 => {
            abi.fetches(3);
            continue :blk 18;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.r[1] = abi.read32(0x0801B404);
            abi.setRegNz(&rt.r[4], 0xF);
            continue :blk 24;
        },
        23 => {
            abi.fetches(8);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = abi.read32(0x0801B46C);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            abi.setRegNz(&rt.r[6], 0x10);
            continue :blk 25;
        },
        24 => {
            abi.fetches(12);
            rt.r[0] = abi.read8(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        26 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 28;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 31;
        },
        29 => {
            abi.fetches(4);
            if (!abi.call(func_0801AD94, 0x0801B3FF)) return;
            continue :blk 32;
        },
        30 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            continue :blk 28;
        },
        31 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(low_peel_6.func_0801AFEC, 0x0801B43D)) return;
            continue :blk 33;
        },
        32 => {
            abi.fetches(3);
            continue :blk 18;
        },
        33 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = abi.read32(0x0801B470);
            rt.r[2] = abi.read32(0x0801B474);
            abi.setRegNz(&rt.r[3], 0xFF);
            continue :blk 34;
        },
        34 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 18;
        },
        else => unreachable,
    }
}

pub fn func_0801B2BA() callconv(.c) void {
    if (!abi.enter(0x0801B2BA)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[8] = rt.r[0];
            rt.r[5] = abi.read32(0x0801B3B0);
            rt.r[0] = abi.read32(0x0801B3B4);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0xF);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7C, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[7] = abi.read32(0x0801B3B8);
            rt.r[1] = abi.read32(0x0801B3BC);
            rt.r[10] = rt.r[1];
            continue :blk 3;
        },
        3 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[6], rt.r[4], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(low_peel_6.func_0801AFEC, 0x0801B315)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x1, true);
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(0x0801B3B4);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.r[1] +%= rt.r[12];
            rt.r[2] = abi.read32(0x0801B3BC);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[2] +% 0xD);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0xD);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x30, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0xC);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x0801B3C0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[2], true);
            rt.r[2] = abi.read32(0x0801B3C4);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = rt.r[9];
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(12);
            rt.r[8] = rt.r[4];
            rt.r[5] = abi.read32(0x0801B3B0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x1, true);
            rt.r[9] = rt.r[2];
            rt.r[1] = abi.read32(0x0801B3B4);
            rt.r[0] = abi.read32(0x0801B3BC);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            abi.setRegNz(&rt.r[2], 0xF);
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(9);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 8;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(7);
            ldmRegs(3, &.{ 0 });
            stmRegs(1, &.{ 0 });
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(func_0801B0F0, 0x0801B3CF)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(6);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            continue :blk 6;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(func_0801AD94, 0x0801B3AF)) return;
            continue :blk 20;
        },
        17 => {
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
        18 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x0801B400);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(8);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0xC);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        20 => {
            abi.fetches(3);
            continue :blk 17;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.r[1] = abi.read32(0x0801B404);
            abi.setRegNz(&rt.r[4], 0xF);
            continue :blk 23;
        },
        22 => {
            abi.fetches(8);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = abi.read32(0x0801B46C);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            abi.setRegNz(&rt.r[6], 0x10);
            continue :blk 24;
        },
        23 => {
            abi.fetches(12);
            rt.r[0] = abi.read8(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 27;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(4);
            if (!abi.call(func_0801AD94, 0x0801B3FF)) return;
            continue :blk 31;
        },
        29 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            continue :blk 27;
        },
        30 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(low_peel_6.func_0801AFEC, 0x0801B43D)) return;
            continue :blk 32;
        },
        31 => {
            abi.fetches(3);
            continue :blk 17;
        },
        32 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = abi.read32(0x0801B470);
            rt.r[2] = abi.read32(0x0801B474);
            abi.setRegNz(&rt.r[3], 0xFF);
            continue :blk 33;
        },
        33 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 17;
        },
        else => unreachable,
    }
}

test "low_peel_14 exports are callable" {
    try std.testing.expect(@TypeOf(func_08000340) == fn () callconv(.c) void);
}
