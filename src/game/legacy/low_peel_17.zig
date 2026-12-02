//! Low-ROM (< 0x08080000) block-peeled wave 17 (251..500 reachable lines, remaining 87).

const std = @import("std");
const ai = @import("../ai.zig");
const rt = @import("runtime");
const abi = @import("../abi.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const clusters_low = @import("clusters_low.zig");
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
const low_peel_18 = @import("low_peel_18.zig");
const low_peel_2 = @import("low_peel_2.zig");
const low_peel_3 = @import("low_peel_3.zig");
const low_peel_4 = @import("low_peel_4.zig");
const low_peel_5 = @import("low_peel_5.zig");
const low_peel_6 = @import("low_peel_6.zig");
const low_peel_7 = @import("low_peel_7.zig");
const low_peel_8 = @import("low_peel_8.zig");
const low_peel_9 = @import("low_peel_9.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
const tail_low = @import("tail_low.zig");
const turn = @import("../turn.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");
const pathfinding = @import("../pathfinding.zig");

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


pub fn func_08061EA8() callconv(.c) void {
    if (!abi.enter(0x08061EA8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            if (!abi.call(ai.getAiTransportMoveDomainCategory, 0x08061EB9)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[2] = rt.r[13] +% 0x8;
            rt.r[1] = rt.r[13] +% 0x4;
            if (!abi.call(ai.findUnalliedTerrain8InStrategicRoute, 0x08061EC1)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[6] = abi.read32(0x08061F80);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read32(0x08061F84);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[14] = 0x08061ED7;
            rt.g_ret = 0; pathfinding.bindReachabilityGrid();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08061ED7)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.r[14] = 0x08061ECB;
            rt.g_ret = 0; func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08061ECB)) return;
            continue :blk 3;
        },
        5 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08061F88);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            rt.r[2] = abi.read32(0x08061F8C);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x08061F90);
            rt.r[3] = abi.read32(rt.r[3] +% 0x0);
            rt.r[3] = abi.read8(rt.r[3] +% 0xF);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[4] = abi.read32(rt.r[5] +% 0x0);
            rt.r[14] = 0x08061EF1;
            rt.g_ret = 0; tail_low.func_0807B45C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08061EF1)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.r[2] = abi.read32(0x08061F94);
            rt.r[10] = rt.r[2];
            rt.r[9] = rt.r[7];
            continue :blk 16;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x08061F6F;
            rt.g_ret = 0; low_peel_12.func_0806286C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08061F6F)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 13;
        },
        13 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 9;
        },
        14 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 20;
        },
        16 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            rt.r[12] = rt.r[2];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        17 => {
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
        18 => {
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
            continue :blk 19;
        },
        19 => {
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
            continue :blk 23;
        },
        20 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[5], rt.r[1] << 1);
            rt.r[8] = rt.r[9];
            continue :blk 24;
        },
        22 => {
            abi.fetches(7);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 11;
        },
        23 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        24 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read32(0x08061F98);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read32(0x08061F9C);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0xD, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        26 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 22;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xB, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 28;
        },
        28 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08061FA0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 26;
        },
        else => unreachable,
    }
}

pub fn func_08061FA4() callconv(.c) void {
    if (!abi.enter(0x08061FA4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x20;
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            if (!abi.call(ai.getAiTransportMoveDomainCategory, 0x08061FBB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.write32(rt.r[13] +% 0x18, rt.r[1]);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x10, true);
            abi.write32(rt.r[13] +% 0x1C, rt.r[2]);
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            rt.r[2] = abi.read32(rt.r[13] +% 0x18);
            rt.r[3] = abi.read32(rt.r[13] +% 0x1C);
            rt.r[14] = 0x08061FE1;
            rt.g_ret = 0; ai.findNextUnalliedStrategicRouteTarget();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08061FE1)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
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
            rt.r[14] = 0x08061FEB;
            rt.g_ret = 0; low_peel_12.func_080620B0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08061FEB)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            rt.r[2] = abi.read32(0x08062094);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read8(rt.r[2] +% 0xF);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[2] = abi.read32(0x08062098);
            rt.r[4] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[14] = 0x08062003;
            rt.g_ret = 0; tail_low.func_0807B45C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08062003)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.r[14] = 0x08062007;
            rt.g_ret = 0; ai.countReachableAlliedRole2Armed();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08062007)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 11;
        },
        11 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 8;
        },
        12 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 17;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[14] = 0x0806200D;
            rt.g_ret = 0; ai.countReachableAlliedInfantry();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x0806200D)) return;
            continue :blk 18;
        },
        15 => {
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
            continue :blk 16;
        },
        16 => {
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
            continue :blk 19;
        },
        17 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        20 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x0806209C);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            rt.r[12] = rt.r[9];
            rt.r[10] = rt.r[9];
            continue :blk 23;
        },
        22 => {
            abi.fetches(4);
            rt.r[14] = 0x08062093;
            rt.g_ret = 0; low_peel_12.func_0806286C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08062093)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x1, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(3);
            continue :blk 2;
        },
        25 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.r[2] = abi.read32(0x080620A0);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[5], rt.r[1] << 1);
            rt.r[8] = rt.r[10];
            continue :blk 27;
        },
        26 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        27 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        28 => {
            abi.fetches(17);
            rt.r[0] = rt.r[12];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x080620A4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read32(0x080620A8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0xD, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        30 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xB, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 31;
        },
        31 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080620AC);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 29;
        },
        else => unreachable,
    }
}



pub fn func_0806292C() callconv(.c) void {
    if (!abi.enter(0x0806292C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0xC;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.r[1] = abi.read16(rt.r[5] +% 0x2);
            rt.r[4] = rt.r[13] +% 0x4;
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(ai.findCargoUnloadTileAt, 0x0806293F)) return;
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
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.r[1] = abi.read16(rt.r[5] +% 0x2);
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[4] +% 0x2);
            rt.r[1] = abi.read16(rt.r[5] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08062994);
            abi.write32(rt.r[0] +% 0x0, rt.r[7]);
            rt.r[4] = rt.r[13] +% 0x8;
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806297B;
            rt.g_ret = 0; ai.tryEvaluateSecondCargoUnloadAtTile();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806297B)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            continue :blk 6;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 21;
        },
        15 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[4] +% 0x2);
            rt.r[1] = abi.read16(rt.r[5] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        16 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x08062A08);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[3] +% 0x9);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 6);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 6);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x7);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.r[14] = 0x08062A01;
            rt.g_ret = 0; func_080644D8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x08062A01)) return;
            continue :blk 2;
        },
        17 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 18;
        },
        18 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 13;
        },
        19 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        20 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 26;
        },
        21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            continue :blk 23;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            continue :blk 21;
        },
        23 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(0x080629D0);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[3] +% 0x9);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 6);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 6);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.setRegNz(&rt.r[2], 0x7);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.r[14] = 0x080629CF;
            rt.g_ret = 0; func_080644D8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x080629CF)) return;
            continue :blk 27;
        },
        24 => {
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
            continue :blk 25;
        },
        25 => {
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
            continue :blk 28;
        },
        26 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 28;
        },
        27 => {
            abi.fetches(3);
            continue :blk 2;
        },
        28 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}





pub fn func_080644D8() callconv(.c) void {
    if (!abi.enter(0x080644D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(31);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[4] = abi.read32(rt.r[13] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 24);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x080645B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x18, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[6] = abi.read32(0x08064620);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[14] = 0x080645E3;
            rt.g_ret = 0; pathfinding.computeUnitReachableTiles();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080645E3)) return;
            continue :blk 4;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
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
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 16));
            rt.r[5] = abi.read32(0x08064624);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.r[14] = 0x080645FB;
            rt.g_ret = 0; low_peel_14.func_0801DC38();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080645FB)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            rt.r[14] = 0x0806451D;
            rt.g_ret = 0; map.fillReachabilityGrid();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x0806451D)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08064628);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x08064603;
            rt.g_ret = 0; low_peel_4.func_08034850();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x08064603)) return;
            continue :blk 14;
        },
        9 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[2], 0x6);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[14] = 0x08064529;
            rt.g_ret = 0; pathfinding.fillReachabilityDiamond();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x08064529)) return;
            continue :blk 15;
        },
        10 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 11;
        },
        11 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 7;
        },
        12 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 18;
        },
        14 => {
            abi.fetches(6);
            rt.r[6] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[6] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x080645B8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        16 => {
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
            continue :blk 17;
        },
        17 => {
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
            continue :blk 23;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x3);
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 24;
        },
        20 => {
            abi.fetches(43);
            rt.r[2] = abi.read32(0x08064690);
            rt.r[0] = abi.read32(0x08064694);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08064698);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            rt.r[1] = abi.read32(0x0806469C);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write8(rt.r[2] +% 0x5, @truncate(rt.r[0]));
            rt.r[1] = rt.r[13];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x2, @truncate(rt.r[1]));
            rt.r[3] = rt.r[10];
            abi.write8(rt.r[2] +% 0x3, @truncate(rt.r[3]));
            rt.r[0] = rt.r[9];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = rt.r[13];
            rt.r[1] = abi.read8(rt.r[1] +% 0x4);
            abi.write8(rt.r[2] +% 0x6, @truncate(rt.r[1]));
            rt.r[3] = rt.r[13];
            rt.r[3] = abi.read8(rt.r[3] +% 0x8);
            abi.write8(rt.r[2] +% 0x7, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(0x080646A0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.r[1] = abi.read32(0x080646A4);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[2] +% 0x12, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[2] +% 0x13, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080646A8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        21 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x1, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        22 => {
            abi.fetches(5);
            rt.r[1] = rt.r[8];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        23 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        24 => {
            abi.fetches(5);
            rt.r[0] = rt.r[9];
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 31;
        },
        25 => {
            abi.fetches(4);
            rt.r[14] = 0x08064687;
            rt.g_ret = 0; low_peel_13.func_0806447C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x08064687)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080646AC);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[14] = 0x0806468F;
            rt.g_ret = 0; tail_low.func_080796B4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x0806468F)) return;
            continue :blk 32;
        },
        27 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080645BC);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[1], true);
            continue :blk 33;
        },
        28 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            rt.r[1] = abi.read32(0x080645B8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 22;
        },
        29 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080645B4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        30 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08064620);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 35;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806462C);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[14] = 0x0806461F;
            rt.g_ret = 0; tail_low.func_080796B4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x0806461F)) return;
            continue :blk 36;
        },
        32 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[0], rt.r[0]);
            abi.write32(rt.r[6] +% rt.r[3], rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.r[0] = rt.ror32(rt.r[0], rt.r[7] & 0xFF); rt.updateNz(rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.r[4] = rt.ror32(rt.r[4], rt.r[3] & 0xFF); rt.updateNz(rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.r[4] +%= rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.r[0] = ~rt.r[2]; rt.updateNz(rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.write32(rt.r[6] +% rt.r[2], rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            func_080646B0(); return;
        },
        33 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        34 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0xA);
            rt.r[9] = rt.r[3];
            continue :blk 1;
        },
        35 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xB);
            rt.r[9] = rt.r[0];
            continue :blk 1;
        },
        36 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0]);
            rt.r[4] +%= rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xC0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.write32(rt.r[7] +% rt.r[3], rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.write32(rt.r[6] +% rt.r[2], rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            continue :blk 20;
        },
        37 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080645C0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 39;
        },
        38 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[2] = abi.read32(0x080645B8);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 28;
        },
        39 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080645C4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[14] = 0x08064579;
            rt.g_ret = 0; unit.areUnitsSameTeam();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x08064579)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 41;
        },
        41 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[8] +%= rt.r[0];
            continue :blk 38;
        },
        else => unreachable,
    }
}

pub fn func_080646B0() callconv(.c) void {
    if (!abi.enter(0x080646B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[8] = rt.r[1];
            if (!abi.call(func_080651AC, 0x080646CB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x080646FC);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            if (!abi.call(map.canActiveUnitCaptureTile, 0x080646D7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[14] = 0x080646F7;
            rt.g_ret = 0; pathfinding.computeUnitReachableTiles();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080646F7)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x3);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[14] = 0x080646F1;
            rt.g_ret = 0; func_080644D8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080646F1)) return;
            continue :blk 3;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 9;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08064810);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        10 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 11;
        },
        11 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 8;
        },
        12 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 18;
        },
        14 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x1, true);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        16 => {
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
            continue :blk 17;
        },
        17 => {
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
            continue :blk 23;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806480C);
            abi.setRegNz(&rt.r[2], rt.r[6] << 2);
            rt.r[10] = rt.r[2];
            rt.cpuAdd(&rt.r[7], rt.r[2], rt.r[0], true);
            continue :blk 24;
        },
        20 => {
            abi.fetches(3);
            rt.r[6] = abi.read32(rt.r[13] +% 0x8);
            continue :blk 9;
        },
        21 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x3);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[14] = 0x080647FD;
            rt.g_ret = 0; func_080644D8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080647FD)) return;
            continue :blk 22;
        },
        22 => {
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
        23 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        24 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[14] = 0x08064731;
            rt.g_ret = 0; map.canActiveUnitCaptureTile();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x08064731)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[1] = abi.read32(0x08064810);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 20;
        },
        27 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 28;
        },
        28 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x08064810);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[6] << 1);
            rt.r[2] = abi.read32(0x08064814);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08064818);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        30 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuSub(null, rt.r[0], rt.r[8], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        31 => {
            abi.fetches(21);
            rt.r[2] = abi.read32(0x08064810);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[2] = abi.read32(0x08064814);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x08064818);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(0x0806481C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0806480C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(5);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[9] = rt.r[6];
            rt.r[8] = rt.r[0];
            continue :blk 26;
        },
        33 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[0], rt.r[8], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(11);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[8], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 32;
        },
        else => unreachable,
    }
}

pub fn func_08064C94() callconv(.c) void {
    if (!abi.enter(0x08064C94)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0xC;
            if (!abi.call(low_peel_13.func_080650B8, 0x08064C9D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(func_080646B0, 0x08064CA1)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08064D38);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08064D3C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.modUnsigned32Call(0x08064CB1)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.r[14] = 0x08064CCD;
            rt.g_ret = 0; low_peel_13.func_08065300();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064CCD)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08064D40);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[14] = 0x08064CC3;
            rt.g_ret = 0; state.func_0801BFD0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064CC3)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[14] = 0x08064CD3;
            rt.g_ret = 0; ai.initAiAttackRangeCap();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064CD3)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 4;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(15);
            rt.r[7] = abi.read32(0x08064D44);
            rt.r[6] = abi.read32(0x08064D3C);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.r[1] = abi.read8(rt.r[2] +% 0x3);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[3] = rt.r[13] +% 0x4;
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            rt.r[14] = 0x08064CED;
            rt.g_ret = 0; tail_low.func_0807B45C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064CED)) return;
            continue :blk 16;
        },
        12 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 13;
        },
        13 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 10;
        },
        14 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 19;
        },
        16 => {
            abi.fetches(4);
            rt.r[14] = 0x08064CF1;
            rt.g_ret = 0; low_peel_11.func_08025DFC();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064CF1)) return;
            continue :blk 20;
        },
        17 => {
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
            continue :blk 18;
        },
        18 => {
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
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[14] = 0x08064CF7;
            rt.g_ret = 0; ai.countActiveArmyUnitsByClass();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064CF7)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08064D48);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x9);
            rt.r[14] = 0x08064D01;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064D01)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[14] = 0x08064D07;
            rt.g_ret = 0; ai.popNextAvailableAiTargetGroup();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064D07)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x39);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            rt.r[4] = abi.read8(rt.r[5] +% 0x1);
            rt.r[5] = abi.read8(rt.r[5] +% 0x2);
            rt.r[1] = abi.read32(0x08064D4C);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        26 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064DD8);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x14);
            abi.setRegNz(&rt.r[3], 0x2);
            rt.r[14] = 0x08064D35;
            rt.g_ret = 0; low_peel_12.func_080630B8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064D35)) return;
            continue :blk 31;
        },
        28 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[14] = 0x08064D5D;
            rt.g_ret = 0; low_peel_12.func_080630B8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064D5D)) return;
            continue :blk 32;
        },
        29 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x39);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[0]));
            rt.r[14] = 0x08064D8B;
            rt.g_ret = 0; low_peel_13.func_080665B8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064D8B)) return;
            continue :blk 33;
        },
        30 => {
            abi.fetches(4);
            rt.r[14] = 0x08064DED;
            rt.g_ret = 0; func_0806606C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064DED)) return;
            continue :blk 34;
        },
        31 => {
            abi.fetches(3);
            continue :blk 32;
        },
        32 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[0]);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            rt.r[0] = rt.r[13] +% 0x8;
            rt.r[14] = 0x08064D69;
            rt.g_ret = 0; low_peel_18.func_08060078();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064D69)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x14);
            abi.setRegNz(&rt.r[3], 0x78);
            rt.r[14] = 0x08064D9D;
            rt.g_ret = 0; tail_low.func_0807B45C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064D9D)) return;
            continue :blk 36;
        },
        34 => {
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        35 => {
            abi.fetches(3);
            continue :blk 34;
        },
        36 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08064DDC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[14] = 0x08064DA5;
            rt.g_ret = 0; ai.collectReachableCapturableProperties();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064DA5)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.r[1] = abi.read8(rt.r[2] +% 0x3);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.cpuSub(&rt.r[3], 0, rt.r[3], true);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x78);
            rt.r[14] = 0x08064DBF;
            rt.g_ret = 0; tail_low.func_0807B45C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064DBF)) return;
            continue :blk 40;
        },
        39 => {
            abi.fetches(4);
            rt.r[14] = 0x08064DE9;
            rt.g_ret = 0; func_0806606C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064DE9)) return;
            continue :blk 30;
        },
        40 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08064DE0);
            rt.r[5] = rt.r[13] +% 0x8;
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x08064DCB;
            rt.g_ret = 0; ai.findReachableEmptyTransportCopterTile();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064DCB)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 42;
        },
        42 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x08064DD7;
            rt.g_ret = 0; low_peel_18.func_08060078();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064DD7)) return;
            continue :blk 43;
        },
        43 => {
            abi.fetches(3);
            continue :blk 30;
        },
        else => unreachable,
    }
}

pub fn func_08064DF4() callconv(.c) void {
    if (!abi.enter(0x08064DF4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x08064E5C);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08064E60);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08064E64);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x08064E09)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08064E68);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[3] = abi.read8(rt.r[2] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x08064E6C);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.r[1] = abi.read8(rt.r[2] +% 0x3);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x78);
            rt.r[14] = 0x08064E2D;
            rt.g_ret = 0; tail_low.func_0807B45C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08064E2D)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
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
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x79);
            rt.r[14] = 0x08064E33;
            rt.g_ret = 0; pathfinding.expandReachableFrontier();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08064E33)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.r[14] = 0x08064F29;
            rt.g_ret = 0; low_peel_12.func_08062524();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08064F29)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x08064E39;
            rt.g_ret = 0; ai.collectReachableCargoPickupUnits();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08064E39)) return;
            continue :blk 15;
        },
        10 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 12;
        },
        12 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 8;
        },
        13 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 18;
        },
        15 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x08064E70);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[4] = abi.read32(0x08064E74);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[6] = rt.r[13] +% 0x4;
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[14] = 0x08064E4F;
            rt.g_ret = 0; ai.popLowestScoreTileIntoOut();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08064E4F)) return;
            continue :blk 19;
        },
        16 => {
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
            continue :blk 17;
        },
        17 => {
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
            continue :blk 20;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 20;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        21 => {
            abi.fetches(4);
            rt.r[14] = 0x08064E5B;
            rt.g_ret = 0; func_08064F30();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08064E5B)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(30);
            rt.r[3] = abi.read32(0x08064EF4);
            rt.r[0] = abi.read32(0x08064EF8);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[6] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x08064EFC);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x12, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[6] +% 0x2);
            rt.r[2] = rt.r[13] +% 0x4;
            rt.r[14] = 0x08064EB1;
            rt.g_ret = 0; ai.findAdjacentShoreOrPortTile();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08064EB1)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(3);
            continue :blk 10;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(14);
            rt.r[3] = abi.read32(0x08064F00);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[6] +% 0x2);
            rt.r[5] = abi.read32(0x08064F04);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[4] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x78);
            rt.r[14] = 0x08064ED1;
            rt.g_ret = 0; tail_low.func_0807B45C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08064ED1)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x08064F08);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x3);
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = abi.read8(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[1] +% rt.r[4]));
            rt.r[14] = 0x08064EE9;
            rt.g_ret = 0; ai.getUnitEffectiveMoveRange();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08064EE9)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[14] = 0x08064EF3;
            rt.g_ret = 0; low_peel_18.func_08060078();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08064EF3)) return;
            continue :blk 30;
        },
        29 => {
            abi.fetches(13);
            rt.r[0] = rt.r[13] +% 0x4;
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x2);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[14] = 0x08064F23;
            rt.g_ret = 0; func_080644D8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08064F23)) return;
            continue :blk 31;
        },
        30 => {
            abi.fetches(3);
            continue :blk 10;
        },
        31 => {
            abi.fetches(3);
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn func_08064F30() callconv(.c) void {
    if (!abi.enter(0x08064F30)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x0806500C);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x08065010);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[0] = abi.read32(0x08065014);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            if (!abi.call(ai.buildAiProductionFacilityQueue, 0x08064F4F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[7], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = rt.r[13] +% 0x4;
            rt.r[0] = abi.read32(0x08065014);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08065018);
            rt.r[8] = rt.r[1];
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.r[14] = 0x08064FD5;
            rt.g_ret = 0; func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08064FD5)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0806502C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x08065030);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[14] = 0x08064FE1;
            rt.g_ret = 0; pathfinding.bindReachabilityGrid();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08064FE1)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(9);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[3], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(14);
            rt.r[3] = abi.read32(0x0806501C);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[4] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x17);
            abi.setRegNz(&rt.r[3], 0x78);
            rt.r[14] = 0x08064FF9;
            rt.g_ret = 0; tail_low.func_0807B45C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08064FF9)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(12);
            rt.r[3] = abi.read32(0x0806501C);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[4] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x17);
            abi.setRegNz(&rt.r[3], 0x78);
            rt.r[14] = 0x08064F7D;
            rt.g_ret = 0; tail_low.func_0807B45C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08064F7D)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[7], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 2;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[14] = 0x08064FFF;
            rt.g_ret = 0; low_peel_18.func_080602D8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08064FFF)) return;
            continue :blk 19;
        },
        14 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(0x08065020);
            rt.r[0] = abi.read32(0x08065024);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], rt.r[1] << 16);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 20;
        },
        15 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 16;
        },
        16 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 12;
        },
        17 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 23;
        },
        19 => {
            abi.fetches(9);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        20 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[9] = rt.r[2];
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[2] = abi.read32(0x08065010);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[2], rt.r[1] << 16);
            rt.r[1] = abi.read32(0x08065028);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            continue :blk 10;
        },
        21 => {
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
            continue :blk 22;
        },
        22 => {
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
            continue :blk 24;
        },
        23 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 24;
        },
        24 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_080651AC() callconv(.c) void {
    if (!abi.enter(0x080651AC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[6] = abi.read32(0x080652D8);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read32(0x080652DC);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[4] = abi.read32(0x080652E0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[2] = abi.read32(0x080652E4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xE0);
            rt.r[1] = abi.read32(0x080652E8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080652EC);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x080652F0);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x3);
            rt.r[14] = 0x08065203;
            rt.g_ret = 0; tail_low.func_0807B45C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08065203)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = abi.read32(0x080652D8);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[9] = rt.r[3];
            abi.setRegNz(&rt.r[6], rt.r[4] << 16);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        9 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 10;
        },
        10 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 7;
        },
        11 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 17;
        },
        13 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080652F4);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[4], rt.r[0] << 1);
            rt.r[8] = rt.r[4];
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[7], rt.r[0], rt.r[1], true);
            continue :blk 18;
        },
        14 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[2], true);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 1;
        },
        15 => {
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
            continue :blk 16;
        },
        16 => {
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
            continue :blk 19;
        },
        17 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        18 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        20 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[3] = abi.read32(0x080652E0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read32(0x080652D8);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 14;
        },
        22 => {
            abi.fetches(25);
            rt.r[1] = abi.read32(0x080652F8);
            rt.r[4] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(0x080652FC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 16);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 14);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[14] = 0x08065281;
            rt.g_ret = 0; unit.areUnitsSameTeam();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08065281)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(5);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x080652DC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x2);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[14] = 0x080652A1;
            rt.g_ret = 0; func_080644D8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x080652A1)) return;
            continue :blk 21;
        },
        else => unreachable,
    }
}

