//! Low-ROM (< 0x08080000) block-peeled wave 14 (251..500 reachable lines, first 87).

const std = @import("std");
const rt = @import("runtime");
const ui = @import("../ui.zig");
const abi = @import("../abi.zig");
const crt = @import("../crt.zig");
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
            if (!abi.call(menu.func_08007C3C, 0x080081CB)) return;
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
            if (!abi.call(menu.func_08007C3C, 0x08008127)) return;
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
            if (!abi.call(menu.func_08007C3C, 0x08008155)) return;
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
            if (!abi.call(menu.func_08007C3C, 0x08008207)) return;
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
            if (!abi.call(menu.func_08007C3C, 0x08008249)) return;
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
            if (!abi.call(menu.func_08007C3C, 0x08008277)) return;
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
            if (!abi.call(menu.func_08007C3C, 0x08008195)) return;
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
            if (!abi.call(menu.func_08007C3C, 0x080082B3)) return;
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
            if (!abi.call(menu.func_080079D8, 0x08008381)) return;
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
            if (!abi.call(hw.func_0800F00C, 0x08008407)) return;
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
            if (!abi.call(menu.func_08007C3C, 0x0800853F)) return;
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
            if (!abi.call(menu.func_08007C3C, 0x080083FF)) return;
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
            if (!abi.call(menu.func_08007C3C, 0x08008445)) return;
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
            if (!abi.call(menu.func_08007C3C, 0x080084B1)) return;
            continue :blk 36;
        },
        61 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(hw.func_0800E75C, 0x08008547)) return;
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
            if (!abi.call(menu.func_08007C3C, 0x080083CD)) return;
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
            if (!abi.call(menu.func_08000DAC, 0x08009B9D)) return;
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
            if (!abi.call(menu.func_08000DAC, 0x08009BEF)) return;
            continue :blk 39;
        },
        37 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(menu.func_08007CC4, 0x08009C05)) return;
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
            if (!abi.call(hw.func_0800E75C, 0x08009C0D)) return;
            continue :blk 43;
        },
        41 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(menu.func_08007AA8, 0x08009BB3)) return;
            continue :blk 44;
        },
        42 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(menu.func_08007C3C, 0x08009BFD)) return;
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
            if (!abi.call(menu.func_0800124C, 0x08009C69)) return;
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
            if (!abi.call(menu.func_0800124C, 0x08009D65)) return;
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
            if (!abi.call(menu.func_0800124C, 0x08009CE7)) return;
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
            if (!abi.call(menu.func_0800124C, 0x08009DE7)) return;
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
            if (!abi.call(menu.func_08007C90, 0x0800A12F)) return;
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
            if (!abi.call(menu.func_08007C90, 0x0800A177)) return;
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
            if (!abi.call(menu.func_08007C90, 0x0800A1BB)) return;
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
            if (!abi.call(menu.func_08007C90, 0x0800A203)) return;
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
            if (!abi.call(menu.func_08000DAC, 0x0800AB69)) return;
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
            if (!abi.call(menu.func_08000DAC, 0x0800ABBD)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(menu.func_08000DAC, 0x0800AB77)) return;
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
            if (!abi.call(menu.func_08000DAC, 0x0800AC45)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(menu.func_08000DAC, 0x0800AB87)) return;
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
            if (!abi.call(menu.func_08000DAC, 0x0800AC53)) return;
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
            if (!abi.call(menu.func_08000DAC, 0x0800ABE3)) return;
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
            if (!abi.call(menu.func_08000DAC, 0x0800AC79)) return;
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
            if (!abi.call(menu.func_08000DAC, 0x0800AB9F)) return;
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
            if (!abi.call(menu.func_08000DAC, 0x0800ABF3)) return;
            continue :blk 36;
        },
        29 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(menu.func_08000DAC, 0x0800AC27)) return;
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
            if (!abi.call(menu.func_08000DAC, 0x0800ACCF)) return;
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
            if (!abi.call(menu.func_08000DAC, 0x0800AC91)) return;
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
            if (!abi.call(menu.func_08000DAC, 0x0800AC01)) return;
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
            if (!abi.call(menu.func_08000DAC, 0x0800ACE7)) return;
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
            if (!abi.call(hw.func_0800E75C, 0x0800BAD1)) return;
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
            if (!abi.call(menu.func_08007B08, 0x0800BDD5)) return;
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
            if (!abi.call(menu.func_08007C3C, 0x0800BEB1)) return;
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
            if (!abi.call(hw.func_0800EF54, 0x0800BECD)) return;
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
            if (!abi.call(menu.func_08000EE4, 0x0800BFA5)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(menu.func_08007C3C, 0x0800BF77)) return;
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
            if (!abi.call(menu.func_08007C3C, 0x0800BFED)) return;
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
            if (!abi.call(menu.func_08007CC4, 0x0800C01D)) return;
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
            if (!abi.call(hw.func_0800E75C, 0x0800C02D)) return;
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

test "low_peel_14 exports are callable" {
    try std.testing.expect(@TypeOf(menu.func_08000340) == fn () callconv(.c) void);
}
