//! Low-ROM (< 0x08080000) block-peeled wave 15 (251..500 reachable lines, next 87).

const std = @import("std");
const ai = @import("../ai.zig");
const rt = @import("runtime");
const ai_actions = @import("../ai_actions.zig");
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

pub fn func_08036588() callconv(.c) void {
    if (!abi.enter(0x08036588)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[6], rt.r[3] >> 16);
            if (!abi.call(low_peel_8.func_080368D8, 0x080365AD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuSub(&rt.r[7], 0, rt.r[7], true);
            rt.cpuSub(null, rt.r[4], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(turn.missions.getAnimDescriptorScriptPtr, 0x080365C3)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.r[13] +%= 0x10;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x080365E8);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(low_peel_10.func_080133C0, 0x080365D3)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 2;
        },
        7 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08036628);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x18, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 5);
            rt.r[2] = abi.read32(0x0803662C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(turn.legacy_wrap.func_08036428, 0x08036609)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[7] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[7] +% 0x8, @truncate(rt.r[1]));
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 4);
            abi.write16(rt.r[7] +% 0x14, @truncate(rt.r[0]));
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[2] << 4);
            abi.write16(rt.r[7] +% 0x16, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            abi.write8(rt.r[7] +% 0xB, @truncate(rt.r[1]));
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[7] +% 0xB, @truncate(rt.r[0]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[7] +% 0xE, @truncate(rt.r[0]));
            abi.write8(rt.r[7] +% 0xC, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[7] +% 0x9);
            if (!abi.call(turn.missions.getAnimDescriptorHalfword, 0x08036643)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(22);
            abi.write16(rt.r[7] +% 0x10, @truncate(rt.r[0]));
            abi.write8(rt.r[7] +% 0x9, @truncate(rt.r[6]));
            abi.write8(rt.r[7] +% 0xA, @truncate(rt.r[5]));
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0xC);
            abi.write8(rt.r[7] +% 0x12, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[7] +% 0x18, @truncate(rt.r[0]));
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[1], 0xB);
            rt.r[1] = rt.sext8(abi.read8(rt.r[7] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[0] = rt.r[8];
            if (!abi.call(low_peel_3.func_080136A4, 0x0803666B)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08036704);
            rt.r[0] = rt.r[8];
            if (!abi.call(sprite_anim.func_080138CC, 0x08036673)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[1] = rt.r[8];
            if (!abi.call(sprite_anim.func_080135C8, 0x0803667B)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(20);
            rt.r[5] = abi.read32(rt.r[13] +% 0x4);
            rt.r[6] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], 0x12);
            rt.r[1] = rt.sext8(abi.read8(rt.r[7] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x08036708);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read32(0x0803670C);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[4] = abi.read32(0x08036710);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[6]);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[0]);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            if (!abi.call(turn.missions.getUnitAnimSlotFlag, 0x0803669F)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.r[1] = abi.read32(0x08036714);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(sprite_anim.func_08013598, 0x080366BB)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(0x08036718);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read8(rt.r[7] +% 0xA);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x0803671C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 28);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080366E1)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            if (!abi.call(ui.menus.updateUnitAnimSlotVisibility, 0x080366E7)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(turn.legacy_wrap.func_08035A90, 0x080366ED)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[7] +% 0x1C);
            if (!dma.copyVramCheckedCall(0x080366F3)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(3);
            rt.r[0] = rt.r[8];
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn func_08037DCC() callconv(.c) void {
    if (!abi.enter(0x08037DCC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(campaign.func_0803F048, 0x08037DD5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(campaign.func_0803F048, 0x08037DDF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[0] = abi.read32(0x08037DF4);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3F, true);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x5);
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!abi.call(campaign.func_0803F048, 0x08037E07)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0xF);
            if (!abi.call(campaign.func_0803F048, 0x08037E11)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0x10);
            if (!abi.call(campaign.func_0803F048, 0x08037E1B)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0x11);
            if (!abi.call(campaign.func_0803F048, 0x08037E25)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x08037E58);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x40, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            abi.setRegNz(&rt.r[3], 0x3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(campaign.func_0803F048, 0x08037E63)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08037E78);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x40, true);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 20;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x6);
            if (!abi.call(campaign.func_0803F048, 0x08037E83)) return;
            continue :blk 21;
        },
        19 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[0], 0x12);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(low_peel_4.func_0803EF74, 0x08037E57)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0x7);
            if (!abi.call(campaign.func_0803F048, 0x08037E8D)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(3);
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        24 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0x8);
            if (!abi.call(campaign.func_0803F048, 0x08037E97)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0x9);
            if (!abi.call(campaign.func_0803F048, 0x08037EA1)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 27;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 28;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 30;
        },
        30 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08037ECC);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x40, true);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 20;
        },
        else => unreachable,
    }
}

pub fn func_080392A4() callconv(.c) void {
    if (!abi.enter(0x080392A4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x18;
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read32(0x08039344);
            rt.r[1] = rt.r[8];
            abi.write8(rt.r[2] +% 0x3, @truncate(rt.r[1]));
            abi.write8(rt.r[2] +% 0x2, @truncate(rt.r[1]));
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08039348);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x2);
            abi.write32(rt.r[13] +% 0x14, rt.r[3]);
            rt.cpuSub(null, rt.r[6], 0x20, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[7] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x20, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x20);
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 1);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[12] = rt.r[3];
            rt.r[7] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[12], rt.r[7], true);
            if (!rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            continue :blk 11;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuSub(null, rt.r[4], rt.r[6], true);
            if (rt.CPU_C) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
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
        12 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x08039348);
            rt.r[5] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read32(0x08039344);
            rt.r[2] = abi.read32(0x0803934C);
            rt.r[10] = rt.r[2];
            rt.r[7] = abi.read32(0x08039350);
            abi.write32(rt.r[13] +% 0x8, rt.r[7]);
            rt.r[0] = abi.read32(0x08039354);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.r[1] = abi.read32(0x08039358);
            abi.write32(rt.r[13] +% 0x10, rt.r[1]);
            abi.setRegNz(&rt.r[2], 0x1F);
            rt.r[9] = rt.r[2];
            continue :blk 14;
        },
        13 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x08039428);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[8] +%= rt.r[0];
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[12] = rt.r[0];
            rt.r[3] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(null, rt.r[12], rt.r[3], true);
            if (rt.CPU_C) {
                continue :blk 11;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            rt.r[7] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[7], true);
            if (rt.CPU_C) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(3);
            continue :blk 10;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[5] +% 0x2);
            rt.cpuSub(null, rt.r[12], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            continue :blk 19;
        },
        18 => {
            abi.fetches(17);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(28);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[7] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[7] << 1);
            rt.r[7] = abi.read32(0x08039424);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x4);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x8);
            abi.write16(rt.r[1] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0xC);
            abi.write16(rt.r[1] +% 0xC, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], rt.r[6], true);
            if (!rt.CPU_C) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[3] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            continue :blk 24;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(15);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[1] = abi.read32(0x08039420);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[7], true);
            continue :blk 19;
        },
        25 => {
            abi.fetches(3);
            continue :blk 24;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 24;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 29;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[3] +% 0x3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[3] +% 0x3, @truncate(rt.r[0]));
            continue :blk 24;
        },
        29 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[3] +% 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[3] +% 0x1, @truncate(rt.r[0]));
            continue :blk 24;
        },
        else => unreachable,
    }
}

pub fn func_08039A68() callconv(.c) void {
    if (!abi.enter(0x08039A68)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.records.isArmyAlive, 0x08039A83)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08039AF0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.actions.awardArmyParDaysBonus, 0x08039A93)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(turn.cycle.computeAllArmyScores, 0x08039A9D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[5] = abi.read32(0x08039AF0);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08039AF4);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x83, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(state.setLinkStateToPhase5, 0x08039ADB)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(unit.records.isArmyAlive, 0x08039AB7)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08039AF0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(3);
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x85, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[5] +% 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x9A, true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x08039AF8);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            if (!abi.call(low_peel_10.func_080169E4, 0x08039AD7)) return;
            continue :blk 8;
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
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            if (!abi.call(unit.records.isArmyAlive, 0x08039B05)) return;
            continue :blk 20;
        },
        18 => {
            abi.fetches(3);
            continue :blk 15;
        },
        19 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[9] = rt.r[2];
            rt.r[10] = rt.r[2];
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.r[0] = abi.read32(0x08039B74);
            rt.r[12] = rt.r[0];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            continue :blk 21;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(3);
            continue :blk 26;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(state.func_08039A34, 0x08039B13)) return;
            continue :blk 27;
        },
        24 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 30;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(state.func_08039A54, 0x08039C23)) return;
            continue :blk 31;
        },
        27 => {
            abi.fetches(3);
            continue :blk 15;
        },
        28 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x1);
            continue :blk 32;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        30 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 33;
        },
        31 => {
            abi.fetches(3);
            continue :blk 15;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        33 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x1);
            abi.setRegNz(&rt.r[6], 0x80);
            abi.setRegNz(&rt.r[6], rt.r[6] << 17);
            continue :blk 36;
        },
        34 => {
            abi.fetches(11);
            rt.r[0] = rt.r[12];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 37;
        },
        35 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 29;
        },
        36 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08039BAC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 40;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        39 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[7], rt.r[6] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(unit.records.isArmyAlive, 0x08039BBF)) return;
            continue :blk 43;
        },
        40 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 44;
        },
        41 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        42 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        43 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 49;
        },
        44 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x1);
            continue :blk 29;
        },
        45 => {
            abi.fetches(3);
            continue :blk 50;
        },
        46 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 17);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 51;
        },
        47 => {
            abi.fetches(3);
            continue :blk 50;
        },
        48 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], rt.r[6] >> 24);
            rt.r[8] = rt.r[2];
            rt.r[0] = rt.r[8];
            if (!abi.call(unit.records.isArmyAlive, 0x08039BD3)) return;
            continue :blk 52;
        },
        49 => {
            abi.fetches(4);
            rt.r[10] = rt.r[7];
            continue :blk 46;
        },
        50 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.r[6] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.records.isArmyAlive, 0x08039BE5)) return;
            continue :blk 53;
        },
        51 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08039C14);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        52 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 56;
        },
        53 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 57;
        },
        54 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        55 => {
            abi.fetches(5);
            rt.r[2] = rt.r[8];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 61;
            }
            continue :blk 60;
        },
        56 => {
            abi.fetches(4);
            rt.r[9] = rt.r[8];
            continue :blk 46;
        },
        57 => {
            abi.fetches(3);
            rt.r[9] = rt.r[4];
            continue :blk 46;
        },
        58 => {
            abi.fetches(5);
            rt.r[0] = rt.r[9];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 62;
        },
        59 => {
            abi.fetches(5);
            rt.r[2] = rt.r[10];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 26;
        },
        60 => {
            abi.fetches(5);
            rt.r[0] = rt.r[10];
            if (!abi.call(state.func_08039A34, 0x08039C31)) return;
            continue :blk 63;
        },
        61 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 64;
        },
        62 => {
            abi.fetches(4);
            if (!abi.call(state.func_08039A34, 0x08039C11)) return;
            continue :blk 66;
        },
        63 => {
            abi.fetches(3);
            continue :blk 15;
        },
        64 => {
            abi.fetches(5);
            rt.r[0] = rt.r[9];
            if (!abi.call(state.func_08039A34, 0x08039C3D)) return;
            continue :blk 67;
        },
        65 => {
            abi.fetches(5);
            rt.r[0] = rt.r[10];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 69;
            }
            continue :blk 68;
        },
        66 => {
            abi.fetches(3);
            continue :blk 15;
        },
        67 => {
            abi.fetches(3);
            continue :blk 15;
        },
        68 => {
            abi.fetches(4);
            if (!abi.call(state.func_08039A34, 0x08039C49)) return;
            continue :blk 70;
        },
        69 => {
            abi.fetches(4);
            if (!abi.call(state.func_08039A54, 0x08039C4F)) return;
            continue :blk 15;
        },
        70 => {
            abi.fetches(3);
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn func_08039D44() callconv(.c) void {
    if (!abi.enter(0x08039D44)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[0] = abi.read32(0x08039D70);
            if (!abi.call(low_peel_2.func_0803826C, 0x08039D53)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08039D74);
            if (!abi.call(state.func_08038260, 0x08039D59)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(clusters_low_2.func_0800FC58, 0x08039D5D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(low_peel_11.func_08039CC4, 0x08039D61)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = abi.read32(0x08039DB4);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x4, true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08039D78);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 8;
        },
        7 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[0] = abi.read32(0x08039DB4);
            rt.r[8] = rt.r[0];
            rt.r[7] = abi.read32(0x08039DB8);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[1] +%= rt.r[8];
            rt.r[9] = rt.r[1];
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[6] = abi.read32(0x08039E64);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08039E60);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08039E60);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9A, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!bios.divSwiCall(0x08039E23)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08039E98);
            abi.write16(rt.r[0] +% 0xA, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x08039E9C);
            continue :blk 18;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            continue :blk 10;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.records.isArmyAlive, 0x08039E01)) return;
            continue :blk 19;
        },
        17 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9A, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(turn.cycle.scoreToRankGrade, 0x08039E33)) return;
            continue :blk 20;
        },
        18 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x10);
            abi.write16(rt.r[1] +% 0xC, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], 0x14);
            if (!bios.divSwiCall(0x08039E87)) return;
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 23;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        21 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x5F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 28;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 29;
            }
            continue :blk 11;
        },
        24 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x3, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x08039E68);
            rt.r[6] = abi.read8(rt.r[6] +% 0x1);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], 0x14);
            if (!bios.divSwiCall(0x08039E95)) return;
            continue :blk 32;
        },
        27 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x60);
            continue :blk 33;
        },
        28 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[9];
            continue :blk 34;
        },
        29 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            continue :blk 34;
        },
        30 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 35;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08039E6C);
            abi.write16(rt.r[0] +% 0xA, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            continue :blk 18;
        },
        32 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 33;
        },
        33 => {
            abi.fetches(6);
            abi.write8(rt.r[6] +% 0x9, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(low_peel_3.func_08016950, 0x08039EAB)) return;
            continue :blk 36;
        },
        34 => {
            abi.fetches(3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 15;
        },
        35 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[5] << 17);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 31;
        },
        36 => {
            abi.fetches(8);
            rt.r[5] = abi.read32(0x08039EC8);
            rt.r[4] = abi.read32(0x08039ECC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], 0x14);
            if (!bios.divSwiCall(0x08039EB7)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x5F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], 0x14);
            if (!bios.divSwiCall(0x08039EC5)) return;
            continue :blk 40;
        },
        39 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x60);
            continue :blk 41;
        },
        40 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 41;
        },
        41 => {
            abi.fetches(3);
            abi.write8(rt.r[5] +% 0x8, @truncate(rt.r[0]));
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn func_0803A4DC() callconv(.c) void {
    if (!abi.enter(0x0803A4DC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0803A4F8);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.write32(rt.r[4] +% 0x8, rt.r[5]);
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0803A510);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write32(rt.r[4] +% 0x8, rt.r[5]);
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x40);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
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
            abi.fetches(7);
            rt.r[2] = abi.read16(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[7], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[7]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 7;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1E);
            rt.r[6] = abi.read16(rt.r[4] +% 0x20);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803A614);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[4] +% 0x20);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 7;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 11;
        },
        15 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            if (!abi.call(low_peel_4.func_0803A318, 0x0803A57F)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803A614);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 11;
        },
        18 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[3] = abi.read32(0x0803A618);
            abi.setRegNz(&rt.r[7], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[7]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            if (!abi.call(low_peel_4.func_0803A318, 0x0803A5C1)) return;
            continue :blk 23;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        21 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x14, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(low_peel_4.func_0803A354, 0x0803A5AD)) return;
            continue :blk 16;
        },
        23 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[3] = abi.read32(0x0803A618);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_11.func_0803A38C, 0x0803A5F9)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(12);
            rt.r[4] = abi.read16(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[1], rt.r[4] << 20);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 13);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(ui.legacy_wrap_2.func_08020CDC, 0x0803A60D)) return;
            continue :blk 5;
        },
        26 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x14, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            if (!abi.call(low_peel_4.func_0803A354, 0x0803A5EF)) return;
            continue :blk 20;
        },
        else => unreachable,
    }
}

