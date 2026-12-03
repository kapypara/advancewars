//! Lifted GBA CRT / IRQ entrypoints (`0x080000C0..0x080001FF`).

const rt = @import("runtime");
const abi = @import("abi.zig");
const bios = @import("bios.zig");
const hw = @import("hw.zig");
const mem = @import("mem.zig");
const types = @import("types.zig");
const dispatch = @import("dispatch.zig");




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

