//! Low-ROM (< 0x08080000) block-peeled wave 19 (>500 reachable lines, remaining 46 — 100% low-ROM complete).

const std = @import("std");
const rt = @import("runtime");
const abi = @import("../abi.zig");
const crt = @import("../crt.zig");
const campaign = @import("../campaign.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const clusters_low_2 = @import("clusters_low_2.zig");
const co = @import("../co.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hw = @import("../hw.zig");
const low_peel_1 = @import("low_peel_1.zig");
const low_peel_10 = @import("low_peel_10.zig");
const low_peel_13 = @import("low_peel_13.zig");
const low_peel_14 = @import("low_peel_14.zig");
const low_peel_17 = @import("low_peel_17.zig");
const low_peel_3 = @import("low_peel_3.zig");
const low_peel_4 = @import("low_peel_4.zig");
const low_peel_5 = @import("low_peel_5.zig");
const low_peel_6 = @import("low_peel_6.zig");
const low_peel_9 = @import("low_peel_9.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const menu = @import("../menu.zig");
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

pub fn func_08008B34() callconv(.c) void {
    if (!abi.enter(0x08008B34)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x08008B7C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08008B80);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[7] = abi.read32(0x08008B84);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[6], 0x7, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080088F8, 0x08008B69)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0xD, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            continue :blk 8;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08008B88);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08008BC4 => continue :blk 9,
                0x08008C04 => continue :blk 11,
                0x08008E16 => continue :blk 14,
                0x08008C68 => continue :blk 13,
                0x08008BDE => continue :blk 10,
                0x08008C42 => continue :blk 12,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        7 => {
            abi.fetches(3);
            continue :blk 15;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0800889C, 0x08008BCD)) return;
            continue :blk 18;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800C0DC, 0x08008BE7)) return;
            continue :blk 19;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0800889C, 0x08008C0D)) return;
            continue :blk 20;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800C0DC, 0x08008C4B)) return;
            continue :blk 21;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800C0DC, 0x08008C71)) return;
            continue :blk 22;
        },
        14 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080096F4, 0x08008CE5)) return;
            continue :blk 23;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800C0DC, 0x08008CA7)) return;
            continue :blk 24;
        },
        17 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_08008954, 0x08008CB7)) return;
            continue :blk 25;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 26;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        24 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menu.func_080079D8, 0x08008CAF)) return;
            continue :blk 17;
        },
        25 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menu.func_080079D8, 0x08008BF3)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!map.terrain.readTileGridCall(0x08008BFD)) return;
            continue :blk 41;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 42;
        },
        30 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800C0DC, 0x08008C25)) return;
            continue :blk 43;
        },
        31 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menu.func_080079D8, 0x08008C57)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!map.terrain.readTileGridCall(0x08008C61)) return;
            continue :blk 44;
        },
        33 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menu.func_080079D8, 0x08008C7D)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!map.terrain.readTileGridCall(0x08008C87)) return;
            continue :blk 45;
        },
        35 => {
            abi.fetches(3);
            continue :blk 14;
        },
        36 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0800889C, 0x08008CF5)) return;
            continue :blk 46;
        },
        37 => {
            abi.fetches(3);
            continue :blk 14;
        },
        38 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800C0DC, 0x08008CC7)) return;
            continue :blk 47;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 48;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 10;
        },
        41 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x36);
            continue :blk 49;
        },
        42 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 50;
        },
        43 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        44 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x36);
            continue :blk 49;
        },
        45 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x14);
            continue :blk 49;
        },
        46 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        47 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!map.terrain.readTileGridCall(0x08008CD1)) return;
            continue :blk 55;
        },
        48 => {
            abi.fetches(3);
            continue :blk 10;
        },
        49 => {
            abi.fetches(4);
            if (!map.terrain.writeTileGridCall(0x08008C91)) return;
            continue :blk 56;
        },
        50 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 30;
        },
        51 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menu.func_080079D8, 0x08008C31)) return;
            continue :blk 52;
        },
        52 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!map.terrain.readTileGridCall(0x08008C3B)) return;
            continue :blk 57;
        },
        53 => {
            abi.fetches(3);
            continue :blk 58;
        },
        54 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08008D04);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08008D30 => continue :blk 59,
                0x08008DF6 => continue :blk 58,
                0x08008D98 => continue :blk 60,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        55 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08008CDB)) return;
            continue :blk 61;
        },
        56 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menu.func_08007CC4, 0x08008C99)) return;
            continue :blk 62;
        },
        57 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x36);
            continue :blk 49;
        },
        58 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 63;
        },
        59 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080088F8, 0x08008D39)) return;
            continue :blk 64;
        },
        60 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080088F8, 0x08008DA1)) return;
            continue :blk 65;
        },
        61 => {
            abi.fetches(3);
            continue :blk 14;
        },
        62 => {
            abi.fetches(3);
            continue :blk 14;
        },
        63 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800C0DC, 0x08008E03)) return;
            continue :blk 66;
        },
        64 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        65 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 70;
            }
            continue :blk 69;
        },
        66 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!map.terrain.readTileGridCall(0x08008E0D)) return;
            continue :blk 71;
        },
        67 => {
            abi.fetches(5);
            rt.r[3] = abi.read32(0x08008D8C);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 73;
            }
            continue :blk 72;
        },
        68 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x13);
            continue :blk 63;
        },
        69 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x16);
            continue :blk 63;
        },
        70 => {
            abi.fetches(5);
            rt.r[3] = abi.read32(0x08008E1C);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 75;
            }
            continue :blk 74;
        },
        71 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08008E17)) return;
            continue :blk 14;
        },
        72 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[7] = abi.read32(0x08008D90);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x08008D94);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0xC, true);
            if (rt.CPU_Z) {
                continue :blk 68;
            }
            continue :blk 73;
        },
        73 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 58;
            }
            continue :blk 76;
        },
        74 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[7] = abi.read32(0x08008E20);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read32(0x08008E24);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0xC, true);
            if (rt.CPU_Z) {
                continue :blk 77;
            }
            continue :blk 75;
        },
        75 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 58;
            }
            continue :blk 78;
        },
        76 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08008D90);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[7] = abi.read32(0x08008D94);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 58;
            }
            continue :blk 68;
        },
        77 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x16);
            continue :blk 58;
        },
        78 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[3] = abi.read32(0x08008E20);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[7] = abi.read32(0x08008E24);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 58;
            }
            continue :blk 77;
        },
        else => unreachable,
    }
}

pub fn func_0800A6F8() callconv(.c) void {
    if (!abi.enter(0x0800A6F8)) return;
    @setEvalBranchQuota(100_000);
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
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0800A9B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A70B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A813)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A719)) return;
            continue :blk 12;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        10 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A913)) return;
            continue :blk 17;
        },
        11 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800A9B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        13 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A75F)) return;
            continue :blk 22;
        },
        14 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800A9B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 23;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A821)) return;
            continue :blk 24;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 27;
        },
        18 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A96D)) return;
            continue :blk 28;
        },
        19 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A725)) return;
            continue :blk 29;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A73F)) return;
            continue :blk 30;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 31;
        },
        23 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A7B9)) return;
            continue :blk 32;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        25 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A867)) return;
            continue :blk 35;
        },
        26 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800A9B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 36;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A91F)) return;
            continue :blk 37;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 38;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 39;
        },
        30 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            continue :blk 40;
        },
        31 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A76B)) return;
            continue :blk 41;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 42;
        },
        33 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A82D)) return;
            continue :blk 43;
        },
        34 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A847)) return;
            continue :blk 44;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 45;
        },
        36 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A8C1)) return;
            continue :blk 46;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        38 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A979)) return;
            continue :blk 49;
        },
        39 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009100, 0x0800A731)) return;
            continue :blk 50;
        },
        40 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A749)) return;
            continue :blk 51;
        },
        41 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        42 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A7C5)) return;
            continue :blk 54;
        },
        43 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 55;
        },
        44 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A851)) return;
            continue :blk 56;
        },
        45 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A873)) return;
            continue :blk 57;
        },
        46 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 58;
        },
        47 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A92B)) return;
            continue :blk 59;
        },
        48 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A945)) return;
            continue :blk 60;
        },
        49 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 62;
            }
            continue :blk 61;
        },
        50 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 21;
        },
        51 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009F54, 0x0800A751)) return;
            continue :blk 8;
        },
        52 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A777)) return;
            continue :blk 63;
        },
        53 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A791)) return;
            continue :blk 64;
        },
        54 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 66;
            }
            continue :blk 65;
        },
        55 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009100, 0x0800A839)) return;
            continue :blk 67;
        },
        56 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009F54, 0x0800A859)) return;
            continue :blk 16;
        },
        57 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 69;
            }
            continue :blk 68;
        },
        58 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A8CD)) return;
            continue :blk 70;
        },
        59 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 71;
        },
        60 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A94F)) return;
            continue :blk 72;
        },
        61 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A985)) return;
            continue :blk 73;
        },
        62 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A99F)) return;
            continue :blk 74;
        },
        63 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 75;
        },
        64 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A79B)) return;
            continue :blk 76;
        },
        65 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A7D1)) return;
            continue :blk 77;
        },
        66 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A7EB)) return;
            continue :blk 78;
        },
        67 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 34;
        },
        68 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A87F)) return;
            continue :blk 79;
        },
        69 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A899)) return;
            continue :blk 80;
        },
        70 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 82;
            }
            continue :blk 81;
        },
        71 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_14.func_08009100, 0x0800A937)) return;
            continue :blk 83;
        },
        72 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_14.func_08009F54, 0x0800A957)) return;
            continue :blk 11;
        },
        73 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 84;
        },
        74 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A9A9)) return;
            continue :blk 85;
        },
        75 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009100, 0x0800A783)) return;
            continue :blk 86;
        },
        76 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009F54, 0x0800A7A3)) return;
            continue :blk 14;
        },
        77 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 66;
            }
            continue :blk 87;
        },
        78 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A7F5)) return;
            continue :blk 88;
        },
        79 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 69;
            }
            continue :blk 89;
        },
        80 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A8A3)) return;
            continue :blk 90;
        },
        81 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A8D9)) return;
            continue :blk 91;
        },
        82 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A8F3)) return;
            continue :blk 92;
        },
        83 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 48;
        },
        84 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_14.func_08009100, 0x0800A991)) return;
            continue :blk 93;
        },
        85 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_14.func_08009F54, 0x0800A9B1)) return;
            continue :blk 19;
        },
        86 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 53;
        },
        87 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009100, 0x0800A7DD)) return;
            continue :blk 94;
        },
        88 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009F54, 0x0800A7FD)) return;
            continue :blk 1;
        },
        89 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009100, 0x0800A88B)) return;
            continue :blk 95;
        },
        90 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009F54, 0x0800A8AB)) return;
            continue :blk 26;
        },
        91 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 82;
            }
            continue :blk 96;
        },
        92 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 97;
        },
        93 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 62;
        },
        94 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 66;
        },
        95 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 69;
        },
        96 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009100, 0x0800A8E5)) return;
            continue :blk 98;
        },
        97 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A8FD)) return;
            continue :blk 99;
        },
        98 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 82;
        },
        99 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009F54, 0x0800A905)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn func_0800A742() callconv(.c) void {
    if (!abi.enter(0x0800A742)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A749)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009F54, 0x0800A751)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A75F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800A9B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A7B9)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0800A9B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A76B)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A7C5)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A813)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A777)) return;
            continue :blk 21;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A791)) return;
            continue :blk 22;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        18 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A913)) return;
            continue :blk 27;
        },
        20 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800A9B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 30;
        },
        22 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A79B)) return;
            continue :blk 31;
        },
        23 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A7D1)) return;
            continue :blk 32;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A7EB)) return;
            continue :blk 33;
        },
        25 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A821)) return;
            continue :blk 34;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 37;
        },
        28 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A96D)) return;
            continue :blk 38;
        },
        29 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        30 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009100, 0x0800A783)) return;
            continue :blk 39;
        },
        31 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009F54, 0x0800A7A3)) return;
            continue :blk 4;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 40;
        },
        33 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A7F5)) return;
            continue :blk 41;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        35 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A867)) return;
            continue :blk 44;
        },
        36 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800A9B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 45;
        },
        37 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A91F)) return;
            continue :blk 46;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 47;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 16;
        },
        40 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009100, 0x0800A7DD)) return;
            continue :blk 48;
        },
        41 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009F54, 0x0800A7FD)) return;
            continue :blk 7;
        },
        42 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A82D)) return;
            continue :blk 49;
        },
        43 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A847)) return;
            continue :blk 50;
        },
        44 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 51;
        },
        45 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_080090B4, 0x0800A8C1)) return;
            continue :blk 52;
        },
        46 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        47 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A979)) return;
            continue :blk 55;
        },
        48 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 24;
        },
        49 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 56;
        },
        50 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A851)) return;
            continue :blk 57;
        },
        51 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A873)) return;
            continue :blk 58;
        },
        52 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 59;
        },
        53 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A92B)) return;
            continue :blk 60;
        },
        54 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A945)) return;
            continue :blk 61;
        },
        55 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 63;
            }
            continue :blk 62;
        },
        56 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009100, 0x0800A839)) return;
            continue :blk 64;
        },
        57 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009F54, 0x0800A859)) return;
            continue :blk 26;
        },
        58 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 66;
            }
            continue :blk 65;
        },
        59 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_0800A300, 0x0800A8CD)) return;
            continue :blk 67;
        },
        60 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 68;
        },
        61 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A94F)) return;
            continue :blk 69;
        },
        62 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A985)) return;
            continue :blk 70;
        },
        63 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A99F)) return;
            continue :blk 71;
        },
        64 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 43;
        },
        65 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A87F)) return;
            continue :blk 72;
        },
        66 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A899)) return;
            continue :blk 73;
        },
        67 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 75;
            }
            continue :blk 74;
        },
        68 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_14.func_08009100, 0x0800A937)) return;
            continue :blk 76;
        },
        69 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_14.func_08009F54, 0x0800A957)) return;
            continue :blk 20;
        },
        70 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 63;
            }
            continue :blk 77;
        },
        71 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A9A9)) return;
            continue :blk 78;
        },
        72 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 66;
            }
            continue :blk 79;
        },
        73 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A8A3)) return;
            continue :blk 80;
        },
        74 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_10.func_080097B0, 0x0800A8D9)) return;
            continue :blk 81;
        },
        75 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800A8F3)) return;
            continue :blk 82;
        },
        76 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 54;
        },
        77 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_14.func_08009100, 0x0800A991)) return;
            continue :blk 83;
        },
        78 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_14.func_08009F54, 0x0800A9B1)) return;
            continue :blk 29;
        },
        79 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009100, 0x0800A88B)) return;
            continue :blk 84;
        },
        80 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009F54, 0x0800A8AB)) return;
            continue :blk 36;
        },
        81 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 75;
            }
            continue :blk 85;
        },
        82 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 86;
        },
        83 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 63;
        },
        84 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 66;
        },
        85 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009100, 0x0800A8E5)) return;
            continue :blk 87;
        },
        86 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x0800A8FD)) return;
            continue :blk 88;
        },
        87 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 75;
        },
        88 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_14.func_08009F54, 0x0800A905)) return;
            continue :blk 14;
        },
        else => unreachable,
    }
}

pub fn func_0800AD54() callconv(.c) void {
    if (!abi.enter(0x0800AD54)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x0800ADC4);
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[3] = abi.read32(0x0800ADC8);
            rt.r[9] = rt.r[3];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800ADCC);
            rt.r[8] = rt.r[2];
            rt.r[1] +%= rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_6.func_0800AD0C, 0x0800AD8B)) return;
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
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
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
            abi.fetches(8);
            rt.cpuSub(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(menu.func_08000DAC, 0x0800ADA3)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x23, true);
            if (!rt.CPU_Z) {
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
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(menu.func_08000DAC, 0x0800AED1)) return;
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x22, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_0800AD0C, 0x0800ADB1)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(menu.func_08000DAC, 0x0800AE3D)) return;
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[4], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(menu.func_08000DAC, 0x0800AF6F)) return;
            continue :blk 19;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!map.terrain.writeTileGridCall(0x0800AEE1)) return;
            continue :blk 24;
        },
        18 => {
            abi.fetches(16);
            rt.r[3] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] +%= rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x20, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x2);
            continue :blk 31;
        },
        22 => {
            abi.fetches(3);
            continue :blk 7;
        },
        23 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_6.func_0800AD0C, 0x0800AE4B)) return;
            continue :blk 32;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!map.terrain.writeTileGridCall(0x0800AF47)) return;
            continue :blk 36;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        28 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(menu.func_08000DAC, 0x0800AFB5)) return;
            continue :blk 39;
        },
        29 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        30 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        31 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800ADEB)) return;
            continue :blk 44;
        },
        32 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        33 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_3.func_0800AADC, 0x0800AEED)) return;
            continue :blk 47;
        },
        34 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!map.terrain.writeTileGridCall(0x0800AF05)) return;
            continue :blk 48;
        },
        35 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x23);
            if (!map.terrain.writeTileGridCall(0x0800AF53)) return;
            continue :blk 49;
        },
        36 => {
            abi.fetches(3);
            continue :blk 49;
        },
        37 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_3.func_0800AADC, 0x0800AF81)) return;
            continue :blk 50;
        },
        38 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 51;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        40 => {
            abi.fetches(3);
            continue :blk 54;
        },
        41 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x3);
            continue :blk 31;
        },
        42 => {
            abi.fetches(3);
            continue :blk 54;
        },
        43 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x22);
            continue :blk 31;
        },
        44 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menu.func_08001304, 0x0800ADF5)) return;
            continue :blk 55;
        },
        45 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        46 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x2);
            continue :blk 58;
        },
        47 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 59;
        },
        48 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(menu.func_08001604, 0x0800AF0F)) return;
            continue :blk 60;
        },
        49 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!map.terrain.writeTileGridCall(0x0800AF5D)) return;
            continue :blk 61;
        },
        50 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x21);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 38;
        },
        51 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800AF93)) return;
            continue :blk 62;
        },
        52 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_6.func_0800AD0C, 0x0800AFC1)) return;
            continue :blk 63;
        },
        53 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0800AD0C, 0x0800AFD9)) return;
            continue :blk 64;
        },
        54 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0800AD0C, 0x0800AE09)) return;
            continue :blk 65;
        },
        55 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800AE01)) return;
            continue :blk 54;
        },
        56 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        57 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 69;
            }
            continue :blk 68;
        },
        58 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800AE79)) return;
            continue :blk 70;
        },
        59 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x21);
            if (!map.terrain.writeTileGridCall(0x0800AEFB)) return;
            continue :blk 34;
        },
        60 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            continue :blk 71;
        },
        61 => {
            abi.fetches(3);
            continue :blk 7;
        },
        62 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(menu.func_08001604, 0x0800AF9D)) return;
            continue :blk 72;
        },
        63 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x23);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 74;
            }
            continue :blk 73;
        },
        64 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 76;
            }
            continue :blk 75;
        },
        65 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 78;
            }
            continue :blk 77;
        },
        66 => {
            abi.fetches(3);
            continue :blk 79;
        },
        67 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x3);
            continue :blk 58;
        },
        68 => {
            abi.fetches(3);
            continue :blk 79;
        },
        69 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x22);
            continue :blk 58;
        },
        70 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menu.func_08001304, 0x0800AE83)) return;
            continue :blk 80;
        },
        71 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800AF1B)) return;
            continue :blk 81;
        },
        72 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800AFA9)) return;
            continue :blk 82;
        },
        73 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x20);
            continue :blk 74;
        },
        74 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800AFD1)) return;
            continue :blk 53;
        },
        75 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 83;
            }
            continue :blk 76;
        },
        76 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x20);
            continue :blk 84;
        },
        77 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 86;
            }
            continue :blk 85;
        },
        78 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x23);
            continue :blk 87;
        },
        79 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0800AD0C, 0x0800AE97)) return;
            continue :blk 88;
        },
        80 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800AE8F)) return;
            continue :blk 79;
        },
        81 => {
            abi.fetches(3);
            continue :blk 7;
        },
        82 => {
            abi.fetches(3);
            continue :blk 53;
        },
        83 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x2);
            continue :blk 84;
        },
        84 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800AFF1)) return;
            continue :blk 7;
        },
        85 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 78;
            }
            continue :blk 89;
        },
        86 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 91;
            }
            continue :blk 90;
        },
        87 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            continue :blk 71;
        },
        88 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 93;
            }
            continue :blk 92;
        },
        89 => {
            abi.fetches(3);
            continue :blk 91;
        },
        90 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x22);
            continue :blk 87;
        },
        91 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            continue :blk 87;
        },
        92 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 95;
            }
            continue :blk 94;
        },
        93 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x23);
            continue :blk 96;
        },
        94 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 93;
            }
            continue :blk 97;
        },
        95 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 99;
            }
            continue :blk 98;
        },
        96 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            continue :blk 71;
        },
        97 => {
            abi.fetches(3);
            continue :blk 99;
        },
        98 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x22);
            continue :blk 96;
        },
        99 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            continue :blk 96;
        },
        else => unreachable,
    }
}