pub fn func_0803AC5C() callconv(.c) void {
    if (!abi.enter(0x0803AC5C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = abi.read32(0x0803ACD8);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0803AC6B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0803ACDC);
            rt.r[1] = abi.read32(0x0803ACE0);
            abi.setRegNz(&rt.r[2], 0xA0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.enqueueOrCopyAbiCall(0x0803AC77)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(43);
            rt.r[0] = abi.read32(0x0803ACE4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[2] << 25);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 25);
            rt.r[2] = abi.read32(0x0803ACE8);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0xC);
            rt.r[6] = abi.read32(0x0803ACEC);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[0] = abi.read32(0x0803ACF0);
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
            rt.r[1] = abi.read32(0x0803ACF4);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x0803ACF8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 5;
        },
        5 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x0803AD2C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0803AD30);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x41, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 8;
        },
        7 => {
            abi.fetches(41);
            rt.r[0] = abi.read32(0x0803AD90);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0803AD94);
            rt.r[0] = abi.read32(0x0803AD98);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[2], true);
            rt.r[6] = abi.read32(0x0803AD9C);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[0] = abi.read32(0x0803ADA0);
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
            rt.r[1] = abi.read32(0x0803ADA4);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x0803ADA8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(low_peel_11.func_0803A6C8, 0x0803ADCD)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 12;
        },
        11 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0803AE00);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            if (!abi.call(low_peel_11.func_0803A828, 0x0803ADDF)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read8(rt.r[4] +% 0xC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x41, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 8;
        },
        13 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0803AE04);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x41, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x0803AE08);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(low_peel_2.func_0803A6B8, 0x0803ADF5)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(func_0803AE0C, 0x0803ADF9)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0803AE0C() callconv(.c) void {
    if (!abi.enter(0x0803AE0C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[1] = abi.read32(0x0803AE78);
            rt.r[4] = abi.read32(0x0803AE7C);
            rt.r[3] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(0x0803AE80);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(low_peel_2.func_0803A6B8, 0x0803AE3F)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(&rt.r[5], 0, rt.r[5], true);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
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
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[1] = rt.sext8(abi.read8(rt.r[4] +% rt.r[1]));
            if (!abi.call(low_peel_8.func_0803A948, 0x0803AE59)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 17);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(low_peel_11.func_0803A6C8, 0x0803AE71)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(36);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[12] = rt.r[0];
            rt.r[5] = abi.read32(0x0803AEDC);
            rt.r[3] = abi.read32(0x0803AEE0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[0] << 2);
            rt.r[0] = abi.read32(0x0803AEE4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 6);
            rt.r[0] = abi.read32(0x0803AEE8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0803AE84);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            continue :blk 14;
        },
        12 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            continue :blk 15;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[7], 0x92);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[7], true);
            continue :blk 15;
        },
        14 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x41, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        15 => {
            abi.fetches(43);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0803AF68);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0803AF6C);
            rt.r[0] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0803AF70);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[6] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[7] = abi.read32(0x0803AF74);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.r[4] = abi.read32(0x0803AF78);
            rt.r[0] = abi.read32(0x0803AF7C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[2], true);
            rt.r[4] = abi.read32(0x0803AF80);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[12], rt.r[5], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[6], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 20;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        21 => {
            abi.fetches(3);
            continue :blk 23;
        },
        22 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2B, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[7] = abi.read16(rt.r[3] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2B, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[2] = rt.sext8(abi.read8(rt.r[0] +% rt.r[2]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x2);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(low_peel_11.func_0803A6C8, 0x0803B041)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0803B074);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0803B078);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x0803B04D)) return;
            continue :blk 29;
        },
        26 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[1] = rt.sext8(abi.read8(rt.r[3] +% rt.r[1]));
            if (!abi.call(low_peel_11.func_0803A828, 0x0803AFF7)) return;
            continue :blk 30;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        28 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 32;
        },
        29 => {
            abi.fetches(4);
            if (!abi.call(state.func_0803AB5C, 0x0803B051)) return;
            continue :blk 33;
        },
        30 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x0803B018);
            rt.r[0] = abi.read32(0x0803B01C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 14;
        },
        31 => {
            abi.fetches(3);
            continue :blk 17;
        },
        32 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 26;
        },
        33 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x0803B07C);
            rt.r[1] = abi.read32(0x0803B080);
            rt.r[4] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(state.func_0803ABB8, 0x0803B071)) return;
            continue :blk 36;
        },
        35 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803B0B4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(pathfinding.reconstructShortestPath, 0x0803B08F)) return;
            continue :blk 37;
        },
        36 => {
            abi.fetches(3);
            continue :blk 38;
        },
        37 => {
            abi.fetches(4);
            if (!abi.call(low_peel_11.func_0803A9B8, 0x0803B093)) return;
            continue :blk 39;
        },
        38 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0803B0B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x0803B0BC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x0803B0AD)) return;
            continue :blk 7;
        },
        39 => {
            abi.fetches(4);
            if (!abi.call(low_peel_11.func_0803ABE0, 0x0803B097)) return;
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
            if (!abi.call(state.func_0803ABB8, 0x0803B0A1)) return;
            continue :blk 38;
        },
        else => unreachable,
    }
}

pub fn func_0803B75C() callconv(.c) void {
    if (!abi.enter(0x0803B75C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(34);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read16(rt.r[5] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read32(0x0803B800);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            rt.r[7] = abi.read32(0x0803B804);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0803B808);
            rt.r[6] = rt.r[8];
            abi.setRegNz(&rt.r[6], rt.r[6] *% rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0803B80C);
            if (!dma.copyVramCheckedCall(0x0803B79D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(co.func_0801BEE4, 0x0803B7AD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0803B7B7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803B810);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!proc.spawnProcCall(0x0803B7BF)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            abi.write32(rt.r[5] +% 0x18, rt.r[0]);
            rt.r[4] = abi.read32(0x0803B814);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(co.func_0801BE04, 0x0803B7CD)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 22);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(low_peel_11.func_0803B690, 0x0803B7D9)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0803B818);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0803B7E5)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803B81C);
            rt.r[0] = abi.read32(0x0803B820);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 10;
        },
        9 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803B8D8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0803B860);
            rt.r[1] = abi.read32(0x0803B864);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 28);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 30);
            abi.setRegNz(&rt.r[1], rt.r[1] << 14);
            rt.r[2] = abi.read32(0x0803B868);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.enqueueOrCopyAbiCall(0x0803B84D)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0803B8DC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            continue :blk 19;
        },
        16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 19;
        },
        17 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0803B86C);
            rt.r[1] = abi.read32(0x0803B870);
            rt.r[2] = abi.read32(0x0803B874);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x0803B85D)) return;
            continue :blk 20;
        },
        18 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0803B8C0);
            rt.r[1] = abi.read32(0x0803B8C4);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 28);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 30);
            abi.setRegNz(&rt.r[1], rt.r[1] << 14);
            rt.r[3] = abi.read32(0x0803B8C8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.enqueueOrCopyAbiCall(0x0803B895)) return;
            continue :blk 21;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(co.func_0801BE04, 0x0803B8E7)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            continue :blk 12;
        },
        21 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0803B8CC);
            rt.r[1] = abi.read32(0x0803B8D0);
            rt.r[2] = abi.read32(0x0803B8D4);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x0803B8A5)) return;
            continue :blk 12;
        },
        22 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 19);
            rt.r[1] = abi.read32(0x0803B92C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0803B8F9)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0803B8FD)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803B930);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0803B905)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[3] = abi.read32(0x0803B934);
            rt.r[0] = abi.read32(0x0803B938);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0803B93C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 28;
        },
        27 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 28;
        },
        28 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x18);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x0803B970);
            continue :blk 33;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        33 => {
            abi.fetches(5);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x20, @truncate(rt.r[1]));
            continue :blk 38;
        },
        34 => {
            abi.fetches(3);
            continue :blk 38;
        },
        35 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x18);
            continue :blk 33;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        37 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x18);
            continue :blk 41;
        },
        38 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_080220F8, 0x0803B989)) return;
            continue :blk 42;
        },
        39 => {
            abi.fetches(3);
            continue :blk 38;
        },
        40 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0803B9CC);
            continue :blk 41;
        },
        41 => {
            abi.fetches(3);
            abi.write16(rt.r[2] +% 0x20, @truncate(rt.r[0]));
            continue :blk 38;
        },
        42 => {
            abi.fetches(30);
            rt.r[2] = abi.read32(0x0803B9D0);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[3] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0803B9D4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0803B9D8);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xD0);
            if (!abi.call(low_peel_8.func_0803D8C8, 0x0803B9C1)) return;
            continue :blk 43;
        },
        43 => {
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

pub fn func_0803BFF4() callconv(.c) void {
    if (!abi.enter(0x0803BFF4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[5] = abi.read32(0x0803C0B0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[6] = abi.read32(rt.r[1] +% 0x4);
            rt.r[4] = abi.read32(0x0803C0B4);
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[0] << 21);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 28);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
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
            abi.setRegNz(&rt.r[3], 0xFC);
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 28);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C035)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(11);
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0xFC);
            continue :blk 8;
        },
        8 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[2] = abi.read8(rt.r[2] +% 0xD);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C061)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3B, true);
            rt.r[2] = abi.read32(0x0803C0B8);
            rt.r[3] = abi.read32(0x0803C0BC);
            abi.setRegNz(&rt.r[1], 0x3C);
            if (!hw.drawDispatchCall(0x0803C071)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(10);
            rt.r[3] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x11);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(19);
            rt.r[4] = abi.read8(rt.r[0] +% 0x11);
            rt.r[7] = abi.read32(0x0803C0C0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read32(0x0803C0C4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read8(rt.r[2] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x0803C0C8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x11);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 16;
        },
        15 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x0803C170);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.r[2] = abi.read32(0x0803C174);
            rt.r[3] = abi.read32(0x0803C178);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!hw.drawDispatchCall(0x0803C101)) return;
            continue :blk 17;
        },
        16 => {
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
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.r[5] = abi.read32(0x0803C17C);
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C11B)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            continue :blk 5;
        },
        19 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            rt.r[2] = abi.read32(0x0803C180);
            rt.r[3] = abi.read32(0x0803C184);
            abi.setRegNz(&rt.r[1], 0x41);
            if (!hw.drawDispatchCall(0x0803C12B)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(rt.r[4] +% 0x0);
            rt.r[7] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x60, true);
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x11);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(18);
            rt.r[3] = abi.read8(rt.r[0] +% 0x11);
            rt.r[5] = abi.read32(0x0803C188);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[0] = abi.read32(0x0803C18C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[4] = abi.read8(rt.r[4] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(0x0803C190);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            rt.r[2] = abi.read8(rt.r[0] +% 0x11);
            continue :blk 25;
        },
        23 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 26;
        },
        24 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 26;
        },
        25 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C1B7)) return;
            continue :blk 5;
        },
        26 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[0], true);
            continue :blk 25;
        },
        else => unreachable,
    }
}

