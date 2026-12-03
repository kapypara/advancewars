//! Direct Native-vs-GBA-Interpreter differential oracle test suite (`zig build oracle-test`).
//! Seeds GBA WRAM directly on `game/aw.gba`, invokes each lifted `*Native` function side-by-side
//! against the real GBA Thumb/ARM interpreter at its ROM entrypoint, and verifies exact equality.

const std = @import("std");
const rt = @import("runtime");
const game = @import("game");

const types = game.types;
const co = game.co;
const map = game.map;
const pathfinding = game.pathfinding;
const unit = game.unit;
const battle = game.battle;
const math = game.math;
const turn = game.turn;
const state = game.state;
const ui = game.ui;
const ai = game.ai;

var oracle_initialized: bool = false;
var oracle_bx_depth: i32 = 0;

fn oracleCpuBx(target: u32) callconv(.c) void {
    rt.run_rom_function(target);
}

fn oracleRecompLookup(_: u32) u32 {
    return 0;
}

fn oracleRecompLookupFn(_: u32) ?*const fn () callconv(.c) void {
    return null;
}

pub fn ensureInit() void {
    if (oracle_initialized) return;
    rt.linkShardExports();
    rt.registerGameCallbacks(.{
        .bx_depth = &oracle_bx_depth,
        .cpu_bx = oracleCpuBx,
        .recomp_lookup = oracleRecompLookup,
        .recomp_lookup_fn = oracleRecompLookupFn,
    });
    _ = rt.dispParseArgs(&.{ "awre-oracle", "--headless" });
    if (!rt.gba_init_memory(0)) {
        @panic("oracle_test: gba_init_memory failed (missing embedded game/aw.gba)");
    }
    oracle_initialized = true;
}

pub fn resetWram() void {
    ensureInit();
    if (rt.ewram) |ptr| @memset(ptr[0..0x40000], 0);
    if (rt.iwram) |ptr| @memset(ptr[0..0x7800], 0);
    @memset(&rt.r, 0);
    rt.r[13] = 0x0300_7F00;
    rt.CPU_N = false;
    rt.CPU_Z = false;
    rt.CPU_C = false;
    rt.CPU_V = false;
}

pub fn runInterp(thumb_addr: u32, args: [4]u32) u32 {
    rt.r[0] = args[0];
    rt.r[1] = args[1];
    rt.r[2] = args[2];
    rt.r[3] = args[3];
    rt.r[13] = 0x0300_7F00;
    rt.run_rom_function(thumb_addr | 1);
    return rt.r[0];
}

pub fn runInterpStack(thumb_addr: u32, args: [4]u32, stack_args: []const u32) u32 {
    rt.r[0] = args[0];
    rt.r[1] = args[1];
    rt.r[2] = args[2];
    rt.r[3] = args[3];
    const sp = 0x0300_7F00 -% @as(u32, @intCast(stack_args.len * 4));
    for (stack_args, 0..) |v, i| {
        rt.bus_write32(sp +% @as(u32, @intCast(i * 4)), v);
    }
    rt.r[13] = sp;
    rt.run_rom_function(thumb_addr | 1);
    return rt.r[0];
}

pub fn readBytes(addr: u32, out: []u8) void {
    for (out, 0..) |*b, i| {
        b.* = rt.bus_read8(addr +% @as(u32, @intCast(i)));
    }
}

pub fn writeBytes(addr: u32, data: []const u8) void {
    for (data, 0..) |b, i| {
        rt.bus_write8(addr +% @as(u32, @intCast(i)), b);
    }
}

pub fn seedEntity(army_slot: u16, co_id: u8, active_flag: u8, flags_1c: u8) u32 {
    const base = rt.bus_read32(types.addr.entity_table_ptr);
    const addr = base +% @as(u32, army_slot) *% @as(u32, types.entity_stride);
    rt.bus_write8(addr +% @offsetOf(types.UnitEntity, "co_id"), co_id);
    rt.bus_write8(addr +% @offsetOf(types.UnitEntity, "active_flag"), active_flag);
    rt.bus_write8(addr +% @offsetOf(types.UnitEntity, "flags_1c"), flags_1c);
    return addr;
}

pub fn seedMapDimensions(width: u16, height: u16) u32 {
    const ws = rt.bus_read32(types.addr.camera_state_ptr);
    rt.bus_write16(ws, width);
    rt.bus_write16(ws +% 2, height);
    map.terrain.buildMapRowOffsetTableNative();
    return ws;
}

// ---------------------------------------------------------------------------
// Phase 8E — CO Power Effects, Terrain Defense, Attack Range & Transports
// ---------------------------------------------------------------------------


/// Boundary values for automated dual-path (*Native + ABI) differential fuzzing.
pub const boundary_u8 = [_]u8{ 0, 1, 2, 0x7E, 0x7F, 0x80, 0xFE, 0xFF };
pub const boundary_u16 = [_]u16{ 0, 1, 2, 0x7FFF, 0x8000, 0x270F, 0xFFFF };
pub const boundary_i16 = [_]i16{ -32768, -2, -1, 0, 1, 2, 0x270F, 32767 };

/// Invoke a lifted Zig GBA-ABI wrapper (`func_08XXXXXX`) directly in registers `r0..r3` + stack.
pub fn runAbiStack(abi_fn: *const fn () callconv(.c) void, args: [4]u32, stack_args: []const u32) u32 {
    ensureInit();
    const saved_sp = rt.r[13];
    const sp: u32 = 0x0300_7E80 -% @as(u32, @intCast(stack_args.len * 4));
    for (stack_args, 0..) |v, i| {
        rt.bus_write32(sp +% @as(u32, @intCast(i * 4)), v);
    }
    rt.r[0] = args[0];
    rt.r[1] = args[1];
    rt.r[2] = args[2];
    rt.r[3] = args[3];
    rt.r[13] = sp;
    rt.r[14] = 0xDEAD_0001;
    abi_fn();
    const ret = rt.r[0];
    rt.r[13] = saved_sp;
    return ret;
}

pub fn runAbi(abi_fn: *const fn () callconv(.c) void, args: [4]u32) u32 {
    return runAbiStack(abi_fn, args, &.{});
}

test {
    _ = @import("oracle/core_test.zig");
    _ = @import("oracle/ai_legacy_test.zig");
    _ = @import("oracle/map_unit_test.zig");
    _ = @import("oracle/battle_test.zig");
    _ = @import("oracle/turn_state_test.zig");
    _ = @import("oracle_ai_test.zig");
}
