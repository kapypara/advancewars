//! Shared low-ROM cluster helpers migrated out of legacy/.

const std = @import("std");
const rt = @import("runtime");
const abi = @import("abi.zig");
const ai = @import("ai.zig");
const battle = @import("battle.zig");
const bios = @import("bios.zig");
const campaign = @import("campaign.zig");
const co = @import("co.zig");
const crt = @import("crt.zig");
const dispatch = @import("dispatch.zig");
const dma = @import("dma.zig");
const hal = @import("hal.zig");
const hw = @import("hw.zig");
const link = @import("link.zig");
const map = @import("map.zig");
const math = @import("math.zig");
const mem = @import("mem.zig");
const menu = @import("menu.zig");
const proc = @import("proc.zig");
const save_flash = @import("save_flash.zig");
const sound = @import("sound.zig");
const sprite_anim = @import("sprite_anim.zig");
const state = @import("state.zig");
const turn = @import("turn.zig");
const types = @import("types.zig");
const ui = @import("ui.zig");
const unit = @import("unit.zig");

pub fn pushRegs(comptime regs: []const u5) void {
    inline for (0..regs.len) |i| {
        const idx = regs[regs.len - 1 - i];
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[idx]);
    }
}

pub fn popRegsSeq(comptime regs: []const u5) void {
    inline for (regs, 0..) |r, idx| {
        rt.r[r] = if (idx == 0) rt.bus_read32(rt.r[13]) else rt.bus_read32s(rt.r[13]);
        rt.r[13] +%= 4;
    }
}

pub fn popReturnTo(comptime reg: u5) void {
    rt.r[reg] = abi.popReg();
    rt.r[15] = rt.r[reg];
    rt.recompReturn(rt.r[reg]);
}

pub fn stmRegs(comptime base: u5, comptime regs: []const u5) void {
    var addr: u32 = rt.r[base];
    inline for (regs) |r| {
        abi.write32(addr, rt.r[r]);
        addr +%= 4;
    }
    rt.r[base] = addr;
}

pub fn ldmRegs(comptime base: u5, comptime regs: []const u5) void {
    var addr: u32 = rt.r[base];
    inline for (regs, 0..) |r, idx| {
        rt.r[r] = if (idx == 0) rt.bus_read32(addr) else rt.bus_read32s(addr);
        addr +%= 4;
    }
    rt.r[base] = addr;
}

pub fn zeroExt16(comptime reg: u5) void {
    abi.setRegNz(&rt.r[reg], rt.r[reg] << 16);
    abi.setRegNz(&rt.r[reg], rt.r[reg] >> 16);
}

pub fn signExt16(comptime reg: u5) void {
    abi.setRegNz(&rt.r[reg], rt.r[reg] << 16);
    abi.setRegNz(&rt.r[reg], rt.asrConst(rt.r[reg], 16));
}

pub fn zeroExt8(comptime reg: u5) void {
    abi.setRegNz(&rt.r[reg], rt.r[reg] << 24);
    abi.setRegNz(&rt.r[reg], rt.r[reg] >> 24);
}

pub fn signExt8(comptime reg: u5) void {
    abi.setRegNz(&rt.r[reg], rt.r[reg] << 24);
    abi.setRegNz(&rt.r[reg], rt.asrConst(rt.r[reg], 24));
}

pub fn negNzcv(comptime reg: u5, val: u32) void {
    rt.cpuSub(&rt.r[reg], 0, val, true);
}

pub fn popReturnFetches4(addr: u32) void {
    if (!abi.enter(addr)) return;
    abi.fetches(4);
    popReturnTo(0);
}

pub fn run0800F8FC(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(5);
        rt.cpuSub(null, rt.r[7], 0x60, true);
        abi.setRegNz(&rt.r[0], rt.r[0] << 12);
        rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[4], true);
    }
    abi.fetches(7);
    abi.setRegNz(&rt.r[1], rt.r[0] << 8);
    rt.cpu_undefined(0xED38);
    abi.setRegNz(&rt.r[7], 0);
    abi.setRegNz(&rt.r[7], rt.r[7] << 7);
    abi.setRegNz(&rt.r[0], rt.r[0]);
    hw.func_0800F90C();
}

pub fn run08070506() void {
    abi.fetches(3);
    abi.setRegNz(&rt.r[0], rt.r[0] << 12);
    ui.text.func_08070508();
}

pub fn run08070502(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(3);
        abi.setRegNz(&rt.r[0], rt.r[0]);
    }
    abi.fetches(3);
    rt.cpuAdd(&rt.r[0], rt.r[3], 0x4, true);
    run08070506();
}

pub fn run0801A78A() void {
    abi.fetches(5);
    popRegsSeq(&.{ 4, 5 });
    popReturnTo(0);
}

pub fn run0801A784() void {
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0x0);
    if (!abi.call(co.func_0801B2B8, 0x0801A78B)) return;
    run0801A78A();
}