pub fn func_0800B12C() callconv(.c) void {
    if (!abi.enter(0x0800B12C)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuSub(null, rt.r[5], 0x0, true);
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
            rt.cpuSub(&rt.r[7], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800B17D)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800B189)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800B14B)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800B155)) return;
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
            rt.r[0] = abi.read32(0x0800B200);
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
            rt.r[0] = abi.read32(0x0800B200);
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
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800B1A3)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(8);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800B16D)) return;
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
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x0800B204);
            abi.setRegNz(&rt.r[0], 0x11);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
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
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800B1C1)) return;
            continue :blk 22;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800B1CD)) return;
            continue :blk 23;
        },
        20 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            continue :blk 24;
        },
        21 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0xFC);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[0], 0xA8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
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
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        25 => {
            abi.fetches(3);
            continue :blk 28;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800B1E5)) return;
            continue :blk 31;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        29 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        30 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x94);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        31 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 16;
        },
        32 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B411)) return;
            continue :blk 38;
        },
        33 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x93);
            continue :blk 39;
        },
        34 => {
            abi.fetches(3);
            continue :blk 40;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        37 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800B364);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        38 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x93);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        39 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0800B5AC);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            continue :blk 49;
        },
        40 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0800B0D0, 0x0800B4E9)) return;
            continue :blk 50;
        },
        41 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        42 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        43 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        44 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 58;
            }
            continue :blk 57;
        },
        45 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B359)) return;
            continue :blk 59;
        },
        46 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x8F);
            continue :blk 39;
        },
        47 => {
            abi.fetches(3);
            continue :blk 60;
        },
        48 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xD0);
            continue :blk 39;
        },
        49 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 24;
        },
        50 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xF3);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 61;
        },
        51 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 63;
            }
            continue :blk 62;
        },
        52 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 65;
            }
            continue :blk 64;
        },
        53 => {
            abi.fetches(3);
            continue :blk 66;
        },
        54 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        55 => {
            abi.fetches(3);
            continue :blk 69;
        },
        56 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 71;
            }
            continue :blk 70;
        },
        57 => {
            abi.fetches(3);
            continue :blk 72;
        },
        58 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 74;
            }
            continue :blk 73;
        },
        59 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x8F);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 76;
            }
            continue :blk 75;
        },
        60 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 49;
            }
            continue :blk 39;
        },
        61 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xD2);
            rt.cpuSub(null, rt.r[1], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 77;
        },
        62 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 79;
            }
            continue :blk 78;
        },
        63 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 81;
            }
            continue :blk 80;
        },
        64 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B2F7)) return;
            continue :blk 82;
        },
        65 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xB6);
            continue :blk 39;
        },
        66 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0800B0D0, 0x0800B557)) return;
            continue :blk 83;
        },
        67 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x90);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 85;
            }
            continue :blk 84;
        },
        68 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x88);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 87;
            }
            continue :blk 86;
        },
        69 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800B43C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 88;
        },
        70 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xB0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 90;
            }
            continue :blk 89;
        },
        71 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xD0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 92;
            }
            continue :blk 91;
        },
        72 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0800B0D0, 0x0800B477)) return;
            continue :blk 93;
        },
        73 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x98);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 95;
            }
            continue :blk 94;
        },
        74 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xA4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 97;
            }
            continue :blk 96;
        },
        75 => {
            abi.fetches(3);
            continue :blk 60;
        },
        76 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x6D);
            continue :blk 39;
        },
        77 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xB6);
            rt.cpuSub(null, rt.r[1], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 98;
        },
        78 => {
            abi.fetches(3);
            continue :blk 60;
        },
        79 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800B324);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 100;
            }
            continue :blk 99;
        },
        80 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 102;
            }
            continue :blk 101;
        },
        81 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 65;
            }
            continue :blk 103;
        },
        82 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xB6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 105;
            }
            continue :blk 104;
        },
        83 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x0800B570);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 106;
        },
        84 => {
            abi.fetches(3);
            continue :blk 107;
        },
        85 => {
            abi.fetches(3);
            continue :blk 60;
        },
        86 => {
            abi.fetches(3);
            continue :blk 108;
        },
        87 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x90);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 110;
            }
            continue :blk 109;
        },
        88 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B431)) return;
            continue :blk 111;
        },
        89 => {
            abi.fetches(3);
            continue :blk 112;
        },
        90 => {
            abi.fetches(3);
            continue :blk 60;
        },
        91 => {
            abi.fetches(3);
            continue :blk 113;
        },
        92 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x90);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 115;
            }
            continue :blk 114;
        },
        93 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x50);
            rt.cpuSub(null, rt.r[1], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 117;
            }
            continue :blk 116;
        },
        94 => {
            abi.fetches(3);
            continue :blk 60;
        },
        95 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 46;
            }
            continue :blk 118;
        },
        96 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xA8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 120;
            }
            continue :blk 119;
        },
        97 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800B3A4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 122;
            }
            continue :blk 121;
        },
        98 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x2F);
            continue :blk 39;
        },
        99 => {
            abi.fetches(3);
            continue :blk 123;
        },
        100 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B319)) return;
            continue :blk 124;
        },
        101 => {
            abi.fetches(3);
            continue :blk 125;
        },
        102 => {
            abi.fetches(3);
            continue :blk 60;
        },
        103 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B335)) return;
            continue :blk 126;
        },
        104 => {
            abi.fetches(3);
            continue :blk 60;
        },
        105 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xF3);
            continue :blk 39;
        },
        106 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xB2);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 127;
        },
        107 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0800B0D0, 0x0800B57D)) return;
            continue :blk 128;
        },
        108 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0800B0D0, 0x0800B4C5)) return;
            continue :blk 129;
        },
        109 => {
            abi.fetches(3);
            continue :blk 130;
        },
        110 => {
            abi.fetches(3);
            continue :blk 60;
        },
        111 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x93);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 132;
            }
            continue :blk 131;
        },
        112 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 134;
            }
            continue :blk 133;
        },
        113 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800B3FC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 134;
            }
            continue :blk 135;
        },
        114 => {
            abi.fetches(3);
            continue :blk 136;
        },
        115 => {
            abi.fetches(3);
            continue :blk 60;
        },
        116 => {
            abi.fetches(3);
            continue :blk 39;
        },
        117 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xCD);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 138;
            }
            continue :blk 137;
        },
        118 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B375)) return;
            continue :blk 139;
        },
        119 => {
            abi.fetches(3);
            continue :blk 60;
        },
        120 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 122;
            }
            continue :blk 140;
        },
        121 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B399)) return;
            continue :blk 141;
        },
        122 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xEF);
            continue :blk 39;
        },
        123 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xB7);
            continue :blk 39;
        },
        124 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xB7);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 143;
            }
            continue :blk 142;
        },
        125 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0800B0D0, 0x0800B509)) return;
            continue :blk 144;
        },
        126 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xB6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 146;
            }
            continue :blk 145;
        },
        127 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xD6);
            rt.cpuSub(null, rt.r[1], 0x5, true);
            if (!rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 147;
        },
        128 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x89);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 148;
        },
        129 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x32);
            rt.cpuSub(null, rt.r[1], 0x9, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 149;
        },
        130 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0800B0D0, 0x0800B4A1)) return;
            continue :blk 150;
        },
        131 => {
            abi.fetches(3);
            continue :blk 60;
        },
        132 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xB0);
            continue :blk 39;
        },
        133 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B3D1)) return;
            continue :blk 151;
        },
        134 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x92);
            continue :blk 39;
        },
        135 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B3F1)) return;
            continue :blk 152;
        },
        136 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_6.func_0800B0D0, 0x0800B44D)) return;
            continue :blk 153;
        },
        137 => {
            abi.fetches(3);
            continue :blk 39;
        },
        138 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xEF);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 155;
            }
            continue :blk 154;
        },
        139 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x8F);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 157;
            }
            continue :blk 156;
        },
        140 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_3.func_0800B000, 0x0800B3B5)) return;
            continue :blk 158;
        },
        141 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xEF);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 160;
            }
            continue :blk 159;
        },
        142 => {
            abi.fetches(3);
            continue :blk 60;
        },
        143 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xF2);
            continue :blk 39;
        },
        144 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 162;
            }
            continue :blk 161;
        },
        145 => {
            abi.fetches(3);
            continue :blk 60;
        },
        146 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xD2);
            continue :blk 39;
        },
        147 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x4F);
            continue :blk 39;
        },
        148 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xB3);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 163;
        },
        149 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xD0);
            rt.cpuSub(null, rt.r[1], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 164;
        },
        150 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x2E);
            rt.cpuSub(null, rt.r[1], 0x9, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 165;
        },
        151 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x92);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 167;
            }
            continue :blk 166;
        },
        152 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x92);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 169;
            }
            continue :blk 168;
        },
        153 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x10);
            rt.cpuSub(null, rt.r[1], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 171;
            }
            continue :blk 170;
        },
        154 => {
            abi.fetches(3);
            continue :blk 60;
        },
        155 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xCE);
            continue :blk 39;
        },
        156 => {
            abi.fetches(3);
            continue :blk 60;
        },
        157 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x6E);
            continue :blk 39;
        },
        158 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xEF);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 173;
            }
            continue :blk 172;
        },
        159 => {
            abi.fetches(3);
            continue :blk 60;
        },
        160 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xCD);
            continue :blk 39;
        },
        161 => {
            abi.fetches(3);
            continue :blk 143;
        },
        162 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 175;
            }
            continue :blk 174;
        },
        163 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xD7);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 176;
        },
        164 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x93);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 177;
        },
        165 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xCF);
            rt.cpuSub(null, rt.r[1], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 178;
        },
        166 => {
            abi.fetches(3);
            continue :blk 60;
        },
        167 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xCF);
            continue :blk 39;
        },
        168 => {
            abi.fetches(3);
            continue :blk 60;
        },
        169 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xAF);
            continue :blk 39;
        },
        170 => {
            abi.fetches(3);
            continue :blk 39;
        },
        171 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x6E);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 180;
            }
            continue :blk 179;
        },
        172 => {
            abi.fetches(3);
            continue :blk 60;
        },
        173 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xCE);
            continue :blk 39;
        },
        174 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xA, true);
            if (!rt.CPU_Z) {
                continue :blk 123;
            }
            continue :blk 181;
        },
        175 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 123;
            }
            continue :blk 182;
        },
        176 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x51);
            continue :blk 60;
        },
        177 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xB0);
            continue :blk 39;
        },
        178 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x92);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 183;
        },
        179 => {
            abi.fetches(3);
            continue :blk 39;
        },
        180 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x8F);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 185;
            }
            continue :blk 184;
        },
        181 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 187;
            }
            continue :blk 186;
        },
        182 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 123;
            }
            continue :blk 188;
        },
        183 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xAF);
            continue :blk 39;
        },
        184 => {
            abi.fetches(3);
            continue :blk 60;
        },
        185 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x6D);
            continue :blk 39;
        },
        186 => {
            abi.fetches(3);
            continue :blk 143;
        },
        187 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 190;
            }
            continue :blk 189;
        },
        188 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            if (!map.terrain.queryTileAttrCall(0x0800B545)) return;
            continue :blk 191;
        },
        189 => {
            abi.fetches(3);
            continue :blk 143;
        },
        190 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            if (!map.terrain.queryTileAttrCall(0x0800B52D)) return;
            continue :blk 192;
        },
        191 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xD3);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 123;
        },
        192 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x31);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 193;
        },
        193 => {
            abi.fetches(3);
            continue :blk 143;
        },
        else => unreachable,
    }
}

pub fn func_0800C618() callconv(.c) void {
    if (!abi.enter(0x0800C618)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[9] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[9];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(24);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x0800C714);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x82, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xD0, true);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.write8(rt.r[0] +% 0x1A, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x9C);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.write8(rt.r[0] +% 0x1A, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xD0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write8(rt.r[0] +% 0x1A, @truncate(rt.r[1]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x28);
            if (!abi.call(low_peel_10.func_0800C438, 0x0800C635)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[10] = rt.r[2];
            rt.r[1] = abi.read32(0x0800C718);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[8] = rt.r[1];
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[10], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = ~rt.r[0]; rt.updateNz(rt.r[0]);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 31));
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x48);
            if (!abi.call(low_peel_10.func_0800C438, 0x0800C643)) return;
            continue :blk 9;
        },
        7 => {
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
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x68);
            if (!abi.call(low_peel_10.func_0800C438, 0x0800C651)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(3);
            continue :blk 19;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[10] = rt.r[0];
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 5;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x88);
            if (!abi.call(low_peel_10.func_0800C438, 0x0800C65F)) return;
            continue :blk 20;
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
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        22 => {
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
                continue :blk 28;
            }
            continue :blk 27;
        },
        23 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 24;
        },
        24 => {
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
            continue :blk 3;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x20, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x60, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        27 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800C80C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0800C83C => continue :blk 34,
                0x0800C8C8 => continue :blk 28,
                0x0800C834 => continue :blk 33,
                0x0800C84C => continue :blk 36,
                0x0800C944 => continue :blk 37,
                0x0800C844 => continue :blk 35,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        28 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            continue :blk 38;
        },
        29 => {
            abi.fetches(3);
            continue :blk 38;
        },
        30 => {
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
                continue :blk 40;
            }
            continue :blk 39;
        },
        31 => {
            abi.fetches(3);
            continue :blk 41;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if (!rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        33 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C838);
            continue :blk 44;
        },
        34 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C840);
            continue :blk 44;
        },
        35 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C848);
            continue :blk 44;
        },
        36 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C850);
            continue :blk 44;
        },
        37 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x0800C958);
            continue :blk 44;
        },
        38 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 13;
        },
        39 => {
            abi.fetches(3);
            continue :blk 28;
        },
        40 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800C798);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0800C7C8 => continue :blk 46,
                0x0800C8C8 => continue :blk 28,
                0x0800C7C0 => continue :blk 45,
                0x0800C7D8 => continue :blk 48,
                0x0800C944 => continue :blk 37,
                0x0800C7D0 => continue :blk 47,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        41 => {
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
                continue :blk 28;
            }
            continue :blk 49;
        },
        42 => {
            abi.fetches(3);
            continue :blk 50;
        },
        43 => {
            abi.fetches(3);
            continue :blk 38;
        },
        44 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 51;
        },
        45 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C7C4);
            continue :blk 44;
        },
        46 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C7CC);
            continue :blk 44;
        },
        47 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C7D4);
            continue :blk 44;
        },
        48 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C7DC);
            continue :blk 44;
        },
        49 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800C880);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0800C8B0 => continue :blk 53,
                0x0800C8C8 => continue :blk 28,
                0x0800C8A8 => continue :blk 52,
                0x0800C8C0 => continue :blk 55,
                0x0800C944 => continue :blk 37,
                0x0800C8B8 => continue :blk 54,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        50 => {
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
                continue :blk 57;
            }
            continue :blk 56;
        },
        51 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 58;
        },
        52 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C8AC);
            continue :blk 44;
        },
        53 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C8B4);
            continue :blk 44;
        },
        54 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C8BC);
            continue :blk 44;
        },
        55 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C8C4);
            continue :blk 44;
        },
        56 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800C8FC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0800C92C => continue :blk 60,
                0x0800C95C => continue :blk 57,
                0x0800C924 => continue :blk 59,
                0x0800C93C => continue :blk 62,
                0x0800C944 => continue :blk 37,
                0x0800C934 => continue :blk 61,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        57 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            continue :blk 51;
        },
        58 => {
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
            continue :blk 38;
        },
        59 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C928);
            continue :blk 44;
        },
        60 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C930);
            continue :blk 44;
        },
        61 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C938);
            continue :blk 44;
        },
        62 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0800C940);
            continue :blk 44;
        },
        else => unreachable,
    }
}

