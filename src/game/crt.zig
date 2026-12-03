//! Lifted GBA CRT / IRQ entrypoints (`0x080000C0..0x080001FF`).

const rt = @import("runtime");
const legacy_clusters = @import("legacy_clusters.zig");
const abi = @import("abi.zig");
const mem = @import("mem.zig");
const dispatch = @import("dispatch.zig");

/// GBA ROM entrypoint (`0x080000C0`). Sets IRQ/SVC/SYS stacks and jumps to `AgbMain`.
pub fn crtStart() callconv(.c) void {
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

/// GBA CRT post-main return stub (`0x080000E4`).
pub fn crtStartReturn() callconv(.c) void {
    if (!abi.enter(0x080000E4)) return;
    abi.fetches(3);
}

/// Set main loop mode and mark state dirty (`0x080001FC`).
pub fn setMainLoopModeNative(mode: u16) void {
    const ctx = mem.readU32(mem.readU32(0x08000208));
    mem.writeU16(ctx +% 4, mode);
    mem.writeU8(ctx +% 6, 1);
}

/// ABI wrapper for `setMainLoopModeNative` (`0x080001FC`).
pub fn setMainLoopMode() callconv(.c) void {
    if (!abi.enter(0x080001FC)) return;
    abi.fetches(8);
    setMainLoopModeNative(@truncate(rt.r[0]));
    rt.r[1] = abi.read32(abi.read32(0x08000208));
    abi.setRegNz(&rt.r[0], 0x1);
    rt.recompReturn(rt.r[14]);
}

pub fn setjmpBodyAbi() callconv(.c) void {
    if (!abi.enter(0x080796B0)) return;
    abi.fetches(4);
    abi.fetches(10);
    {
        var addr: u32 = rt.r[0];
        rt.r[0] +%= 0x2C;
        inline for (4..15) |reg| {
            abi.write32(addr, rt.r[reg]);
            addr +%= 4;
        }
    }
    rt.r[0] = 0x0;
    rt.updateNz(rt.r[14] & 0x1);
    if (rt.CPU_Z) {
        rt.r[15] = rt.r[14];
        abi.retLr();
        return;
    }
    abi.fetches(4);
    abi.retLr();
}

pub fn longjmpBodyAbi() callconv(.c) void {
    if (!abi.enter(0x080796B8)) return;
    abi.fetches(4);
    abi.fetches(12);
    {
        var addr: u32 = rt.r[0];
        rt.r[0] +%= 0x2C;
        inline for (4..15, 0..) |reg, idx| {
            rt.r[reg] = if (idx == 0) rt.bus_read32(addr) else rt.bus_read32s(addr);
            addr +%= 4;
        }
    }
    rt.r[0] = rt.r[1];
    rt.updateNz(rt.r[0]);
    if (rt.CPU_Z) {
        rt.r[0] = 0x1;
    }
    rt.updateNz(rt.r[14] & 0x1);
    if (rt.CPU_Z) {
        rt.r[15] = rt.r[14];
        abi.retLr();
        return;
    }
    abi.fetches(4);
    abi.retLr();
}

pub fn setjmpAbi() callconv(.c) void { legacy_clusters.tailCall0(0x080796AC, setjmpBodyAbi); }

pub fn longjmpAbi() callconv(.c) void { legacy_clusters.tailCall0(0x080796B4, longjmpBodyAbi); }