pub fn run080700EE(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(8);
        abi.setRegNz(&rt.r[0], rt.r[0] << 12);
        stmRegs(0, &.{ 2, 5, 7 });
        abi.setRegNz(&rt.r[2], 0);
        abi.setRegNz(&rt.r[2], rt.r[6] << 14);
        abi.setRegNz(&rt.r[0], rt.r[0]);
        abi.setRegNz(&rt.r[6], rt.r[7] << 14);
    }
    abi.fetches(3);
    abi.setRegNz(&rt.r[0], rt.r[0]);
    ui.text.func_080700FC();
}

pub fn run08041F0C(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(4);
        pushRegs(&.{ 6, 14 });
        abi.setRegNz(&rt.r[6], 0);
    }
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08041F1C);
    if (!proc.killProcByCallbackCall(0x08041F19)) return;
    abi.fetches(4);
    popReturnTo(0);
}

pub fn run08060602(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[5], 0x5A, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 22);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.r[4] +%= rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[0], rt.r[0]);
        },
        else => unreachable,
    }
}

pub fn run0800FB9C(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(12);
        pushRegs(&.{ 4, 5, 6, 14 });
        abi.copyRegFlags(&rt.r[4], rt.r[0]);
        abi.copyRegFlags(&rt.r[5], rt.r[1]);
        abi.copyRegFlags(&rt.r[6], rt.r[2]);
        zeroExt16(4);
        zeroExt16(5);
        if (!abi.call(sprite_anim.func_08014B3C, 0x0800FBB1)) return;
        abi.fetches(7);
        abi.copyRegFlags(&rt.r[0], rt.r[4]);
        abi.copyRegFlags(&rt.r[1], rt.r[5]);
        abi.copyRegFlags(&rt.r[2], rt.r[6]);
        if (!dma.copyOamOrTilesCall(0x0800FBBB)) return;
        abi.fetches(3);
        if (!abi.call(math.func_0807AD88, 0x0800FBBF)) return;
    }
    abi.fetches(3);
    abi.fetches(4);
    if (!abi.call(math.func_0807ADF0, 0x0800FBC3)) return;
    while (true) {
        abi.fetches(3);
    }
}

pub fn run08041F50(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(4);
        pushRegs(&.{ 4, 6, 14 });
        abi.setRegNz(&rt.r[6], 0);
    }
    abi.fetches(15);
    pushRegs(&.{ 4, 14 });
    abi.copyRegFlags(&rt.r[4], rt.r[0]);
    zeroExt16(4);
    rt.r[0] = abi.read32(0x08041F84);
    abi.setRegNz(&rt.r[1], rt.r[1] << 21);
    abi.setRegNz(&rt.r[2], 0x80);
    abi.setRegNz(&rt.r[2], rt.r[2] << 18);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
    abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08041F6F)) return;
    abi.fetches(9);
    rt.r[0] = abi.read32(0x08041F88);
    abi.setRegNz(&rt.r[4], rt.r[4] << 5);
    rt.r[1] = abi.read32(0x08041F8C);
    rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
    abi.copyRegFlags(&rt.r[1], rt.r[4]);
    if (!hw.syncDisplayRegCall(0x08041F7D)) return;
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    popReturnTo(0);
}

pub fn run080501DC(start_block: u32) void {
    blk: switch (start_block) {
        2 => {
            abi.fetches(6);
            zeroExt16(4);
            abi.copyRegFlags(&rt.r[0], rt.r[4]);
            abi.setRegNz(&rt.r[1], 0x57);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            if (!battle.damage.resolveCombatStateCall(0x08050203)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            abi.fetches(3);
            rt.r[4] = abi.popReg();
            abi.fetches(4);
            popReturnTo(0);
        },
        else => unreachable,
    }
}

pub fn run080703B0(start_block: u32) void {
    blk: switch (start_block) {
        1 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x4, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x10);
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x44, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.retLr();
        },
        else => unreachable,
    }
}

pub fn run080702FC(start_block: u32) void {
    if (start_block == 1) {
        abi.fetches(3);
        if (!abi.call(hw.clearWindowShadows, 0x08070305)) return;
    }
    abi.fetches(3);
    abi.fetches(50);
    rt.r[2] = abi.read32(0x08070364);
    abi.setRegNz(&rt.r[0], 0x3F);
    rt.r[1] = abi.read8(rt.r[2] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x80);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x2);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x4);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x8);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x10);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
    abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
    abi.setRegNz(&rt.r[0], 0x2);
    negNzcv(0, rt.r[0]);
    rt.r[1] = abi.read8(rt.r[2] +% 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x3);
    negNzcv(1, rt.r[1]);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x4, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    rt.cpuSub(&rt.r[1], rt.r[1], 0x8, true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08070368);
    abi.setRegNz(&rt.r[0], 0x20);
    rt.r[2] = abi.read8(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x0807036C);
    abi.setRegNz(&rt.r[0], 0x21);
    negNzcv(0, rt.r[0]);
    rt.r[2] = abi.read8(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.cpuAdd(&rt.r[4], rt.r[4], 0x42, true);
    abi.setRegNz(&rt.r[0], 0x42);
    abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
    rt.r[4] = abi.popReg();
    popReturnTo(0);
}

