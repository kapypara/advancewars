//! Low-ROM (< 0x08080000) block-peeled wave 13 (121..250 reachable lines, remaining 168).

const std = @import("std");
const ai = @import("../ai.zig");
const rt = @import("runtime");
const abi = @import("../abi.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const clusters_low_2 = @import("clusters_low_2.zig");
const co = @import("../co.zig");
const map = @import("../map.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hw = @import("../hw.zig");
const low_peel_1 = @import("low_peel_1.zig");
const low_peel_10 = @import("low_peel_10.zig");
const low_peel_12 = @import("low_peel_12.zig");
const low_peel_15 = @import("low_peel_15.zig");
const low_peel_16 = @import("low_peel_16.zig");
const low_peel_17 = @import("low_peel_17.zig");
const low_peel_18 = @import("low_peel_18.zig");
const low_peel_2 = @import("low_peel_2.zig");
const low_peel_3 = @import("low_peel_3.zig");
const low_peel_4 = @import("low_peel_4.zig");
const low_peel_5 = @import("low_peel_5.zig");
const low_peel_6 = @import("low_peel_6.zig");
const low_peel_7 = @import("low_peel_7.zig");
const low_peel_8 = @import("low_peel_8.zig");
const low_peel_9 = @import("low_peel_9.zig");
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

pub fn func_08063ADC() callconv(.c) void {
    if (!abi.enter(0x08063ADC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[2] = abi.read32(0x08063B6C);
            rt.r[3] = abi.read32(0x08063B70);
            abi.write32(rt.r[2] +% 0x0, rt.r[3]);
            rt.r[1] = abi.read32(0x08063B74);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[9] = rt.r[3];
            rt.r[12] = rt.r[1];
            rt.r[1] = abi.read32(0x08063B78);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = rt.r[9];
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[14] = 0x08063B53;
            rt.g_ret = 0; func_080641CC();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08063B53)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.r[7] = abi.read32(0x08063B7C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            continue :blk 5;
        },
        3 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x08063B80);
            rt.r[0] = abi.read32(0x08063B84);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08063B88);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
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
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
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
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 14;
        },
        9 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xC, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        10 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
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
            continue :blk 7;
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
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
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
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            continue :blk 9;
        },
        19 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08063B8C() callconv(.c) void {
    if (!abi.enter(0x08063B8C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[2] = abi.read32(0x08063C28);
            rt.r[3] = abi.read32(0x08063C2C);
            abi.write32(rt.r[2] +% 0x0, rt.r[3]);
            rt.r[1] = abi.read32(0x08063C30);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[9] = rt.r[3];
            rt.r[12] = rt.r[1];
            rt.r[1] = abi.read32(0x08063C34);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[7] = rt.r[9];
            abi.write32(rt.r[5] +% 0x0, rt.r[7]);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[14] = 0x08063C0F;
            rt.g_ret = 0; func_080641CC();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08063C0F)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[7] = abi.read32(0x08063C38);
            rt.r[10] = rt.r[7];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[6] = abi.read32(0x08063C3C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            continue :blk 5;
        },
        3 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x08063C40);
            rt.r[0] = abi.read32(0x08063C44);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08063C48);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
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
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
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
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 14;
        },
        9 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        10 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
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
            continue :blk 7;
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
            abi.fetches(11);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read8(rt.r[0] +% 0x15);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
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
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 9;
        },
        19 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08063CAC() callconv(.c) void {
    if (!abi.enter(0x08063CAC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[2] = abi.read32(0x08063D48);
            rt.r[3] = abi.read32(0x08063D4C);
            abi.write32(rt.r[2] +% 0x0, rt.r[3]);
            rt.r[1] = abi.read32(0x08063D50);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[9] = rt.r[3];
            rt.r[12] = rt.r[1];
            rt.r[1] = abi.read32(0x08063D54);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[7] = rt.r[9];
            abi.write32(rt.r[5] +% 0x0, rt.r[7]);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[14] = 0x08063D2F;
            rt.g_ret = 0; func_080641CC();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08063D2F)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[7] = abi.read32(0x08063D58);
            rt.r[10] = rt.r[7];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[6] = abi.read32(0x08063D5C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            continue :blk 5;
        },
        3 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x08063D60);
            rt.r[0] = abi.read32(0x08063D64);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08063D68);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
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
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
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
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 14;
        },
        9 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        10 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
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
            continue :blk 7;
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
            abi.fetches(11);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read8(rt.r[0] +% 0x15);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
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
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 9;
        },
        19 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08063D6C() callconv(.c) void {
    if (!abi.enter(0x08063D6C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[2] = abi.read32(0x08063E04);
            rt.r[3] = abi.read32(0x08063E08);
            abi.write32(rt.r[2] +% 0x0, rt.r[3]);
            rt.r[1] = abi.read32(0x08063E0C);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[12] = rt.r[1];
            rt.r[1] = abi.read32(0x08063E10);
            rt.r[9] = rt.r[1];
            rt.r[7] = abi.read32(0x08063E14);
            rt.r[8] = rt.r[7];
            rt.r[1] = abi.read32(0x08063E18);
            rt.r[10] = rt.r[1];
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08063E08);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[1] = rt.r[8];
            rt.r[7] = rt.r[9];
            abi.write32(rt.r[7] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = rt.r[10];
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[6] = abi.read32(0x08063E1C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[7] = rt.r[12];
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(12);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[1] = abi.read32(0x08063E20);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x15);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_08063E24() callconv(.c) void {
    if (!abi.enter(0x08063E24)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[2] = abi.read32(0x08063EC0);
            rt.r[3] = abi.read32(0x08063EC4);
            abi.write32(rt.r[2] +% 0x0, rt.r[3]);
            rt.r[1] = abi.read32(0x08063EC8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[9] = rt.r[3];
            rt.r[12] = rt.r[1];
            rt.r[1] = abi.read32(0x08063ECC);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[7] = rt.r[9];
            abi.write32(rt.r[5] +% 0x0, rt.r[7]);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[14] = 0x08063EA7;
            rt.g_ret = 0; func_080641CC();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08063EA7)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[7] = abi.read32(0x08063ED0);
            rt.r[10] = rt.r[7];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[6] = abi.read32(0x08063ED4);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            continue :blk 5;
        },
        3 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x08063ED8);
            rt.r[0] = abi.read32(0x08063EDC);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08063EE0);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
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
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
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
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 14;
        },
        9 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        10 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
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
            continue :blk 7;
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
            abi.fetches(11);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read8(rt.r[0] +% 0x15);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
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
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 9;
        },
        19 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08063EE4() callconv(.c) void {
    if (!abi.enter(0x08063EE4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[2] = abi.read32(0x08063F80);
            rt.r[3] = abi.read32(0x08063F84);
            abi.write32(rt.r[2] +% 0x0, rt.r[3]);
            rt.r[1] = abi.read32(0x08063F88);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[9] = rt.r[3];
            rt.r[12] = rt.r[1];
            rt.r[1] = abi.read32(0x08063F8C);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[7] = rt.r[9];
            abi.write32(rt.r[5] +% 0x0, rt.r[7]);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[14] = 0x08063F67;
            rt.g_ret = 0; func_080641CC();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08063F67)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[7] = abi.read32(0x08063F90);
            rt.r[10] = rt.r[7];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[6] = abi.read32(0x08063F94);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            continue :blk 5;
        },
        3 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x08063F98);
            rt.r[0] = abi.read32(0x08063F9C);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08063FA0);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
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
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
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
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 14;
        },
        9 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        10 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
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
            continue :blk 7;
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
            abi.fetches(11);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read8(rt.r[0] +% 0x15);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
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
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 9;
        },
        19 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08063FA4() callconv(.c) void {
    if (!abi.enter(0x08063FA4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[2] = abi.read32(0x08064040);
            rt.r[3] = abi.read32(0x08064044);
            abi.write32(rt.r[2] +% 0x0, rt.r[3]);
            rt.r[1] = abi.read32(0x08064048);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[9] = rt.r[3];
            rt.r[12] = rt.r[1];
            rt.r[1] = abi.read32(0x0806404C);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[7] = rt.r[9];
            abi.write32(rt.r[5] +% 0x0, rt.r[7]);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[14] = 0x08064027;
            rt.g_ret = 0; func_080641CC();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08064027)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[7] = abi.read32(0x08064050);
            rt.r[10] = rt.r[7];
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[6] = abi.read32(0x08064054);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            continue :blk 5;
        },
        3 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x08064058);
            rt.r[0] = abi.read32(0x0806405C);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064060);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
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
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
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
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 14;
        },
        9 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        10 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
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
            continue :blk 7;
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
            abi.fetches(11);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read8(rt.r[0] +% 0x15);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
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
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 9;
        },
        19 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08064064() callconv(.c) void {
    if (!abi.enter(0x08064064)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[2] = abi.read32(0x080640FC);
            rt.r[3] = abi.read32(0x08064100);
            abi.write32(rt.r[2] +% 0x0, rt.r[3]);
            rt.r[1] = abi.read32(0x08064104);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[12] = rt.r[1];
            rt.r[1] = abi.read32(0x08064108);
            rt.r[9] = rt.r[1];
            rt.r[7] = abi.read32(0x0806410C);
            rt.r[8] = rt.r[7];
            rt.r[1] = abi.read32(0x08064110);
            rt.r[10] = rt.r[1];
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08064100);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[1] = rt.r[8];
            rt.r[7] = rt.r[9];
            abi.write32(rt.r[7] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = rt.r[10];
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.r[6] = abi.read32(0x08064114);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[7] = rt.r[12];
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(12);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[1] = abi.read32(0x08064118);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x15);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_0806411C() callconv(.c) void {
    if (!abi.enter(0x0806411C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[2] = abi.read32(0x080641A4);
            rt.r[3] = abi.read32(0x080641A8);
            abi.write32(rt.r[2] +% 0x0, rt.r[3]);
            rt.r[1] = abi.read32(0x080641AC);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[12] = rt.r[1];
            rt.r[1] = abi.read32(0x080641B0);
            rt.r[9] = rt.r[1];
            rt.r[1] = abi.read32(0x080641B4);
            rt.r[8] = rt.r[1];
            rt.r[1] = abi.read32(0x080641B8);
            rt.r[10] = rt.r[1];
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x080641A8);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            rt.r[1] = rt.r[8];
            rt.r[0] = rt.r[9];
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = rt.r[10];
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.r[7] = abi.read32(0x080641BC);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xC, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_080641CC() callconv(.c) void {
    if (!abi.enter(0x080641CC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x08064260);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[1] = rt.r[8];
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[6] = abi.read32(0x08064264);
            rt.r[5] = abi.read32(0x08064268);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.r[4] = abi.read32(0x0806426C);
            continue :blk 5;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[8] = rt.r[2];
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 6;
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
            abi.fetches(25);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[4], true);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0xC);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[8] +%= rt.r[0];
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(3);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            rt.cpuSub(null, rt.r[0], rt.r[8], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x0806426C);
            rt.r[9] = rt.r[2];
            rt.r[1] = abi.read32(0x08064260);
            rt.r[10] = rt.r[1];
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[0] +%= rt.r[9];
            rt.r[12] = rt.r[0];
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            rt.r[8] = rt.r[1];
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 4;
        },
        10 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            rt.r[2] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(8);
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            rt.r[2] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            continue :blk 15;
        },
        14 => {
            abi.fetches(19);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[5] +% 0x0);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[2], true);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 15;
        },
        15 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[12] +%= rt.r[0];
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], rt.r[8], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0806447C() callconv(.c) void {
    if (!abi.enter(0x0806447C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(30);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[1] = abi.read32(0x080644D0);
            rt.r[2] = abi.read32(0x080644D4);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x3);
            abi.write8(rt.r[1] +% 0x3, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x4);
            abi.write8(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x5);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x1);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[2] +% 0x6);
            abi.write8(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x7);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x12);
            abi.write8(rt.r[1] +% 0x12, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xC, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x5, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x080644C9;
            rt.g_ret = 0; low_peel_7.func_08031BA0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080644C9)) return;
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
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 8;
        },
        8 => {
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
        9 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 13;
        },
        11 => {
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
            continue :blk 12;
        },
        12 => {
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
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08064820() callconv(.c) void {
    if (!abi.enter(0x08064820)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0xC;
            rt.r[0] = abi.read32(0x08064898);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(low_peel_10.func_0801D968, 0x0806482D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x79);
            if (!abi.call(pathfinding.expandReachableFrontier, 0x08064833)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = rt.r[13] +% 0x4;
            if (!abi.call(ai.findBestResupplyTargetUnit, 0x08064839)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x0806489C);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[4] = abi.read32(0x080648A0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[5] = rt.r[13] +% 0x8;
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806485B;
            rt.g_ret = 0; ai.findBestAdjacentAttackTile();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806485B)) return;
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
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 4;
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
            abi.fetches(26);
            rt.r[2] = abi.read32(0x080648A4);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 24);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x5);
            rt.r[14] = 0x08064891;
            rt.g_ret = 0; low_peel_17.func_080644D8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08064891)) return;
            continue :blk 4;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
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

pub fn func_080648A8() callconv(.c) void {
    if (!abi.enter(0x080648A8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            pushRegs(&.{ 4, 14 });
            if (!abi.call(low_peel_17.func_080651AC, 0x080648AF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080648E0);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x080648E4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.modUnsigned32Call(0x080648BF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.r[14] = 0x080648DB;
            rt.g_ret = 0; func_08065300();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080648DB)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080648E8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[14] = 0x080648D1;
            rt.g_ret = 0; state.func_0801BFD0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080648D1)) return;
            continue :blk 7;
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
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 3;
        },
        8 => {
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
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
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
            continue :blk 9;
        },
        12 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 16;
        },
        14 => {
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
            continue :blk 15;
        },
        15 => {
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
            continue :blk 17;
        },
        16 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806490C() callconv(.c) void {
    if (!abi.enter(0x0806490C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x08064970);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(co.isCoPowerReady, 0x08064917)) return;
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
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(20);
            rt.r[2] = abi.read32(0x08064974);
            rt.r[0] = abi.read32(0x08064978);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[3] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x14, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.r[14] = 0x08064945;
            rt.g_ret = 0; tail_low.func_0807B44C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x08064945)) return;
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
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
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
            rt.r[0] = abi.read32(0x0806497C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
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
            abi.fetches(8);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[14] = 0x08064963;
            rt.g_ret = 0; turn.func_08034988();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x08064963)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.r[14] = 0x08064969;
            rt.g_ret = 0; unit.func_0801C120();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x08064969)) return;
            continue :blk 2;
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
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08064980() callconv(.c) void {
    if (!abi.enter(0x08064980)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0806499C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x14, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.r[14] = 0x080649A5;
            rt.g_ret = 0; low_peel_16.func_080605AC();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080649A5)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(3);
            continue :blk 1;
        },
        6 => {
            abi.fetches(4);
            rt.r[14] = 0x080649AB;
            rt.g_ret = 0; low_peel_12.func_08060670();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080649AB)) return;
            continue :blk 1;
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
            abi.fetches(3);
            continue :blk 1;
        },
        9 => {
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
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 10;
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

pub fn func_08064C58() callconv(.c) void {
    if (!abi.enter(0x08064C58)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08064C74);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x14, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.r[14] = 0x08064C7D;
            rt.g_ret = 0; low_peel_12.func_08060708();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08064C7D)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(3);
            continue :blk 1;
        },
        6 => {
            abi.fetches(4);
            rt.r[14] = 0x08064C83;
            rt.g_ret = 0; low_peel_9.func_080607C4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08064C83)) return;
            continue :blk 1;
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
            abi.fetches(3);
            continue :blk 1;
        },
        9 => {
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
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 10;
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

pub fn func_08065034() callconv(.c) void {
    if (!abi.enter(0x08065034)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0xC;
            if (!abi.call(func_08064820, 0x0806503D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x080650A4);
            rt.r[0] = abi.read32(0x080650A8);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.r[1] = abi.read8(rt.r[2] +% 0x3);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x78);
            if (!tail_low.callViaR4Call(0x08065055)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x79);
            if (!abi.call(pathfinding.expandReachableFrontier, 0x0806505B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = rt.r[13] +% 0x4;
            if (!abi.call(ai.findBestResupplyTargetUnit, 0x08065061)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(24);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            rt.r[0] = abi.read32(0x080650AC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(0x080650B0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[2] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[1] << 16);
            rt.r[1] = abi.read32(0x080650B4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[0] = rt.r[13] +% 0x8;
            rt.r[14] = 0x0806509B;
            rt.g_ret = 0; low_peel_18.func_08060078();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806509B)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.r[14] = 0x0806506F;
            rt.g_ret = 0; low_peel_17.func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x0806506F)) return;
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
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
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
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 10;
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

pub fn func_080650B8() callconv(.c) void {
    if (!abi.enter(0x080650B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[0] = abi.read32(0x080650D0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(low_peel_10.func_0801D968, 0x080650CB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080651A8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[1] +%= rt.r[8];
            rt.r[9] = rt.r[1];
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
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x08065194);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            rt.r[8] = rt.r[9];
            continue :blk 2;
        },
        8 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.r[3] = abi.read32(0x08065198);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.r[2] = abi.read32(0x080651A8);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            continue :blk 5;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.r[1] = abi.read32(0x0806519C);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.canActiveUnitCaptureTile, 0x0806512F)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x080651A0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x080651A4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(11);
            rt.r[1] = abi.read8(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 25);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 25);
            rt.r[0] = abi.read8(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x78, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x9);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(low_peel_17.func_080644D8, 0x0806516F)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_08065300() callconv(.c) void {
    if (!abi.enter(0x08065300)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            rt.r[13] -%= 0x4;
            if (!abi.call(low_peel_17.func_08068E78, 0x08065309)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(low_peel_12.func_0805F71C, 0x0806530D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(ai.collectAiAttackCandidates, 0x08065311)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(4);
            rt.r[14] = 0x08065319;
            rt.g_ret = 0; ai.selectBestAiAttackCandidate();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08065319)) return;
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
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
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
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[3], 0x6);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[14] = 0x08065333;
            rt.g_ret = 0; low_peel_17.func_080644D8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x08065333)) return;
            continue :blk 4;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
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

pub fn func_08065338() callconv(.c) void {
    if (!abi.enter(0x08065338)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x080653E0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x080653E4);
            rt.r[7] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[9] = rt.r[1];
            rt.r[2] = abi.read32(0x080653E8);
            rt.r[10] = rt.r[2];
            rt.r[5] = rt.r[13] +% 0x4;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080653EC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x080653F0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x0806536B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x080653F4);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.r[1] = abi.read8(rt.r[2] +% 0x3);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.r[3] = abi.read32(0x080653F8);
            rt.r[4] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x78);
            if (!tail_low.callViaR4Call(0x08065383)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(ai.collectReachableFriendlyRepairFacilities, 0x08065389)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x080653FC);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[13] +% 0x4;
            if (!abi.call(ai.popLowestScoreTileIntoOut, 0x0806539D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[2] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[10], true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x080653E0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[3] = rt.r[8];
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(0x08065400);
            rt.r[0] = abi.read16(rt.r[5] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            rt.r[2] = abi.read32(0x080653F4);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            if (!abi.call(ai.getUnitEffectiveMoveRange, 0x080653C7)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.setRegNz(&rt.r[2], 0x2);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(low_peel_17.func_080644D8, 0x080653DD)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            rt.r[0] = rt.r[13] +% 0x4;
            if (!abi.call(low_peel_18.func_08060078, 0x0806540B)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08065434);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[9] +%= rt.r[3];
            rt.r[0] = rt.r[9];
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08065434);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[8];
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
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

pub fn func_08065438() callconv(.c) void {
    if (!abi.enter(0x08065438)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x080654A8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x080654AC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(low_peel_10.func_0801D968, 0x08065453)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x79);
            if (!abi.call(pathfinding.expandReachableFrontier, 0x08065459)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            if (!abi.call(ai.collectReachableSupplyUnits, 0x0806545F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080654B0);
            rt.r[10] = rt.r[0];
            rt.r[7] = rt.r[13] +% 0x4;
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[9] = rt.r[1];
            continue :blk 4;
        },
        4 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x080654B4);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = rt.r[8];
            rt.r[1] = rt.r[13] +% 0x4;
            if (!abi.call(ai.popLowestScoreTileIntoOut, 0x0806547D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[10], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x080654B8);
            rt.r[0] = abi.read32(0x080654AC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.r[1] = abi.read8(rt.r[2] +% 0x3);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x78);
            if (!tail_low.callViaR4Call(0x0806549B)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x0806557C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read16(rt.r[7] +% 0x2);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.r[5] = abi.read32(0x08065580);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read16(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x12, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080654A8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            if (!abi.call(ai.collectReachableFriendlyRepairOrCarrierTiles, 0x080654A5)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(0x08065584);
            rt.r[5] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x08065588);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            rt.r[6] = abi.read32(0x0806558C);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            if (!abi.call(ai.getUnitEffectiveMoveRange, 0x080654FF)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(5);
            rt.r[0] = rt.r[13] +% 0x4;
            if (!abi.call(low_peel_18.func_08060078, 0x0806555D)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(3);
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[9] +%= rt.r[0];
            rt.r[1] = rt.r[9];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x16, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 17;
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
            abi.fetches(3);
            continue :blk 4;
        },
        17 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x13, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 10;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(34);
            rt.r[2] = abi.read8(rt.r[5] +% 0x9);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 6);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[5] +% 0x9, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x39);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x8);
            rt.cpuSub(&rt.r[5], 0, rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[3]));
            abi.setRegNz(&rt.r[5], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[7] +% rt.r[5]));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x6);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(low_peel_17.func_080644D8, 0x08065557)) return;
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn func_08065590() callconv(.c) void {
    if (!abi.enter(0x08065590)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x080655F4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[0] = abi.read32(0x080655F8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x080655FC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x080655AB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08065600);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF8);
            rt.r[2] = abi.read8(rt.r[1] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[1] +% 0x9);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 29);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 29);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08065604);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[14] = 0x080655D9;
            rt.g_ret = 0; low_peel_17.func_08065608();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080655D9)) return;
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
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 29);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 27);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[0] +%= rt.r[13];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[14] = 0x080655EB;
            rt.g_ret = 0; tail_low.func_0807B44C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080655EB)) return;
            continue :blk 2;
        },
        8 => {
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
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 9;
        },
        12 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 16;
        },
        14 => {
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
            continue :blk 15;
        },
        15 => {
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
            continue :blk 17;
        },
        16 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08065870() callconv(.c) void {
    if (!abi.enter(0x08065870)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0xC;
            rt.r[7] = abi.read32(0x080658C8);
            rt.r[6] = abi.read32(0x080658CC);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x20, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[14] = 0x08065895;
            rt.g_ret = 0; ai.initAiAttackRangeCap();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x08065895)) return;
            continue :blk 4;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x11);
            continue :blk 1;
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
            abi.fetches(14);
            rt.r[4] = abi.read32(0x080658D0);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            rt.r[2] = rt.r[13] +% 0x4;
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.r[14] = 0x080658AD;
            rt.g_ret = 0; tail_low.func_0807B45C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080658AD)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            rt.r[14] = 0x080658B1;
            rt.g_ret = 0; ai.expandReachabilityByActiveUnitRange();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080658B1)) return;
            continue :blk 12;
        },
        8 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 9;
        },
        9 => {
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
        10 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 15;
        },
        12 => {
            abi.fetches(6);
            rt.r[4] = rt.r[13] +% 0x8;
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[14] = 0x080658B9;
            rt.g_ret = 0; ai.findNearestEnemyHqTile();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080658B9)) return;
            continue :blk 16;
        },
        13 => {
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
            continue :blk 14;
        },
        14 => {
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
            continue :blk 17;
        },
        15 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 17;
        },
        16 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        18 => {
            abi.fetches(4);
            rt.r[14] = 0x080658C5;
            rt.g_ret = 0; low_peel_17.func_0806606C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080658C5)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x20, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(3);
            continue :blk 23;
        },
        21 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[14] = 0x080658ED;
            rt.g_ret = 0; low_peel_16.func_0805FF6C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080658ED)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[14] = 0x080658F5;
            rt.g_ret = 0; low_peel_18.func_08060078();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080658F5)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            rt.r[14] = 0x080658F9;
            rt.g_ret = 0; low_peel_17.func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080658F9)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(3);
            continue :blk 23;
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