pub fn func_0800CAB8() callconv(.c) void {
    if (!abi.enter(0x0800CAB8)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(27);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x0800CB00);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x0800CB04);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800CB08);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[10] = rt.r[7];
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(hw.func_0800E38E, 0x0800CAEF)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(hw.func_0800E3A0, 0x0800CAFF)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(hw.func_0800E3A0, 0x0800CB19)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0800CB30);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(hw.func_0800E3A0, 0x0800CB2F)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            continue :blk 11;
        },
        11 => {
            abi.fetches(10);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[7]);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[7], rt.r[7] & rt.r[0]);
            rt.r[0] = rt.r[8];
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            continue :blk 14;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800CB54);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0800CE2C => continue :blk 18,
                0x0800CC44 => continue :blk 16,
                0x0800CEAA => { continue :blk 14; },
                0x0800CDA4 => continue :blk 17,
                0x0800CBC0 => continue :blk 15,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        14 => {
            abi.fetches(5);
            rt.r[1] = rt.r[10];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(hw.func_0800E4B8, 0x0800CC4F)) return;
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 26;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[8], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 27;
        },
        20 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x6, true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        21 => {
            abi.fetches(3);
            continue :blk 14;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        23 => {
            abi.fetches(5);
            rt.r[9] = rt.r[4];
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        24 => {
            abi.fetches(3);
            continue :blk 14;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 34;
        },
        26 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800CED0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 35;
        },
        27 => {
            abi.fetches(4);
            if (!abi.call(hw.func_0800E38E, 0x0800CEB9)) return;
            continue :blk 20;
        },
        28 => {
            abi.fetches(3);
            continue :blk 36;
        },
        29 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800CEDC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0800D428 => continue :blk 42,
                0x0800D214 => continue :blk 40,
                0x0800D4A8 => continue :blk 36,
                0x0800D3A0 => continue :blk 41,
                0x0800D054 => continue :blk 38,
                0x0800CF48 => continue :blk 37,
                0x0800D178 => continue :blk 39,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        30 => {
            abi.fetches(3);
            continue :blk 14;
        },
        31 => {
            abi.fetches(25);
            rt.r[0] = abi.read32(0x0800CC38);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[6], 0x1, true);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0800CC3C);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0800CC40);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[9] +%= rt.r[1];
            rt.r[4] = rt.r[9];
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        32 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800CCE8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        34 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(0x0800CE20);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x0800CE24);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[3] = abi.read32(0x0800CE28);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 49;
        },
        35 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.r[4] = abi.read32(0x0800CED4);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800CED8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 50;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        37 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0800D048);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[3], rt.r[6] << 1);
            rt.r[8] = rt.r[3];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        38 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0800D0F0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        39 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0800D208);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 58;
            }
            continue :blk 57;
        },
        40 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(hw.func_0800E4B8, 0x0800D21F)) return;
            continue :blk 59;
        },
        41 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0800D41C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 60;
        },
        42 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0800D678);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 61;
        },
        43 => {
            abi.fetches(3);
            continue :blk 14;
        },
        44 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            continue :blk 62;
        },
        45 => {
            abi.fetches(3);
            continue :blk 14;
        },
        46 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        47 => {
            abi.fetches(3);
            continue :blk 14;
        },
        48 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 66;
            }
            continue :blk 65;
        },
        49 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 67;
        },
        50 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 68;
        },
        51 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0800D678);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            continue :blk 69;
        },
        52 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(0x0800D678);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read32(0x0800D67C);
            rt.cpuAdd(&rt.r[4], rt.r[3], rt.r[7], true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[12] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D680);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 71;
            }
            continue :blk 70;
        },
        53 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 54;
            }
            continue :blk 72;
        },
        54 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800D048);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 74;
            }
            continue :blk 73;
        },
        55 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 75;
        },
        56 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800D16C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 77;
            }
            continue :blk 76;
        },
        57 => {
            abi.fetches(3);
            continue :blk 36;
        },
        58 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 79;
            }
            continue :blk 78;
        },
        59 => {
            abi.fetches(5);
            rt.r[9] = rt.r[4];
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 81;
            }
            continue :blk 80;
        },
        60 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 82;
        },
        61 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 83;
        },
        62 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 85;
            }
            continue :blk 84;
        },
        63 => {
            abi.fetches(3);
            continue :blk 14;
        },
        64 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.r[2] = abi.read32(0x0800CCEC);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800CCF0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 87;
            }
            continue :blk 86;
        },
        65 => {
            abi.fetches(3);
            continue :blk 14;
        },
        66 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800CD98);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 89;
            }
            continue :blk 88;
        },
        67 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[3], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 90;
        },
        68 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 91;
        },
        69 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 52;
            }
            continue :blk 92;
        },
        70 => {
            abi.fetches(4);
            if (!abi.call(hw.func_0800E38E, 0x0800D5C5)) return;
            continue :blk 71;
        },
        71 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[7] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[10] = rt.r[0];
            rt.cpuSub(null, rt.r[1], 0x64, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 94;
            }
            continue :blk 93;
        },
        72 => {
            abi.fetches(17);
            rt.r[7] = abi.read32(0x0800D04C);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[3], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D050);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 54;
            }
            continue :blk 95;
        },
        73 => {
            abi.fetches(3);
            continue :blk 36;
        },
        74 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 97;
            }
            continue :blk 96;
        },
        75 => {
            abi.fetches(18);
            rt.r[3] = abi.read32(0x0800D0F4);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[3], true);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D0F8);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 56;
            }
            continue :blk 98;
        },
        76 => {
            abi.fetches(3);
            continue :blk 36;
        },
        77 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 100;
            }
            continue :blk 99;
        },
        78 => {
            abi.fetches(3);
            continue :blk 36;
        },
        79 => {
            abi.fetches(17);
            rt.r[4] = abi.read32(0x0800D20C);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D210);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 102;
            }
            continue :blk 101;
        },
        80 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0800D2CC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 104;
            }
            continue :blk 103;
        },
        81 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], rt.r[6] << 1);
            rt.r[8] = rt.r[3];
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 106;
            }
            continue :blk 105;
        },
        82 => {
            abi.fetches(17);
            rt.r[3] = abi.read32(0x0800D420);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D424);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 36;
            }
            continue :blk 107;
        },
        83 => {
            abi.fetches(17);
            rt.r[4] = abi.read32(0x0800D67C);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D680);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 36;
            }
            continue :blk 108;
        },
        84 => {
            abi.fetches(3);
            continue :blk 14;
        },
        85 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 110;
            }
            continue :blk 109;
        },
        86 => {
            abi.fetches(3);
            continue :blk 14;
        },
        87 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 112;
            }
            continue :blk 111;
        },
        88 => {
            abi.fetches(3);
            continue :blk 14;
        },
        89 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 114;
            }
            continue :blk 113;
        },
        90 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 115;
        },
        91 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 116;
        },
        92 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 52;
            }
            continue :blk 117;
        },
        93 => {
            abi.fetches(3);
            continue :blk 118;
        },
        94 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x65, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 120;
            }
            continue :blk 119;
        },
        95 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if (!rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 121;
        },
        96 => {
            abi.fetches(3);
            continue :blk 36;
        },
        97 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800D04C);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D050);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 123;
            }
            continue :blk 122;
        },
        98 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 56;
            }
            continue :blk 124;
        },
        99 => {
            abi.fetches(3);
            continue :blk 36;
        },
        100 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800D170);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D174);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 126;
            }
            continue :blk 125;
        },
        101 => {
            abi.fetches(3);
            continue :blk 36;
        },
        102 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 128;
            }
            continue :blk 127;
        },
        103 => {
            abi.fetches(3);
            continue :blk 36;
        },
        104 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 130;
            }
            continue :blk 129;
        },
        105 => {
            abi.fetches(3);
            continue :blk 36;
        },
        106 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 132;
            }
            continue :blk 131;
        },
        107 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 36;
            }
            continue :blk 133;
        },
        108 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 36;
            }
            continue :blk 134;
        },
        109 => {
            abi.fetches(3);
            continue :blk 14;
        },
        110 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.r[1] = rt.r[12];
            if (!abi.call(hw.func_0800E5B8, 0x0800CC35)) return;
            continue :blk 135;
        },
        111 => {
            abi.fetches(3);
            continue :blk 14;
        },
        112 => {
            abi.fetches(16);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 137;
            }
            continue :blk 136;
        },
        113 => {
            abi.fetches(3);
            continue :blk 14;
        },
        114 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.r[4] = abi.read32(0x0800CD9C);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800CDA0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 139;
            }
            continue :blk 138;
        },
        115 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(hw.func_0800E5B8, 0x0800CE1D)) return;
            continue :blk 140;
        },
        116 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(hw.func_0800E5B8, 0x0800CEA7)) return;
            continue :blk 141;
        },
        117 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 52;
            }
            continue :blk 142;
        },
        118 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800D770);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0800D774);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800D778);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 144;
            }
            continue :blk 143;
        },
        119 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 146;
            }
            continue :blk 145;
        },
        120 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 118;
            }
            continue :blk 147;
        },
        121 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x45, true);
            if (!rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 148;
        },
        122 => {
            abi.fetches(3);
            continue :blk 36;
        },
        123 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 150;
            }
            continue :blk 149;
        },
        124 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x47, true);
            if (!rt.CPU_Z) {
                continue :blk 56;
            }
            continue :blk 151;
        },
        125 => {
            abi.fetches(3);
            continue :blk 36;
        },
        126 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 153;
            }
            continue :blk 152;
        },
        127 => {
            abi.fetches(3);
            continue :blk 36;
        },
        128 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 155;
            }
            continue :blk 154;
        },
        129 => {
            abi.fetches(3);
            continue :blk 36;
        },
        130 => {
            abi.fetches(17);
            rt.r[4] = abi.read32(0x0800D2D0);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D2D4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 157;
            }
            continue :blk 156;
        },
        131 => {
            abi.fetches(3);
            continue :blk 52;
        },
        132 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800D394);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 159;
            }
            continue :blk 158;
        },
        133 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 36;
            }
            continue :blk 160;
        },
        134 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 36;
            }
            continue :blk 161;
        },
        135 => {
            abi.fetches(3);
            continue :blk 19;
        },
        136 => {
            abi.fetches(3);
            continue :blk 14;
        },
        137 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 163;
            }
            continue :blk 162;
        },
        138 => {
            abi.fetches(3);
            continue :blk 14;
        },
        139 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 165;
            }
            continue :blk 164;
        },
        140 => {
            abi.fetches(3);
            continue :blk 19;
        },
        141 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[10] = rt.r[0];
            continue :blk 14;
        },
        142 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800D67C);
            rt.cpuAdd(&rt.r[7], rt.r[1], rt.r[0], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[2], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800D680);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 167;
            }
            continue :blk 166;
        },
        143 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 169;
            }
            continue :blk 168;
        },
        144 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 171;
            }
            continue :blk 170;
        },
        145 => {
            abi.fetches(3);
            continue :blk 118;
        },
        146 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 173;
            }
            continue :blk 172;
        },
        147 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 118;
            }
            continue :blk 174;
        },
        148 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 54;
            }
            continue :blk 175;
        },
        149 => {
            abi.fetches(3);
            continue :blk 36;
        },
        150 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 177;
            }
            continue :blk 176;
        },
        151 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if (!rt.CPU_Z) {
                continue :blk 56;
            }
            continue :blk 178;
        },
        152 => {
            abi.fetches(3);
            continue :blk 36;
        },
        153 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 180;
            }
            continue :blk 179;
        },
        154 => {
            abi.fetches(3);
            continue :blk 36;
        },
        155 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 182;
            }
            continue :blk 181;
        },
        156 => {
            abi.fetches(3);
            continue :blk 36;
        },
        157 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 184;
            }
            continue :blk 183;
        },
        158 => {
            abi.fetches(3);
            continue :blk 36;
        },
        159 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 186;
            }
            continue :blk 185;
        },
        160 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            continue :blk 187;
        },
        161 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 36;
            }
            continue :blk 188;
        },
        162 => {
            abi.fetches(3);
            continue :blk 14;
        },
        163 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            continue :blk 189;
        },
        164 => {
            abi.fetches(3);
            continue :blk 14;
        },
        165 => {
            abi.fetches(16);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 191;
            }
            continue :blk 190;
        },
        166 => {
            abi.fetches(4);
            if (!abi.call(hw.func_0800E38E, 0x0800D4E9)) return;
            continue :blk 167;
        },
        167 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 52;
            }
            continue :blk 192;
        },
        168 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 194;
            }
            continue :blk 193;
        },
        169 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 196;
            }
            continue :blk 195;
        },
        170 => {
            abi.fetches(3);
            continue :blk 196;
        },
        171 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 198;
            }
            continue :blk 197;
        },
        172 => {
            abi.fetches(3);
            continue :blk 118;
        },
        173 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 200;
            }
            continue :blk 199;
        },
        174 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 118;
            }
            continue :blk 201;
        },
        175 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 54;
            }
            continue :blk 202;
        },
        176 => {
            abi.fetches(3);
            continue :blk 36;
        },
        177 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 187;
        },
        178 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 56;
            }
            continue :blk 203;
        },
        179 => {
            abi.fetches(3);
            continue :blk 36;
        },
        180 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 187;
        },
        181 => {
            abi.fetches(3);
            continue :blk 36;
        },
        182 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(hw.func_0800E5B8, 0x0800D205)) return;
            continue :blk 204;
        },
        183 => {
            abi.fetches(3);
            continue :blk 36;
        },
        184 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 205;
        },
        185 => {
            abi.fetches(3);
            continue :blk 36;
        },
        186 => {
            abi.fetches(18);
            rt.r[4] = abi.read32(0x0800D398);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[7], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800D39C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 208;
            }
            continue :blk 207;
        },
        187 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 36;
            }
            continue :blk 209;
        },
        188 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(hw.func_0800E5B8, 0x0800D4A9)) return;
            continue :blk 36;
        },
        189 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800CD97)) return;
            continue :blk 210;
        },
        190 => {
            abi.fetches(3);
            continue :blk 14;
        },
        191 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 212;
            }
            continue :blk 211;
        },
        192 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 52;
            }
            continue :blk 213;
        },
        193 => {
            abi.fetches(3);
            continue :blk 196;
        },
        194 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 215;
            }
            continue :blk 214;
        },
        195 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 196;
            }
            continue :blk 216;
        },
        196 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0800D9DC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0800D9E0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 217;
        },
        197 => {
            abi.fetches(3);
            continue :blk 196;
        },
        198 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 219;
            }
            continue :blk 218;
        },
        199 => {
            abi.fetches(3);
            continue :blk 118;
        },
        200 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 221;
            }
            continue :blk 220;
        },
        201 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[3], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 118;
            }
            continue :blk 222;
        },
        202 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 54;
            }
            continue :blk 223;
        },
        203 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 56;
            }
            continue :blk 224;
        },
        204 => {
            abi.fetches(3);
            continue :blk 36;
        },
        205 => {
            abi.fetches(3);
            continue :blk 36;
        },
        206 => {
            abi.fetches(16);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 226;
            }
            continue :blk 225;
        },
        207 => {
            abi.fetches(3);
            continue :blk 36;
        },
        208 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 228;
            }
            continue :blk 227;
        },
        209 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(hw.func_0800E5B8, 0x0800D41B)) return;
            continue :blk 229;
        },
        210 => {
            abi.fetches(3);
            continue :blk 19;
        },
        211 => {
            abi.fetches(3);
            continue :blk 14;
        },
        212 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            continue :blk 189;
        },
        213 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 52;
            }
            continue :blk 230;
        },
        214 => {
            abi.fetches(3);
            continue :blk 196;
        },
        215 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 232;
            }
            continue :blk 231;
        },
        216 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 233;
        },
        217 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D9E4);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.r[9] = rt.r[7];
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 235;
            }
            continue :blk 234;
        },
        218 => {
            abi.fetches(3);
            continue :blk 196;
        },
        219 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 237;
            }
            continue :blk 236;
        },
        220 => {
            abi.fetches(3);
            continue :blk 118;
        },
        221 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[3], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 118;
            }
            continue :blk 238;
        },
        222 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 118;
            }
            continue :blk 239;
        },
        223 => {
            abi.fetches(3);
            continue :blk 224;
        },
        224 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D0ED)) return;
            continue :blk 240;
        },
        225 => {
            abi.fetches(3);
            continue :blk 36;
        },
        226 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 242;
            }
            continue :blk 241;
        },
        227 => {
            abi.fetches(3);
            continue :blk 36;
        },
        228 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 244;
            }
            continue :blk 243;
        },
        229 => {
            abi.fetches(3);
            continue :blk 36;
        },
        230 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 52;
            }
            continue :blk 245;
        },
        231 => {
            abi.fetches(3);
            continue :blk 196;
        },
        232 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 247;
            }
            continue :blk 246;
        },
        233 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 196;
            }
            continue :blk 248;
        },
        234 => {
            abi.fetches(3);
            continue :blk 249;
        },
        235 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 251;
            }
            continue :blk 250;
        },
        236 => {
            abi.fetches(3);
            continue :blk 196;
        },
        237 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 253;
            }
            continue :blk 252;
        },
        238 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 118;
            }
            continue :blk 254;
        },
        239 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 118;
            }
            continue :blk 255;
        },
        240 => {
            abi.fetches(3);
            continue :blk 36;
        },
        241 => {
            abi.fetches(3);
            continue :blk 36;
        },
        242 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            continue :blk 256;
        },
        243 => {
            abi.fetches(3);
            continue :blk 36;
        },
        244 => {
            abi.fetches(16);
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 258;
            }
            continue :blk 257;
        },
        245 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 52;
            }
            continue :blk 259;
        },
        246 => {
            abi.fetches(3);
            continue :blk 196;
        },
        247 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x0800D770);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read32(0x0800D774);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[7], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D778);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 261;
            }
            continue :blk 260;
        },
        248 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 262;
        },
        249 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800DB54);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0800DB58);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800DB5C);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 264;
            }
            continue :blk 263;
        },
        250 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 266;
            }
            continue :blk 265;
        },
        251 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 249;
            }
            continue :blk 267;
        },
        252 => {
            abi.fetches(3);
            continue :blk 196;
        },
        253 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 269;
            }
            continue :blk 268;
        },
        254 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 118;
            }
            continue :blk 270;
        },
        255 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 118;
            }
            continue :blk 271;
        },
        256 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D393)) return;
            continue :blk 272;
        },
        257 => {
            abi.fetches(3);
            continue :blk 36;
        },
        258 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 274;
            }
            continue :blk 273;
        },
        259 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 52;
            }
            continue :blk 275;
        },
        260 => {
            abi.fetches(3);
            continue :blk 196;
        },
        261 => {
            abi.fetches(3);
            continue :blk 276;
        },
        262 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 277;
        },
        263 => {
            abi.fetches(3);
            continue :blk 278;
        },
        264 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 280;
            }
            continue :blk 279;
        },
        265 => {
            abi.fetches(3);
            continue :blk 249;
        },
        266 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 282;
            }
            continue :blk 281;
        },
        267 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 249;
            }
            continue :blk 283;
        },
        268 => {
            abi.fetches(3);
            continue :blk 196;
        },
        269 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 285;
            }
            continue :blk 284;
        },
        270 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 118;
            }
            continue :blk 286;
        },
        271 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 118;
            }
            continue :blk 287;
        },
        272 => {
            abi.fetches(3);
            continue :blk 36;
        },
        273 => {
            abi.fetches(3);
            continue :blk 36;
        },
        274 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            continue :blk 256;
        },
        275 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 52;
            }
            continue :blk 288;
        },
        276 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 196;
            }
            continue :blk 289;
        },
        277 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 290;
        },
        278 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800DD64);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0800DD68);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800DD6C);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 292;
            }
            continue :blk 291;
        },
        279 => {
            abi.fetches(3);
            continue :blk 293;
        },
        280 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 295;
            }
            continue :blk 294;
        },
        281 => {
            abi.fetches(3);
            continue :blk 249;
        },
        282 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 297;
            }
            continue :blk 296;
        },
        283 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 249;
            }
            continue :blk 298;
        },
        284 => {
            abi.fetches(3);
            continue :blk 196;
        },
        285 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 300;
            }
            continue :blk 299;
        },
        286 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 118;
            }
            continue :blk 301;
        },
        287 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D707)) return;
            continue :blk 118;
        },
        288 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 52;
            }
            continue :blk 302;
        },
        289 => {
            abi.fetches(15);
            rt.r[7] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 303;
        },
        290 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x2, true);
            continue :blk 304;
        },
        291 => {
            abi.fetches(3);
            continue :blk 305;
        },
        292 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 307;
            }
            continue :blk 306;
        },
        293 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 278;
            }
            continue :blk 308;
        },
        294 => {
            abi.fetches(3);
            continue :blk 278;
        },
        295 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 310;
            }
            continue :blk 309;
        },
        296 => {
            abi.fetches(3);
            continue :blk 249;
        },
        297 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 312;
            }
            continue :blk 311;
        },
        298 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 249;
            }
            continue :blk 313;
        },
        299 => {
            abi.fetches(3);
            continue :blk 196;
        },
        300 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            continue :blk 304;
        },
        301 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D675)) return;
            continue :blk 314;
        },
        302 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D59B)) return;
            continue :blk 52;
        },
        303 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[3], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 315;
        },
        304 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 316;
        },
        305 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800DE70);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.r[2] = abi.read32(0x0800DE74);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800DE78);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 318;
            }
            continue :blk 317;
        },
        306 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 320;
            }
            continue :blk 319;
        },
        307 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 305;
            }
            continue :blk 321;
        },
        308 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 278;
            }
            continue :blk 322;
        },
        309 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 324;
            }
            continue :blk 323;
        },
        310 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 326;
            }
            continue :blk 325;
        },
        311 => {
            abi.fetches(3);
            continue :blk 249;
        },
        312 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 328;
            }
            continue :blk 327;
        },
        313 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 249;
            }
            continue :blk 329;
        },
        314 => {
            abi.fetches(3);
            continue :blk 118;
        },
        315 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 330;
        },
        316 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D89B)) return;
            continue :blk 331;
        },
        317 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 333;
            }
            continue :blk 332;
        },
        318 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 335;
            }
            continue :blk 334;
        },
        319 => {
            abi.fetches(3);
            continue :blk 305;
        },
        320 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 337;
            }
            continue :blk 336;
        },
        321 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 305;
            }
            continue :blk 338;
        },
        322 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 278;
            }
            continue :blk 339;
        },
        323 => {
            abi.fetches(3);
            continue :blk 278;
        },
        324 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 341;
            }
            continue :blk 340;
        },
        325 => {
            abi.fetches(3);
            continue :blk 278;
        },
        326 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 343;
            }
            continue :blk 342;
        },
        327 => {
            abi.fetches(3);
            continue :blk 249;
        },
        328 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 249;
            }
            continue :blk 344;
        },
        329 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 249;
            }
            continue :blk 345;
        },
        330 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 346;
        },
        331 => {
            abi.fetches(3);
            continue :blk 196;
        },
        332 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 348;
            }
            continue :blk 347;
        },
        333 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 350;
            }
            continue :blk 349;
        },
        334 => {
            abi.fetches(3);
            continue :blk 351;
        },
        335 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 353;
            }
            continue :blk 352;
        },
        336 => {
            abi.fetches(3);
            continue :blk 305;
        },
        337 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 355;
            }
            continue :blk 354;
        },
        338 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 305;
            }
            continue :blk 356;
        },
        339 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 278;
            }
            continue :blk 357;
        },
        340 => {
            abi.fetches(3);
            continue :blk 278;
        },
        341 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 359;
            }
            continue :blk 358;
        },
        342 => {
            abi.fetches(3);
            continue :blk 278;
        },
        343 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 278;
            }
            continue :blk 360;
        },
        344 => {
            abi.fetches(15);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 249;
            }
            continue :blk 361;
        },
        345 => {
            abi.fetches(13);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 249;
            }
            continue :blk 362;
        },
        346 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D90F)) return;
            continue :blk 196;
        },
        347 => {
            abi.fetches(3);
            continue :blk 351;
        },
        348 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 364;
            }
            continue :blk 363;
        },
        349 => {
            abi.fetches(3);
            continue :blk 351;
        },
        350 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 366;
            }
            continue :blk 365;
        },
        351 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800E040);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0800E044);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[3], true);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[7], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800E048);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 368;
            }
            continue :blk 367;
        },
        352 => {
            abi.fetches(3);
            continue :blk 351;
        },
        353 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 370;
            }
            continue :blk 369;
        },
        354 => {
            abi.fetches(3);
            continue :blk 305;
        },
        355 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 372;
            }
            continue :blk 371;
        },
        356 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 305;
            }
            continue :blk 373;
        },
        357 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 278;
            }
            continue :blk 374;
        },
        358 => {
            abi.fetches(3);
            continue :blk 278;
        },
        359 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 376;
            }
            continue :blk 375;
        },
        360 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 278;
            }
            continue :blk 377;
        },
        361 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 249;
            }
            continue :blk 378;
        },
        362 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 249;
            }
            continue :blk 379;
        },
        363 => {
            abi.fetches(3);
            continue :blk 351;
        },
        364 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 381;
            }
            continue :blk 380;
        },
        365 => {
            abi.fetches(3);
            continue :blk 351;
        },
        366 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 351;
            }
            continue :blk 382;
        },
        367 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 384;
            }
            continue :blk 383;
        },
        368 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 386;
            }
            continue :blk 385;
        },
        369 => {
            abi.fetches(3);
            continue :blk 351;
        },
        370 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 388;
            }
            continue :blk 387;
        },
        371 => {
            abi.fetches(3);
            continue :blk 305;
        },
        372 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 390;
            }
            continue :blk 389;
        },
        373 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 305;
            }
            continue :blk 391;
        },
        374 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 278;
            }
            continue :blk 392;
        },
        375 => {
            abi.fetches(3);
            continue :blk 278;
        },
        376 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 394;
            }
            continue :blk 393;
        },
        377 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 278;
            }
            continue :blk 395;
        },
        378 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 249;
            }
            continue :blk 396;
        },
        379 => {
            abi.fetches(15);
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 249;
            }
            continue :blk 397;
        },
        380 => {
            abi.fetches(3);
            continue :blk 351;
        },
        381 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 399;
            }
            continue :blk 398;
        },
        382 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 351;
            }
            continue :blk 400;
        },
        383 => {
            abi.fetches(3);
            continue :blk 401;
        },
        384 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 401;
            }
            continue :blk 402;
        },
        385 => {
            abi.fetches(3);
            continue :blk 401;
        },
        386 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 404;
            }
            continue :blk 403;
        },
        387 => {
            abi.fetches(3);
            continue :blk 351;
        },
        388 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 406;
            }
            continue :blk 405;
        },
        389 => {
            abi.fetches(3);
            continue :blk 305;
        },
        390 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 408;
            }
            continue :blk 407;
        },
        391 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 305;
            }
            continue :blk 409;
        },
        392 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 278;
            }
            continue :blk 410;
        },
        393 => {
            abi.fetches(3);
            continue :blk 278;
        },
        394 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 412;
            }
            continue :blk 411;
        },
        395 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 278;
            }
            continue :blk 413;
        },
        396 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800D9D9)) return;
            continue :blk 414;
        },
        397 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 249;
            }
            continue :blk 415;
        },
        398 => {
            abi.fetches(3);
            continue :blk 351;
        },
        399 => {
            abi.fetches(12);
            rt.r[7] = abi.read32(0x0800DE74);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[7], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 416;
        },
        400 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 351;
            }
            continue :blk 417;
        },
        401 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800E1B8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[7] = abi.read32(0x0800E1BC);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800E1C0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 419;
            }
            continue :blk 418;
        },
        402 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 401;
            }
            continue :blk 420;
        },
        403 => {
            abi.fetches(3);
            continue :blk 401;
        },
        404 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 422;
            }
            continue :blk 421;
        },
        405 => {
            abi.fetches(3);
            continue :blk 351;
        },
        406 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 424;
            }
            continue :blk 423;
        },
        407 => {
            abi.fetches(3);
            continue :blk 305;
        },
        408 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 305;
            }
            continue :blk 425;
        },
        409 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 305;
            }
            continue :blk 426;
        },
        410 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 278;
            }
            continue :blk 427;
        },
        411 => {
            abi.fetches(3);
            continue :blk 278;
        },
        412 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 429;
            }
            continue :blk 428;
        },
        413 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 278;
            }
            continue :blk 430;
        },
        414 => {
            abi.fetches(3);
            continue :blk 249;
        },
        415 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 249;
            }
            continue :blk 431;
        },
        416 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 433;
            }
            continue :blk 432;
        },
        417 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 351;
            }
            continue :blk 434;
        },
        418 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 436;
            }
            continue :blk 435;
        },
        419 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 438;
            }
            continue :blk 437;
        },
        420 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 401;
            }
            continue :blk 439;
        },
        421 => {
            abi.fetches(3);
            continue :blk 401;
        },
        422 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 441;
            }
            continue :blk 440;
        },
        423 => {
            abi.fetches(3);
            continue :blk 351;
        },
        424 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 443;
            }
            continue :blk 442;
        },
        425 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 305;
            }
            continue :blk 444;
        },
        426 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 305;
            }
            continue :blk 445;
        },
        427 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DC8B)) return;
            continue :blk 278;
        },
        428 => {
            abi.fetches(3);
            continue :blk 278;
        },
        429 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 447;
            }
            continue :blk 446;
        },
        430 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            continue :blk 448;
        },
        431 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800DA89)) return;
            continue :blk 249;
        },
        432 => {
            abi.fetches(3);
            continue :blk 351;
        },
        433 => {
            abi.fetches(3);
            continue :blk 449;
        },
        434 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 351;
            }
            continue :blk 450;
        },
        435 => {
            abi.fetches(3);
            continue :blk 451;
        },
        436 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 453;
            }
            continue :blk 452;
        },
        437 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        438 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 455;
            }
            continue :blk 454;
        },
        439 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 401;
            }
            continue :blk 456;
        },
        440 => {
            abi.fetches(3);
            continue :blk 401;
        },
        441 => {
            abi.fetches(16);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 401;
            }
            continue :blk 457;
        },
        442 => {
            abi.fetches(3);
            continue :blk 351;
        },
        443 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            continue :blk 458;
        },
        444 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 305;
            }
            continue :blk 459;
        },
        445 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 305;
            }
            continue :blk 460;
        },
        446 => {
            abi.fetches(3);
            continue :blk 278;
        },
        447 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 448;
        },
        448 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 278;
            }
            continue :blk 461;
        },
        449 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 351;
            }
            continue :blk 462;
        },
        450 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 351;
            }
            continue :blk 463;
        },
        451 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 464;
        },
        452 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        453 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 466;
            }
            continue :blk 465;
        },
        454 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        455 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 468;
            }
            continue :blk 467;
        },
        456 => {
            abi.fetches(16);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 401;
            }
            continue :blk 469;
        },
        457 => {
            abi.fetches(16);
            rt.r[7] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 401;
            }
            continue :blk 470;
        },
        458 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 351;
            }
            continue :blk 471;
        },
        459 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 305;
            }
            continue :blk 472;
        },
        460 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DE0B)) return;
            continue :blk 305;
        },
        461 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DBF7)) return;
            continue :blk 473;
        },
        462 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 351;
            }
            continue :blk 474;
        },
        463 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 458;
        },
        464 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 475;
        },
        465 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        466 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 477;
            }
            continue :blk 476;
        },
        467 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        468 => {
            abi.fetches(14);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 478;
        },
        469 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 401;
            }
            continue :blk 479;
        },
        470 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 401;
            }
            continue :blk 480;
        },
        471 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DFA5)) return;
            continue :blk 481;
        },
        472 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DD61)) return;
            continue :blk 482;
        },
        473 => {
            abi.fetches(3);
            continue :blk 278;
        },
        474 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 351;
            }
            continue :blk 483;
        },
        475 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 484;
        },
        476 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        477 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 486;
            }
            continue :blk 485;
        },
        478 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 487;
        },
        479 => {
            abi.fetches(15);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 401;
            }
            continue :blk 488;
        },
        480 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 401;
            }
            continue :blk 489;
        },
        481 => {
            abi.fetches(3);
            continue :blk 351;
        },
        482 => {
            abi.fetches(3);
            continue :blk 305;
        },
        483 => {
            abi.fetches(16);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 351;
            }
            continue :blk 490;
        },
        484 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                hw.func_0800E38E(); return;
            }
            continue :blk 491;
        },
        485 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        486 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 493;
            }
            continue :blk 492;
        },
        487 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 494;
        },
        488 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 401;
            }
            continue :blk 495;
        },
        489 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 401;
            }
            continue :blk 496;
        },
        490 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 351;
            }
            continue :blk 497;
        },
        491 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 498;
        },
        492 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        493 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[2], rt.r[6], 0x2, true);
            continue :blk 499;
        },
        494 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 500;
        },
        495 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 401;
            }
            continue :blk 501;
        },
        496 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800E0EF)) return;
            continue :blk 502;
        },
        497 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E01B)) return;
            continue :blk 351;
        },
        498 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 503;
        },
        499 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 505;
            }
            continue :blk 504;
        },
        500 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 506;
        },
        501 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800E18B)) return;
            continue :blk 401;
        },
        502 => {
            abi.fetches(3);
            continue :blk 401;
        },
        503 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 507;
        },
        504 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        505 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 509;
            }
            continue :blk 508;
        },
        506 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 510;
        },
        507 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 511;
        },
        508 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        509 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 513;
            }
            continue :blk 512;
        },
        510 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E301)) return;
            continue :blk 514;
        },
        511 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E38F)) return;
            continue :blk 515;
        },
        512 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        513 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 517;
            }
            continue :blk 516;
        },
        514 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        515 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        516 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        517 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E26B)) return;
            continue :blk 518;
        },
        518 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        else => unreachable,
    }
}