pub fn func_08065608() callconv(.c) void {
    if (!abi.enter(0x08065608)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.r[9] = rt.r[1];
            rt.r[4] = abi.read32(0x080656EC);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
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
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[14] = 0x08065633;
            rt.g_ret = 0; pathfinding.computeUnitReachableTiles();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x08065633)) return;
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
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080656F0);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.cpuSub(null, rt.r[5], rt.r[3], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080656F4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[5], rt.r[3], rt.r[5], true);
            continue :blk 13;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[9], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 14;
        },
        9 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 10;
        },
        10 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 6;
        },
        11 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 17;
        },
        13 => {
            abi.fetches(5);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[12], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x080656EC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            rt.r[0] = rt.r[9];
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x9);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[14] = 0x080656DB;
            rt.g_ret = 0; func_080644D8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080656DB)) return;
            continue :blk 1;
        },
        15 => {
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
            continue :blk 16;
        },
        16 => {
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
            continue :blk 20;
        },
        17 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 20;
        },
        18 => {
            abi.fetches(11);
            rt.r[3] = abi.read8(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[3] << 25);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 25);
            rt.r[0] = abi.read8(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[4], rt.r[0] << 25);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 25);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x64, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0xC, true);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 8;
        },
        20 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        21 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[2] +% 0x7);
            rt.r[3] = abi.read8(rt.r[6] +% 0x7);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 25);
            rt.cpuSub(null, rt.r[0], rt.r[8], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(14);
            rt.r[3] = abi.read8(rt.r[2] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[1] = abi.read32(0x080656F8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x2);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[9] = rt.r[1];
            rt.r[10] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[4] >> 25);
            rt.r[8] = rt.r[4];
            continue :blk 19;
        },
        else => unreachable,
    }
}

pub fn func_080656FC() callconv(.c) void {
    if (!abi.enter(0x080656FC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x08065734);
            rt.r[10] = rt.r[0];
            rt.r[4] = abi.read32(0x08065738);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x0806573C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x08065719)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08065740);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(pathfinding.computeUnitReachableTiles, 0x08065721)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08065744);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(0x08065748);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[8] = rt.r[2];
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = abi.read32(0x08065838);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[6] +%= rt.r[8];
            rt.r[9] = rt.r[6];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            rt.r[1] = rt.r[13];
            rt.r[0] = abi.read32(0x08065854);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0806583C);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[7], rt.r[0], rt.r[1], true);
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            rt.r[8] = rt.r[9];
            rt.r[6] = abi.read32(0x08065838);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            continue :blk 3;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = rt.r[13];
            rt.r[14] = 0x08065837;
            rt.g_ret = 0; low_peel_18.func_08060078();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 11; }
            if (!rt.recompCalled(0x08065837)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.r[14] = 0x0806585D;
            rt.g_ret = 0; func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 11; }
            if (!rt.recompCalled(0x0806585D)) return;
            continue :blk 13;
        },
        10 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(3);
            continue :blk 13;
        },
        13 => {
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
        14 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[6] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[6] << 1);
            rt.r[2] = abi.read32(0x08065840);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[3] = abi.read32(0x08065838);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 7;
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
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08065844);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(0x08065848);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            rt.r[14] = 0x080657A3;
            rt.g_ret = 0; unit.isUnitAlliedWithTileOwner();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 11; }
            if (!rt.recompCalled(0x080657A3)) return;
            continue :blk 23;
        },
        19 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 11; }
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 11; }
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
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 26;
        },
        23 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 27;
        },
        24 => {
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
            continue :blk 25;
        },
        25 => {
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
            continue :blk 28;
        },
        26 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 28;
        },
        27 => {
            abi.fetches(28);
            rt.r[0] = abi.read32(0x0806584C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[6] = abi.read32(0x08065850);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[3] = abi.read32(0x08065840);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[6] = abi.read32(0x08065848);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1A, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 29;
        },
        28 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        29 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 30;
        },
        30 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn func_08065900() callconv(.c) void {
    if (!abi.enter(0x08065900)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0xC;
            rt.r[0] = abi.read32(0x08065948);
            rt.r[7] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[13] +% 0x4;
            if (!abi.call(ai.initAiAttackRangeCap, 0x0806590F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x0806594C);
            rt.r[6] = abi.read32(0x08065950);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.r[1] = abi.read8(rt.r[2] +% 0x3);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[3] = rt.r[13] +% 0x4;
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[4] = abi.read32(rt.r[5] +% 0x0);
            if (!tail_low.callViaR4Call(0x08065929)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(ai.expandReachabilityByActiveUnitRange, 0x0806592D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x08065954);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x20, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[14] = 0x0806595F;
            rt.g_ret = 0; ai.collectReachableActiveArmyInfantryTiles();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806595F)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[14] = 0x08065947;
            rt.g_ret = 0; ai.collectReachableActiveArmyLanderTiles();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08065947)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080659BC);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[4] = abi.read32(0x080659C0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[4]);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            rt.r[5] = rt.r[13] +% 0x8;
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[14] = 0x08065975;
            rt.g_ret = 0; ai.popLowestScoreTileIntoOut();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08065975)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 13;
        },
        13 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 10;
        },
        14 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 20;
        },
        16 => {
            abi.fetches(4);
            rt.r[14] = 0x0806597F;
            rt.g_ret = 0; func_0806606C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806597F)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(26);
            rt.r[3] = abi.read32(0x080659C4);
            rt.r[0] = abi.read32(0x080659C8);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[5] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[4] = abi.read32(0x080659CC);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x12, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x080659AF;
            rt.g_ret = 0; low_peel_18.func_08060078();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080659AF)) return;
            continue :blk 21;
        },
        18 => {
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
            continue :blk 19;
        },
        19 => {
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
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 22;
        },
        21 => {
            abi.fetches(4);
            rt.r[14] = 0x080659B3;
            rt.g_ret = 0; func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080659B3)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        23 => {
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_080659D0() callconv(.c) void {
    if (!abi.enter(0x080659D0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0xC;
            rt.r[0] = abi.read32(0x08065A28);
            rt.r[7] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[13] +% 0x4;
            if (!abi.call(ai.initAiAttackRangeCap, 0x080659DF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08065A2C);
            rt.r[6] = abi.read32(0x08065A30);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.r[1] = abi.read8(rt.r[2] +% 0x3);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[3] = rt.r[13] +% 0x4;
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[4] = abi.read32(rt.r[5] +% 0x0);
            if (!tail_low.callViaR4Call(0x080659F9)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(ai.expandReachabilityByActiveUnitRange, 0x080659FD)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(ai.collectReachableCapturableProperties, 0x08065A03)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x08065A34);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            rt.r[14] = 0x08065A43;
            rt.g_ret = 0; ai.countActiveArmyUnitsByClass();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08065A43)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[14] = 0x08065A1D;
            rt.g_ret = 0; ai.countActiveArmyUnitsByClass();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08065A1D)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08065A84);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0xC);
            abi.setRegNz(&rt.r[2], 0x2);
            continue :blk 12;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08065A38);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0xC);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 12;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x08065A88);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[4] = abi.read32(0x08065A8C);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[4]);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            rt.r[5] = rt.r[13] +% 0x8;
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.r[14] = 0x08065A67;
            rt.g_ret = 0; ai.assignAiZoneTargetFromNodeList();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08065A67)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 14;
        },
        14 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 11;
        },
        15 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 20;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        18 => {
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
            continue :blk 19;
        },
        19 => {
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
            continue :blk 23;
        },
        20 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        21 => {
            abi.fetches(4);
            rt.r[14] = 0x08065A71;
            rt.g_ret = 0; func_0806606C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08065A71)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x08065A77;
            rt.g_ret = 0; low_peel_18.func_08060078();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08065A77)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        24 => {
            abi.fetches(4);
            rt.r[14] = 0x08065A7B;
            rt.g_ret = 0; func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08065A7B)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08065C74() callconv(.c) void {
    if (!abi.enter(0x08065C74)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x18;
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[10] = rt.r[1];
            rt.r[0] = rt.r[13] +% 0x4;
            if (!abi.call(ai.initAiAttackRangeCap, 0x08065C8F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            rt.r[4] = abi.read32(0x08065CC4);
            rt.r[5] = abi.read32(0x08065CC8);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.r[1] = abi.read8(rt.r[2] +% 0x3);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[3] = rt.r[13] +% 0x4;
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[6] = rt.r[10];
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            if (!tail_low.callViaR4Call(0x08065CA9)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x08065CCC);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(0x08065CD0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = abi.read32(0x08065CD4);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            abi.write32(rt.r[13] +% 0x10, rt.r[2]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08065E34);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x1, true);
            abi.write32(rt.r[13] +% 0x14, rt.r[3]);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.r[14] = 0x08065E17;
            rt.g_ret = 0; func_0806606C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 11; }
            if (!rt.recompCalled(0x08065E17)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.r[14] = 0x08065E1D;
            rt.g_ret = 0; low_peel_18.func_08060078();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 11; }
            if (!rt.recompCalled(0x08065E1D)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(3);
            continue :blk 13;
        },
        10 => {
            abi.fetches(8);
            rt.r[9] = rt.r[0];
            rt.r[2] = abi.read32(0x08065DB4);
            rt.r[12] = rt.r[2];
            rt.r[3] = abi.read32(0x08065DB8);
            rt.r[8] = rt.r[3];
            rt.r[7] = abi.read32(0x08065DBC);
            continue :blk 14;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(4);
            rt.r[14] = 0x08065E21;
            rt.g_ret = 0; func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 11; }
            if (!rt.recompCalled(0x08065E21)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(5);
            rt.r[6] = abi.read32(rt.r[13] +% 0x14);
            rt.r[1] = abi.read32(0x08065E30);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 3;
        },
        14 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.r[1] = abi.read32(0x08065DC0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        17 => {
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
        18 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[0] = rt.r[9];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 26;
        },
        20 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 11; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 21;
        },
        21 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 11; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 16;
        },
        22 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        23 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 29;
        },
        24 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x3, true);
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 2));
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        26 => {
            abi.fetches(3);
            continue :blk 14;
        },
        27 => {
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
            continue :blk 28;
        },
        28 => {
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
            continue :blk 32;
        },
        29 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 32;
        },
        30 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x3, true);
            continue :blk 31;
        },
        31 => {
            abi.fetches(30);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 2));
            rt.r[4] = rt.r[12];
            abi.setRegNz(&rt.r[0], 0x2C);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x14, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x18, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = rt.r[8];
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        33 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(7);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            continue :blk 36;
        },
        36 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 37;
        },
        37 => {
            abi.fetches(13);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[1] = abi.read32(0x08065DC4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(0x08065DC8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x08065DCC);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = abi.read32(0x08065DD0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[3] = abi.read32(0x08065DD4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            continue :blk 40;
        },
        39 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 40;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[10], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 41;
        },
        41 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            continue :blk 19;
        },
        else => unreachable,
    }
}

pub fn func_08065E38() callconv(.c) void {
    if (!abi.enter(0x08065E38)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x1C;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write32(rt.r[13] +% 0x10, rt.r[1]);
            rt.r[4] = abi.read32(0x08065E6C);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(unit.isArmyAlive, 0x08065E55)) return;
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
            rt.r[14] = 0x08065E69;
            rt.g_ret = 0; func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08065E69)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[14] = 0x08065E61;
            rt.g_ret = 0; unit.armyHasHq();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08065E61)) return;
            continue :blk 6;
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
            abi.fetches(3);
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 2;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        9 => {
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
        10 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08065F84);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x29, true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2A, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[7] = abi.read32(0x08065F88);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[2] = abi.read32(0x08065F8C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[14] = 0x08065E93;
            rt.g_ret = 0; pathfinding.bindReachabilityGrid();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08065E93)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 12;
        },
        12 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 8;
        },
        13 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 18;
        },
        15 => {
            abi.fetches(13);
            rt.r[3] = abi.read32(0x08065F90);
            rt.r[8] = rt.r[3];
            rt.r[4] = abi.read32(rt.r[13] +% 0xC);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[4] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x5);
            rt.r[14] = 0x08065EA9;
            rt.g_ret = 0; tail_low.func_0807B45C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08065EA9)) return;
            continue :blk 19;
        },
        16 => {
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
            continue :blk 17;
        },
        17 => {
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
            continue :blk 20;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 20;
        },
        19 => {
            abi.fetches(14);
            rt.r[6] = abi.read32(0x08065F94);
            rt.r[5] = abi.read32(0x08065F98);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x14);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[14] = 0x08065EC1;
            rt.g_ret = 0; ai.initAiAttackRangeCap();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08065EC1)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        21 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[3] = abi.read32(0x08065F9C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[14] = 0x08065ECB;
            rt.g_ret = 0; pathfinding.bindReachabilityGrid();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08065ECB)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.r[1] = abi.read8(rt.r[2] +% 0x3);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[3] = rt.r[13] +% 0x4;
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[9] = rt.r[3];
            rt.r[4] = abi.read32(rt.r[13] +% 0xC);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[3] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[3] +% 0x0);
            rt.r[8] = rt.r[3];
            rt.r[3] = rt.r[9];
            rt.r[14] = 0x08065EE9;
            rt.g_ret = 0; tail_low.func_0807B46C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08065EE9)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08065FA0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(0x08065FA4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[4] = rt.r[13];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x8, true);
            abi.write32(rt.r[13] +% 0x14, rt.r[4]);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(3);
            continue :blk 26;
        },
        25 => {
            abi.fetches(4);
            rt.r[8] = rt.r[7];
            rt.r[9] = rt.r[0];
            continue :blk 27;
        },
        26 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806603C);
            rt.r[4] = abi.read32(rt.r[13] +% 0x14);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        27 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x1, true);
            rt.r[10] = rt.r[3];
            rt.r[4] = rt.r[9];
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(4);
            rt.r[14] = 0x08066015;
            rt.g_ret = 0; func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08066015)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.r[14] = 0x0806601B;
            rt.g_ret = 0; low_peel_18.func_08060078();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x0806601B)) return;
            continue :blk 32;
        },
        30 => {
            abi.fetches(8);
            rt.r[6] = abi.read32(0x08065F98);
            rt.r[12] = rt.r[6];
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.r[7] = abi.read32(0x08065FA8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            continue :blk 33;
        },
        31 => {
            abi.fetches(7);
            rt.r[2] = rt.r[10];
            rt.r[3] = rt.r[9];
            rt.r[3] = abi.read16(rt.r[3] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 34;
        },
        32 => {
            abi.fetches(4);
            rt.r[14] = 0x0806601F;
            rt.g_ret = 0; func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x0806601F)) return;
            continue :blk 9;
        },
        33 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        34 => {
            abi.fetches(3);
            continue :blk 27;
        },
        35 => {
            abi.fetches(19);
            rt.r[4] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.r[6] = abi.read32(0x08065FAC);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[5], true);
            rt.r[7] = abi.read32(0x08065F8C);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 37;
        },
        36 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[1] = abi.read32(0x08066038);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 31;
        },
        37 => {
            abi.fetches(14);
            rt.r[0] = rt.r[12];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[1] = abi.read32(0x08065F94);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(13);
            rt.r[7] = abi.read32(0x08065FB0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(0x08065FB4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[3] = rt.sext8(abi.read8(rt.r[0] +% rt.r[3]));
            continue :blk 40;
        },
        39 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 40;
        },
        40 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(null, rt.r[4], rt.r[3], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 41;
        },
        41 => {
            abi.fetches(17);
            rt.r[7] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[4] = abi.read32(0x08066030);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[6] = abi.read32(0x08066034);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.r[7] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 42;
        },
        42 => {
            abi.fetches(10);
            abi.write32(rt.r[13] +% 0xC, rt.r[3]);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x10, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            continue :blk 36;
        },
        else => unreachable,
    }
}

pub fn func_0806606C() callconv(.c) void {
    if (!abi.enter(0x0806606C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x10;
            rt.r[0] = abi.read32(0x080661D8);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[1] = abi.read32(0x080661DC);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x080661E0);
            rt.r[5] = abi.read32(0x080661E4);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[14] = 0x08066091;
            rt.g_ret = 0; func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x08066091)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            rt.r[14] = 0x080660A7;
            rt.g_ret = 0; func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080660A7)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x39);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x18);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[0]));
            rt.r[14] = 0x080660BB;
            rt.g_ret = 0; low_peel_13.func_080665B8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080660BB)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[14] = 0x080660C1;
            rt.g_ret = 0; ai.collectActiveArmyAvailableLanders();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080660C1)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 11;
        },
        11 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 8;
        },
        12 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 18;
        },
        14 => {
            abi.fetches(4);
            rt.r[14] = 0x080660C9;
            rt.g_ret = 0; func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080660C9)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[14] = 0x080660CF;
            rt.g_ret = 0; ai.buildLanderDropoffDistanceLayer();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080660CF)) return;
            continue :blk 19;
        },
        16 => {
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
            continue :blk 17;
        },
        17 => {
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
            continue :blk 20;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 20;
        },
        19 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(0x080661E8);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.r[1] = abi.read8(rt.r[2] +% 0x3);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x78);
            rt.r[14] = 0x080660E5;
            rt.g_ret = 0; tail_low.func_0807B45C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080660E5)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        21 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x080661EC);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(0x080661F0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = abi.read32(0x080661F4);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(3);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            continue :blk 24;
        },
        23 => {
            abi.fetches(7);
            rt.r[1] = rt.r[13] +% 0x4;
            rt.r[0] = abi.read32(0x080661F0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.r[9] = rt.r[0];
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(4);
            rt.r[14] = 0x080661AF;
            rt.g_ret = 0; func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080661AF)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(0x080661F8);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = rt.r[13] +% 0x4;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            rt.r[5] = abi.read32(0x080661E4);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[14] = 0x080661CD;
            rt.g_ret = 0; ai.getUnitEffectiveMoveRange();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080661CD)) return;
            continue :blk 29;
        },
        27 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.r[2] = abi.read32(0x080661F8);
            rt.cpuAdd(&rt.r[7], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.r[12] = rt.r[1];
            rt.r[1] = abi.read32(0x080661F4);
            rt.r[10] = rt.r[1];
            continue :blk 30;
        },
        28 => {
            abi.fetches(8);
            rt.r[1] = rt.r[9];
            rt.r[2] = abi.read32(0x080661F4);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[4] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        31 => {
            abi.fetches(5);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[14] = 0x080661D7;
            rt.g_ret = 0; low_peel_18.func_08060078();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080661D7)) return;
            continue :blk 35;
        },
        32 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[14] = 0x0806620F;
            rt.g_ret = 0; pathfinding.computeUnitReachableTiles();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x0806620F)) return;
            continue :blk 36;
        },
        33 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x080661F4);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x080661FC);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(0x08066200);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0xD, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        34 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 28;
        },
        35 => {
            abi.fetches(3);
            continue :blk 39;
        },
        36 => {
            abi.fetches(6);
            rt.r[4] = rt.r[13] +% 0x4;
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[14] = 0x08066217;
            rt.g_ret = 0; ai.findAdjacentOpenNonPropertyTile();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x08066217)) return;
            continue :blk 40;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xB, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08066204);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x7F, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 41;
        },
        39 => {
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
        40 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[4] +% rt.r[0]));
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 44;
        },
        42 => {
            abi.fetches(4);
            rt.r[14] = 0x08066221;
            rt.g_ret = 0; func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x08066221)) return;
            continue :blk 43;
        },
        43 => {
            abi.fetches(13);
            rt.r[0] = rt.r[13] +% 0x4;
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x2);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[14] = 0x08066237;
            rt.g_ret = 0; func_080644D8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x08066237)) return;
            continue :blk 39;
        },
        44 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[6] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            continue :blk 34;
        },
        else => unreachable,
    }
}