pub fn func_08065A90() callconv(.c) void {
    if (!abi.enter(0x08065A90)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x08065AC8);
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(ai.collectReachableCapturableProperties, 0x08065A9F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x08065ACC);
            rt.r[0] = abi.read32(0x08065AD0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            rt.r[14] = 0x08065ADF;
            rt.g_ret = 0; ai.countActiveArmyUnitsByClass();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08065ADF)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[14] = 0x08065ABB;
            rt.g_ret = 0; ai.countActiveArmyUnitsByClass();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08065ABB)) return;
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
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08065B24);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0xC);
            abi.setRegNz(&rt.r[5], 0x2);
            continue :blk 9;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08065AD4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0xC);
            abi.setRegNz(&rt.r[5], 0x1);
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
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08065B28);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[4] = abi.read32(0x08065B2C);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = rt.r[13] +% 0x4;
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            rt.r[14] = 0x08065B05;
            rt.g_ret = 0; ai.assignAiZoneTargetFromNodeList();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08065B05)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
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
            abi.fetches(6);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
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
            continue :blk 20;
        },
        17 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 20;
        },
        18 => {
            abi.fetches(4);
            rt.r[14] = 0x08065B11;
            rt.g_ret = 0; low_peel_17.func_0806606C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08065B11)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[14] = 0x08065B17;
            rt.g_ret = 0; low_peel_18.func_08060078();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08065B17)) return;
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
            rt.r[14] = 0x08065B1B;
            rt.g_ret = 0; low_peel_17.func_08066248();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08065B1B)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08065B30() callconv(.c) void {
    if (!abi.enter(0x08065B30)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0xC;
            rt.r[0] = abi.read32(0x08065B84);
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[13] +% 0x4;
            if (!abi.call(ai.initAiAttackRangeCap, 0x08065B3F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08065B88);
            rt.r[0] = abi.read32(0x08065B8C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.r[1] = abi.read8(rt.r[2] +% 0x3);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.r[3] = rt.r[13] +% 0x4;
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[4] = abi.read32(rt.r[5] +% 0x0);
            if (!tail_low.callViaR4Call(0x08065B59)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(ai.expandReachabilityByActiveUnitRange, 0x08065B5D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_18.func_08060A90, 0x08065B63)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x08065B90);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[5] = abi.read32(0x08065B94);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[5]);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[4] = rt.r[13] +% 0x8;
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(ai.popLowestScoreTileIntoOut, 0x08065B79)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x08065BEC);
            rt.r[0] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x79, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(low_peel_17.func_0806606C, 0x08065B83)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_18.func_08060078, 0x08065BB7)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08065BF0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08065BF4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x08065BC3)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            continue :blk 9;
        },
        11 => {
            abi.fetches(13);
            rt.r[3] = abi.read32(0x08065BF8);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[5] = rt.r[13] +% 0x8;
            rt.r[1] = abi.read16(rt.r[5] +% 0x2);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[4] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x10);
            abi.setRegNz(&rt.r[3], 0x78);
            if (!tail_low.callViaR4Call(0x08065BD9)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_18.func_080602D8, 0x08065BDF)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(low_peel_17.func_08066248, 0x08065BE3)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08066040() callconv(.c) void {
    if (!abi.enter(0x08066040)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[2] = abi.read32(0x08066064);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0xB);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08066068);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0xB);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[14] = 0x08066061;
            rt.g_ret = 0; tail_low.func_0807B44C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x08066061)) return;
            continue :blk 4;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0xB, @truncate(rt.r[0]));
            continue :blk 1;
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
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 3; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 8;
        },
        8 => {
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
        9 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 13;
        },
        11 => {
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
            continue :blk 12;
        },
        12 => {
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
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_080665B8() callconv(.c) void {
    if (!abi.enter(0x080665B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x8;
            rt.r[1] = abi.read32(0x0806664C);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[4] = abi.read32(0x08066650);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[5] = abi.read32(0x08066654);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            if (!abi.call(low_peel_10.func_0801D968, 0x080665D1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 26);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 29);
            rt.r[6] = rt.r[13] +% 0x4;
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_17.func_08066664, 0x080665E1)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(47);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x39);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x08066658);
            rt.r[0] = abi.read32(0x0806665C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[6] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x08066660);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x12, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x9);
            abi.setRegNz(&rt.r[1], rt.r[3] >> 6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 6);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[0]));
            rt.r[0] = rt.r[13] +% 0x4;
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[4], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[4]));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x6);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[14] = 0x08066643;
            rt.g_ret = 0; low_peel_17.func_080644D8();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x08066643)) return;
            continue :blk 3;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 9;
        },
        9 => {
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
            continue :blk 7;
        },
        10 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 14;
        },
        12 => {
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
            continue :blk 13;
        },
        13 => {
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
            continue :blk 15;
        },
        14 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_080667A4() callconv(.c) void {
    if (!abi.enter(0x080667A4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            abi.pushLr();
            rt.r[1] = abi.read32(0x080667C4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x080667C8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x080667CC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080667EC => continue :blk 3,
                0x080667F2 => continue :blk 4,
                0x080667F8 => continue :blk 5,
                0x080667FE => continue :blk 6,
                0x08066804 => continue :blk 7,
                0x0806680A => continue :blk 8,
                0x08066810 => continue :blk 9,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        3 => {
            abi.fetches(4);
            rt.r[14] = 0x080667F1;
            rt.g_ret = 0; low_peel_17.func_08066818();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x080667F1)) return;
            continue :blk 11;
        },
        4 => {
            abi.fetches(4);
            rt.r[14] = 0x080667F7;
            rt.g_ret = 0; battle.func_08066964();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x080667F7)) return;
            continue :blk 12;
        },
        5 => {
            abi.fetches(4);
            rt.r[14] = 0x080667FD;
            rt.g_ret = 0; low_peel_17.func_080669A0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x080667FD)) return;
            continue :blk 13;
        },
        6 => {
            abi.fetches(4);
            rt.r[14] = 0x08066803;
            rt.g_ret = 0; battle.func_08066C88();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08066803)) return;
            continue :blk 14;
        },
        7 => {
            abi.fetches(4);
            rt.r[14] = 0x08066809;
            rt.g_ret = 0; low_peel_9.func_08066C28();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08066809)) return;
            continue :blk 15;
        },
        8 => {
            abi.fetches(4);
            rt.r[14] = 0x0806680F;
            rt.g_ret = 0; func_08066D00();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806680F)) return;
            continue :blk 16;
        },
        9 => {
            abi.fetches(4);
            rt.r[14] = 0x08066815;
            rt.g_ret = 0; low_peel_2.func_08066D4C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x08066815)) return;
            continue :blk 1;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        11 => {
            abi.fetches(3);
            continue :blk 1;
        },
        12 => {
            abi.fetches(3);
            continue :blk 1;
        },
        13 => {
            abi.fetches(3);
            continue :blk 1;
        },
        14 => {
            abi.fetches(3);
            continue :blk 1;
        },
        15 => {
            abi.fetches(3);
            continue :blk 1;
        },
        16 => {
            abi.fetches(3);
            continue :blk 1;
        },
        17 => {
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
        18 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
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
            continue :blk 18;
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

pub fn func_08066BB4() callconv(.c) void {
    if (!abi.enter(0x08066BB4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(27);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x08066BFC);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08066C00);
            rt.r[0] = abi.read32(0x08066C04);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read8(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[5] = abi.read32(0x08066C08);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(0x08066C0C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08066C24);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[14] = 0x08066BEF;
            rt.g_ret = 0; low_peel_15.func_0802928C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x08066BEF)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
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
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08066C10);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08066C14);
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 3;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 4; }
            if (!rt.recompCalled(0x080643E1)) return;
            continue :blk 9;
        },
        9 => {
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
        10 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08064444);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 14;
        },
        12 => {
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
            continue :blk 13;
        },
        13 => {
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
            continue :blk 15;
        },
        14 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08066D00() callconv(.c) void {
    if (!abi.enter(0x08066D00)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x08066D3C);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[5] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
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
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08066D40);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.r[14] = 0x08066D1B;
            rt.g_ret = 0; low_peel_4.func_08036844();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x08066D1B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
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
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.r[14] = 0x08066D27;
            rt.g_ret = 0; low_peel_4.func_08036844();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x08066D27)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.r[14] = 0x08066D2B;
            rt.g_ret = 0; low_peel_7.func_08026060();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 5; }
            if (!rt.recompCalled(0x08066D2B)) return;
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
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08066D44);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08066D48);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            continue :blk 1;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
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

pub fn func_08066EC8() callconv(.c) void {
    if (!abi.enter(0x08066EC8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.r[13];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(ai.addAiDayAggressionBonus, 0x08066ED7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(ai.buildAiProductionFacilityQueue, 0x08066EDB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x15);
            if (!abi.call(ai.countEnemyUnitsByType, 0x08066EE3)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08066F08);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08066F0C);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(3);
            rt.r[5] = rt.r[13];
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.r[14] = 0x08066EF5;
            rt.g_ret = 0; low_peel_17.func_08066F10();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x08066EF5)) return;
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
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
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
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 10;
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

pub fn func_080680D0() callconv(.c) void {
    if (!abi.enter(0x080680D0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], 0xFE);
            rt.r[0] = abi.read32(0x08068144);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[6] = abi.read32(0x08068148);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.r[9] = rt.r[6];
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08068144);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806814C);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x08068150);
            rt.r[12] = rt.r[1];
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 5;
        },
        3 => {
            abi.fetches(11);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFE);
            abi.write8(rt.r[1] +% 0x3, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[7] = abi.read8(rt.r[2] +% 0x3);
            rt.cpuSub(null, rt.r[7], rt.r[5], true);
            if (rt.CPU_C) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        7 => {
            abi.fetches(9);
            rt.r[7] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[7] +% 0x6);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[7] = abi.read8(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x1);
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            rt.r[5] = abi.read8(rt.r[2] +% 0x3);
            rt.r[10] = rt.r[4];
            continue :blk 8;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08068144);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_0806818C() callconv(.c) void {
    if (!abi.enter(0x0806818C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x080681F8);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!abi.call(low_peel_6.func_0800FB58, 0x0806819F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080681FC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x30);
            if (!abi.call(low_peel_6.func_0800FB58, 0x080681AB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08068200);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!abi.call(low_peel_6.func_0800FB58, 0x080681B9)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read8(rt.r[0] +% 0xB);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!abi.call(low_peel_6.func_0800FB58, 0x080681C5)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x17, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08068208);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x58);
            rt.r[14] = 0x080681F1;
            rt.g_ret = 0; low_peel_6.func_0800FB58();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080681F1)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08068204);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[4] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0xB);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x48);
            rt.r[14] = 0x080681E5;
            rt.g_ret = 0; low_peel_6.func_0800FB58();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080681E5)) return;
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
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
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
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 7; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 10;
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

pub fn func_080683B0() callconv(.c) void {
    if (!abi.enter(0x080683B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(75);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6 });
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 4);
            rt.r[1] = abi.read32(0x080684B8);
            rt.r[8] = rt.r[1];
            rt.r[4] +%= rt.r[8];
            rt.r[6] = abi.read32(0x080684BC);
            rt.r[1] = abi.read32(0x080684C0);
            rt.r[5] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[3], rt.r[3] *% rt.r[1]);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[3] = abi.read8(rt.r[3] +% 0x1D);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            rt.r[2] +%= rt.r[8];
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x2);
            abi.write8(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x3);
            abi.write8(rt.r[0] +% 0x3, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            abi.write8(rt.r[0] +% 0x4, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x5);
            abi.write8(rt.r[0] +% 0x5, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x6);
            abi.write8(rt.r[0] +% 0x6, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x7);
            abi.write8(rt.r[0] +% 0x7, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x8);
            abi.write8(rt.r[0] +% 0x8, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x9);
            abi.write8(rt.r[0] +% 0x9, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0xA);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0xB);
            abi.write8(rt.r[0] +% 0xB, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0xC);
            abi.write8(rt.r[0] +% 0xC, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0xD);
            abi.write8(rt.r[0] +% 0xD, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0xE);
            abi.write8(rt.r[0] +% 0xE, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0xF);
            abi.write8(rt.r[0] +% 0xF, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x10, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x10, true);
            abi.setRegNz(&rt.r[3], 0x17);
            continue :blk 1;
        },
        1 => {
            abi.fetches(56);
            rt.r[5] = abi.read8(rt.r[4] +% 0x0);
            rt.r[6] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[5] = abi.read8(rt.r[4] +% 0x1);
            rt.r[6] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[5] = abi.read8(rt.r[4] +% 0x2);
            rt.r[6] = abi.read8(rt.r[2] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[5] = abi.read8(rt.r[4] +% 0x3);
            rt.r[6] = abi.read8(rt.r[2] +% 0x3);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.write8(rt.r[1] +% 0x3, @truncate(rt.r[0]));
            rt.r[5] = abi.read8(rt.r[4] +% 0x4);
            rt.r[6] = abi.read8(rt.r[2] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.write8(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            rt.r[5] = abi.read8(rt.r[4] +% 0x5);
            rt.r[6] = abi.read8(rt.r[2] +% 0x5);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[0]));
            rt.r[5] = abi.read8(rt.r[4] +% 0x6);
            rt.r[6] = abi.read8(rt.r[2] +% 0x6);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.write8(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.r[5] = abi.read8(rt.r[4] +% 0x7);
            rt.r[6] = abi.read8(rt.r[2] +% 0x7);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            rt.r[5] = abi.read8(rt.r[4] +% 0x8);
            rt.r[6] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.write8(rt.r[1] +% 0x8, @truncate(rt.r[0]));
            rt.r[5] = abi.read8(rt.r[4] +% 0x9);
            rt.r[6] = abi.read8(rt.r[2] +% 0x9);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            rt.r[5] = abi.read8(rt.r[4] +% 0xA);
            rt.r[6] = abi.read8(rt.r[2] +% 0xA);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.write8(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            rt.r[5] = abi.read8(rt.r[4] +% 0xB);
            rt.r[6] = abi.read8(rt.r[2] +% 0xB);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.write8(rt.r[1] +% 0xB, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xC, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806877C() callconv(.c) void {
    if (!abi.enter(0x0806877C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[4] = abi.read32(0x08068818);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[7] = abi.read32(0x0806881C);
            rt.r[6] = abi.read32(0x08068820);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x68);
            rt.r[2] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[2] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(low_peel_2.func_08068824, 0x080687A7)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[14] = 0x080687C9;
            rt.g_ret = 0; low_peel_2.func_08068824();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080687C9)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[2] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x0, rt.r[1]);
            continue :blk 1;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x0, rt.r[1]);
            continue :blk 4;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[14] = 0x080687EB;
            rt.g_ret = 0; low_peel_2.func_08068824();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080687EB)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[7] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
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
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x0, rt.r[1]);
            continue :blk 9;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[14] = 0x0806880D;
            rt.g_ret = 0; low_peel_2.func_08068824();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806880D)) return;
            continue :blk 19;
        },
        14 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        15 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 11;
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
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x0, rt.r[1]);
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

