//! Lifted GBA CRT / IRQ entrypoints (`0x080000C0..0x080001FF`).

const rt = @import("runtime");
const abi = @import("abi.zig");
const bios = @import("bios.zig");
const hw = @import("hw.zig");
const mem = @import("mem.zig");
const types = @import("types.zig");
const dispatch = @import("dispatch.zig");
const clusters_low = @import("legacy/clusters_low.zig");
const low_peel_1 = @import("legacy/low_peel_1.zig");

fn bxRegLegacy(comptime addr: u32, comptime reg: u5) void {
    if (!abi.enter(addr)) return;
    abi.fetches(3);
    dispatch.awre_cpu_bx(rt.r[reg]);
}

fn pushRegs(comptime regs: []const u5) void {
    inline for (0..regs.len) |idx| {
        const r = regs[regs.len - 1 - idx];
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[r]);
    }
}

fn popRegsSeq(comptime regs: []const u5) void {
    inline for (regs, 0..) |r, idx| {
        rt.r[r] = if (idx == 0) rt.bus_read32(rt.r[13]) else rt.bus_read32s(rt.r[13]);
        rt.r[13] +%= 4;
    }
}

pub fn func_080000C0() callconv(.c) void {
    if (!abi.enter(0x080000C0)) return;
    abi.fetches(20);
    rt.r[0] = 0x12;
    rt.cpu_set_cpsr(rt.r[0], 0x9);
    rt.r[15] = 0x080000D0;
    rt.r[13] = abi.read32(rt.r[15] +% 0x18);
    rt.r[0] = 0x1F;
    rt.cpu_set_cpsr(rt.r[0], 0x9);
    rt.r[15] = 0x080000DC;
    rt.r[13] = abi.read32(rt.r[15] +% 0x10);
    rt.r[15] = 0x080000E0;
    rt.r[1] = abi.read32(rt.r[15] +% 0x10);
    rt.r[15] = 0x080000E4;
    rt.r[14] = rt.r[15];
    rt.g_ret = 0;
    dispatch.awre_cpu_bx(rt.r[1]);
    if (!rt.recompCalled(0x080000E4)) return;
    abi.fetches(3);
}

pub fn func_080000E4() callconv(.c) void {
    if (!abi.enter(0x080000E4)) return;
    abi.fetches(3);
}

pub fn func_080001FC() callconv(.c) void {
    if (!abi.enter(0x080001FC)) return;
    abi.fetches(8);
    rt.r[1] = abi.read32(0x08000208);
    rt.r[1] = abi.read32(rt.r[1] +% 0x0);
    abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
    abi.setRegNz(&rt.r[0], 0x1);
    abi.write8(rt.r[1] +% 0x6, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]); return;
}