pub fn func_0803C1BC() callconv(.c) void {
    if (!abi.enter(0x0803C1BC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[0] = abi.read32(0x0803C300);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = abi.read32(0x0803C304);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[6] = abi.read32(0x0803C300);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x30, true);
            rt.r[4] = abi.read32(0x0803C30C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            if (!abi.call(low_peel_1.func_0801BD04, 0x0803C23B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[8] = rt.r[1];
            continue :blk 4;
        },
        3 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 22);
            rt.r[2] = rt.r[9];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 4);
            rt.r[3] = rt.r[9];
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0803C310);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x39);
            if (!hw.drawDispatchCall(0x0803C25D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(27);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[3], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[5], rt.r[3], rt.r[6], true);
            rt.r[0] = abi.read32(0x0803C300);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[7], 0x2);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[7]));
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[5] = abi.read16(rt.r[5] +% 0x8);
            rt.r[7] = abi.read32(0x0803C308);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[7], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!hw.drawDispatchCall(0x0803C213)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            rt.r[2] = abi.read32(0x0803C314);
            rt.r[1] = abi.read32(0x0803C318);
            rt.r[4] = rt.r[9];
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[1] << 3);
            rt.r[7] = abi.read32(0x0803C31C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[7], true);
            abi.setRegNz(&rt.r[4], 0xA0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 7);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!hw.drawDispatchCall(0x0803C283)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[3], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], rt.r[8], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        7 => {
            abi.fetches(9);
            rt.r[7] = rt.r[9];
            rt.r[7] = abi.read8(rt.r[7] +% 0x6);
            abi.setRegNz(&rt.r[2], rt.r[7] << 25);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 25);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0xFC);
            continue :blk 9;
        },
        9 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 25);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C2AB)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x0803C320);
            rt.r[2] = rt.r[9];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.r[3] = rt.r[9];
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = abi.read8(rt.r[2] +% 0x12);
            rt.cpuSub(null, rt.r[4], 0x9, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0xFC);
            continue :blk 12;
        },
        12 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x64, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[2] = abi.read8(rt.r[2] +% 0x12);
            abi.setRegNz(&rt.r[1], 0x30);
            if (!abi.call(battle.combat_flow.drawHudDecimalDigits, 0x0803C2DF)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[2] = abi.read32(0x0803C324);
            rt.r[3] = abi.read32(0x0803C328);
            abi.setRegNz(&rt.r[1], 0x2C);
            if (!hw.drawDispatchCall(0x0803C2EF)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(low_peel_11.func_0803CE80, 0x0803C2F3)) return;
            continue :blk 15;
        },
        15 => {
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

pub fn func_0803C348() callconv(.c) void {
    if (!abi.enter(0x0803C348)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[7], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 24);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x0803C454);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.r[1] = abi.read32(0x0803C458);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x1A);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            if (!abi.call(low_peel_1.func_0801BD04, 0x0803C375)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.r[4] = abi.read32(0x0803C45C);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 22);
            rt.r[2] = rt.r[9];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 4);
            rt.r[3] = rt.r[9];
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x14, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0803C460);
            if (!dma.copyVramCheckedCall(0x0803C399)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0803C464);
            if (!abi.call(low_peel_3.func_0800FBEC, 0x0803C39F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.copyPaletteCall(0x0803C3D1)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x0803C468);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 4;
        },
        6 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x60);
            rt.r[2] +%= rt.r[8];
            rt.r[10] = rt.r[2];
            rt.r[6] = abi.read32(0x0803C46C);
            abi.setRegNz(&rt.r[7], rt.r[7] >> 27);
            abi.setRegNz(&rt.r[5], 0xBA);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[4], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 11));
            rt.cpuAdd(&rt.r[3], rt.r[7], rt.r[0], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0xE, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(30);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[5], rt.r[0] >> 3);
            rt.r[7] = abi.read32(0x0803C46C);
            rt.r[2] = abi.read32(0x0803C470);
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0xC);
            rt.r[6] = abi.read32(0x0803C474);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(0x0803C454);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0803C458);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[3] = abi.read8(rt.r[3] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[3] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0803C478);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 13;
        },
        13 => {
            abi.fetches(20);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x7);
            rt.r[3] = rt.sext8(abi.read8(rt.r[0] +% rt.r[3]));
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0803C4A5)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(37);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] >> 3);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[1] = abi.read32(0x0803C4FC);
            rt.r[8] = rt.r[1];
            rt.r[2] = rt.r[9];
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0xE);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0803C500);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[6], rt.r[3] << 2);
            rt.r[5] = abi.read32(0x0803C504);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[4] = abi.read32(0x0803C508);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read8(rt.r[2] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            rt.r[0] = abi.read32(0x0803C50C);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.r[10] = rt.r[5];
            rt.r[4] = rt.r[8];
            rt.r[5] = rt.r[12];
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x92);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[2], true);
            continue :blk 17;
        },
        17 => {
            abi.fetches(16);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[6], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(3);
            continue :blk 22;
        },
        21 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[6] = abi.read8(rt.r[0] +% 0xE);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[2] = rt.r[10];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read32(0x0803C578);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read8(rt.r[1] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[7] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x1);
            continue :blk 25;
        },
        23 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            continue :blk 26;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x92);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            continue :blk 26;
        },
        25 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], 0x3);
            rt.r[2] = abi.read32(0x0803C5C8);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0803C5B7)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[3], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 28;
        },
        27 => {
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
        28 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            continue :blk 25;
        },
        else => unreachable,
    }
}

pub fn func_0803C95C() callconv(.c) void {
    if (!abi.enter(0x0803C95C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(map.legacy_wrap.func_08020D14, 0x0803C967)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803CB0C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x60);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803CB0C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x90);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x0803C97B)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x0803CA09)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x0803CB10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x9);
            rt.r[2] = abi.read8(rt.r[0] +% 0xA);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0803CB10);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x9, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0803CB10);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x9, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(5);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[1]));
            if (!abi.call(sprite_anim.func_080124D4, 0x0803CA91)) return;
            continue :blk 14;
        },
        9 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803CB4C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(21);
            rt.r[4] = abi.read32(0x0803CB14);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x9);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[3] = abi.read32(0x0803CB18);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(21);
            rt.r[4] = abi.read32(0x0803CB14);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x9);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[3] = abi.read32(0x0803CB18);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = abi.read32(0x0803CB1C);
            rt.r[12] = rt.r[3];
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[5], 0xBA);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            continue :blk 19;
        },
        15 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x0803CB35)) return;
            continue :blk 20;
        },
        16 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        17 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[3], 0xF);
            continue :blk 23;
        },
        18 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 24;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            continue :blk 25;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_080124D4, 0x0803CB39)) return;
            continue :blk 26;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xC);
            if (!abi.call(low_peel_10.func_08018BA8, 0x0803CB69)) return;
            continue :blk 27;
        },
        22 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        23 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x9, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x9, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        25 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[7] = abi.read8(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[1] +%= rt.r[12];
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.cpuSub(null, rt.r[2], 0xD, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 25;
            }
            continue :blk 32;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(campaign.func_0803C878, 0x0803CB3D)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 34;
        },
        28 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[3]));
            continue :blk 29;
        },
        29 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x9);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 2;
        },
        30 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[5]));
            continue :blk 31;
        },
        31 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x9);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 5;
        },
        32 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 35;
        },
        33 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0803CB50);
            if (!proc.killProcByCallbackCall(0x0803CB43)) return;
            continue :blk 36;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_080124D4, 0x0803CB71)) return;
            continue :blk 37;
        },
        35 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(low_peel_1.func_080117EC, 0x0803CACF)) return;
            continue :blk 38;
        },
        36 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803CB54);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0803CB4B)) return;
            continue :blk 39;
        },
        37 => {
            abi.fetches(4);
            if (!abi.call(campaign.func_0803C878, 0x0803CB75)) return;
            continue :blk 40;
        },
        38 => {
            abi.fetches(32);
            rt.r[0] = abi.read32(0x0803CB10);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[5] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read8(rt.r[5] +% 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[2] = abi.read32(0x0803CB1C);
            rt.r[6] = abi.read32(0x0803CB14);
            abi.setRegNz(&rt.r[4], 0x9);
            rt.r[4] = rt.sext8(abi.read8(rt.r[5] +% rt.r[4]));
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.r[3] = abi.read32(0x0803CB18);
            rt.r[5] = abi.read32(rt.r[5] +% 0x4);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[3], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 24));
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 6);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.setRegNz(&rt.r[4], 0xF8);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            if (!abi.call(sprite_anim.func_08012340, 0x0803CB0B)) return;
            continue :blk 41;
        },
        39 => {
            abi.fetches(3);
            continue :blk 22;
        },
        40 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0803CBAC);
            if (!proc.killProcByCallbackCall(0x0803CB7B)) return;
            continue :blk 42;
        },
        41 => {
            abi.fetches(3);
            continue :blk 22;
        },
        42 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803CBB0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0803CB83)) return;
            continue :blk 43;
        },
        43 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x0803CBB4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0803CBB8);
            rt.r[0] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[4] = abi.read32(0x0803CBBC);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[7] = abi.read32(0x0803CBC0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(low_peel_8.func_08045A28, 0x0803CBA5)) return;
            continue :blk 22;
        },
        else => unreachable,
    }
}

pub fn func_0803D098() callconv(.c) void {
    if (!abi.enter(0x0803D098)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            if (!abi.call(campaign.func_0803CF1C, 0x0803D0A5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803D118);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!dma.copyOamOrTilesCall(0x0803D0AF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x0803D11C);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x20, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[4], rt.r[5] << 19);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 12);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.r[0] +%= rt.r[8];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!dma.copyOamOrTilesCall(0x0803D0D1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x0803D0E3)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(12);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1E);
            abi.setRegNz(&rt.r[1], rt.r[0] << 19);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[2] = abi.read32(0x0803D120);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!dma.copyOamOrTilesCall(0x0803D101)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0803D124);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[6] +% 0x8, rt.r[0]);
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0803D138);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.write32(rt.r[6] +% 0x8, rt.r[1]);
            continue :blk 10;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[3] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0803D1F8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 14;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 17;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 17;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.r[4] = abi.read32(0x0803D1FC);
            continue :blk 21;
        },
        20 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 24;
        },
        23 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0803D1F8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 24;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x0803D1FC);
            rt.r[3] = abi.read8(rt.r[6] +% 0x1E);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0803D208);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(4);
            if (!abi.call(low_peel_11.func_0803EC50, 0x0803D1B9)) return;
            continue :blk 31;
        },
        28 => {
            abi.fetches(4);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            continue :blk 26;
        },
        29 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 26;
        },
        30 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0803D234);
            rt.r[6] = abi.read8(rt.r[6] +% 0x1E);
            abi.setRegNz(&rt.r[1], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[1], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x0803D200);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x24, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x24);
            rt.r[1] = abi.read32(0x0803D204);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[2] +% 0x24, rt.r[0]);
            continue :blk 23;
        },
        32 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 34;
        },
        33 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 34;
        },
        34 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn func_0803D2F4() callconv(.c) void {
    if (!abi.enter(0x0803D2F4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            if (!abi.call(campaign.func_0803CF1C, 0x0803D2FD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0803D31C);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!dma.copyOamOrTilesCall(0x0803D307)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08010EDC, 0x0803D315)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            continue :blk 7;
        },
        7 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[4] << 19);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[2] = abi.read32(0x0803D36C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!dma.copyOamOrTilesCall(0x0803D33B)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(12);
            rt.r[3] = abi.read16(rt.r[5] +% 0x20);
            abi.setRegNz(&rt.r[1], rt.r[3] << 19);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 12);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[2] = abi.read32(0x0803D370);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!dma.copyOamOrTilesCall(0x0803D359)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x0803D3C0);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[3] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 21;
        },
        16 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        17 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0803D374);
            continue :blk 16;
        },
        18 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0803D398);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 24;
        },
        19 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0803D380);
            continue :blk 16;
        },
        20 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x0803D3EC);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 25;
        },
        21 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_1.func_0803D2CC, 0x0803D3BD)) return;
            continue :blk 26;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            continue :blk 27;
        },
        23 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_1.func_0803D2D8, 0x0803D397)) return;
            continue :blk 30;
        },
        25 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[3] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 31;
        },
        26 => {
            abi.fetches(3);
            continue :blk 27;
        },
        27 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        28 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[5] +% 0x20);
            abi.setRegNz(&rt.r[4], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 32;
        },
        29 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 33;
        },
        30 => {
            abi.fetches(3);
            continue :blk 27;
        },
        31 => {
            abi.fetches(4);
            if (!abi.call(campaign.func_0803D2E4, 0x0803D3E5)) return;
            continue :blk 34;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[5] +% 0x20, @truncate(rt.r[0]));
            continue :blk 29;
        },
        33 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[5] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 35;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(sound.func_080386D8, 0x0803D3E9)) return;
            continue :blk 36;
        },
        35 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[5] +% 0x20, @truncate(rt.r[0]));
            continue :blk 27;
        },
        36 => {
            abi.fetches(3);
            continue :blk 27;
        },
        else => unreachable,
    }
}

pub fn func_0803E608() callconv(.c) void {
    if (!abi.enter(0x0803E608)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x0803E644);
            rt.r[0] = abi.read8(rt.r[1] +% 0xD);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x8);
            abi.write8(rt.r[4] +% 0x1, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[4] +% 0x3, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x28);
            abi.write16(rt.r[4] +% 0x4, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[4] +% 0x7, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0803E660);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1A);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            abi.write8(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0803E664);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2D, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x1, true);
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
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            abi.write8(rt.r[4] +% 0x6, @truncate(rt.r[0]));
            if (!abi.call(low_peel_6.func_0801BD28, 0x0803E685)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 6;
        },
        9 => {
            abi.fetches(5);
            abi.write8(rt.r[4] +% 0x17, @truncate(rt.r[0]));
            if (!abi.call(low_peel_1.func_0801BD20, 0x0803E68B)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 6;
        },
        12 => {
            abi.fetches(22);
            abi.write32(rt.r[4] +% 0x18, rt.r[0]);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[0], 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0xD);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[9] = rt.r[1];
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x9, true);
            rt.r[5] = abi.read32(0x0803E734);
            abi.setRegNz(&rt.r[2], 0xA);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[5], true);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[0], 0x38);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[10] = rt.r[0];
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x11, true);
            continue :blk 13;
        },
        13 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[6], rt.r[3], true);
            rt.r[3] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.r[7] = rt.r[12];
            rt.r[7] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[7], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(11);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[1] +% 0x9);
            abi.write8(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x20, true);
            rt.r[0] = abi.read32(0x0803E738);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x68);
            continue :blk 17;
        },
        16 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[6] = abi.read32(0x0803E778);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x15, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x16, true);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            rt.r[12] = rt.r[6];
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.r[8] = rt.r[0];
            continue :blk 18;
        },
        17 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 17;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x1, true);
            rt.r[7] = rt.r[8];
            rt.cpuSub(null, rt.r[7], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[5] = rt.r[9];
            rt.r[0] = abi.read32(0x0803E738);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[6], 0x68);
            continue :blk 22;
        },
        20 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0803E77C);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            continue :blk 23;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 22;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(8);
            rt.r[7] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[7] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(9);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(map.legacy_wrap.func_08022800, 0x0803E727)) return;
            continue :blk 30;
        },
        26 => {
            abi.fetches(4);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            continue :blk 21;
        },
        27 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 21;
        },
        28 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[5] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x1, true);
            rt.r[6] = abi.read32(0x0803E7CC);
            continue :blk 31;
        },
        29 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[5] = rt.r[9];
            rt.r[2] = rt.r[10];
            rt.r[2] = abi.read8(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[2] << 4);
            rt.r[7] = rt.r[10];
            rt.r[7] = abi.read8(rt.r[7] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.r[6] = abi.read32(0x0803E81C);
            continue :blk 32;
        },
        30 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[4] +% 0x8, @truncate(rt.r[0]));
            abi.write8(rt.r[4] +% 0x15, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.write8(rt.r[4] +% 0x16, @truncate(rt.r[0]));
            continue :blk 33;
        },
        31 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 31;
            }
            continue :blk 34;
        },
        32 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 35;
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
            abi.fetches(3);
            continue :blk 35;
        },
        35 => {
            abi.fetches(6);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            if (!abi.call(map.cursor_fog.getTileInfoCategoryByte, 0x0803E801)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(7);
            abi.write8(rt.r[4] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(map.terrain.countMapFactoriesAndCities, 0x0803E80B)) return;
            continue :blk 33;
        },
        else => unreachable,
    }
}