pub fn func_08066248() callconv(.c) void {
    if (!abi.enter(0x08066248)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            rt.r[4] = abi.read32(0x0806627C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            if (!abi.call(ai.canActiveUnitStopOnTile, 0x0806626B)) return;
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
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08066368);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[14] = 0x08066363;
            rt.g_ret = 0; tail_low.func_080796B4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08066363)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[14] = 0x08066277;
            rt.g_ret = 0; pathfinding.computeUnitReachableTiles();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08066277)) return;
            continue :blk 6;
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
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0]);
            rt.cpuSub(null, rt.r[4], 0xB4, true);
            abi.setRegNz(&rt.r[0], 0);
            abi.write32(rt.r[6] +% rt.r[2], rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            low_peel_18.func_0806636C(); return;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 9;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08066364);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        10 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 11;
        },
        11 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 8;
        },
        12 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 18;
        },
        14 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 21;
        },
        16 => {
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
            continue :blk 17;
        },
        17 => {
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
            continue :blk 22;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 22;
        },
        19 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x080662E8);
            rt.r[9] = rt.r[4];
            rt.r[0] = abi.read32(0x080662EC);
            rt.r[8] = rt.r[0];
            continue :blk 23;
        },
        20 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            continue :blk 9;
        },
        21 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x2);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[14] = 0x0806635B;
            rt.g_ret = 0; func_080644D8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x0806635B)) return;
            continue :blk 2;
        },
        22 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        23 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.r[0] +%= rt.r[9];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x080662F0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[1] = abi.read32(0x080662F4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[2] = abi.read32(0x08066364);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 20;
        },
        26 => {
            abi.fetches(22);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[4] = abi.read32(0x080662F8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = abi.read32(0x080662FC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x14, true);
            rt.cpuSub(&rt.r[4], rt.r[1], rt.r[0], true);
            continue :blk 28;
        },
        27 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x14);
            rt.cpuSub(&rt.r[4], rt.r[0], rt.r[3], true);
            continue :blk 28;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[14] = 0x08066317;
            rt.g_ret = 0; ai.canActiveUnitStopOnTile();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08066317)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 31;
        },
        31 => {
            abi.fetches(5);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            rt.r[10] = rt.r[6];
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            continue :blk 25;
        },
        else => unreachable,
    }
}

pub fn func_08066818() callconv(.c) void {
    if (!abi.enter(0x08066818)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x080668A4);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            if (!abi.call(low_peel_1.func_08010A78, 0x08066823)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080668A4);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0xF, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(25);
            rt.r[1] = abi.read32(0x080668A8);
            rt.r[3] = abi.read32(0x080668A4);
            rt.r[0] = abi.read8(rt.r[3] +% 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x080668AC);
            rt.r[2] = abi.read32(0x080668B0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[1], 0x7F);
            rt.r[4] = abi.read8(rt.r[3] +% 0x12);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[5] = abi.read8(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x6, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x10, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(0x080668A8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x080668AC);
            rt.r[2] = abi.read32(0x080668B0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            rt.r[14] = 0x0806689D;
            rt.g_ret = 0; low_peel_15.func_0802928C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806689D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080668B4);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 17;
        },
        17 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 14;
        },
        18 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 23;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x11, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 2;
        },
        21 => {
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
            continue :blk 22;
        },
        22 => {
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
            continue :blk 25;
        },
        23 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 25;
        },
        24 => {
            abi.fetches(32);
            rt.r[1] = abi.read32(0x0806693C);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x08066940);
            rt.r[2] = abi.read32(0x08066944);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x0, rt.r[1]);
            rt.r[2] = abi.read32(0x08066948);
            rt.r[0] = abi.read8(rt.r[4] +% 0x4);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x5);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0806694C);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x3);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xFB);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08066950);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        26 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(0x08066954);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7F);
            rt.r[4] = abi.read8(rt.r[4] +% 0x12);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x6, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08066958);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 27;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806695C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        28 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08066960);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            rt.r[14] = 0x08066931;
            rt.g_ret = 0; low_peel_15.func_0802928C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08066931)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08066958);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn func_080669A0() callconv(.c) void {
    if (!abi.enter(0x080669A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x080669F4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080669F4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08066A00);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08066A48 => continue :blk 6,
                0x08066A64 => continue :blk 11,
                0x08066A60 => continue :blk 10,
                0x08066A6A => continue :blk 12,
                0x08066A92 => continue :blk 16,
                0x08066A70 => continue :blk 13,
                0x08066A76 => continue :blk 14,
                0x08066AAE => continue :blk 4,
                0x08066A8C => continue :blk 15,
                0x08066A98 => continue :blk 17,
                0x08066A9E => continue :blk 18,
                0x08066A54 => continue :blk 8,
                0x08066A4E => continue :blk 7,
                0x08066A5A => continue :blk 9,
                0x08066AA4 => continue :blk 19,
                0x08066AAA => continue :blk 20,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08066AC0);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08066AC4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 21;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 22;
        },
        6 => {
            abi.fetches(4);
            rt.r[14] = 0x08066A4D;
            rt.g_ret = 0; battle.func_08066AC8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x08066A4D)) return;
            continue :blk 24;
        },
        7 => {
            abi.fetches(4);
            rt.r[14] = 0x08066A53;
            rt.g_ret = 0; battle.func_08066AE8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x08066A53)) return;
            continue :blk 25;
        },
        8 => {
            abi.fetches(4);
            rt.r[14] = 0x08066A59;
            rt.g_ret = 0; ai.restoreAiTurnScratchAndResetActed();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x08066A59)) return;
            continue :blk 26;
        },
        9 => {
            abi.fetches(4);
            rt.r[14] = 0x08066A5F;
            rt.g_ret = 0; battle.func_08066BA0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x08066A5F)) return;
            continue :blk 27;
        },
        10 => {
            abi.fetches(4);
            rt.r[14] = 0x08066A65;
            rt.g_ret = 0; low_peel_14.func_08026178();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x08066A65)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x08066A69;
            rt.g_ret = 0; low_peel_7.func_08026060();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x08066A69)) return;
            continue :blk 28;
        },
        12 => {
            abi.fetches(4);
            rt.r[14] = 0x08066A6F;
            rt.g_ret = 0; low_peel_13.func_08066BB4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x08066A6F)) return;
            continue :blk 29;
        },
        13 => {
            abi.fetches(4);
            rt.r[14] = 0x08066A75;
            rt.g_ret = 0; low_peel_7.func_08026374();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x08066A75)) return;
            continue :blk 30;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[14] = 0x08066A7D;
            rt.g_ret = 0; func_08066D64();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x08066A7D)) return;
            continue :blk 31;
        },
        15 => {
            abi.fetches(4);
            rt.r[14] = 0x08066A91;
            rt.g_ret = 0; unit.executeUnitJoin();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x08066A91)) return;
            continue :blk 32;
        },
        16 => {
            abi.fetches(4);
            rt.r[14] = 0x08066A97;
            rt.g_ret = 0; unit.func_08026738();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x08066A97)) return;
            continue :blk 33;
        },
        17 => {
            abi.fetches(4);
            rt.r[14] = 0x08066A9D;
            rt.g_ret = 0; battle.func_08066E7C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x08066A9D)) return;
            continue :blk 34;
        },
        18 => {
            abi.fetches(4);
            rt.r[14] = 0x08066AA3;
            rt.g_ret = 0; battle.func_08066E98();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x08066AA3)) return;
            continue :blk 35;
        },
        19 => {
            abi.fetches(4);
            rt.r[14] = 0x08066AA9;
            rt.g_ret = 0; battle.func_08066EB4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x08066AA9)) return;
            continue :blk 36;
        },
        20 => {
            abi.fetches(4);
            rt.r[14] = 0x08066AAF;
            rt.g_ret = 0; unit.func_0802C55C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x08066AAF)) return;
            continue :blk 4;
        },
        21 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 37;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 38;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        24 => {
            abi.fetches(3);
            continue :blk 4;
        },
        25 => {
            abi.fetches(3);
            continue :blk 4;
        },
        26 => {
            abi.fetches(3);
            continue :blk 4;
        },
        27 => {
            abi.fetches(3);
            continue :blk 4;
        },
        28 => {
            abi.fetches(3);
            continue :blk 4;
        },
        29 => {
            abi.fetches(3);
            continue :blk 37;
        },
        30 => {
            abi.fetches(3);
            continue :blk 11;
        },
        31 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x08066A83;
            rt.g_ret = 0; func_08066D64();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x08066A83)) return;
            continue :blk 41;
        },
        32 => {
            abi.fetches(3);
            continue :blk 11;
        },
        33 => {
            abi.fetches(3);
            continue :blk 4;
        },
        34 => {
            abi.fetches(3);
            continue :blk 11;
        },
        35 => {
            abi.fetches(3);
            continue :blk 11;
        },
        36 => {
            abi.fetches(3);
            continue :blk 4;
        },
        37 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 42;
        },
        39 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        40 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        41 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08066A88);
            abi.setRegNz(&rt.r[0], 0x5);
            continue :blk 21;
        },
        42 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 47;
        },
        43 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 44;
        },
        44 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 40;
        },
        45 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        46 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 50;
        },
        47 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x11, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 51;
        },
        48 => {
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
            continue :blk 49;
        },
        49 => {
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
            continue :blk 52;
        },
        50 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 52;
        },
        51 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x080669F8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x080669FC);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x2);
            abi.write8(rt.r[1] +% 0x3, @truncate(rt.r[0]));
            rt.r[14] = 0x080669E1;
            rt.g_ret = 0; low_peel_14.func_08023EDC();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x080669E1)) return;
            continue :blk 1;
        },
        52 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08066D64() callconv(.c) void {
    if (!abi.enter(0x08066D64)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[8] = rt.r[4];
            rt.r[1] = abi.read32(0x08066DD4);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[7], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08066DD8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if (!rt.CPU_Z) {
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
            abi.fetches(39);
            rt.r[2] = abi.read32(0x08066DDC);
            rt.r[0] = abi.read32(0x08066DE0);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x7, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[2], rt.r[1], true);
            rt.r[4] = abi.read32(0x08066DE4);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[4] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08066DE8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[2] << 8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[2] << 16);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 2));
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 6);
            rt.r[3] = abi.read8(rt.r[6] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[14] = 0x08066DD3;
            rt.g_ret = 0; low_peel_8.func_080367BC();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x08066DD3)) return;
            continue :blk 6;
        },
        3 => {
            abi.fetches(43);
            rt.r[4] = abi.read32(0x08066E64);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08066E68);
            rt.r[0] = abi.read32(0x08066E6C);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x7, true);
            rt.r[0] +%= rt.r[8];
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read32(0x08066E70);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[2] << 8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[2] << 16);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 2));
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 6);
            rt.r[3] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[4] +% rt.r[5]));
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.r[5] = abi.read32(0x08066E74);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[14] = 0x08066E43;
            rt.g_ret = 0; low_peel_8.func_080367BC();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x08066E43)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            continue :blk 4;
        },
        7 => {
            abi.fetches(6);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = rt.r[8];
            rt.r[14] = 0x08066E4B;
            rt.g_ret = 0; unit.unloadCargoSlot();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x08066E4B)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08066E78);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.r[14] = 0x08066E59;
            rt.g_ret = 0; low_peel_4.func_08029B08();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x08066E59)) return;
            continue :blk 4;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 12;
        },
        12 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 9;
        },
        13 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 17;
        },
        15 => {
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
            continue :blk 16;
        },
        16 => {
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
            continue :blk 18;
        },
        17 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08066F10() callconv(.c) void {
    if (!abi.enter(0x08066F10)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x08066FB0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x08066FB4);
            rt.r[5] = abi.read32(0x08066FB8);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x08066FBC);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[14] = 0x08066F7D;
            rt.g_ret = 0; ai.countActiveArmyUnitsByClass();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x08066F7D)) return;
            continue :blk 4;
        },
        2 => {
            abi.fetches(13);
            rt.r[7] = abi.read32(0x08066FC0);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x0, true);
            rt.r[0] = abi.read32(0x08066FC4);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[4], rt.r[2], true);
            continue :blk 5;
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
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08066FC8);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[14] = 0x08066F8B;
            rt.g_ret = 0; ai.evaluateAiInfantryNeed();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x08066F8B)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        8 => {
            abi.fetches(4);
            rt.r[14] = 0x08066F8F;
            rt.g_ret = 0; ai.evaluateAiTransportProductionNeeds();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x08066F8F)) return;
            continue :blk 15;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 12;
        },
        12 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 7;
        },
        13 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 20;
        },
        15 => {
            abi.fetches(4);
            rt.r[14] = 0x08066F93;
            rt.g_ret = 0; ai.evaluateAiCounterUnitProduction();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x08066F93)) return;
            continue :blk 21;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xC, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        18 => {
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
            continue :blk 19;
        },
        19 => {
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
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 22;
        },
        21 => {
            abi.fetches(4);
            rt.r[14] = 0x08066F97;
            rt.g_ret = 0; ai.evaluateAiSubmarineNeed();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x08066F97)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        23 => {
            abi.fetches(4);
            rt.r[14] = 0x08066F9B;
            rt.g_ret = 0; ai.chooseAiCompositionBuildUnit();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x08066F9B)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08066FB0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(4);
            rt.r[14] = 0x08066FA7;
            rt.g_ret = 0; func_08067A48();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x08066FA7)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08067A48() callconv(.c) void {
    if (!abi.enter(0x08067A48)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(37);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[2] = abi.read32(0x08067A9C);
            rt.r[5] = abi.read32(0x08067AA0);
            rt.r[1] = abi.read8(rt.r[5] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x18);
            rt.r[0] = abi.read32(0x08067AA4);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[3] = abi.read32(0x08067AA8);
            rt.r[4] = abi.read32(0x08067AAC);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[6] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            rt.r[6] = abi.read8(rt.r[2] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[6] << 7);
            rt.cpuAdd(&rt.r[6], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x08067AB0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.r[12] = rt.r[8];
            rt.r[9] = rt.r[3];
            rt.r[10] = rt.r[4];
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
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
            abi.fetches(23);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[0], true);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[7], rt.r[0], true);
            rt.r[6] = rt.r[12];
            rt.r[2] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[7] = rt.r[9];
            rt.r[7] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[0] << 7);
            rt.r[0] = abi.read8(rt.r[4] +% 0x8);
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
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x64);
            rt.r[14] = 0x08067B07;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08067B07)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[3] = rt.r[10];
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[4] = rt.r[9];
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08067BB8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x3F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 17;
        },
        12 => {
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
        13 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 14;
        },
        14 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 10;
        },
        15 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 20;
        },
        17 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[5] +% 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[14] = 0x08067B35;
            rt.g_ret = 0; ai.rollAiProductionTier();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08067B35)) return;
            continue :blk 21;
        },
        18 => {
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
            continue :blk 19;
        },
        19 => {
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
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 22;
        },
        21 => {
            abi.fetches(7);
            abi.write8(rt.r[5] +% 0x7, @truncate(rt.r[0]));
            rt.r[4] = rt.r[13];
            rt.r[0] = rt.r[13];
            rt.r[14] = 0x08067B3F;
            rt.g_ret = 0; ai.pickAiProductionFacilityForSelectedUnit();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08067B3F)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(8);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.r[2] = abi.read8(rt.r[5] +% 0x6);
            rt.r[14] = 0x08067B51;
            rt.g_ret = 0; low_peel_11.func_080243DC();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08067B51)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(39);
            rt.r[3] = abi.read32(0x08067BBC);
            rt.r[0] = abi.read32(0x08067BC0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[6] = abi.read32(0x08067BC4);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x12, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[7] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            abi.write8(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[5] +% 0x7);
            abi.write8(rt.r[1] +% 0xB, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08067BC8);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x2);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08067BCC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(8);
            rt.r[1] = abi.read8(rt.r[5] +% 0x6);
            rt.r[2] = abi.read8(rt.r[5] +% 0x7);
            abi.setRegNz(&rt.r[0], 0xD);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[14] = 0x08067BA7;
            rt.g_ret = 0; turn.func_08034988();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08067BA7)) return;
            continue :blk 12;
        },
        else => unreachable,
    }
}

pub fn func_0806826C() callconv(.c) void {
    if (!abi.enter(0x0806826C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[3] = abi.read32(0x080682C8);
            rt.r[0] = abi.read8(rt.r[3] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0xA3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0806830C);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080682CC);
            rt.r[2] = abi.read8(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[2] << 4);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x22, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08068310);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 7;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x4);
            continue :blk 7;
        },
        5 => {
            abi.fetches(29);
            rt.r[0] = abi.read32(0x080682D0);
            rt.r[4] = abi.read32(0x080682D4);
            rt.r[1] = abi.read32(0x080682D8);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] *% rt.r[1]);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x23, true);
            rt.r[5] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[3] = abi.read8(rt.r[3] +% 0x1D);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.r[2] = abi.read32(0x080682DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[14] = 0x080682C7;
            rt.g_ret = 0; low_peel_9.func_080684C4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080682C7)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080682F4);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x23, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            rt.r[14] = 0x080682F1;
            rt.g_ret = 0; low_peel_13.func_080683B0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080682F1)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(26);
            rt.r[0] = abi.read32(0x08068354);
            rt.r[4] = abi.read32(0x08068358);
            rt.r[1] = abi.read32(0x0806835C);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1D);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.r[2] = abi.read32(0x08068360);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[14] = 0x08068347;
            rt.g_ret = 0; low_peel_9.func_080684C4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x08068347)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(3);
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08068364);
            rt.r[1] = abi.read32(0x08068354);
            rt.r[14] = 0x0806834F;
            rt.g_ret = 0; low_peel_9.func_080684C4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806834F)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        15 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 16;
        },
        16 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 13;
        },
        17 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 21;
        },
        19 => {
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
            continue :blk 20;
        },
        20 => {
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
            continue :blk 22;
        },
        21 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_080685D0() callconv(.c) void {
    if (!abi.enter(0x080685D0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[4] = abi.read32(0x08068738);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x0806873C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x080685E9)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x08068740);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ai.fillAiMapByteGrid, 0x080685F5)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[3] = abi.read32(0x08068744);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(27);
            rt.r[4] = abi.read32(0x08068738);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            rt.r[5] = abi.read32(0x08068744);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[5] = abi.read32(0x08068748);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x0806874C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x1, true);
            rt.r[9] = rt.r[4];
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 7;
        },
        5 => {
            abi.fetches(8);
            rt.r[6] = abi.read32(0x08068750);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            if (!abi.call(unit.isUnitAlliedWithTileOwner, 0x08068641)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(10);
            rt.r[7] = rt.r[9];
            rt.r[3] = abi.read32(0x08068744);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        7 => {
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
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 3;
        },
        10 => {
            abi.fetches(20);
            rt.r[3] = abi.read32(0x08068738);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[4] = abi.read32(0x08068744);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[3], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x08068748);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x12, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(unit.areUnitsSameTeam, 0x08068677)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(15);
            rt.r[3] = abi.read32(0x08068758);
            rt.r[2] = abi.read32(0x08068744);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[4] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x3);
            if (!tail_low.callViaR4Call(0x080686AB)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[3] = abi.read32(0x08068738);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.r[9] = rt.r[7];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08068754);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 12;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x0, true);
            rt.r[4] = abi.read32(0x0806875C);
            rt.r[10] = rt.r[4];
            rt.r[12] = rt.r[6];
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x1, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.r[7] = rt.r[10];
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[3], rt.r[1] << 1);
            continue :blk 20;
        },
        19 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 6;
        },
        20 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[7] = abi.read32(0x08068748);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[7] = abi.read32(0x08068740);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 22;
        },
        22 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[1] = abi.read32(0x08068738);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        else => unreachable,
    }
}

pub fn func_08068B1C() callconv(.c) void {
    if (!abi.enter(0x08068B1C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x20;
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            abi.write32(rt.r[13] +% 0x10, rt.r[1]);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[4] = abi.read32(0x08068B54);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x08068B58);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ai.fillAiMapByteGrid, 0x08068B3D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x08068B5C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x08068B47)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(low_peel_13.func_08068D44, 0x08068B4B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x8, true);
            abi.write32(rt.r[13] +% 0x18, rt.r[3]);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            if (!abi.call(low_peel_13.func_08068DD0, 0x08068CBF)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(40);
            rt.r[4] = abi.read32(0x08068D1C);
            abi.setRegNz(&rt.r[1], rt.r[7] << 3);
            rt.r[2] = rt.r[9];
            rt.r[3] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read32(0x08068D20);
            rt.r[5] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 10);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[0], true);
            rt.r[5] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 10);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.r[13] +%= 0x20;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(3);
            continue :blk 8;
        },
        8 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x08068D18);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            rt.r[4] = abi.read32(rt.r[2] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x10);
            abi.setRegNz(&rt.r[3], 0x78);
            if (!tail_low.callViaR4Call(0x08068B75)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(21);
            rt.r[3] = abi.read32(0x08068D1C);
            rt.r[4] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[4], true);
            rt.r[2] = abi.read32(0x08068D20);
            rt.r[4] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 10);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            rt.r[12] = rt.r[5];
            rt.r[1] = abi.read32(0x08068D24);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            abi.write32(rt.r[13] +% 0x1C, rt.r[6]);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[10] = rt.r[1];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(22);
            rt.r[3] = abi.read32(0x08068D1C);
            abi.setRegNz(&rt.r[1], rt.r[7] << 3);
            rt.r[5] = rt.r[9];
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(0x08068D20);
            rt.r[4] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 10);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], 0xFE);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[6] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuSub(null, rt.r[6], 0x1E, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(8);
            rt.r[6] = abi.read32(0x08068D20);
            rt.r[5] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.r[1] = abi.read32(0x08068D28);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            continue :blk 15;
        },
        13 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[12] +%= rt.r[4];
            rt.r[1] = abi.read32(0x08068D24);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[12], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        14 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[5], true);
            rt.r[5] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 10);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        15 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(rt.r[13] +% 0x14);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(23);
            rt.r[3] = rt.r[10];
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[5], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08068D2C);
            rt.r[8] = rt.r[1];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(0x08068D30);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(0x08068D34);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[3] = abi.read32(0x08068D24);
            rt.r[10] = rt.r[3];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 13;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08068D38);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(54);
            abi.setRegNz(&rt.r[3], rt.r[7] << 3);
            rt.r[2] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 10);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read32(0x08068D1C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[2] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 10);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[1] = rt.r[12];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 10);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x08068D3C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[2] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[5], true);
            rt.r[5] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[4], true);
            rt.r[5] = abi.read32(0x08068D40);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[2] = abi.read32(0x08068D38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x7A, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 17;
        },
        else => unreachable,
    }
}