pub fn func_08068910() callconv(.c) void {
    if (!abi.enter(0x08068910)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0xC;
            rt.r[1] = rt.r[13];
            rt.r[0] = abi.read32(0x08068994);
            ldmRegs(0, &.{ 2, 3, 4 });
            stmRegs(1, &.{ 2, 3, 4 });
            rt.r[0] = abi.read32(0x08068998);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0806899C);
            rt.r[8] = rt.r[0];
            rt.r[7] = abi.read32(0x080689A0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[5], rt.r[0] << 2);
            rt.r[6] = abi.read32(0x080689A4);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(15);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[7] +% 0x0, rt.r[1]);
            rt.r[1] = abi.read8(rt.r[2] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[1] << 29);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 29);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0xC, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(0x08068998);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x8);
            rt.cpuSub(&rt.r[3], 0, rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[0]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[2] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[1] << 29);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 27);
            rt.r[0] +%= rt.r[13];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(tail_low.func_0807B450, 0x0806897B)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_080689A8() callconv(.c) void {
    if (!abi.enter(0x080689A8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[1] = abi.read32(0x08068A3C);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x5);
            if (!abi.call(low_peel_5.func_0807A8A0, 0x080689BF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x08068A40);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x08068A44);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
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
        3 => {
            abi.fetches(5);
            rt.r[9] = rt.r[0];
            rt.r[4] = abi.read32(0x08068A48);
            rt.r[10] = rt.r[4];
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x1, true);
            rt.r[0] = rt.r[9];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            rt.r[6] = abi.read32(0x08068A40);
            rt.r[12] = rt.r[10];
            rt.r[4] = abi.read32(0x08068A44);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[4] = abi.read32(0x08068A4C);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(0x08068A50);
            rt.cpuAdd(&rt.r[4], rt.r[2], rt.r[0], true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        7 => {
            abi.fetches(21);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            rt.r[0] +%= rt.r[13];
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn func_08068D44() callconv(.c) void {
    if (!abi.enter(0x08068D44)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[2] = abi.read32(0x08068DBC);
            rt.r[0] = abi.read32(0x08068DC0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x29, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2A, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08068DC4);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08068DC8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08068DCC);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(12);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x2);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[5], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x8, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[7] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[4], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08068DCC);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_08068DD0() callconv(.c) void {
    if (!abi.enter(0x08068DD0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[8] = rt.r[0];
            rt.r[9] = rt.r[1];
            rt.r[5] = abi.read32(0x08068E1C);
            rt.r[0] = abi.read32(0x08068E20);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(0x08068E64);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[12] = rt.r[5];
            rt.r[10] = rt.r[1];
            rt.r[6] = abi.read32(0x08068E24);
            continue :blk 5;
        },
        3 => {
            abi.fetches(11);
            abi.write16(rt.r[4] +% 0x2, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            rt.r[2] = rt.r[9];
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 6;
        },
        5 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[7] = abi.read8(rt.r[3] +% 0x1);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[7] = abi.read32(0x08068E28);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[7] = abi.read32(0x08068E2C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = rt.r[12];
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            rt.r[2] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4, true);
            abi.setRegNz(&rt.r[7], 0x2);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[7]));
            rt.cpuSub(null, rt.r[0], rt.r[10], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        10 => {
            abi.fetches(4);
            rt.r[5] = abi.read16(rt.r[3] +% 0x2);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_08069FB4() callconv(.c) void {
    if (!abi.enter(0x08069FB4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.r[0] = abi.read8(rt.r[5] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(hw.func_08069B1C, 0x08069FF5)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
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
            abi.fetches(12);
            abi.write32(rt.r[5] +% 0x20, rt.r[6]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xF, true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xF0, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(0x08069FF8);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 1;
        },
        7 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[7] << 24);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 19);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0806A01C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0806A044 => continue :blk 10,
                0x0806A04E => continue :blk 11,
                0x0806A054 => continue :blk 12,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        9 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            abi.setRegNz(&rt.r[2], 0x7F);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[5] +% 0x1C, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xD0);
            abi.write8(rt.r[5] +% 0x18, @truncate(rt.r[0]));
            continue :blk 13;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], rt.r[3] << 3);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 24));
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 14;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x38);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            continue :blk 14;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], rt.r[3] << 3);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 24));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[0]);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0806A7EC() callconv(.c) void {
    if (!abi.enter(0x0806A7EC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x0806A85C);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x24);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.r[2] = abi.read32(rt.r[5] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x0806A819)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7D, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.r[2] = abi.read32(0x0806A860);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806A835)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x28);
            if (!abi.call(low_peel_9.func_0806A218, 0x0806A847)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x42, true);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.r[14] = 0x0806A871;
            rt.g_ret = 0; low_peel_1.func_08011824();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806A871)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x12, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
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
            rt.r[0] = abi.read32(0x0806A88C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[14] = 0x0806A887;
            rt.g_ret = 0; low_peel_1.func_08013BD0();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806A887)) return;
            continue :blk 8;
        },
        11 => {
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
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 12;
        },
        15 => {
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
        16 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 19;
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
            continue :blk 20;
        },
        19 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 20;
        },
        20 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806ABA8() callconv(.c) void {
    if (!abi.enter(0x0806ABA8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806AC38);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!proc.spawnProcCall(0x0806ABBD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 4));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!math.cosDegCall(0x0806ABD3)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0806AC3C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x28, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!math.sinDegCall(0x0806ABF3)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0806AC3C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.write32(rt.r[5] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modSigned32Call(0x0806AC11)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[0], 0x2D);
            rt.r[8] +%= rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806AC40);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!proc.spawnProcCall(0x0806AC2F)) return;
            continue :blk 13;
        },
        13 => {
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

pub fn func_0806AC44() callconv(.c) void {
    if (!abi.enter(0x0806AC44)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[2] = abi.read32(0x0806AC8C);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.r[5] = abi.read32(0x0806AC90);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!proc.allocProcSlotCall(0x0806AC57)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806AC94);
            if (!proc.allocProcSlotCall(0x0806AC69)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806AC98);
            rt.r[14] = 0x0806AC77;
            rt.g_ret = 0; low_peel_6.func_0801329C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AC77)) return;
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
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[14] = 0x0806AC7D;
            rt.g_ret = 0; low_peel_6.func_0801329C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AC7D)) return;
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
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[14] = 0x0806AC85;
            rt.g_ret = 0; low_peel_6.func_0801320C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806AC85)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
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
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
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
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806B0AC() callconv(.c) void {
    if (!abi.enter(0x0806B0AC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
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
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        3 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            rt.r[2] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x48, true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[4] = abi.read16(rt.r[4] +% 0x1C);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            if (!abi.call(low_peel_17.func_0806A988, 0x0806B10B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0xA, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0806B114);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            rt.r[2] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x48, true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[4] = abi.read16(rt.r[4] +% 0x1C);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[14] = 0x0806B10B;
            rt.g_ret = 0; low_peel_17.func_0806A988();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x0806B10B)) return;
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
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4 });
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
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 10; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 13;
        },
        16 => {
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
        17 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 20;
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
            continue :blk 21;
        },
        20 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        21 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806B13C() callconv(.c) void {
    if (!abi.enter(0x0806B13C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0806B15C);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x44, true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806B175)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806B160);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806B159)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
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
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806B189)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            if (!math.divSigned32Call(0x0806B199)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806B1A3)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806B1B5)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            if (!math.divSigned32Call(0x0806B1C3)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0806B1D5)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[6] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x78, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[6] +% 0x28);
            rt.r[2] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x58, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0806B210);
            rt.r[6] = abi.read16(rt.r[6] +% 0x1C);
            abi.setRegNz(&rt.r[3], rt.r[6] << 18);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!hw.drawDispatchCall(0x0806B1F5)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806B214);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806B205)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_0806B2EC() callconv(.c) void {
    if (!abi.enter(0x0806B2EC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x10;
            rt.r[5] = abi.read32(0x0806B398);
            rt.r[4] = abi.read32(0x0806B39C);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.r[1] = rt.r[13];
            if (!abi.call(low_peel_9.func_0806B048, 0x0806B311)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0xC);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3, true);
            rt.r[2] = rt.r[13] +% 0x4;
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x5, true);
            if (!abi.call(low_peel_9.func_0806B048, 0x0806B32D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(16);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x14);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6, true);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x7, true);
            rt.r[3] = rt.r[13] +% 0x8;
            if (!abi.call(low_peel_9.func_0806B048, 0x0806B349)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(17);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1C);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x9, true);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xA, true);
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xB, true);
            if (!abi.call(low_peel_9.func_0806B048, 0x0806B367)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(16);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x24);
            rt.r[1] = rt.r[13] +% 0xC;
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xD, true);
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xE, true);
            if (!abi.call(low_peel_9.func_0806B048, 0x0806B383)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = rt.r[13];
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0806B3A4);
            continue :blk 11;
        },
        9 => {
            abi.fetches(3);
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0806B400);
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0806B3B1)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xE, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(34);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0806B404);
            abi.setRegNz(&rt.r[2], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.write32(rt.r[3] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.write32(rt.r[3] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.write32(rt.r[3] +% 0x2C, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            abi.write16(rt.r[3] +% 0x1C, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[1] = rt.sext8(abi.read8(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0806B408);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            continue :blk 12;
        },
        14 => {
            abi.fetches(6);
            rt.r[13] +%= 0x10;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806BC6C() callconv(.c) void {
    if (!abi.enter(0x0806BC6C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x7E);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x7F);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(sound.func_0803D880, 0x0806BCA1)) return;
            continue :blk 4;
        },
        7 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x0806BCD8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], 0x30);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0806BCDC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 11;
        },
        10 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0806BD14);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(14);
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[1] = abi.read32(0x0806BD18);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806BE2C() callconv(.c) void {
    if (!abi.enter(0x0806BE2C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(rt.r[4] +% 0x34);
            rt.r[0] = abi.read32(rt.r[4] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x34, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x30);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x30, rt.r[0]);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(7);
            abi.write32(rt.r[4] +% 0x30, rt.r[2]);
            rt.cpuSub(&rt.r[0], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.divSigned32Call(0x0806BE6D)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x30);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            continue :blk 4;
        },
        7 => {
            abi.fetches(8);
            abi.write32(rt.r[4] +% 0x34, rt.r[0]);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x48, true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x79);
            rt.r[14] = 0x0806BE7F;
            rt.g_ret = 0; sound.func_0803D880();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806BE7F)) return;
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        11 => {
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
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806443C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x13);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x30);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            continue :blk 18;
        },
        14 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x080643F5)) return;
            continue :blk 12;
        },
        16 => {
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
        17 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 21;
        },
        18 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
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

pub fn func_0806C21C() callconv(.c) void {
    if (!abi.enter(0x0806C21C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 14 });
            rt.r[1] = abi.read32(0x0806C250);
            rt.r[4] = abi.read32(0x0806C254);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(low_peel_9.func_0806A1C8, 0x0806C22B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[4] = abi.read8(rt.r[4] +% 0x1);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(low_peel_8.func_0803A664, 0x0806C235)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.r[14] = 0x0806C23D;
            rt.g_ret = 0; low_peel_9.func_0806B438();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806C23D)) return;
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
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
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
            rt.r[0] = abi.read32(0x0806C258);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[14] = 0x0806C249;
            rt.g_ret = 0; low_peel_6.func_0801320C();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 6; }
            if (!rt.recompCalled(0x0806C249)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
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
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08064474);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08064478);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 18;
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
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806C430() callconv(.c) void {
    if (!abi.enter(0x0806C430)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[4] = abi.read32(0x0806C45C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], 0x14);
            if (!bios.divSwiCall(0x0806C441)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x5F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x10);
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], 0x14);
            if (!bios.divSwiCall(0x0806C44F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.divSigned32Call(0x0806C457)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 4;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x3, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 2));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[14] = 0x0806C487;
            rt.g_ret = 0; battle.func_0806C3D4();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 11; }
            if (!rt.recompCalled(0x0806C487)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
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
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 11; }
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
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 11; }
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

pub fn func_0806C6D8() callconv(.c) void {
    if (!abi.enter(0x0806C6D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x0806C6E8);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0806C778);
            rt.r[3] = abi.read32(0x0806C77C);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 2;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0x66);
            if (!hw.drawDispatchCall(0x0806C6FF)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[13];
            if (!abi.call(low_peel_9.func_0806B048, 0x0806C70F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0806C780);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[0] << 18);
            rt.r[0] = abi.read32(0x0806C784);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x7E);
            rt.r[14] = 0x0806C72D;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806C72D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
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
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0806C780);
            rt.r[0] = rt.r[13];
            rt.r[3] = abi.read8(rt.r[0] +% 0x1);
            abi.setRegNz(&rt.r[3], rt.r[3] << 18);
            rt.r[0] = abi.read32(0x0806C784);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[1], 0x7E);
            rt.r[14] = 0x0806C74B;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806C74B)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x0806C780);
            rt.r[0] = rt.r[13];
            rt.r[3] = abi.read8(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[3], rt.r[3] << 18);
            rt.r[0] = abi.read32(0x0806C784);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], 0x1B);
            abi.setRegNz(&rt.r[1], 0x7E);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806C763;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806C763)) return;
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
            abi.fetches(8);
            rt.r[3] = abi.read32(0x0806C788);
            abi.setRegNz(&rt.r[0], 0x2A);
            abi.setRegNz(&rt.r[1], 0x7E);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.r[14] = 0x0806C76F;
            rt.g_ret = 0; hw.func_0801B888();
            if (((rt.g_ret ^ 0x080643CF) & ~@as(u32, 1)) == 0) { rt.g_ret = 0; continue :blk 9; }
            if (!rt.recompCalled(0x0806C76F)) return;
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.r[14] = 0x080643E1;
            rt.g_ret = 0; func_08065590();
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
            continue :blk 13;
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
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5 });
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

pub fn func_0806CF9C() callconv(.c) void {
    if (!abi.enter(0x0806CF9C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x30;
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[5] = rt.r[13];
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(166);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x4);
            rt.r[1] = abi.read32(rt.r[4] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x18);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x10);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0x4, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x20);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0xC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x10);
            rt.r[1] = abi.read32(rt.r[4] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x14);
            rt.r[1] = abi.read32(rt.r[4] +% 0x18);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0xC, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0xC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x10);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x14);
            rt.r[1] = abi.read32(rt.r[4] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0x10, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0xC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x14);
            rt.r[1] = abi.read32(rt.r[4] +% 0x20);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0x14, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x18);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x1C);
            rt.r[1] = abi.read32(rt.r[4] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x20);
            rt.r[1] = abi.read32(rt.r[4] +% 0x18);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0x18, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x18);
            rt.r[0] = abi.read32(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x1C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x10);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x20);
            rt.r[1] = abi.read32(rt.r[4] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0x1C, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x18);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x1C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x20);
            rt.r[1] = abi.read32(rt.r[4] +% 0x20);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0xC);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x18);
            rt.r[1] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            rt.r[1] = abi.read32(rt.r[3] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x4);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x1C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            rt.r[1] = abi.read32(rt.r[3] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[5] +% 0x28, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[3] +% 0x8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[2] = abi.read32(rt.r[3] +% 0x14);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x20);
            rt.r[1] = abi.read32(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            rt.r[1] = abi.read32(rt.r[3] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[5] +% 0x2C, rt.r[0]);
            rt.cpuSub(null, rt.r[5], rt.r[13], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_2.func_0806D12C, 0x0806D105)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[13] +%= 0x30;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806D2A0() callconv(.c) void {
    if (!abi.enter(0x0806D2A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(46);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            rt.r[4] = abi.read32(rt.r[13] +% 0x34);
            rt.r[5] = abi.read32(rt.r[13] +% 0x38);
            rt.r[6] = abi.read32(rt.r[13] +% 0x3C);
            rt.r[7] = abi.read32(rt.r[13] +% 0x40);
            rt.r[8] = rt.r[7];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[3]);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.write32(rt.r[13] +% 0x10, rt.r[4]);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 16);
            rt.r[10] = rt.r[5];
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[8] = rt.r[0];
            rt.r[4] = abi.read32(0x0806D37C);
            rt.r[7] = abi.read32(0x0806D380);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x0806D384);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[6], rt.r[6] >> 4);
            rt.r[9] = rt.r[6];
            rt.r[6] = rt.r[8];
            abi.setRegNz(&rt.r[6], rt.r[6] >> 4);
            rt.r[8] = rt.r[6];
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806D388);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x2);
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[6]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            stmRegs(3, &.{ 0 });
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x18, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x0806D384);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x2, true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x3);
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x5, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(35);
            rt.r[7] = rt.r[13];
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            rt.r[7] = rt.r[12];
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = rt.r[13];
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.write16(rt.r[7] +% 0x8, @truncate(rt.r[1]));
            rt.r[6] = rt.r[13];
            rt.r[6] = abi.read16(rt.r[6] +% 0x8);
            abi.write16(rt.r[7] +% 0x10, @truncate(rt.r[6]));
            rt.r[7] = rt.r[13];
            rt.r[0] = abi.read16(rt.r[7] +% 0xC);
            rt.r[7] = rt.r[12];
            abi.write16(rt.r[7] +% 0x18, @truncate(rt.r[0]));
            rt.r[1] = rt.r[13];
            rt.r[1] = abi.read16(rt.r[1] +% 0x10);
            abi.write16(rt.r[7] +% 0x20, @truncate(rt.r[1]));
            rt.r[6] = rt.r[10];
            abi.write16(rt.r[7] +% 0x28, @truncate(rt.r[6]));
            rt.r[7] = rt.r[9];
            rt.r[0] = abi.read32(0x0806D38C);
            abi.write32(rt.r[0] +% 0x0, rt.r[7]);
            rt.r[1] = rt.r[8];
            rt.r[6] = abi.read32(0x0806D390);
            abi.write32(rt.r[6] +% 0x0, rt.r[1]);
            rt.r[13] +%= 0x14;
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

pub fn func_0806D394() callconv(.c) void {
    if (!abi.enter(0x0806D394)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x90;
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(math.func_0806D160, 0x0806D3AB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[6] = rt.r[13] +% 0x30;
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0806D1A8, 0x0806D3B9)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[4] = rt.r[13] +% 0x60;
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(math.func_0806D1F0, 0x0806D3C7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(func_0806CF9C, 0x0806D3D1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(func_0806CF9C, 0x0806D3DB)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x0, true);
            rt.r[0] = abi.read32(0x0806D404);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xC, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x7);
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(math.func_0806CF50, 0x0806D3F1)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x18, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x18, true);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[13] +%= 0x90;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806D5C0() callconv(.c) void {
    if (!abi.enter(0x0806D5C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[3] = abi.read32(0x0806D61C);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[5] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0806D620);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x14, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            ldmRegs(0, &.{ 2, 4, 5 });
            stmRegs(1, &.{ 2, 4, 5 });
            ldmRegs(0, &.{ 2, 4 });
            stmRegs(1, &.{ 2, 4 });
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0806D620);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            ldmRegs(0, &.{ 2, 4, 5 });
            stmRegs(1, &.{ 2, 4, 5 });
            ldmRegs(0, &.{ 2, 4 });
            stmRegs(1, &.{ 2, 4 });
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[5] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0806D620);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            ldmRegs(0, &.{ 2, 3, 4 });
            stmRegs(1, &.{ 2, 3, 4 });
            ldmRegs(0, &.{ 2, 5 });
            stmRegs(1, &.{ 2, 5 });
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806DCBC() callconv(.c) void {
    if (!abi.enter(0x0806DCBC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[6], 0x7);
            abi.setRegNz(&rt.r[5], 0x54);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x0806DDA8);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806DDAC);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x0806DCE9)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(63);
            rt.r[12] = rt.r[0];
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[2] = rt.r[12];
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x28, @truncate(rt.r[6]));
            abi.write16(rt.r[2] +% 0x38, @truncate(rt.r[5]));
            rt.r[6] +%= rt.r[10];
            rt.r[5] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x24, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806DDB0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[1] = rt.r[12];
            abi.write16(rt.r[1] +% 0x3E, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806DDB4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[0], true);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0806DDB8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4B, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x88, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0806DDBC);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[3] = rt.r[12];
            abi.write32(rt.r[3] +% 0x4C, rt.r[0]);
            rt.r[0] = abi.read32(0x0806DDC0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x6, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0806DDA8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[1] +% 0x70);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x68);
            rt.r[2] = abi.read8(rt.r[0] +% 0x16);
            rt.r[3] = abi.read8(rt.r[0] +% 0x15);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4B, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.setRegNz(&rt.r[2], 0xF);
            if (!abi.call(ui.func_0806A8C4, 0x0806DD97)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(low_peel_7.func_08031488, 0x0806DD9B)) return;
            continue :blk 7;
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
        else => unreachable,
    }
}