pub fn func_0803F3AC() callconv(.c) void {
    if (!abi.enter(0x0803F3AC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x2C;
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.write32(rt.r[13] +% 0x18, rt.r[2]);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[1] = abi.read32(0x0803F454);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(low_peel_4.func_0803F0C8, 0x0803F3CD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(20);
            rt.r[2] = abi.read32(0x0803F458);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0803F45C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            abi.write16(rt.r[7] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = rt.r[13] +% 0x8;
            rt.r[12] = rt.r[3];
            rt.r[4] = rt.r[13];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x10, true);
            abi.write32(rt.r[13] +% 0x20, rt.r[4]);
            rt.r[0] = abi.read32(0x0803F460);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[0], true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0803F45C);
            rt.r[9] = rt.r[1];
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x20);
            rt.r[3] = abi.read32(0x0803F464);
            continue :blk 7;
        },
        7 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x1C, rt.r[2]);
            rt.r[10] = rt.r[2];
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write32(rt.r[13] +% 0x24, rt.r[3]);
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.r[12];
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            continue :blk 16;
        },
        14 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[10], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[3] = abi.read32(0x0803F4A8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(3);
            continue :blk 9;
        },
        18 => {
            abi.fetches(4);
            rt.r[3] = rt.r[12];
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 15;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(0x0803F4AC);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[4] = abi.read32(0x0803F4B0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        21 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0803F508);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 23;
        },
        22 => {
            abi.fetches(15);
            rt.r[4] = rt.r[12];
            rt.r[1] = abi.read8(rt.r[4] +% 0x5);
            rt.r[2] = abi.read32(0x0803F5DC);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[3] = abi.read32(0x0803F5E0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        23 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x28, rt.r[4]);
            rt.r[0] = rt.r[9];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0803F50C);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            rt.r[3] +%= rt.r[8];
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[4] = abi.read32(0x0803F510);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 26;
        },
        24 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0803F5E4);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.r[2] = rt.r[13];
            rt.r[2] = abi.read8(rt.r[2] +% 0x1C);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 27;
        },
        25 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x0803F61C);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 27;
        },
        26 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[13] +% 0x28);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.r[3] = abi.read32(0x0803F514);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        27 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x0803F620);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[0], true);
            rt.r[2] = abi.read32(0x0803F624);
            continue :blk 30;
        },
        28 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803F518);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0803F550 => continue :blk 31,
                0x0803F562 => continue :blk 29,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        29 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        30 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 34;
        },
        31 => {
            abi.fetches(11);
            rt.r[4] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[4] +% 0x5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x5, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[2] >> 5);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 29;
        },
        32 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            continue :blk 33;
        },
        33 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 11;
        },
        34 => {
            abi.fetches(8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 30;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(10);
            rt.r[13] +%= 0x2C;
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

pub fn func_0803F3F0() callconv(.c) void {
    if (!abi.enter(0x0803F3F0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0803F45C);
            rt.r[9] = rt.r[1];
            rt.r[1] = rt.r[12];
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x20);
            rt.r[3] = abi.read32(0x0803F464);
            continue :blk 5;
        },
        5 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x1C, rt.r[2]);
            rt.r[10] = rt.r[2];
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write32(rt.r[13] +% 0x24, rt.r[3]);
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.r[12];
            continue :blk 13;
        },
        11 => {
            abi.fetches(3);
            continue :blk 14;
        },
        12 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[10], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[3] = abi.read32(0x0803F4A8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(3);
            continue :blk 7;
        },
        16 => {
            abi.fetches(4);
            rt.r[3] = rt.r[12];
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(0x0803F4AC);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[4] = abi.read32(0x0803F4B0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },
        19 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0803F508);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 21;
        },
        20 => {
            abi.fetches(15);
            rt.r[4] = rt.r[12];
            rt.r[1] = abi.read8(rt.r[4] +% 0x5);
            rt.r[2] = abi.read32(0x0803F5DC);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[3] = abi.read32(0x0803F5E0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x28, rt.r[4]);
            rt.r[0] = rt.r[9];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0803F50C);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            rt.r[3] +%= rt.r[8];
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[4] = abi.read32(0x0803F510);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 24;
        },
        22 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0803F5E4);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.r[2] = rt.r[13];
            rt.r[2] = abi.read8(rt.r[2] +% 0x1C);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 25;
        },
        23 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x0803F61C);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 25;
        },
        24 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[13] +% 0x28);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.r[3] = abi.read32(0x0803F514);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x0803F620);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[0], true);
            rt.r[2] = abi.read32(0x0803F624);
            continue :blk 28;
        },
        26 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803F518);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0803F550 => continue :blk 29,
                0x0803F562 => continue :blk 27,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        27 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 32;
        },
        29 => {
            abi.fetches(11);
            rt.r[4] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[4] +% 0x5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x5, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[2] >> 5);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 27;
        },
        30 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            continue :blk 31;
        },
        31 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 9;
        },
        32 => {
            abi.fetches(8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 28;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(10);
            rt.r[13] +%= 0x2C;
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

pub fn func_0803F4E4() callconv(.c) void {
    if (!abi.enter(0x0803F4E4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[13] +% 0x28);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.r[3] = abi.read32(0x0803F514);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803F518);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0803F550 => continue :blk 3,
                0x0803F562 => continue :blk 2,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuSub(null, rt.r[2], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            rt.r[4] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[4] +% 0x5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x5, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[2] >> 5);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 2;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x1C, rt.r[0]);
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            continue :blk 9;
        },
        8 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[10], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = rt.r[10];
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[3] = abi.read32(0x0803F4A8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.r[12];
            continue :blk 14;
        },
        11 => {
            abi.fetches(3);
            continue :blk 15;
        },
        12 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(0x0803F4AC);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[4] = abi.read32(0x0803F4B0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 16;
        },
        13 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x0803F508);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 16;
        },
        14 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write32(rt.r[13] +% 0x24, rt.r[3]);
            continue :blk 6;
        },
        16 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x28, rt.r[4]);
            rt.r[0] = rt.r[9];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0803F50C);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            rt.r[3] +%= rt.r[8];
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[4] = abi.read32(0x0803F510);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 0;
        },
        17 => {
            abi.fetches(4);
            rt.r[3] = rt.r[12];
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(15);
            rt.r[4] = rt.r[12];
            rt.r[1] = abi.read8(rt.r[4] +% 0x5);
            rt.r[2] = abi.read32(0x0803F5DC);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[2], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[3] = abi.read32(0x0803F5E0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0803F5E4);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            rt.r[2] = rt.r[13];
            rt.r[2] = abi.read8(rt.r[2] +% 0x1C);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 22;
        },
        21 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x0803F61C);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x0803F620);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[0], true);
            rt.r[2] = abi.read32(0x0803F624);
            continue :blk 23;
        },
        23 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 24;
        },
        24 => {
            abi.fetches(8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 23;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(10);
            rt.r[13] +%= 0x2C;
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

pub fn func_0803F940() callconv(.c) void {
    if (!abi.enter(0x0803F940)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.r[13] +% 0x8;
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = rt.r[9];
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[4] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[8] = rt.r[5];
            rt.r[1] = abi.read32(0x0803FAF0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.r[10] = rt.r[0];
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            rt.r[0] = rt.r[10];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 9;
        },
        7 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0803FAF0);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0803FAF4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read32(0x0803FAF8);
            rt.cpuAdd(&rt.r[6], rt.r[3], rt.r[0], true);
            continue :blk 10;
        },
        8 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[4] = abi.read32(0x0803FAF0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        9 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(9);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[0] +%= rt.r[13];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 5);
            rt.r[4] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[8] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[3] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 8;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[4], 0x20);
            continue :blk 17;
        },
        16 => {
            abi.fetches(3);
            continue :blk 18;
        },
        17 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.r[5] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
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
        19 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 20;
        },
        20 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x0803FAF0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(3);
            rt.r[8] = rt.r[2];
            continue :blk 24;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = abi.read32(0x0803FAFC);
            abi.setRegNz(&rt.r[3], 0x68);
            continue :blk 25;
        },
        24 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[5] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x1A, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 18;
        },
        26 => {
            abi.fetches(6);
            rt.r[6] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[12] = rt.r[1];
            rt.r[7] = rt.r[9];
            continue :blk 28;
        },
        27 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0803FAF0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        28 => {
            abi.fetches(31);
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.r[4] = abi.read32(0x0803FAF4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read32(0x0803FAF8);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 5);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        else => unreachable,
    }
}

pub fn func_0803FEFC() callconv(.c) void {
    if (!abi.enter(0x0803FEFC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x4);
            rt.r[4] = abi.read32(0x0803FFC8);
            abi.setRegNz(&rt.r[3], 0x68);
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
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
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(3);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[5]));
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 6;
        },
        10 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803FFE4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 11;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0xFF);
            rt.r[9] = rt.r[3];
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] = rt.r[0];
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(3);
            continue :blk 19;
        },
        18 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040160);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(3);
            continue :blk 19;
        },
        21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803FFE8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08040008 => continue :blk 24,
                0x08040034 => continue :blk 25,
                0x08040068 => continue :blk 26,
                0x080400A0 => continue :blk 27,
                0x080400D0 => continue :blk 28,
                0x080400FC => continue :blk 29,
                0x0804011C => continue :blk 30,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        22 => {
            abi.fetches(4);
            if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
            continue :blk 31;
        },
        23 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        24 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08040030);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x2);
            continue :blk 32;
        },
        25 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(0x0804005C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x08040060);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.r[3] = abi.read32(0x08040064);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040057)) return;
            continue :blk 33;
        },
        26 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            if (!abi.call(co.getCoPowerCost, 0x0804006F)) return;
            continue :blk 34;
        },
        27 => {
            abi.fetches(18);
            rt.r[5] = abi.read32(0x080400CC);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x3);
            if (!ui.hud.drawUiPanelCall(0x080400C1)) return;
            continue :blk 35;
        },
        28 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x080400F8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            continue :blk 36;
        },
        29 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08040118);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            continue :blk 37;
        },
        30 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(0x0804015C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040133)) return;
            continue :blk 38;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040164);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804014F)) return;
            continue :blk 23;
        },
        32 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x08040027)) return;
            continue :blk 39;
        },
        33 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 38;
        },
        34 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x08040098);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x20);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x0804009C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040091)) return;
            continue :blk 40;
        },
        35 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x26, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        36 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x080400F1)) return;
            continue :blk 41;
        },
        37 => {
            abi.fetches(11);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040113)) return;
            continue :blk 42;
        },
        38 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 19;
        },
        39 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write8(rt.r[4] +% 0x1B, @truncate(rt.r[0]));
            continue :blk 19;
        },
        40 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 19;
        },
        41 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 43;
        },
        42 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
            continue :blk 19;
        },
        43 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 19;
        },
        else => unreachable,
    }
}

pub fn func_0803FF00() callconv(.c) void {
    if (!abi.enter(0x0803FF00)) return;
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
            abi.setRegNz(&rt.r[5], 0x4);
            rt.r[4] = abi.read32(0x0803FFC8);
            abi.setRegNz(&rt.r[3], 0x68);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(3);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[5]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 5;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0803FFE4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 10;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0xFF);
            rt.r[9] = rt.r[3];
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] = rt.r[0];
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(3);
            continue :blk 18;
        },
        17 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08040160);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            continue :blk 18;
        },
        20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0803FFE8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08040008 => continue :blk 23,
                0x08040034 => continue :blk 24,
                0x08040068 => continue :blk 25,
                0x080400A0 => continue :blk 26,
                0x080400D0 => continue :blk 27,
                0x080400FC => continue :blk 28,
                0x0804011C => continue :blk 29,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        21 => {
            abi.fetches(4);
            if (!abi.call(unit.records.rebuildArmyEnemyMasks, 0x08040147)) return;
            continue :blk 30;
        },
        22 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        23 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08040030);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x2);
            continue :blk 31;
        },
        24 => {
            abi.fetches(19);
            rt.r[5] = abi.read32(0x0804005C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x08040060);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.r[3] = abi.read32(0x08040064);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040057)) return;
            continue :blk 32;
        },
        25 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            if (!abi.call(co.getCoPowerCost, 0x0804006F)) return;
            continue :blk 33;
        },
        26 => {
            abi.fetches(18);
            rt.r[5] = abi.read32(0x080400CC);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], 0x3);
            if (!ui.hud.drawUiPanelCall(0x080400C1)) return;
            continue :blk 34;
        },
        27 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x080400F8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            continue :blk 35;
        },
        28 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08040118);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            continue :blk 36;
        },
        29 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(0x0804015C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040133)) return;
            continue :blk 37;
        },
        30 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08040164);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0804014F)) return;
            continue :blk 22;
        },
        31 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x08040027)) return;
            continue :blk 38;
        },
        32 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 37;
        },
        33 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x08040098);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x20);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[2] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.r[2] = abi.read32(0x0804009C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            if (!ui.hud.drawUiPanelCall(0x08040091)) return;
            continue :blk 39;
        },
        34 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x26, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 18;
        },
        35 => {
            abi.fetches(4);
            if (!ui.hud.drawUiPanelCall(0x080400F1)) return;
            continue :blk 40;
        },
        36 => {
            abi.fetches(11);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!ui.hud.drawUiPanelCall(0x08040113)) return;
            continue :blk 41;
        },
        37 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 18;
        },
        38 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write8(rt.r[4] +% 0x1B, @truncate(rt.r[0]));
            continue :blk 18;
        },
        39 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 18;
        },
        40 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            continue :blk 42;
        },
        41 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
            continue :blk 18;
        },
        42 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0x1D, @truncate(rt.r[0]));
            continue :blk 18;
        },
        else => unreachable,
    }
}