pub fn func_08068E78() callconv(.c) void {
    if (!abi.enter(0x08068E78)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[0] = abi.read32(0x08068F48);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.r[10] = rt.r[7];
            rt.r[2] = abi.read32(0x08068F4C);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[8] = rt.r[3];
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08068F50);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(0x08068F54);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x08068EAB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read32(0x08068F58);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ai.fillAiMapByteGrid, 0x08068EB7)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(24);
            rt.r[2] = abi.read32(0x08068F5C);
            rt.r[0] = abi.read32(0x08068F60);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x17);
            rt.r[9] = rt.r[5];
            rt.r[6] = abi.read32(0x08068F64);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[14] = 0x08068EEB;
            rt.g_ret = 0; func_08068F68();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08068EEB)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[14] = 0x08068F03;
            rt.g_ret = 0; func_08068F68();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08068F03)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[14] = 0x08068F1B;
            rt.g_ret = 0; func_08068F68();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08068F1B)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 15;
        },
        15 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 11;
        },
        16 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 22;
        },
        18 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = rt.r[9];
            rt.r[14] = 0x08068F33;
            rt.g_ret = 0; func_08068F68();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08068F33)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(0x08068F48);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 23;
        },
        20 => {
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
            continue :blk 21;
        },
        21 => {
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
            continue :blk 24;
        },
        22 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 24;
        },
        23 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        24 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08068F68() callconv(.c) void {
    if (!abi.enter(0x08068F68)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            rt.r[0] = abi.read32(0x08068F94);
            rt.r[1] = rt.r[13];
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[7], rt.r[0] << 6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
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
        4 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08069054);
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[10] = rt.r[2];
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x1, true);
            rt.r[8] = rt.r[3];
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
            abi.fetches(14);
            rt.r[5] = abi.read32(0x08069058);
            rt.r[9] = rt.r[5];
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[9];
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x16);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.r[7] = rt.r[8];
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[3] << 6);
            continue :blk 1;
        },
        8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        9 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[2] = abi.read8(rt.r[6] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            continue :blk 7;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806905C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_9.func_08069134, 0x08068FEB)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            continue :blk 7;
        },
        14 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x18, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(map.isSubmergedUnitVisible, 0x08069001)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08069060);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[6] +% 0x2);
            rt.r[2] = abi.read8(rt.r[6] +% 0x3);
            if (!abi.call(map.isTileVisibleInFog, 0x08069013)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 16;
        },
        18 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.r[5] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[10] = rt.r[5];
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x1, true);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(11);
            rt.r[5] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[3] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x11);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(13);
            rt.r[0] = abi.read8(rt.r[6] +% 0x2);
            rt.r[1] = abi.read8(rt.r[6] +% 0x3);
            rt.r[3] = abi.read8(rt.r[2] +% 0xC);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[2] = abi.read32(0x08069064);
            rt.r[4] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!tail_low.callViaR4Call(0x0806904B)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(11);
            rt.r[0] = abi.read8(rt.r[6] +% 0x2);
            rt.r[1] = abi.read8(rt.r[6] +% 0x3);
            rt.r[3] = abi.read8(rt.r[2] +% 0x11);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[5] = abi.read32(0x0806911C);
            rt.r[4] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x10);
            if (!tail_low.callViaR4Call(0x0806907B)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x79);
            if (!abi.call(pathfinding.expandReachableFrontier, 0x08069051)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = abi.read32(0x08069120);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.r[10] = rt.r[3];
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.r[8] = rt.r[7];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(3);
            continue :blk 23;
        },
        25 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            continue :blk 26;
        },
        26 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0xC, rt.r[5]);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        27 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.r[3] = abi.read32(0x08069124);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[1] << 1);
            rt.r[5] = abi.read32(0x08069128);
            rt.r[12] = rt.r[5];
            rt.r[0] = abi.read32(0x08069120);
            rt.r[9] = rt.r[0];
            continue :blk 29;
        },
        28 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            rt.r[2] = abi.read32(0x08069120);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 7;
        },
        29 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        30 => {
            abi.fetches(21);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[5] = abi.read32(0x0806912C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[5] = abi.read32(0x08069130);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[5] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[12];
            rt.r[5] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x16);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 31;
        },
        31 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        else => unreachable,
    }
}

pub fn func_0806959C() callconv(.c) void {
    if (!abi.enter(0x0806959C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[2], rt.r[1] << 2);
            abi.write32(rt.r[13] +% 0x8, rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0x10, rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            continue :blk 2;
        },
        2 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x4, true);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            rt.r[1] = abi.read32(0x08069644);
            abi.setRegNz(&rt.r[0], 0x2C);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[3] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[1], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0x2C);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read32(0x080696D8);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x2A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[4], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x1, true);
            rt.r[10] = rt.r[1];
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            rt.r[3] = rt.r[8];
            rt.cpuAdd(null, rt.r[3], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.r[9] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], rt.r[2] << 1);
            continue :blk 13;
        },
        9 => {
            abi.fetches(7);
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[8], rt.r[7], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(3);
            continue :blk 2;
        },
        12 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[1], 0x9, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(20);
            rt.r[3] = abi.read32(0x08069648);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[1] = abi.read32(0x0806964C);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(0x08069650);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(0x08069654);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x64);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x2A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.r[14] = 0x080696C3;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 20; }
            if (!rt.recompCalled(0x080696C3)) return;
            continue :blk 21;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            abi.setRegNz(&rt.r[2], 0x2A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[14] = 0x080696E9;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 20; }
            if (!rt.recompCalled(0x080696E9)) return;
            continue :blk 22;
        },
        16 => {
            abi.fetches(3);
            continue :blk 1;
        },
        17 => {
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
        18 => {
            abi.fetches(14);
            rt.r[0] = abi.read16(rt.r[6] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x2A, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08069658);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[14] = 0x08069635;
            rt.g_ret = 0; unit.isUnitAlliedWithTileOwner();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 20; }
            if (!rt.recompCalled(0x08069635)) return;
            continue :blk 23;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 9;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x6);
            rt.r[14] = 0x080696C9;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 20; }
            if (!rt.recompCalled(0x080696C9)) return;
            continue :blk 26;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x6);
            rt.r[14] = 0x080696EF;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 20; }
            if (!rt.recompCalled(0x080696EF)) return;
            continue :blk 27;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        25 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[1], rt.r[0], 0x1, true);
            continue :blk 34;
        },
        27 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            continue :blk 34;
        },
        28 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[8] +%= rt.r[2];
            continue :blk 19;
        },
        29 => {
            abi.fetches(17);
            rt.r[3] = abi.read32(0x080696CC);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[2] = abi.read32(0x080696D0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[3] = abi.read32(0x080696D4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xE0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 35;
        },
        30 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 20; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 31;
        },
        31 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 20; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 25;
        },
        32 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        33 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 38;
        },
        34 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x2C);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[3] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read32(0x0806972C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[0] +% 0x28, @truncate(rt.r[1]));
            continue :blk 7;
        },
        35 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            continue :blk 19;
        },
        36 => {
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
            continue :blk 37;
        },
        37 => {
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
            continue :blk 39;
        },
        38 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 39;
        },
        39 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08069938() callconv(.c) void {
    if (!abi.enter(0x08069938)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[6], 0x0);
            if (!abi.call(low_peel_3.func_080212B8, 0x08069943)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(low_peel_10.func_080210F0, 0x08069947)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(low_peel_14.func_08021398, 0x0806994B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.func_08020D14, 0x08069951)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08069994);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read16(rt.r[3] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08069998);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            continue :blk 9;
        },
        7 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0806999C);
            rt.r[0] = abi.read32(0x080699A0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[14] = 0x08069977;
            rt.g_ret = 0; ui.func_080220F8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069977)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.r[14] = 0x08069AE3;
            rt.g_ret = 0; low_peel_7.func_0802AD0C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069AE3)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x0806997B;
            rt.g_ret = 0; low_peel_3.func_08011910();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806997B)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(3);
            continue :blk 9;
        },
        13 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x08069AF0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x08069AF4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x08069AE9;
            rt.g_ret = 0; low_peel_7.func_08026FC8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069AE9)) return;
            continue :blk 20;
        },
        15 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            rt.r[14] = 0x0806997F;
            rt.g_ret = 0; low_peel_1.func_08011804();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806997F)) return;
            continue :blk 25;
        },
        18 => {
            abi.fetches(3);
            continue :blk 9;
        },
        19 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08069AF8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08069AFC);
            rt.r[2] = abi.read32(0x08069B00);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read8(rt.r[1] +% 0x7);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        20 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        21 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 22;
        },
        22 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 16;
        },
        23 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 30;
        },
        25 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x080699A4);
            rt.r[0] = abi.read32(0x080699A8);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x080699AC);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            continue :blk 20;
        },
        26 => {
            abi.fetches(7);
            rt.r[3] = abi.read8(rt.r[1] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[5], rt.r[2], rt.r[0], true);
            continue :blk 27;
        },
        27 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        28 => {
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
            continue :blk 29;
        },
        29 => {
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
            continue :blk 33;
        },
        30 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 33;
        },
        31 => {
            abi.fetches(7);
            rt.r[3] = abi.read8(rt.r[1] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[6], rt.r[2], rt.r[0], true);
            continue :blk 32;
        },
        32 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08069B04);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[14] = 0x08069A1D;
            rt.g_ret = 0; low_peel_1.func_08011140();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A1D)) return;
            continue :blk 34;
        },
        33 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        34 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x08069B08);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[0] << 29);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 29);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x5);
            rt.r[14] = 0x08069A2F;
            rt.g_ret = 0; low_peel_1.func_08011140();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A2F)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x08069B0C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[0] << 26);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 29);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x6);
            rt.r[14] = 0x08069A41;
            rt.g_ret = 0; low_peel_1.func_08011140();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A41)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x08069B10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.r[14] = 0x08069A51;
            rt.g_ret = 0; low_peel_1.func_08011140();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A51)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x08069B14);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0xB);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[14] = 0x08069A5F;
            rt.g_ret = 0; low_peel_1.func_08011140();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A5F)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x08069B18);
            rt.r[0] = abi.read8(rt.r[5] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[0] << 29);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 29);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[1], 0x5);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x08069A75;
            rt.g_ret = 0; low_peel_1.func_08011140();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A75)) return;
            continue :blk 41;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[5] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[1] << 26);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 29);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[1], 0x6);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x08069A85;
            rt.g_ret = 0; low_peel_1.func_08011140();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A85)) return;
            continue :blk 43;
        },
        42 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x08069B18);
            rt.r[1] = abi.read8(rt.r[6] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[1] << 29);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 29);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0x5);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x08069AB5;
            rt.g_ret = 0; low_peel_1.func_08011140();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069AB5)) return;
            continue :blk 44;
        },
        43 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[5] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 6);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x08069A93;
            rt.g_ret = 0; low_peel_1.func_08011140();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A93)) return;
            continue :blk 45;
        },
        44 => {
            abi.fetches(10);
            rt.r[0] = abi.read8(rt.r[6] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[0] << 26);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 29);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0x6);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x08069AC5;
            rt.g_ret = 0; low_peel_1.func_08011140();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069AC5)) return;
            continue :blk 46;
        },
        45 => {
            abi.fetches(8);
            rt.r[3] = abi.read8(rt.r[5] +% 0xB);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x08069A9F;
            rt.g_ret = 0; low_peel_1.func_08011140();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069A9F)) return;
            continue :blk 40;
        },
        46 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[6] +% 0x9);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 6);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x08069AD3;
            rt.g_ret = 0; low_peel_1.func_08011140();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069AD3)) return;
            continue :blk 47;
        },
        47 => {
            abi.fetches(8);
            rt.r[3] = abi.read8(rt.r[6] +% 0xB);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x08069ADF;
            rt.g_ret = 0; low_peel_1.func_08011140();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08069ADF)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0806A088() callconv(.c) void {
    if (!abi.enter(0x0806A088)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0xE0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0xE1);
            abi.write8(rt.r[3] +% 0x18, @truncate(rt.r[0]));
            abi.write32(rt.r[3] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 13);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(low_peel_5.func_08069F44, 0x0806A10D)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE8, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.r[5] = abi.read8(rt.r[3] +% 0x1E);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[1] = abi.read32(0x0806A110);
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE7, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[4] & 0xFF));
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.r[5] = abi.read8(rt.r[3] +% 0x1E);
            continue :blk 13;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[1] = abi.read32(0x0806A15C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[4] & 0xFF));
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(10);
            rt.r[0] = abi.read8(rt.r[3] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[3] +% 0x18, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[3] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xAC, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xAD, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 5);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[14] = 0x0806A167;
            rt.g_ret = 0; hw.func_08069B1C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 22; }
            if (!rt.recompCalled(0x0806A167)) return;
            continue :blk 23;
        },
        20 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[3] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[3] +% 0x18, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0xE9, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        21 => {
            abi.fetches(3);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            continue :blk 26;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        23 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x71);
            continue :blk 9;
        },
        24 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[3] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xAE, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xAF, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            continue :blk 21;
        },
        25 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 9;
        },
        26 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[14] = 0x0806A10D;
            rt.g_ret = 0; low_peel_5.func_08069F44();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 22; }
            if (!rt.recompCalled(0x0806A10D)) return;
            continue :blk 29;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        29 => {
            abi.fetches(3);
            continue :blk 9;
        },
        30 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 22; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 31;
        },
        31 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 22; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 28;
        },
        32 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        33 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 36;
        },
        34 => {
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
            continue :blk 35;
        },
        35 => {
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
            continue :blk 37;
        },
        36 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 37;
        },
        37 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806A6BC() callconv(.c) void {
    if (!abi.enter(0x0806A6BC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(23);
            rt.r[0] = abi.read32(0x0806A788);
            rt.r[9] = rt.r[0];
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[9];
            rt.r[0] = abi.read32(rt.r[7] +% 0x24);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[7] +% rt.r[3]));
            rt.r[2] = abi.read32(rt.r[7] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x0806A707)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[9];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7D, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[7] +% rt.r[2]));
            rt.r[2] = abi.read32(0x0806A78C);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806A723)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x0806A790);
            rt.r[0] = abi.read32(0x0806A794);
            rt.r[8] = rt.r[0];
            rt.r[3] = abi.read32(rt.r[7] +% 0x28);
            abi.setRegNz(&rt.r[3], rt.r[3] << 13);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 7);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x11);
            rt.r[14] = 0x0806A747;
            rt.g_ret = 0; low_peel_6.func_08010C18();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806A747)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(11);
            rt.r[3] = abi.read32(rt.r[7] +% 0x28);
            abi.setRegNz(&rt.r[3], rt.r[3] << 13);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0xC);
            rt.r[14] = 0x0806A759;
            rt.g_ret = 0; low_peel_6.func_08010C18();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806A759)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.r[1] = abi.read32(rt.r[7] +% 0x28);
            rt.r[14] = 0x0806A773;
            rt.g_ret = 0; low_peel_9.func_0806A218();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806A773)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(4);
            rt.r[14] = 0x0806A75D;
            rt.g_ret = 0; low_peel_1.func_08011824();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806A75D)) return;
            continue :blk 7;
        },
        15 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 11;
        },
        16 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 17;
        },
        17 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 13;
        },
        18 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 22;
        },
        20 => {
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
            continue :blk 21;
        },
        21 => {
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
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806A988() callconv(.c) void {
    if (!abi.enter(0x0806A988)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[9] = rt.r[1];
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.r[10] = rt.r[3];
            rt.r[6] = abi.read32(rt.r[13] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.cpuSub(&rt.r[4], rt.r[5], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806A9AB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x78, true);
            rt.r[8] = rt.r[0];
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806A9B9)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[7], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[7], rt.r[5], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0806A9DC);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[6] << 20);
            continue :blk 7;
        },
        5 => {
            abi.fetches(13);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806A9FC);
            abi.setRegNz(&rt.r[3], rt.r[6] << 18);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[14] = 0x0806A9FB;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806A9FB)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0806AA9C);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[6] << 18);
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806AA19;
            rt.g_ret = 0; math.func_0807AF30();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA19)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(3);
            continue :blk 13;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[14] = 0x0806AA23;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA23)) return;
            continue :blk 14;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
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
        14 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806AA2F;
            rt.g_ret = 0; math.func_0807AED4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA2F)) return;
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 16;
        },
        16 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 12;
        },
        17 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 22;
        },
        19 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[14] = 0x0806AA3B;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA3B)) return;
            continue :blk 23;
        },
        20 => {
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
            continue :blk 21;
        },
        21 => {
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
            continue :blk 24;
        },
        22 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 24;
        },
        23 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806AA47;
            rt.g_ret = 0; math.func_0807AED4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA47)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        25 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[14] = 0x0806AA51;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA51)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806AA5D;
            rt.g_ret = 0; math.func_0807AF30();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA5D)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[14] = 0x0806AA67;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA67)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806AA79;
            rt.g_ret = 0; sprite_anim.func_08014B54();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA79)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(12);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.r[14] = 0x0806AA8D;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806AA8D)) return;
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn func_0806ACB8() callconv(.c) void {
    if (!abi.enter(0x0806ACB8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[7], 0xB);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            if (!math.cosDegCall(0x0806ACD9)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            abi.setRegNz(&rt.r[5], 0x8);
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            if (!math.divSigned32Call(0x0806ACEB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[9] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            if (!math.sinDegCall(0x0806ACF9)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.r[14] = 0x0806AD13;
            rt.g_ret = 0; math.func_0807AED4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AD13)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 4;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[14] = 0x0806AD23;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AD23)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.r[14] = 0x0806AD2F;
            rt.g_ret = 0; math.func_0807AF30();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AD2F)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 12;
        },
        12 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 9;
        },
        13 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 18;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        16 => {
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
            continue :blk 17;
        },
        17 => {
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
            continue :blk 21;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 20;
        },
        20 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806AD49;
            rt.g_ret = 0; sprite_anim.func_08014B54();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AD49)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.r[3] = abi.read32(0x0806ADA4);
            rt.r[8] = rt.r[3];
            continue :blk 23;
        },
        23 => {
            abi.fetches(22);
            rt.r[4] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 18);
            abi.setRegNz(&rt.r[1], 0x94);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x0806ADA8);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 17));
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[2] +%= rt.r[8];
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[5] << 18);
            rt.r[4] = abi.read32(0x0806ADAC);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[14] = 0x0806AD79;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AD79)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0806ADB0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806AD89;
            rt.g_ret = 0; low_peel_2.func_0806A260();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AD89)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806ADFC);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806ADC3;
            rt.g_ret = 0; low_peel_2.func_0806A260();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806ADC3)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xB, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x94);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x0806ADB4);
            rt.r[14] = 0x0806ADA1;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806ADA1)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xB0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x84);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x0806AE00);
            rt.r[14] = 0x0806ADD9;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806ADD9)) return;
            continue :blk 30;
        },
        29 => {
            abi.fetches(3);
            continue :blk 30;
        },
        30 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 31;
        },
        31 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806AE04);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[14] = 0x0806ADEF;
            rt.g_ret = 0; low_peel_1.func_08013BD0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806ADEF)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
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

pub fn func_0806AEB0() callconv(.c) void {
    if (!abi.enter(0x0806AEB0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[3], 0xB);
            rt.r[8] = rt.r[3];
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[7], 0xB4);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[0], true);
            if (!math.cosDegCall(0x0806AEDF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[5], 0x8);
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            if (!math.divSigned32Call(0x0806AEF1)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[10] = rt.r[0];
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[0], true);
            if (!math.sinDegCall(0x0806AF01)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[14] = 0x0806AF21;
            rt.g_ret = 0; math.func_0807AED4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AF21)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 4;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[14] = 0x0806AF31;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AF31)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[14] = 0x0806AF3F;
            rt.g_ret = 0; math.func_0807AF30();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AF3F)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 12;
        },
        12 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 9;
        },
        13 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 18;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        16 => {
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
            continue :blk 17;
        },
        17 => {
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
            continue :blk 21;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 20;
        },
        20 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = rt.r[10];
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806AF59;
            rt.g_ret = 0; sprite_anim.func_08014B54();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AF59)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.r[3] = abi.read32(0x0806AFB8);
            rt.r[8] = rt.r[3];
            continue :blk 23;
        },
        23 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[0], 0x94);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x0806AFBC);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 17));
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[2] +%= rt.r[8];
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[5] << 18);
            rt.r[4] = abi.read32(0x0806AFC0);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[14] = 0x0806AF8D;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AF8D)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0806AFC4);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806AF9D;
            rt.g_ret = 0; low_peel_2.func_0806A260();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AF9D)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806B010);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806AFD7;
            rt.g_ret = 0; low_peel_2.func_0806A260();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AFD7)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xB, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x94);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x0806AFC8);
            rt.r[14] = 0x0806AFB5;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AFB5)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xB0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x84);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read32(0x0806B014);
            rt.r[14] = 0x0806AFED;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AFED)) return;
            continue :blk 30;
        },
        29 => {
            abi.fetches(3);
            continue :blk 30;
        },
        30 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 31;
        },
        31 => {
            abi.fetches(5);
            rt.r[7] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[7], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806B018);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[14] = 0x0806B001;
            rt.g_ret = 0; low_peel_1.func_08013BD0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806B001)) return;
            continue :blk 33;
        },
        33 => {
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

pub fn func_0806B218() callconv(.c) void {
    if (!abi.enter(0x0806B218)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x44, true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806B23B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[5], 0x10);
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            if (!math.divSigned32Call(0x0806B24D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806B259)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806B26D;
            rt.g_ret = 0; math.func_0807AED4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806B26D)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.r[14] = 0x0806B27D;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806B27D)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806B287;
            rt.g_ret = 0; math.func_0807AF30();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806B287)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 14;
        },
        14 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 11;
        },
        15 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 20;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        18 => {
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
            continue :blk 19;
        },
        19 => {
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
            continue :blk 23;
        },
        20 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        21 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 22;
        },
        22 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806B2A1;
            rt.g_ret = 0; sprite_anim.func_08014B54();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806B2A1)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        24 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(rt.r[6] +% 0x24);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[1] >> 31);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x78, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[6] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806B2E4);
            rt.r[6] = abi.read16(rt.r[6] +% 0x1C);
            abi.setRegNz(&rt.r[3], rt.r[6] << 18);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[14] = 0x0806B2C9;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806B2C9)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(5);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0806B2E8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            continue :blk 27;
        },
        27 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806B48C() callconv(.c) void {
    if (!abi.enter(0x0806B48C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[6]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.r[2] = abi.read32(0x0806B51C);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            if (!abi.call(low_peel_9.func_0806A27C, 0x0806B4BB)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(rt.r[1] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[1] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806B520);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x46, true);
            rt.r[6] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[6] << 18);
            rt.r[6] = abi.read32(0x0806B524);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[6], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!hw.drawDispatchCall(0x0806B4ED)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(20);
            rt.r[2] = abi.read32(rt.r[5] +% 0x20);
            rt.r[1] = abi.read32(0x0806B528);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[2] +% 0x28);
            abi.write32(rt.r[5] +% 0x28, rt.r[1]);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x28, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x4, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.write32(rt.r[5] +% 0x28, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806B537;
            rt.g_ret = 0; hw.func_0806A638();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806B537)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x20);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        15 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 16;
        },
        16 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 12;
        },
        17 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 22;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806B554);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[14] = 0x0806B54F;
            rt.g_ret = 0; low_peel_1.func_08013BD0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806B54F)) return;
            continue :blk 14;
        },
        20 => {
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
            continue :blk 21;
        },
        21 => {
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
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806B558() callconv(.c) void {
    if (!abi.enter(0x0806B558)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x44);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = rt.r[9];
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806B57B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[5], 0x8);
            rt.r[8] = rt.r[5];
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            if (!math.divSigned32Call(0x0806B597)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806B59F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806B5AD)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            if (!math.divSigned32Call(0x0806B5C5)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806B5CD)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806B5D9)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            rt.r[5] = rt.r[9];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[0]));
            rt.r[2] = rt.r[8];
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 1));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            if (!math.divSigned32Call(0x0806B5F3)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806B5FB)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806B607)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.r[2] = rt.r[8];
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = rt.r[8];
            if (!math.divSigned32Call(0x0806B623)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806B62B)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0806B63D)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(21);
            rt.r[1] = abi.read32(rt.r[7] +% 0x20);
            rt.r[0] = abi.read32(rt.r[1] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[1] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806B694);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x46, true);
            rt.r[5] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[5] << 18);
            rt.r[5] = abi.read32(0x0806B698);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!hw.drawDispatchCall(0x0806B663)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(21);
            rt.r[2] = abi.read32(rt.r[7] +% 0x20);
            rt.r[1] = abi.read32(0x0806B69C);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            abi.write32(rt.r[7] +% 0x24, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[2] +% 0x28);
            abi.write32(rt.r[7] +% 0x28, rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x46, true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x4, true);
            continue :blk 17;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x28, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 17;
        },
        17 => {
            abi.fetches(13);
            abi.write32(rt.r[7] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[7] +% rt.r[2]));
            rt.r[2] = abi.read32(0x0806B700);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.r[3] = abi.read16(rt.r[4] +% 0x0);
            if (!hw.drawDispatchCall(0x0806B6B9)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(low_peel_2.func_0806A260, 0x0806B6D1)) return;
            continue :blk 21;
        },
        20 => {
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
        21 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[5], 0xF0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806B704);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x4);
            if (!abi.call(low_peel_9.func_0806A27C, 0x0806B6E7)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806B708);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806B6EF)) return;
            continue :blk 20;
        },
        else => unreachable,
    }
}