pub fn func_0806E4B8() callconv(.c) void {
    if (!abi.enter(0x0806E4B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[2], 0xF);
            if (!abi.call(ui.func_0806A8C4, 0x0806E4CF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = abi.read32(0x0806E57C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[10] = rt.r[0];
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[7], 0xE8);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E580);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x0806E4F3)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.write16(rt.r[4] +% 0x1C, @truncate(rt.r[6]));
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            rt.r[1] = rt.r[10];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_5.func_0806E480, 0x0806E511)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(32);
            abi.write16(rt.r[4] +% 0x28, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x40);
            abi.write16(rt.r[4] +% 0x38, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[6] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0806E584);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x3E, @truncate(rt.r[5]));
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x18);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CAF0, 0x0806E54D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[9];
            if (!abi.call(co.func_0806CA08, 0x0806E555)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(co.func_0806C9A0, 0x0806E55D)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[9] +%= rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_0806E588() callconv(.c) void {
    if (!abi.enter(0x0806E588)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[2], 0xF);
            if (!abi.call(ui.func_0806A8C4, 0x0806E59F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[1] = abi.read32(0x0806E668);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[10] = rt.r[0];
            rt.r[9] = rt.r[1];
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E66C);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x0806E5B9)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.write16(rt.r[4] +% 0x1C, @truncate(rt.r[7]));
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_5.func_0806E480, 0x0806E5D7)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(36);
            abi.write16(rt.r[4] +% 0x28, @truncate(rt.r[0]));
            rt.r[0] = rt.r[10];
            abi.write16(rt.r[4] +% 0x38, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[6], rt.r[7] << 1);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[6]));
            abi.setRegNz(&rt.r[1], rt.r[7] << 4);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[7] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0806E670);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x3E, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x18);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xE8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CAF0, 0x0806E61B)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.func_0806CA08, 0x0806E627)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(co.func_0806C9A0, 0x0806E62F)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E674);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x0806E637)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_5.func_0806E480, 0x0806E63F)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(ui.func_0806DFAC, 0x0806E64D)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_0806E678() callconv(.c) void {
    if (!abi.enter(0x0806E678)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[2], 0xF);
            if (!abi.call(ui.func_0806A8C4, 0x0806E68F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = abi.read32(0x0806E73C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(9);
            rt.r[10] = rt.r[6];
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[7], 0xE8);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806E740);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x0806E6B1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.write16(rt.r[4] +% 0x1C, @truncate(rt.r[6]));
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_5.func_0806E480, 0x0806E6CF)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(32);
            abi.write16(rt.r[4] +% 0x28, @truncate(rt.r[0]));
            rt.r[0] = rt.r[10];
            abi.write16(rt.r[4] +% 0x38, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[6] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0806E744);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x3E, @truncate(rt.r[5]));
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x18);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CAF0, 0x0806E70B)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[9];
            if (!abi.call(co.func_0806CA08, 0x0806E713)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(co.func_0806C9A0, 0x0806E71B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[9] +%= rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_0806E7F8() callconv(.c) void {
    if (!abi.enter(0x0806E7F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0806E814);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0806E84C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 7;
        },
        4 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x0806E8A8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.cpuSub(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0806E818);
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x0806E848);
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            abi.write32(rt.r[4] +% 0x24, rt.r[3]);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            abi.write32(rt.r[4] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 4));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x14, true);
            abi.write32(rt.r[4] +% 0x28, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(rt.r[4] +% 0x3C);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806E88B)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x0806E8AC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806E994() callconv(.c) void {
    if (!abi.enter(0x0806E994)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x0806E9C8);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x0806E9CC);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read32(0x0806E9D0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x24, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_080308AC, 0x0806E9C7)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x25, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(0x0806E9F0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            if (!abi.call(low_peel_15.func_0803E608, 0x0806E9E9)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(func_0806EA60, 0x0806E9ED)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x18);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(0x0806EA5C);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1B, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_0806EA60() callconv(.c) void {
    if (!abi.enter(0x0806EA60)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x0806EA70);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 2;
        },
        3 => {
            abi.fetches(3);
            continue :blk 3;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            continue :blk 5;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            rt.cpuSub(null, rt.r[0], 0x63, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            continue :blk 7;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xFA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!math.modSigned32Call(0x0806EAA1)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            continue :blk 10;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read8(rt.r[0] +% 0x15);
            rt.r[3] = abi.read8(rt.r[0] +% 0x16);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            continue :blk 12;
        },
        13 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x16);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x16, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 15;
        },
        15 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x88, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x89, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xFA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!math.divSigned32Call(0x0806EAE5)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x8A, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x3);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8B, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x7);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x15);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[3], true);
            continue :blk 22;
        },
        21 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 22;
        },
        22 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 24;
        },
        24 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806EB34() callconv(.c) void {
    if (!abi.enter(0x0806EB34)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x0806EB98);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x88, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(25);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x89, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8A, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(10);
            abi.write8(rt.r[1] +% 0x3, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[2]));
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x15);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[4] = abi.read32(0x0806EBE4);
            continue :blk 11;
        },
        11 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x18);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0806EFC4() callconv(.c) void {
    if (!abi.enter(0x0806EFC4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[10] = rt.r[2];
            rt.r[0] = abi.read32(0x0806F070);
            rt.r[9] = rt.r[0];
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[8] = rt.r[0];
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x17);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            if (!math.modSigned32Call(0x0806EFFF)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x17);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            if (!math.modSigned32Call(0x0806F013)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 1;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 4;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = rt.r[10];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x0806F029)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(14);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[6] << 2);
            abi.setRegNz(&rt.r[0], 0xE8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CAF0, 0x0806F041)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.func_0806CA08, 0x0806F04F)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(co.func_0806C9A0, 0x0806F057)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn func_0806F598() callconv(.c) void {
    if (!abi.enter(0x0806F598)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x26);
            rt.r[5] = rt.sext16(abi.read16(rt.r[7] +% rt.r[0]));
            abi.setRegNz(&rt.r[5], rt.r[5] << 6);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[9] = rt.r[1];
            rt.r[5] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806F5B9)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x0806F5C3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[8] = rt.r[0];
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806F5D3)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x0806F5DF)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806F5EB)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x0806F5F5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806F601)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x0806F60B)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[7] +% 0x1C);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0806F61F)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(24);
            rt.r[3] = abi.read16(rt.r[7] +% 0x28);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[2] = abi.read32(0x0806F680);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[3] = abi.read16(rt.r[7] +% 0x2A);
            rt.r[9] +%= rt.r[3];
            abi.setRegNz(&rt.r[1], 0xFF);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.r[9] = rt.r[2];
            rt.r[2] = abi.read32(0x0806F684);
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806F64B)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[7] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[7] +% 0x26, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 12;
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
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write16(rt.r[7] +% 0x26, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806F688);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806F663)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0806F68C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.r[7] = abi.read16(rt.r[7] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn func_0806F690() callconv(.c) void {
    if (!abi.enter(0x0806F690)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], rt.r[0] << 6);
            abi.setRegNz(&rt.r[5], 0x3);
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 6);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[9] = rt.r[2];
            rt.r[5] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806F6B7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806F6C1)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.r[8] = rt.r[0];
            rt.r[3] = rt.r[8];
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806F6D1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x0806F6DD)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806F6E9)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806F6F3)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806F6FF)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x0806F709)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[7] +% 0x1C);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0806F71D)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(24);
            rt.r[1] = abi.read16(rt.r[7] +% 0x28);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[3] = abi.read32(0x0806F784);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read16(rt.r[7] +% 0x2A);
            rt.r[9] +%= rt.r[1];
            abi.setRegNz(&rt.r[1], 0xFF);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.r[9] = rt.r[2];
            rt.r[2] = abi.read32(0x0806F788);
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806F749)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x0806F78C);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.r[1] = abi.read16(rt.r[7] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[7] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[7] +% 0x26, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.r[7] = abi.read16(rt.r[7] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0806F790);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806F777)) return;
            continue :blk 13;
        },
        13 => {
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

pub fn func_0806F6C4() callconv(.c) void {
    if (!abi.enter(0x0806F6C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806F6D1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x0806F6DD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0806F6E9)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0806F6F3)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0806F6FF)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!math.divSigned32Call(0x0806F709)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[7] +% 0x1C);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0806F71D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(24);
            rt.r[1] = abi.read16(rt.r[7] +% 0x28);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[3] = abi.read32(0x0806F784);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read16(rt.r[7] +% 0x2A);
            rt.r[9] +%= rt.r[1];
            abi.setRegNz(&rt.r[1], 0xFF);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.r[9] = rt.r[2];
            rt.r[2] = abi.read32(0x0806F788);
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0806F749)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x0806F78C);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.r[1] = abi.read16(rt.r[7] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[7] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[7] +% 0x26, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.r[7] = abi.read16(rt.r[7] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0806F790);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806F777)) return;
            continue :blk 10;
        },
        10 => {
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

pub fn func_0806F7E8() callconv(.c) void {
    if (!abi.enter(0x0806F7E8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = abi.read32(0x0806F83C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0806F840);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[6] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[4], 0x2A);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(ui.func_0806F794, 0x0806F833)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[6] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x14, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        9 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x71, 0x0806F839)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(low_peel_2.func_0806F7D0, 0x0806F861)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(3);
            continue :blk 1;
        },
        12 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0806F867)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0806F880() callconv(.c) void {
    if (!abi.enter(0x0806F880)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = abi.read32(0x0806F8E0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0806F8E4);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.r[3] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(21);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[5], 0x2A);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x11, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.func_0806F794, 0x0806F8D7)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            continue :blk 10;
        },
        8 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x14, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        9 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x71, 0x0806F8DD)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(3);
            continue :blk 1;
        },
        12 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(low_peel_2.func_0806F7D0, 0x0806F905)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0806F90B)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_0806F96C() callconv(.c) void {
    if (!abi.enter(0x0806F96C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x26, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x26);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806F9B4);
            if (!abi.call(low_peel_5.func_0806CB50, 0x0806F985)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(7);
            rt.r[3] = abi.read32(0x0806F9B8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x0806F9BC);
            rt.r[1] = abi.read32(0x0806F9C0);
            if (!abi.call(low_peel_5.func_0806CEF8, 0x0806F9A9)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0806FA04);
            if (!abi.call(low_peel_5.func_0806CB50, 0x0806F9D1)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FA10);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0806F9ED)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(low_peel_17.func_0806E748, 0x0806F9AD)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806FA08);
            if (!abi.call(low_peel_5.func_0806CB50, 0x0806F9D7)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806FA14);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 14;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(func_0806DCBC, 0x0806F9B1)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806FA0C);
            if (!abi.call(low_peel_5.func_0806CB50, 0x0806F9DD)) return;
            continue :blk 4;
        },
        14 => {
            abi.fetches(3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 16;
        },
        15 => {
            abi.fetches(3);
            continue :blk 8;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(low_peel_7.func_08031488, 0x0806F9FD)) return;
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn func_0806FC1C() callconv(.c) void {
    if (!abi.enter(0x0806FC1C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0806FC9C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x25, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.cpuSub(&rt.r[6], 0, rt.r[6], true);
            rt.r[4] = abi.read32(0x0806FCA0);
            abi.setRegNz(&rt.r[1], 0x2);
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(low_peel_2.func_0806CF34, 0x0806FC75)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_0806F074, 0x0806FCC1)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = abi.read16(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0806FCA4);
            if (!abi.call(low_peel_2.func_0806CF28, 0x0806FC7B)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(func_0806F7E8, 0x0806FCC5)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0806FCA8);
            rt.r[4] = abi.read32(0x0806FCAC);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CEF8, 0x0806FC85)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x0806FD24);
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
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x14, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FCB0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CEF8, 0x0806FC8D)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(ui.func_0806F10C, 0x0806FCE5)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[4] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[3], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FCB4);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CEF8, 0x0806FC95)) return;
            continue :blk 19;
        },
        17 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x74, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0806FCB8);
            if (!abi.call(low_peel_5.func_0806CB50, 0x0806FC9B)) return;
            continue :blk 23;
        },
        20 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], rt.r[4], true);
            continue :blk 24;
        },
        21 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0806FD28);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!proc.spawnProcCall(0x0806FD1F)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        23 => {
            abi.fetches(3);
            continue :blk 22;
        },
        24 => {
            abi.fetches(3);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 18;
        },
        else => unreachable,
    }
}

pub fn func_0806FE58() callconv(.c) void {
    if (!abi.enter(0x0806FE58)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x48, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x49, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0806FEF0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0806FEAC);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 11;
        },
        6 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 12;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        9 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x49, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        12 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 18;
        },
        14 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 18;
        },
        15 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x0806FF0B)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        17 => {
            abi.fetches(3);
            continue :blk 14;
        },
        18 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn func_08070002() callconv(.c) void {
    if (!abi.enter(0x08070002)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0807000D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0807001F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0807003C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08070040);
            if (!abi.call(low_peel_5.func_0806CB50, 0x08070035)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x35, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            if (!abi.call(ui.func_0806A8E4, 0x08070057)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(low_peel_9.func_0806DDC4, 0x0807005D)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            if (!sound.playSfxCall(0x66, 0x08070069)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(func_0806E678, 0x0807007B)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(func_0806E588, 0x08070081)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            continue :blk 7;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_080700FC() callconv(.c) void {
    if (!abi.enter(0x080700FC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08070120);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08070124);
            continue :blk 9;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[2] +% 0x70);
            rt.r[1] = abi.read32(0x08070134);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0807015C);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            rt.r[6] = abi.read32(0x080701B0);
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x30);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_080124D4, 0x0807016F)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        14 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x080701B4);
            abi.setRegNz(&rt.r[5], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[2], 0x11);
            abi.setRegNz(&rt.r[3], 0x1A);
            if (!hw.fillTileRectCall(0x08070187)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x11);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(sprite_anim.func_080123A8, 0x0807019F)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.write32(rt.r[0] +% 0x30, rt.r[6]);
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn func_08070100() callconv(.c) void {
    if (!abi.enter(0x08070100)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08070120);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08070124);
            continue :blk 8;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[2] +% 0x70);
            rt.r[1] = abi.read32(0x08070134);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 9;
        },
        6 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0807015C);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            rt.r[6] = abi.read32(0x080701B0);
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x30);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_080124D4, 0x0807016F)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        13 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x080701B4);
            abi.setRegNz(&rt.r[5], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[2], 0x11);
            abi.setRegNz(&rt.r[3], 0x1A);
            if (!hw.fillTileRectCall(0x08070187)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x11);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(sprite_anim.func_080123A8, 0x0807019F)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.write32(rt.r[0] +% 0x30, rt.r[6]);
            continue :blk 12;
        },
        else => unreachable,
    }
}

pub fn func_08070106() callconv(.c) void {
    if (!abi.enter(0x08070106)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08070124);
            continue :blk 7;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[2] +% 0x70);
            rt.r[1] = abi.read32(0x08070134);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x0807015C);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            rt.r[6] = abi.read32(0x080701B0);
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x30);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_080124D4, 0x0807016F)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x080701B4);
            abi.setRegNz(&rt.r[5], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[2], 0x11);
            abi.setRegNz(&rt.r[3], 0x1A);
            if (!hw.fillTileRectCall(0x08070187)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x11);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(sprite_anim.func_080123A8, 0x0807019F)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.write32(rt.r[0] +% 0x30, rt.r[6]);
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn func_08070508() callconv(.c) void {
    if (!abi.enter(0x08070508)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x46, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            rt.cpuSub(null, rt.r[4], 0x5A, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.cosDegCall(0x08070525)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x5A);
            continue :blk 1;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[5] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.sinDegCall(0x08070535)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[5] +% 0x2C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xD);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xF, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 18));
            rt.r[0] = abi.read32(rt.r[5] +% 0x24);
            rt.cpuAdd(&rt.r[7], rt.r[7], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x28);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(rt.r[5] +% 0x3C);
            abi.setRegNz(&rt.r[3], 0x40);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[5], true);
            rt.r[8] = rt.r[3];
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[12] = rt.r[3];
            if (!hw.drawDispatchCall(0x08070569)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x5, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080705C0);
            abi.setRegNz(&rt.r[1], 0x4);
            if (!proc.spawnProcCall(0x0807057D)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(30);
            abi.write32(rt.r[0] +% 0x20, rt.r[5]);
            rt.r[1] = abi.read32(rt.r[5] +% 0x3C);
            abi.write32(rt.r[0] +% 0x3C, rt.r[1]);
            rt.r[1] = abi.read32(0x080705C4);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 12);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x40, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[1], 0xC);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write32(rt.r[5] +% 0x24, rt.r[7]);
            abi.write32(rt.r[5] +% 0x28, rt.r[4]);
            rt.r[3] = abi.read16(rt.r[5] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080705C8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080705B5)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0807063C() callconv(.c) void {
    if (!abi.enter(0x0807063C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08070649)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0807065B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 2;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0807066F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08070681)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0807069B)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x42, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0x1B);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.write32(rt.r[4] +% 0x28, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[0], 0x25);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_080706B8() callconv(.c) void {
    if (!abi.enter(0x080706B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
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
            abi.fetches(5);
            rt.r[4] = abi.read16(rt.r[7] +% 0x1C);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        3 => {
            abi.fetches(18);
            rt.r[2] = abi.read32(0x080706FC);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x44, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], 0xA8);
            rt.cpuSub(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(0x08070700);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[8] = rt.r[3];
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x080707A0);
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(23);
            abi.write32(rt.r[7] +% 0x24, rt.r[5]);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.r[2] = abi.read32(0x080707A4);
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[7] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x4E);
            if (!math.modSigned32Call(0x08070747)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            continue :blk 9;
        },
        8 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4E, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[6] = abi.read32(0x080707A8);
            rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070767)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            continue :blk 11;
        },
        10 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4E, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[7] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0807077F)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x28, true);
            rt.r[8] = rt.r[2];
            continue :blk 6;
        },
        12 => {
            abi.fetches(9);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080707AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070795)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_08070704() callconv(.c) void {
    if (!abi.enter(0x08070704)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x080707A0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x28, true);
            rt.r[8] = rt.r[2];
            continue :blk 4;
        },
        4 => {
            abi.fetches(23);
            abi.write32(rt.r[7] +% 0x24, rt.r[5]);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.r[2] = abi.read32(0x080707A4);
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[7] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x4E);
            if (!math.modSigned32Call(0x08070747)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4E, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[6] = abi.read32(0x080707A8);
            rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070767)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4E, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[7] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0807077F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080707AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070795)) return;
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn func_08070706() callconv(.c) void {
    if (!abi.enter(0x08070706)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x28, true);
            rt.r[8] = rt.r[2];
            continue :blk 3;
        },
        3 => {
            abi.fetches(23);
            abi.write32(rt.r[7] +% 0x24, rt.r[5]);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.r[2] = abi.read32(0x080707A4);
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[7] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x4E);
            if (!math.modSigned32Call(0x08070747)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4E, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[6] = abi.read32(0x080707A8);
            rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070767)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4E, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[7] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0807077F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080707AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070795)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_08070708() callconv(.c) void {
    if (!abi.enter(0x08070708)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x28, true);
            rt.r[8] = rt.r[2];
            continue :blk 2;
        },
        2 => {
            abi.fetches(23);
            abi.write32(rt.r[7] +% 0x24, rt.r[5]);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.r[2] = abi.read32(0x080707A4);
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[7] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x4E);
            if (!math.modSigned32Call(0x08070747)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4E, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[6] = abi.read32(0x080707A8);
            rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070767)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4E, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[7] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0807077F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080707AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070795)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn func_08070960() callconv(.c) void {
    if (!abi.enter(0x08070960)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.r[9] = rt.r[2];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08070989)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[1], 0x44);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            if (!math.divSigned32Call(0x0807099D)) return;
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
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080709A7)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080709BB)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            if (!math.divSigned32Call(0x080709CB)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x080709D5)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 13;
        },
        13 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x080709EF)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x28);
            abi.setRegNz(&rt.r[1], 0x4E);
            if (!math.modSigned32Call(0x080709F7)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4E, true);
            rt.r[5] = abi.read32(rt.r[7] +% 0x24);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[3], true);
            rt.r[0] = abi.read32(0x08070A60);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xFF);
            continue :blk 16;
        },
        16 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[6] = abi.read32(0x08070A64);
            rt.r[2] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070A1F)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4E, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[3] = abi.read16(rt.r[7] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08070A37)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(10);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.r[2] = rt.r[9];
            abi.write32(rt.r[7] +% 0x34, rt.r[2]);
            rt.r[0] = abi.read32(0x08070A68);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08070A53)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_08071070() callconv(.c) void {
    if (!abi.enter(0x08071070)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0807107D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read32(rt.r[7] +% 0x2C);
            if (!math.divSigned32Call(0x08071087)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08071093)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[7] +% 0x2C);
            if (!math.divSigned32Call(0x0807109F)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080710AB)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read32(rt.r[7] +% 0x2C);
            if (!math.divSigned32Call(0x080710B5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x080710C1)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[1] = abi.read32(rt.r[7] +% 0x2C);
            if (!math.divSigned32Call(0x080710CB)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x080710DD)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(24);
            rt.r[0] = abi.read32(rt.r[7] +% 0x24);
            rt.r[2] = abi.read32(rt.r[7] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[1] = abi.read32(rt.r[7] +% 0x28);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            abi.setRegNz(&rt.r[2], 0x9E);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read32(0x08071148);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[2], 0xA8);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(rt.r[7] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!hw.drawDispatchCall(0x0807110D)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0807114C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(0x08071150);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[7] +% 0x2C);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xE, true);
            abi.write32(rt.r[7] +% 0x2C, rt.r[0]);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08071154);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08071141)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807118C() callconv(.c) void {
    if (!abi.enter(0x0807118C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0807119D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[6], 0x8);
            rt.cpuSub(&rt.r[1], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            if (!math.divSigned32Call(0x080711B3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080711BF)) return;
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
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080711D3)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 4;
        },
        6 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.cpuSub(&rt.r[1], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            if (!math.divSigned32Call(0x080711E3)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x080711ED)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08071207)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x78, true);
            rt.r[1] = abi.read32(rt.r[4] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(rt.r[4] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x08071223)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08071248);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0807123B)) return;
            continue :blk 14;
        },
        14 => {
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

pub fn func_0807124C() callconv(.c) void {
    if (!abi.enter(0x0807124C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x080712E8);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 8));
            rt.r[0] = abi.read32(rt.r[4] +% 0x28);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x78, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(rt.r[4] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x08071297)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[7] << 8);
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[5] << 8);
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x46, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            if (!math.cosDegCall(0x080712B7)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 5));
            abi.write32(rt.r[4] +% 0x30, rt.r[1]);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            if (!math.sinDegCall(0x080712CB)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 5));
            abi.write32(rt.r[4] +% 0x34, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080712EC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080712E3)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_08071524() callconv(.c) void {
    if (!abi.enter(0x08071524)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[10] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[1], 18));
            rt.cpuSub(null, rt.r[7], 0x6, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(34);
            abi.setRegNz(&rt.r[0], 0x96);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[1] = abi.read32(0x080715E8);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.r[9] = rt.r[0];
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x49, true);
            rt.r[2] = abi.read32(0x080715EC);
            rt.r[8] = rt.r[2];
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[5], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.r[0] = rt.r[10];
            rt.r[3] = abi.read32(rt.r[0] +% 0x30);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[0] = rt.r[9];
            rt.r[2] = abi.read32(0x080715F0);
            if (!hw.drawDispatchCall(0x08071583)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x6);
            continue :blk 1;
        },
        3 => {
            abi.fetches(25);
            abi.setRegNz(&rt.r[3], 0x97);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4A, true);
            rt.r[3] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.r[2] = rt.r[10];
            rt.r[3] = abi.read32(rt.r[2] +% 0x34);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x080715F0);
            if (!hw.drawDispatchCall(0x080715B1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(22);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[3] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.r[2] = rt.r[10];
            rt.r[3] = abi.read32(rt.r[2] +% 0x38);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[0] = rt.r[9];
            rt.r[2] = abi.read32(0x080715F0);
            if (!hw.drawDispatchCall(0x080715D9)) return;
            continue :blk 5;
        },
        5 => {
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

pub fn func_08071744() callconv(.c) void {
    if (!abi.enter(0x08071744)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x89, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read32(0x080717B4);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.func_08071158, 0x0807178D)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x89, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read32(0x080717B8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.func_08071158, 0x08071799)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x6E, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA5, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x080717BC);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.func_08071158, 0x080717A3)) return;
            continue :blk 11;
        },
        7 => {
            abi.fetches(3);
            continue :blk 12;
        },
        8 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read32(0x08071778);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.func_08071158, 0x08071773)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xC0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x30);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read32(0x080717F8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.func_08071158, 0x080717D5)) return;
            continue :blk 16;
        },
        11 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x080717C0);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.func_08071158, 0x080717AD)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08071864);
            rt.cpuSub(null, rt.r[0], 0xD7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        13 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0807177C);
            abi.setRegNz(&rt.r[0], 0x10);
            continue :blk 20;
        },
        14 => {
            abi.fetches(3);
            continue :blk 12;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(ui.func_0807138C, 0x0807180D)) return;
            continue :blk 12;
        },
        16 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = abi.read32(0x080717FC);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.func_08071158, 0x080717E1)) return;
            continue :blk 21;
        },
        17 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x080717C4);
            abi.setRegNz(&rt.r[0], 0x40);
            continue :blk 20;
        },
        18 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        19 => {
            abi.fetches(15);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x42, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.func_08071158, 0x080717F5)) return;
            continue :blk 24;
        },
        21 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08071800);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.func_08071158, 0x080717EB)) return;
            continue :blk 25;
        },
        22 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08071868);
            if (!proc.killProcByCallbackCall(0x08071841)) return;
            continue :blk 26;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(3);
            continue :blk 12;
        },
        25 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x08071804);
            abi.setRegNz(&rt.r[0], 0x30);
            continue :blk 20;
        },
        26 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807186C);
            if (!abi.call(low_peel_5.func_0806CB50, 0x08071847)) return;
            continue :blk 29;
        },
        27 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08071874);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0807185D)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        29 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08071870);
            if (!proc.killProcByCallbackCall(0x0807184D)) return;
            continue :blk 23;
        },
        else => unreachable,
    }
}

