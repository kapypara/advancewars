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
            rt.g_ret = 0; math.func_0807B44C();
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
            rt.g_ret = 0; math.func_0807B44C();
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
            rt.g_ret = 0; math.func_0807B44C();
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
            rt.g_ret = 0; state.legacy_wrap.func_0801A03C();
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
            rt.g_ret = 0; math.func_0807B44C();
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
            rt.g_ret = 0; math.func_0807B44C();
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
            rt.g_ret = 0; math.func_0807B44C();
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