pub fn run08052368(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(8);
        abi.pushLr();
        rt.r[1] = abi.read32(0x08052378);
        abi.setRegNz(&rt.r[0], 0x0);
        abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
        if (!abi.call(ui.legacy_wrap_2.func_08073CA8, 0x08052375)) return;
        abi.fetches(4);
        popReturnTo(0);
        return;
    }
    if (start_block == 2) {
        abi.fetches(5);
        abi.setRegNz(&rt.r[6], 0xB2);
        abi.setRegNz(&rt.r[7], 0xFF);
        abi.setRegNz(&rt.r[7], rt.r[7] << 24);
    }
    // block 3..5
    abi.fetches(30);
    rt.r[3] = abi.read32(0x08078210);
    rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[3], true);
    rt.r[5] = abi.read8(rt.r[0] +% 0x0);
    rt.r[4] = abi.read32(0x08078214);
    abi.setRegNz(&rt.r[2], 0xF);
    abi.copyRegFlags(&rt.r[0], rt.r[5]);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    abi.setRegNz(&rt.r[0], rt.r[0] << 2);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
    abi.setRegNz(&rt.r[1], rt.r[5] >> 4);
    rt.r[5] = abi.read32(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[5], rt.armLsr(rt.r[5], rt.r[1] & 0xFF));
    rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
    rt.r[1] = abi.read8(rt.r[0] +% 0x0);
    abi.copyRegFlags(&rt.r[0], rt.r[1]);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    abi.setRegNz(&rt.r[0], rt.r[0] << 2);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
    abi.setRegNz(&rt.r[1], rt.r[1] >> 4);
    rt.r[0] = abi.read32(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[0], rt.armLsr(rt.r[0], rt.r[1] & 0xFF));
    rt.r[1] = rt.r[12];
    rt.r[4] = abi.read32(rt.r[1] +% 0x4);
    rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
    abi.copyRegFlags(&rt.r[1], rt.r[7]);
    if (!abi.call(hw.func_080775A0, 0x08078201)) return;
    abi.fetches(7);
    abi.copyRegFlags(&rt.r[1], rt.r[0]);
    rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
    abi.copyRegFlags(&rt.r[0], rt.r[4]);
    if (!abi.call(hw.func_080775A0, 0x0807820B)) return;
    abi.fetches(5);
    popRegsSeq(&.{ 4, 5, 6, 7 });
    popReturnTo(1);
}

pub fn run0801319C(start_block: u32) void {
    if (start_block == 0) {
        abi.fetches(14);
        pushRegs(&.{ 4, 5, 6, 14 });
        abi.copyRegFlags(&rt.r[4], rt.r[1]);
        zeroExt8(4);
        zeroExt8(2);
        rt.r[5] = abi.read32(0x080131D8);
        rt.r[6] = abi.read16(rt.r[5] +% 0x0);
        abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[4]));
        abi.copyRegFlags(&rt.r[1], rt.r[4]);
        if (!abi.call(proc.func_080130D0, 0x080131B5)) return;
        abi.fetches(12);
        rt.r[1] = abi.read32(0x080131DC);
        abi.setRegNz(&rt.r[0], rt.r[4] << 1);
        rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
        abi.setRegNz(&rt.r[0], rt.r[0] << 5);
        rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
        abi.setRegNz(&rt.r[1], 0x4);
        abi.write16(rt.r[0] +% 0x12, @truncate(rt.r[1]));
        abi.copyRegFlags(&rt.r[0], rt.r[4]);
        if (!abi.call(proc.func_080139D4, 0x080131C9)) return;
        abi.fetches(9);
        abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[6]));
        signExt8(4);
        abi.copyRegFlags(&rt.r[0], rt.r[4]);
        popRegsSeq(&.{ 4, 5, 6 });
        popReturnTo(1);
        return;
    }
    if (start_block == 3) {
        abi.fetches(3);
        rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
    }
    abi.fetches(10);
    abi.setRegNz(&rt.r[2], rt.r[0] << 9);
    abi.setRegNz(&rt.r[2], rt.r[2] >> 11);
    abi.setRegNz(&rt.r[0], 0x80);
    abi.setRegNz(&rt.r[0], rt.r[0] << 19);
    abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
    abi.copyRegFlags(&rt.r[0], rt.r[3]);
    if (!abi.call(bios.func_080796C4, 0x0801B841)) return;
    abi.fetches(4);
    popReturnTo(0);
}

pub fn run0804FE74(start_block: u32) void {
    blk: switch (start_block) {
        6 => {
            abi.fetches(4);
            abi.copyRegFlags(&rt.r[0], rt.r[4]);
            abi.copyRegFlags(&rt.r[1], rt.r[5]);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_08013744, 0x0804FEFB)) return;
            abi.fetches(6);
            abi.copyRegFlags(&rt.r[0], rt.r[4]);
            abi.copyRegFlags(&rt.r[1], rt.r[5]);
            if (!abi.call(sprite_anim.func_08013794, 0x0804FF03)) return;
            abi.fetches(3);
            rt.r[13] +%= 0x4;
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6 });
            popReturnTo(0);
        },
        else => unreachable,
    }
}

