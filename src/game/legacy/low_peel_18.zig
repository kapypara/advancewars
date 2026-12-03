//! Low-ROM (< 0x08080000) block-peeled wave 18 (>500 reachable lines, first 45).

const std = @import("std");
const rt = @import("runtime");
const ai = @import("../ai.zig");
const abi = @import("../abi.zig");
const save_flash = @import("../save_flash.zig");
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
            rt.g_ret = 0; math.func_0807B44C();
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
            if (!abi.call(save_flash.func_080796E0, 0x08069E53)) return;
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

test "low_peel_18 exports are callable" {
    try std.testing.expect(@TypeOf(math.func_0807BC60) == fn () callconv(.c) void);
}