pub fn func_08071878() callconv(.c) void {
    if (!abi.enter(0x08071878)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(hw.clearWindowShadows, 0x08071897)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            continue :blk 1;
        },
        3 => {
            abi.fetches(107);
            rt.r[4] = abi.read32(0x08071968);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[10] = rt.r[1];
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[9] = rt.r[1];
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[8] = rt.r[1];
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x2);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[7], 0x5);
            rt.cpuSub(&rt.r[7], 0, rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x6, true);
            rt.r[12] = rt.r[1];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[5], 0x11);
            rt.cpuSub(&rt.r[5], 0, rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            abi.write8(rt.r[4] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0807196C);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08071970);
            abi.setRegNz(&rt.r[6], 0x20);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08071974);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[4]);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[4]);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[5]);
            abi.setRegNz(&rt.r[4], 0x21);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[4]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(0x08071978);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[7]);
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[4]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x0807197C);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08071980);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08071984);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08071988);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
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

pub fn func_08071CE0() callconv(.c) void {
    if (!abi.enter(0x08071CE0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[4], 0x1B, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08071D34);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08071D21)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x1B, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x50);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x68, true);
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x36, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(3);
            abi.write32(rt.r[2] +% 0x34, rt.r[0]);
            continue :blk 11;
        },
        7 => {
            abi.fetches(3);
            continue :blk 11;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08071D14);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08071D07)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(3);
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08071DAC);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08071D41)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08071DB0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            abi.write32(rt.r[2] +% 0x24, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x18);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            continue :blk 6;
        },
        13 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            abi.write32(rt.r[2] +% 0x24, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x88);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x18);
            continue :blk 6;
        },
        14 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x08071DB4);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08071DB8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08071DBC);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08071DC0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08071DC4);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08071DC8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08071DCC);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08071DD0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08071DD4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08071DA5)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08071E80() callconv(.c) void {
    if (!abi.enter(0x08071E80)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(42);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[12] = rt.r[0];
            rt.r[1] = abi.read32(0x08071F58);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[8] = rt.r[7];
            rt.r[2] = abi.read32(0x08071F5C);
            rt.r[0] = abi.read32(0x08071F60);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & ~rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x19);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x1A);
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[7], 0x1E);
            rt.cpuSub(&rt.r[7], 0, rt.r[7], true);
            rt.r[10] = rt.r[7];
            abi.setRegNz(&rt.r[0], 0x56);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xE0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x70, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x32, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.r[7] = rt.r[9];
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[4], true);
            abi.write16(rt.r[1] +% 0x32, @truncate(rt.r[0]));
            rt.r[7] = rt.r[10];
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[4], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x17, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = rt.r[8];
            rt.cpuSub(&rt.r[4], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x44);
            rt.r[1] +%= rt.r[12];
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            abi.setRegNz(&rt.r[2], 0x89);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA2, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[5], rt.r[0] << 3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[7] = rt.r[9];
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!math.divSigned32Call(0x08071F1B)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08071F64);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08071F49)) return;
            continue :blk 7;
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
            abi.fetches(14);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[6] +% 0x32, @truncate(rt.r[0]));
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x2, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x18, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[8], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_08071FEC() callconv(.c) void {
    if (!abi.enter(0x08071FEC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x15);
            abi.write32(rt.r[4] +% 0x30, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x4D);
            abi.write32(rt.r[4] +% 0x34, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x85);
            abi.write32(rt.r[4] +% 0x38, rt.r[0]);
            rt.r[5] = abi.read32(0x08072090);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x4D);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x0807200F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x30);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x0807201F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x38);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x0807202F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x08072094);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x44, true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(0x08072098);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(0x0807209C);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x9);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080720A0);
            abi.setRegNz(&rt.r[1], 0x14);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            if (!hw.fillTileRectCall(0x08072071)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_08068164, 0x08072075)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x08072079)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011834, 0x0807207D)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x18);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080720A4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08072089)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_080725CC() callconv(.c) void {
    if (!abi.enter(0x080725CC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x24);
            rt.r[1] = abi.read32(rt.r[5] +% 0x30);
            rt.cpuSub(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(0x08072688);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 8));
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x080725EF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 3));
            if (!math.divSigned32Call(0x08072601)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0807260D)) return;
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
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08072621)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 4;
        },
        6 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 3));
            if (!math.divSigned32Call(0x08072633)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0807263D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 6));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0807265B)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(rt.r[5] +% 0x28);
            rt.cpuSub(&rt.r[2], rt.r[2], 0xFF, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(rt.r[5] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x0807267D)) return;
            continue :blk 12;
        },
        12 => {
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

pub fn func_0807268C() callconv(.c) void {
    if (!abi.enter(0x0807268C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], 0x0);
            if (!abi.call(low_peel_3.func_080104D4, 0x08072699)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(hw.clearWindowShadows, 0x0807269D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(low_peel_5.func_0806CD78, 0x080726A3)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x08072774);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(low_peel_2.func_080702EC, 0x080726B3)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(24);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x42, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08072778);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = rt.r[13];
            rt.r[2] = abi.read32(0x0807277C);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08072780);
            rt.r[0] = rt.r[13];
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x08072784);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08072788);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            abi.setRegNz(&rt.r[5], 0xE);
            abi.setRegNz(&rt.r[4], 0x8C);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0807278C);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x080726E7)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(28);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 4);
            abi.write32(rt.r[3] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[3] +% 0x28, rt.r[0]);
            abi.write32(rt.r[3] +% 0x2C, rt.r[0]);
            abi.setRegNz(&rt.r[2], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(0x08072790);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write32(rt.r[3] +% 0x3C, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.write32(rt.r[3] +% 0x30, rt.r[0]);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x28, true);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.r[2] = abi.read32(0x08072794);
            rt.r[12] = rt.r[2];
            rt.r[7] = rt.r[12];
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x10, true);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[4], 0xF);
            continue :blk 9;
        },
        9 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[7], true);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 10);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1F, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08072798);
            rt.r[1] +%= rt.r[12];
            rt.r[0] = abi.read32(0x0807279C);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(hw.flushShadowPalette, 0x0807276D)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08072E8C() callconv(.c) void {
    if (!abi.enter(0x08072E8C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            if (!abi.call(low_peel_3.func_080104D4, 0x08072E97)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(hw.clearWindowShadows, 0x08072E9B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(low_peel_5.func_0806CD78, 0x08072EA1)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x08072F40);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(low_peel_2.func_080702EC, 0x08072EB1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x42, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08072F44);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08072F48);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0xC0);
            if (!dma.copyPaletteCall(0x08072EC7)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(18);
            rt.r[1] = rt.r[13];
            rt.r[2] = abi.read32(0x08072F4C);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08072F50);
            rt.r[0] = rt.r[13];
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x08072F54);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08072F58);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            rt.r[0] = abi.read32(0x08072F5C);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08072EE7)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.r[2] = abi.read32(0x08072F60);
            rt.r[12] = rt.r[2];
            rt.r[7] = rt.r[12];
            continue :blk 7;
        },
        7 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x10, true);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[4], 0xF);
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[7], true);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 10);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1F, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08072F64);
            rt.r[1] +%= rt.r[12];
            rt.r[0] = abi.read32(0x08072F68);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(hw.flushShadowPalette, 0x08072F39)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08073544() callconv(.c) void {
    if (!abi.enter(0x08073544)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x11, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x76, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08073618);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x11);
            if (!math.modSigned32Call(0x0807356D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08073624);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08073628);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0807362C);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(23);
            rt.r[1] = abi.read32(0x08073630);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x18, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08073634);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x18, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x42, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x11);
            if (!math.divSigned32Call(0x0807357B)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011910, 0x080735E1)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[0] = abi.read32(0x0807361C);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08073589)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_0801193C, 0x080735E5)) return;
            continue :blk 16;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_08073C88, 0x08073609)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        15 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08073620);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write16(rt.r[0] +% 0x1C, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & ~rt.r[4]);
            abi.write32(rt.r[0] +% 0x30, rt.r[1]);
            continue :blk 4;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011968, 0x080735E9)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08073638);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08073611)) return;
            continue :blk 14;
        },
        18 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_08068164, 0x080735ED)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080735F1)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x080735F5)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x080735F9)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011834, 0x080735FD)) return;
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn func_080736DC() callconv(.c) void {
    if (!abi.enter(0x080736DC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(39);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x20;
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 18);
            rt.r[1] = rt.r[13];
            rt.r[0] = abi.read32(0x080737BC);
            ldmRegs(0, &.{ 2, 3, 4 });
            stmRegs(1, &.{ 2, 3, 4 });
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = rt.r[13] +% 0x10;
            rt.r[9] = rt.r[0];
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(0x080737C0);
            ldmRegs(0, &.{ 2, 3, 4 });
            stmRegs(1, &.{ 2, 3, 4 });
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x88);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[1] +% 0x24, rt.r[0]);
            abi.write32(rt.r[1] +% 0x28, rt.r[0]);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[1], 0xD);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x42, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080737C4);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08073735)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[6], rt.r[2], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(bios.func_080796DC, 0x08073743)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(0x080737C8);
            abi.write32(rt.r[4] +% 0x0, rt.r[7]);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            abi.write32(rt.r[4] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            if (!abi.call(low_peel_2.func_0806CCA4, 0x08073753)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            rt.r[5] +%= rt.r[9];
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(bios.func_080796DC, 0x0807376D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x080737CC);
            abi.setRegNz(&rt.r[0], 0x13);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0xE);
            rt.cpuSub(&rt.r[3], rt.r[0], 0x1, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080737D0);
            abi.setRegNz(&rt.r[2], 0xA0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!dma.enqueueOrCopyAbiCall(0x08073799)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            if (!abi.call(low_peel_9.func_0807363C, 0x0807379F)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x080737D4);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[3] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[13] +%= 0x20;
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

pub fn func_08073A50() callconv(.c) void {
    if (!abi.enter(0x08073A50)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08073A98);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08073A91)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(func_080736DC, 0x08073A97)) return;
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
            rt.cpuSub(null, rt.r[0], 0x25, true);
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
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08073A84);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08073A7B)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x35, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08073AAC);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08073AA5)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(func_080736DC, 0x08073A81)) return;
            continue :blk 18;
        },
        13 => {
            abi.fetches(3);
            continue :blk 11;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08073AEC);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08073AB9)) return;
            continue :blk 19;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!abi.call(func_080736DC, 0x08073AAB)) return;
            continue :blk 20;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08073AF4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08073AE7)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        18 => {
            abi.fetches(3);
            continue :blk 11;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!abi.call(func_080736DC, 0x08073ABF)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(3);
            continue :blk 11;
        },
        21 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08073AF0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08073AC7)) return;
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn func_08073B38() callconv(.c) void {
    if (!abi.enter(0x08073B38)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0xC;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x08073C18);
            rt.r[0] = abi.read32(0x08073C1C);
            rt.r[2] = abi.read32(0x08073C20);
            rt.r[3] = abi.read32(0x08073C24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(hw.flushShadowPalette, 0x08073B57)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(hw.clearWindowShadows, 0x08073B5B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_080104D4, 0x08073B5F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(18);
            rt.r[4] = abi.read32(0x08073C28);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x1, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08073C2C);
            abi.setRegNz(&rt.r[1], 0x14);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            if (!hw.fillTileRectCall(0x08073B91)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(ui.func_08038C24, 0x08073B99)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x08073B95)) return;
            continue :blk 7;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(18);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[4] +% 0x1, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08073C30);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_1.func_08010CD8, 0x08073BBF)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(campaign.func_08038C44, 0x08073BF7)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_1.func_08010CC4, 0x08073BC9)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(low_peel_5.func_0806CDD0, 0x08073BFD)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(23);
            rt.r[1] = rt.r[13] +% 0x8;
            rt.r[2] = abi.read32(0x08073C34);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08073C38);
            rt.r[3] = rt.r[13] +% 0x8;
            abi.write32(rt.r[1] +% 0x0, rt.r[3]);
            rt.r[0] = abi.read32(0x08073C3C);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08073C40);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            rt.r[0] = abi.read32(0x08073C44);
            abi.setRegNz(&rt.r[1], 0x14);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            if (!hw.fillTileRectCall(0x08073BF3)) return;
            continue :blk 11;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(low_peel_5.func_0806CD78, 0x08073C03)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08073C48);
            if (!abi.call(low_peel_5.func_0806CBE8, 0x08073C09)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08073C4C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08073C11)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08073DC0() callconv(.c) void {
    if (!abi.enter(0x08073DC0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[1], 0x1F);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08073E60);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(&rt.r[3], rt.r[1], 0x1, true);
            rt.r[9] = rt.r[3];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0xF);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.r[8] = rt.r[1];
            rt.r[4] = abi.read32(0x08073E64);
            rt.r[10] = rt.r[4];
            rt.r[12] = rt.r[2];
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = rt.r[9];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(22);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[6], true);
            abi.setRegNz(&rt.r[5], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[0], true);
            rt.r[1] = abi.read32(0x08073E68);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[12];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(hw.flushShadowPalette, 0x08073E53)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x1F);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 10;
        },
        10 => {
            abi.fetches(25);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.r[7] = abi.read32(0x08073E68);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[2] = rt.sext8(abi.read8(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[0], true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x20, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 10);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x20, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn func_08073F04() callconv(.c) void {
    if (!abi.enter(0x08073F04)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(0x08073FAC);
            rt.r[1] = abi.read32(0x08073FB0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.enqueueOrCopyAbiCall(0x08073F19)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08073FB4);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08073F25)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08073FB8);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[1], 0xF);
            rt.r[3] = abi.read32(0x08073FBC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(33);
            abi.setRegNz(&rt.r[0], rt.r[4] << 12);
            abi.write32(rt.r[5] +% 0x2C, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[6] << 12);
            abi.write32(rt.r[5] +% 0x30, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xF0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x80, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.write32(rt.r[5] +% 0x28, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4C, true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4E, true);
            abi.setRegNz(&rt.r[0], 0x33);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x24);
            abi.write32(rt.r[5] +% 0x34, rt.r[1]);
            rt.r[4] = abi.read32(rt.r[5] +% 0x28);
            abi.write32(rt.r[5] +% 0x38, rt.r[4]);
            rt.r[0] = abi.read32(rt.r[5] +% 0x2C);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            if (!math.divSigned32Call(0x08073F77)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            abi.write32(rt.r[5] +% 0x3C, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[5] +% 0x30);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            if (!math.divSigned32Call(0x08073F85)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            abi.write32(rt.r[5] +% 0x40, rt.r[0]);
            rt.r[0] = abi.read32(0x08073FC0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08073F8F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(16);
            abi.write32(rt.r[0] +% 0x20, rt.r[5]);
            rt.r[0] = abi.read32(0x08073FC4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x52, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08073FC8() callconv(.c) void {
    if (!abi.enter(0x08073FC8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x34);
            rt.r[1] = abi.read32(rt.r[7] +% 0x3C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[7] +% 0x34, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[7] +% 0x38);
            rt.r[1] = abi.read32(rt.r[7] +% 0x40);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[7] +% 0x38, rt.r[0]);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x4C, true);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x5, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08073FF3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            if (!math.divSigned32Call(0x08073FFF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[8] = rt.r[0];
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0807400F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            if (!math.divSigned32Call(0x0807401D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08074029)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            if (!math.divSigned32Call(0x08074035)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08074041)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            if (!math.divSigned32Call(0x0807404D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0807405F)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x38);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 12));
            abi.setRegNz(&rt.r[0], 0x40);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(0x080740CC);
            rt.r[0] = abi.read32(rt.r[7] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080740D0);
            rt.r[0] = abi.read32(rt.r[7] +% 0x30);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4E, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[7] +% 0x34);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[3], rt.r[3], 0xFF, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x080740C8);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0807408B)) return;
            continue :blk 10;
        },
        12 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080740D4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080740BD)) return;
            continue :blk 13;
        },
        13 => {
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

pub fn func_080740D8() callconv(.c) void {
    if (!abi.enter(0x080740D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08074134);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08074130);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x080740F5)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x08074138);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4E, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[5] = rt.sext8(abi.read8(rt.r[2] +% rt.r[5]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[1] +% rt.r[4]));
            rt.cpuSub(null, rt.r[4], 0x5A, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(25);
            rt.r[1] = abi.read32(0x08074250);
            rt.r[0] = abi.read32(rt.r[6] +% 0x34);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 12));
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08074254);
            rt.r[1] = abi.read32(rt.r[6] +% 0x38);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 12));
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read32(0x08074258);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x0807425C);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08074241)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x0807413C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0807412D)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(3);
            continue :blk 10;
        },
        10 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x080741A4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x52, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            if (!abi.call(low_peel_7.func_080212F4, 0x08074163)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_080104D4, 0x08074167)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(23);
            rt.r[1] = abi.read32(0x080741A8);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x080741AC);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x080741B0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x080741E0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080741E4);
            abi.setRegNz(&rt.r[2], 0x10);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 17;
        },
        15 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[5], true);
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080741B4);
            abi.setRegNz(&rt.r[0], 0xF0);
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x080741E8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08074248);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0807424C);
            abi.setRegNz(&rt.r[3], 0x60);
            rt.cpuSub(&rt.r[3], 0, rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[4], true);
            continue :blk 21;
        },
        21 => {
            abi.fetches(6);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080741EC);
            abi.setRegNz(&rt.r[0], 0xA0);
            continue :blk 22;
        },
        22 => {
            abi.fetches(11);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[5] << 12);
            rt.r[0] = abi.read32(rt.r[6] +% 0x2C);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[6] +% 0x34, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[4] << 12);
            rt.r[0] = abi.read32(rt.r[6] +% 0x30);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[6] +% 0x38, rt.r[0]);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_080742E0() callconv(.c) void {
    if (!abi.enter(0x080742E0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[2] = abi.read32(0x080743DC);
            rt.r[3] = abi.read32(0x080743E0);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 2);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080743E4);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080743E8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            rt.r[2] = abi.read8(rt.r[4] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[2] << 9);
            abi.setRegNz(&rt.r[6], 0xC0);
            abi.setRegNz(&rt.r[6], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x080743EC);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(8);
            rt.r[1] = abi.read8(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.r[1] = abi.read32(0x080743F0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            if (!abi.call(low_peel_17.func_0807465C, 0x0807432D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(0x080743F4);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[4]);
            rt.cpuSub(null, rt.r[5], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        6 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080743F8);
            rt.r[4] = abi.read32(0x080743FC);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(low_peel_3.func_08010BCC, 0x08074347)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08074400);
            abi.write32(rt.r[1] +% 0x0, rt.r[4]);
            rt.r[0] = abi.read32(0x08074404);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08074408);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            continue :blk 7;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807440C);
            rt.r[4] = abi.read32(0x08074410);
            abi.setRegNz(&rt.r[2], 0x80);
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(low_peel_3.func_08010BCC, 0x0807436D)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08074418);
            rt.r[4] = abi.read32(0x0807441C);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(low_peel_3.func_08010BCC, 0x08074397)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x80, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08074400);
            rt.r[2] = abi.read32(0x08074414);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[2], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[4]);
            rt.r[0] = abi.read32(0x08074404);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08074408);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            continue :blk 10;
        },
        15 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08074400);
            rt.r[0] = abi.read32(0x08074420);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[4]);
            rt.r[0] = abi.read32(0x08074404);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08074408);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            continue :blk 13;
        },
        16 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08074424);
            rt.r[4] = abi.read32(0x08074428);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(low_peel_3.func_08010BCC, 0x080743BD)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        18 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08074400);
            rt.r[2] = abi.read32(0x0807442C);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[2], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[4]);
            rt.r[0] = abi.read32(0x08074404);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08074408);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            continue :blk 17;
        },
        else => unreachable,
    }
}