pub fn clampChannel(comptime reg: u5, addr: u32, off: u32) void {
    abi.fetches(12);
    rt.r[reg] = abi.read8(addr +% off);
    rt.r[reg] = rt.r[reg] +% rt.r[5];
    abi.write8(addr +% off, @truncate(rt.r[reg]));
    rt.cpuSub(&rt.r[reg], rt.r[reg], 0x20, true);
    if (rt.CPU_N) {
        abi.fetches(4);
        rt.r[reg] = 0x0;
    }
    abi.fetches(6);
    rt.cpuSub(null, rt.r[reg], 0x20, true);
    if (rt.CPU_C) {
        abi.fetches(4);
        rt.r[reg] = 0x1F;
    }
}

pub fn run08078728(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(23);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.copyRegFlags(&rt.r[2], rt.r[0]);
            rt.r[0] = abi.read32(0x080787A8);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write8(rt.r[4] +% 0x8, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(0x080787AC);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            abi.write32(rt.r[4] +% 0x10, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0xC6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.copyRegFlags(&rt.r[1], rt.r[5]);
            if (!math.divSigned32Call(0x08078753)) return;
            abi.fetches(10);
            abi.write8(rt.r[4] +% 0xB, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080787B0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.r[1] = abi.read32(0x080787B4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x080787B8);
            if (!math.divSigned32Call(0x08078763)) return;
            abi.fetches(8);
            abi.copyRegFlags(&rt.r[1], rt.r[0]);
            abi.write32(rt.r[4] +% 0x14, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 17);
            if (!math.divSigned32Call(0x0807876F)) return;
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            abi.write32(rt.r[4] +% 0x18, rt.r[0]);
            rt.r[0] = abi.read32(0x080787BC);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.r[4] = abi.read32(0x080787C0);
            rt.r[0] = abi.read32(0x080787C4);
            abi.copyRegFlags(&rt.r[1], rt.r[5]);
            if (!math.divSigned32Call(0x08078783)) return;
            abi.fetches(6);
            negNzcv(0, rt.r[0]);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(sound.func_08078934, 0x0807878B)) return;
            abi.fetches(3);
            rt.r[1] = abi.read32(0x080787C8);
            while (true) {
                abi.fetches(5);
                rt.r[0] = abi.read8(rt.r[1] +% 0x0);
                rt.cpuSub(null, rt.r[0], 0x9F, true);
                if (!rt.CPU_Z) break;
            }
            abi.fetches(3);
            rt.r[1] = abi.read32(0x080787C8);
            while (true) {
                abi.fetches(5);
                rt.r[0] = abi.read8(rt.r[1] +% 0x0);
                rt.cpuSub(null, rt.r[0], 0x9F, true);
                if (rt.CPU_Z) break;
            }
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080787BC);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 4, 5, 6 });
            popReturnTo(0);
        },
        10 => {
            abi.fetches(12);
            abi.copyRegFlags(&rt.r[0], rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08078920);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 18);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                abi.fetches(4);
                rt.r[0] = abi.read32(0x08078924);
                abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            }
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08078928);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                abi.fetches(4);
                rt.r[0] = abi.read32(0x08078924);
                abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            }
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0807892C);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 3);
            abi.copyRegFlags(&rt.r[1], rt.r[3]);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xD4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read32(0x08078930);
            rt.r[0] = rt.r[13];
            if (!abi.call(bios.func_080796C4, 0x08078911)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.r[13] +%= 0x4;
            popReturnTo(0);
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x10, true);
            if (rt.CPU_C and !rt.CPU_Z) {
                abi.fetches(3);
                abi.setRegNz(&rt.r[4], 0x10);
            }
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080789DC);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read32(0x080789E0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            abi.copyRegFlags(&rt.r[0], rt.r[7]);
            if (!abi.call(sound.func_0807861C, 0x0807899B)) return;
            abi.fetches(9);
            abi.write32(rt.r[7] +% 0x2C, rt.r[6]);
            abi.write8(rt.r[7] +% 0x8, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.write32(rt.r[7] +% 0x4, rt.r[0]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                abi.fetches(3);
                abi.setRegNz(&rt.r[1], 0x0);
                while (true) {
                    abi.fetches(9);
                    abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[1]));
                    rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
                    abi.setRegNz(&rt.r[0], rt.r[0] << 24);
                    abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
                    rt.cpuAdd(&rt.r[6], rt.r[6], 0x50, true);
                    rt.cpuSub(null, rt.r[4], 0x0, true);
                    if (rt.CPU_Z) break;
                }
            }
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            run08078934(if (rt.CPU_Z) 4 else 3);
        },
        24 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popReturnTo(0);
        },
        else => unreachable,
    }
}