pub fn func_0806B70C() callconv(.c) void {
    if (!abi.enter(0x0806B70C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806B721)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x8);
            rt.r[9] = rt.r[3];
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            rt.r[8] = rt.r[7];
            rt.r[0] = rt.r[8];
            if (!math.divSigned32Call(0x0806B741)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806B749)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806B755)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806B769;
            rt.g_ret = 0; math.func_0807AED4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B769)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 5;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            rt.r[3] = rt.r[9];
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.r[0] = rt.r[8];
            rt.r[14] = 0x0806B77D;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B77D)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806B785;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B785)) return;
            continue :blk 16;
        },
        12 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 13;
        },
        13 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 10;
        },
        14 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 19;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806B78F;
            rt.g_ret = 0; math.func_0807AF30();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B78F)) return;
            continue :blk 20;
        },
        17 => {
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
            continue :blk 18;
        },
        18 => {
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
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 23;
        },
        23 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806B7A9;
            rt.g_ret = 0; sprite_anim.func_08014B54();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B7A9)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(21);
            rt.r[1] = abi.read32(rt.r[5] +% 0x20);
            rt.r[0] = abi.read32(rt.r[1] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[1] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806B828);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x46, true);
            rt.r[7] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[7] << 18);
            rt.r[7] = abi.read32(0x0806B82C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[7], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[14] = 0x0806B7CF;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B7CF)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(26);
            rt.r[2] = abi.read32(rt.r[5] +% 0x20);
            rt.r[1] = abi.read32(0x0806B830);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[2] +% 0x28);
            abi.write32(rt.r[5] +% 0x28, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806B834);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[14] = 0x0806B7FF;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B7FF)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        27 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0806B838);
            abi.write32(rt.r[5] +% 0x3C, rt.r[0]);
            rt.r[0] = abi.read32(0x0806B83C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[14] = 0x0806B819;
            rt.g_ret = 0; low_peel_1.func_08013BD0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B819)) return;
            continue :blk 28;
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
        else => unreachable,
    }
}

pub fn func_0806B8E0() callconv(.c) void {
    if (!abi.enter(0x0806B8E0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806B8FF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[9] = rt.r[2];
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[8] = rt.r[0];
            if (!math.divSigned32Call(0x0806B919)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806B921)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806B92D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806B941;
            rt.g_ret = 0; math.func_0807AED4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B941)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 5;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.r[0] = rt.r[9];
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = rt.r[8];
            rt.r[14] = 0x0806B955;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B955)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806B95D;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B95D)) return;
            continue :blk 16;
        },
        12 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 13;
        },
        13 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 10;
        },
        14 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 19;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806B967;
            rt.g_ret = 0; math.func_0807AF30();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B967)) return;
            continue :blk 20;
        },
        17 => {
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
            continue :blk 18;
        },
        18 => {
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
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 23;
        },
        23 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 6));
            rt.r[0] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806B989;
            rt.g_ret = 0; sprite_anim.func_08014B54();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B989)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(21);
            rt.r[2] = abi.read32(0x0806B9D4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[5] +% 0x3C, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[5] +% 0x20);
            rt.r[0] = abi.read32(0x0806B9D8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x28);
            abi.write32(rt.r[5] +% 0x28, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806B9AF;
            rt.g_ret = 0; hw.func_0806A638();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B9AF)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[5] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[5] +% 0x2C, rt.r[0]);
            rt.r[0] = abi.read32(0x0806B9DC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[14] = 0x0806B9C5;
            rt.g_ret = 0; low_peel_1.func_08013BD0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806B9C5)) return;
            continue :blk 27;
        },
        27 => {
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

pub fn func_0806B9E0() callconv(.c) void {
    if (!abi.enter(0x0806B9E0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806B9F5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[9] = rt.r[2];
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[8] = rt.r[0];
            if (!math.divSigned32Call(0x0806BA13)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806BA1B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806BA27)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806BA3B;
            rt.g_ret = 0; math.func_0807AED4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806BA3B)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 5;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.r[0] = rt.r[9];
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = rt.r[8];
            rt.r[14] = 0x0806BA4F;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806BA4F)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806BA57;
            rt.g_ret = 0; math.func_0807B488();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806BA57)) return;
            continue :blk 16;
        },
        12 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 13;
        },
        13 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 10;
        },
        14 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 19;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[14] = 0x0806BA61;
            rt.g_ret = 0; math.func_0807AF30();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806BA61)) return;
            continue :blk 20;
        },
        17 => {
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
            continue :blk 18;
        },
        18 => {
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
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 23;
        },
        23 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 6));
            rt.r[0] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[1] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806BA83;
            rt.g_ret = 0; sprite_anim.func_08014B54();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806BA83)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(21);
            rt.r[2] = abi.read32(0x0806BAD0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[5] +% 0x3C, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[5] +% 0x20);
            rt.r[0] = abi.read32(0x0806BAD4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x28);
            abi.write32(rt.r[5] +% 0x28, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806BAA9;
            rt.g_ret = 0; hw.func_0806A638();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806BAA9)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806BAD8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[14] = 0x0806BABF;
            rt.g_ret = 0; low_peel_1.func_08013BD0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806BABF)) return;
            continue :blk 27;
        },
        27 => {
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

pub fn func_0806BB60() callconv(.c) void {
    if (!abi.enter(0x0806BB60)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[1] +% 0x24);
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[1] +% 0x28);
            abi.write32(rt.r[4] +% 0x28, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806BC10);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806BB8D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x49, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x80, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806BC14);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            if (!hw.drawDispatchCall(0x0806BBB1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4A, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8D, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806BC14);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[14] = 0x0806BBD5;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806BBD5)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9A, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806BC14);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[14] = 0x0806BBF9;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806BBF9)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[4] +% 0x3C);
            rt.r[0] = abi.read32(0x0806BC18);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(4);
            rt.r[14] = 0x0806BC05;
            rt.g_ret = 0; low_peel_5.func_0806C02C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806BC05)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806BC0B;
            rt.g_ret = 0; hw.func_0806A638();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x0806BC0B)) return;
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 16;
        },
        16 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 8; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 12;
        },
        17 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 22;
        },
        19 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        20 => {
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
            continue :blk 21;
        },
        21 => {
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
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806C4B0() callconv(.c) void {
    if (!abi.enter(0x0806C4B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 18);
            if (!abi.call(low_peel_3.func_080104D4, 0x0806C4BD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(53);
            rt.r[2] = abi.read32(0x0806C670);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x5);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0806C674);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0806C678);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0806C67C);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0806C680);
            abi.setRegNz(&rt.r[0], 0x21);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(low_peel_3.func_08011910, 0x0806C523)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_0801193C, 0x0806C527)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011968, 0x0806C52B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.func_080199A0, 0x0806C531)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            rt.r[5] = abi.read32(0x0806C684);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.write8(rt.r[5] +% 0x2, @truncate(rt.r[1]));
            abi.write8(rt.r[5] +% 0x3, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0806C688);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xAC, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xAE, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[5] +% 0x3, @truncate(rt.r[0]));
            continue :blk 6;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x3, @truncate(rt.r[0]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x3);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806C68C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(bios.func_080796DC, 0x0806C56B)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806C698);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(bios.func_080796DC, 0x0806C583)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0806C690);
            rt.r[1] = abi.read32(0x0806C694);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xD);
            if (!hw.copyTileRectCall(0x0806C57B)) return;
            continue :blk 11;
        },
        13 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0806C690);
            rt.r[1] = abi.read32(0x0806C694);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xC);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x0806C593)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0806C69C);
            rt.r[1] = abi.read32(0x0806C6A0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            if (!dma.enqueueOrCopyAbiCall(0x0806C59F)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(ui.func_08046E24, 0x0806C5A9)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0806C5AD)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x0806C5B1)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x0806C5B5)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011834, 0x0806C5B9)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0806C6A4);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0806C5C7)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0806C6A8);
            abi.setRegNz(&rt.r[1], 0xD3);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x80, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0xCC, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0806C5DF)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0806C6AC);
            abi.setRegNz(&rt.r[1], 0xE0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0806C5EB)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0806C6B0);
            abi.setRegNz(&rt.r[1], 0xE8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x60);
            if (!dma.copyPaletteCall(0x0806C5F7)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0806C6B4);
            rt.r[1] = abi.read32(0x0806C6B8);
            abi.setRegNz(&rt.r[2], 0x86);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x0806C609)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806C6BC);
            if (!abi.call(hw.func_0806CC78, 0x0806C60F)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806C6C0);
            rt.r[1] = abi.read32(0x0806C6C4);
            if (!hw.syncDisplayRegCall(0x0806C617)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806C6C8);
            abi.setRegNz(&rt.r[1], 0x45);
            if (!battle.resolveCombatStateCall(0x0806C61F)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(4);
            if (!abi.call(ui.func_0806C328, 0x0806C623)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(low_peel_13.func_0806C430, 0x0806C62B)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0806C6CC);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!abi.call(ui.func_0806A8C4, 0x0806C635)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x0806C6D0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(ui.func_08049870, 0x0806C641)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[1], 0x44);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(low_peel_12.func_080495C0, 0x0806C651)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[1], 0x44);
            if (!abi.call(ui.func_08049000, 0x0806C659)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x3);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806C6D4);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0806C667)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806D408() callconv(.c) void {
    if (!abi.enter(0x0806D408)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x28;
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            abi.write32(rt.r[13] +% 0x18, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(74);
            rt.r[0] = abi.read32(0x0806D5B0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[9] = rt.r[1];
            rt.r[9] +%= rt.r[0];
            rt.r[2] = rt.r[9];
            rt.r[2] = abi.read8(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[4], rt.r[2] << 1);
            rt.r[5] = rt.r[9];
            rt.r[5] = abi.read8(rt.r[5] +% 0x2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.r[0] = abi.read32(0x0806D5B4);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[1] = rt.r[9];
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            abi.setRegNz(&rt.r[3], rt.r[1] << 1);
            rt.r[2] = rt.r[9];
            rt.r[2] = abi.read8(rt.r[2] +% 0x3);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x8, rt.r[3]);
            rt.r[5] = rt.r[9];
            rt.r[5] = abi.read8(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[0] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.r[1] = abi.read32(0x0806D5B4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.write32(rt.r[13] +% 0xC, rt.r[2]);
            rt.r[5] = rt.r[9];
            rt.r[5] = abi.read8(rt.r[5] +% 0x5);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.r[0] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[0] +% 0x5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[5] = abi.read32(0x0806D5B4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.write32(rt.r[13] +% 0x10, rt.r[1]);
            rt.r[5] = abi.read32(rt.r[4] +% 0xC);
            rt.r[0] = abi.read32(rt.r[3] +% 0xC);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0xC);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0xC);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 9));
            rt.r[4] = abi.read32(rt.r[4] +% 0x10);
            rt.r[0] = abi.read32(rt.r[3] +% 0x10);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x10);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x10);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 9));
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806D5B8);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806D4AD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(13);
            rt.r[6] = abi.read32(rt.r[13] +% 0x8);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(rt.r[6] +% 0xC);
            rt.r[7] = abi.read32(rt.r[2] +% 0xC);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 5));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            abi.write32(rt.r[13] +% 0x20, rt.r[2]);
            if (!math.divSigned32Call(0x0806D4C3)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[6] +% 0x10);
            rt.r[2] = abi.read32(rt.r[13] +% 0x20);
            rt.r[2] = abi.read32(rt.r[2] +% 0x10);
            rt.r[10] = rt.r[2];
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 5));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            if (!math.divSigned32Call(0x0806D4D9)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            rt.r[1] = abi.read32(rt.r[2] +% 0xC);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 5));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            abi.write32(rt.r[13] +% 0x20, rt.r[2]);
            abi.write32(rt.r[13] +% 0x24, rt.r[3]);
            if (!math.divSigned32Call(0x0806D4EF)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x20);
            rt.r[1] = abi.read32(rt.r[2] +% 0x10);
            rt.r[0] = rt.r[10];
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 5));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            if (!math.divSigned32Call(0x0806D503)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(21);
            rt.r[1] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            rt.r[3] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0806D529)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(23);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x20, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(&rt.r[4], rt.r[4], 0x20, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[1] = abi.read32(0x0806D5BC);
            rt.r[2] = abi.read32(rt.r[13] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[9];
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x0806D553)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0x1C, rt.r[1]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            continue :blk 1;
        },
        10 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x0806D5B4);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x10, true);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[2], 0x7);
            abi.write32(rt.r[13] +% 0x1C, rt.r[2]);
            continue :blk 11;
        },
        11 => {
            abi.fetches(21);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 7));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 7));
            rt.r[2] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806D5B8);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806D591)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x18, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x18, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(10);
            rt.r[13] +%= 0x28;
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

pub fn func_0806DA4C() callconv(.c) void {
    if (!abi.enter(0x0806DA4C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuSub(&rt.r[7], 0, rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[4], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[13];
            if (!abi.call(low_peel_9.func_0806B048, 0x0806DA71)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x64, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 2;
        },
        4 => {
            abi.fetches(18);
            rt.r[1] = abi.read16(rt.r[6] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[6] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806DB30);
            rt.r[3] = rt.r[13];
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[4] = abi.read32(0x0806DB34);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            if (!hw.drawDispatchCall(0x0806DA9F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(18);
            rt.r[1] = abi.read16(rt.r[6] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[6] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806DB30);
            rt.r[3] = rt.r[13];
            rt.r[3] = abi.read8(rt.r[3] +% 0x1);
            rt.r[4] = abi.read32(0x0806DB34);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            if (!hw.drawDispatchCall(0x0806DAC7)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(18);
            rt.r[1] = abi.read16(rt.r[6] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[6] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806DB30);
            rt.r[3] = rt.r[13];
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[4] = abi.read32(0x0806DB34);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[14] = 0x0806DAEF;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806DAEF)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(17);
            rt.r[1] = abi.read16(rt.r[6] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[6] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[4] = abi.read32(0x0806DB30);
            rt.r[5] = abi.read32(0x0806DB34);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806DB0D;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806DB0D)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(15);
            rt.r[1] = abi.read16(rt.r[6] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x16, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[6] +% 0x2A);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806DB27;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806DB27)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        15 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 16;
        },
        16 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 13;
        },
        17 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 21;
        },
        19 => {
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
            continue :blk 20;
        },
        20 => {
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
            continue :blk 22;
        },
        21 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806E748() callconv(.c) void {
    if (!abi.enter(0x0806E748)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            if (!abi.call(ui.func_0806A8E4, 0x0806E74F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7E0);
            if (!proc.allocProcSlotCall(0x0806E755)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = abi.read32(0x0806E7EC);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(0x0806E7E0);
            rt.r[12] = rt.r[2];
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7E4);
            if (!proc.allocProcSlotCall(0x0806E767)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[4], 0x5);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = rt.r[12];
            if (!abi.call(low_peel_5.func_0806CB50, 0x0806E7C1)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[7], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[7]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7E4);
            if (!abi.call(low_peel_5.func_0806CB50, 0x0806E7C7)) return;
            continue :blk 13;
        },
        10 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7E8);
            rt.r[14] = 0x0806E775;
            rt.g_ret = 0; proc.func_08013B70();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 14; }
            if (!rt.recompCalled(0x0806E775)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1F, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 5));
            abi.write16(rt.r[1] +% 0x24, @truncate(rt.r[0]));
            abi.write32(rt.r[1] +% 0x34, rt.r[4]);
            abi.write32(rt.r[1] +% 0x30, rt.r[5]);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7E8);
            if (!abi.call(low_peel_5.func_0806CB50, 0x0806E7CD)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = rt.r[12];
            rt.r[14] = 0x0806E7C1;
            rt.g_ret = 0; low_peel_5.func_0806CB50();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 14; }
            if (!rt.recompCalled(0x0806E7C1)) return;
            continue :blk 22;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7F0);
            if (!abi.call(low_peel_5.func_0806CB50, 0x0806E7D3)) return;
            continue :blk 23;
        },
        18 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        20 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = abi.read32(0x0806E7EC);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(0x0806E7E0);
            rt.r[12] = rt.r[2];
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 28;
        },
        21 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7E4);
            rt.r[14] = 0x0806E7C7;
            rt.g_ret = 0; low_peel_5.func_0806CB50();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 14; }
            if (!rt.recompCalled(0x0806E7C7)) return;
            continue :blk 29;
        },
        23 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7F4);
            if (!abi.call(low_peel_5.func_0806CB50, 0x0806E7D9)) return;
            continue :blk 30;
        },
        24 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 14; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 25;
        },
        25 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 14; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 19;
        },
        26 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        27 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 33;
        },
        28 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[4], 0x5);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            continue :blk 8;
        },
        29 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7E8);
            rt.r[14] = 0x0806E7CD;
            rt.g_ret = 0; low_peel_5.func_0806CB50();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 14; }
            if (!rt.recompCalled(0x0806E7CD)) return;
            continue :blk 34;
        },
        30 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        31 => {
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
            continue :blk 32;
        },
        32 => {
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
            continue :blk 35;
        },
        33 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 35;
        },
        34 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7F0);
            rt.r[14] = 0x0806E7D3;
            rt.g_ret = 0; low_peel_5.func_0806CB50();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 14; }
            if (!rt.recompCalled(0x0806E7D3)) return;
            continue :blk 36;
        },
        35 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        36 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806E7F4);
            rt.r[14] = 0x0806E7D9;
            rt.g_ret = 0; low_peel_5.func_0806CB50();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 14; }
            if (!rt.recompCalled(0x0806E7D9)) return;
            continue :blk 21;
        },
        else => unreachable,
    }
}