pub fn func_0807446C() callconv(.c) void {
    if (!abi.enter(0x0807446C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = abi.read32(0x08074510);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[2], 0x6);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(low_peel_10.func_080113E8, 0x0807447B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08074514);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[2], 0x10);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(low_peel_10.func_080113E8, 0x08074487)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x10);
            rt.r[0] = abi.read32(0x08074518);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x30, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[4], rt.r[6] << 1);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[1] = rt.sext8(abi.read8(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[2] = rt.sext8(abi.read8(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            if (!abi.call(hw.func_08074430, 0x080744AD)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0807451C);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x3, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x6F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x80);
            abi.setRegNz(&rt.r[6], rt.r[6] << 1);
            rt.r[0] = abi.read32(0x08074518);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[4], rt.r[6] << 1);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[1] = rt.sext8(abi.read8(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            rt.r[2] = rt.sext8(abi.read8(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            if (!abi.call(hw.func_08074430, 0x080744E5)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x0807451C);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[2], true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x3, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.r[0] = abi.read32(0x08074520);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08074524);
            abi.write32(rt.r[1] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08074528);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807452C() callconv(.c) void {
    if (!abi.enter(0x0807452C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[1] = abi.read32(0x08074560);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(low_peel_5.func_0807A8A0, 0x0807453F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08074564);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!abi.call(func_0807B634, 0x08074549)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[4], rt.r[5], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x08074588);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.r[0] +%= rt.r[13];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 5);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!hw.syncDisplayRegCall(0x080745B3)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(3);
            continue :blk 8;
        },
        10 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(0x080745BC);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x08074574);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5);
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            if (!math.modSigned32Call(0x08074597)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn func_080748B4() callconv(.c) void {
    if (!abi.enter(0x080748B4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08074960);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x42, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x40, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x40, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[0]));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 2));
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08074964);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        7 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 2));
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08074964);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(campaign.func_08038C44, 0x08074919)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(31);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0807496C);
            abi.setRegNz(&rt.r[0], 0x41);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08074970);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08074974);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(0x08074978);
            abi.setRegNz(&rt.r[0], 0x88);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0807497C);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x3C);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08074968);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08074925)) return;
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn func_08074F90() callconv(.c) void {
    if (!abi.enter(0x08074F90)) return;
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
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08074FB7)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        3 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[1], 0x46);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.r[8] = rt.r[3];
            rt.r[1] +%= rt.r[8];
            if (!math.divSigned32Call(0x08074FD1)) return;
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
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08074FDD)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.r[1] +%= rt.r[8];
            if (!math.divSigned32Call(0x08074FEF)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08074FFB)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.r[1] +%= rt.r[8];
            if (!math.divSigned32Call(0x0807500B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08075017)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.r[1] +%= rt.r[8];
            if (!math.divSigned32Call(0x08075027)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0807503F)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[4] = rt.r[9];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[3], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[3]));
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[7] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08075060);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x0807505F)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[3], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[3]));
            abi.setRegNz(&rt.r[2], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[7] +% rt.r[2]));
            rt.r[2] = abi.read32(rt.r[7] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x08075079)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(3);
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            rt.r[3] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 17));
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_080750E4() callconv(.c) void {
    if (!abi.enter(0x080750E4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x100;
            rt.r[1] = abi.read32(0x08075170);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x68);
            if (!abi.call(low_peel_5.func_0807A8A0, 0x080750F3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[4] = rt.r[13] +% 0x68;
            rt.r[1] = abi.read32(0x08075174);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x98);
            if (!abi.call(low_peel_5.func_0807A8A0, 0x080750FF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08075178);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[5] = rt.r[13];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            continue :blk 3;
        },
        5 => {
            abi.fetches(3);
            rt.r[7] = abi.read32(0x0807517C);
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[13] +%= 0x100;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08075180);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08075121)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xC);
            if (!math.modSigned32Call(0x08075137)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(27);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[4] +% 0x3C, rt.r[1]);
            rt.r[2] = abi.read16(rt.r[5] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x6);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x42, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x8, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn func_08075210() callconv(.c) void {
    if (!abi.enter(0x08075210)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(27);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x080752B8);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x44, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[5] +% 0x28);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(rt.r[5] +% 0x3C);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            if (!hw.drawDispatchCall(0x08075243)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[5] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[5] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x080752BC);
            rt.r[3] = abi.read32(0x080752C0);
            if (!hw.drawDispatchCall(0x0807525B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[5] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x29, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[5] +% 0x28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x14, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x080752C4);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08075273)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(31);
            rt.r[3] = abi.read32(0x080752C8);
            rt.r[2] = abi.read32(0x080752CC);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080752D0);
            rt.r[0] = abi.read32(rt.r[5] +% 0x24);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080752D4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080752D8);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080752DC);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_080753CC() callconv(.c) void {
    if (!abi.enter(0x080753CC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            rt.r[13] -%= 0x4;
            if (!abi.call(low_peel_8.func_0803A0E8, 0x080753D5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[3] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.r[1] = rt.r[13];
            if (!abi.call(low_peel_9.func_0806B048, 0x080753E3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0807548C);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x080753F3)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0807548C);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0807542D)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0807548C);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0807545D)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(23);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x34);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x96);
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            abi.setRegNz(&rt.r[0], 0xD);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], 0x14);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 3;
        },
        8 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x34);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x96);
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], 0x19);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        9 => {
            abi.fetches(25);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x12);
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x34);
            abi.write32(rt.r[2] +% 0x28, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x96);
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x2);
            abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_080756BC() callconv(.c) void {
    if (!abi.enter(0x080756BC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x34;
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            rt.r[0] = abi.read32(0x080756F0);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.r[4] = abi.read8(rt.r[5] +% 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[0] = abi.read8(rt.r[5] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.r[6] = abi.read8(rt.r[5] +% 0x4);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x66);
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(sound.func_0803D714, 0x08075701)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(27);
            rt.r[2] = abi.read8(rt.r[5] +% 0x2);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.setRegNz(&rt.r[1], 0x64);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[5] +% 0x5);
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[5] +% 0x3);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            abi.write32(rt.r[13] +% 0x1C, rt.r[6]);
            abi.write32(rt.r[13] +% 0x20, rt.r[1]);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            abi.write32(rt.r[13] +% 0x28, rt.r[7]);
            abi.write32(rt.r[13] +% 0x2C, rt.r[4]);
            rt.r[0] = abi.read32(0x08075744);
            abi.write32(rt.r[13] +% 0x30, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(campaign.func_08038A70, 0x08075733)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08075748);
            abi.setRegNz(&rt.r[0], 0x7F);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x34;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807574C() callconv(.c) void {
    if (!abi.enter(0x0807574C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08075770);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08075774);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x1E, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[4] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x1D, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1E, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080757CC);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xB0);
            abi.setRegNz(&rt.r[1], 0x82);
            abi.setRegNz(&rt.r[2], 0xF0);
            abi.setRegNz(&rt.r[3], 0xE);
            if (!abi.call(ui.func_0804FE74, 0x080757C9)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[4] +% 0x20, @truncate(rt.r[0]));
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x23, true);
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
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(3);
            continue :blk 14;
        },
        11 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x080757B0);
            abi.setRegNz(&rt.r[2], 0x9F);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x080757B4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080757AF)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x28, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x79, 0x080757D7)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 9;
        },
        15 => {
            abi.fetches(3);
            continue :blk 14;
        },
        16 => {
            abi.fetches(3);
            continue :blk 14;
        },
        17 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[0] = abi.read32(0x08075800);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xB0);
            abi.setRegNz(&rt.r[1], 0x8A);
            abi.setRegNz(&rt.r[3], 0xE);
            if (!abi.call(ui.func_0804FE74, 0x080757EB)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            continue :blk 14;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08075804);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080757F3)) return;
            continue :blk 14;
        },
        else => unreachable,
    }
}

pub fn func_08075BCC() callconv(.c) void {
    if (!abi.enter(0x08075BCC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x42, true);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 1));
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0x1F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[2], true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x10, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 18));
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08075C58);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xB0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08075C03)) return;
            continue :blk 1;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x10);
            continue :blk 7;
        },
        7 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x08075C5C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(0x08075C60);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08075C64);
            abi.setRegNz(&rt.r[3], 0x88);
            abi.setRegNz(&rt.r[3], rt.r[3] << 6);
            abi.setRegNz(&rt.r[0], 0x4B);
            abi.setRegNz(&rt.r[1], 0x6B);
            if (!hw.drawDispatchCall(0x08075C43)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x08075C68);
            abi.setRegNz(&rt.r[3], 0xC4);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            abi.setRegNz(&rt.r[0], 0x38);
            abi.setRegNz(&rt.r[1], 0x6F);
            if (!hw.drawDispatchCall(0x08075C51)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08075D88() callconv(.c) void {
    if (!abi.enter(0x08075D88)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(rt.r[7] +% 0x34);
            rt.r[0] = abi.read32(rt.r[7] +% 0x38);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[7] +% 0x34, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[7] +% 0x30);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[7] +% 0x30, rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(21);
            rt.r[4] = abi.read32(rt.r[7] +% 0x30);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 8));
            rt.r[0] = abi.read32(rt.r[7] +% 0x28);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.cpuSub(&rt.r[1], rt.r[1], 0xFF, true);
            rt.r[1] +%= rt.r[8];
            abi.setRegNz(&rt.r[5], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.r[2] = abi.read32(0x08075E24);
            abi.setRegNz(&rt.r[3], 0x90);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            if (!hw.drawDispatchCall(0x08075DE9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.write32(rt.r[7] +% 0x30, rt.r[2]);
            rt.cpuSub(&rt.r[0], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!math.divSigned32Call(0x08075DB1)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x08075E28);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[6]);
            abi.setRegNz(&rt.r[1], 0x95);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.r[2] = abi.read32(0x08075E2C);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08075E03)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.write32(rt.r[7] +% 0x34, rt.r[0]);
            rt.r[0] = abi.read16(rt.r[7] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x78, 0x08075DBF)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08075E30);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08075E1B)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[7] +% 0x1C, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_08075EE8() callconv(.c) void {
    if (!abi.enter(0x08075EE8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08075F70);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x44, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xE0);
            if (!abi.call(low_peel_8.func_0803D8C8, 0x08075F29)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(21);
            rt.r[4] = abi.read32(rt.r[5] +% 0x30);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 8));
            rt.r[7] = abi.read32(rt.r[5] +% 0x28);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[1] = abi.read32(0x08075F74);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[2], true);
            abi.setRegNz(&rt.r[5], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.r[2] = abi.read32(0x08075F78);
            abi.setRegNz(&rt.r[3], 0x90);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            if (!hw.drawDispatchCall(0x08075F4F)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(tail_low.func_080796A4, 0x08075F09)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x08075F7C);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[6]);
            abi.setRegNz(&rt.r[2], 0x95);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.r[2] = abi.read32(0x08075F80);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08075F69)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(hw.flushShadowPalette, 0x08075F0D)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_080762A0() callconv(.c) void {
    if (!abi.enter(0x080762A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[6], 0x7);
            abi.setRegNz(&rt.r[5], 0x54);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x08076368);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0807636C);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x080762CD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(63);
            rt.r[12] = rt.r[0];
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[2] = rt.r[12];
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x46, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[6]);
            abi.write16(rt.r[2] +% 0x2A, @truncate(rt.r[5]));
            rt.r[6] +%= rt.r[10];
            rt.r[5] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], 0x6);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[2] +% 0x24, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08076370);
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[1] = rt.r[12];
            abi.write16(rt.r[1] +% 0x3E, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08076374);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[0], true);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08076378);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4B, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x88, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0807637C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[3] = rt.r[12];
            abi.write32(rt.r[3] +% 0x4C, rt.r[0]);
            rt.r[0] = abi.read32(0x08076380);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x6, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x08076368);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x68);
            rt.r[2] = abi.read8(rt.r[0] +% 0x16);
            rt.r[3] = abi.read8(rt.r[0] +% 0x15);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4B, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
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