pub fn func_080403FE() callconv(.c) void {
    if (!abi.enter(0x080403FE)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08040450);
            rt.r[3] = abi.read32(0x08040454);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x20);
            if (!hw.drawDispatchCall(0x0804040B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x7D);
            abi.setRegNz(&rt.r[1], 0x2F);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(map.legacy_wrap.func_08020414, 0x0804041F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x7D);
            abi.setRegNz(&rt.r[1], 0x91);
            abi.setRegNz(&rt.r[2], 0x5);
            if (!abi.call(map.legacy_wrap.func_08020414, 0x08040433)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x56, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0804047C);
            rt.r[3] = abi.read32(0x08040480);
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!hw.drawDispatchCall(0x08040479)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(3);
            continue :blk 16;
        },
        12 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08040468);
            abi.setRegNz(&rt.r[3], 0xA3);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            continue :blk 10;
        },
        13 => {
            abi.fetches(3);
            continue :blk 16;
        },
        14 => {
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
            continue :blk 17;
        },
        15 => {
            abi.fetches(3);
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08040594);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x080404C5)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xD, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[3] = abi.read32(0x08040590);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080404BB)) return;
            continue :blk 16;
        },
        18 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x080404CD)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 15);
            rt.r[1] = abi.read32(0x08040598);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080404DF)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0804059C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(0x0804059C);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 24;
        },
        24 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 26;
        },
        26 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            abi.setRegNz(&rt.r[0], 0x8);
            continue :blk 31;
        },
        28 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 22;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 30;
        },
        30 => {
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
            continue :blk 32;
        },
        31 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 28;
        },
        32 => {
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
            continue :blk 33;
        },
        33 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        35 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x60, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        36 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 39;
        },
        37 => {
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
            continue :blk 40;
        },
        38 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 1);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 39;
        },
        39 => {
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
            if (!abi.call(campaign.func_08040310, 0x080405FF)) return;
            continue :blk 41;
        },
        40 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x72, 0x080405CB)) return;
            continue :blk 42;
        },
        41 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            continue :blk 43;
        },
        42 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 39;
        },
        43 => {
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
            continue :blk 44;
        },
        44 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_0804040A() callconv(.c) void {
    if (!abi.enter(0x0804040A)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x7D);
            abi.setRegNz(&rt.r[1], 0x2F);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(map.legacy_wrap.func_08020414, 0x0804041F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x7D);
            abi.setRegNz(&rt.r[1], 0x91);
            abi.setRegNz(&rt.r[2], 0x5);
            if (!abi.call(map.legacy_wrap.func_08020414, 0x08040433)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x56, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x0804047C);
            rt.r[3] = abi.read32(0x08040480);
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x38);
            if (!hw.drawDispatchCall(0x08040479)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            continue :blk 15;
        },
        11 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08040468);
            abi.setRegNz(&rt.r[3], 0xA3);
            abi.setRegNz(&rt.r[3], rt.r[3] << 7);
            continue :blk 9;
        },
        12 => {
            abi.fetches(3);
            continue :blk 15;
        },
        13 => {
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
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08040594);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x080404C5)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xD, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[3] = abi.read32(0x08040590);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x080404BB)) return;
            continue :blk 15;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x080404CD)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 15);
            rt.r[1] = abi.read32(0x08040598);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xB4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080404DF)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x0804059C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(0x0804059C);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        23 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5D, true);
            abi.setRegNz(&rt.r[0], 0x8);
            continue :blk 30;
        },
        27 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 21;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 29;
        },
        29 => {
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
            continue :blk 31;
        },
        30 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 27;
        },
        31 => {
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
            continue :blk 32;
        },
        32 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        34 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x60, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        35 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 38;
        },
        36 => {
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
            continue :blk 39;
        },
        37 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 1);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 38;
        },
        38 => {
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
            if (!abi.call(campaign.func_08040310, 0x080405FF)) return;
            continue :blk 40;
        },
        39 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x72, 0x080405CB)) return;
            continue :blk 41;
        },
        40 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x60, true);
            continue :blk 42;
        },
        41 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 38;
        },
        42 => {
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
            continue :blk 43;
        },
        43 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_080407C4() callconv(.c) void {
    if (!abi.enter(0x080407C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(34);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.r[2] = abi.read32(0x08040868);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5B, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5D, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x60, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x61, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(0x0804086C);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5F, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(low_peel_3.func_08011910, 0x08040805)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011968, 0x08040809)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08040870);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3E);
            if (!battle.damage.resolveCombatStateCall(0x08040813)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1F, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5E);
            if (!battle.damage.resolveCombatStateCall(0x0804081D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5F);
            if (!battle.damage.resolveCombatStateCall(0x0804082B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x60);
            if (!battle.damage.resolveCombatStateCall(0x08040839)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x61);
            if (!battle.damage.resolveCombatStateCall(0x08040847)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], 0xCA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x4C);
            if (!battle.damage.resolveCombatStateCall(0x08040853)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x4D);
            if (!battle.damage.resolveCombatStateCall(0x08040861)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0xB0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            abi.setRegNz(&rt.r[5], 0x1);
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(map.legacy_wrap.func_08022800, 0x0804089D)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08040930);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!battle.damage.resolveCombatStateCall(0x0804088D)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(14);
            rt.r[5] = abi.read32(0x08040934);
            abi.setRegNz(&rt.r[1], 0xE2);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[4] = abi.read32(0x08040938);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x9C, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080408BD)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 10;
        },
        15 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080408CD)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0xC1);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x64, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080408E1)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0x99);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5C, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080408F5)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            rt.r[5] = abi.read32(0x0804093C);
            rt.r[1] = abi.read32(0x08040940);
            continue :blk 19;
        },
        19 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08040944);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x08040907)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08040948);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!hw.copyTileRectCall(0x08040915)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0804094C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x5F, true);
            rt.r[0] = abi.read32(0x08040930);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
            if (!abi.call(ui.legacy_wrap_2.func_08040778, 0x0804092D)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 23;
        },
        23 => {
            abi.fetches(4);
            if (!abi.call(map.legacy_wrap.func_08022800, 0x08040971)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 25;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], 0x16);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[5] << 18);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!abi.call(ui.legacy_wrap_2.func_08040218, 0x08040967)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804097D)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 23;
        },
        28 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x08040981)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08041428() callconv(.c) void {
    if (!abi.enter(0x08041428)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x08041544);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x55, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[7] = abi.read32(0x08041548);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[3] = rt.sext8(abi.read8(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], 0x18, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[5], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x0804154C);
            rt.r[10] = rt.r[1];
            rt.r[3] = abi.read32(0x08041550);
            rt.r[9] = rt.r[3];
            abi.setRegNz(&rt.r[7], 0x68);
            rt.r[8] = rt.r[7];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], rt.r[4] >> 16);
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], 0x3F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        8 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[10];
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x36, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[5] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], 0x18, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            continue :blk 11;
        },
        13 => {
            abi.fetches(7);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[7] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[3], rt.r[7], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08041554);
            rt.r[12] = rt.r[0];
            continue :blk 16;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x1, true);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(low_peel_12.func_08041328, 0x08041533)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x08041548);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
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
        20 => {
            abi.fetches(14);
            rt.r[7] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[5] = rt.r[10];
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], 0x18, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(10);
            rt.r[7] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[7], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 24;
        },
        23 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[5] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[3], rt.r[5], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        24 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08041544);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x55, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 21;
        },
        else => unreachable,
    }
}

pub fn func_08041558() callconv(.c) void {
    if (!abi.enter(0x08041558)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x080416A4);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x55, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[7] = abi.read32(0x080416A8);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[2] = rt.sext8(abi.read8(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[3], rt.r[2] << 16);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x18, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[5], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[10] = rt.r[0];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[8] = rt.r[5];
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[9] = rt.r[1];
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], rt.r[3] >> 16);
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], 0x3F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        8 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x080416AC);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[5] = abi.read32(0x080416B0);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x4F, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            if (!math.divSigned32Call(0x080415E5)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x18, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[10], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            rt.r[10] = rt.r[6];
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(null, rt.r[5], rt.r[8], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], rt.r[1], true);
            if (rt.CPU_C) {
                continue :blk 11;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x1, true);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            continue :blk 18;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            continue :blk 11;
        },
        18 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080416A8);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(low_peel_12.func_08041328, 0x08041693)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x080416AC);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[7] = abi.read32(0x080416B0);
            rt.r[7] = abi.read16(rt.r[7] +% 0x0);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x18, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 24;
        },
        22 => {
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
        23 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            if (!math.divSigned32Call(0x0804164F)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], rt.r[8], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 16;
        },
        25 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080416B4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 27;
        },
        27 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080416A4);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x55, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 21;
        },
        else => unreachable,
    }
}

pub fn func_080417A8() callconv(.c) void {
    if (!abi.enter(0x080417A8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x10;
            rt.r[5] = abi.read32(0x080418B4);
            rt.r[7] = abi.read32(0x080418B8);
            rt.r[6] = abi.read32(0x080418BC);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x36, true);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            if (!math.divSigned32Call(0x080417DF)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0x5D);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[0] = abi.read32(0x080418C0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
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
        5 => {
            abi.fetches(3);
            continue :blk 4;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[3] = abi.read32(0x080418C4);
            rt.r[10] = rt.r[3];
            continue :blk 7;
        },
        7 => {
            abi.fetches(15);
            rt.r[4] = abi.read32(0x080418BC);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[7] = abi.read32(0x080418B8);
            rt.r[7] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(24);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[7], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x4C);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = abi.read32(0x080418C8);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x08041851)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x54);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[4], rt.r[4] >> 21);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x080418CC);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x54);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = abi.read32(0x080418C4);
            if (!hw.drawDispatchCall(0x0804186D)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 17);
            rt.r[7] = abi.read32(0x080418BC);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[2] = abi.read32(0x080418B8);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 19);
            abi.setRegNz(&rt.r[3], 0xA8);
            abi.setRegNz(&rt.r[3], rt.r[3] << 15);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            continue :blk 11;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(11);
            rt.r[7] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x080418D0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            continue :blk 19;
        },
        16 => {
            abi.fetches(7);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = abi.read32(0x080418E8);
            continue :blk 19;
        },
        17 => {
            abi.fetches(13);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x080419A8);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x08041907)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(rt.r[13] +% 0xC);
            rt.r[5] +%= rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 5));
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(5);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x080418E5)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(13);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x080419AC);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x0804192B)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[7] << 5);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 15);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[7] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x080419B0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x08041953)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(3);
            continue :blk 24;
        },
        23 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[4] << 3);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            continue :blk 21;
        },
        24 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(24);
            rt.r[1] = abi.read32(0x080419B4);
            rt.r[0] = abi.read32(0x080419B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x080419BC);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[4] = abi.read32(0x080419C0);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[7], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(3);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn func_08041824() callconv(.c) void {
    if (!abi.enter(0x08041824)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[7], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x4C);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = abi.read32(0x080418C8);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x08041851)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], 0x54);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[4], rt.r[4] >> 21);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x080418CC);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x54);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = abi.read32(0x080418C4);
            if (!hw.drawDispatchCall(0x0804186D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 17);
            rt.r[7] = abi.read32(0x080418BC);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[2] = abi.read32(0x080418B8);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 19);
            abi.setRegNz(&rt.r[3], 0xA8);
            abi.setRegNz(&rt.r[3], rt.r[3] << 15);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            continue :blk 3;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(11);
            rt.r[7] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x080418D0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            continue :blk 11;
        },
        8 => {
            abi.fetches(7);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = abi.read32(0x080418E8);
            continue :blk 11;
        },
        9 => {
            abi.fetches(13);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x080419A8);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x08041907)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(rt.r[13] +% 0xC);
            rt.r[5] +%= rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 5));
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x080418E5)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(13);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x080419AC);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x0804192B)) return;
            continue :blk 15;
        },
        13 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[7] << 5);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 15);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[7] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x080419B0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[3] = rt.r[10];
            if (!hw.drawDispatchCall(0x08041953)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            continue :blk 16;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[4] << 3);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            continue :blk 13;
        },
        16 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(24);
            rt.r[1] = abi.read32(0x080419B4);
            rt.r[0] = abi.read32(0x080419B8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x080419BC);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[4] = abi.read32(0x080419C0);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[7], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 19;
        },
        18 => {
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
        19 => {
            abi.fetches(3);
            continue :blk 20;
        },
        20 => {
            abi.fetches(15);
            rt.r[4] = abi.read32(0x080418BC);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[7] = abi.read32(0x080418B8);
            rt.r[7] = abi.read16(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x68);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4F, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 0;
        },
        else => unreachable,
    }
}

pub fn func_08041D00() callconv(.c) void {
    if (!abi.enter(0x08041D00)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x8;
            if (!abi.call(low_peel_8.func_08041C70, 0x08041D09)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08041D4C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x57, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08041D50);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(low_peel_18.func_08040BDC, 0x08041E13)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_08041A80, 0x08041E19)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_080124D4, 0x08041D29)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(3);
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08041E1D)) return;
            continue :blk 13;
        },
        10 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x08041D2F)) return;
            continue :blk 14;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08041E70);
            rt.r[3] = abi.read32(0x08041E74);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!hw.drawDispatchCall(0x08041E37)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x08041E21)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08041D54);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08041D37)) return;
            continue :blk 19;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x57, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x57, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        17 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08041E78);
            rt.r[3] = abi.read32(0x08041E7C);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!hw.drawDispatchCall(0x08041E43)) return;
            continue :blk 24;
        },
        18 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08041E6C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 25;
        },
        19 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        20 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 28;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 28;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 28;
        },
        23 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            continue :blk 28;
        },
        24 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08041E80);
            rt.r[3] = abi.read32(0x08041E84);
            abi.setRegNz(&rt.r[0], 0x38);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!hw.drawDispatchCall(0x08041E4F)) return;
            continue :blk 29;
        },
        25 => {
            abi.fetches(3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 12;
        },
        26 => {
            abi.fetches(3);
            continue :blk 30;
        },
        27 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08041D58);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 30;
        },
        28 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08041D9F)) return;
            continue :blk 31;
        },
        29 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08041E6C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 32;
        },
        30 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        31 => {
            abi.fetches(4);
            if (!abi.call(low_peel_2.func_08041C58, 0x08041DA3)) return;
            continue :blk 33;
        },
        32 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x57, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        33 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_080124D4, 0x08041DA7)) return;
            continue :blk 36;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(low_peel_12.func_08040B28, 0x08041E6B)) return;
            continue :blk 37;
        },
        35 => {
            abi.fetches(4);
            if (!abi.call(low_peel_8.func_080419C4, 0x08041E8D)) return;
            continue :blk 30;
        },
        36 => {
            abi.fetches(14);
            rt.r[5] = abi.read32(0x08041DF4);
            abi.setRegNz(&rt.r[6], 0x4);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            abi.setRegNz(&rt.r[4], 0xBA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x11);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xD);
            if (!hw.fillTileRectCall(0x08041DBF)) return;
            continue :blk 38;
        },
        37 => {
            abi.fetches(3);
            continue :blk 30;
        },
        38 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x08041DD1)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08041DF8);
            abi.write32(rt.r[13] +% 0x0, rt.r[6]);
            rt.r[1] = abi.read32(0x08041DFC);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xE);
            if (!hw.fillTileRectCall(0x08041DE3)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08041DE7)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08041E00);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 25;
        },
        else => unreachable,
    }
}

