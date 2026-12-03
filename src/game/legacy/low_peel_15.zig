//! Low-ROM (< 0x08080000) block-peeled wave 15 (251..500 reachable lines, next 87).

const std = @import("std");
const ai = @import("../ai.zig");
const rt = @import("runtime");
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
const low_peel_18 = @import("low_peel_18.zig");
const low_peel_2 = @import("low_peel_2.zig");
const low_peel_3 = @import("low_peel_3.zig");
const low_peel_4 = @import("low_peel_4.zig");
const low_peel_5 = @import("low_peel_5.zig");
const low_peel_6 = @import("low_peel_6.zig");
const low_peel_8 = @import("low_peel_8.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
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

pub fn func_08048588() callconv(.c) void {
    if (!abi.enter(0x08048588)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x08048628);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x62, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(ui.legacy_wrap_1.func_080478EC, 0x080485AF)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x78, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x08048778);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = abi.read32(0x0804877C);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(0x08048780);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read32(0x08048798);
            rt.r[3] = abi.read32(0x0804879C);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!hw.drawDispatchCall(0x08048769)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x22, @truncate(rt.r[0]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(state.loop.animateTitleBannerTiles, 0x0804876D)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[4], rt.r[0] << 1);
            rt.r[0] = abi.read32(0x0804862C);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read32(0x08048630);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080485E1)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x24, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[5], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x25, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(null, rt.r[5], 0x24, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08048634);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08048615)) return;
            continue :blk 19;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x23, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 13;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuSub(null, rt.r[5], 0x25, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08048628);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x24);
            abi.setRegNz(&rt.r[4], 0x24);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x3);
            continue :blk 16;
        },
        21 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x24, @truncate(rt.r[0]));
            continue :blk 23;
        },
        22 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x22);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x22, @truncate(rt.r[0]));
            continue :blk 23;
        },
        23 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08048694);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x78, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        24 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x26, @truncate(rt.r[0]));
            continue :blk 25;
        },
        25 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 27;
        },
        27 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[4], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x65, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        28 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08048698);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read32(0x0804869C);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08048693)) return;
            continue :blk 31;
        },
        30 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080486C0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read32(0x080486C4);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080486AD)) return;
            continue :blk 32;
        },
        31 => {
            abi.fetches(3);
            continue :blk 32;
        },
        32 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080486C8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x28);
            abi.setRegNz(&rt.r[3], 0x28);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x28, @truncate(rt.r[0]));
            continue :blk 35;
        },
        34 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x26);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x26, @truncate(rt.r[0]));
            continue :blk 35;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x23, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x25, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(26);
            rt.r[1] = abi.read32(0x08048774);
            rt.r[0] = abi.read32(0x08048778);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[1] = abi.read32(0x0804877C);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x08048780);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read32(0x08048784);
            abi.setRegNz(&rt.r[4], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.r[2] = abi.read32(0x08048788);
            rt.r[3] = abi.read32(0x0804878C);
            if (!hw.drawDispatchCall(0x0804870F)) return;
            continue :blk 39;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 37;
        },
        39 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08048778);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x65, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x5, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        40 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            continue :blk 41;
        },
        41 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x0804877C);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x08048780);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read32(0x08048790);
            rt.r[3] = abi.read32(0x08048794);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!hw.drawDispatchCall(0x08048747)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_08049310() callconv(.c) void {
    if (!abi.enter(0x08049310)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[0] = abi.read32(0x08049344);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08049348);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(0x0804934C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x8);
            rt.r[9] = rt.r[0];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[3] = abi.read16(rt.r[2] +% 0x12);
            abi.setRegNz(&rt.r[4], 0x12);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x64);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[2] +% 0x12);
            abi.setRegNz(&rt.r[3], 0x12);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x63, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x3, true);
            continue :blk 6;
        },
        4 => {
            abi.fetches(19);
            rt.r[8] = rt.r[9];
            rt.r[0] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0xA);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[4], 0x12);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read32(0x080493D0);
            rt.r[7] = abi.read32(0x080493D4);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[3], 0xC);
            rt.r[2] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            if (!sprite_anim.updateSpriteAnimCall(0x08049385)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x5, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            abi.write16(rt.r[2] +% 0x12, @truncate(rt.r[0]));
            continue :blk 4;
        },
        7 => {
            abi.fetches(12);
            rt.r[0] = rt.r[8];
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[4] +% 0xE);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0xE, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xE);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x28);
            if (!math.divSigned32Call(0x08049399)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[4] +% 0xE, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.r[2] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuSub(&rt.r[0], 0, rt.r[2], true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[3]));
            if (!abi.call(proc.func_080137C0, 0x080493B5)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[0] = rt.r[8];
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read16(rt.r[3] +% 0x10);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[2] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(4);
            rt.r[4] = abi.read16(rt.r[6] +% 0x20);
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        18 => {
            abi.fetches(3);
            continue :blk 23;
        },
        19 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 24;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        21 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 27;
        },
        22 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x1, true);
            abi.write16(rt.r[3] +% 0x10, @truncate(rt.r[0]));
            continue :blk 23;
        },
        23 => {
            abi.fetches(11);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[3] +% 0x4);
            rt.r[1] = abi.read16(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(low_peel_8.func_080497B8, 0x080493FF)) return;
            continue :blk 30;
        },
        25 => {
            abi.fetches(3);
            continue :blk 23;
        },
        26 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 31;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[3] +% 0x4);
            rt.r[1] = abi.read16(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(low_peel_8.func_080497B8, 0x0804943B)) return;
            continue :blk 32;
        },
        28 => {
            abi.fetches(3);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[1]));
            continue :blk 29;
        },
        29 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x080494AC);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            if (!abi.call(sprite_anim.func_08013794, 0x0804948F)) return;
            continue :blk 33;
        },
        30 => {
            abi.fetches(4);
            rt.r[2] = rt.r[8];
            continue :blk 34;
        },
        31 => {
            abi.fetches(3);
            rt.r[4] = abi.read16(rt.r[6] +% 0x1E);
            continue :blk 17;
        },
        32 => {
            abi.fetches(3);
            rt.r[2] = rt.r[9];
            continue :blk 34;
        },
        33 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080494B0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x28, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        34 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            continue :blk 23;
        },
        35 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804949F)) return;
            continue :blk 36;
        },
        36 => {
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

pub fn func_0804A778() callconv(.c) void {
    if (!abi.enter(0x0804A778)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.r[0] = abi.read32(0x0804A7F4);
            if (!abi.call(state.legacy_wrap.func_08038260, 0x0804A783)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804A7F8);
            if (!abi.call(state.loop.setVBlankCallback, 0x0804A789)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804A7FC);
            if (!abi.call(proc.func_08010D00, 0x0804A78F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0804A800);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(proc.func_08011910, 0x0804A7A3)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(proc.func_0801193C, 0x0804A7A7)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011968, 0x0804A7AB)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x0804A7AF)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x0804A7B5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08046E24, 0x0804A7BF)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(low_peel_18.func_0804A4A0, 0x0804A7C5)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(low_peel_12.func_08049B9C, 0x0804A7C9)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0804A804);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(low_peel_12.func_080498C4, 0x0804A81D)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(18);
            rt.r[2] = abi.read32(0x0804A808);
            rt.r[0] = abi.read32(0x0804A80C);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(low_peel_12.func_080498C4, 0x0804A7F1)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!abi.call(ui.legacy_wrap_2.func_080402D4, 0x0804A825)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(3);
            continue :blk 14;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(co.func_0801BEE4, 0x0804A82B)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0xA8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804A835)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(0x0804A904);
            rt.r[1] = abi.read32(0x0804A908);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!dma.copyAutoAbiCall(0x0804A845)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0804A90C);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!dma.copyAutoAbiCall(0x0804A84F)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804A910);
            rt.r[1] = abi.read32(0x0804A914);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyAutoAbiCall(0x0804A859)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x0804A918);
            rt.r[1] = abi.read32(0x0804A91C);
            abi.setRegNz(&rt.r[0], 0x81);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x0804A86D)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0804A920);
            rt.r[0] = abi.read32(0x0804A924);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0xD);
            if (!hw.copyTileRectCall(0x0804A87D)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804A928);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804A887)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x0804A92C);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804A895)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804A8A1)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804A930);
            rt.r[1] = abi.read32(0x0804A934);
            if (!hw.syncDisplayRegCall(0x0804A8A9)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0804A938);
            abi.setRegNz(&rt.r[1], 0x94);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xE8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804A8C1)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804A8CD)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804A93C);
            rt.r[1] = abi.read32(0x0804A940);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x0804A8D7)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804A944);
            abi.setRegNz(&rt.r[1], 0x60);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804A8E1)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804A948);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0804A8E9)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804A8ED)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x0804A8F1)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011824, 0x0804A8F5)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08011834, 0x0804A8F9)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_1.func_0804A3BC, 0x0804A8FD)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804B554() callconv(.c) void {
    if (!abi.enter(0x0804B554)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[0] = abi.read32(0x0804B578);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x0804B57C);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x3D, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0804B69C);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x32);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[2], true);
            rt.r[12] = rt.r[5];
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[7] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3D, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(24);
            rt.r[5] = abi.read32(0x0804B6A0);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], 0x2A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[7], 0x2A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[7]));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(7);
            rt.r[3] = abi.read32(0x0804B6F0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.r[7] = abi.read16(rt.r[2] +% 0x2A);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3E, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        7 => {
            abi.fetches(3);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 8;
        },
        8 => {
            abi.fetches(24);
            rt.r[3] = abi.read32(0x0804B6A4);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[7], 0x2E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[7]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[7], 0x2E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[7]));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0804B6F4);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[2] +% 0x2E);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        11 => {
            abi.fetches(3);
            continue :blk 19;
        },
        12 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0804B5E8);
            rt.r[3] = abi.read32(0x0804B5EC);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        13 => {
            abi.fetches(3);
            continue :blk 22;
        },
        14 => {
            abi.fetches(3);
            continue :blk 19;
        },
        15 => {
            abi.fetches(3);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[5], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x3D, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        20 => {
            abi.fetches(3);
            continue :blk 28;
        },
        21 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        22 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804B708);
            if (!abi.call(hw.func_0800FBEC, 0x0804B6FF)) return;
            continue :blk 31;
        },
        23 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[1], 0x2C);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write16(rt.r[2] +% 0x2C, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x2A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x30);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write16(rt.r[2] +% 0x30, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x2E, @truncate(rt.r[0]));
            rt.r[5] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 24;
        },
        24 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x2A);
            rt.r[3] = abi.read16(rt.r[0] +% 0x2E);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 32;
        },
        25 => {
            abi.fetches(6);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 24;
        },
        26 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 27;
        },
        27 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804B728);
            if (!abi.call(hw.func_0800FBEC, 0x0804B723)) return;
            continue :blk 27;
        },
        29 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 30;
        },
        30 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x7, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 27;
        },
        32 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 28;
        },
        33 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 34;
        },
        34 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(3);
            continue :blk 28;
        },
        36 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0804B5F0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = abi.read32(0x0804B5F4);
            abi.write16(rt.r[0] +% 0x2C, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x2A, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x12);
            abi.write16(rt.r[0] +% 0x30, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x2E, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            if (!sound.playSfxCall(0x78, 0x0804B5E5)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(3);
            continue :blk 32;
        },
        else => unreachable,
    }
}


test "low_peel_15 exports are callable" {
    try std.testing.expect(@TypeOf(func_0804B554) == fn () callconv(.c) void);
}