pub fn func_0800CC02() callconv(.c) void {
    if (!abi.enter(0x0800CC02)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 3;
        },
        2 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = rt.r[10];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.r[1] = rt.r[12];
            if (!abi.call(hw.func_0800E5B8, 0x0800CC35)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[8], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x6, true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(hw.func_0800E38E, 0x0800CEB9)) return;
            continue :blk 7;
        },
        10 => {
            abi.fetches(3);
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800CEDC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0800D428 => continue :blk 18,
                0x0800D214 => continue :blk 16,
                0x0800D4A8 => continue :blk 12,
                0x0800D3A0 => continue :blk 17,
                0x0800D054 => continue :blk 14,
                0x0800CF48 => continue :blk 13,
                0x0800D178 => continue :blk 15,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        13 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0800D048);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[3], rt.r[6] << 1);
            rt.r[8] = rt.r[3];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        14 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0800D0F0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        15 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0800D208);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(hw.func_0800E4B8, 0x0800D21F)) return;
            continue :blk 27;
        },
        17 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0800D41C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 28;
        },
        18 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0800D678);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 29;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0800D678);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            continue :blk 30;
        },
        20 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(0x0800D678);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read32(0x0800D67C);
            rt.cpuAdd(&rt.r[4], rt.r[3], rt.r[7], true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[12] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D680);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 33;
        },
        22 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800D048);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 36;
        },
        24 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800D16C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        25 => {
            abi.fetches(3);
            continue :blk 12;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        27 => {
            abi.fetches(5);
            rt.r[9] = rt.r[4];
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 43;
        },
        29 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 44;
        },
        30 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 45;
        },
        31 => {
            abi.fetches(4);
            if (!abi.call(hw.func_0800E38E, 0x0800D5C5)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[7] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[10] = rt.r[0];
            rt.cpuSub(null, rt.r[1], 0x64, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        33 => {
            abi.fetches(17);
            rt.r[7] = abi.read32(0x0800D04C);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[3], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D050);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 22;
            }
            continue :blk 48;
        },
        34 => {
            abi.fetches(3);
            continue :blk 12;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        36 => {
            abi.fetches(18);
            rt.r[3] = abi.read32(0x0800D0F4);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[3], true);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D0F8);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 24;
            }
            continue :blk 51;
        },
        37 => {
            abi.fetches(3);
            continue :blk 12;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        39 => {
            abi.fetches(3);
            continue :blk 12;
        },
        40 => {
            abi.fetches(17);
            rt.r[4] = abi.read32(0x0800D20C);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D210);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        41 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0800D2CC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        42 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], rt.r[6] << 1);
            rt.r[8] = rt.r[3];
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        43 => {
            abi.fetches(17);
            rt.r[3] = abi.read32(0x0800D420);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D424);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 60;
        },
        44 => {
            abi.fetches(17);
            rt.r[4] = abi.read32(0x0800D67C);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D680);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 61;
        },
        45 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 62;
        },
        46 => {
            abi.fetches(3);
            continue :blk 63;
        },
        47 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x65, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 65;
            }
            continue :blk 64;
        },
        48 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 66;
        },
        49 => {
            abi.fetches(3);
            continue :blk 12;
        },
        50 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800D04C);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D050);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        51 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 69;
        },
        52 => {
            abi.fetches(3);
            continue :blk 12;
        },
        53 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800D170);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D174);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 71;
            }
            continue :blk 70;
        },
        54 => {
            abi.fetches(3);
            continue :blk 12;
        },
        55 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 73;
            }
            continue :blk 72;
        },
        56 => {
            abi.fetches(3);
            continue :blk 12;
        },
        57 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 75;
            }
            continue :blk 74;
        },
        58 => {
            abi.fetches(3);
            continue :blk 12;
        },
        59 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 77;
            }
            continue :blk 76;
        },
        60 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 78;
        },
        61 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 79;
        },
        62 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 80;
        },
        63 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800D770);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0800D774);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800D778);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 82;
            }
            continue :blk 81;
        },
        64 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 84;
            }
            continue :blk 83;
        },
        65 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 63;
            }
            continue :blk 85;
        },
        66 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x45, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 86;
        },
        67 => {
            abi.fetches(3);
            continue :blk 12;
        },
        68 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 88;
            }
            continue :blk 87;
        },
        69 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x47, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 89;
        },
        70 => {
            abi.fetches(3);
            continue :blk 12;
        },
        71 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 91;
            }
            continue :blk 90;
        },
        72 => {
            abi.fetches(3);
            continue :blk 12;
        },
        73 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 93;
            }
            continue :blk 92;
        },
        74 => {
            abi.fetches(3);
            continue :blk 12;
        },
        75 => {
            abi.fetches(17);
            rt.r[4] = abi.read32(0x0800D2D0);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D2D4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 95;
            }
            continue :blk 94;
        },
        76 => {
            abi.fetches(3);
            continue :blk 20;
        },
        77 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800D394);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 97;
            }
            continue :blk 96;
        },
        78 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 98;
        },
        79 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 99;
        },
        80 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800D67C);
            rt.cpuAdd(&rt.r[7], rt.r[1], rt.r[0], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[2], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800D680);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 101;
            }
            continue :blk 100;
        },
        81 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 103;
            }
            continue :blk 102;
        },
        82 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 105;
            }
            continue :blk 104;
        },
        83 => {
            abi.fetches(3);
            continue :blk 63;
        },
        84 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 107;
            }
            continue :blk 106;
        },
        85 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 63;
            }
            continue :blk 108;
        },
        86 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 109;
        },
        87 => {
            abi.fetches(3);
            continue :blk 12;
        },
        88 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 111;
            }
            continue :blk 110;
        },
        89 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 112;
        },
        90 => {
            abi.fetches(3);
            continue :blk 12;
        },
        91 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 114;
            }
            continue :blk 113;
        },
        92 => {
            abi.fetches(3);
            continue :blk 12;
        },
        93 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 116;
            }
            continue :blk 115;
        },
        94 => {
            abi.fetches(3);
            continue :blk 12;
        },
        95 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 118;
            }
            continue :blk 117;
        },
        96 => {
            abi.fetches(3);
            continue :blk 12;
        },
        97 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 120;
            }
            continue :blk 119;
        },
        98 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            continue :blk 121;
        },
        99 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 122;
        },
        100 => {
            abi.fetches(4);
            if (!abi.call(hw.func_0800E38E, 0x0800D4E9)) return;
            continue :blk 101;
        },
        101 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 20;
            }
            continue :blk 123;
        },
        102 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 125;
            }
            continue :blk 124;
        },
        103 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 127;
            }
            continue :blk 126;
        },
        104 => {
            abi.fetches(3);
            continue :blk 127;
        },
        105 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 129;
            }
            continue :blk 128;
        },
        106 => {
            abi.fetches(3);
            continue :blk 63;
        },
        107 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 131;
            }
            continue :blk 130;
        },
        108 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 63;
            }
            continue :blk 132;
        },
        109 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 22;
            }
            continue :blk 133;
        },
        110 => {
            abi.fetches(3);
            continue :blk 12;
        },
        111 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 121;
        },
        112 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 24;
            }
            continue :blk 134;
        },
        113 => {
            abi.fetches(3);
            continue :blk 12;
        },
        114 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 121;
        },
        115 => {
            abi.fetches(3);
            continue :blk 12;
        },
        116 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(hw.func_0800E5B8, 0x0800D205)) return;
            continue :blk 135;
        },
        117 => {
            abi.fetches(3);
            continue :blk 12;
        },
        118 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 137;
            }
            continue :blk 136;
        },
        119 => {
            abi.fetches(3);
            continue :blk 12;
        },
        120 => {
            abi.fetches(18);
            rt.r[4] = abi.read32(0x0800D398);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[7], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800D39C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 139;
            }
            continue :blk 138;
        },
        121 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 140;
        },
        122 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(hw.func_0800E5B8, 0x0800D4A9)) return;
            continue :blk 12;
        },
        123 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 20;
            }
            continue :blk 141;
        },
        124 => {
            abi.fetches(3);
            continue :blk 127;
        },
        125 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 143;
            }
            continue :blk 142;
        },
        126 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 127;
            }
            continue :blk 144;
        },
        127 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0800D9DC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0800D9E0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 145;
        },
        128 => {
            abi.fetches(3);
            continue :blk 127;
        },
        129 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 147;
            }
            continue :blk 146;
        },
        130 => {
            abi.fetches(3);
            continue :blk 63;
        },
        131 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 149;
            }
            continue :blk 148;
        },
        132 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[3], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 63;
            }
            continue :blk 150;
        },
        133 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 22;
            }
            continue :blk 151;
        },
        134 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 24;
            }
            continue :blk 152;
        },
        135 => {
            abi.fetches(3);
            continue :blk 12;
        },
        136 => {
            abi.fetches(3);
            continue :blk 12;
        },
        137 => {
            abi.fetches(16);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 154;
            }
            continue :blk 153;
        },
        138 => {
            abi.fetches(3);
            continue :blk 12;
        },
        139 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 156;
            }
            continue :blk 155;
        },
        140 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(hw.func_0800E5B8, 0x0800D41B)) return;
            continue :blk 157;
        },
        141 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 20;
            }
            continue :blk 158;
        },
        142 => {
            abi.fetches(3);
            continue :blk 127;
        },
        143 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 160;
            }
            continue :blk 159;
        },
        144 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 127;
            }
            continue :blk 161;
        },
        145 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D9E4);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.r[9] = rt.r[7];
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 163;
            }
            continue :blk 162;
        },
        146 => {
            abi.fetches(3);
            continue :blk 127;
        },
        147 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 165;
            }
            continue :blk 164;
        },
        148 => {
            abi.fetches(3);
            continue :blk 63;
        },
        149 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[3], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 63;
            }
            continue :blk 166;
        },
        150 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 63;
            }
            continue :blk 167;
        },
        151 => {
            abi.fetches(3);
            continue :blk 152;
        },
        152 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D0ED)) return;
            continue :blk 168;
        },
        153 => {
            abi.fetches(3);
            continue :blk 12;
        },
        154 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 170;
            }
            continue :blk 169;
        },
        155 => {
            abi.fetches(3);
            continue :blk 12;
        },
        156 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 172;
            }
            continue :blk 171;
        },
        157 => {
            abi.fetches(3);
            continue :blk 12;
        },
        158 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 20;
            }
            continue :blk 173;
        },
        159 => {
            abi.fetches(3);
            continue :blk 127;
        },
        160 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 175;
            }
            continue :blk 174;
        },
        161 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 127;
            }
            continue :blk 176;
        },
        162 => {
            abi.fetches(3);
            continue :blk 177;
        },
        163 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 179;
            }
            continue :blk 178;
        },
        164 => {
            abi.fetches(3);
            continue :blk 127;
        },
        165 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 181;
            }
            continue :blk 180;
        },
        166 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 63;
            }
            continue :blk 182;
        },
        167 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 63;
            }
            continue :blk 183;
        },
        168 => {
            abi.fetches(3);
            continue :blk 12;
        },
        169 => {
            abi.fetches(3);
            continue :blk 12;
        },
        170 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            continue :blk 184;
        },
        171 => {
            abi.fetches(3);
            continue :blk 12;
        },
        172 => {
            abi.fetches(16);
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 186;
            }
            continue :blk 185;
        },
        173 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 20;
            }
            continue :blk 187;
        },
        174 => {
            abi.fetches(3);
            continue :blk 127;
        },
        175 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x0800D770);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read32(0x0800D774);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[7], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D778);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 189;
            }
            continue :blk 188;
        },
        176 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 127;
            }
            continue :blk 190;
        },
        177 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800DB54);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0800DB58);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800DB5C);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 192;
            }
            continue :blk 191;
        },
        178 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 194;
            }
            continue :blk 193;
        },
        179 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 177;
            }
            continue :blk 195;
        },
        180 => {
            abi.fetches(3);
            continue :blk 127;
        },
        181 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 197;
            }
            continue :blk 196;
        },
        182 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 63;
            }
            continue :blk 198;
        },
        183 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 63;
            }
            continue :blk 199;
        },
        184 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D393)) return;
            continue :blk 200;
        },
        185 => {
            abi.fetches(3);
            continue :blk 12;
        },
        186 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 202;
            }
            continue :blk 201;
        },
        187 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 20;
            }
            continue :blk 203;
        },
        188 => {
            abi.fetches(3);
            continue :blk 127;
        },
        189 => {
            abi.fetches(3);
            continue :blk 204;
        },
        190 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 127;
            }
            continue :blk 205;
        },
        191 => {
            abi.fetches(3);
            continue :blk 206;
        },
        192 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 208;
            }
            continue :blk 207;
        },
        193 => {
            abi.fetches(3);
            continue :blk 177;
        },
        194 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 210;
            }
            continue :blk 209;
        },
        195 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 177;
            }
            continue :blk 211;
        },
        196 => {
            abi.fetches(3);
            continue :blk 127;
        },
        197 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 213;
            }
            continue :blk 212;
        },
        198 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 63;
            }
            continue :blk 214;
        },
        199 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 63;
            }
            continue :blk 215;
        },
        200 => {
            abi.fetches(3);
            continue :blk 12;
        },
        201 => {
            abi.fetches(3);
            continue :blk 12;
        },
        202 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            continue :blk 184;
        },
        203 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 20;
            }
            continue :blk 216;
        },
        204 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 127;
            }
            continue :blk 217;
        },
        205 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 127;
            }
            continue :blk 218;
        },
        206 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800DD64);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0800DD68);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800DD6C);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 220;
            }
            continue :blk 219;
        },
        207 => {
            abi.fetches(3);
            continue :blk 221;
        },
        208 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 223;
            }
            continue :blk 222;
        },
        209 => {
            abi.fetches(3);
            continue :blk 177;
        },
        210 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 225;
            }
            continue :blk 224;
        },
        211 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 177;
            }
            continue :blk 226;
        },
        212 => {
            abi.fetches(3);
            continue :blk 127;
        },
        213 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 228;
            }
            continue :blk 227;
        },
        214 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 63;
            }
            continue :blk 229;
        },
        215 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D707)) return;
            continue :blk 63;
        },
        216 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 20;
            }
            continue :blk 230;
        },
        217 => {
            abi.fetches(15);
            rt.r[7] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 127;
            }
            continue :blk 231;
        },
        218 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x2, true);
            continue :blk 232;
        },
        219 => {
            abi.fetches(3);
            continue :blk 233;
        },
        220 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 235;
            }
            continue :blk 234;
        },
        221 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 206;
            }
            continue :blk 236;
        },
        222 => {
            abi.fetches(3);
            continue :blk 206;
        },
        223 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 238;
            }
            continue :blk 237;
        },
        224 => {
            abi.fetches(3);
            continue :blk 177;
        },
        225 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 240;
            }
            continue :blk 239;
        },
        226 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 177;
            }
            continue :blk 241;
        },
        227 => {
            abi.fetches(3);
            continue :blk 127;
        },
        228 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            continue :blk 232;
        },
        229 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D675)) return;
            continue :blk 242;
        },
        230 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D59B)) return;
            continue :blk 20;
        },
        231 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[3], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 127;
            }
            continue :blk 243;
        },
        232 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 127;
            }
            continue :blk 244;
        },
        233 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800DE70);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.r[2] = abi.read32(0x0800DE74);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800DE78);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 246;
            }
            continue :blk 245;
        },
        234 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 248;
            }
            continue :blk 247;
        },
        235 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 233;
            }
            continue :blk 249;
        },
        236 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 206;
            }
            continue :blk 250;
        },
        237 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 252;
            }
            continue :blk 251;
        },
        238 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 254;
            }
            continue :blk 253;
        },
        239 => {
            abi.fetches(3);
            continue :blk 177;
        },
        240 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 256;
            }
            continue :blk 255;
        },
        241 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 177;
            }
            continue :blk 257;
        },
        242 => {
            abi.fetches(3);
            continue :blk 63;
        },
        243 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 127;
            }
            continue :blk 258;
        },
        244 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D89B)) return;
            continue :blk 259;
        },
        245 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 261;
            }
            continue :blk 260;
        },
        246 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 263;
            }
            continue :blk 262;
        },
        247 => {
            abi.fetches(3);
            continue :blk 233;
        },
        248 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 265;
            }
            continue :blk 264;
        },
        249 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 233;
            }
            continue :blk 266;
        },
        250 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 267;
        },
        251 => {
            abi.fetches(3);
            continue :blk 206;
        },
        252 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 269;
            }
            continue :blk 268;
        },
        253 => {
            abi.fetches(3);
            continue :blk 206;
        },
        254 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 271;
            }
            continue :blk 270;
        },
        255 => {
            abi.fetches(3);
            continue :blk 177;
        },
        256 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 177;
            }
            continue :blk 272;
        },
        257 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 177;
            }
            continue :blk 273;
        },
        258 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 127;
            }
            continue :blk 274;
        },
        259 => {
            abi.fetches(3);
            continue :blk 127;
        },
        260 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 276;
            }
            continue :blk 275;
        },
        261 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 278;
            }
            continue :blk 277;
        },
        262 => {
            abi.fetches(3);
            continue :blk 279;
        },
        263 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 281;
            }
            continue :blk 280;
        },
        264 => {
            abi.fetches(3);
            continue :blk 233;
        },
        265 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 283;
            }
            continue :blk 282;
        },
        266 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 233;
            }
            continue :blk 284;
        },
        267 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 206;
            }
            continue :blk 285;
        },
        268 => {
            abi.fetches(3);
            continue :blk 206;
        },
        269 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 287;
            }
            continue :blk 286;
        },
        270 => {
            abi.fetches(3);
            continue :blk 206;
        },
        271 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 288;
        },
        272 => {
            abi.fetches(15);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 177;
            }
            continue :blk 289;
        },
        273 => {
            abi.fetches(13);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 177;
            }
            continue :blk 290;
        },
        274 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D90F)) return;
            continue :blk 127;
        },
        275 => {
            abi.fetches(3);
            continue :blk 279;
        },
        276 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 292;
            }
            continue :blk 291;
        },
        277 => {
            abi.fetches(3);
            continue :blk 279;
        },
        278 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 294;
            }
            continue :blk 293;
        },
        279 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800E040);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0800E044);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[3], true);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[7], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800E048);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 296;
            }
            continue :blk 295;
        },
        280 => {
            abi.fetches(3);
            continue :blk 279;
        },
        281 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 298;
            }
            continue :blk 297;
        },
        282 => {
            abi.fetches(3);
            continue :blk 233;
        },
        283 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 300;
            }
            continue :blk 299;
        },
        284 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 233;
            }
            continue :blk 301;
        },
        285 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 302;
        },
        286 => {
            abi.fetches(3);
            continue :blk 206;
        },
        287 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 304;
            }
            continue :blk 303;
        },
        288 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 206;
            }
            continue :blk 305;
        },
        289 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 177;
            }
            continue :blk 306;
        },
        290 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 177;
            }
            continue :blk 307;
        },
        291 => {
            abi.fetches(3);
            continue :blk 279;
        },
        292 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 309;
            }
            continue :blk 308;
        },
        293 => {
            abi.fetches(3);
            continue :blk 279;
        },
        294 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 279;
            }
            continue :blk 310;
        },
        295 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 312;
            }
            continue :blk 311;
        },
        296 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 314;
            }
            continue :blk 313;
        },
        297 => {
            abi.fetches(3);
            continue :blk 279;
        },
        298 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 316;
            }
            continue :blk 315;
        },
        299 => {
            abi.fetches(3);
            continue :blk 233;
        },
        300 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 318;
            }
            continue :blk 317;
        },
        301 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 233;
            }
            continue :blk 319;
        },
        302 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 320;
        },
        303 => {
            abi.fetches(3);
            continue :blk 206;
        },
        304 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 322;
            }
            continue :blk 321;
        },
        305 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 323;
        },
        306 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 177;
            }
            continue :blk 324;
        },
        307 => {
            abi.fetches(15);
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 177;
            }
            continue :blk 325;
        },
        308 => {
            abi.fetches(3);
            continue :blk 279;
        },
        309 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 327;
            }
            continue :blk 326;
        },
        310 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 279;
            }
            continue :blk 328;
        },
        311 => {
            abi.fetches(3);
            continue :blk 329;
        },
        312 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 329;
            }
            continue :blk 330;
        },
        313 => {
            abi.fetches(3);
            continue :blk 329;
        },
        314 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 332;
            }
            continue :blk 331;
        },
        315 => {
            abi.fetches(3);
            continue :blk 279;
        },
        316 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 334;
            }
            continue :blk 333;
        },
        317 => {
            abi.fetches(3);
            continue :blk 233;
        },
        318 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 336;
            }
            continue :blk 335;
        },
        319 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 233;
            }
            continue :blk 337;
        },
        320 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 338;
        },
        321 => {
            abi.fetches(3);
            continue :blk 206;
        },
        322 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 340;
            }
            continue :blk 339;
        },
        323 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 341;
        },
        324 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800D9D9)) return;
            continue :blk 342;
        },
        325 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 177;
            }
            continue :blk 343;
        },
        326 => {
            abi.fetches(3);
            continue :blk 279;
        },
        327 => {
            abi.fetches(12);
            rt.r[7] = abi.read32(0x0800DE74);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[7], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 344;
        },
        328 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 279;
            }
            continue :blk 345;
        },
        329 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800E1B8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[7] = abi.read32(0x0800E1BC);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800E1C0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 347;
            }
            continue :blk 346;
        },
        330 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 329;
            }
            continue :blk 348;
        },
        331 => {
            abi.fetches(3);
            continue :blk 329;
        },
        332 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 350;
            }
            continue :blk 349;
        },
        333 => {
            abi.fetches(3);
            continue :blk 279;
        },
        334 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 352;
            }
            continue :blk 351;
        },
        335 => {
            abi.fetches(3);
            continue :blk 233;
        },
        336 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 233;
            }
            continue :blk 353;
        },
        337 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 233;
            }
            continue :blk 354;
        },
        338 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 355;
        },
        339 => {
            abi.fetches(3);
            continue :blk 206;
        },
        340 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 357;
            }
            continue :blk 356;
        },
        341 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 358;
        },
        342 => {
            abi.fetches(3);
            continue :blk 177;
        },
        343 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 177;
            }
            continue :blk 359;
        },
        344 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 361;
            }
            continue :blk 360;
        },
        345 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 279;
            }
            continue :blk 362;
        },
        346 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 364;
            }
            continue :blk 363;
        },
        347 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 366;
            }
            continue :blk 365;
        },
        348 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 329;
            }
            continue :blk 367;
        },
        349 => {
            abi.fetches(3);
            continue :blk 329;
        },
        350 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 369;
            }
            continue :blk 368;
        },
        351 => {
            abi.fetches(3);
            continue :blk 279;
        },
        352 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 371;
            }
            continue :blk 370;
        },
        353 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 233;
            }
            continue :blk 372;
        },
        354 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 233;
            }
            continue :blk 373;
        },
        355 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DC8B)) return;
            continue :blk 206;
        },
        356 => {
            abi.fetches(3);
            continue :blk 206;
        },
        357 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 375;
            }
            continue :blk 374;
        },
        358 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            continue :blk 376;
        },
        359 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800DA89)) return;
            continue :blk 177;
        },
        360 => {
            abi.fetches(3);
            continue :blk 279;
        },
        361 => {
            abi.fetches(3);
            continue :blk 377;
        },
        362 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 279;
            }
            continue :blk 378;
        },
        363 => {
            abi.fetches(3);
            continue :blk 379;
        },
        364 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 381;
            }
            continue :blk 380;
        },
        365 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        366 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 383;
            }
            continue :blk 382;
        },
        367 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 329;
            }
            continue :blk 384;
        },
        368 => {
            abi.fetches(3);
            continue :blk 329;
        },
        369 => {
            abi.fetches(16);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 329;
            }
            continue :blk 385;
        },
        370 => {
            abi.fetches(3);
            continue :blk 279;
        },
        371 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            continue :blk 386;
        },
        372 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 233;
            }
            continue :blk 387;
        },
        373 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 233;
            }
            continue :blk 388;
        },
        374 => {
            abi.fetches(3);
            continue :blk 206;
        },
        375 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 376;
        },
        376 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 389;
        },
        377 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 279;
            }
            continue :blk 390;
        },
        378 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 279;
            }
            continue :blk 391;
        },
        379 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 392;
        },
        380 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        381 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 394;
            }
            continue :blk 393;
        },
        382 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        383 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 396;
            }
            continue :blk 395;
        },
        384 => {
            abi.fetches(16);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 329;
            }
            continue :blk 397;
        },
        385 => {
            abi.fetches(16);
            rt.r[7] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 329;
            }
            continue :blk 398;
        },
        386 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 279;
            }
            continue :blk 399;
        },
        387 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 233;
            }
            continue :blk 400;
        },
        388 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DE0B)) return;
            continue :blk 233;
        },
        389 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DBF7)) return;
            continue :blk 401;
        },
        390 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 279;
            }
            continue :blk 402;
        },
        391 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 386;
        },
        392 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 403;
        },
        393 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        394 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 405;
            }
            continue :blk 404;
        },
        395 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        396 => {
            abi.fetches(14);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 406;
        },
        397 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 329;
            }
            continue :blk 407;
        },
        398 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 329;
            }
            continue :blk 408;
        },
        399 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DFA5)) return;
            continue :blk 409;
        },
        400 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DD61)) return;
            continue :blk 410;
        },
        401 => {
            abi.fetches(3);
            continue :blk 206;
        },
        402 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 279;
            }
            continue :blk 411;
        },
        403 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 412;
        },
        404 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        405 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 414;
            }
            continue :blk 413;
        },
        406 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 415;
        },
        407 => {
            abi.fetches(15);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 329;
            }
            continue :blk 416;
        },
        408 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 329;
            }
            continue :blk 417;
        },
        409 => {
            abi.fetches(3);
            continue :blk 279;
        },
        410 => {
            abi.fetches(3);
            continue :blk 233;
        },
        411 => {
            abi.fetches(16);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 279;
            }
            continue :blk 418;
        },
        412 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                hw.func_0800E38E(); return;
            }
            continue :blk 419;
        },
        413 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        414 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 421;
            }
            continue :blk 420;
        },
        415 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 422;
        },
        416 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 329;
            }
            continue :blk 423;
        },
        417 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 329;
            }
            continue :blk 424;
        },
        418 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 279;
            }
            continue :blk 425;
        },
        419 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 426;
        },
        420 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        421 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[2], rt.r[6], 0x2, true);
            continue :blk 427;
        },
        422 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 428;
        },
        423 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 329;
            }
            continue :blk 429;
        },
        424 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800E0EF)) return;
            continue :blk 430;
        },
        425 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E01B)) return;
            continue :blk 279;
        },
        426 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 431;
        },
        427 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 433;
            }
            continue :blk 432;
        },
        428 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 434;
        },
        429 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800E18B)) return;
            continue :blk 329;
        },
        430 => {
            abi.fetches(3);
            continue :blk 329;
        },
        431 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 435;
        },
        432 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        433 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 437;
            }
            continue :blk 436;
        },
        434 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 438;
        },
        435 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 439;
        },
        436 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        437 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 441;
            }
            continue :blk 440;
        },
        438 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E301)) return;
            continue :blk 442;
        },
        439 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E38F)) return;
            continue :blk 443;
        },
        440 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        441 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 445;
            }
            continue :blk 444;
        },
        442 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        443 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        444 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        445 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E26B)) return;
            continue :blk 446;
        },
        446 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        else => unreachable,
    }
}