pub fn func_08042560() callconv(.c) void {
    if (!abi.enter(0x08042560)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = abi.read32(0x08042580);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x40, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x9, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x19, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 7;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(24);
            rt.r[0] = abi.read32(0x08042604);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08042608);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0xD, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x40, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 31);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 15);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[3] = abi.read16(rt.r[0] +% 0x38);
            rt.cpuSub(null, rt.r[3], 0xB, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(28);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08042784);
            abi.setRegNz(&rt.r[3], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0xB, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[2] = abi.read32(0x0804277C);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read32(0x08042780);
            abi.setRegNz(&rt.r[3], rt.r[4] << 4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x54, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[1]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[1], 0x80);
            if (!hw.drawDispatchCall(0x080426FF)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.r[2] = abi.read32(0x0804260C);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[3], rt.r[4] << 4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x54, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[1]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.r[2] = abi.read32(0x08042610);
            if (!hw.drawDispatchCall(0x080425DB)) return;
            continue :blk 16;
        },
        12 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            abi.setRegNz(&rt.r[1], 0xC);
            if (!math.divSigned32Call(0x0804262B)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x38);
            rt.cpuSub(null, rt.r[2], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x42, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        15 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 22;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 23;
        },
        18 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x3A);
            rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xC);
            if (!math.divSigned32Call(0x08042651)) return;
            continue :blk 24;
        },
        19 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08042774);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        20 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x08042788);
            abi.setRegNz(&rt.r[2], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x38);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(low_peel_4.func_08042284, 0x0804273B)) return;
            continue :blk 27;
        },
        21 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 28;
        },
        22 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(0x08042604);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x40, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x1A, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 29;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 30;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x2, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 31;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 32;
        },
        26 => {
            abi.fetches(22);
            rt.r[1] = abi.read32(0x08042778);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[3] = abi.read32(0x0804277C);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[3], rt.r[4] << 4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x54, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 12);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[1]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.r[2] = abi.read32(0x08042780);
            if (!hw.drawDispatchCall(0x080426B3)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8A);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0xD);
            if (!abi.call(ui.legacy_wrap_2.func_080422EC, 0x0804274F)) return;
            continue :blk 34;
        },
        28 => {
            abi.fetches(10);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x3, true);
            abi.setRegNz(&rt.r[1], 0xD);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x78);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 15;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        30 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[4] << 18);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 13;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 35;
        },
        32 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x3C);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 26;
        },
        33 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.r[7] = abi.read32(0x08042774);
            rt.cpuSub(null, rt.r[5], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 5;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_080420D0, 0x08042753)) return;
            continue :blk 21;
        },
        35 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xC);
            if (!math.divSigned32Call(0x0804266B)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 19;
        },
        else => unreachable,
    }
}

pub fn func_08042850() callconv(.c) void {
    if (!abi.enter(0x08042850)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x8;
            rt.r[2] = abi.read32(0x08042A34);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x3E, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x36, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x34, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x3A, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x3C, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08042A38);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08042A3C);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(0x08042A34);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write16(rt.r[0] +% 0x22, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x080428A9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08042A40);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011910, 0x080428AD)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_0801193C, 0x080428B1)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011968, 0x080428B5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x43, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x08042A44);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x28);
            abi.setRegNz(&rt.r[1], 0x4A);
            if (!battle.damage.resolveCombatStateCall(0x080428E7)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x43, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0x4B);
            if (!battle.damage.resolveCombatStateCall(0x080428F3)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(0x08042A34);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x44, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            abi.setRegNz(&rt.r[0], 0x44);
            if (!battle.damage.resolveCombatStateCall(0x0804290B)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x08042A48);
            abi.setRegNz(&rt.r[1], 0xD3);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08042A4C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xD8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08042925)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08042A50);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804292F)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(ui.legacy_wrap_2.func_08043C64, 0x08042937)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(12);
            rt.r[5] = abi.read32(0x08042A54);
            rt.r[1] = abi.read32(0x08042A58);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 7);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!hw.copyTileRectCall(0x0804294B)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08042A5C);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!hw.copyTileRectCall(0x08042959)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08042A60);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x12);
            abi.setRegNz(&rt.r[3], 0xE);
            if (!hw.copyTileRectCall(0x08042967)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x08042A64);
            abi.setRegNz(&rt.r[1], 0xD0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08042975)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x08042A44);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x38);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(low_peel_4.func_08042284, 0x08042989)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8A);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0xD);
            if (!abi.call(ui.legacy_wrap_2.func_080422EC, 0x0804299D)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0xE);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(low_peel_12.func_080498C4, 0x080429A9)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08042A68);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080429B5)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x60);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080429BF)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 28;
        },
        28 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08042A34);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x7, true);
            continue :blk 30;
        },
        30 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08042A6C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[5] << 17);
            rt.r[2] = abi.read32(0x08042A70);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x080429ED)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 28;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080429FB)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x080429FF)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x08042A03)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011834, 0x08042A07)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(15);
            rt.r[1] = rt.r[13] +% 0x4;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08042A74);
            rt.r[0] = rt.r[13] +% 0x4;
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x08042A78);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08042A7C);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            if (!abi.call(low_peel_8.func_080423E8, 0x08042A21)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_080420D0, 0x08042A25)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.setRegNz(&rt.r[1], 0xC);
            if (!abi.call(clusters_low.func_08041F54, 0x08042A2D)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn func_08042B7C() callconv(.c) void {
    if (!abi.enter(0x08042B7C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(0x08042BE4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x3C);
            abi.setRegNz(&rt.r[3], 0x3C);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08042BE4);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x38);
            rt.r[3] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x3C, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0xE);
            if (!abi.call(low_peel_12.func_08049998, 0x08042C39)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(low_peel_8.func_08042374, 0x08042B9F)) return;
            continue :blk 1;
        },
        6 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08042BE8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0xCC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08042D5C);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x3C);
            if (!math.modSigned32Call(0x08042C49)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x88);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(low_peel_8.func_08042464, 0x08042C31)) return;
            continue :blk 4;
        },
        11 => {
            abi.fetches(4);
            abi.write16(rt.r[4] +% 0x3E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 14;
        },
        12 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x22);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x43, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[2] +% 0x22);
            abi.setRegNz(&rt.r[3], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(8);
            rt.r[5] = abi.read32(0x08042D5C);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            abi.write16(rt.r[2] +% 0x22, @truncate(rt.r[3]));
            continue :blk 21;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x22);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x22, @truncate(rt.r[0]));
            continue :blk 21;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x43, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 22;
        },
        18 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            continue :blk 22;
        },
        19 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modSigned32Call(0x08042C65)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08042BFC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 24;
        },
        22 => {
            abi.fetches(6);
            abi.write16(rt.r[2] +% 0x22, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08042D5C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 24;
        },
        23 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08042D60);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 17);
            rt.r[3] = abi.read32(0x08042D64);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08042C79)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(7);
            abi.write16(rt.r[1] +% 0x38, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x1);
            if (!sound.playSfxCall(0x67, 0x08042C29)) return;
            continue :blk 7;
        },
        25 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        28 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x08042D5C);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x34);
            abi.setRegNz(&rt.r[3], 0x34);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        29 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x34, @truncate(rt.r[0]));
            continue :blk 30;
        },
        30 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x38);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 33;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x34, @truncate(rt.r[0]));
            continue :blk 32;
        },
        32 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x36);
            abi.setRegNz(&rt.r[3], 0x36);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        33 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x36, @truncate(rt.r[0]));
            continue :blk 28;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x36, @truncate(rt.r[0]));
            continue :blk 35;
        },
        35 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x54);
            rt.r[1] = abi.read16(rt.r[1] +% 0x34);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[4] = abi.read32(0x08042D68);
            rt.r[3] = abi.read32(0x08042D6C);
            abi.setRegNz(&rt.r[1], 0x85);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08042CDB)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x36);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x08042D70);
            abi.setRegNz(&rt.r[1], 0x85);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08042CEF)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08042D74);
            rt.r[3] = abi.read32(0x08042D78);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], 0x4E);
            if (!hw.drawDispatchCall(0x08042D05)) return;
            continue :blk 40;
        },
        39 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08042D84);
            rt.r[0] = abi.read32(0x08042D5C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xAC);
            abi.setRegNz(&rt.r[1], 0x70);
            abi.setRegNz(&rt.r[3], 0x38);
            if (!abi.call(hw.func_080422C4, 0x08042D51)) return;
            continue :blk 41;
        },
        40 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[0] << 5);
            abi.setRegNz(&rt.r[2], 0x3E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        41 => {
            abi.fetches(4);
            if (!abi.call(low_peel_8.func_080427D0, 0x08042D55)) return;
            continue :blk 44;
        },
        42 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 43;
        },
        43 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modSigned32Call(0x08042D23)) return;
            continue :blk 45;
        },
        44 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        45 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[1] = abi.read32(0x08042D7C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read32(0x08042D80);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08042D35)) return;
            continue :blk 39;
        },
        else => unreachable,
    }
}

pub fn func_08043A7C() callconv(.c) void {
    if (!abi.enter(0x08043A7C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x08043BD8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x78);
            if (!math.modUnsigned32Call(0x08043A91)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modSigned32Call(0x08043A9F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08043BDC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 17);
            abi.setRegNz(&rt.r[2], 0x9C);
            abi.setRegNz(&rt.r[2], rt.r[2] << 18);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08043AB5)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08043BE0);
            rt.r[3] = abi.read32(0x08043BE4);
            if (!hw.drawDispatchCall(0x08043ACF)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08043BE8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08043BE8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x08043AE3)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(8);
            rt.r[6] = abi.read32(0x08043BF0);
            rt.r[5] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08043C5C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 15);
            rt.r[1] = abi.read32(0x08043BEC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xFC);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08043AF5)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08043BF4);
            rt.r[0] = abi.read32(0x08043BD8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            if (!math.divUnsigned32Call(0x08043B5D)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x20);
            rt.r[2] = rt.sext16(abi.read16(rt.r[5] +% rt.r[4]));
            rt.r[1] = abi.read32(0x08043C04);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x37, true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(11);
            rt.r[0] = abi.read16(rt.r[1] +% 0x32);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], 0x34);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(map.legacy_wrap.func_08020414, 0x08043C27)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(13);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x20);
            rt.r[2] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            rt.r[1] = abi.read32(0x08043C60);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x37, true);
            rt.r[0] = abi.read16(rt.r[3] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 21;
        },
        17 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x08043BF0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        18 => {
            abi.fetches(27);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[0] = abi.read16(rt.r[5] +% 0x32);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 6);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[5] = abi.read16(rt.r[5] +% 0x34);
            rt.r[3] = abi.read32(0x08043BF8);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08043BFC);
            rt.r[3] = abi.read32(0x08043C00);
            if (!hw.drawDispatchCall(0x08043B8F)) return;
            continue :blk 14;
        },
        19 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08043BF4);
            rt.r[0] = abi.read32(0x08043BD8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            if (!math.divUnsigned32Call(0x08043BB1)) return;
            continue :blk 24;
        },
        20 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        21 => {
            abi.fetches(15);
            rt.r[0] = abi.read16(rt.r[3] +% 0x32);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read16(rt.r[3] +% 0x34);
            rt.r[4] = abi.read16(rt.r[3] +% 0x36);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(map.legacy_wrap.func_08020414, 0x08043C57)) return;
            continue :blk 20;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x08043BF0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x38);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[2], 0x3);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x32);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read16(rt.r[5] +% 0x34);
            rt.r[4] = abi.read16(rt.r[5] +% 0x36);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[4], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08043BFC);
            rt.r[3] = abi.read32(0x08043C00);
            if (!hw.drawDispatchCall(0x08043BD7)) return;
            continue :blk 29;
        },
        25 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write16(rt.r[1] +% 0x38, @truncate(rt.r[0]));
            continue :blk 26;
        },
        26 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x38, @truncate(rt.r[0]));
            continue :blk 28;
        },
        28 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x3A);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 32;
        },
        29 => {
            abi.fetches(3);
            continue :blk 20;
        },
        30 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            continue :blk 31;
        },
        31 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 23;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn func_080443D8() callconv(.c) void {
    if (!abi.enter(0x080443D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[5] = abi.read32(0x0804443C);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08044440);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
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
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044540);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0804462C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x26);
            rt.r[1] = abi.read16(rt.r[1] +% 0x20);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(low_peel_18.func_08043008, 0x08044621)) return;
            continue :blk 10;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            rt.r[0] = abi.read32(0x08044444);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            rt.r[0] = abi.read32(0x08044494);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x37, true);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        8 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xCC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[3] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 15;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 16;
        },
        10 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        11 => {
            abi.fetches(3);
            continue :blk 10;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(low_peel_5.func_080443AC, 0x0804441D)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(3);
            continue :blk 10;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(low_peel_5.func_080443AC, 0x0804447D)) return;
            continue :blk 18;
        },
        15 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[6] = abi.read32(0x08044544);
            continue :blk 19;
        },
        16 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x080445CF)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[2] = abi.read16(rt.r[1] +% 0x20);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        18 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[6], 0x1);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x1, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x26);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_08043EB8, 0x0804450D)) return;
            continue :blk 25;
        },
        20 => {
            abi.fetches(10);
            rt.r[5] = abi.read32(0x0804462C);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x24, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08044638);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!proc.killProcByCallbackCall(0x080445DF)) return;
            continue :blk 26;
        },
        21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 27;
        },
        22 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08044460);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        23 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 30;
        },
        24 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 30;
        },
        25 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08044548);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x88);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        26 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804463C);
            if (!proc.killProcByCallbackCall(0x080445E5)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            continue :blk 34;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x20);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 35;
        },
        29 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_08043E80, 0x080444E5)) return;
            continue :blk 36;
        },
        30 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080444EC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[3] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read16(rt.r[2] +% 0x26);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        31 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08044544);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x4);
            if (!abi.call(low_peel_5.func_080443AC, 0x0804452D)) return;
            continue :blk 39;
        },
        32 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08044628);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(low_peel_5.func_080443AC, 0x0804455F)) return;
            continue :blk 40;
        },
        33 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x080445ED)) return;
            continue :blk 41;
        },
        34 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3E, true);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 29;
        },
        35 => {
            abi.fetches(4);
            abi.write16(rt.r[2] +% 0x20, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            continue :blk 34;
        },
        36 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_08043EB8, 0x080444E9)) return;
            continue :blk 42;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[4], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x080444EC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x26);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 43;
        },
        39 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        40 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        41 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044640);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        42 => {
            abi.fetches(3);
            continue :blk 9;
        },
        43 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(rt.r[2] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 35;
        },
        44 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 45;
        },
        45 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0804454C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            abi.setRegNz(&rt.r[1], 0x2);
            continue :blk 50;
        },
        46 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 47;
        },
        47 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0804462C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3D, true);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 50;
        },
        48 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08044634);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(low_peel_13.func_0806AC44, 0x08044607)) return;
            continue :blk 49;
        },
        49 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            if (!abi.call(low_peel_12.func_08043478, 0x0804460F)) return;
            continue :blk 51;
        },
        50 => {
            abi.fetches(19);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(0x0804462C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x1E);
            rt.r[0] = abi.read16(rt.r[1] +% 0x20);
            rt.cpuSub(&rt.r[2], rt.r[3], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x08044630);
            rt.r[3] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x20, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[2]));
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            if (!abi.call(low_peel_11.func_08038E10, 0x08044593)) return;
            continue :blk 52;
        },
        51 => {
            abi.fetches(4);
            if (!abi.call(low_peel_12.func_080435A8, 0x08044613)) return;
            continue :blk 5;
        },
        52 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 54;
        },
        53 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.r[0] = abi.read32(0x08044634);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 56;
            }
            continue :blk 55;
        },
        54 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 53;
        },
        55 => {
            abi.fetches(3);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 56;
        },
        56 => {
            abi.fetches(4);
            if (!abi.call(low_peel_5.func_08043E80, 0x080445BB)) return;
            continue :blk 57;
        },
        57 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[6], 0x1);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn func_0804473C() callconv(.c) void {
    if (!abi.enter(0x0804473C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[0] = abi.read32(0x08044850);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[5] +% 0x32);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read16(rt.r[5] +% 0x34);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[1] = abi.read16(rt.r[5] +% 0x26);
            rt.r[8] = rt.r[1];
            rt.r[0] = abi.read32(0x08044854);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[7] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[8], rt.r[7], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(11);
            rt.r[4] = abi.read16(rt.r[5] +% 0x36);
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x08044779)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.r[8] = rt.r[7];
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xFA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!math.divSigned32Call(0x08044787)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.r[1] = rt.r[8];
            if (!math.divSigned32Call(0x08044799)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x080447A1)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[5], rt.r[3] << 16);
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[7], 16));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.r[2] = abi.read32(0x08044858);
            rt.r[3] = abi.read32(0x0804485C);
            if (!hw.drawDispatchCall(0x080447C7)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        15 => {
            abi.fetches(15);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read32(0x08044860);
            rt.cpuSub(&rt.r[2], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x0804485C);
            if (!hw.drawDispatchCall(0x0804480B)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044864);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08044850);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.r[4] = abi.read16(rt.r[2] +% 0x26);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read32(0x08044854);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        19 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], 0x32);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.r[3] = abi.read16(rt.r[2] +% 0x34);
            rt.r[4] = abi.read16(rt.r[2] +% 0x36);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08044868);
            rt.r[3] = abi.read32(0x0804485C);
            if (!hw.drawDispatchCall(0x08044843)) return;
            continue :blk 18;
        },
        else => unreachable,
    }
}