pub fn func_080763E0() callconv(.c) void {
    if (!abi.enter(0x080763E0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(rt.r[7] +% 0x20);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x48);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[10] = rt.r[0];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x49, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0807645C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080763FD)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write16(rt.r[7] +% 0x26, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4A, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.r[3] = abi.read32(rt.r[7] +% 0x20);
            abi.setRegNz(&rt.r[4], 0x28);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            abi.setRegNz(&rt.r[2], 0x2A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            rt.r[9] = rt.r[0];
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x26, true);
            abi.setRegNz(&rt.r[4], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(22);
            abi.setRegNz(&rt.r[2], 0x82);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[4] = abi.read32(0x08076460);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x93);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[9];
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x08076464);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x48, true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 20);
            rt.r[4] = abi.read32(0x08076468);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!hw.drawDispatchCall(0x0807645B)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(30);
            abi.setRegNz(&rt.r[0], 0x82);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x080764DC);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.setRegNz(&rt.r[3], 0x26);
            rt.r[1] = rt.sext16(abi.read16(rt.r[7] +% rt.r[3]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[6], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[6]);
            rt.r[0] = abi.read32(0x080764E0);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[0] << 4);
            rt.r[2] = abi.read32(0x080764E4);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[8];
            if (!hw.drawDispatchCall(0x080764A5)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 9;
        },
        8 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], 0x93);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[6]);
            rt.r[3] = rt.r[10];
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080764BF)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[7] +% 0x26);
            abi.setRegNz(&rt.r[4], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[7] +% 0x26, @truncate(rt.r[0]));
            continue :blk 11;
        },
        11 => {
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

pub fn func_08076688() callconv(.c) void {
    if (!abi.enter(0x08076688)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[1] = abi.read32(0x0807673C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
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
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[10] = rt.r[0];
            rt.r[9] = rt.r[1];
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08076740);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!proc.spawnProcCall(0x080766AD)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.write16(rt.r[5] +% 0x1C, @truncate(rt.r[7]));
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[6], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            rt.r[1] = rt.r[10];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_5.func_0806E480, 0x080766CB)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(31);
            abi.write32(rt.r[5] +% 0x2C, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x28);
            abi.write16(rt.r[5] +% 0x2A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            abi.write16(rt.r[5] +% 0x24, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[7] << 4);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[7] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08076744);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[1], true);
            abi.write16(rt.r[5] +% 0x3E, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xE8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CAF0, 0x08076705)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xC8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.func_0806CA08, 0x08076711)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(co.func_0806C9A0, 0x08076719)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08076748);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[0] = abi.read32(0x0807674C);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 11;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08076774);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_080767E0() callconv(.c) void {
    if (!abi.enter(0x080767E0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x080767FC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x2C);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x08076834);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 7;
        },
        4 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x08076890);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x44, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.cpuSub(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08076800);
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x08076830);
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            abi.write32(rt.r[4] +% 0x24, rt.r[3]);
            abi.setRegNz(&rt.r[0], 0xC0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            abi.write32(rt.r[4] +% 0x3C, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 4));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x14, true);
            abi.write32(rt.r[4] +% 0x28, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(rt.r[4] +% 0x3C);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08076873)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08076894);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_080769AC() callconv(.c) void {
    if (!abi.enter(0x080769AC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x080769BC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 2;
        },
        3 => {
            abi.fetches(3);
            continue :blk 3;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            continue :blk 5;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            rt.cpuSub(null, rt.r[0], 0x63, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            continue :blk 7;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xFA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!math.modSigned32Call(0x080769ED)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            continue :blk 10;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read8(rt.r[0] +% 0x15);
            rt.r[3] = abi.read8(rt.r[0] +% 0x16);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            continue :blk 12;
        },
        13 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 15;
        },
        15 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x88, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x89, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xFA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!math.divSigned32Call(0x08076A29)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x8A, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x3);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8B, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x7);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x15);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[3], true);
            continue :blk 22;
        },
        21 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 22;
        },
        22 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 24;
        },
        24 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08076D94() callconv(.c) void {
    if (!abi.enter(0x08076D94)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x20;
            rt.r[1] = rt.r[13];
            rt.r[0] = abi.read32(0x08076E50);
            ldmRegs(0, &.{ 2, 3, 4 });
            stmRegs(1, &.{ 2, 3, 4 });
            ldmRegs(0, &.{ 2, 3, 5 });
            stmRegs(1, &.{ 2, 3, 5 });
            ldmRegs(0, &.{ 4, 5 });
            stmRegs(1, &.{ 4, 5 });
            rt.r[0] = abi.read32(0x08076E54);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x36, true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x3, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[6], rt.r[0] << 2);
            continue :blk 4;
        },
        4 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[1], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[2] << 4);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[4], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x2A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], 0x2);
            rt.r[2] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            if (!abi.call(low_peel_9.func_08075F84, 0x08076E07)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[1], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x2A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[3], 0x2);
            rt.r[2] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[3], 0x4);
            rt.r[2] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            if (!abi.call(low_peel_9.func_08075FFC, 0x08076E27)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[1], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x6);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x2A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[5], 0x8);
            rt.r[2] = rt.sext16(abi.read16(rt.r[4] +% rt.r[5]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[3], 0xA);
            rt.r[2] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            abi.setRegNz(&rt.r[5], 0xC);
            rt.r[3] = rt.sext16(abi.read16(rt.r[4] +% rt.r[5]));
            if (!abi.call(ui.func_08076074, 0x08076E49)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[13] +%= 0x20;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08076E58() callconv(.c) void {
    if (!abi.enter(0x08076E58)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[0] = abi.read32(0x08076F14);
            rt.r[8] = rt.r[0];
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1A, true);
            rt.cpuAdd(&rt.r[7], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[7] +% 0x0);
            rt.r[0] = abi.read32(0x08076F18);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x17);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            if (!math.modSigned32Call(0x08076E8B)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x17);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            if (!math.modSigned32Call(0x08076E9F)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            rt.r[7] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 1;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 4;
        },
        7 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x08076EAD)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(18);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[0], 0xE8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0806CAF0, 0x08076ECD)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.func_0806CA08, 0x08076EE5)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(10);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.func_0806C9A0, 0x08076EF5)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(12);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn func_08076F1C() callconv(.c) void {
    if (!abi.enter(0x08076F1C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(30);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[2] = abi.read32(0x0807702C);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[9] = rt.r[0];
            rt.r[3] = abi.read8(rt.r[3] +% 0x8);
            rt.r[8] = rt.r[3];
            rt.r[0] = abi.read32(0x08077030);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[10] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08077030);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(11);
            rt.r[4] = rt.r[9];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x48, true);
            rt.r[5] = rt.r[8];
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[1] = rt.r[8];
            if (!math.modSigned32Call(0x08076F67)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(11);
            rt.r[4] = rt.r[9];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x48, true);
            rt.r[5] = rt.r[8];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[1] = rt.r[8];
            if (!math.modSigned32Call(0x08076FD1)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(11);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(12);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(0x0807702C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read8(rt.r[1] +% 0x8);
            rt.r[10] = rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[1] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x38, true);
            continue :blk 11;
        },
        8 => {
            abi.fetches(7);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[1] +% 0x38);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x38, true);
            continue :blk 14;
        },
        10 => {
            abi.fetches(7);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[1] = rt.r[8];
            if (!math.modSigned32Call(0x08076FA9)) return;
            continue :blk 19;
        },
        13 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x08076FB1)) return;
            continue :blk 1;
        },
        14 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        15 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[1] = rt.r[8];
            if (!math.modSigned32Call(0x08077015)) return;
            continue :blk 22;
        },
        16 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x0807701D)) return;
            continue :blk 4;
        },
        17 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            continue :blk 18;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[6], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 8;
        },
        19 => {
            abi.fetches(3);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        20 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            continue :blk 21;
        },
        21 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[6], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 10;
        },
        22 => {
            abi.fetches(3);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            continue :blk 16;
        },
        else => unreachable,
    }
}

pub fn func_08077160() callconv(.c) void {
    if (!abi.enter(0x08077160)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x48, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x49, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x47, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x080771F8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x080771B4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 11;
        },
        6 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 12;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        9 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x49, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        12 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 18;
        },
        14 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            continue :blk 18;
        },
        15 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x08077213)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        17 => {
            abi.fetches(3);
            continue :blk 14;
        },
        18 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn func_0807725C() callconv(.c) void {
    if (!abi.enter(0x0807725C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6 });
            rt.r[13] -%= 0x4;
            rt.r[4] = abi.read32(0x0807733C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2A, @truncate(rt.r[0]));
            if (!abi.call(low_peel_9.func_080770E8, 0x08077273)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08077340);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_08077218, 0x080772A5)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x58, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(func_08077160, 0x08077293)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x2A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!math.modSigned32Call(0x080772B5)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(low_peel_9.func_08077080, 0x080772A1)) return;
            continue :blk 2;
        },
        6 => {
            abi.fetches(4);
            if (!math.sinDegCall(0x080772B9)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 25));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x080772CB)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x080772D5)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(10);
            rt.r[8] = rt.r[0];
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080772E5)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x080772F1)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x080772FD)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x08077307)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08077313)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0807731D)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0807732F)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(8);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807737C() callconv(.c) void {
    if (!abi.enter(0x0807737C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x080773A8);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.r[6] = abi.read32(0x08077410);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x30);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080773AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080773BC);
            rt.r[2] = abi.read8(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_080124D4, 0x080773CF)) return;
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
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 3;
        },
        9 => {
            abi.fetches(14);
            rt.r[4] = abi.read32(0x08077414);
            abi.setRegNz(&rt.r[5], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[2], 0x11);
            abi.setRegNz(&rt.r[3], 0x1A);
            if (!hw.fillTileRectCall(0x080773E7)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x11);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(sprite_anim.func_080123A8, 0x080773FF)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.write32(rt.r[0] +% 0x30, rt.r[6]);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_08077418() callconv(.c) void {
    if (!abi.enter(0x08077418)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            pushRegs(&.{ 4, 14 });
            if (!abi.call(low_peel_5.func_08077344, 0x0807741F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0807745C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08077460);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[3] = abi.read32(0x08077464);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08077468);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0807745B)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080774B0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 2;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x73, 0x0807748D)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(ui.func_0806A8E4, 0x08077491)) return;
            continue :blk 19;
        },
        16 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x73, 0x080774D3)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(func_0807725C, 0x08077503)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            if (!abi.call(func_0807737C, 0x08077507)) return;
            continue :blk 2;
        },
        19 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[2], 0xF);
            if (!abi.call(ui.func_0806A8C4, 0x0807749D)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(ui.func_0806A8E4, 0x080774D7)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_08076384, 0x080774A1)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.setRegNz(&rt.r[2], 0xF);
            if (!abi.call(ui.func_0806A8C4, 0x080774E3)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(4);
            if (!abi.call(func_08076688, 0x080774A5)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_08076778, 0x080774E7)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 2;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(func_080762A0, 0x080774EB)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn func_08077442() callconv(.c) void {
    if (!abi.enter(0x08077442)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080774B0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x34, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08077468);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0807745B)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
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
            abi.fetches(5);
            if (!sound.playSfxCall(0x73, 0x0807748D)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(ui.func_0806A8E4, 0x08077491)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x73, 0x080774D3)) return;
            continue :blk 16;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(func_0807725C, 0x08077503)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(func_0807737C, 0x08077507)) return;
            continue :blk 10;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[2], 0xF);
            if (!abi.call(ui.func_0806A8C4, 0x0807749D)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(ui.func_0806A8E4, 0x080774D7)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_08076384, 0x080774A1)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.setRegNz(&rt.r[2], 0xF);
            if (!abi.call(ui.func_0806A8C4, 0x080774E3)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(func_08076688, 0x080774A5)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(low_peel_9.func_08076778, 0x080774E7)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 10;
        },
        22 => {
            abi.fetches(4);
            if (!abi.call(func_080762A0, 0x080774EB)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn func_080789E8() callconv(.c) void {
    if (!abi.enter(0x080789E8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[1] = abi.read32(rt.r[5] +% 0x34);
            rt.r[0] = abi.read32(0x08078A98);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(24);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write32(rt.r[5] +% 0x34, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[5] +% 0x4, rt.r[1]);
            abi.write32(rt.r[5] +% 0x0, rt.r[7]);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            abi.write32(rt.r[5] +% 0x30, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[7] +% 0x2);
            abi.write8(rt.r[5] +% 0x9, @truncate(rt.r[0]));
            abi.write32(rt.r[5] +% 0xC, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x96);
            abi.write16(rt.r[5] +% 0x1C, @truncate(rt.r[0]));
            abi.write16(rt.r[5] +% 0x20, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6A, true);
            abi.write16(rt.r[5] +% 0x1E, @truncate(rt.r[0]));
            abi.write16(rt.r[5] +% 0x22, @truncate(rt.r[1]));
            abi.write16(rt.r[5] +% 0x24, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[4] = abi.read32(rt.r[5] +% 0x2C);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[6], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[1] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[6], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            rt.r[8] = rt.r[6];
            continue :blk 8;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read8(rt.r[7] +% 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            continue :blk 11;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(clusters_low_2.func_08077EB0, 0x08078A37)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x3);
            if (!abi.call(clusters_low_2.func_080787CC, 0x08078A8B)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08078A98);
            abi.write32(rt.r[5] +% 0x34, rt.r[0]);
            continue :blk 1;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(clusters_low_2.func_08077EB0, 0x08078A6D)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = rt.r[8];
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[4] +% 0x40, rt.r[0]);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            rt.r[1] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(9);
            rt.r[1] = rt.r[8];
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 6;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_08078ADC() callconv(.c) void {
    if (!abi.enter(0x08078ADC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[2] = abi.read16(rt.r[6] +% 0x24);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[6] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x26, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x08078B24);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[6] +% 0x28);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            abi.write16(rt.r[6] +% 0x28, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[5] = abi.read8(rt.r[6] +% 0x8);
            rt.r[4] = abi.read32(rt.r[6] +% 0x2C);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            abi.write16(rt.r[6] +% 0x26, @truncate(rt.r[2]));
            rt.r[5] = abi.read8(rt.r[6] +% 0x8);
            rt.r[4] = abi.read32(rt.r[6] +% 0x2C);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], 0x3);
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(clusters_low_2.func_08077EB0, 0x08078B17)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(7);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[7]));
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(8);
            rt.r[7] = abi.read16(rt.r[6] +% 0x28);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 2);
            abi.write8(rt.r[4] +% 0x13, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 1;
        },
        13 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_08078B5C() callconv(.c) void {
    if (!abi.enter(0x08078B5C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[3] = abi.read8(rt.r[2] +% 0x13);
            rt.r[1] = abi.read8(rt.r[2] +% 0x12);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 5);
            rt.r[4] = abi.read8(rt.r[2] +% 0x18);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x16);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x80, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 7);
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x14);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[1], 0x15);
            rt.r[1] = rt.sext8(abi.read8(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.r[1] = abi.read8(rt.r[2] +% 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xC);
            rt.r[1] = rt.sext8(abi.read8(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[0], 0xA);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xB);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0xD);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x16);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x16);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 8));
            abi.write8(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[1]));
            continue :blk 6;
        },
        11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x7F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x80, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 8);
            abi.write8(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7F);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 8);
            abi.write8(rt.r[2] +% 0x11, @truncate(rt.r[0]));
            continue :blk 2;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x7F);
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn func_08078C10() callconv(.c) void {
    if (!abi.enter(0x08078C10)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[12] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x23, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x14, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 7;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x82, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 9;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x15, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x3B, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(36);
            rt.r[3] = abi.read32(0x08078CB0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            rt.r[6] = abi.read8(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x08078CB4);
            abi.setRegNz(&rt.r[2], 0xF);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 4));
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.armAsr(rt.r[6], rt.r[0] & 0xFF));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 4));
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[1] & 0xFF));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[7] = rt.r[12];
            abi.setRegNz(&rt.r[7], rt.r[7] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 11;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x82);
            abi.setRegNz(&rt.r[1], 0xFF);
            rt.r[12] = rt.r[1];
            continue :blk 7;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08078C44);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x3B);
            continue :blk 9;
        },
        11 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_08079340() callconv(.c) void {
    if (!abi.enter(0x08079340)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[8] = rt.r[2];
            rt.r[1] = abi.read32(rt.r[6] +% 0x34);
            rt.r[0] = abi.read32(0x080793B0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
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
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write32(rt.r[6] +% 0x34, rt.r[0]);
            rt.r[5] = abi.read8(rt.r[6] +% 0x8);
            rt.r[4] = abi.read32(rt.r[6] +% 0x2C);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.r[9] = rt.r[8];
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x080793B0);
            abi.write32(rt.r[6] +% 0x34, rt.r[0]);
            continue :blk 1;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = rt.r[8];
            abi.write8(rt.r[4] +% 0x17, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_2.func_08079320, 0x08079393)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_080793B4() callconv(.c) void {
    if (!abi.enter(0x080793B4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[8] = rt.r[2];
            rt.r[1] = abi.read32(rt.r[6] +% 0x34);
            rt.r[0] = abi.read32(0x08079424);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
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
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write32(rt.r[6] +% 0x34, rt.r[0]);
            rt.r[5] = abi.read8(rt.r[6] +% 0x8);
            rt.r[4] = abi.read32(rt.r[6] +% 0x2C);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.r[9] = rt.r[8];
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08079424);
            abi.write32(rt.r[6] +% 0x34, rt.r[0]);
            continue :blk 1;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x50, true);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = rt.r[8];
            abi.write8(rt.r[4] +% 0x19, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_2.func_08079320, 0x08079407)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_08079428() callconv(.c) void {
    if (!abi.enter(0x08079428)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[1] = abi.read32(rt.r[6] +% 0x40);
            rt.r[5] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            abi.write32(rt.r[6] +% 0x40, rt.r[2]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.write32(rt.r[6] +% 0x40, rt.r[0]);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[6] +% 0x40, rt.r[0]);
            rt.cpuSub(null, rt.r[5], 0x11, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.r[1] = abi.read32(0x08079458);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080794A4 => { continue :blk 20; },
                0x080794A8 => continue :blk 3,
                0x080794B0 => continue :blk 4,
                0x080794B8 => continue :blk 5,
                0x080794C2 => continue :blk 6,
                0x080794D0 => continue :blk 7,
                0x080794DE => continue :blk 8,
                0x080794E6 => continue :blk 9,
                0x080794EE => continue :blk 10,
                0x080794F6 => continue :blk 11,
                0x080794FE => continue :blk 12,
                0x08079506 => continue :blk 13,
                0x0807950E => continue :blk 14,
                0x0807951C => continue :blk 15,
                0x0807952A => continue :blk 16,
                0x08079538 => continue :blk 17,
                0x08079546 => continue :blk 18,
                0x08079554 => continue :blk 19,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        2 => {
            abi.fetches(3);
            continue :blk 21;
        },
        3 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        4 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        8 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        9 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 24;
        },
        10 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 23;
            }
            continue :blk 25;
        },
        11 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if (rt.CPU_C) {
                continue :blk 23;
            }
            continue :blk 26;
        },
        12 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 23;
            }
            continue :blk 27;
        },
        13 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if (!rt.CPU_C) {
                continue :blk 23;
            }
            continue :blk 28;
        },
        14 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 29;
        },
        15 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 30;
        },
        16 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 23;
            }
            continue :blk 31;
        },
        17 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 23;
            }
            continue :blk 32;
        },
        18 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 23;
            }
            continue :blk 33;
        },
        19 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x18);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 34;
            }
            continue :blk 23;
        },
        20 => {
            abi.fetches(4);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[2]));
            continue :blk 21;
        },
        21 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        22 => {
            abi.fetches(3);
            continue :blk 34;
        },
        23 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08079570);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(tail_low.func_0807B454, 0x0807956D)) return;
            continue :blk 35;
        },
        24 => {
            abi.fetches(3);
            continue :blk 34;
        },
        25 => {
            abi.fetches(3);
            continue :blk 34;
        },
        26 => {
            abi.fetches(3);
            continue :blk 34;
        },
        27 => {
            abi.fetches(3);
            continue :blk 34;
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
            abi.fetches(3);
            continue :blk 34;
        },
        31 => {
            abi.fetches(3);
            continue :blk 34;
        },
        32 => {
            abi.fetches(3);
            continue :blk 34;
        },
        33 => {
            abi.fetches(3);
            continue :blk 34;
        },
        34 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[6] +% 0x40);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            abi.write32(rt.r[6] +% 0x40, rt.r[0]);
            continue :blk 21;
        },
        35 => {
            abi.fetches(3);
            continue :blk 21;
        },
        else => unreachable,
    }
}