pub fn func_0800D214() callconv(.c) void {
    if (!abi.enter(0x0800D214)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(hw.func_0800E4B8, 0x0800D21F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[9] = rt.r[4];
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0800D2CC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], rt.r[6] << 1);
            rt.r[8] = rt.r[3];
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            continue :blk 8;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(3);
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        9 => {
            abi.fetches(3);
            continue :blk 8;
        },
        10 => {
            abi.fetches(17);
            rt.r[4] = abi.read32(0x0800D2D0);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D2D4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(3);
            continue :blk 14;
        },
        12 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0800D394);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0800D678);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            continue :blk 19;
        },
        14 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(0x0800D678);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read32(0x0800D67C);
            rt.cpuAdd(&rt.r[4], rt.r[3], rt.r[7], true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[12] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D680);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        15 => {
            abi.fetches(3);
            continue :blk 8;
        },
        16 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        17 => {
            abi.fetches(3);
            continue :blk 8;
        },
        18 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        19 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 26;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(hw.func_0800E38E, 0x0800D5C5)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[7] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[10] = rt.r[0];
            rt.cpuSub(null, rt.r[1], 0x64, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        22 => {
            abi.fetches(3);
            continue :blk 8;
        },
        23 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        24 => {
            abi.fetches(3);
            continue :blk 8;
        },
        25 => {
            abi.fetches(18);
            rt.r[4] = abi.read32(0x0800D398);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[7], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800D39C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 33;
        },
        27 => {
            abi.fetches(3);
            continue :blk 34;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x65, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        29 => {
            abi.fetches(3);
            continue :blk 8;
        },
        30 => {
            abi.fetches(16);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        31 => {
            abi.fetches(3);
            continue :blk 8;
        },
        32 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        33 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 41;
        },
        34 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800D770);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0800D774);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800D778);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 46;
        },
        37 => {
            abi.fetches(3);
            continue :blk 8;
        },
        38 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        39 => {
            abi.fetches(3);
            continue :blk 8;
        },
        40 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        41 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800D67C);
            rt.cpuAdd(&rt.r[7], rt.r[1], rt.r[0], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[2], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800D680);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        42 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        43 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        44 => {
            abi.fetches(3);
            continue :blk 34;
        },
        45 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 58;
            }
            continue :blk 57;
        },
        46 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 59;
        },
        47 => {
            abi.fetches(3);
            continue :blk 8;
        },
        48 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            continue :blk 60;
        },
        49 => {
            abi.fetches(3);
            continue :blk 8;
        },
        50 => {
            abi.fetches(16);
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 62;
            }
            continue :blk 61;
        },
        51 => {
            abi.fetches(4);
            if (!abi.call(hw.func_0800E38E, 0x0800D4E9)) return;
            continue :blk 52;
        },
        52 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 63;
        },
        53 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 65;
            }
            continue :blk 64;
        },
        54 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        55 => {
            abi.fetches(3);
            continue :blk 67;
        },
        56 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 69;
            }
            continue :blk 68;
        },
        57 => {
            abi.fetches(3);
            continue :blk 34;
        },
        58 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 71;
            }
            continue :blk 70;
        },
        59 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 72;
        },
        60 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D393)) return;
            continue :blk 73;
        },
        61 => {
            abi.fetches(3);
            continue :blk 8;
        },
        62 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 75;
            }
            continue :blk 74;
        },
        63 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 76;
        },
        64 => {
            abi.fetches(3);
            continue :blk 67;
        },
        65 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 78;
            }
            continue :blk 77;
        },
        66 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 67;
            }
            continue :blk 79;
        },
        67 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0800D9DC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0800D9E0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 80;
        },
        68 => {
            abi.fetches(3);
            continue :blk 67;
        },
        69 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 82;
            }
            continue :blk 81;
        },
        70 => {
            abi.fetches(3);
            continue :blk 34;
        },
        71 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 84;
            }
            continue :blk 83;
        },
        72 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[3], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 85;
        },
        73 => {
            abi.fetches(3);
            continue :blk 8;
        },
        74 => {
            abi.fetches(3);
            continue :blk 8;
        },
        75 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            continue :blk 60;
        },
        76 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 86;
        },
        77 => {
            abi.fetches(3);
            continue :blk 67;
        },
        78 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 88;
            }
            continue :blk 87;
        },
        79 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 67;
            }
            continue :blk 89;
        },
        80 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D9E4);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.r[9] = rt.r[7];
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 91;
            }
            continue :blk 90;
        },
        81 => {
            abi.fetches(3);
            continue :blk 67;
        },
        82 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 93;
            }
            continue :blk 92;
        },
        83 => {
            abi.fetches(3);
            continue :blk 34;
        },
        84 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[3], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 34;
            }
            continue :blk 94;
        },
        85 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 34;
            }
            continue :blk 95;
        },
        86 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 96;
        },
        87 => {
            abi.fetches(3);
            continue :blk 67;
        },
        88 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 98;
            }
            continue :blk 97;
        },
        89 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 99;
        },
        90 => {
            abi.fetches(3);
            continue :blk 100;
        },
        91 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 102;
            }
            continue :blk 101;
        },
        92 => {
            abi.fetches(3);
            continue :blk 67;
        },
        93 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 104;
            }
            continue :blk 103;
        },
        94 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 34;
            }
            continue :blk 105;
        },
        95 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 34;
            }
            continue :blk 106;
        },
        96 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 107;
        },
        97 => {
            abi.fetches(3);
            continue :blk 67;
        },
        98 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x0800D770);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read32(0x0800D774);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[7], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D778);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 109;
            }
            continue :blk 108;
        },
        99 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 67;
            }
            continue :blk 110;
        },
        100 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800DB54);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0800DB58);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800DB5C);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 112;
            }
            continue :blk 111;
        },
        101 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 114;
            }
            continue :blk 113;
        },
        102 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 100;
            }
            continue :blk 115;
        },
        103 => {
            abi.fetches(3);
            continue :blk 67;
        },
        104 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 117;
            }
            continue :blk 116;
        },
        105 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 34;
            }
            continue :blk 118;
        },
        106 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 34;
            }
            continue :blk 119;
        },
        107 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 120;
        },
        108 => {
            abi.fetches(3);
            continue :blk 67;
        },
        109 => {
            abi.fetches(3);
            continue :blk 121;
        },
        110 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 67;
            }
            continue :blk 122;
        },
        111 => {
            abi.fetches(3);
            continue :blk 123;
        },
        112 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 125;
            }
            continue :blk 124;
        },
        113 => {
            abi.fetches(3);
            continue :blk 100;
        },
        114 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 127;
            }
            continue :blk 126;
        },
        115 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 100;
            }
            continue :blk 128;
        },
        116 => {
            abi.fetches(3);
            continue :blk 67;
        },
        117 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 130;
            }
            continue :blk 129;
        },
        118 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 34;
            }
            continue :blk 131;
        },
        119 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 34;
            }
            continue :blk 132;
        },
        120 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 133;
        },
        121 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 134;
        },
        122 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 67;
            }
            continue :blk 135;
        },
        123 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800DD64);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0800DD68);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800DD6C);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 137;
            }
            continue :blk 136;
        },
        124 => {
            abi.fetches(3);
            continue :blk 138;
        },
        125 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 140;
            }
            continue :blk 139;
        },
        126 => {
            abi.fetches(3);
            continue :blk 100;
        },
        127 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 142;
            }
            continue :blk 141;
        },
        128 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 100;
            }
            continue :blk 143;
        },
        129 => {
            abi.fetches(3);
            continue :blk 67;
        },
        130 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 145;
            }
            continue :blk 144;
        },
        131 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 34;
            }
            continue :blk 146;
        },
        132 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D707)) return;
            continue :blk 34;
        },
        133 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 147;
        },
        134 => {
            abi.fetches(15);
            rt.r[7] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 67;
            }
            continue :blk 148;
        },
        135 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x2, true);
            continue :blk 149;
        },
        136 => {
            abi.fetches(3);
            continue :blk 150;
        },
        137 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 152;
            }
            continue :blk 151;
        },
        138 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 123;
            }
            continue :blk 153;
        },
        139 => {
            abi.fetches(3);
            continue :blk 123;
        },
        140 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 155;
            }
            continue :blk 154;
        },
        141 => {
            abi.fetches(3);
            continue :blk 100;
        },
        142 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 157;
            }
            continue :blk 156;
        },
        143 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 100;
            }
            continue :blk 158;
        },
        144 => {
            abi.fetches(3);
            continue :blk 67;
        },
        145 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            continue :blk 149;
        },
        146 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D675)) return;
            continue :blk 159;
        },
        147 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D59B)) return;
            continue :blk 14;
        },
        148 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[3], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 67;
            }
            continue :blk 160;
        },
        149 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 67;
            }
            continue :blk 161;
        },
        150 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800DE70);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.r[2] = abi.read32(0x0800DE74);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800DE78);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 163;
            }
            continue :blk 162;
        },
        151 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 165;
            }
            continue :blk 164;
        },
        152 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 150;
            }
            continue :blk 166;
        },
        153 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 123;
            }
            continue :blk 167;
        },
        154 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 169;
            }
            continue :blk 168;
        },
        155 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 171;
            }
            continue :blk 170;
        },
        156 => {
            abi.fetches(3);
            continue :blk 100;
        },
        157 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 173;
            }
            continue :blk 172;
        },
        158 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 100;
            }
            continue :blk 174;
        },
        159 => {
            abi.fetches(3);
            continue :blk 34;
        },
        160 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 67;
            }
            continue :blk 175;
        },
        161 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D89B)) return;
            continue :blk 176;
        },
        162 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 178;
            }
            continue :blk 177;
        },
        163 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 180;
            }
            continue :blk 179;
        },
        164 => {
            abi.fetches(3);
            continue :blk 150;
        },
        165 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 182;
            }
            continue :blk 181;
        },
        166 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 150;
            }
            continue :blk 183;
        },
        167 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 123;
            }
            continue :blk 184;
        },
        168 => {
            abi.fetches(3);
            continue :blk 123;
        },
        169 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 186;
            }
            continue :blk 185;
        },
        170 => {
            abi.fetches(3);
            continue :blk 123;
        },
        171 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 188;
            }
            continue :blk 187;
        },
        172 => {
            abi.fetches(3);
            continue :blk 100;
        },
        173 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 100;
            }
            continue :blk 189;
        },
        174 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 100;
            }
            continue :blk 190;
        },
        175 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 67;
            }
            continue :blk 191;
        },
        176 => {
            abi.fetches(3);
            continue :blk 67;
        },
        177 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 193;
            }
            continue :blk 192;
        },
        178 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 195;
            }
            continue :blk 194;
        },
        179 => {
            abi.fetches(3);
            continue :blk 196;
        },
        180 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 198;
            }
            continue :blk 197;
        },
        181 => {
            abi.fetches(3);
            continue :blk 150;
        },
        182 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 200;
            }
            continue :blk 199;
        },
        183 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 150;
            }
            continue :blk 201;
        },
        184 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 123;
            }
            continue :blk 202;
        },
        185 => {
            abi.fetches(3);
            continue :blk 123;
        },
        186 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 204;
            }
            continue :blk 203;
        },
        187 => {
            abi.fetches(3);
            continue :blk 123;
        },
        188 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 123;
            }
            continue :blk 205;
        },
        189 => {
            abi.fetches(15);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 100;
            }
            continue :blk 206;
        },
        190 => {
            abi.fetches(13);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 100;
            }
            continue :blk 207;
        },
        191 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D90F)) return;
            continue :blk 67;
        },
        192 => {
            abi.fetches(3);
            continue :blk 196;
        },
        193 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 209;
            }
            continue :blk 208;
        },
        194 => {
            abi.fetches(3);
            continue :blk 196;
        },
        195 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 211;
            }
            continue :blk 210;
        },
        196 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800E040);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0800E044);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[3], true);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[7], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800E048);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 213;
            }
            continue :blk 212;
        },
        197 => {
            abi.fetches(3);
            continue :blk 196;
        },
        198 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 215;
            }
            continue :blk 214;
        },
        199 => {
            abi.fetches(3);
            continue :blk 150;
        },
        200 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 217;
            }
            continue :blk 216;
        },
        201 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 150;
            }
            continue :blk 218;
        },
        202 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 123;
            }
            continue :blk 219;
        },
        203 => {
            abi.fetches(3);
            continue :blk 123;
        },
        204 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 221;
            }
            continue :blk 220;
        },
        205 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 123;
            }
            continue :blk 222;
        },
        206 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 100;
            }
            continue :blk 223;
        },
        207 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 100;
            }
            continue :blk 224;
        },
        208 => {
            abi.fetches(3);
            continue :blk 196;
        },
        209 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 226;
            }
            continue :blk 225;
        },
        210 => {
            abi.fetches(3);
            continue :blk 196;
        },
        211 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 196;
            }
            continue :blk 227;
        },
        212 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 229;
            }
            continue :blk 228;
        },
        213 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 231;
            }
            continue :blk 230;
        },
        214 => {
            abi.fetches(3);
            continue :blk 196;
        },
        215 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 233;
            }
            continue :blk 232;
        },
        216 => {
            abi.fetches(3);
            continue :blk 150;
        },
        217 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 235;
            }
            continue :blk 234;
        },
        218 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 150;
            }
            continue :blk 236;
        },
        219 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 123;
            }
            continue :blk 237;
        },
        220 => {
            abi.fetches(3);
            continue :blk 123;
        },
        221 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 239;
            }
            continue :blk 238;
        },
        222 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 123;
            }
            continue :blk 240;
        },
        223 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 100;
            }
            continue :blk 241;
        },
        224 => {
            abi.fetches(15);
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 100;
            }
            continue :blk 242;
        },
        225 => {
            abi.fetches(3);
            continue :blk 196;
        },
        226 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 244;
            }
            continue :blk 243;
        },
        227 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 245;
        },
        228 => {
            abi.fetches(3);
            continue :blk 246;
        },
        229 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 246;
            }
            continue :blk 247;
        },
        230 => {
            abi.fetches(3);
            continue :blk 246;
        },
        231 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 249;
            }
            continue :blk 248;
        },
        232 => {
            abi.fetches(3);
            continue :blk 196;
        },
        233 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 251;
            }
            continue :blk 250;
        },
        234 => {
            abi.fetches(3);
            continue :blk 150;
        },
        235 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 253;
            }
            continue :blk 252;
        },
        236 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 150;
            }
            continue :blk 254;
        },
        237 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 123;
            }
            continue :blk 255;
        },
        238 => {
            abi.fetches(3);
            continue :blk 123;
        },
        239 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 257;
            }
            continue :blk 256;
        },
        240 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 123;
            }
            continue :blk 258;
        },
        241 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800D9D9)) return;
            continue :blk 259;
        },
        242 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 100;
            }
            continue :blk 260;
        },
        243 => {
            abi.fetches(3);
            continue :blk 196;
        },
        244 => {
            abi.fetches(12);
            rt.r[7] = abi.read32(0x0800DE74);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[7], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 261;
        },
        245 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 262;
        },
        246 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800E1B8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[7] = abi.read32(0x0800E1BC);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800E1C0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 264;
            }
            continue :blk 263;
        },
        247 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 246;
            }
            continue :blk 265;
        },
        248 => {
            abi.fetches(3);
            continue :blk 246;
        },
        249 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 267;
            }
            continue :blk 266;
        },
        250 => {
            abi.fetches(3);
            continue :blk 196;
        },
        251 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 269;
            }
            continue :blk 268;
        },
        252 => {
            abi.fetches(3);
            continue :blk 150;
        },
        253 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 150;
            }
            continue :blk 270;
        },
        254 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 150;
            }
            continue :blk 271;
        },
        255 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 123;
            }
            continue :blk 272;
        },
        256 => {
            abi.fetches(3);
            continue :blk 123;
        },
        257 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 274;
            }
            continue :blk 273;
        },
        258 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 123;
            }
            continue :blk 275;
        },
        259 => {
            abi.fetches(3);
            continue :blk 100;
        },
        260 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 100;
            }
            continue :blk 276;
        },
        261 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 278;
            }
            continue :blk 277;
        },
        262 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 279;
        },
        263 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 281;
            }
            continue :blk 280;
        },
        264 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 283;
            }
            continue :blk 282;
        },
        265 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 246;
            }
            continue :blk 284;
        },
        266 => {
            abi.fetches(3);
            continue :blk 246;
        },
        267 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 286;
            }
            continue :blk 285;
        },
        268 => {
            abi.fetches(3);
            continue :blk 196;
        },
        269 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 288;
            }
            continue :blk 287;
        },
        270 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 150;
            }
            continue :blk 289;
        },
        271 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 150;
            }
            continue :blk 290;
        },
        272 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DC8B)) return;
            continue :blk 123;
        },
        273 => {
            abi.fetches(3);
            continue :blk 123;
        },
        274 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 292;
            }
            continue :blk 291;
        },
        275 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            continue :blk 293;
        },
        276 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800DA89)) return;
            continue :blk 100;
        },
        277 => {
            abi.fetches(3);
            continue :blk 196;
        },
        278 => {
            abi.fetches(3);
            continue :blk 294;
        },
        279 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 295;
        },
        280 => {
            abi.fetches(3);
            continue :blk 296;
        },
        281 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 298;
            }
            continue :blk 297;
        },
        282 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        283 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 300;
            }
            continue :blk 299;
        },
        284 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 246;
            }
            continue :blk 301;
        },
        285 => {
            abi.fetches(3);
            continue :blk 246;
        },
        286 => {
            abi.fetches(16);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 246;
            }
            continue :blk 302;
        },
        287 => {
            abi.fetches(3);
            continue :blk 196;
        },
        288 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            continue :blk 303;
        },
        289 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 150;
            }
            continue :blk 304;
        },
        290 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 150;
            }
            continue :blk 305;
        },
        291 => {
            abi.fetches(3);
            continue :blk 123;
        },
        292 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 293;
        },
        293 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 123;
            }
            continue :blk 306;
        },
        294 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 196;
            }
            continue :blk 307;
        },
        295 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 308;
        },
        296 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 309;
        },
        297 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        298 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 311;
            }
            continue :blk 310;
        },
        299 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        300 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 313;
            }
            continue :blk 312;
        },
        301 => {
            abi.fetches(16);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 246;
            }
            continue :blk 314;
        },
        302 => {
            abi.fetches(16);
            rt.r[7] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 246;
            }
            continue :blk 315;
        },
        303 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 316;
        },
        304 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 150;
            }
            continue :blk 317;
        },
        305 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DE0B)) return;
            continue :blk 150;
        },
        306 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DBF7)) return;
            continue :blk 318;
        },
        307 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 319;
        },
        308 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 303;
        },
        309 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 320;
        },
        310 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        311 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 322;
            }
            continue :blk 321;
        },
        312 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        313 => {
            abi.fetches(14);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 323;
        },
        314 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 246;
            }
            continue :blk 324;
        },
        315 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 246;
            }
            continue :blk 325;
        },
        316 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DFA5)) return;
            continue :blk 326;
        },
        317 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DD61)) return;
            continue :blk 327;
        },
        318 => {
            abi.fetches(3);
            continue :blk 123;
        },
        319 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 328;
        },
        320 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 329;
        },
        321 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        322 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 331;
            }
            continue :blk 330;
        },
        323 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 332;
        },
        324 => {
            abi.fetches(15);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 246;
            }
            continue :blk 333;
        },
        325 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 246;
            }
            continue :blk 334;
        },
        326 => {
            abi.fetches(3);
            continue :blk 196;
        },
        327 => {
            abi.fetches(3);
            continue :blk 150;
        },
        328 => {
            abi.fetches(16);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 335;
        },
        329 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                hw.func_0800E38E(); return;
            }
            continue :blk 336;
        },
        330 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        331 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 338;
            }
            continue :blk 337;
        },
        332 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 339;
        },
        333 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 246;
            }
            continue :blk 340;
        },
        334 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 246;
            }
            continue :blk 341;
        },
        335 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 196;
            }
            continue :blk 342;
        },
        336 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 343;
        },
        337 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        338 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[2], rt.r[6], 0x2, true);
            continue :blk 344;
        },
        339 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 345;
        },
        340 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 246;
            }
            continue :blk 346;
        },
        341 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800E0EF)) return;
            continue :blk 347;
        },
        342 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E01B)) return;
            continue :blk 196;
        },
        343 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 348;
        },
        344 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 350;
            }
            continue :blk 349;
        },
        345 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 351;
        },
        346 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800E18B)) return;
            continue :blk 246;
        },
        347 => {
            abi.fetches(3);
            continue :blk 246;
        },
        348 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 352;
        },
        349 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        350 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 354;
            }
            continue :blk 353;
        },
        351 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 355;
        },
        352 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 356;
        },
        353 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        354 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 358;
            }
            continue :blk 357;
        },
        355 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E301)) return;
            continue :blk 359;
        },
        356 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E38F)) return;
            continue :blk 360;
        },
        357 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        358 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 362;
            }
            continue :blk 361;
        },
        359 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        360 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        361 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        362 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E26B)) return;
            continue :blk 363;
        },
        363 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        else => unreachable,
    }
}