pub fn func_080448B0() callconv(.c) void {
    if (!abi.enter(0x080448B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x8;
            rt.r[1] = abi.read32(0x080449C0);
            rt.r[5] = abi.read32(0x080449C4);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x080449C8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080449C8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x080449CC);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(16);
            rt.r[4] = abi.read32(0x080449C4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x38);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(0x080449F4);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[5] = abi.read32(0x080449D0);
            rt.r[3] = abi.read32(0x080449F8);
            abi.setRegNz(&rt.r[1], 0x30);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x08044961)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0xA3, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x080449D0);
            rt.r[3] = abi.read32(0x080449D4);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x70);
            if (!hw.drawDispatchCall(0x080448ED)) return;
            continue :blk 10;
        },
        6 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x080449E0);
            rt.r[3] = abi.read32(0x080449E4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x0804490B)) return;
            continue :blk 11;
        },
        7 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = abi.read32(0x080449FC);
            abi.setRegNz(&rt.r[1], 0x30);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!hw.drawDispatchCall(0x08044975)) return;
            continue :blk 4;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_2.func_0803EFCC, 0x0804497F)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08044AB0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x8D);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 13;
        },
        10 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x080449D8);
            rt.r[3] = abi.read32(0x080449DC);
            abi.setRegNz(&rt.r[0], 0x1A);
            abi.setRegNz(&rt.r[1], 0x74);
            if (!hw.drawDispatchCall(0x080448F9)) return;
            continue :blk 14;
        },
        11 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x080449E8);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x90);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08044917)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08044AB4);
            rt.r[3] = abi.read32(0x08044AB8);
            abi.setRegNz(&rt.r[0], 0x90);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!hw.drawDispatchCall(0x08044A1B)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(low_peel_12.func_08044F44, 0x080448FD)) return;
            continue :blk 6;
        },
        15 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x080449EC);
            rt.r[3] = abi.read32(0x080449F0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            if (!hw.drawDispatchCall(0x08044923)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080449C4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8D);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 19;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x60);
            abi.setRegNz(&rt.r[1], 0x7);
            if (!abi.call(low_peel_12.func_08049998, 0x08044A23)) return;
            continue :blk 20;
        },
        18 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x20);
            rt.r[3] = abi.read16(rt.r[0] +% 0x26);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x47);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(low_peel_12.func_08043D2C, 0x08044939)) return;
            continue :blk 21;
        },
        19 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x080449C0);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x98);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080449A1)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08044ABC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        21 => {
            abi.fetches(4);
            if (!abi.call(low_peel_12.func_08043680, 0x0804493D)) return;
            continue :blk 1;
        },
        22 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], 0xB0);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080449AB)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0xA3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 24;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        25 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[0], 0xC8);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080449B5)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08044AB0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 28;
        },
        27 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x3);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[1], 0x10);
            if (!abi.call(battle.combat_flow.drawHudAltDecimalDigits, 0x080449BF)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08044AC0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 24;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(3);
            continue :blk 13;
        },
        30 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_4.func_0803F080, 0x08044A4F)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 19);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x20, true);
            rt.r[0] = abi.read32(0x08044AC4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x08044A63)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08044AC8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read32(0x08044ACC);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08044A75)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x08044AD0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] = abi.read32(0x08044AD4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 24;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x08044AD8);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x86);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x19, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xE8);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[2] = abi.read32(0x08044ADC);
            rt.r[3] = abi.read32(0x08044AE0);
            if (!hw.drawDispatchCall(0x08044AA9)) return;
            continue :blk 24;
        },
        else => unreachable,
    }
}

pub fn func_08045308() callconv(.c) void {
    if (!abi.enter(0x08045308)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x4, true);
            rt.r[2] = abi.read32(0x08045354);
            abi.setRegNz(&rt.r[3], 0xE0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!hw.drawDispatchCall(0x08045333)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[1] = rt.r[8];
            rt.cpuSub(null, rt.r[1], 0x8, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08045474);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08045375)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x08045358);
            rt.r[0] = abi.read32(0x0804535C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x0804534F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x20);
            continue :blk 6;
        },
        6 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x55, true);
            rt.r[4] = abi.read32(0x08045478);
            rt.r[1] = abi.read32(0x0804547C);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x08045391)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 22));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x08045480);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1A);
            if (!hw.drawDispatchCall(0x080453A3)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x38, true);
            rt.r[2] = abi.read32(0x08045484);
            rt.r[3] = abi.read32(0x08045488);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x29);
            if (!hw.drawDispatchCall(0x080453B3)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x4, true);
            rt.r[9] = rt.r[3];
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[10] = rt.r[0];
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x58, true);
            abi.setRegNz(&rt.r[6], rt.r[0] << 16);
            continue :blk 10;
        },
        10 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read32(0x0804548C);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[8];
            rt.r[1] = abi.read32(0x08045490);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[3], rt.r[5] << 2);
            abi.setRegNz(&rt.r[2], 0xE4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            rt.r[1] = abi.read32(0x08045494);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[1], 0x38);
            rt.r[2] = abi.read32(0x08045498);
            if (!hw.drawDispatchCall(0x080453FD)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.r[0] = rt.r[9];
            rt.r[2] = abi.read32(0x0804549C);
            rt.r[3] = abi.read32(0x080454A0);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!hw.drawDispatchCall(0x08045415)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080454A4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            continue :blk 17;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[2], 0x5);
            if (!abi.call(map.legacy_wrap.func_08020414, 0x08045429)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x55);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(map.legacy_wrap.func_08020414, 0x08045543)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(8);
            rt.r[0] = rt.r[10];
            rt.r[2] = abi.read32(0x080454A8);
            rt.r[3] = abi.read32(0x080454AC);
            abi.setRegNz(&rt.r[1], 0x50);
            if (!hw.drawDispatchCall(0x08045435)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(8);
            rt.r[0] = rt.r[10];
            rt.r[2] = abi.read32(0x08045560);
            rt.r[3] = abi.read32(0x08045564);
            abi.setRegNz(&rt.r[1], 0x50);
            if (!hw.drawDispatchCall(0x0804554F)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x080454B0);
            rt.r[6] = abi.read32(0x080454B4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[10] = rt.r[0];
            rt.r[2] = abi.read32(0x080454B8);
            rt.r[9] = rt.r[2];
            continue :blk 22;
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
        22 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            rt.r[2] = abi.read32(0x080454BC);
            rt.r[0] = abi.read32(0x080454C0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[6] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            continue :blk 25;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            continue :blk 25;
        },
        25 => {
            abi.fetches(17);
            rt.r[0] +%= rt.r[10];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08045528);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(22);
            rt.r[5] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[1] +%= rt.r[9];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[4] << 3);
            rt.r[5] = abi.read32(0x0804552C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[5], true);
            rt.r[5] = abi.read32(0x08045530);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[2] = abi.read32(0x08045534);
            if (!hw.drawDispatchCall(0x08045511)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 29;
        },
        28 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            continue :blk 27;
        },
        29 => {
            abi.fetches(3);
            continue :blk 21;
        },
        else => unreachable,
    }
}

