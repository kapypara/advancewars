//! Low-ROM (`< 0x08080000`) block-peeled wave 1 (`<= 30` reachable lines, first 185).

const std = @import("std");
const rt = @import("runtime");
const campaign = @import("../campaign.zig");
const crt = @import("../crt.zig");
const proc = @import("../proc.zig");
const abi = @import("../abi.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hw = @import("../hw.zig");
const low_peel_10 = @import("low_peel_10.zig");
const low_peel_3 = @import("low_peel_3.zig");
const low_peel_6 = @import("low_peel_6.zig");
const sprite_anim = @import("../sprite_anim.zig");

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

test "low_peel_1 exports are callable" {
    try std.testing.expect(@TypeOf(crt.func_080001FC) == fn () callconv(.c) void);
    try std.testing.expect(@TypeOf(campaign.tutorials.func_08036DB4) == fn () callconv(.c) void);
}