pub fn func_0806EEBC() callconv(.c) void {
    if (!abi.enter(0x0806EEBC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x0806EEEC);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            rt.r[1] = abi.read32(0x0806EEF0);
            rt.r[5] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[5] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 11;
        },
        6 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 1;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 4;
        },
        9 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x0806EF2D)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[5] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            continue :blk 1;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 15;
        },
        15 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x64);
            rt.r[14] = 0x0806EF2D;
            rt.g_ret = 0; sound.func_0803D880();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 18; }
            if (!rt.recompCalled(0x0806EF2D)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 18; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 22;
        },
        22 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 18; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 20;
        },
        23 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 27;
        },
        25 => {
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
            continue :blk 26;
        },
        26 => {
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
            continue :blk 28;
        },
        27 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 28;
        },
        28 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806EF38() callconv(.c) void {
    if (!abi.enter(0x0806EF38)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[2] = abi.read32(0x0806EF70);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 1));
            rt.r[0] = abi.read32(0x0806EF74);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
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
            abi.fetches(8);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x9, true);
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x0806EFBD)) return;
            continue :blk 1;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            continue :blk 16;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[0]));
            continue :blk 16;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x64);
            rt.r[14] = 0x0806EFBD;
            rt.g_ret = 0; sound.func_0803D880();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 18; }
            if (!rt.recompCalled(0x0806EFBD)) return;
            continue :blk 19;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        20 => {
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
        21 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 18; }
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 18; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 21;
        },
        24 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 28;
        },
        26 => {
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
            continue :blk 27;
        },
        27 => {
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
            continue :blk 29;
        },
        28 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806F1A8() callconv(.c) void {
    if (!abi.enter(0x0806F1A8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x0806F1FC);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            if (!abi.call(func_0806EEBC, 0x0806F1B7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_0806F0CC, 0x0806F1BB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(ui.func_0806F10C, 0x0806F1BF)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0806F200);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(low_peel_2.func_0806CF34, 0x0806F1D5)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x71);
            rt.r[14] = 0x0806F227;
            rt.g_ret = 0; sound.func_0803D880();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806F227)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0806F204);
            if (!abi.call(low_peel_2.func_0806CF28, 0x0806F1DB)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806F208);
            rt.r[4] = abi.read32(0x0806F20C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CEF8, 0x0806F1E5)) return;
            continue :blk 16;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0806F24C);
            rt.r[1] = abi.read32(0x0806F250);
            rt.r[14] = 0x0806F243;
            rt.g_ret = 0; low_peel_5.func_0806CEF8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806F243)) return;
            continue :blk 21;
        },
        15 => {
            abi.fetches(20);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x35, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x36, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806F28C);
            rt.r[14] = 0x0806F279;
            rt.g_ret = 0; low_peel_5.func_0806CB50();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806F279)) return;
            continue :blk 22;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806F210);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CEF8, 0x0806F1ED)) return;
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 18;
        },
        18 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 13;
        },
        19 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        20 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 26;
        },
        21 => {
            abi.fetches(4);
            rt.r[14] = 0x0806F247;
            rt.g_ret = 0; func_0806E748();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806F247)) return;
            continue :blk 27;
        },
        22 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806F290);
            rt.r[14] = 0x0806F27F;
            rt.g_ret = 0; low_peel_5.func_0806CB50();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806F27F)) return;
            continue :blk 28;
        },
        23 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806F214);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CEF8, 0x0806F1F5)) return;
            continue :blk 29;
        },
        24 => {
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
            continue :blk 25;
        },
        25 => {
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
            continue :blk 30;
        },
        26 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 30;
        },
        27 => {
            abi.fetches(4);
            rt.r[14] = 0x0806F24B;
            rt.g_ret = 0; low_peel_13.func_0806DCBC();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806F24B)) return;
            continue :blk 31;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806F294);
            rt.r[14] = 0x0806F285;
            rt.g_ret = 0; low_peel_5.func_0806CB50();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806F285)) return;
            continue :blk 7;
        },
        29 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0806F1FB)) return;
            continue :blk 32;
        },
        30 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        31 => {
            abi.fetches(3);
            continue :blk 7;
        },
        32 => {
            abi.fetches(3);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_0806F2F8() callconv(.c) void {
    if (!abi.enter(0x0806F2F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[8] = rt.r[1];
            rt.r[1] = abi.read32(0x0806F390);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[7] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x11, true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[4], rt.r[7], 0x1, true);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.modSigned32Call(0x0806F33B)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(12);
            rt.r[6] = abi.read32(0x0806F40C);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x11, true);
            rt.r[4] +%= rt.r[8];
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x1, true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.modSigned32Call(0x0806F3B9)) return;
            continue :blk 6;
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
            abi.fetches(8);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x11, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x11);
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x11, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x11);
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x11, true);
            rt.r[4] +%= rt.r[8];
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.modSigned32Call(0x0806F373)) return;
            continue :blk 19;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 20;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        15 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x11, true);
            rt.r[4] +%= rt.r[8];
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[14] = 0x0806F3EF;
            rt.g_ret = 0; math.func_0807B564();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x0806F3EF)) return;
            continue :blk 24;
        },
        16 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        17 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 8;
        },
        19 => {
            abi.fetches(3);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        20 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x11, true);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[9], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        21 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 29;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        24 => {
            abi.fetches(3);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 16;
        },
        25 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x11, true);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[9], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        26 => {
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
        27 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x64);
            rt.r[14] = 0x0806F38D;
            rt.g_ret = 0; sound.func_0803D880();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x0806F38D)) return;
            continue :blk 34;
        },
        28 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[14] = 0x0806F39B;
            rt.g_ret = 0; sound.func_0803D880();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x0806F39B)) return;
            continue :blk 35;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        30 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        32 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x64);
            rt.r[14] = 0x0806F409;
            rt.g_ret = 0; sound.func_0803D880();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x0806F409)) return;
            continue :blk 40;
        },
        33 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[14] = 0x0806F417;
            rt.g_ret = 0; sound.func_0803D880();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x0806F417)) return;
            continue :blk 26;
        },
        34 => {
            abi.fetches(3);
            continue :blk 35;
        },
        35 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 41;
        },
        36 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 37;
        },
        37 => {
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 31;
        },
        38 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        39 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 44;
        },
        40 => {
            abi.fetches(3);
            continue :blk 26;
        },
        41 => {
            abi.fetches(12);
            rt.r[6] = abi.read32(0x0806F40C);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x11, true);
            rt.r[4] +%= rt.r[8];
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x1, true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[14] = 0x0806F3B9;
            rt.g_ret = 0; math.func_0807B564();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 23; }
            if (!rt.recompCalled(0x0806F3B9)) return;
            continue :blk 45;
        },
        42 => {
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
            continue :blk 43;
        },
        43 => {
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
        44 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 46;
        },
        45 => {
            abi.fetches(7);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 47;
        },
        46 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        47 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x11, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x11);
            continue :blk 14;
        },
        else => unreachable,
    }
}

pub fn func_0806F448() callconv(.c) void {
    if (!abi.enter(0x0806F448)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x0806F484);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            if (!abi.call(func_0806EEBC, 0x0806F455)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(0x0806F488);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(func_0806F2F8, 0x0806F46B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(ui.func_0806F298, 0x0806F46F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0806F4EC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x35, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x0806F4F0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0806F4F4);
            rt.r[4] = abi.read32(0x0806F4F8);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806F4C3;
            rt.g_ret = 0; low_peel_5.func_0806CEF8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F4C3)) return;
            continue :blk 11;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[1]));
            continue :blk 14;
        },
        9 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806F4FC);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806F4CB;
            rt.g_ret = 0; low_peel_5.func_0806CEF8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F4CB)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(4);
            rt.r[14] = 0x0806F51D;
            rt.g_ret = 0; func_0806E748();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F51D)) return;
            continue :blk 18;
        },
        13 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        14 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0806F4EC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        15 => {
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
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806F500);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806F4D3;
            rt.g_ret = 0; low_peel_5.func_0806CEF8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F4D3)) return;
            continue :blk 23;
        },
        18 => {
            abi.fetches(4);
            rt.r[14] = 0x0806F521;
            rt.g_ret = 0; low_peel_13.func_0806DCBC();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F521)) return;
            continue :blk 24;
        },
        19 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; low_peel_13.func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 16;
        },
        21 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        22 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 27;
        },
        23 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806F504);
            rt.r[4] = abi.read32(0x0806F508);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806F4DD;
            rt.g_ret = 0; low_peel_5.func_0806CEF8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F4DD)) return;
            continue :blk 28;
        },
        24 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0806F534);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x71);
            rt.r[14] = 0x0806F52F;
            rt.g_ret = 0; sound.func_0803D880();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F52F)) return;
            continue :blk 13;
        },
        25 => {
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
            continue :blk 26;
        },
        26 => {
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
            continue :blk 29;
        },
        27 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 29;
        },
        28 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806F50C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806F4E5;
            rt.g_ret = 0; low_peel_5.func_0806CEF8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F4E5)) return;
            continue :blk 30;
        },
        29 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x66);
            rt.r[14] = 0x0806F4EB;
            rt.g_ret = 0; sound.func_0803D880();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806F4EB)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(3);
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn func_0806FA80() callconv(.c) void {
    if (!abi.enter(0x0806FA80)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0806FAE0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x25, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.r[3] = abi.read32(0x0806FAE4);
            abi.setRegNz(&rt.r[6], 0x2);
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x35, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[2] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(3);
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FAF8);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!proc.spawnProcCall(0x0806FAF5)) return;
            continue :blk 12;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806FB40);
            if (!abi.call(low_peel_5.func_0806CB50, 0x0806FB07)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(3);
            continue :blk 18;
        },
        13 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x0806FB44);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0806FB48);
            rt.r[4] = abi.read32(0x0806FB4C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CEF8, 0x0806FB1B)) return;
            continue :blk 19;
        },
        14 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            rt.r[5] = abi.read32(0x0806FC10);
            continue :blk 20;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(low_peel_13.func_0806F880, 0x0806FBAF)) return;
            continue :blk 21;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x14, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 1;
        },
        18 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FB50);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CEF8, 0x0806FB23)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x0806FC14);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x25, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        22 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FB54);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CEF8, 0x0806FB2B)) return;
            continue :blk 27;
        },
        23 => {
            abi.fetches(11);
            rt.r[3] = abi.read16(rt.r[5] +% 0x2);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x25, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x14, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 15;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(ui.func_0806F298, 0x0806FBCF)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[4], rt.r[3], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806FB58);
            rt.r[4] = abi.read32(0x0806FB5C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CEF8, 0x0806FB35)) return;
            continue :blk 32;
        },
        28 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 29;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0806F2F8, 0x0806FB9F)) return;
            continue :blk 24;
        },
        30 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x74, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 33;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 34;
        },
        32 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FB60);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CEF8, 0x0806FB3D)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[3], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 36;
        },
        34 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FC18);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!proc.spawnProcCall(0x0806FC09)) return;
            continue :blk 18;
        },
        35 => {
            abi.fetches(3);
            continue :blk 18;
        },
        36 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 31;
        },
        else => unreachable,
    }
}

pub fn func_0806FF54() callconv(.c) void {
    if (!abi.enter(0x0806FF54)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.r[7] = abi.read32(0x08070038);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2A, @truncate(rt.r[0]));
            if (!abi.call(low_peel_9.func_0806FDE0, 0x0806FF6B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(low_peel_13.func_0806FE58, 0x0806FF83)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(low_peel_9.func_0806FD78, 0x0806FF91)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_0806FF10, 0x0806FF95)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x2A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!math.modSigned32Call(0x0806FFA5)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!math.sinDegCall(0x0806FFA9)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 25));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806FFBB)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806FFC5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            rt.r[8] = rt.r[0];
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806FFD5)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806FFE1)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806FFED)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806FFF7)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08070003)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0807000D)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0807001F)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0807003C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08070040);
            if (!abi.call(low_peel_5.func_0806CB50, 0x08070035)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            continue :blk 20;
        },
        19 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x35, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            if (!abi.call(ui.func_0806A8E4, 0x08070057)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(low_peel_9.func_0806DDC4, 0x0807005D)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            if (!sound.playSfxCall(0x66, 0x08070069)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(low_peel_13.func_0806E678, 0x0807007B)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(low_peel_13.func_0806E588, 0x08070081)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(3);
            continue :blk 20;
        },
        27 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 20;
        },
        else => unreachable,
    }
}

pub fn func_080707B0() callconv(.c) void {
    if (!abi.enter(0x080707B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080707E0);
            rt.r[2] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[5] +% 0x38, rt.r[0]);
            rt.r[0] = abi.read16(rt.r[5] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[8] = rt.r[4];
            abi.setRegNz(&rt.r[6], 0x70);
            rt.r[7] = abi.read32(0x080708C8);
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
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080708CC);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x08070875)) return;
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
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(42);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            rt.r[1] = abi.read32(0x080708D0);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x38, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x70);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(0x080708D4);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x080708D8);
            abi.write32(rt.r[2] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(3);
            continue :blk 12;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[8] = rt.r[4];
            abi.setRegNz(&rt.r[6], 0x60);
            rt.r[7] = abi.read32(0x08070850);
            continue :blk 13;
        },
        9 => {
            abi.fetches(3);
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[8] = rt.r[4];
            abi.setRegNz(&rt.r[6], 0x7C);
            rt.r[7] = abi.read32(0x0807094C);
            continue :blk 14;
        },
        11 => {
            abi.fetches(3);
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070854);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x080707FB)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08070950);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x080708ED)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x1C);
            continue :blk 17;
        },
        16 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            continue :blk 18;
        },
        17 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            continue :blk 19;
        },
        18 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08070954);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            continue :blk 20;
        },
        19 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            continue :blk 21;
        },
        20 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 22;
        },
        21 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 24;
        },
        23 => {
            abi.fetches(4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            continue :blk 25;
        },
        24 => {
            abi.fetches(29);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x38, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x70);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(0x08070958);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0807095C);
            abi.write32(rt.r[2] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 12;
        },
        25 => {
            abi.fetches(34);
            rt.r[1] = abi.read32(0x08070858);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.write32(rt.r[2] +% 0x38, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x70);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(0x0807085C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08070860);
            abi.write32(rt.r[2] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(3);
            continue :blk 12;
        },
        else => unreachable,
    }
}

pub fn func_08072454() callconv(.c) void {
    if (!abi.enter(0x08072454)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08072544);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(&rt.r[4], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[6] +% 0x2C, rt.r[4]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[6] +% 0x2C);
            rt.cpuSub(null, rt.r[0], 0x5A, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[6] +% 0x2C, rt.r[0]);
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x5A);
            abi.write32(rt.r[6] +% 0x2C, rt.r[0]);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[6] +% 0x2C);
            if (!math.cosDegCall(0x0807248B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x40, true);
            rt.r[1] = abi.read32(rt.r[6] +% 0x24);
            rt.cpuAdd(&rt.r[7], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x2C);
            if (!math.cosDegCall(0x0807249B)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 27));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            rt.r[1] = abi.read32(rt.r[6] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[9] = rt.r[1];
            rt.r[0] = abi.read32(rt.r[6] +% 0x2C);
            rt.cpuSub(null, rt.r[0], 0x5A, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5A, true);
            rt.cpuSub(&rt.r[7], rt.r[0], rt.r[4], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x080724B9)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            if (!math.cosDegCall(0x080724C3)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 22));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x080724D3)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080724DF)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080724F3)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            if (!math.cosDegCall(0x080724FD)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 14));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 22));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0807250D)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08072517)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 20;
        },
        20 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 6));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08072535)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[6] +% 0x2C);
            rt.cpuSub(null, rt.r[0], 0x2C, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 24;
        },
        23 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x96);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            continue :blk 24;
        },
        24 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[6] +% 0x2C);
            rt.cpuSub(null, rt.r[4], 0x2C, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!math.divSigned32Call(0x0807255B)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            continue :blk 28;
        },
        27 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            continue :blk 28;
        },
        28 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x5A, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        30 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.r[2] = abi.read32(0x08072590);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[9];
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x08072594);
            abi.setRegNz(&rt.r[3], rt.r[5] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!hw.drawDispatchCall(0x0807258D)) return;
            continue :blk 32;
        },
        31 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.r[2] = abi.read32(0x080725C8);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[9];
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(rt.r[6] +% 0x3C);
            abi.setRegNz(&rt.r[3], rt.r[5] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!hw.drawDispatchCall(0x080725B9)) return;
            continue :blk 33;
        },
        32 => {
            abi.fetches(3);
            continue :blk 33;
        },
        33 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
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

pub fn func_080728F4() callconv(.c) void {
    if (!abi.enter(0x080728F4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            rt.r[3] = abi.read32(0x080729F8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x5C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.r[10] = rt.r[2];
            continue :blk 5;
        },
        5 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.r[0] +%= rt.r[10];
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x2C, rt.r[1]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuSub(null, rt.r[0], 0xB4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xB4);
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            if (!math.cosDegCall(0x0807296D)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[1], 26));
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(14);
            rt.r[3] = rt.r[9];
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 27));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            rt.r[9] +%= rt.r[2];
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[1], 22));
            abi.write32(rt.r[4] +% 0x38, rt.r[5]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuSub(null, rt.r[0], 0x59, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0807299B)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08072A03)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x18, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x080729A9)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x30, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x08072A11)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080729B3)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08072A1B)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080729C7)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08072A2F)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x080729D1)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x08072A39)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x080729DB)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08072A43)) return;
            continue :blk 30;
        },
        29 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        31 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 32;
        },
        32 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x080729F5)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 34;
        },
        34 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08072A5D)) return;
            continue :blk 36;
        },
        35 => {
            abi.fetches(3);
            continue :blk 36;
        },
        36 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0xE, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        37 => {
            abi.fetches(3);
            continue :blk 5;
        },
        38 => {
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

pub fn func_08072ACC() callconv(.c) void {
    if (!abi.enter(0x08072ACC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xF0);
            rt.r[9] = rt.r[0];
            rt.r[3] = abi.read32(0x08072BE8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x5C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[10] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x58, true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuSub(null, rt.r[0], 0xB4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xB4);
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            if (!math.cosDegCall(0x08072B43)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 26));
            rt.r[0] = rt.r[9];
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuSub(null, rt.r[0], 0x5A, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x2C);
            rt.cpuSub(null, rt.r[0], 0x59, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[9] +%= rt.r[0];
            continue :blk 12;
        },
        14 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 15;
        },
        15 => {
            abi.fetches(13);
            rt.r[1] = rt.r[9];
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 11));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[2], 6));
            abi.write32(rt.r[4] +% 0x38, rt.r[5]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuSub(null, rt.r[0], 0x59, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08072B8B)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08072BF3)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x18, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x08072B99)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x30, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x08072C01)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08072BA3)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08072C0B)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        23 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08072BB7)) return;
            continue :blk 28;
        },
        26 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08072C1F)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x08072BC1)) return;
            continue :blk 30;
        },
        29 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x08072C29)) return;
            continue :blk 31;
        },
        30 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08072BCB)) return;
            continue :blk 32;
        },
        31 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08072C33)) return;
            continue :blk 33;
        },
        32 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        33 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        34 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 35;
        },
        35 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08072BE5)) return;
            continue :blk 38;
        },
        36 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 37;
        },
        37 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08072C4D)) return;
            continue :blk 39;
        },
        38 => {
            abi.fetches(3);
            continue :blk 39;
        },
        39 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[7], rt.r[7], 0x4, true);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[8] +%= rt.r[2];
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        40 => {
            abi.fetches(3);
            continue :blk 5;
        },
        41 => {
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

pub fn func_08073004() callconv(.c) void {
    if (!abi.enter(0x08073004)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x30);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(80);
            rt.r[4] = abi.read32(0x08073200);
            rt.r[12] = rt.r[4];
            abi.setRegNz(&rt.r[6], 0x2);
            rt.r[0] = abi.read32(0x08073204);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x08073208);
            rt.r[9] = rt.r[1];
            rt.r[2] = abi.read32(0x0807320C);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[5], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[5]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08073210);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[4] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08073214);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08073218);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[4]);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0807321C);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08073220);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08073224);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08073228);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0807322C);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08073230);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08073234);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[4]);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x5);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(0x08073238);
            rt.r[2] = abi.read32(0x0807323C);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08073240);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(80);
            abi.setRegNz(&rt.r[0], 0x41);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = abi.read32(0x080730B4);
            rt.r[8] = rt.r[1];
            rt.r[2] = abi.read32(0x080730B8);
            rt.r[9] = rt.r[2];
            rt.r[2] = abi.read32(0x080730BC);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x080730C0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[4] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080730C4);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[3], 0x2);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x080730C8);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080730CC);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.r[0] = abi.read32(0x080730D0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.r[0] = abi.read32(0x080730D4);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.r[0] = abi.read32(0x080730D8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.r[1] = abi.read32(0x080730DC);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[4] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080730E0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
            abi.setRegNz(&rt.r[0], 0x5);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            abi.setRegNz(&rt.r[3], 0x10);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.r[2] = abi.read32(0x080730E4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7, true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080730E8);
            rt.r[2] = abi.read32(0x080730EC);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080730F0);
            rt.r[3] = abi.read32(0x080730F4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[7] +% 0x1C);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(co.func_0806CD10, 0x080731A1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08073244);
            abi.setRegNz(&rt.r[0], rt.r[6] << 12);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x6);
            if (!hw.copyTileRectCall(0x080731B3)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(11);
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 5);
            rt.r[1] = abi.read32(0x08073248);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 5);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080731C5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0807324C);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[4] << 12);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x6);
            if (!abi.call(low_peel_9.func_0806CCAC, 0x080731D9)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080731DD)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x080731E1)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x080731E5)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011834, 0x080731E9)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x8;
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