pub fn run08078934(start_block: u32) void {
    switch (start_block) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x08078964);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read32(0x08078968);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                abi.fetches(15);
                rt.r[0] = abi.read32(0x0807896C);
                abi.setRegNz(&rt.r[4], 0xB6);
                abi.setRegNz(&rt.r[4], rt.r[4] << 8);
                abi.copyRegFlags(&rt.r[1], rt.r[4]);
                abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
                rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
                abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
                rt.r[0] = abi.read8(rt.r[2] +% 0x4);
                abi.setRegNz(&rt.r[0], 0x0);
                abi.write8(rt.r[2] +% 0x4, @truncate(rt.r[0]));
                abi.copyRegFlags(&rt.r[0], rt.r[3]);
                rt.cpuSub(&rt.r[0], rt.r[0], 0xA, true);
                abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            }
            abi.fetches(5);
            rt.r[4] = abi.popReg();
            popReturnTo(0);
        },
        3 => {
            abi.fetches(7);
            abi.write32(rt.r[7] +% 0x38, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[5] +% 0x24);
            abi.write32(rt.r[7] +% 0x3C, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            abi.fetches(8);
            abi.write32(rt.r[5] +% 0x24, rt.r[7]);
            rt.r[0] = abi.read32(0x080789E4);
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            rt.r[0] = abi.read32(0x080789E0);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            abi.write32(rt.r[7] +% 0x34, rt.r[0]);
            run08078728(24);
        },
        4 => {
            abi.fetches(8);
            abi.write32(rt.r[5] +% 0x24, rt.r[7]);
            rt.r[0] = abi.read32(0x080789E4);
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            rt.r[0] = abi.read32(0x080789E0);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            abi.write32(rt.r[7] +% 0x34, rt.r[0]);
            run08078728(24);
        },
        else => unreachable,
    }
}

pub fn run0805EC80(start_block: u32) void {
    if (start_block == 31) {
        abi.fetches(5);
        abi.setRegNz(&rt.r[1], 0x20);
        if (!abi.call(hw.func_0800FB58, 0x0805EDF3)) return;
    }
    const items = [_]struct { off: u32, y: u32, lr: u32 }{
        .{ .off = 0x16, .y = 0x28, .lr = 0x0805EDFD },
        .{ .off = 0x18, .y = 0x30, .lr = 0x0805EE07 },
        .{ .off = 0x1A, .y = 0x38, .lr = 0x0805EE11 },
        .{ .off = 0x1C, .y = 0x40, .lr = 0x0805EE1B },
        .{ .off = 0x0E, .y = 0x48, .lr = 0x0805EE25 },
    };
    inline for (items) |it| {
        abi.fetches(7);
        rt.r[2] = abi.read16(rt.r[4] +% it.off);
        abi.setRegNz(&rt.r[0], 0xC0);
        abi.setRegNz(&rt.r[1], it.y);
        if (!abi.call(hw.func_0800FB58, it.lr)) return;
    }
    abi.fetches(7);
    rt.r[2] = abi.read32(0x0805EE94);
    abi.setRegNz(&rt.r[0], 0x10);
    abi.setRegNz(&rt.r[1], 0x7C);
    if (!dma.copyOamOrTilesCall(0x0805EE2F)) return;
    abi.fetches(8);
    rt.r[0] = abi.read32(0x0805EE98);
    rt.r[2] = abi.read16(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[0], 0x50);
    abi.setRegNz(&rt.r[1], 0x7C);
    if (!abi.call(hw.func_0800FB58, 0x0805EE3B)) return;
    abi.fetches(9);
    popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    popRegsSeq(&.{ 4, 5, 6, 7 });
    popReturnTo(0);
}



pub fn enter_0800F164(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0800F16C);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.recompReturn(rt.r[14]); return;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[4]));
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[4]));
            if (!abi.call(proc.func_08016F18, 0x080182E7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(state.legacy_wrap.func_08016F44, 0x080182EB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08016FA8, 0x080182EF)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08018328);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[4]));
            abi.write8(rt.r[0] +% 0x2, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(0x0801832C);
            rt.r[1] = abi.read32(0x08018330);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!dma.copyAutoAbiCall(0x08018307)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08018334);
            rt.r[1] = abi.read32(0x08018338);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!dma.copyAutoAbiCall(0x08018311)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xB4);
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[1], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xB3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                enter_0801114C(4); return;
            }
            enter_0801114C(3); return;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[4], rt.r[4] << 28);
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if (rt.CPU_C) {
                enter_0801114C(6); return;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                enter_0801114C(6); return;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            abi.setRegNz(&rt.r[3], rt.r[3] << 4);
            continue :blk 10;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[4] = rt.r[12];
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_N) {
                enter_0801114C(8); return;
            }
            enter_0801114C(7); return;
        },
        else => unreachable,
    }
}