pub fn func_0800D4B2() callconv(.c) void {
    if (!abi.enter(0x0800D4B2)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(0x0800D678);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read32(0x0800D67C);
            rt.cpuAdd(&rt.r[4], rt.r[3], rt.r[7], true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[12] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D680);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(hw.func_0800E38E, 0x0800D5C5)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[7] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[10] = rt.r[0];
            rt.cpuSub(null, rt.r[1], 0x64, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800D67C);
            rt.cpuAdd(&rt.r[7], rt.r[1], rt.r[0], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[2], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800D680);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x65, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(hw.func_0800E38E, 0x0800D4E9)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800D770);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0800D774);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800D778);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 20;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(3);
            continue :blk 11;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 27;
        },
        20 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 28;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        22 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        23 => {
            abi.fetches(3);
            continue :blk 32;
        },
        24 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        25 => {
            abi.fetches(3);
            continue :blk 11;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 37;
        },
        28 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 38;
        },
        29 => {
            abi.fetches(3);
            continue :blk 32;
        },
        30 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 41;
        },
        32 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0800D9DC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0800D9E0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 42;
        },
        33 => {
            abi.fetches(3);
            continue :blk 32;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        35 => {
            abi.fetches(3);
            continue :blk 11;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        37 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[3], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 47;
        },
        38 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 48;
        },
        39 => {
            abi.fetches(3);
            continue :blk 32;
        },
        40 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        41 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 51;
        },
        42 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D9E4);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.r[9] = rt.r[7];
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        43 => {
            abi.fetches(3);
            continue :blk 32;
        },
        44 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        45 => {
            abi.fetches(3);
            continue :blk 11;
        },
        46 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[3], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 56;
        },
        47 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 57;
        },
        48 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 58;
        },
        49 => {
            abi.fetches(3);
            continue :blk 32;
        },
        50 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 60;
            }
            continue :blk 59;
        },
        51 => {
            abi.fetches(13);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 61;
        },
        52 => {
            abi.fetches(3);
            continue :blk 62;
        },
        53 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        54 => {
            abi.fetches(3);
            continue :blk 32;
        },
        55 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 66;
            }
            continue :blk 65;
        },
        56 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 67;
        },
        57 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 68;
        },
        58 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 69;
        },
        59 => {
            abi.fetches(3);
            continue :blk 32;
        },
        60 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x0800D770);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read32(0x0800D774);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[7], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D778);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 71;
            }
            continue :blk 70;
        },
        61 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 72;
        },
        62 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800DB54);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0800DB58);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800DB5C);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 74;
            }
            continue :blk 73;
        },
        63 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 76;
            }
            continue :blk 75;
        },
        64 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 62;
            }
            continue :blk 77;
        },
        65 => {
            abi.fetches(3);
            continue :blk 32;
        },
        66 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 79;
            }
            continue :blk 78;
        },
        67 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 80;
        },
        68 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 81;
        },
        69 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 82;
        },
        70 => {
            abi.fetches(3);
            continue :blk 32;
        },
        71 => {
            abi.fetches(3);
            continue :blk 83;
        },
        72 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 84;
        },
        73 => {
            abi.fetches(3);
            continue :blk 85;
        },
        74 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 87;
            }
            continue :blk 86;
        },
        75 => {
            abi.fetches(3);
            continue :blk 62;
        },
        76 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 89;
            }
            continue :blk 88;
        },
        77 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 62;
            }
            continue :blk 90;
        },
        78 => {
            abi.fetches(3);
            continue :blk 32;
        },
        79 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 92;
            }
            continue :blk 91;
        },
        80 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 93;
        },
        81 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 94;
        },
        82 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D59B)) return;
            continue :blk 2;
        },
        83 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 95;
        },
        84 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 96;
        },
        85 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800DD64);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0800DD68);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800DD6C);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 98;
            }
            continue :blk 97;
        },
        86 => {
            abi.fetches(3);
            continue :blk 99;
        },
        87 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 101;
            }
            continue :blk 100;
        },
        88 => {
            abi.fetches(3);
            continue :blk 62;
        },
        89 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 103;
            }
            continue :blk 102;
        },
        90 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 62;
            }
            continue :blk 104;
        },
        91 => {
            abi.fetches(3);
            continue :blk 32;
        },
        92 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 106;
            }
            continue :blk 105;
        },
        93 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 107;
        },
        94 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D707)) return;
            continue :blk 11;
        },
        95 => {
            abi.fetches(15);
            rt.r[7] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 108;
        },
        96 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x2, true);
            continue :blk 109;
        },
        97 => {
            abi.fetches(3);
            continue :blk 110;
        },
        98 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 112;
            }
            continue :blk 111;
        },
        99 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 85;
            }
            continue :blk 113;
        },
        100 => {
            abi.fetches(3);
            continue :blk 85;
        },
        101 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 115;
            }
            continue :blk 114;
        },
        102 => {
            abi.fetches(3);
            continue :blk 62;
        },
        103 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 117;
            }
            continue :blk 116;
        },
        104 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 62;
            }
            continue :blk 118;
        },
        105 => {
            abi.fetches(3);
            continue :blk 32;
        },
        106 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            continue :blk 109;
        },
        107 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D675)) return;
            continue :blk 119;
        },
        108 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[3], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 120;
        },
        109 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 121;
        },
        110 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800DE70);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.r[2] = abi.read32(0x0800DE74);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800DE78);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 123;
            }
            continue :blk 122;
        },
        111 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 125;
            }
            continue :blk 124;
        },
        112 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 110;
            }
            continue :blk 126;
        },
        113 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 85;
            }
            continue :blk 127;
        },
        114 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 129;
            }
            continue :blk 128;
        },
        115 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 131;
            }
            continue :blk 130;
        },
        116 => {
            abi.fetches(3);
            continue :blk 62;
        },
        117 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 133;
            }
            continue :blk 132;
        },
        118 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 62;
            }
            continue :blk 134;
        },
        119 => {
            abi.fetches(3);
            continue :blk 11;
        },
        120 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 135;
        },
        121 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D89B)) return;
            continue :blk 136;
        },
        122 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 138;
            }
            continue :blk 137;
        },
        123 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 140;
            }
            continue :blk 139;
        },
        124 => {
            abi.fetches(3);
            continue :blk 110;
        },
        125 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 142;
            }
            continue :blk 141;
        },
        126 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 110;
            }
            continue :blk 143;
        },
        127 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 85;
            }
            continue :blk 144;
        },
        128 => {
            abi.fetches(3);
            continue :blk 85;
        },
        129 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 146;
            }
            continue :blk 145;
        },
        130 => {
            abi.fetches(3);
            continue :blk 85;
        },
        131 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 148;
            }
            continue :blk 147;
        },
        132 => {
            abi.fetches(3);
            continue :blk 62;
        },
        133 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 62;
            }
            continue :blk 149;
        },
        134 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 62;
            }
            continue :blk 150;
        },
        135 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 151;
        },
        136 => {
            abi.fetches(3);
            continue :blk 32;
        },
        137 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 153;
            }
            continue :blk 152;
        },
        138 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 155;
            }
            continue :blk 154;
        },
        139 => {
            abi.fetches(3);
            continue :blk 156;
        },
        140 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 158;
            }
            continue :blk 157;
        },
        141 => {
            abi.fetches(3);
            continue :blk 110;
        },
        142 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 160;
            }
            continue :blk 159;
        },
        143 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 110;
            }
            continue :blk 161;
        },
        144 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 85;
            }
            continue :blk 162;
        },
        145 => {
            abi.fetches(3);
            continue :blk 85;
        },
        146 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 164;
            }
            continue :blk 163;
        },
        147 => {
            abi.fetches(3);
            continue :blk 85;
        },
        148 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 85;
            }
            continue :blk 165;
        },
        149 => {
            abi.fetches(15);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 62;
            }
            continue :blk 166;
        },
        150 => {
            abi.fetches(13);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 167;
        },
        151 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800D90F)) return;
            continue :blk 32;
        },
        152 => {
            abi.fetches(3);
            continue :blk 156;
        },
        153 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 169;
            }
            continue :blk 168;
        },
        154 => {
            abi.fetches(3);
            continue :blk 156;
        },
        155 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 171;
            }
            continue :blk 170;
        },
        156 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800E040);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0800E044);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[3], true);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[7], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800E048);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 173;
            }
            continue :blk 172;
        },
        157 => {
            abi.fetches(3);
            continue :blk 156;
        },
        158 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 175;
            }
            continue :blk 174;
        },
        159 => {
            abi.fetches(3);
            continue :blk 110;
        },
        160 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 177;
            }
            continue :blk 176;
        },
        161 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 110;
            }
            continue :blk 178;
        },
        162 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 85;
            }
            continue :blk 179;
        },
        163 => {
            abi.fetches(3);
            continue :blk 85;
        },
        164 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 181;
            }
            continue :blk 180;
        },
        165 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 85;
            }
            continue :blk 182;
        },
        166 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 62;
            }
            continue :blk 183;
        },
        167 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 62;
            }
            continue :blk 184;
        },
        168 => {
            abi.fetches(3);
            continue :blk 156;
        },
        169 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 186;
            }
            continue :blk 185;
        },
        170 => {
            abi.fetches(3);
            continue :blk 156;
        },
        171 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 156;
            }
            continue :blk 187;
        },
        172 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 189;
            }
            continue :blk 188;
        },
        173 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 191;
            }
            continue :blk 190;
        },
        174 => {
            abi.fetches(3);
            continue :blk 156;
        },
        175 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 193;
            }
            continue :blk 192;
        },
        176 => {
            abi.fetches(3);
            continue :blk 110;
        },
        177 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 195;
            }
            continue :blk 194;
        },
        178 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 110;
            }
            continue :blk 196;
        },
        179 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 85;
            }
            continue :blk 197;
        },
        180 => {
            abi.fetches(3);
            continue :blk 85;
        },
        181 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 199;
            }
            continue :blk 198;
        },
        182 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 85;
            }
            continue :blk 200;
        },
        183 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 62;
            }
            continue :blk 201;
        },
        184 => {
            abi.fetches(15);
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 62;
            }
            continue :blk 202;
        },
        185 => {
            abi.fetches(3);
            continue :blk 156;
        },
        186 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 204;
            }
            continue :blk 203;
        },
        187 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 156;
            }
            continue :blk 205;
        },
        188 => {
            abi.fetches(3);
            continue :blk 206;
        },
        189 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 206;
            }
            continue :blk 207;
        },
        190 => {
            abi.fetches(3);
            continue :blk 206;
        },
        191 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 209;
            }
            continue :blk 208;
        },
        192 => {
            abi.fetches(3);
            continue :blk 156;
        },
        193 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 211;
            }
            continue :blk 210;
        },
        194 => {
            abi.fetches(3);
            continue :blk 110;
        },
        195 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 213;
            }
            continue :blk 212;
        },
        196 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 110;
            }
            continue :blk 214;
        },
        197 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 85;
            }
            continue :blk 215;
        },
        198 => {
            abi.fetches(3);
            continue :blk 85;
        },
        199 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 217;
            }
            continue :blk 216;
        },
        200 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 85;
            }
            continue :blk 218;
        },
        201 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800D9D9)) return;
            continue :blk 219;
        },
        202 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 62;
            }
            continue :blk 220;
        },
        203 => {
            abi.fetches(3);
            continue :blk 156;
        },
        204 => {
            abi.fetches(12);
            rt.r[7] = abi.read32(0x0800DE74);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[7], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 221;
        },
        205 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 156;
            }
            continue :blk 222;
        },
        206 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800E1B8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[7] = abi.read32(0x0800E1BC);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800E1C0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 224;
            }
            continue :blk 223;
        },
        207 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 206;
            }
            continue :blk 225;
        },
        208 => {
            abi.fetches(3);
            continue :blk 206;
        },
        209 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 227;
            }
            continue :blk 226;
        },
        210 => {
            abi.fetches(3);
            continue :blk 156;
        },
        211 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 229;
            }
            continue :blk 228;
        },
        212 => {
            abi.fetches(3);
            continue :blk 110;
        },
        213 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 110;
            }
            continue :blk 230;
        },
        214 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 110;
            }
            continue :blk 231;
        },
        215 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 85;
            }
            continue :blk 232;
        },
        216 => {
            abi.fetches(3);
            continue :blk 85;
        },
        217 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 234;
            }
            continue :blk 233;
        },
        218 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 85;
            }
            continue :blk 235;
        },
        219 => {
            abi.fetches(3);
            continue :blk 62;
        },
        220 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 62;
            }
            continue :blk 236;
        },
        221 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 238;
            }
            continue :blk 237;
        },
        222 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 156;
            }
            continue :blk 239;
        },
        223 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 241;
            }
            continue :blk 240;
        },
        224 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 243;
            }
            continue :blk 242;
        },
        225 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 206;
            }
            continue :blk 244;
        },
        226 => {
            abi.fetches(3);
            continue :blk 206;
        },
        227 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 246;
            }
            continue :blk 245;
        },
        228 => {
            abi.fetches(3);
            continue :blk 156;
        },
        229 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 248;
            }
            continue :blk 247;
        },
        230 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 110;
            }
            continue :blk 249;
        },
        231 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 110;
            }
            continue :blk 250;
        },
        232 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DC8B)) return;
            continue :blk 85;
        },
        233 => {
            abi.fetches(3);
            continue :blk 85;
        },
        234 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 252;
            }
            continue :blk 251;
        },
        235 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            continue :blk 253;
        },
        236 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800DA89)) return;
            continue :blk 62;
        },
        237 => {
            abi.fetches(3);
            continue :blk 156;
        },
        238 => {
            abi.fetches(3);
            continue :blk 254;
        },
        239 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 156;
            }
            continue :blk 255;
        },
        240 => {
            abi.fetches(3);
            continue :blk 256;
        },
        241 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 258;
            }
            continue :blk 257;
        },
        242 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        243 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 260;
            }
            continue :blk 259;
        },
        244 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 261;
        },
        245 => {
            abi.fetches(3);
            continue :blk 206;
        },
        246 => {
            abi.fetches(16);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 262;
        },
        247 => {
            abi.fetches(3);
            continue :blk 156;
        },
        248 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            continue :blk 263;
        },
        249 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 110;
            }
            continue :blk 264;
        },
        250 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 110;
            }
            continue :blk 265;
        },
        251 => {
            abi.fetches(3);
            continue :blk 85;
        },
        252 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 253;
        },
        253 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 85;
            }
            continue :blk 266;
        },
        254 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 156;
            }
            continue :blk 267;
        },
        255 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 156;
            }
            continue :blk 268;
        },
        256 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 269;
        },
        257 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        258 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 271;
            }
            continue :blk 270;
        },
        259 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        260 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 273;
            }
            continue :blk 272;
        },
        261 => {
            abi.fetches(16);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 274;
        },
        262 => {
            abi.fetches(16);
            rt.r[7] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 275;
        },
        263 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 156;
            }
            continue :blk 276;
        },
        264 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 110;
            }
            continue :blk 277;
        },
        265 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DE0B)) return;
            continue :blk 110;
        },
        266 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DBF7)) return;
            continue :blk 278;
        },
        267 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 156;
            }
            continue :blk 279;
        },
        268 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 263;
        },
        269 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 280;
        },
        270 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        271 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 282;
            }
            continue :blk 281;
        },
        272 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        273 => {
            abi.fetches(14);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 283;
        },
        274 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 284;
        },
        275 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 285;
        },
        276 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DFA5)) return;
            continue :blk 286;
        },
        277 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DD61)) return;
            continue :blk 287;
        },
        278 => {
            abi.fetches(3);
            continue :blk 85;
        },
        279 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 156;
            }
            continue :blk 288;
        },
        280 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 289;
        },
        281 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        282 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 291;
            }
            continue :blk 290;
        },
        283 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 292;
        },
        284 => {
            abi.fetches(15);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 293;
        },
        285 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 294;
        },
        286 => {
            abi.fetches(3);
            continue :blk 156;
        },
        287 => {
            abi.fetches(3);
            continue :blk 110;
        },
        288 => {
            abi.fetches(16);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 156;
            }
            continue :blk 295;
        },
        289 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                hw.func_0800E38E(); return;
            }
            continue :blk 296;
        },
        290 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        291 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 298;
            }
            continue :blk 297;
        },
        292 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 299;
        },
        293 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 300;
        },
        294 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 301;
        },
        295 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 156;
            }
            continue :blk 302;
        },
        296 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 303;
        },
        297 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        298 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[2], rt.r[6], 0x2, true);
            continue :blk 304;
        },
        299 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 305;
        },
        300 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 206;
            }
            continue :blk 306;
        },
        301 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800E0EF)) return;
            continue :blk 307;
        },
        302 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E01B)) return;
            continue :blk 156;
        },
        303 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 308;
        },
        304 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 310;
            }
            continue :blk 309;
        },
        305 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 311;
        },
        306 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800E18B)) return;
            continue :blk 206;
        },
        307 => {
            abi.fetches(3);
            continue :blk 206;
        },
        308 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 312;
        },
        309 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        310 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 314;
            }
            continue :blk 313;
        },
        311 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 315;
        },
        312 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 316;
        },
        313 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        314 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 318;
            }
            continue :blk 317;
        },
        315 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E301)) return;
            continue :blk 319;
        },
        316 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E38F)) return;
            continue :blk 320;
        },
        317 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        318 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 322;
            }
            continue :blk 321;
        },
        319 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        320 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        321 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        322 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E26B)) return;
            continue :blk 323;
        },
        323 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        else => unreachable,
    }
}