pub fn func_0807465C() callconv(.c) void {
    if (!abi.enter(0x0807465C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x1C;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x080746AC);
            rt.r[0] = rt.r[13] +% 0x8;
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(low_peel_5.func_0807A8A0, 0x08074675)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[4] = rt.r[13] +% 0xC;
            rt.r[1] = abi.read32(0x080746B0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(low_peel_5.func_0807A8A0, 0x08074681)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x080746B4);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[0] << 10);
            rt.r[0] = abi.read32(0x080746B8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x18, rt.r[1]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            rt.r[10] = rt.r[2];
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 20);
            if (!abi.call(turn.scoreToRankGrade, 0x080746A1)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[9] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x080746F8);
            rt.r[0] = abi.read8(rt.r[5] +% 0x3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write8(rt.r[5] +% 0x3, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x4, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(0x080746FC);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x080746D9)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 5;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 20);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x10);
            if (!hw.fillTileRectCall(0x080746F5)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(11);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[6], rt.r[2] << 1);
            rt.r[4] = rt.r[13];
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x8, true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            if (!abi.call(co.func_0806CE84, 0x08074713)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 11;
        },
        10 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x080747B4);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0xF0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x0807472D)) return;
            continue :blk 12;
        },
        11 => {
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
        12 => {
            abi.fetches(15);
            rt.r[0] = abi.read8(rt.r[5] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[4] = rt.r[13] +% 0x10;
            rt.r[5] = rt.r[13];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x11, true);
            abi.setRegNz(&rt.r[1], 0x12);
            rt.r[1] +%= rt.r[13];
            rt.r[8] = rt.r[1];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.r[3] = rt.r[8];
            if (!abi.call(low_peel_9.func_0806B048, 0x08074747)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], 0xB);
            rt.r[1] = rt.r[10];
            if (!abi.call(low_peel_9.func_080745F4, 0x08074751)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[0], 0xC);
            rt.r[1] = rt.r[10];
            if (!abi.call(low_peel_9.func_080745F4, 0x0807475B)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 20);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.r[3] = rt.r[8];
            if (!abi.call(low_peel_9.func_0806B048, 0x0807476B)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(9);
            rt.r[5] = rt.r[10];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x6, true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_5.func_080745C0, 0x08074779)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_5.func_080745C0, 0x08074783)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_5.func_080745C0, 0x0807478D)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xB);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!abi.call(ui.func_08074630, 0x08074797)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(8);
            rt.r[6] +%= rt.r[13];
            rt.cpuAdd(&rt.r[6], rt.r[6], 0xC, true);
            rt.r[1] = abi.read16(rt.r[6] +% 0x0);
            rt.r[0] = rt.r[9];
            if (!abi.call(ui.func_0806CEBC, 0x080747A3)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080747B8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.r[2] = rt.r[9];
            rt.cpuSub(null, rt.r[2], 0x5, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            continue :blk 24;
        },
        23 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xB0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            continue :blk 24;
        },
        24 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[2], 0xD);
            abi.setRegNz(&rt.r[3], 0x5);
            if (!hw.copyTileRectCall(0x080747D3)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080747F4);
            rt.r[2] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[2] = rt.r[9];
            abi.write8(rt.r[1] +% 0x4, @truncate(rt.r[2]));
            rt.r[1] = abi.read8(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn func_08074D78() callconv(.c) void {
    if (!abi.enter(0x08074D78)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08074DF8);
            if (!abi.call(low_peel_14.func_08010D00, 0x08074D83)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08074DFC);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[1], rt.r[1], 0xE, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            if (!abi.call(low_peel_3.func_080104D4, 0x08074D9D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(hw.clearWindowShadows, 0x08074DA1)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08074E00);
            rt.r[1] = abi.read32(0x08074E04);
            if (!hw.syncDisplayRegCall(0x08074DA9)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08074E08);
            rt.r[1] = abi.read32(0x08074E0C);
            if (!hw.syncDisplayRegCall(0x08074DB1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08074E10);
            abi.setRegNz(&rt.r[1], 0x88);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08074DBF)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xA8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08074DCB)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(hw.clearPaletteDirtyFlags, 0x08074DCF)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08074E14);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08074F14);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(low_peel_10.func_080113E8, 0x08074E29)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08074E18);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(low_peel_10.func_080113E8, 0x08074DE7)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08074F18);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08074E35)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x20, true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08074DF5)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(low_peel_10.func_080116F4, 0x08074E39)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(3);
            continue :blk 13;
        },
        15 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08074F1C);
            if (!abi.call(hw.func_0806CC78, 0x08074E3F)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08074F20);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(low_peel_9.func_0806A8F4, 0x08074E47)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x44, true);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x42, true);
            rt.r[5] = abi.read32(0x08074F24);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[2], 0xF);
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[4] = abi.read32(0x08074F24);
            continue :blk 22;
        },
        22 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[2], 0xF);
            continue :blk 23;
        },
        23 => {
            abi.fetches(8);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            if (!abi.call(low_peel_1.func_08011834, 0x08074E95)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(map.func_080199A0, 0x08074E9B)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xD);
            abi.setRegNz(&rt.r[1], 0xD);
            abi.setRegNz(&rt.r[2], 0x10);
            abi.setRegNz(&rt.r[3], 0x6);
            if (!abi.call(low_peel_10.func_080197D8, 0x08074EA7)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08074EAB)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(52);
            rt.r[0] = abi.read32(0x08074F28);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08074F2C);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(0x08074F30);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08074F34);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08074F38);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x41);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08074F3C);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[4], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.setRegNz(&rt.r[3], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08074F40);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x40);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC0, true);
            if (!abi.call(sound.func_0803D714, 0x08074F0F)) return;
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

pub fn func_08075574() callconv(.c) void {
    if (!abi.enter(0x08075574)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x080755BC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080755C4);
            if (!abi.call(low_peel_5.func_0806CB50, 0x080755B1)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.r[8] = rt.r[1];
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080755C8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080755B9)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x080755C0);
            rt.r[3] = abi.read16(rt.r[6] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 1;
        },
        5 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            continue :blk 10;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            if (!abi.call(low_peel_3.func_08012D8C, 0x080755D5)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x7F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(14);
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[3]));
            rt.r[1] = abi.read32(0x080756B8);
            rt.r[3] = abi.read16(rt.r[6] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read16(rt.r[6] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(bios.func_080796DC, 0x080755E5)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x42, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[0]));
            rt.r[1] = abi.read32(0x080756B8);
            rt.r[3] = abi.read16(rt.r[6] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x90, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.write16(rt.r[6] +% 0x1C, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            continue :blk 10;
        },
        15 => {
            abi.fetches(12);
            rt.r[5] = abi.read32(0x080756AC);
            abi.setRegNz(&rt.r[0], 0x90);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x12);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x080755F9)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(hw.clearPaletteDirtyFlags, 0x08075635)) return;
            continue :blk 19;
        },
        17 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x42, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080756B0);
            abi.setRegNz(&rt.r[2], 0xA0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!dma.enqueueOrCopyAbiCall(0x08075605)) return;
            continue :blk 21;
        },
        19 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080756B4);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x9, @truncate(rt.r[1]));
            if (!abi.call(tail_low.func_080796A4, 0x0807563F)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(hw.clearPaletteDirtyFlags, 0x0807566D)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_3.func_08012E14, 0x0807560B)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(4);
            if (!abi.call(hw.flushShadowPalette, 0x08075643)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080756B4);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x9, @truncate(rt.r[1]));
            if (!abi.call(tail_low.func_080796A4, 0x08075677)) return;
            continue :blk 26;
        },
        24 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            rt.r[2] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 5;
        },
        25 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(hw.flushShadowPalette, 0x0807567B)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_08077D4A() callconv(.c) void {
    if (!abi.enter(0x08077D4A)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[3] = rt.r[10];
            rt.r[4] = rt.r[11];
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[5] +% 0x40);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x80, true);
            if (rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[5] +% 0x19);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x50);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            continue :blk 12;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[7] +% 0xC, rt.r[0]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        9 => {
            abi.fetches(4);
            rt.r[1] = abi.read8(rt.r[5] +% 0x7);
            continue :blk 15;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.write32(rt.r[5] +% 0x40, rt.r[2]);
            rt.cpuSub(null, rt.r[1], 0xBD, true);
            if (!rt.CPU_C) {
                continue :blk 15;
            }
            continue :blk 16;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x17);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.updateNz(rt.r[1] & rt.r[0]);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.write32(rt.r[7] +% 0x4, rt.r[0]);
            continue :blk 20;
        },
        14 => {
            abi.fetches(5);
            abi.write32(rt.r[7] +% 0x4, rt.r[4]);
            rt.r[0] = abi.read16(rt.r[7] +% 0x22);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x96, true);
            continue :blk 21;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xCF, true);
            if (!rt.CPU_C) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        16 => {
            abi.fetches(3);
            abi.write8(rt.r[5] +% 0x7, @truncate(rt.r[1]));
            continue :blk 15;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        18 => {
            abi.fetches(3);
            continue :blk 4;
        },
        19 => {
            abi.fetches(8);
            rt.r[10] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[3]);
            rt.r[11] = rt.r[4];
            rt.r[4] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        20 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08077EAC);
            abi.write32(rt.r[7] +% 0x34, rt.r[0]);
            popRegsSeq(&.{ 0, 1, 2, 3, 4, 5, 6, 7 });
            rt.r[8] = rt.r[0];
            rt.r[9] = rt.r[1];
            rt.r[10] = rt.r[2];
            rt.r[11] = rt.r[3];
            popRegsSeq(&.{ 3 });
            continue :blk 28;
        },
        21 => {
            abi.fetches(5);
            abi.write16(rt.r[7] +% 0x22, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x96, true);
            if (!rt.CPU_C) {
                continue :blk 29;
            }
            continue :blk 30;
        },
        22 => {
            abi.fetches(10);
            rt.r[0] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[0] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xCF, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(tail_low.func_08077EA0, 0x08077D2F)) return;
            continue :blk 31;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xB0, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        24 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x1C, @truncate(rt.r[0]));
            continue :blk 2;
        },
        25 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1A);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[5] +% 0x1A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x40, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            if (!rt.CPU_N) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        26 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC7);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        27 => {
            abi.fetches(6);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.updateNz(rt.r[0] & rt.r[3]);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 38;
        },
        28 => {
            abi.fetches(3);
            rt.r[15] = rt.r[3]; rt.recompReturn(rt.r[3]); return;
        },
        29 => {
            abi.fetches(4);
            rt.r[2] = abi.read8(rt.r[7] +% 0x8);
            rt.r[5] = abi.read32(rt.r[7] +% 0x2C);
            continue :blk 39;
        },
        30 => {
            abi.fetches(3);
            continue :blk 40;
        },
        31 => {
            abi.fetches(3);
            continue :blk 3;
        },
        32 => {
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
            continue :blk 0;
        },
        33 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08077EA4);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x80, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[0]));
            continue :blk 3;
        },
        34 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], rt.r[1] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            continue :blk 41;
        },
        35 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[1], true);
            continue :blk 41;
        },
        36 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        37 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sound.func_08078608, 0x08077CD9)) return;
            continue :blk 43;
        },
        38 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(sound.func_0807861C, 0x08077CED)) return;
            continue :blk 44;
        },
        39 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.updateNz(rt.r[1] & rt.r[0]);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        40 => {
            abi.fetches(6);
            rt.r[6] = abi.read8(rt.r[7] +% 0x8);
            rt.r[5] = abi.read32(rt.r[7] +% 0x2C);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 12;
        },
        41 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[5] +% 0x17);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 6));
            rt.r[0] = abi.read8(rt.r[5] +% 0x16);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 47;
        },
        42 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x10, @truncate(rt.r[0]));
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 48;
        },
        43 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[4] +% 0x34);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 27;
        },
        44 => {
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
            continue :blk 3;
        },
        45 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0xF);
            rt.updateNz(rt.r[1] & rt.r[0]);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 49;
        },
        46 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 50;
        },
        47 => {
            abi.fetches(7);
            abi.write8(rt.r[5] +% 0x16, @truncate(rt.r[2]));
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[5] +% 0x18);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        48 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            continue :blk 43;
        },
        49 => {
            abi.fetches(7);
            rt.r[9] = rt.r[2];
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_13.func_08078B5C, 0x08077E05)) return;
            continue :blk 53;
        },
        50 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x50);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 20;
        },
        51 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0xC);
            continue :blk 54;
        },
        52 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x3);
            continue :blk 54;
        },
        53 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        54 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        55 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC7);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (!rt.CPU_Z) {
                continue :blk 58;
            }
            continue :blk 57;
        },
        56 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[9];
            continue :blk 46;
        },
        57 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sound.func_08078608, 0x08077E19)) return;
            continue :blk 59;
        },
        58 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[6], 0x7);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.updateNz(rt.r[0] & rt.r[3]);
            if (rt.CPU_Z) {
                continue :blk 61;
            }
            continue :blk 60;
        },
        59 => {
            abi.fetches(3);
            continue :blk 62;
        },
        60 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_08077EF4, 0x08077E2D)) return;
            continue :blk 63;
        },
        61 => {
            abi.fetches(6);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC);
            rt.updateNz(rt.r[0] & rt.r[3]);
            if (rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 64;
        },
        62 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[4] +% 0x34);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 56;
        },
        63 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 61;
            }
            continue :blk 65;
        },
        64 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            if (!rt.CPU_N) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        65 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 61;
        },
        66 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 67;
        },
        67 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 69;
            }
            continue :blk 68;
        },
        68 => {
            abi.fetches(9);
            rt.r[0] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[0] +% 0x30);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x9);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(tail_low.func_08077EA0, 0x08077E5F)) return;
            continue :blk 70;
        },
        69 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            if (!abi.call(clusters_low.func_080781B4, 0x08077E75)) return;
            continue :blk 71;
        },
        70 => {
            abi.fetches(8);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 62;
        },
        71 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 62;
        },
        else => unreachable,
    }
}

pub fn func_08077F24() callconv(.c) void {
    if (!abi.enter(0x08077F24)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[4] = rt.r[8];
            rt.r[5] = rt.r[9];
            rt.r[6] = rt.r[10];
            rt.r[7] = rt.r[11];
            pushRegs(&.{ 4, 5, 6, 7 });
            rt.r[13] -%= 0x18;
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[1] = abi.read32(0x0807811C);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[1] = abi.read32(0x08078120);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[5] +% 0x4, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(rt.r[5] +% 0x40);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x24, true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.updateNz(rt.r[0] & rt.r[2]);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.write8(rt.r[5] +% 0x5, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            rt.r[3] = abi.read8(rt.r[5] +% 0x5);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.updateNz(rt.r[0] & rt.r[2]);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(4);
            rt.r[9] = rt.r[4];
            rt.r[3] = abi.read8(rt.r[5] +% 0x5);
            continue :blk 9;
        },
        5 => {
            abi.fetches(7);
            abi.write8(rt.r[5] +% 0x6, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(3);
            abi.write32(rt.r[5] +% 0x40, rt.r[3]);
            continue :blk 1;
        },
        7 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x2C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            continue :blk 11;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            continue :blk 11;
        },
        9 => {
            abi.fetches(9);
            abi.write32(rt.r[13] +% 0x8, rt.r[3]);
            rt.r[6] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read8(rt.r[6] +% 0x9);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1D);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[5] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[5] +% 0x4, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            continue :blk 6;
        },
        11 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[5] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[9] = rt.r[1];
            rt.r[6] = rt.r[9];
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0xFF);
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.r[6] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x7);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            abi.write32(rt.r[13] +% 0xC, rt.r[6]);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            continue :blk 18;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.updateNz(rt.r[0] & rt.r[2]);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[4] = abi.read32(rt.r[0] +% 0x1C);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[8] = rt.r[2];
            rt.r[4] = abi.read32(rt.r[13] +% 0x4);
            rt.r[3] = abi.read8(rt.r[4] +% 0x6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            continue :blk 22;
        },
        18 => {
            abi.fetches(10);
            rt.r[13] +%= 0x18;
            popRegsSeq(&.{ 0, 1, 2, 3, 4, 5, 6, 7 });
            rt.r[8] = rt.r[0];
            rt.r[9] = rt.r[1];
            rt.r[10] = rt.r[2];
            rt.r[11] = rt.r[3];
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        19 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[6] +% 0x3);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        20 => {
            abi.fetches(3);
            continue :blk 18;
        },
        21 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[6] << 6);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC7);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        22 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC7);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 27;
        },
        23 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[1], rt.r[1], 0xC0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            continue :blk 24;
        },
        24 => {
            abi.fetches(4);
            rt.r[3] = abi.read8(rt.r[6] +% 0x1);
            continue :blk 9;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sound.func_08078608, 0x0807806B)) return;
            continue :blk 29;
        },
        27 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[4] +% 0x13);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 26;
            }
            continue :blk 32;
        },
        29 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[4] +% 0x30, rt.r[1]);
            rt.r[3] = abi.read32(rt.r[5] +% 0x20);
            abi.write32(rt.r[4] +% 0x34, rt.r[3]);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        30 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        32 => {
            abi.fetches(3);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        33 => {
            abi.fetches(3);
            abi.write32(rt.r[3] +% 0x30, rt.r[4]);
            continue :blk 34;
        },
        34 => {
            abi.fetches(8);
            abi.write32(rt.r[5] +% 0x20, rt.r[4]);
            abi.write32(rt.r[4] +% 0x2C, rt.r[5]);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1B);
            abi.write8(rt.r[5] +% 0x1C, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        35 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[6] = abi.read8(rt.r[4] +% 0x13);
            rt.r[7] = abi.read32(rt.r[4] +% 0x2C);
            continue :blk 42;
        },
        36 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x13);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (rt.CPU_C) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        37 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 45;
        },
        38 => {
            abi.fetches(3);
            continue :blk 18;
        },
        39 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_C) {
                continue :blk 26;
            }
            continue :blk 46;
        },
        40 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_2.func_08078164, 0x0807808B)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_13.func_08078B5C, 0x08078093)) return;
            continue :blk 47;
        },
        42 => {
            abi.fetches(3);
            rt.r[8] = rt.r[4];
            continue :blk 37;
        },
        43 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[7] = abi.read32(rt.r[4] +% 0x2C);
            continue :blk 42;
        },
        44 => {
            abi.fetches(3);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 37;
            }
            continue :blk 48;
        },
        45 => {
            abi.fetches(5);
            rt.r[4] = rt.r[8];
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 26;
        },
        46 => {
            abi.fetches(3);
            continue :blk 18;
        },
        47 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(rt.r[5] +% 0x4);
            abi.write32(rt.r[4] +% 0x10, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            abi.write8(rt.r[4] +% 0x13, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.write8(rt.r[4] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            abi.write8(rt.r[4] +% 0x14, @truncate(rt.r[0]));
            rt.r[6] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.write8(rt.r[4] +% 0x1, @truncate(rt.r[0]));
            rt.r[7] = abi.read32(rt.r[6] +% 0x4);
            abi.write32(rt.r[4] +% 0x24, rt.r[7]);
            rt.r[0] = abi.read32(rt.r[6] +% 0x8);
            abi.write32(rt.r[4] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read16(rt.r[5] +% 0x1E);
            abi.write16(rt.r[4] +% 0xC, @truncate(rt.r[0]));
            if (!abi.call(low_peel_5.func_08077EF4, 0x080780B9)) return;
            continue :blk 49;
        },
        48 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        49 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            if (!rt.CPU_N) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        50 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            continue :blk 42;
        },
        51 => {
            abi.fetches(3);
            if (!rt.CPU_C) {
                continue :blk 37;
            }
            continue :blk 42;
        },
        52 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 53;
        },
        53 => {
            abi.fetches(5);
            rt.r[6] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        54 => {
            abi.fetches(9);
            rt.r[6] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[6] +% 0x2);
            abi.write8(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[6] +% 0x3);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (!rt.CPU_Z) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        55 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[5] +% 0x9);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(clusters_low.func_080781B4, 0x080780FD)) return;
            continue :blk 58;
        },
        56 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x70);
            rt.updateNz(rt.r[0] & rt.r[1]);
            if (!rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 57;
        },
        57 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x8);
            continue :blk 59;
        },
        58 => {
            abi.fetches(9);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 18;
        },
        59 => {
            abi.fetches(10);
            abi.write8(rt.r[4] +% 0x1F, @truncate(rt.r[1]));
            rt.r[2] = abi.read8(rt.r[5] +% 0x9);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            rt.r[3] = abi.read32(rt.r[3] +% 0x30);
            if (!abi.call(tail_low.func_08077EA0, 0x080780F1)) return;
            continue :blk 60;
        },
        60 => {
            abi.fetches(3);
            continue :blk 58;
        },
        else => unreachable,
    }
}

pub fn func_0807A038() callconv(.c) void {
    if (!abi.enter(0x0807A038)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 7, 14 });
            rt.r[13] -%= 0x80;
            rt.r[7] = rt.r[13];
            abi.write32(rt.r[7] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(28);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(0x0807A094);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.armLsl(rt.r[0], rt.r[2] & 0xFF));
            abi.setRegNz(&rt.r[2], 0xE0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 20);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.write32(rt.r[7] +% 0x78, rt.r[1]);
            rt.r[0] = abi.read32(0x0807A098);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            abi.write32(rt.r[7] +% 0x6C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            abi.write32(rt.r[7] +% 0x70, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.r[2] = abi.read32(0x0807A09C);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[3] = abi.read32(0x0807A098);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0807A050);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[13] +%= 0x80;
            popRegsSeq(&.{ 4, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(23);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x70, true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x6C, true);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            abi.write32(rt.r[2] +% 0x0, rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 3;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(low_peel_9.func_08079F1C, 0x0807A0E1)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xA, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x78);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(low_peel_5.func_0807A288, 0x0807A103)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7C, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7C, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7C, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 24);
            rt.cpuSub(null, rt.r[0], 0x51, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 4;
        },
        15 => {
            abi.fetches(3);
            continue :blk 8;
        },
        16 => {
            abi.fetches(3);
            continue :blk 17;
        },
        17 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7D, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7C, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7D, true);
            abi.setRegNz(&rt.r[1], 0x6);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 19;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7E, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 20;
        },
        20 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7E, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(3);
            continue :blk 23;
        },
        22 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(low_peel_9.func_08079F1C, 0x0807A179)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(low_peel_9.func_08079A74, 0x0807A199)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7E, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7E, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7E, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 20;
        },
        25 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x0807A1C8);
            rt.r[1] = abi.read32(0x0807A1C8);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(0x0807A1CC);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            rt.r[3] = abi.read32(0x0807A1D0);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[2] = abi.read16(rt.r[2] +% 0x10);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x0807A1D4);
            rt.r[2] = abi.read32(0x0807A1D0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[2] = abi.read32(rt.r[1] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0807A1D4);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        27 => {
            abi.fetches(3);
            continue :blk 29;
        },
        28 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x78);
            if (!abi.call(low_peel_5.func_08079FE8, 0x0807A1E1)) return;
            continue :blk 30;
        },
        29 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0807A238);
            rt.r[1] = abi.read32(0x0807A238);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(0x0807A23C);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 4;
        },
        30 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x0807A210);
            rt.r[0] = abi.read32(0x0807A210);
            rt.r[1] = abi.read32(0x0807A210);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.write32(rt.r[7] +% 0x4, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[7] +% 0x78);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.write32(rt.r[7] +% 0x78, rt.r[1]);
            continue :blk 26;
        },
        32 => {
            abi.fetches(3);
            continue :blk 29;
        },
        else => unreachable,
    }
}