pub fn enter_0800FBC4(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0800FBE4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[3] = abi.read32(0x0800FBE8);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        3 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x08013A3C);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(math.func_0807B450, 0x08013A2B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            enter_080139D4(2); return;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            enter_08018290(4); return;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.func_0801B6B8, 0x0801B73B)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], rt.r[4] << 12);
            rt.r[0] = abi.read32(0x0801B754);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(co.func_0801B7F4, 0x0801B74B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            enter_08018290(4); return;
        },
        10 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                enter_08018290(6); return;
            }
            enter_08018290(5); return;
        },
        11 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn enter_0800FC58(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[3] = abi.read32(0x0800FC70);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                enter_080139D4(2); return;
            }
            enter_0800FBC4(3); return;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0801B728);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(math.func_0807B454, 0x0801B71F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            enter_08018290(4); return;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                enter_0800FBC4(7); return;
            }
            enter_0800FBC4(6); return;
        },
        else => unreachable,
    }
}

pub fn enter_0800FD54(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[1] = abi.read32(0x0800FD8C);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(0x0800FD90);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x4, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(18);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[3]);
            rt.r[0] = abi.read16(rt.r[1] +% 0x8);
            abi.write16(rt.r[1] +% 0x8, @truncate(rt.r[3]));
            rt.r[0] = abi.read8(rt.r[1] +% 0xA);
            abi.write8(rt.r[1] +% 0xA, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], 0x2F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                enter_080139D4(2); return;
            }
            enter_0800FC58(3); return;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_08014B3C, 0x08014A1B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_08014AF0, 0x08014A1F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(sound.func_08077EB0, 0x08078AC7)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x50, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08078AD8);
            abi.write32(rt.r[6] +% 0x34, rt.r[0]);
            enter_080134D4(9); return;
        },
        else => unreachable,
    }
}

pub fn enter_08010A00(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08010A0C);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.recompReturn(rt.r[14]); return;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if (rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            continue :blk 1;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 1);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 1);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[4]);
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 2);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 2);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[4]);
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 3);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 3);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[4]);
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                enter_0800F164(13); return;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 4);
            if (rt.CPU_Z) {
                enter_0800F164(13); return;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 4);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn enter_0801114C(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[1] = abi.read32(0x08011198);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x0801119C);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[5] = abi.read32(0x080111A0);
            rt.r[4] = abi.read32(0x080111A4);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x50, true);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[0] +% 0x6, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x10, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0xE, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0xC, @truncate(rt.r[2]));
            abi.write16(rt.r[0] +% 0xA, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.write32(rt.r[5] +% 0x0, rt.r[4]);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            enter_08010A00(1); return;
        },
        7 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            popRegsSeq(&.{ 4 });
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn enter_080130A0(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = abi.read32(0x080130C8);
            rt.r[3] = abi.read32(0x080130CC);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x27, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[5] = abi.read32(0x0801831C);
            rt.r[6] = abi.read32(0x08018320);
            rt.r[3] = abi.read32(0x08018324);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            enter_0800F164(1); return;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[3], 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.r[3] = abi.read32(0x08077EF0);
            rt.r[3] = abi.read32(rt.r[3] +% 0x0);
            rt.r[3] = abi.read32(rt.r[3] +% 0x2C);
            if (!abi.call(sound.func_08077EA0, 0x08077EDD)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[6]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.write32(rt.r[4] +% 0x2C, rt.r[6]);
            rt.r[4] = abi.read32(rt.r[4] +% 0x34);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            enter_08018290(6); return;
        },
        10 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(0x0807AF1C);
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0xB3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                enter_08036464(3); return;
            }
            enter_08036464(2); return;
        },
        13 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_N) {
                enter_08036464(5); return;
            }
            enter_08036464(4); return;
        },
        else => unreachable,
    }
}

pub fn enter_080134D4(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(state.legacy_wrap.func_0801A03C, 0x080134DB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                enter_080139D4(2); return;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                enter_080139D4(2); return;
            }
            enter_0800FD54(3); return;
        },
        4 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[4] +% 0x4, rt.r[0]);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.write32(rt.r[5] +% 0x4, rt.r[0]);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            enter_0801B700(1); return;
        },
        6 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08034C60);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        8 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write32(rt.r[6] +% 0x34, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[6] +% 0x4, rt.r[0]);
            rt.r[4] = abi.read8(rt.r[6] +% 0x8);
            rt.r[5] = abi.read32(rt.r[6] +% 0x2C);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                enter_0800FD54(9); return;
            }
            enter_0800FD54(7); return;
        },
        9 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn enter_080139D4(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[3] = abi.read32(0x08013A38);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[2], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                enter_080134D4(3); return;
            }
            enter_080134D4(2); return;
        },
        2 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(4);
            rt.r[5] = abi.read32(0x0807844C);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            if (!abi.call(sound.func_08078A9C, 0x0807843B)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0xC, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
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

pub fn enter_080149E0(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = abi.read32(0x08014A24);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            if (!abi.call(state.legacy_wrap.func_0801A69C, 0x080149ED)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08014A28);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08014A2C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 1);
            rt.r[6] = abi.read32(0x08014A30);
            continue :blk 2;
        },
        2 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(sprite_anim.func_08014C98, 0x08014A11)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x1F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            enter_0800FD54(4); return;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn enter_08018290(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(state.legacy_wrap.func_08018AAC, 0x08018299)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(state.legacy_wrap.func_08018CB4, 0x0801829D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = abi.read32(0x08018318);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            enter_080130A0(3); return;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x0);
            enter_080130A0(5); return;
        },
        6 => {
            abi.fetches(3);
            abi.write32(rt.r[5] +% 0x20, rt.r[4]);
            enter_0800FBC4(11); return;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xB4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0807AF18);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                enter_080130A0(12); return;
            }
            enter_080130A0(10); return;
        },
        10 => {
            abi.fetches(10);
            pushRegs(&.{ 4 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] ^ rt.r[1]);
            rt.r[12] = rt.r[4];
            abi.setRegNz(&rt.r[3], 0x1);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_N) {
                enter_080130A0(14); return;
            }
            enter_080130A0(13); return;
        },
        11 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(hw.func_0807B51C, 0x0807B517)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            popRegsSeq(&.{ 15 });
            rt.recompReturn(rt.r[15]); return;
        },
        else => unreachable,
    }
}