pub fn func_08079708() callconv(.c) void {
    if (!abi.enter(0x08079708)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 7, 14 });
            rt.r[13] -%= 0x4C;
            rt.r[7] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(low_peel_9.func_08079A74, 0x08079717)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.write32(rt.r[7] +% 0x44, rt.r[1]);
            rt.r[0] = abi.read32(0x08079744);
            abi.setRegNz(&rt.r[1], 0xAA);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08079748);
            abi.setRegNz(&rt.r[1], 0x55);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08079744);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[2] = abi.read32(0x0807974C);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 2;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.r[0] = abi.read32(0x080797C4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x44);
            if (!abi.call(tail_low.func_0807B450, 0x08079771)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[2], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 20);
            rt.r[1] = abi.read32(rt.r[7] +% 0x44);
            if (!abi.call(tail_low.func_0807B450, 0x08079789)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(25);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 24);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080797C8);
            abi.setRegNz(&rt.r[1], 0xAA);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x080797CC);
            abi.setRegNz(&rt.r[1], 0x55);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x080797C8);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[2] = abi.read32(0x080797D0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            continue :blk 11;
        },
        10 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 8;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4C;
            popRegsSeq(&.{ 4, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_08079716() callconv(.c) void {
    if (!abi.enter(0x08079716)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.write32(rt.r[7] +% 0x44, rt.r[1]);
            rt.r[0] = abi.read32(0x08079744);
            abi.setRegNz(&rt.r[1], 0xAA);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08079748);
            abi.setRegNz(&rt.r[1], 0x55);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08079744);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[2] = abi.read32(0x0807974C);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 1;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.r[0] = abi.read32(0x080797C4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x44);
            if (!abi.call(tail_low.func_0807B450, 0x08079771)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[2], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 20);
            rt.r[1] = abi.read32(rt.r[7] +% 0x44);
            if (!abi.call(tail_low.func_0807B450, 0x08079789)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(25);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 24);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080797C8);
            abi.setRegNz(&rt.r[1], 0xAA);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x080797CC);
            abi.setRegNz(&rt.r[1], 0x55);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x080797C8);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[2] = abi.read32(0x080797D0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 7;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4C;
            popRegsSeq(&.{ 4, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_080797FC() callconv(.c) void {
    if (!abi.enter(0x080797FC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 7, 14 });
            rt.r[13] -%= 0x8;
            rt.r[7] = rt.r[13];
            rt.r[0] = abi.read32(0x0807983C);
            rt.r[1] = abi.read32(0x0807983C);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(0x08079840);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            if (!abi.call(func_08079708, 0x0807981F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x2, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08079844);
            abi.write32(rt.r[7] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x28, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x4, true);
            abi.write32(rt.r[7] +% 0x4, rt.r[1]);
            continue :blk 2;
        },
        7 => {
            abi.fetches(37);
            rt.r[0] = abi.read32(0x080798B0);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(0x080798B4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x4);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(0x080798B8);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x8);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(0x080798BC);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(rt.r[2] +% 0xC);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(0x080798C0);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x10);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(0x080798C4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x14, true);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_08079AE0() callconv(.c) void {
    if (!abi.enter(0x08079AE0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            pushRegs(&.{ 7, 14 });
            rt.r[13] -%= 0xC;
            rt.r[7] = rt.r[13];
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.write32(rt.r[7] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(hw.func_08079958, 0x08079B0B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08079B2C);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(tail_low.func_0807B454, 0x08079B1B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 24);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08079B58);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(hw.func_08079A00, 0x08079B9F)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08079B5C);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(tail_low.func_0807B454, 0x08079B45)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            continue :blk 1;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 11;
        },
        10 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 24);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        12 => {
            abi.fetches(3);
            continue :blk 6;
        },
        13 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08079B8C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x14, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08079B90);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08079B94);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 15;
        },
        15 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn func_08079BE8() callconv(.c) void {
    if (!abi.enter(0x08079BE8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(51);
            pushRegs(&.{ 4, 7, 14 });
            rt.r[13] -%= 0xA4;
            rt.r[7] = rt.r[13];
            abi.write32(rt.r[7] +% 0x4, rt.r[1]);
            abi.write32(rt.r[7] +% 0x8, rt.r[2]);
            abi.write32(rt.r[7] +% 0xC, rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08079C58);
            rt.r[1] = abi.read32(0x08079C58);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(0x08079C5C);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x98, true);
            rt.r[0] = abi.read32(0x08079C60);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x98, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x98, true);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] ^ rt.r[2]);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x9C, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x18, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x14, true);
            rt.r[1] = abi.read32(0x08079C64);
            rt.r[2] = abi.read32(0x08079C60);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x14, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(27);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9C, true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x98, true);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            abi.write32(rt.r[2] +% 0x0, rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x14, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x14, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x14, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 1;
        },
        4 => {
            abi.fetches(32);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x18, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(0x08079CE0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.armLsl(rt.r[0], rt.r[2] & 0xFF));
            rt.r[2] = abi.read32(rt.r[7] +% 0x4);
            abi.setRegNz(&rt.r[3], 0xE0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 20);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[7] +% 0x10, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA0, true);
            rt.r[1] = abi.read32(rt.r[7] +% 0x10);
            rt.r[2] = abi.read32(rt.r[7] +% 0x8);
            rt.r[3] = abi.read32(rt.r[7] +% 0xC);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            if (!tail_low.callViaR4Call(0x08079CD7)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[13] +%= 0xA4;
            popRegsSeq(&.{ 4, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08079D48() callconv(.c) void {
    if (!abi.enter(0x08079D48)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(53);
            pushRegs(&.{ 4, 7, 14 });
            rt.r[13] -%= 0x124;
            rt.r[7] = rt.r[13];
            abi.write32(rt.r[7] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08079DBC);
            rt.r[1] = abi.read32(0x08079DBC);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(0x08079DC0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x88);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[0], true);
            rt.r[0] = abi.read32(0x08079DC4);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x88);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x88);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[3], true);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] ^ rt.r[2]);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x8A);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.r[1] = abi.read32(0x08079DC8);
            rt.r[2] = abi.read32(0x08079DC4);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(29);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x8A);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x88);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[3], true);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            abi.write32(rt.r[2] +% 0x0, rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 1;
        },
        4 => {
            abi.fetches(42);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x8E);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(0x08079E6C);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.armLsl(rt.r[0], rt.r[2] & 0xFF));
            abi.setRegNz(&rt.r[2], 0xE0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 20);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.write32(rt.r[7] +% 0x8, rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x8C);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[3], true);
            rt.r[1] = abi.read32(0x08079E6C);
            rt.r[2] = abi.read32(rt.r[1] +% 0x18);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x8E);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[2] = abi.read32(rt.r[7] +% 0x8);
            abi.setRegNz(&rt.r[3], 0x8C);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[3], true);
            rt.r[3] = abi.read16(rt.r[4] +% 0x0);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            if (!tail_low.callViaR4Call(0x08079E53)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[1], true);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x90);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[13] +%= 0x124;
            popRegsSeq(&.{ 4, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807A0E0() callconv(.c) void {
    if (!abi.enter(0x0807A0E0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xA, true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x78);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(low_peel_5.func_0807A288, 0x0807A103)) return;
            continue :blk 3;
        },
        2 => {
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
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            rt.r[13] +%= 0x80;
            popRegsSeq(&.{ 4, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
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
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(low_peel_9.func_08079F1C, 0x0807A0E1)) return;
            continue :blk 0;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7D, true);
            abi.setRegNz(&rt.r[1], 0x6);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7E, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7E, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x7D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(3);
            continue :blk 16;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(low_peel_9.func_08079F1C, 0x0807A179)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(low_peel_9.func_08079A74, 0x0807A199)) return;
            continue :blk 18;
        },
        17 => {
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
            continue :blk 13;
        },
        18 => {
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
            continue :blk 19;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0807A1D4);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(3);
            continue :blk 22;
        },
        21 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x78);
            if (!abi.call(low_peel_5.func_08079FE8, 0x0807A1E1)) return;
            continue :blk 23;
        },
        22 => {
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
            continue :blk 7;
        },
        23 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 25;
        },
        24 => {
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
            continue :blk 19;
        },
        25 => {
            abi.fetches(3);
            continue :blk 22;
        },
        else => unreachable,
    }
}

pub fn func_0807A2B4() callconv(.c) void {
    if (!abi.enter(0x0807A2B4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 7, 14 });
            rt.r[13] -%= 0x50;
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
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(low_peel_9.func_08079F1C, 0x0807A2DB)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0807A2CC);
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[13] +%= 0x50;
            popRegsSeq(&.{ 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 4;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(low_peel_9.func_08079A74, 0x0807A2FB)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(30);
            rt.r[0] = abi.read32(0x0807A33C);
            rt.r[1] = abi.read32(0x0807A33C);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(0x0807A340);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            rt.r[3] = abi.read32(0x0807A344);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[2] = abi.read16(rt.r[2] +% 0x10);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x0807A348);
            rt.r[2] = abi.read32(0x0807A344);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[2] = abi.read32(rt.r[1] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(0x0807A344);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.armLsl(rt.r[0], rt.r[2] & 0xFF));
            abi.setRegNz(&rt.r[2], 0xE0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 20);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.write32(rt.r[7] +% 0x8, rt.r[1]);
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0807A348);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x8);
            if (!abi.call(low_peel_5.func_08079FE8, 0x0807A355)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0807A3AC);
            rt.r[1] = abi.read32(0x0807A3AC);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(0x0807A3B0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 4;
        },
        12 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x0807A384);
            rt.r[0] = abi.read32(0x0807A384);
            rt.r[1] = abi.read32(0x0807A384);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.write32(rt.r[7] +% 0x4, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[7] +% 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.write32(rt.r[7] +% 0x8, rt.r[1]);
            continue :blk 8;
        },
        14 => {
            abi.fetches(3);
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn func_0807A460() callconv(.c) void {
    if (!abi.enter(0x0807A460)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(36);
            pushRegs(&.{ 7, 14 });
            rt.r[13] -%= 0x10;
            rt.r[7] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[1] = abi.read32(0x0807A4AC);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.armLsl(rt.r[0], rt.r[2] & 0xFF));
            abi.setRegNz(&rt.r[2], 0xE0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 20);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.write32(rt.r[7] +% 0x8, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            rt.r[1] = abi.read32(0x0807A4B0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x0807A4B0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0807A4B4);
            abi.setRegNz(&rt.r[1], 0xAA);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0807A4B8);
            abi.setRegNz(&rt.r[1], 0x55);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0807A4B4);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0807A4AC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x18);
            abi.write32(rt.r[7] +% 0x4, rt.r[1]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            rt.cpuSub(&rt.r[1], rt.r[0], 0x1, true);
            abi.write32(rt.r[7] +% 0x4, rt.r[1]);
            continue :blk 1;
        },
        4 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[7] +% 0x8);
            rt.cpuSub(&rt.r[1], rt.r[0], 0x1, true);
            abi.write32(rt.r[7] +% 0x8, rt.r[1]);
            rt.r[0] = abi.read32(0x0807A528);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xE, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x0807A52C);
            rt.r[1] = abi.read32(rt.r[7] +% 0x8);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[2], 0xFF);
            if (!abi.call(tail_low.func_0807B458, 0x0807A4F1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0xFF);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[13] +%= 0x10;
            popRegsSeq(&.{ 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn func_0807A538() callconv(.c) void {
    if (!abi.enter(0x0807A538)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 7, 14 });
            rt.r[13] -%= 0x4C;
            rt.r[7] = rt.r[13];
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
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(low_peel_9.func_08079A74, 0x0807A55F)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0807A550);
            continue :blk 4;
        },
        3 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(0x0807A590);
            rt.r[1] = abi.read32(0x0807A590);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(0x0807A594);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            rt.r[2] = abi.read32(0x0807A598);
            rt.r[2] = abi.read16(rt.r[2] +% 0x24);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4C;
            popRegsSeq(&.{ 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0807A628);
            rt.r[1] = abi.read32(0x0807A628);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(0x0807A62C);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x6, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 4;
        },
        10 => {
            abi.fetches(3);
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x4, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(func_0807A460, 0x0807A5BB)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x4, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x6, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x6, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x6, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x2, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 5;
        },
        15 => {
            abi.fetches(3);
            continue :blk 9;
        },
        16 => {
            abi.fetches(3);
            continue :blk 12;
        },
        17 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn func_0807A6F4() callconv(.c) void {
    if (!abi.enter(0x0807A6F4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 7, 14 });
            rt.r[13] -%= 0x50;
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
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(low_peel_9.func_08079A74, 0x0807A71B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0807A70C);
            continue :blk 4;
        },
        3 => {
            abi.fetches(25);
            rt.r[0] = abi.read32(0x0807A754);
            rt.r[1] = abi.read32(0x0807A754);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(0x0807A758);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            rt.r[2] = abi.read32(0x0807A75C);
            rt.r[2] = abi.read16(rt.r[2] +% 0x24);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x0807A760);
            rt.r[1] = abi.read32(0x0807A764);
            rt.r[2] = abi.read32(rt.r[1] +% 0x18);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[13] +%= 0x50;
            popRegsSeq(&.{ 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0807A760);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0807A820);
            rt.r[1] = abi.read32(0x0807A820);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(0x0807A824);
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
        10 => {
            abi.fetches(3);
            continue :blk 12;
        },
        11 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[7] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(low_peel_9.func_0807A638, 0x0807A78D)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(27);
            rt.r[0] = abi.read32(0x0807A7F4);
            rt.r[1] = abi.read32(0x0807A7F4);
            rt.r[2] = abi.read32(0x0807A7F8);
            rt.r[3] = abi.read32(rt.r[2] +% 0x18);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0807A7F8);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x18);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[7] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 5;
        },
        15 => {
            abi.fetches(3);
            continue :blk 9;
        },
        16 => {
            abi.fetches(3);
            continue :blk 12;
        },
        17 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4C, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4C, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn func_0807AF64() callconv(.c) void {
    if (!abi.enter(0x0807AF64)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[8] = rt.r[2];
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            rt.r[4] = abi.read32(rt.r[5] +% 0x8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[12] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[5] +% 0xC);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[6], true);
            abi.setRegNz(&rt.r[3], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = rt.r[8];
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.write8(rt.r[1] +% 0x8, @truncate(rt.r[7]));
            rt.r[1] = abi.read8(rt.r[5] +% 0x2);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[3] = abi.read32(rt.r[5] +% 0xC);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.write32(rt.r[0] +% 0x4, rt.r[1]);
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        6 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[4] +% 0x8);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[5] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            continue :blk 5;
        },
        8 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[4] +% 0x4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = rt.r[12];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.r[12] = rt.r[4];
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            continue :blk 6;
        },
        11 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write32(rt.r[0] +% 0x4, rt.r[2]);
            abi.write32(rt.r[4] +% 0x4, rt.r[0]);
            continue :blk 7;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            continue :blk 14;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = rt.r[12];
            abi.write32(rt.r[2] +% 0x4, rt.r[0]);
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write32(rt.r[0] +% 0x4, rt.r[4]);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_0807B090() callconv(.c) void {
    if (!abi.enter(0x0807B090)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[12] = rt.r[1];
            rt.r[1] = abi.read32(rt.r[4] +% 0xC);
            rt.r[2] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[12], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[6] = abi.read32(rt.r[4] +% 0x4);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[9] = rt.r[7];
            rt.r[8] = rt.r[3];
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(8);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xC, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        12 => {
            abi.fetches(10);
            rt.r[2] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[0] +%= rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x8, rt.r[7]);
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        16 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x4, rt.r[3]);
            continue :blk 17;
        },
        17 => {
            abi.fetches(10);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            continue :blk 15;
        },
        else => unreachable,
    }
}


pub fn func_0807B634() callconv(.c) void {
    if (!abi.enter(0x0807B634)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                hw.func_0807B6A2(); return;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[2], 0x0);
            pushRegs(&.{ 4 });
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[4], rt.r[4] << 28);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            popRegsSeq(&.{ 4 });
            rt.recompReturn(rt.r[14]); return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            abi.setRegNz(&rt.r[3], rt.r[3] << 4);
            continue :blk 4;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if (rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            continue :blk 8;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 1);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 1);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[4]);
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 2);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 2);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[4]);
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 3);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 3);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[4]);
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 4);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 4);
            continue :blk 10;
        },
        else => unreachable,
    }
}


pub fn func_0807B76C() callconv(.c) void {
    if (!abi.enter(0x0807B76C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(rt.r[1] +% 0xC);
            rt.r[5] = abi.read32(rt.r[1] +% 0x10);
            rt.r[7] = abi.read32(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(0x0807B798);
            rt.r[2] = abi.read32(0x0807B79C);
            rt.r[3] = abi.read32(0x0807B7A0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(34);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[2] = abi.read32(0x0807B8A4);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[5]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(0x0807B8A8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[2] = rt.r[13];
            rt.r[1] = abi.read32(0x0807B8AC);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[6] << 4);
            rt.r[0] = abi.read32(0x0807B8B0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[2] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[7] << 7);
            abi.setRegNz(&rt.r[0], 0x7F);
            rt.r[3] = abi.read8(rt.r[2] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x7, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.r[6] = abi.read32(0x0807B804);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 8;
        },
        11 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 8;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[1] +% 0x8);
            rt.r[0] = abi.read32(0x0807B7E0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[2], true);
            rt.cpuSub(null, rt.r[2], 0x38, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807B800);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 10;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 21;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_5.func_0807CE54, 0x0807B7ED)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0807B830);
            rt.cpuAdd(&rt.r[6], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFF);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[1], 0x80, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], rt.r[5] << 24);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[5] >> 8);
            continue :blk 5;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 21;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 26;
        },
        25 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdc(&rt.r[5], rt.r[5], rt.r[1], true);
            continue :blk 28;
        },
        27 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 26;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807B8A0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 21;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], rt.r[5] << 31);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[5] >> 1);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            continue :blk 21;
        },
        else => unreachable,
    }
}

pub fn func_0807B8B4() callconv(.c) void {
    if (!abi.enter(0x0807B8B4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[1] = abi.read32(rt.r[2] +% 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 12);
            rt.r[3] = abi.read16(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 17);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 21);
            rt.r[2] = abi.read8(rt.r[2] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 7);
            abi.write32(rt.r[6] +% 0x4, rt.r[0]);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807B93C);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[5]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[5]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(17);
            rt.r[1] = abi.read32(0x0807B980);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            abi.write32(rt.r[6] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[4] >> 24);
            abi.setRegNz(&rt.r[2], rt.r[5] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 8);
            rt.r[2] = abi.read32(0x0807B984);
            rt.r[3] = abi.read32(0x0807B988);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write32(rt.r[6] +% 0xC, rt.r[0]);
            abi.write32(rt.r[6] +% 0x10, rt.r[1]);
            continue :blk 9;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            continue :blk 9;
        },
        6 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0807B920);
            abi.write32(rt.r[6] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[4] >> 24);
            abi.setRegNz(&rt.r[2], rt.r[5] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 8);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x0807B924);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            continue :blk 9;
        },
        8 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6, 7, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            continue :blk 14;
        },
        11 => {
            abi.fetches(5);
            abi.write32(rt.r[6] +% 0xC, rt.r[4]);
            abi.write32(rt.r[6] +% 0x10, rt.r[5]);
            continue :blk 9;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[6] +% 0x0, rt.r[0]);
            continue :blk 11;
        },
        13 => {
            abi.fetches(3);
            abi.write32(rt.r[6] +% 0x0, rt.r[1]);
            continue :blk 11;
        },
        14 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[3], rt.r[4] >> 31);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x8);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[6] +% 0x8, rt.r[0]);
            rt.cpuSub(null, rt.r[5], rt.r[7], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn func_0807C400() callconv(.c) void {
    if (!abi.enter(0x0807C400)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.r[13] -%= 0x1C;
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            abi.write32(rt.r[13] +% 0x18, rt.r[1]);
            rt.r[0] = rt.r[13] +% 0x14;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807B8B4, 0x0807C411)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 2;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 8;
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
                continue :blk 5;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.r[13] +%= 0x1C;
            popRegsSeq(&.{ 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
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
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(0x0807C444);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 5;
        },
        14 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 8;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1E, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x3C);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            if (!abi.call(low_peel_5.func_0807CE54, 0x0807C463)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn func_0807C508() callconv(.c) void {
    if (!abi.enter(0x0807C508)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[2] = abi.read32(rt.r[0] +% 0xC);
            rt.r[6] = abi.read32(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 1;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0xFF);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 13);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0807C5B0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.r[0] = abi.read32(0x0807C5B4);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[2]);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[5] << 23);
            rt.r[0] = abi.read32(0x0807C5B8);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[1]);
            abi.setRegNz(&rt.r[1], rt.r[6] << 31);
            rt.r[0] = abi.read32(0x0807C5BC);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            popRegsSeq(&.{ 4, 5, 6, 15 });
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
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0xFF);
            abi.setRegNz(&rt.r[2], 0x0);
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
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 5;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[3], 0x7E);
            rt.cpuSub(&rt.r[3], 0, rt.r[3], true);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x7F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 9;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 20;
        },
        18 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], rt.armLsr(rt.r[2], rt.r[0] & 0xFF));
            continue :blk 20;
        },
        19 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x7F, true);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 7);
            continue :blk 5;
        },
        21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x3F, true);
            continue :blk 24;
        },
        23 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x40, true);
            continue :blk 24;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 1);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            continue :blk 20;
        },
        else => unreachable,
    }
}

pub fn func_0807C5C0() callconv(.c) void {
    if (!abi.enter(0x0807C5C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 9);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 9);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 31);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x7F, true);
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 23);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[3] +% 0xC, rt.r[0]);
            continue :blk 9;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 9;
        },
        6 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x7E, true);
            abi.write32(rt.r[3] +% 0x8, rt.r[4]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x0807C600);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 13);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(3);
            popRegsSeq(&.{ 4, 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        10 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 14;
        },
        11 => {
            abi.fetches(4);
            abi.write32(rt.r[3] +% 0xC, rt.r[2]);
            continue :blk 9;
        },
        12 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 11;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn func_0807CD84() callconv(.c) void {
    if (!abi.enter(0x0807CD84)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[13] -%= 0x14;
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.r[0] = rt.r[13] +% 0x10;
            rt.r[1] = rt.r[13];
            if (!abi.call(func_0807C5C0, 0x0807CD93)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 2;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 8;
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
                continue :blk 5;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.r[13] +%= 0x14;
            popRegsSeq(&.{ 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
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
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.r[1] = abi.read32(0x0807CDC4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 5;
        },
        14 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 8;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1E, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.armLsr(rt.r[1], rt.r[0] & 0xFF));
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn func_0807FFFA() callconv(.c) void {
    if (!abi.enter(0x0807FFFA)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            continue :blk 2;
        },
        2 => {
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
            continue :blk 3;
        },
        3 => {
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

pub fn func_0807FFFC() callconv(.c) void {
    if (!abi.enter(0x0807FFFC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            continue :blk 1;
        },
        1 => {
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
            continue :blk 2;
        },
        2 => {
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


test "low_peel_13 exports are callable" {
    try std.testing.expect(@TypeOf(func_08063ADC) == fn () callconv(.c) void);
    try std.testing.expect(@TypeOf(func_0807FFFC) == fn () callconv(.c) void);
}