pub fn func_0800D920() callconv(.c) void {
    if (!abi.enter(0x0800D920)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800D9E4);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            rt.r[9] = rt.r[7];
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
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
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800DB54);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0800DB58);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800DB5C);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(3);
            continue :blk 11;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(3);
            continue :blk 3;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 16;
        },
        11 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800DD64);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0800DD68);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800DD6C);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(3);
            continue :blk 19;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        14 => {
            abi.fetches(3);
            continue :blk 3;
        },
        15 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 24;
        },
        17 => {
            abi.fetches(3);
            continue :blk 25;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 28;
        },
        20 => {
            abi.fetches(3);
            continue :blk 11;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        22 => {
            abi.fetches(3);
            continue :blk 3;
        },
        23 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 33;
        },
        25 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800DE70);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.r[2] = abi.read32(0x0800DE74);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0800DE78);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 38;
        },
        28 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 39;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        30 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        31 => {
            abi.fetches(3);
            continue :blk 3;
        },
        32 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        33 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 46;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 50;
            }
            continue :blk 49;
        },
        36 => {
            abi.fetches(3);
            continue :blk 25;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        38 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 53;
        },
        39 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 54;
        },
        40 => {
            abi.fetches(3);
            continue :blk 11;
        },
        41 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        42 => {
            abi.fetches(3);
            continue :blk 11;
        },
        43 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 58;
            }
            continue :blk 57;
        },
        44 => {
            abi.fetches(3);
            continue :blk 3;
        },
        45 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 59;
        },
        46 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 60;
        },
        47 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 62;
            }
            continue :blk 61;
        },
        48 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        49 => {
            abi.fetches(3);
            continue :blk 65;
        },
        50 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        51 => {
            abi.fetches(3);
            continue :blk 25;
        },
        52 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 69;
            }
            continue :blk 68;
        },
        53 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 70;
        },
        54 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 71;
        },
        55 => {
            abi.fetches(3);
            continue :blk 11;
        },
        56 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 73;
            }
            continue :blk 72;
        },
        57 => {
            abi.fetches(3);
            continue :blk 11;
        },
        58 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 74;
        },
        59 => {
            abi.fetches(15);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 75;
        },
        60 => {
            abi.fetches(13);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 76;
        },
        61 => {
            abi.fetches(3);
            continue :blk 65;
        },
        62 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x24, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 78;
            }
            continue :blk 77;
        },
        63 => {
            abi.fetches(3);
            continue :blk 65;
        },
        64 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 80;
            }
            continue :blk 79;
        },
        65 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800E040);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0800E044);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[3], true);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[7], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800E048);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 82;
            }
            continue :blk 81;
        },
        66 => {
            abi.fetches(3);
            continue :blk 65;
        },
        67 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 84;
            }
            continue :blk 83;
        },
        68 => {
            abi.fetches(3);
            continue :blk 25;
        },
        69 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 86;
            }
            continue :blk 85;
        },
        70 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 25;
            }
            continue :blk 87;
        },
        71 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 88;
        },
        72 => {
            abi.fetches(3);
            continue :blk 11;
        },
        73 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 90;
            }
            continue :blk 89;
        },
        74 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 91;
        },
        75 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 92;
        },
        76 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 93;
        },
        77 => {
            abi.fetches(3);
            continue :blk 65;
        },
        78 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 95;
            }
            continue :blk 94;
        },
        79 => {
            abi.fetches(3);
            continue :blk 65;
        },
        80 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 65;
            }
            continue :blk 96;
        },
        81 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 98;
            }
            continue :blk 97;
        },
        82 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 100;
            }
            continue :blk 99;
        },
        83 => {
            abi.fetches(3);
            continue :blk 65;
        },
        84 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 102;
            }
            continue :blk 101;
        },
        85 => {
            abi.fetches(3);
            continue :blk 25;
        },
        86 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 104;
            }
            continue :blk 103;
        },
        87 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 105;
        },
        88 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 106;
        },
        89 => {
            abi.fetches(3);
            continue :blk 11;
        },
        90 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 108;
            }
            continue :blk 107;
        },
        91 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 109;
        },
        92 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 110;
        },
        93 => {
            abi.fetches(15);
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 111;
        },
        94 => {
            abi.fetches(3);
            continue :blk 65;
        },
        95 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 113;
            }
            continue :blk 112;
        },
        96 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 65;
            }
            continue :blk 114;
        },
        97 => {
            abi.fetches(3);
            continue :blk 115;
        },
        98 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 115;
            }
            continue :blk 116;
        },
        99 => {
            abi.fetches(3);
            continue :blk 115;
        },
        100 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 118;
            }
            continue :blk 117;
        },
        101 => {
            abi.fetches(3);
            continue :blk 65;
        },
        102 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 120;
            }
            continue :blk 119;
        },
        103 => {
            abi.fetches(3);
            continue :blk 25;
        },
        104 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 122;
            }
            continue :blk 121;
        },
        105 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 25;
            }
            continue :blk 123;
        },
        106 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 124;
        },
        107 => {
            abi.fetches(3);
            continue :blk 11;
        },
        108 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 126;
            }
            continue :blk 125;
        },
        109 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 127;
        },
        110 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800D9D9)) return;
            continue :blk 128;
        },
        111 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 129;
        },
        112 => {
            abi.fetches(3);
            continue :blk 65;
        },
        113 => {
            abi.fetches(12);
            rt.r[7] = abi.read32(0x0800DE74);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[7], true);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 130;
        },
        114 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 65;
            }
            continue :blk 131;
        },
        115 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800E1B8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[7] = abi.read32(0x0800E1BC);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800E1C0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 133;
            }
            continue :blk 132;
        },
        116 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 115;
            }
            continue :blk 134;
        },
        117 => {
            abi.fetches(3);
            continue :blk 115;
        },
        118 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 136;
            }
            continue :blk 135;
        },
        119 => {
            abi.fetches(3);
            continue :blk 65;
        },
        120 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 138;
            }
            continue :blk 137;
        },
        121 => {
            abi.fetches(3);
            continue :blk 25;
        },
        122 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 25;
            }
            continue :blk 139;
        },
        123 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 25;
            }
            continue :blk 140;
        },
        124 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 141;
        },
        125 => {
            abi.fetches(3);
            continue :blk 11;
        },
        126 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 143;
            }
            continue :blk 142;
        },
        127 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 144;
        },
        128 => {
            abi.fetches(3);
            continue :blk 3;
        },
        129 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 145;
        },
        130 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 147;
            }
            continue :blk 146;
        },
        131 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 65;
            }
            continue :blk 148;
        },
        132 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 150;
            }
            continue :blk 149;
        },
        133 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 152;
            }
            continue :blk 151;
        },
        134 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 115;
            }
            continue :blk 153;
        },
        135 => {
            abi.fetches(3);
            continue :blk 115;
        },
        136 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 155;
            }
            continue :blk 154;
        },
        137 => {
            abi.fetches(3);
            continue :blk 65;
        },
        138 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 157;
            }
            continue :blk 156;
        },
        139 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 25;
            }
            continue :blk 158;
        },
        140 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 25;
            }
            continue :blk 159;
        },
        141 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DC8B)) return;
            continue :blk 11;
        },
        142 => {
            abi.fetches(3);
            continue :blk 11;
        },
        143 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 161;
            }
            continue :blk 160;
        },
        144 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            continue :blk 162;
        },
        145 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800DA89)) return;
            continue :blk 3;
        },
        146 => {
            abi.fetches(3);
            continue :blk 65;
        },
        147 => {
            abi.fetches(3);
            continue :blk 163;
        },
        148 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 65;
            }
            continue :blk 164;
        },
        149 => {
            abi.fetches(3);
            continue :blk 165;
        },
        150 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 167;
            }
            continue :blk 166;
        },
        151 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        152 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 169;
            }
            continue :blk 168;
        },
        153 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 115;
            }
            continue :blk 170;
        },
        154 => {
            abi.fetches(3);
            continue :blk 115;
        },
        155 => {
            abi.fetches(16);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 115;
            }
            continue :blk 171;
        },
        156 => {
            abi.fetches(3);
            continue :blk 65;
        },
        157 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            continue :blk 172;
        },
        158 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 25;
            }
            continue :blk 173;
        },
        159 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 25;
            }
            continue :blk 174;
        },
        160 => {
            abi.fetches(3);
            continue :blk 11;
        },
        161 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 162;
        },
        162 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 175;
        },
        163 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 176;
        },
        164 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 65;
            }
            continue :blk 177;
        },
        165 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 178;
        },
        166 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        167 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 180;
            }
            continue :blk 179;
        },
        168 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        169 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 182;
            }
            continue :blk 181;
        },
        170 => {
            abi.fetches(16);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 115;
            }
            continue :blk 183;
        },
        171 => {
            abi.fetches(16);
            rt.r[7] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 115;
            }
            continue :blk 184;
        },
        172 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 65;
            }
            continue :blk 185;
        },
        173 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 25;
            }
            continue :blk 186;
        },
        174 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DE0B)) return;
            continue :blk 25;
        },
        175 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DBF7)) return;
            continue :blk 187;
        },
        176 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 65;
            }
            continue :blk 188;
        },
        177 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 172;
        },
        178 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 189;
        },
        179 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        180 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 191;
            }
            continue :blk 190;
        },
        181 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        182 => {
            abi.fetches(14);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 192;
        },
        183 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 115;
            }
            continue :blk 193;
        },
        184 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 115;
            }
            continue :blk 194;
        },
        185 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DFA5)) return;
            continue :blk 195;
        },
        186 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800DD61)) return;
            continue :blk 196;
        },
        187 => {
            abi.fetches(3);
            continue :blk 11;
        },
        188 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 65;
            }
            continue :blk 197;
        },
        189 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 198;
        },
        190 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        191 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 200;
            }
            continue :blk 199;
        },
        192 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 201;
        },
        193 => {
            abi.fetches(15);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 115;
            }
            continue :blk 202;
        },
        194 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 115;
            }
            continue :blk 203;
        },
        195 => {
            abi.fetches(3);
            continue :blk 65;
        },
        196 => {
            abi.fetches(3);
            continue :blk 25;
        },
        197 => {
            abi.fetches(16);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 65;
            }
            continue :blk 204;
        },
        198 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                hw.func_0800E38E(); return;
            }
            continue :blk 205;
        },
        199 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        200 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 207;
            }
            continue :blk 206;
        },
        201 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 208;
        },
        202 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 115;
            }
            continue :blk 209;
        },
        203 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 115;
            }
            continue :blk 210;
        },
        204 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 65;
            }
            continue :blk 211;
        },
        205 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 212;
        },
        206 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        207 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[2], rt.r[6], 0x2, true);
            continue :blk 213;
        },
        208 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 214;
        },
        209 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 115;
            }
            continue :blk 215;
        },
        210 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800E0EF)) return;
            continue :blk 216;
        },
        211 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E01B)) return;
            continue :blk 65;
        },
        212 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 217;
        },
        213 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 219;
            }
            continue :blk 218;
        },
        214 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 220;
        },
        215 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800E18B)) return;
            continue :blk 115;
        },
        216 => {
            abi.fetches(3);
            continue :blk 115;
        },
        217 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 221;
        },
        218 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        219 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 223;
            }
            continue :blk 222;
        },
        220 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 224;
        },
        221 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 225;
        },
        222 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        223 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 227;
            }
            continue :blk 226;
        },
        224 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E301)) return;
            continue :blk 228;
        },
        225 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E38F)) return;
            continue :blk 229;
        },
        226 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        227 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 231;
            }
            continue :blk 230;
        },
        228 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        229 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        230 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        231 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E26B)) return;
            continue :blk 232;
        },
        232 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        else => unreachable,
    }
}