pub fn enter_0801B700(start_block: u32) void {
    switch (start_block) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x0801B724);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                enter_0800FC58(6); return;
            }
            enter_0800FC58(4); return;
        },
        1 => {
            abi.fetches(4);
            abi.write8(rt.r[6] +% 0x7, @truncate(rt.r[7]));
            enter_080134D4(7); return;
        },
        else => unreachable,
    }
}

pub fn enter_08035230(start_block: u32) void {
    blk: switch (start_block) {
        1 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08036498);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!dma.enqueueOrCopyAbiCall(0x0803648B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn enter_08036464(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = abi.read32(0x08036490);
            rt.r[3] = abi.read32(0x08036494);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x8, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            enter_08035230(1); return;
        },
        2 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], rt.r[1], 0xB4, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x5A, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                enter_0800F164(8); return;
            }
            enter_0800F164(7); return;
        },
        4 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                enter_0800F164(13); return;
            }
            enter_0800F164(9); return;
        },
        else => unreachable,
    }
}

pub fn enter_08030634(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(0x080306F8);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(0x080306FC);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(0x08030700);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x16, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x080306F8);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[9] = rt.r[4];
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[3] = rt.r[12];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x20, true);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[7], 0x36);
            rt.r[7] +%= rt.r[12];
            rt.r[8] = rt.r[7];
            abi.setRegNz(&rt.r[1], 0xB);
            continue :blk 7;
        },
        7 => {
            abi.fetches(12);
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[6]));
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[6]));
            rt.r[0] = rt.r[9];
            abi.write8(rt.r[3] +% 0x15, @truncate(rt.r[0]));
            abi.write8(rt.r[3] +% 0x1C, @truncate(rt.r[0]));
            abi.write8(rt.r[3] +% 0x1B, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x10);
            rt.r[4] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x20, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x20, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[6] = abi.read32(0x08030704);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], 0xD);
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[2], 0xC);
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        17 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080782DC);
            rt.r[8] = rt.r[1];
            rt.r[5] = rt.r[8];
            abi.setRegNz(&rt.r[7], 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            continue :blk 18;
        },
        18 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sound.func_08078970, 0x080782A7)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080782E0);
            abi.write32(rt.r[4] +% 0x18, rt.r[0]);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0xC, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0xC, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        21 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x080786EC);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 22;
        },
        22 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080786F0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                enter_080784E0(5); return;
            }
            enter_080784E0(4); return;
        },
        else => unreachable,
    }
}

pub fn enter_08042E24(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[1] = abi.read32(0x08042E58);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[5] = abi.read32(0x08042E5C);
            rt.r[6] = abi.read32(0x08042E60);
            rt.r[4] = abi.read32(0x08042E64);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = abi.read32(0x08042E68);
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.write8(rt.r[5] +% 0x5, @truncate(rt.r[4]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0xF0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 4);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[3]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                enter_08078630(3); return;
            }
            enter_08078630(1); return;
        },
        else => unreachable,
    }
}