pub fn func_08046088() callconv(.c) void {
    if (!abi.enter(0x08046088)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x18;
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.r[10] = rt.r[0];
            rt.cpuSub(null, rt.r[9], rt.r[4], true);
            if (rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[10] = rt.r[0];
            rt.cpuSub(null, rt.r[9], rt.r[5], true);
            if (!rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0804621C);
            rt.r[0] = abi.read32(0x08046220);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            rt.r[1] = rt.r[10];
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            continue :blk 7;
        },
        4 => {
            abi.fetches(11);
            rt.r[0] = rt.r[9];
            rt.r[13] +%= 0x18;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(3);
            continue :blk 4;
        },
        6 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0804612C);
            rt.r[1] = abi.read32(0x08046130);
            rt.r[4] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[12] = rt.r[0];
            rt.r[3] = rt.r[10];
            abi.write32(rt.r[13] +% 0x10, rt.r[3]);
            rt.r[8] = rt.r[5];
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[7], rt.r[0] << 16);
            continue :blk 8;
        },
        7 => {
            abi.fetches(17);
            rt.r[7] = abi.read32(0x08046224);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[5] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x08046134);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[3] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(7);
            rt.r[5] = abi.read8(rt.r[1] +% 0x7);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[3], true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 7;
            }
            continue :blk 4;
        },
        11 => {
            abi.fetches(12);
            rt.r[3] = abi.read8(rt.r[1] +% 0x7);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[1] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[6], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], rt.r[8], true);
            if (!rt.CPU_C) {
                continue :blk 8;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(rt.r[13] +% 0x14);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if (rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[2], rt.r[7] >> 16);
            rt.r[4] = abi.read32(rt.r[13] +% 0x10);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 15;
        },
        17 => {
            abi.fetches(3);
            continue :blk 4;
        },
        18 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0804621C);
            rt.r[1] = abi.read32(0x08046220);
            rt.r[4] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[5] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.r[12] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[7], rt.r[0] << 16);
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            continue :blk 4;
        },
        20 => {
            abi.fetches(4);
            rt.r[0] = rt.r[10];
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 22;
        },
        21 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08046224);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[3] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(12);
            rt.r[3] = abi.read8(rt.r[1] +% 0x7);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[1] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[6], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], rt.r[12], true);
            if (!rt.CPU_C) {
                continue :blk 21;
            }
            continue :blk 10;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(8);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            continue :blk 4;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 28;
        },
        28 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], rt.r[7] >> 16);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[5], true);
            if (rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 22;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(5);
            rt.r[5] = abi.read32(0x08046224);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 32;
        },
        31 => {
            abi.fetches(3);
            continue :blk 4;
        },
        32 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(8);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            continue :blk 10;
        },
        35 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 32;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(3);
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn func_0804662C() callconv(.c) void {
    if (!abi.enter(0x0804662C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(26);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[7] +% 0x28, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x22, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write8(rt.r[7] +% 0x1E, @truncate(rt.r[0]));
            abi.write8(rt.r[7] +% 0x1F, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x20);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[10] = rt.r[1];
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[5], 0xAB);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x43);
            if (!battle.damage.resolveCombatStateCall(0x0804665D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], 0x44);
            if (!battle.damage.resolveCombatStateCall(0x08046669)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x080467E4);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xAC);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!abi.call(low_peel_8.func_080465C8, 0x08046675)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x6, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5);
            if (!battle.damage.resolveCombatStateCall(0x0804667F)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x6);
            if (!battle.damage.resolveCombatStateCall(0x0804668F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x7);
            if (!battle.damage.resolveCombatStateCall(0x0804669D)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x16);
            if (!battle.damage.resolveCombatStateCall(0x080466AB)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x31);
            if (!battle.damage.resolveCombatStateCall(0x080466B9)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x19);
            if (!battle.damage.resolveCombatStateCall(0x080466C7)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x080467E8);
            rt.r[1] = abi.read32(0x080467EC);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x60);
            if (!dma.copyAutoAbiCall(0x080466D3)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x20, true);
            rt.r[1] = abi.read32(0x080467F0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.copyAutoAbiCall(0x080466DF)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x080467F4);
            rt.r[1] = abi.read32(0x080467F8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.copyAutoAbiCall(0x080466EB)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080467FC);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x40);
            if (!dma.copyAutoAbiCall(0x080466F5)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(0x08046800);
            rt.r[3] = abi.read32(0x08046804);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 5);
            rt.r[5] = abi.read32(0x08046808);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0804670B)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(0x0804680C);
            rt.r[6] = abi.read32(0x08046810);
            rt.r[8] = rt.r[6];
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[9] = rt.r[0];
            rt.r[3] = abi.read32(0x080467E4);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08046814);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08046733)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(10);
            rt.r[6] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[6] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08046743)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xCC, true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xA8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08046755)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08046804);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xB0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08046767)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(16);
            rt.r[3] = abi.read8(rt.r[7] +% 0x1F);
            rt.r[2] = rt.r[10];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 20);
            abi.setRegNz(&rt.r[3], 0xE8);
            abi.setRegNz(&rt.r[3], rt.r[3] << 14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08046818);
            rt.r[3] = abi.read32(0x0804681C);
            abi.setRegNz(&rt.r[0], 0xE);
            if (!hw.drawDispatchCall(0x08046783)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08046789)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011910, 0x0804678D)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011968, 0x08046791)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08046820);
            rt.r[1] = abi.read32(0x08046824);
            rt.r[2] = abi.read32(0x08046828);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x080467A1)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            rt.r[1] = abi.read8(rt.r[7] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_18.func_08045AC8, 0x080467A9)) return;
            continue :blk 24;
        },
        24 => {
            abi.fetches(24);
            rt.r[2] = abi.read32(0x0804682C);
            rt.r[3] = abi.read32(0x08046830);
            rt.r[4] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[5] = abi.read32(0x080467E4);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!sprite_anim.spawnSpriteAnimCall(0x080467D5)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x21, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            rt.r[3] = abi.read8(rt.r[7] +% 0x1F);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            continue :blk 28;
        },
        27 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            continue :blk 28;
        },
        28 => {
            abi.fetches(13);
            rt.r[6] = abi.read32(0x080468B0);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimExCall(0x0804684F)) return;
            continue :blk 29;
        },
        29 => {
            abi.fetches(10);
            rt.r[3] = abi.read32(0x080468B4);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x11);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x0804685F)) return;
            continue :blk 30;
        },
        30 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x13);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimExCall(0x08046873)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x080468B8);
            rt.r[0] = abi.read32(0x080468BC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x1B);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimExCall(0x08046891)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(low_peel_18.func_0804625C, 0x08046897)) return;
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0804689B)) return;
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x0804689F)) return;
            continue :blk 35;
        },
        35 => {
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

pub fn func_08046948() callconv(.c) void {
    if (!abi.enter(0x08046948)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = abi.read32(0x08046988);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080469D4);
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
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1F);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1F);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x21, true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08046A48);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        5 => {
            abi.fetches(3);
            continue :blk 11;
        },
        6 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0x1F, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_2.func_080468C0, 0x08046971)) return;
            continue :blk 12;
        },
        7 => {
            abi.fetches(3);
            continue :blk 11;
        },
        8 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[4] +% 0x1F, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_2.func_080468C0, 0x080469C9)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08046A9C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        11 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        12 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1F);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        13 => {
            abi.fetches(5);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x5, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        14 => {
            abi.fetches(3);
            continue :blk 11;
        },
        15 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1F);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        16 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x20, true);
            rt.r[5] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[6] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[6], 0x6, true);
            rt.cpuSub(null, rt.r[5], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 24;
        },
        17 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08046AC8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 27;
        },
        19 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x1F);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        20 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 30;
        },
        21 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 30;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[4] +% 0x1F, @truncate(rt.r[5]));
            continue :blk 31;
        },
        23 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x6, true);
            abi.write8(rt.r[4] +% 0x1F, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            continue :blk 31;
        },
        24 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[7], 0x1);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1F);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        25 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        26 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08046AF8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        27 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 29;
        },
        28 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x0804699F)) return;
            continue :blk 1;
        },
        30 => {
            abi.fetches(10);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1F);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x5, true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        31 => {
            abi.fetches(6);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x67, 0x08046A5D)) return;
            continue :blk 10;
        },
        32 => {
            abi.fetches(6);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.write8(rt.r[4] +% 0x1F, @truncate(rt.r[0]));
            continue :blk 40;
        },
        33 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x6, true);
            abi.write8(rt.r[4] +% 0x1F, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6, true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 40;
        },
        34 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 41;
        },
        35 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 41;
        },
        36 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        37 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08046B4C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        38 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 46;
        },
        39 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        40 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08046AB1)) return;
            continue :blk 17;
        },
        41 => {
            abi.fetches(7);
            abi.write8(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_2.func_080468C0, 0x08046AD9)) return;
            continue :blk 49;
        },
        42 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 50;
        },
        43 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 50;
        },
        44 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x21, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 51;
        },
        45 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 52;
        },
        46 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 48;
        },
        47 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            continue :blk 48;
        },
        48 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08046A11)) return;
            continue :blk 4;
        },
        49 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08046ADF)) return;
            continue :blk 26;
        },
        50 => {
            abi.fetches(7);
            abi.write8(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_2.func_080468C0, 0x08046B09)) return;
            continue :blk 53;
        },
        51 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08046B50);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[7], 0x1);
            if (!sound.playSfxCall(0x67, 0x08046B3B)) return;
            continue :blk 45;
        },
        52 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_08046564, 0x08046B45)) return;
            continue :blk 11;
        },
        53 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08046B0F)) return;
            continue :blk 37;
        },
        else => unreachable,
    }
}

pub fn func_08046E8C() callconv(.c) void {
    if (!abi.enter(0x08046E8C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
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
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[2]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(0x08046EC8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x28, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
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
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[10] = rt.r[0];
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08046FAC);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            abi.setRegNz(&rt.r[1], 0xE);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0xB);
            if (!hw.fillTileRectCall(0x08046F09)) return;
            continue :blk 12;
        },
        8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        9 => {
            abi.fetches(5);
            rt.r[1] = rt.r[10];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        10 => {
            abi.fetches(3);
            continue :blk 7;
        },
        11 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[10] = rt.r[1];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        12 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            rt.r[9] = rt.r[7];
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08046FB0);
            rt.r[8] = rt.r[1];
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[2] << 28);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[1], rt.r[5] << 17);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read32(0x08046FAC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2C, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], rt.r[5], true);
            rt.r[7] = abi.read32(0x08046FB4);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[7], true);
            rt.r[7] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 4);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[8];
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            if (!sprite_anim.spawnSpriteAnimCall(0x08046F4D)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08046FB8);
            rt.r[8] = rt.r[1];
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        18 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x5, true);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[2], true);
            abi.setRegNz(&rt.r[6], rt.r[0] << 5);
            abi.setRegNz(&rt.r[5], rt.r[1] << 5);
            continue :blk 19;
        },
        19 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[2] +%= rt.r[8];
            rt.r[1] = abi.read32(0x08046FAC);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 16);
            rt.cpuSub(null, rt.r[4], 0xA, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08046F93)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn func_08047064() callconv(.c) void {
    if (!abi.enter(0x08047064)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            abi.setRegNz(&rt.r[6], 0x4);
            rt.r[0] = abi.read32(0x0804717C);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x29, true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08047180);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x08047085)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xFA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            if (!math.divSigned32Call(0x08047093)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!math.divSigned32Call(0x080470A3)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08047184);
            if (!math.divSigned32Call(0x080470AB)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 20);
            abi.setRegNz(&rt.r[0], 0x76);
            abi.setRegNz(&rt.r[6], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], 0x2D);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[8] = rt.r[0];
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.r[2] = abi.read32(0x08047188);
            rt.r[3] = abi.read32(0x0804718C);
            if (!hw.drawDispatchCall(0x080470CD)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0xF);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[7]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        10 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read32(0x08047190);
            rt.cpuSub(&rt.r[2], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(0x0804718C);
            if (!hw.drawDispatchCall(0x080470FD)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 16));
            rt.r[2] = abi.read32(0x08047194);
            rt.r[3] = abi.read32(0x0804718C);
            if (!hw.drawDispatchCall(0x0804710B)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            rt.r[7] = abi.read32(0x0804717C);
            rt.r[6] = abi.read32(rt.r[7] +% 0x0);
            rt.r[5] = abi.read16(rt.r[6] +% 0x22);
            rt.cpuSub(null, rt.r[5], 0x1D, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0xE, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1E);
            continue :blk 17;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5);
            if (!math.divUnsigned32Call(0x0804712D)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 16;
        },
        18 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.write16(rt.r[6] +% 0x22, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08047198);
            abi.setRegNz(&rt.r[1], 0x25);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0804719C);
            rt.r[3] = abi.read32(0x080471A0);
            if (!hw.drawDispatchCall(0x0804714F)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x29, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x65, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0804719C);
            rt.r[3] = abi.read32(0x080471A0);
            abi.setRegNz(&rt.r[0], 0x75);
            if (!hw.drawDispatchCall(0x08047171)) return;
            continue :blk 22;
        },
        22 => {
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

pub fn func_08047694() callconv(.c) void {
    if (!abi.enter(0x08047694)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x8;
            rt.r[5] = abi.read32(0x080476B0);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08047794);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x08047779)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_0801833C, 0x080477A1)) return;
            continue :blk 8;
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
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            if (!abi.call(ui.legacy_wrap_2.func_08047210, 0x08047781)) return;
            continue :blk 13;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        9 => {
            abi.fetches(3);
            continue :blk 15;
        },
        10 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080476E8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        11 => {
            abi.fetches(3);
            continue :blk 18;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08047798);
            if (!abi.call(low_peel_6.func_08018400, 0x08047787)) return;
            continue :blk 21;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080477B8);
            if (!abi.call(low_peel_6.func_08018400, 0x080477AD)) return;
            continue :blk 22;
        },
        15 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08047818);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        16 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x080476D7)) return;
            continue :blk 25;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 26;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 15;
        },
        19 => {
            abi.fetches(3);
            continue :blk 27;
        },
        20 => {
            abi.fetches(3);
            continue :blk 15;
        },
        21 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 15;
        },
        22 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080477BC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080477B5)) return;
            continue :blk 28;
        },
        23 => {
            abi.fetches(4);
            if (!abi.call(low_peel_12.func_080475C8, 0x080477F9)) return;
            continue :blk 29;
        },
        24 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_080471C8, 0x080476DB)) return;
            continue :blk 30;
        },
        26 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x08047754);
            rt.r[0] = abi.read32(0x08047758);
            abi.setRegNz(&rt.r[3], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(ui.legacy_wrap_2.func_080471C8, 0x08047711)) return;
            continue :blk 31;
        },
        27 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x1E);
            if (!abi.call(ui.legacy_wrap_1.func_080471A4, 0x080477CD)) return;
            continue :blk 32;
        },
        28 => {
            abi.fetches(3);
            continue :blk 24;
        },
        29 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x1E);
            rt.r[3] = abi.read16(rt.r[0] +% 0x20);
            rt.cpuSub(&rt.r[1], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 20);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(low_peel_8.func_08046FFC, 0x08047811)) return;
            continue :blk 24;
        },
        30 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080476EC);
            if (!abi.call(low_peel_6.func_08018400, 0x080476E1)) return;
            continue :blk 33;
        },
        31 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            if (!abi.call(ui.legacy_wrap_1.func_080471F8, 0x08047719)) return;
            continue :blk 34;
        },
        32 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x20);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(func_08046E8C, 0x080477E3)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x080476F0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 22;
        },
        34 => {
            abi.fetches(3);
            continue :blk 36;
        },
        35 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 15;
        },
        36 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0804775C);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[2], 0x5);
            abi.setRegNz(&rt.r[3], 0xB);
            if (!hw.fillTileRectCall(0x0804772F)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08047733)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            if (!abi.call(map.cursor_fog.openTileInfoScreenOrMapTiles, 0x08047739)) return;
            continue :blk 39;
        },
        39 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08047760);
            if (!abi.call(func_080392A4, 0x0804773F)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(4);
            if (!abi.call(battle.legacy_wrap.func_080226A4, 0x08047743)) return;
            continue :blk 41;
        },
        41 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!sound.playSfxCall(0x71, 0x08047753)) return;
            continue :blk 42;
        },
        42 => {
            abi.fetches(3);
            continue :blk 15;
        },
        else => unreachable,
    }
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
            if (!abi.call(low_peel_5.func_080478EC, 0x080485AF)) return;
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
            if (!abi.call(low_peel_8.func_080382A8, 0x0804876D)) return;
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
            if (!abi.call(low_peel_1.func_080137C0, 0x080493B5)) return;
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
            if (!abi.call(state.func_08038260, 0x0804A783)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804A7F8);
            if (!abi.call(low_peel_2.func_0803826C, 0x0804A789)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0804A7FC);
            if (!abi.call(low_peel_14.func_08010D00, 0x0804A78F)) return;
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
            if (!abi.call(low_peel_3.func_08011910, 0x0804A7A3)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_0801193C, 0x0804A7A7)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(low_peel_3.func_08011968, 0x0804A7AB)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(ai_actions.clearAiMapOverlayBuffer, 0x0804A7AF)) return;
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
            if (!abi.call(low_peel_1.func_08011824, 0x0804A8F5)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011834, 0x0804A8F9)) return;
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
            if (!abi.call(low_peel_3.func_0800FBEC, 0x0804B6FF)) return;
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
            if (!abi.call(low_peel_3.func_0800FBEC, 0x0804B723)) return;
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