pub fn func_0800DE60() callconv(.c) void {
    if (!abi.enter(0x0800DE60)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0800E040);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0800E044);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[3], true);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[7], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x0800E048);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(3);
            continue :blk 13;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0800E1B8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[7] = abi.read32(0x0800E1BC);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x0800E1C0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 20;
        },
        15 => {
            abi.fetches(3);
            continue :blk 13;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        17 => {
            abi.fetches(16);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 23;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x67, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        20 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 28;
        },
        21 => {
            abi.fetches(3);
            continue :blk 13;
        },
        22 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        23 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 31;
        },
        24 => {
            abi.fetches(3);
            continue :blk 32;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        26 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        28 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 37;
        },
        29 => {
            abi.fetches(3);
            continue :blk 13;
        },
        30 => {
            abi.fetches(16);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 38;
        },
        31 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E01B)) return;
            continue :blk 3;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 39;
        },
        33 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        35 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        37 => {
            abi.fetches(16);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 44;
        },
        38 => {
            abi.fetches(16);
            rt.r[7] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 45;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 46;
        },
        40 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        41 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        42 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        43 => {
            abi.fetches(14);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 49;
        },
        44 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 50;
        },
        45 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 51;
        },
        46 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 52;
        },
        47 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        48 => {
            abi.fetches(14);
            rt.r[4] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 54;
            }
            continue :blk 53;
        },
        49 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 55;
        },
        50 => {
            abi.fetches(15);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 56;
        },
        51 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 57;
        },
        52 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x27, true);
            if (!rt.CPU_Z) {
                hw.func_0800E38E(); return;
            }
            continue :blk 58;
        },
        53 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        54 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 60;
            }
            continue :blk 59;
        },
        55 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 61;
        },
        56 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 62;
        },
        57 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 63;
        },
        58 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 64;
        },
        59 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        60 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[2], rt.r[6], 0x2, true);
            continue :blk 65;
        },
        61 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 66;
        },
        62 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 67;
        },
        63 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800E0EF)) return;
            continue :blk 68;
        },
        64 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 69;
        },
        65 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 71;
            }
            continue :blk 70;
        },
        66 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 72;
        },
        67 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.r[1] = rt.r[10];
            if (!map.terrain.updateTileOverlayCall(0x0800E18B)) return;
            continue :blk 13;
        },
        68 => {
            abi.fetches(3);
            continue :blk 13;
        },
        69 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 73;
        },
        70 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        71 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 75;
            }
            continue :blk 74;
        },
        72 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 76;
        },
        73 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                hw.func_0800E38E(); return;
            }
            continue :blk 77;
        },
        74 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        75 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 79;
            }
            continue :blk 78;
        },
        76 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E301)) return;
            continue :blk 80;
        },
        77 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E38F)) return;
            continue :blk 81;
        },
        78 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        79 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x86, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 83;
            }
            continue :blk 82;
        },
        80 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        81 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        82 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        83 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!map.terrain.updateTileOverlayCall(0x0800E26B)) return;
            continue :blk 84;
        },
        84 => {
            abi.fetches(3);
            hw.func_0800E38E(); return;
        },
        else => unreachable,
    }
}

test "low_peel_19 exports are callable" {
    try std.testing.expect(@TypeOf(menu.func_080004BC) == fn () callconv(.c) void);
    try std.testing.expect(@TypeOf(math.func_0807FDFE) == fn () callconv(.c) void);
}