pub fn enter_08078258(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[0] = abi.read32(0x080782C0);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(0x080782C4);
            rt.r[2] = abi.read32(0x080782C8);
            if (!abi.call(bios.func_080796C4, 0x0807826F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080782CC);
            if (!abi.call(sound.func_08078630, 0x08078275)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080782D0);
            if (!abi.call(sound.func_080784E0, 0x0807827B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080782D4);
            if (!abi.call(sound.func_080787CC, 0x08078281)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080782D8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                enter_08030634(20); return;
            }
            enter_08030634(17); return;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[4], 0xFF);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[3]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                enter_08042E24(3); return;
            }
            enter_08042E24(2); return;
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

pub fn enter_080784E0(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(37);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x080785AC);
            abi.setRegNz(&rt.r[0], 0x8F);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x080785B0);
            abi.setRegNz(&rt.r[0], 0x77);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080785B4);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x14, true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x080785B8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080785BC);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080785C0);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(0x080785C4);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(42);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x080785C8);
            rt.r[0] = abi.read32(0x080785CC);
            abi.write32(rt.r[1] +% 0x20, rt.r[0]);
            rt.r[0] = abi.read32(0x080785D0);
            abi.write32(rt.r[1] +% 0x44, rt.r[0]);
            rt.r[0] = abi.read32(0x080785D4);
            abi.write32(rt.r[1] +% 0x4C, rt.r[0]);
            rt.r[0] = abi.read32(0x080785D8);
            abi.write32(rt.r[1] +% 0x70, rt.r[0]);
            rt.r[0] = abi.read32(0x080785DC);
            abi.write32(rt.r[1] +% 0x74, rt.r[0]);
            rt.r[0] = abi.read32(0x080785E0);
            abi.write32(rt.r[1] +% 0x78, rt.r[0]);
            rt.r[0] = abi.read32(0x080785E4);
            abi.write32(rt.r[1] +% 0x7C, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x80, true);
            rt.r[0] = abi.read32(0x080785E8);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x84, true);
            rt.r[0] = abi.read32(0x080785EC);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.write32(rt.r[4] +% 0x1C, rt.r[5]);
            rt.r[0] = abi.read32(0x080785F0);
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            rt.r[0] = abi.read32(0x080785F4);
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            rt.r[0] = abi.read32(0x080785F8);
            abi.write32(rt.r[4] +% 0x30, rt.r[0]);
            rt.r[0] = abi.read32(0x080785FC);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[4] +% 0xC, @truncate(rt.r[0]));
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[2] = abi.read32(0x08078600);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(bios.func_080796C4, 0x08078577)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(25);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x11);
            abi.write8(rt.r[5] +% 0x1C, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x41, true);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1B, true);
            abi.setRegNz(&rt.r[0], 0x22);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x25, true);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1B, true);
            abi.setRegNz(&rt.r[0], 0x44);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x24, true);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x88);
            abi.write8(rt.r[1] +% 0x1C, @truncate(rt.r[0]));
            abi.write32(rt.r[4] +% 0x0, rt.r[6]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x080786EC);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 5;
        },
        5 => {
            abi.fetches(47);
            rt.r[0] = abi.read32(0x080786F4);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x080786F8);
            abi.setRegNz(&rt.r[0], 0x8F);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[2] = abi.read32(0x080786FC);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08078700);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08078704);
            abi.setRegNz(&rt.r[2], 0xD4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(0x08078708);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.setRegNz(&rt.r[2], 0x98);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(0x0807870C);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x08078710);
            abi.write32(rt.r[0] +% 0x0, rt.r[5]);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.r[2] = abi.read32(0x08078714);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(bios.func_080796C4, 0x080786B5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write8(rt.r[5] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF);
            abi.write8(rt.r[5] +% 0x7, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08078718);
            abi.write32(rt.r[5] +% 0x38, rt.r[0]);
            rt.r[0] = abi.read32(0x0807871C);
            abi.write32(rt.r[5] +% 0x28, rt.r[0]);
            abi.write32(rt.r[5] +% 0x2C, rt.r[0]);
            abi.write32(rt.r[5] +% 0x30, rt.r[0]);
            abi.write32(rt.r[5] +% 0x3C, rt.r[0]);
            rt.r[4] = abi.read32(0x08078720);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(hw.func_08077A40, 0x080786D3)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.write32(rt.r[5] +% 0x34, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 11);
            if (!abi.call(sound.func_08078728, 0x080786DD)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08078724);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 12);
            abi.write8(rt.r[5] +% 0x7, @truncate(rt.r[0]));
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0xB0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[3]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 14);
            rt.r[2] = abi.read32(0x08078860);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0xF0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 12);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[3]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(sound.func_080788B8, 0x08078849)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sound.func_08078728, 0x0807884F)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0807885C);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            enter_08078258(6); return;
        },
        else => unreachable,
    }
}

pub fn enter_08078630(start_block: u32) void {
    blk: switch (start_block) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write32(rt.r[5] +% 0x0, rt.r[3]);
            rt.r[1] = abi.read32(0x080786E8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 18);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                enter_08030634(22); return;
            }
            enter_08030634(21); return;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 8);
            abi.write8(rt.r[5] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0xF0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 8);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[3]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                enter_080784E0(10); return;
            }
            enter_080784E0(9); return;
        },
        else => unreachable,
    }
}

pub fn enter_0806EC18(start_block: u32) void {
    blk: switch (start_block) {
        34 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyPaletteCall(0x0806EE11)) return;
            continue :blk 35;
        },
        35 => {
            abi.fetches(10);
            rt.r[6] = abi.read8(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[6] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0806EE21)) return;
            continue :blk 36;
        },
        36 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[5] = abi.read32(0x0806EEB8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            if (!abi.call(ui.text.func_0806E4B8, 0x0806EE37)) return;
            continue :blk 37;
        },
        37 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x34, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[1]));
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}


pub fn callViaR4Call(comptime ret_addr: u32) bool { return abi.call(math.func_0807B45C, ret_addr); }