pub fn func_0807A8C8() callconv(.c) void {
    if (!abi.enter(0x0807A8C8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0x30;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807A8D7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x0807A8F8);
            rt.r[2] = abi.read32(0x0807A8F4);
            if (!abi.call(func_0807BF08, 0x0807A8DF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0807A8FC);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_9.func_0807CC4C, 0x0807A8EB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.r[3] = abi.read32(0x0807AA6C);
            rt.r[2] = abi.read32(0x0807AA68);
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0807A900);
            rt.r[3] = abi.read32(0x0807A904);
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807BBF8, 0x0807A915)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(low_peel_13.func_0807C400, 0x0807A919)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807A921)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = rt.r[8];
            if (!abi.call(low_peel_9.func_0807C384, 0x0807A92B)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AA70);
            rt.r[3] = abi.read32(0x0807AA74);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807A933)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807BC28, 0x0807A93F)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_0807C4C4, 0x0807A943)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            if (!abi.call(low_peel_5.func_0807ACC4, 0x0807A949)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(math.func_0807CE28, 0x0807A94D)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AA78);
            rt.r[3] = abi.read32(0x0807AA7C);
            if (!abi.call(low_peel_9.func_0807C254, 0x0807A955)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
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
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(func_0807C818, 0x0807A963)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807A969)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            continue :blk 24;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_5.func_0807CDEC, 0x0807AAC7)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807A973)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(8);
            rt.r[13] +%= 0x30;
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        25 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807A97D)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807A987)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            abi.write32(rt.r[13] +% 0x1C, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807A991)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807A99B)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x28, rt.r[0]);
            abi.write32(rt.r[13] +% 0x2C, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807A9A5)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807A9AF)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AA80);
            rt.r[3] = abi.read32(0x0807AA84);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807A9B7)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AA88);
            rt.r[3] = abi.read32(0x0807AA8C);
            if (!abi.call(math.func_0807BBF8, 0x0807A9BF)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807A9CB)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AA90);
            rt.r[3] = abi.read32(0x0807AA94);
            if (!abi.call(math.func_0807BBF8, 0x0807A9D3)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x28);
            rt.r[1] = abi.read32(rt.r[13] +% 0x2C);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807A9DF)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AA98);
            rt.r[3] = abi.read32(0x0807AA9C);
            if (!abi.call(math.func_0807BBF8, 0x0807A9E7)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807A9F3)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AAA0);
            rt.r[3] = abi.read32(0x0807AAA4);
            if (!abi.call(math.func_0807BBF8, 0x0807A9FB)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.r[1] = abi.read32(rt.r[13] +% 0x1C);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807AA07)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AAA8);
            rt.r[3] = abi.read32(0x0807AAAC);
            if (!abi.call(math.func_0807BBF8, 0x0807AA0F)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807AA1B)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AAB0);
            rt.r[3] = abi.read32(0x0807AAB4);
            if (!abi.call(math.func_0807BBF8, 0x0807AA23)) return;
            continue :blk 43;
        },
        43 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807AA2F)) return;
            continue :blk 44;
        },
        44 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AAB8);
            rt.r[3] = abi.read32(0x0807AABC);
            if (!abi.call(math.func_0807BBF8, 0x0807AA37)) return;
            continue :blk 45;
        },
        45 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807AA43)) return;
            continue :blk 46;
        },
        46 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_0807C4C4, 0x0807AA47)) return;
            continue :blk 47;
        },
        47 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(func_0807C818, 0x0807AA4F)) return;
            continue :blk 48;
        },
        48 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(math.func_0807C7B8, 0x0807AA57)) return;
            continue :blk 49;
        },
        49 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            continue :blk 19;
        },
        else => unreachable,
    }
}

pub fn func_0807AAD4() callconv(.c) void {
    if (!abi.enter(0x0807AAD4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x28;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AADF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.r[3] = abi.read32(0x0807AB00);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0807AAFC);
            if (!abi.call(func_0807BF08, 0x0807AAE7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0807AB04);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_9.func_0807CC4C, 0x0807AAF3)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0807AB08);
            rt.r[3] = abi.read32(0x0807AB0C);
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.r[3] = abi.read32(0x0807AC64);
            rt.r[2] = abi.read32(0x0807AC60);
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(math.func_0807BBF8, 0x0807AB1D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(low_peel_13.func_0807C400, 0x0807AB21)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AB29)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_9.func_0807C384, 0x0807AB33)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC68);
            rt.r[3] = abi.read32(0x0807AC6C);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807AB3B)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807BC28, 0x0807AB47)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_0807C4C4, 0x0807AB4B)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C818, 0x0807AB53)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C818, 0x0807AB5B)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(math.func_0807CE28, 0x0807AB5F)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AB69)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AB73)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AB7D)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            abi.write32(rt.r[13] +% 0x1C, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AB87)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AB91)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AB9B)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC70);
            rt.r[3] = abi.read32(0x0807AC74);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807ABA3)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC78);
            rt.r[3] = abi.read32(0x0807AC7C);
            if (!abi.call(math.func_0807BBF8, 0x0807ABAB)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807ABB7)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC80);
            rt.r[3] = abi.read32(0x0807AC84);
            if (!abi.call(math.func_0807BBF8, 0x0807ABBF)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807ABCB)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC88);
            rt.r[3] = abi.read32(0x0807AC8C);
            if (!abi.call(math.func_0807BBF8, 0x0807ABD3)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.r[1] = abi.read32(rt.r[13] +% 0x1C);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807ABDF)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC90);
            rt.r[3] = abi.read32(0x0807AC94);
            if (!abi.call(math.func_0807BBF8, 0x0807ABE7)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807ABF3)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC98);
            rt.r[3] = abi.read32(0x0807AC9C);
            if (!abi.call(math.func_0807BBF8, 0x0807ABFB)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807AC07)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807ACA0);
            rt.r[3] = abi.read32(0x0807ACA4);
            if (!abi.call(math.func_0807BBF8, 0x0807AC0F)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807AC1B)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_0807C4C4, 0x0807AC1F)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0807ACA8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C818, 0x0807AC29)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(4);
            if (!abi.call(math.func_0807CE28, 0x0807AC2D)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0807ACAC);
            rt.r[1] = abi.read32(0x0807ACB0);
            if (!abi.call(math.func_0807BC28, 0x0807AC39)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AC43)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807BBF8, 0x0807AC4F)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_0807C4C4, 0x0807AC53)) return;
            continue :blk 43;
        },
        43 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        44 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 46;
        },
        45 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0807CDEC, 0x0807ACBB)) return;
            continue :blk 46;
        },
        46 => {
            abi.fetches(6);
            rt.r[13] +%= 0x28;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807AC74() callconv(.c) void {
    if (!abi.enter(0x0807AC74)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            pushRegs(&.{ 0, 2, 3, 4, 5, 7, 14 });
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0807AAFC);
            if (!abi.call(func_0807BF08, 0x0807AAE7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0807AB04);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_9.func_0807CC4C, 0x0807AAF3)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0807AB08);
            rt.r[3] = abi.read32(0x0807AB0C);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.r[3] = abi.read32(0x0807AC64);
            rt.r[2] = abi.read32(0x0807AC60);
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(math.func_0807BBF8, 0x0807AB1D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(low_peel_13.func_0807C400, 0x0807AB21)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AB29)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_9.func_0807C384, 0x0807AB33)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC68);
            rt.r[3] = abi.read32(0x0807AC6C);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807AB3B)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807BC28, 0x0807AB47)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_0807C4C4, 0x0807AB4B)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C818, 0x0807AB53)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C818, 0x0807AB5B)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(math.func_0807CE28, 0x0807AB5F)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AB69)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AB73)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AB7D)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            abi.write32(rt.r[13] +% 0x1C, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AB87)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AB91)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AB9B)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC70);
            rt.r[3] = abi.read32(0x0807AC74);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807ABA3)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC78);
            rt.r[3] = abi.read32(0x0807AC7C);
            if (!abi.call(math.func_0807BBF8, 0x0807ABAB)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807ABB7)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC80);
            rt.r[3] = abi.read32(0x0807AC84);
            if (!abi.call(math.func_0807BBF8, 0x0807ABBF)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807ABCB)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC88);
            rt.r[3] = abi.read32(0x0807AC8C);
            if (!abi.call(math.func_0807BBF8, 0x0807ABD3)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.r[1] = abi.read32(rt.r[13] +% 0x1C);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807ABDF)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC90);
            rt.r[3] = abi.read32(0x0807AC94);
            if (!abi.call(math.func_0807BBF8, 0x0807ABE7)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807ABF3)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807AC98);
            rt.r[3] = abi.read32(0x0807AC9C);
            if (!abi.call(math.func_0807BBF8, 0x0807ABFB)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807AC07)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0807ACA0);
            rt.r[3] = abi.read32(0x0807ACA4);
            if (!abi.call(math.func_0807BBF8, 0x0807AC0F)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(low_peel_18.func_0807BC60, 0x0807AC1B)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_0807C4C4, 0x0807AC1F)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0807ACA8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(func_0807C818, 0x0807AC29)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(4);
            if (!abi.call(math.func_0807CE28, 0x0807AC2D)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0807ACAC);
            rt.r[1] = abi.read32(0x0807ACB0);
            if (!abi.call(math.func_0807BC28, 0x0807AC39)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(math.func_0807CE28, 0x0807AC43)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0807BBF8, 0x0807AC4F)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_0807C4C4, 0x0807AC53)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        43 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 45;
        },
        44 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0807CDEC, 0x0807ACBB)) return;
            continue :blk 45;
        },
        45 => {
            abi.fetches(6);
            rt.r[13] +%= 0x28;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807BF08() callconv(.c) void {
    if (!abi.enter(0x0807BF08)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x48;
            abi.write32(rt.r[13] +% 0x28, rt.r[0]);
            abi.write32(rt.r[13] +% 0x2C, rt.r[1]);
            abi.write32(rt.r[13] +% 0x30, rt.r[2]);
            abi.write32(rt.r[13] +% 0x34, rt.r[3]);
            rt.r[0] = rt.r[13] +% 0x28;
            rt.r[1] = rt.r[13];
            if (!abi.call(low_peel_13.func_0807B8B4, 0x0807BF1D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x30;
            rt.r[4] = rt.r[13] +% 0x14;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_13.func_0807B8B4, 0x0807BF27)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[12] = rt.r[13];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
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
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(4);
            rt.r[1] = rt.r[13];
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(low_peel_13.func_0807B76C, 0x0807C083)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            rt.r[13] +%= 0x48;
            popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 7;
        },
        12 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(6);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 16;
        },
        19 => {
            abi.fetches(3);
            continue :blk 7;
        },
        20 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0807BF7C);
            continue :blk 7;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            abi.write32(rt.r[13] +% 0x10, rt.r[1]);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            rt.r[1] = rt.r[13];
            continue :blk 7;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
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
                continue :blk 29;
            }
            continue :blk 28;
        },
        28 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[2] = rt.r[12];
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            continue :blk 30;
        },
        29 => {
            abi.fetches(15);
            rt.r[3] = rt.r[12];
            rt.r[1] = abi.read32(rt.r[3] +% 0x8);
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuSub(&rt.r[6], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[3] +% 0x8, rt.r[6]);
            rt.r[4] = abi.read32(rt.r[3] +% 0xC);
            rt.r[5] = abi.read32(rt.r[3] +% 0x10);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            abi.write32(rt.r[13] +% 0x38, rt.r[0]);
            abi.write32(rt.r[13] +% 0x3C, rt.r[1]);
            rt.cpuSub(null, rt.r[1], rt.r[5], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(3);
            rt.r[1] = rt.r[12];
            continue :blk 7;
        },
        31 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x3C);
            rt.cpuSub(null, rt.r[1], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[3], rt.r[4] >> 31);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            rt.r[2] = rt.r[12];
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            continue :blk 34;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 34;
            }
            continue :blk 32;
        },
        34 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x0807C08C);
            rt.r[6] = abi.read32(0x0807C088);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x40, rt.r[0]);
            abi.write32(rt.r[13] +% 0x44, rt.r[1]);
            continue :blk 35;
        },
        35 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x3C);
            rt.cpuSub(null, rt.r[1], rt.r[5], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[3], rt.r[7] << 31);
            abi.setRegNz(&rt.r[2], rt.r[6] >> 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[7] >> 1);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[4] >> 31);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 40;
        },
        38 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[13] +% 0x38);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 37;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x44);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[7]);
            abi.write32(rt.r[13] +% 0x40, rt.r[0]);
            abi.write32(rt.r[13] +% 0x44, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x38);
            rt.r[1] = abi.read32(rt.r[13] +% 0x3C);
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuSbc(&rt.r[5], rt.r[5], rt.r[1], true);
            continue :blk 37;
        },
        40 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xFF);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[1], 0x80, true);
            if (!rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        41 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 43;
        },
        42 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[13] +% 0x40);
            rt.r[1] = abi.read32(rt.r[13] +% 0x44);
            rt.r[2] = rt.r[12];
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            abi.write32(rt.r[2] +% 0x10, rt.r[1]);
            continue :blk 30;
        },
        43 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x40);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        44 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 45;
        },
        45 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x40);
            rt.r[3] = abi.read32(rt.r[13] +% 0x44);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdc(&rt.r[3], rt.r[3], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x40, rt.r[2]);
            abi.write32(rt.r[13] +% 0x44, rt.r[3]);
            continue :blk 42;
        },
        else => unreachable,
    }
}

pub fn func_0807C090() callconv(.c) void {
    if (!abi.enter(0x0807C090)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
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
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 4;
        },
        7 => {
            abi.fetches(3);
            popRegsSeq(&.{ 4, 5, 6, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 7;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 7;
        },
        24 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 23;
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
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        31 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 32;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 30;
        },
        33 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 36;
        },
        35 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 7;
        },
        36 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        37 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 38;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 19;
        },
        39 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x4);
            rt.r[4] = abi.read32(rt.r[5] +% 0x4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        40 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x8);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 43;
        },
        42 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            continue :blk 7;
        },
        43 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        44 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 46;
        },
        45 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(rt.r[5] +% 0x10);
            rt.r[2] = abi.read32(rt.r[6] +% 0x10);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 40;
            }
            continue :blk 47;
        },
        46 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 7;
        },
        47 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        48 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0xC);
            rt.r[0] = abi.read32(rt.r[6] +% 0xC);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 40;
            }
            continue :blk 49;
        },
        49 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 44;
            }
            continue :blk 50;
        },
        50 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 51;
        },
        51 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[6] +% 0xC);
            rt.r[0] = abi.read32(rt.r[5] +% 0xC);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 44;
            }
            continue :blk 35;
        },
        else => unreachable,
    }
}

pub fn func_0807C63C() callconv(.c) void {
    if (!abi.enter(0x0807C63C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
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
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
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
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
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
            rt.r[1] = abi.read32(rt.r[6] +% 0x4);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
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
            rt.r[0] = abi.read32(0x0807C68C);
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
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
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
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            ldmRegs(0, &.{ 2, 3, 4 });
            stmRegs(1, &.{ 2, 3, 4 });
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[6] +% 0x4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[5] +% 0x4, rt.r[0]);
            continue :blk 31;
        },
        30 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[6] +% 0x8);
            rt.r[3] = abi.read32(rt.r[7] +% 0x8);
            rt.r[2] = abi.read32(rt.r[6] +% 0xC);
            rt.r[4] = abi.read32(rt.r[7] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            continue :blk 5;
        },
        32 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(7);
            rt.r[6] = abi.read32(rt.r[6] +% 0x4);
            rt.r[7] = abi.read32(rt.r[7] +% 0x4);
            rt.r[8] = rt.r[7];
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        36 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.r[12] = rt.r[7];
            rt.cpuSub(&rt.r[3], rt.r[1], rt.r[3], true);
            continue :blk 40;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        38 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 43;
        },
        39 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 43;
        },
        40 => {
            abi.fetches(10);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[7] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 1);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[0]);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 44;
        },
        41 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[12] = rt.r[0];
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            continue :blk 45;
        },
        42 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], rt.r[8], true);
            if (rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        43 => {
            abi.fetches(5);
            rt.r[6] = abi.read32(rt.r[6] +% 0x4);
            rt.r[7] = abi.read32(rt.r[7] +% 0x4);
            rt.r[8] = rt.r[7];
            continue :blk 42;
        },
        44 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            continue :blk 37;
        },
        45 => {
            abi.fetches(10);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[7] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 1);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 48;
        },
        46 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        47 => {
            abi.fetches(6);
            abi.write32(rt.r[5] +% 0x4, rt.r[6]);
            abi.write32(rt.r[5] +% 0x8, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            abi.write32(rt.r[5] +% 0xC, rt.r[0]);
            continue :blk 51;
        },
        48 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            continue :blk 42;
        },
        49 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[3], rt.r[4], rt.r[2], true);
            continue :blk 52;
        },
        50 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[3], rt.r[2], rt.r[4], true);
            continue :blk 52;
        },
        51 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[5] +% 0xC);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 53;
        },
        52 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        53 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[5] +% 0xC, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[5] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            continue :blk 31;
        },
        54 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x4, rt.r[0]);
            abi.write32(rt.r[5] +% 0x8, rt.r[1]);
            abi.write32(rt.r[5] +% 0xC, rt.r[3]);
            continue :blk 56;
        },
        55 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[5] +% 0x4, rt.r[0]);
            abi.write32(rt.r[5] +% 0x8, rt.r[1]);
            rt.cpuSub(&rt.r[0], 0, rt.r[3], true);
            abi.write32(rt.r[5] +% 0xC, rt.r[0]);
            continue :blk 56;
        },
        56 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.r[2] = abi.read32(0x0807C788);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 51;
            }
            continue :blk 57;
        },
        57 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            abi.write32(rt.r[5] +% 0xC, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[5] +% 0x8);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[5] +% 0x8, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 57;
            }
            continue :blk 58;
        },
        58 => {
            abi.fetches(3);
            continue :blk 51;
        },
        else => unreachable,
    }
}

pub fn func_0807C818() callconv(.c) void {
    if (!abi.enter(0x0807C818)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x38;
            abi.write32(rt.r[13] +% 0x30, rt.r[0]);
            abi.write32(rt.r[13] +% 0x34, rt.r[1]);
            rt.r[0] = rt.r[13] +% 0x30;
            rt.r[1] = rt.r[13];
            if (!abi.call(low_peel_13.func_0807C5C0, 0x0807C82F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x34;
            rt.r[4] = rt.r[13] +% 0x10;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_13.func_0807C5C0, 0x0807C839)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[7] = rt.r[13];
            rt.r[0] = rt.r[13] +% 0x20;
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.r[9] = rt.r[8];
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
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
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
            if (!abi.call(low_peel_13.func_0807C508, 0x0807C96F)) return;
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
            abi.fetches(7);
            rt.r[13] +%= 0x38;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        13 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            rt.cpuSub(&rt.r[1], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 31);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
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
            rt.r[0] = abi.read32(0x0807C898);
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
            abi.fetches(3);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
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
                continue :blk 34;
            }
            continue :blk 30;
        },
        34 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0xC);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x1C);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(low_peel_9.func_0807CE88, 0x0807C8E5)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(20);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(rt.r[7] +% 0x8);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.write32(rt.r[13] +% 0x28, rt.r[4]);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[1], rt.r[1] ^ rt.r[0]);
            rt.cpuSub(&rt.r[0], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            abi.write32(rt.r[13] +% 0x24, rt.r[0]);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            abi.write32(rt.r[13] +% 0x28, rt.r[4]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            continue :blk 38;
        },
        37 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807C978);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        38 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        39 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x28);
            continue :blk 43;
        },
        40 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        41 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], rt.r[6] >> 1);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[1]);
            continue :blk 42;
        },
        42 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 1);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 46;
        },
        43 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        44 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        45 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x2C, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[9];
            continue :blk 9;
        },
        46 => {
            abi.fetches(3);
            abi.write32(rt.r[13] +% 0x28, rt.r[4]);
            continue :blk 37;
        },
        47 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[3]);
            continue :blk 48;
        },
        48 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[6], rt.r[6] << 1);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 43;
            }
            continue :blk 51;
        },
        49 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 50;
        },
        50 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x40, true);
            continue :blk 45;
        },
        51 => {
            abi.fetches(3);
            abi.write32(rt.r[13] +% 0x28, rt.r[1]);
            continue :blk 40;
        },
        else => unreachable,
    }
}

pub fn func_0807C97C() callconv(.c) void {
    if (!abi.enter(0x0807C97C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x28;
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            rt.r[0] = rt.r[13] +% 0x20;
            rt.r[1] = rt.r[13];
            if (!abi.call(low_peel_13.func_0807C5C0, 0x0807C98D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13] +% 0x24;
            rt.r[5] = rt.r[13] +% 0x10;
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_13.func_0807C5C0, 0x0807C997)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[4] = rt.r[13];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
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
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        5 => {
            abi.fetches(4);
            rt.r[1] = rt.r[13];
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(low_peel_13.func_0807C508, 0x0807CA63)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            rt.r[13] +%= 0x28;
            popRegsSeq(&.{ 4, 5, 6, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            continue :blk 7;
        },
        12 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 16;
        },
        19 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0807C9EC);
            continue :blk 7;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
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
            abi.fetches(6);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[1] = rt.r[13];
            continue :blk 7;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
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
                continue :blk 28;
            }
            continue :blk 27;
        },
        27 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 29;
        },
        28 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x8);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[4] +% 0xC);
            rt.r[3] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if (rt.CPU_C) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            continue :blk 7;
        },
        30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 31;
        },
        31 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 23);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 32;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if (!rt.CPU_C) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[3], true);
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0xC, rt.r[1]);
            continue :blk 29;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            continue :blk 37;
        },
        else => unreachable,
    }
}

pub fn func_0807CA68() callconv(.c) void {
    if (!abi.enter(0x0807CA68)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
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
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 4;
        },
        7 => {
            abi.fetches(3);
            popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[1] +% 0x4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 7;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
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
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 7;
        },
        24 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 23;
        },
        27 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 28;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        31 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 32;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 30;
        },
        33 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 36;
        },
        35 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 7;
        },
        36 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        37 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 38;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 19;
        },
        39 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(rt.r[4] +% 0x4);
            rt.r[0] = abi.read32(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        40 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[4] +% 0x8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 43;
        },
        42 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            continue :blk 7;
        },
        43 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        44 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 46;
        },
        45 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0xC);
            rt.r[1] = abi.read32(rt.r[1] +% 0xC);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 40;
            }
            continue :blk 47;
        },
        46 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 7;
        },
        47 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 44;
            }
            continue :blk 35;
        },
        else => unreachable,
    }
}

pub fn func_0807FF00() callconv(.c) void {
    if (!abi.enter(0x0807FF00)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(127);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            continue :blk 3;
        },
        3 => {
            abi.fetches(66);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.write8(rt.r[1] +% rt.r[2], @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 21);
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[2] << 21);
            rt.r[3] = abi.read32(0x080802E8);
            abi.setRegNz(&rt.r[1], rt.r[0] << 21);
            abi.setRegNz(&rt.r[1], rt.r[2] << 21);
            abi.setRegNz(&rt.r[2], rt.r[0] << 21);
            abi.setRegNz(&rt.r[2], rt.r[2] << 21);
        },
        else => unreachable,
    }
}


test "low_peel_17 exports are callable" {
    try std.testing.expect(@TypeOf(func_0807FF00) == fn () callconv(.c) void);
}
