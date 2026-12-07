//! Map viewport rendering.

//! Lifted map auto-tiling, terrain & minimap rendering (`0x08008000..0x0800DFFF`).

const rt = @import("runtime");
const clusters = @import("../clusters.zig");
const terrain = @import("terrain.zig");
const unit = @import("../unit.zig");
const abi = @import("../abi.zig");
const bios = @import("../bios.zig");
const dispatch = @import("../dispatch.zig");
const hw = @import("../hw.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const menu = @import("../menu.zig");
const proc = @import("../proc.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
const types = @import("../types.zig");

const minimap = @import("minimap.zig");
const tile_grid = @import("tile_grid.zig");

fn readGridByte(ws_ptr_addr: u32, row_off_addr: u32, grid_off_addr: u32, x: u32, y: u32) u32 {
    const ws = abi.read32(abi.read32(ws_ptr_addr));
    const row = abi.read16(ws +% abi.read32(row_off_addr) +% (y << 1));
    return abi.read8(ws +% abi.read32(grid_off_addr) +% row +% x);
}

fn readGridHalf(ws_ptr_addr: u32, row_off_addr: u32, grid_off_addr: u32, x: u32, y: u32) u32 {
    const ws = abi.read32(abi.read32(ws_ptr_addr));
    const row = abi.read16(ws +% abi.read32(row_off_addr) +% (y << 1));
    return abi.read16(ws +% abi.read32(grid_off_addr) +% ((row +% x) << 1));
}

pub fn mapGridSpanNoopReturnAbi() callconv(.c) void {
    if (!abi.enter(0x0800997A)) return;
    rt.r[0] = if (rt.r[4] == 0xC) rt.r[7] +% 1 else rt.r[7];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn mapRenderTileFlagsMaskAbi() callconv(.c) void {
    if (!abi.enter(0x08008954)) return;
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const ws = abi.read32(abi.read32(0x080089AC));
    const w: i32 = @intCast(abi.read16(ws +% 0x0));
    const h: i32 = @intCast(abi.read16(ws +% 0x2));

    var res: i32 = -1;
    if (y < h - 1 and readGridHalf(0x080089AC, 0x080089B0, 0x080089B4, @bitCast(x), @bitCast(y + 1)) == 0x36) {
        res = 0x36;
    } else if (y > 0 and readGridHalf(0x080089AC, 0x080089B0, 0x080089B4, @bitCast(x), @bitCast(y - 1)) == 0x36) {
        res = 0x36;
    } else if (x < w - 1 and readGridHalf(0x080089AC, 0x08008A04, 0x08008A08, @bitCast(x + 1), @bitCast(y)) == 0x14) {
        res = 0x14;
    } else if (x > 0 and readGridHalf(0x080089AC, 0x08008A04, 0x08008A08, @bitCast(x - 1), @bitCast(y)) == 0x14) {
        res = 0x14;
    }
    rt.r[0] = @bitCast(res);
    abi.retLr();
}

pub fn mapRenderTileGridWriteStepAbi() callconv(.c) void {
    if (!abi.enter(0x08008A18)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    if (!abi.call(mapRenderGridRowStepAbi, 0x08008A23)) return;
    if (rt.r[0] != 0) {
        rt.recompReturn(lr);
        return;
    }

    const t = readGridHalf(0x08008AB0, 0x08008AB4, 0x08008AB8, @bitCast(x), @bitCast(y));
    if (t == 0x13) {
        if (y > 0 and readGridHalf(0x08008AB0, 0x08008AB4, 0x08008AB8, @bitCast(x), @bitCast(y - 1)) == 0x13) {
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y);
            rt.r[2] = 0x16;
            if (!terrain.writeTileGridCall(0x08008A69)) return;
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y - 1);
            rt.r[2] = 0x16;
            if (!terrain.writeTileGridCall(0x08008A73)) return;
        }
        const h: i32 = @intCast(abi.read16(abi.read32(abi.read32(0x08008AB0)) +% 0x2));
        if (y < h - 1 and readGridHalf(0x08008AB0, 0x08008AB4, 0x08008AB8, @bitCast(x), @bitCast(y + 1)) == 0x13) {
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y);
            rt.r[2] = 0x16;
            if (!terrain.writeTileGridCall(0x08008AA5)) return;
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y + 1);
            rt.r[2] = 0x16;
            if (!terrain.writeTileGridCall(0x08008AAF)) return;
        }
    } else if (t == 0x16) {
        if (x > 0 and readGridHalf(0x08008AB0, 0x08008AB4, 0x08008AB8, @bitCast(x - 1), @bitCast(y)) == 0x16) {
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y);
            rt.r[2] = 0x13;
            if (!terrain.writeTileGridCall(0x08008ADD)) return;
            rt.r[0] = @bitCast(x - 1);
            rt.r[1] = @bitCast(y);
            rt.r[2] = 0x13;
            if (!terrain.writeTileGridCall(0x08008AE7)) return;
        }
        const w: i32 = @intCast(abi.read16(abi.read32(abi.read32(0x08008B28)) +% 0x0));
        if (x < w - 1 and readGridHalf(0x08008B28, 0x08008B2C, 0x08008B30, @bitCast(x + 1), @bitCast(y)) == 0x16) {
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y);
            rt.r[2] = 0x13;
            if (!terrain.writeTileGridCall(0x08008B17)) return;
            rt.r[0] = @bitCast(x + 1);
            rt.r[1] = @bitCast(y);
            rt.r[2] = 0x13;
            if (!terrain.writeTileGridCall(0x08008B21)) return;
        }
    }
    rt.recompReturn(lr);
}

pub fn mapRenderFogOverlayBandBAbi() callconv(.c) void {
    if (!abi.enter(0x08008E28)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    if (!abi.call(mapGridNeighborMaskAbi, 0x08008E33)) return;
    if (rt.r[0] == 0) {
        rt.recompReturn(lr);
        return;
    }

    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(mapRenderGridRowStepAbi, 0x08008E41)) return;
    var tile_val: u32 = 0;
    if (rt.r[0] <= 9) {
        const target = abi.read32(abi.read32(0x08008E50) +% (rt.r[0] << 2)) & ~@as(u32, 1);
        switch (target) {
            0x08008EA6 => {},
            0x08008E7C => {
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(mapRenderFogClearCheckAAbi, 0x08008E85)) return;
                if ((rt.r[0] & 6) != 0) tile_val = 0x13;
            },
            0x08008E92 => {
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(mapRenderFogClearCheckAAbi, 0x08008E9B)) return;
                if ((rt.r[0] & 9) != 0) tile_val = 0x16;
            },
            else => {
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    }
    if (tile_val > 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(minimap.mapMinimapDispatchLoopAbi, 0x08008EB3)) return;
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = 0xC;
        if (!terrain.readTileGridCall(0x08008EBD)) return;
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = tile_val;
        if (!terrain.writeTileGridCall(0x08008EC7)) return;
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(tile_grid.menuTileGridCommitWriteAbi, 0x08008ECF)) return;
    }
    rt.recompReturn(lr);
}

pub fn mapGridCompositeEvalAbi() callconv(.c) void {
    if (!abi.enter(0x08009740)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    if (!abi.call(mapGridTileAttrBranchAAbi, 0x0800974B)) return;
    const primary = rt.r[0];
    if (primary == 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(mapGridTileAttrQueryOnlyAbi, 0x08009759)) return;
        const query = rt.r[0];
        if (query == 0) {
            rt.r[0] = 0;
            rt.recompReturn(lr);
            return;
        }
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(mapGridSecondaryScanDispatchAbi, 0x08009767)) return;
        rt.r[0] = if (rt.r[0] != 0) rt.r[0] else query;
        rt.recompReturn(lr);
        return;
    }
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(mapGridSecondaryScanDispatchAbi, 0x08009777)) return;
    const sec = rt.r[0];
    if (sec != 0) {
        const hi = primary & 0xFE00;
        if (hi == 0x4000 or hi == 0x2000 or hi == 0) {
            rt.r[0] = sec;
            rt.recompReturn(lr);
            return;
        }
    }
    rt.r[0] = primary;
    rt.recompReturn(lr);
}

pub fn mapGridSpanFillAAbi() callconv(.c) void {
    if (!abi.enter(0x080097B0)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const ws = abi.read32(abi.read32(0x08009898));
    const w: i32 = @intCast(abi.read16(ws +% 0x0));
    const h: i32 = @intCast(abi.read16(ws +% 0x2));

    var count: u32 = 0;
    const checks = [_]struct { ok: bool, nx: i32, ny: i32, ret_addr: u32 }{
        .{ .ok = y > 0, .nx = x, .ny = y - 1, .ret_addr = 0x080097C9 },
        .{ .ok = y < h - 1, .nx = x, .ny = y + 1, .ret_addr = 0x08009803 },
        .{ .ok = x > 0, .nx = x - 1, .ny = y, .ret_addr = 0x08009831 },
        .{ .ok = x < w - 1, .nx = x + 1, .ny = y, .ret_addr = 0x08009869 },
    };
    for (checks) |chk| {
        if (chk.ok) {
            rt.r[0] = @bitCast(chk.nx);
            rt.r[1] = @bitCast(chk.ny);
            if (!abi.call(mapGridBoundsCheckAbi, chk.ret_addr)) return;
            if (rt.r[0] == 0 and readGridByte(0x08009898, 0x0800989C, 0x080098A0, @bitCast(chk.nx), @bitCast(chk.ny)) == 2) {
                count +%= 1;
            }
        }
    }
    rt.r[0] = count;
    rt.recompReturn(lr);
}

pub fn mapGridSpanFillBAbi() callconv(.c) void {
    if (!abi.enter(0x080098A4)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const ws = abi.read32(abi.read32(0x08009988));
    const w: i32 = @intCast(abi.read16(ws +% 0x0));
    const h: i32 = @intCast(abi.read16(ws +% 0x2));

    var count: u32 = 0;
    inline for (.{
        .{ .ok = y > 0, .nx = x, .ny = y - 1, .ret_addr = @as(u32, 0x080098D1) },
        .{ .ok = y < h - 1, .nx = x, .ny = y + 1, .ret_addr = @as(u32, 0x08009907) },
        .{ .ok = x > 0, .nx = x - 1, .ny = y, .ret_addr = @as(u32, 0x0800993B) },
        .{ .ok = x < w - 1, .nx = x + 1, .ny = y, .ret_addr = @as(u32, 0x08009973) },
    }) |chk| {
        if (chk.ok) {
            const b = readGridByte(0x08009988, 0x0800998C, 0x08009990, @bitCast(chk.nx), @bitCast(chk.ny));
            rt.r[0] = @bitCast(chk.nx);
            rt.r[1] = @bitCast(chk.ny);
            if (!abi.call(mapGridBoundsCheckAbi, chk.ret_addr)) return;
            if (rt.r[0] == 0 and (b == 2 or b == 0xC)) count +%= 1;
        }
    }
    rt.r[0] = count;
    rt.recompReturn(lr);
}

pub fn mapGridSpanFillCAbi() callconv(.c) void {
    if (!abi.enter(0x08009994)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const center = readGridByte(0x080099C8, 0x080099CC, 0x080099D0, @bitCast(x), @bitCast(y));
    if (center == 7 or center == 0xD or center == 2) {
        rt.r[0] = @bitCast(@as(i32, -1));
        rt.recompReturn(lr);
        return;
    }

    const ws = abi.read32(abi.read32(0x080099C8));
    const w: i32 = @intCast(abi.read16(ws +% 0x0));
    const h: i32 = @intCast(abi.read16(ws +% 0x2));
    var count: i32 = 0;
    inline for (.{
        .{ .ok = y > 0, .nx = x, .ny = y - 1 },
        .{ .ok = y < h - 1, .nx = x, .ny = y + 1 },
        .{ .ok = x > 0, .nx = x - 1, .ny = y },
        .{ .ok = x < w - 1, .nx = x + 1, .ny = y },
    }) |chk| {
        if (chk.ok) {
            const b = readGridByte(0x080099C8, 0x08009A98, 0x08009A9C, @bitCast(chk.nx), @bitCast(chk.ny));
            if (b == 7 or b == 0xD or b == 2) count += 1;
        }
    }
    if (count == 4) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        if (!abi.call(mapGridBoundsCheckAbi, 0x08009A89)) return;
        if (rt.r[0] == 0) count = -1;
    }
    rt.r[0] = @bitCast(count);
    rt.recompReturn(lr);
}

pub fn mapGridTileReadWriteSwapAbi() callconv(.c) void {
    if (!abi.enter(0x08009E70)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const ws = abi.read32(abi.read32(0x08009F24));
    const w: i32 = @intCast(abi.read16(ws +% 0x0));
    const h: i32 = @intCast(abi.read16(ws +% 0x2));

    inline for (.{
        .{ .ok = y > 0, .nx = x, .ny = y - 1, .m_ret = @as(u32, 0x08009E83), .r_ret = @as(u32, 0x08009E91), .w_ret = @as(u32, 0x08009E9B) },
        .{ .ok = y < h - 1, .nx = x, .ny = y + 1, .m_ret = @as(u32, 0x08009EB1), .r_ret = @as(u32, 0x08009EBF), .w_ret = @as(u32, 0x08009EC9) },
        .{ .ok = x > 0, .nx = x - 1, .ny = y, .m_ret = @as(u32, 0x08009ED7), .r_ret = @as(u32, 0x08009EE5), .w_ret = @as(u32, 0x08009EEF) },
        .{ .ok = x < w - 1, .nx = x + 1, .ny = y, .m_ret = @as(u32, 0x08009F05), .r_ret = @as(u32, 0x08009F13), .w_ret = @as(u32, 0x08009F1D) },
    }) |chk| {
        if (chk.ok) {
            rt.r[0] = @bitCast(chk.nx);
            rt.r[1] = @bitCast(chk.ny);
            if (!abi.call(mapGridNeighborMaskAbi, chk.m_ret)) return;
            if (rt.r[0] != 0) {
                rt.r[0] = @bitCast(chk.nx);
                rt.r[1] = @bitCast(chk.ny);
                rt.r[2] = 1;
                if (!terrain.readTileGridCall(chk.r_ret)) return;
                rt.r[0] = @bitCast(chk.nx);
                rt.r[1] = @bitCast(chk.ny);
                rt.r[2] = 1;
                if (!terrain.writeTileGridCall(chk.w_ret)) return;
            }
        }
    }
    rt.recompReturn(lr);
}

pub fn mapGridTileAttrBranchAAbi() callconv(.c) void {
    if (!abi.enter(0x0800A224)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    if (!abi.call(mapGridBoundsCheckAbi, 0x0800A22F)) return;
    if (rt.r[0] != 0) {
        rt.r[0] = 0xFFFFFFFF;
        rt.recompReturn(lr);
        return;
    }
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    if (!terrain.queryTileAttrCall(0x0800A23B)) return;
    if (rt.r[0] == 0) {
        rt.r[0] = 0xFFFFFFFF;
        rt.recompReturn(lr);
        return;
    }
    const val = buildMask8Lut(
        x,
        y,
        0x0800A2F8,
        0x0800A2FC,
        callQueryTileAttr,
        .{ 0x0800A259, 0x0800A263, 0x0800A27B, 0x0800A28B, 0x0800A2A7, 0x0800A2C3, 0x0800A2CF, 0x0800A2E5 },
        0x10,
    ) orelse return;
    rt.r[0] = val;
    rt.recompReturn(lr);
}

pub fn mapGridTileAttrBranchBAbi() callconv(.c) void {
    if (!abi.enter(0x0800A300)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    if (!abi.call(tile_grid.menuTileCoordQueryAAbi, 0x0800A30B)) return;
    if (rt.r[0] == 0) {
        rt.r[0] = 0xFFFFFFFF;
        rt.recompReturn(lr);
        return;
    }
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    if (!abi.call(mapGridBoundsCheckAbi, 0x0800A367)) return;
    const center_mask: u32 = if (rt.r[0] == 0) 0x10 else 0;
    const val = buildMask8Lut(
        x,
        y,
        0x0800A3D4,
        0x0800A3D8,
        callQueryTileAttr,
        .{ 0x0800A329, 0x0800A333, 0x0800A34B, 0x0800A35B, 0x0800A383, 0x0800A39F, 0x0800A3AB, 0x0800A3C1 },
        center_mask,
    ) orelse return;
    rt.r[0] = val;
    rt.recompReturn(lr);
}

fn buildMask8Lut(
    x: i32,
    y: i32,
    ws_ptr_addr: u32,
    lut_addr: u32,
    comptime call_fn: fn (comptime u32) bool,
    comptime ret_addrs: [8]u32,
    center_mask: u32,
) ?u32 {
    const ws = abi.read32(abi.read32(ws_ptr_addr));
    const w: i32 = @intCast(abi.read16(ws +% 0x0));
    const h: i32 = @intCast(abi.read16(ws +% 0x2));
    var mask: u32 = 0;

    if (y > 0) {
        if (x > 0) {
            rt.r[0] = @bitCast(x - 1);
            rt.r[1] = @bitCast(y - 1);
            if (!call_fn(ret_addrs[0])) return null;
            mask = rt.r[0] << 8;
        }
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y - 1);
        if (!call_fn(ret_addrs[1])) return null;
        mask |= rt.r[0] << 7;
        if (x < w - 1) {
            rt.r[0] = @bitCast(x + 1);
            rt.r[1] = @bitCast(y - 1);
            if (!call_fn(ret_addrs[2])) return null;
            mask |= rt.r[0] << 6;
        }
    }
    if (x > 0) {
        rt.r[0] = @bitCast(x - 1);
        rt.r[1] = @bitCast(y);
        if (!call_fn(ret_addrs[3])) return null;
        mask |= rt.r[0] << 5;
    }
    mask |= center_mask;
    if (x < w - 1) {
        rt.r[0] = @bitCast(x + 1);
        rt.r[1] = @bitCast(y);
        if (!call_fn(ret_addrs[4])) return null;
        mask |= rt.r[0] << 3;
    }
    if (y < h - 1) {
        if (x > 0) {
            rt.r[0] = @bitCast(x - 1);
            rt.r[1] = @bitCast(y + 1);
            if (!call_fn(ret_addrs[5])) return null;
            mask |= rt.r[0] << 2;
        }
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y + 1);
        if (!call_fn(ret_addrs[6])) return null;
        mask |= rt.r[0] << 1;
        if (x < w - 1) {
            rt.r[0] = @bitCast(x + 1);
            rt.r[1] = @bitCast(y + 1);
            if (!call_fn(ret_addrs[7])) return null;
            mask |= rt.r[0];
        }
    }

    const lut = abi.read32(lut_addr);
    return rt.sext16(abi.read16(lut +% (mask << 1)));
}

fn callQueryTileAttr(comptime ret_addr: u32) bool {
    return terrain.queryTileAttrCall(ret_addr);
}

fn callRowScanSecondary(comptime ret_addr: u32) bool {
    return abi.call(mapGridRowScanSecondaryAbi, ret_addr);
}

pub fn mapGridTileAttrQueryOnlyAbi() callconv(.c) void {
    if (!abi.enter(0x0800A3DC)) return;
    const lr = rt.r[14];
    const val = buildMask8Lut(
        @bitCast(rt.r[0]),
        @bitCast(rt.r[1]),
        0x0800A4A4,
        0x0800A4A8,
        callQueryTileAttr,
        .{ 0x0800A3FB, 0x0800A405, 0x0800A41D, 0x0800A42D, 0x0800A44B, 0x0800A469, 0x0800A475, 0x0800A48D },
        0x10,
    ) orelse return;
    rt.r[0] = val;
    rt.recompReturn(lr);
}

pub fn mapGridSecondaryScanDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x0800A4AC)) return;
    const lr = rt.r[14];
    const val = buildMask8Lut(
        @bitCast(rt.r[0]),
        @bitCast(rt.r[1]),
        0x0800A570,
        0x0800A574,
        callRowScanSecondary,
        .{ 0x0800A4CB, 0x0800A4D5, 0x0800A4ED, 0x0800A4FD, 0x0800A517, 0x0800A535, 0x0800A541, 0x0800A559 },
        0x10,
    ) orelse return;
    rt.r[0] = val;
    rt.recompReturn(lr);
}

fn passDUpdateNeighbor(
    nx: i32,
    ny: i32,
    comptime b_ret: u32,
    comptime q_ret: u32,
    comptime s_ret: u32,
    comptime f_ret: u32,
    comptime r_ret: u32,
    comptime w_ret: u32,
    comptime n_ret: u32,
) bool {
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!abi.call(mapGridBoundsCheckAbi, b_ret)) return false;
    if (rt.r[0] == 0) return true;

    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!abi.call(mapGridTileAttrBranchBAbi, q_ret)) return false;
    var do_write = (@as(i32, @bitCast(rt.r[0])) < 0);
    if (!do_write) {
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        if (!abi.call(mapGridSpanFillAAbi, s_ret)) return false;
        if (rt.r[0] == 0) {
            do_write = true;
        } else {
            rt.r[0] = @bitCast(nx);
            rt.r[1] = @bitCast(ny);
            if (!abi.call(mapGridTileAttrFetchAbi, f_ret)) return false;
            do_write = (rt.r[0] == 0);
        }
    }
    if (do_write) {
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        rt.r[2] = 7;
        if (!terrain.readTileGridCall(r_ret)) return false;
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        rt.r[2] = 0x2A;
        if (!terrain.writeTileGridCall(w_ret)) return false;
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        if (!abi.call(mapGridNeighborRebuildAbi, n_ret)) return false;
    }
    return true;
}

pub fn mapTileLayerPassDAbi() callconv(.c) void {
    if (!abi.enter(0x0800A8F4)) return;
    const x0 = rt.r[4];
    const y0 = rt.r[5];
    const x: i32 = @bitCast(rt.r[6]);
    const y: i32 = @bitCast(rt.r[7]);

    rt.r[1] = y0;
    rt.r[2] = 0x2A;
    if (!terrain.writeTileGridCall(0x0800A8FD)) return;

    rt.r[0] = x0;
    rt.r[1] = y0;
    if (!abi.call(mapGridNeighborRebuildAbi, 0x0800A905)) return;

    if (x > 0) {
        if (!passDUpdateNeighbor(x - 1, y, 0x0800A913, 0x0800A91F, 0x0800A92B, 0x0800A937, 0x0800A945, 0x0800A94F, 0x0800A957)) return;
    }
    const w: i32 = @intCast(abi.read16(abi.read32(abi.read32(0x0800A9B8)) +% 0x0));
    if (x < w - 1) {
        if (!passDUpdateNeighbor(x + 1, y, 0x0800A96D, 0x0800A979, 0x0800A985, 0x0800A991, 0x0800A99F, 0x0800A9A9, 0x0800A9B1)) return;
    }

    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn mapTileCompositeDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x0800A9BC)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    if (!abi.call(mapGridTileAttrBranchAAbi, 0x0800A9C7)) return;
    var val: i32 = @bitCast(rt.r[0]);
    if (val < 0) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }
    if (val == 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(mapGridTileAttrBranchAAbi, 0x0800AA07)) return;
        if (@as(i32, @bitCast(rt.r[0])) < 0) {
            rt.r[0] = 0;
            rt.recompReturn(lr);
            return;
        }
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(mapGridTileAttrQueryOnlyAbi, 0x0800AA13)) return;
        val = @bitCast(rt.r[0]);
        if (val == 0) {
            rt.r[0] = 0;
            rt.recompReturn(lr);
            return;
        }
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(mapGridSecondaryScanDispatchAbi, 0x0800AA21)) return;
        if (rt.r[0] != 0) val = @bitCast(rt.r[0]);
        rt.r[0] = if (val > 0) 1 else 0;
        rt.recompReturn(lr);
        return;
    }

    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(mapGridSecondaryScanDispatchAbi, 0x0800A9D9)) return;
    const sec: i32 = @bitCast(rt.r[0]);
    if (sec == 0) {
        rt.r[0] = 1;
        rt.recompReturn(lr);
        return;
    }
    if (sec < 0) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }
    const hi = @as(u32, @bitCast(val)) & 0xFE00;
    rt.r[0] = if (hi == 0x4000 or hi == 0x2000 or hi == 0) 1 else 0;
    rt.recompReturn(lr);
}

pub fn mapTileAttrLookupCheckedAbi() callconv(.c) void {
    if (!abi.enter(0x0800B038)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    if (readGridByte(0x0800B06C, 0x0800B070, 0x0800B074, @bitCast(x), @bitCast(y)) == 0x13) {
        rt.r[0] = @bitCast(@as(i32, -1));
        rt.recompReturn(lr);
        return;
    }
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    if (!abi.call(mapGridBoundsCheckAbi, 0x0800B063)) return;
    if (rt.r[0] != 0) {
        rt.r[0] = @bitCast(@as(i32, -1));
        rt.recompReturn(lr);
        return;
    }

    const ws = abi.read32(abi.read32(0x0800B06C));
    const w: i32 = @intCast(abi.read16(ws +% 0x0));
    const h: i32 = @intCast(abi.read16(ws +% 0x2));
    var sum: i32 = 0;
    if (y > 1) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y - 1);
        if (!terrain.queryTileAttrCall(0x0800B087)) return;
        sum +%= @as(i32, @bitCast(rt.r[0]));
    }
    if (y < h - 1) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y + 1);
        if (!terrain.queryTileAttrCall(0x0800B09B)) return;
        sum +%= @as(i32, @bitCast(rt.r[0]));
    }
    if (x > 0) {
        rt.r[0] = @bitCast(x - 1);
        rt.r[1] = @bitCast(y);
        if (!terrain.queryTileAttrCall(0x0800B0A9)) return;
        sum +%= @as(i32, @bitCast(rt.r[0]));
    }
    if (x < w - 1) {
        rt.r[0] = @bitCast(x + 1);
        rt.r[1] = @bitCast(y);
        if (!terrain.queryTileAttrCall(0x0800B0BD)) return;
        sum +%= @as(i32, @bitCast(rt.r[0]));
    }
    rt.r[0] = @bitCast(if (sum == 4) @as(i32, -1) else sum);
    rt.recompReturn(lr);
}

pub fn mapTileGridAndMenuSyncAbi() callconv(.c) void {
    if (!abi.enter(0x0800B5B0)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    if (!abi.call(mapTileAttrLookupCheckedAbi, 0x0800B5BB)) return;
    if (@as(i32, @bitCast(rt.r[0])) < 0) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }

    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(tile_grid.menuTileGridOverlayRenderAbi, 0x0800B5CB)) return;

    const saved = readGridByte(0x0800B60C, 0x0800B610, 0x0800B614, x, y);
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = 0xD;
    if (!terrain.readTileGridCall(0x0800B5ED)) return;

    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(mapTileAttrEvalPrimaryAbi, 0x0800B5F5)) return;
    const attr: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    if (attr < 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = saved;
        if (!terrain.readTileGridCall(0x0800B607)) return;
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }

    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = @bitCast(attr);
    if (!terrain.writeTileGridCall(0x0800B621)) return;

    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = 7;
    if (!abi.call(tile_grid.menuTileGridDispatchCoreAbi, 0x0800B62B)) return;
    if (rt.r[0] == 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(mapTileGridEvalAndWriteAbi, 0x0800B637)) return;
    }
    rt.r[0] = 1;
    rt.recompReturn(lr);
}

fn refreshNeighborIfAttr(nx: i32, ny: i32, comptime q_ret: u32, comptime r_ret: u32) bool {
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!terrain.queryTileAttrCall(q_ret)) return false;
    if (rt.r[0] != 0) {
        rt.r[2] = readGridHalf(0x080082BC, 0x080082C0, 0x080082C4, @bitCast(nx), @bitCast(ny));
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        if (!abi.call(tile_grid.menuTileGridFullRefreshAbi, r_ret)) return false;
    }
    return true;
}

pub fn mapRenderTileAttrScanAbi() callconv(.c) void {
    if (!abi.enter(0x080080E0)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const ws = abi.read32(abi.read32(0x080082BC));
    const w: i32 = @intCast(abi.read16(ws +% 0x0));
    const h: i32 = @intCast(abi.read16(ws +% 0x2));

    if (y > 0) {
        if (x > 0 and !refreshNeighborIfAttr(x - 1, y - 1, 0x080080FF, 0x08008127)) return;
        if (!refreshNeighborIfAttr(x, y - 1, 0x0800812F, 0x08008155)) return;
        if (x < w - 1 and !refreshNeighborIfAttr(x + 1, y - 1, 0x0800816D, 0x08008195)) return;
    }
    if (x > 0 and !refreshNeighborIfAttr(x - 1, y, 0x080081A3, 0x080081CB)) return;
    if (x < w - 1 and !refreshNeighborIfAttr(x + 1, y, 0x080081E1, 0x08008207)) return;
    if (y < h - 1) {
        if (x > 0 and !refreshNeighborIfAttr(x - 1, y + 1, 0x08008223, 0x08008249)) return;
        if (!refreshNeighborIfAttr(x, y + 1, 0x08008251, 0x08008277)) return;
        if (x < w - 1 and !refreshNeighborIfAttr(x + 1, y + 1, 0x0800828D, 0x080082B3)) return;
    }
    rt.recompReturn(lr);
}

fn resolveAndRefreshTile(
    x: u32,
    y: u32,
    comptime resolve_ret: u32,
    comptime minimap_ret: u32,
    comptime read_ret: u32,
    comptime refresh_ret: u32,
) bool {
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(menu.setup.menuResolveTileByteDispatchAbi, resolve_ret)) return false;
    if (rt.r[0] != 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(minimap.mapMinimapDispatchLoopAbi, minimap_ret)) return false;
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = 1;
        if (!terrain.readTileGridCall(read_ret)) return false;
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = 1;
        if (!abi.call(tile_grid.menuTileGridFullRefreshAbi, refresh_ret)) return false;
    }
    return true;
}

fn commitCursorAndFlag(x: u32, y: u32, comptime commit_ret: u32, flag_ptr_addr: u32, flag_val: u8) bool {
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(mapRenderCursorCommitAbi, commit_ret)) return false;
    abi.write8(abi.read32(abi.read32(flag_ptr_addr)) +% 0x6A, flag_val);
    return true;
}

pub fn mapRenderViewportPassAAbi() callconv(.c) void {
    if (!abi.enter(0x080082C8)) return;
    const lr = rt.r[14];
    const ws = abi.read32(abi.read32(0x08008318));
    const x = rt.sext16(abi.read16(ws +% 0x8));
    const y = rt.sext16(abi.read16(ws +% 0xA));
    const tile = readGridHalf(0x0800831C, 0x08008320, 0x08008324, x, y);
    abi.write16(ws +% 0x20, @truncate(tile));
    abi.write16(ws +% 0x0, @truncate(abi.read16(ws +% 0x0) | 0x1000));

    const mode = (abi.read16(ws +% 0x2A) & 0x1F) -% 1;
    if (mode > 0x12) {
        rt.recompReturn(lr);
        return;
    }
    const target = abi.read32(abi.read32(0x08008328) +% (mode << 2));
    switch (target & ~@as(u32, 1)) {
        0x08008378 => {
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(tile_grid.menuTileGridOverlayRenderAbi, 0x08008381)) return;
            if (!commitCursorAndFlag(x, y, 0x08008389, 0x08008394, 0x8A)) return;
        },
        0x08008398 => {
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(mapTileAttrLookupCheckedAbi, 0x080083A1)) return;
            if (@as(i32, @bitCast(rt.r[0])) >= 0) {
                if (!resolveAndRefreshTile(x, y, 0x080083AD, 0x080083B9, 0x080083C3, 0x080083CD)) return;
            }
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(mapTileGridAndMenuSyncAbi, 0x080083D5)) return;
            if (!commitCursorAndFlag(x, y, 0x08008557, 0x08008568, 0x4B)) return;
        },
        0x080083D6 => {
            if (!resolveAndRefreshTile(x, y, 0x080083DF, 0x080083EB, 0x080083F5, 0x080083FF)) return;
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(hw.syncMapCameraScrollAbi, 0x08008407)) return;
            if (!commitCursorAndFlag(x, y, 0x0800840F, 0x08008418, 0x89)) return;
        },
        0x0800841C => {
            if (!resolveAndRefreshTile(x, y, 0x08008425, 0x08008431, 0x0800843B, 0x08008445)) return;
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(mapGridOverlayDrawPassAbi, 0x0800844D)) return;
            if (rt.r[0] != 0) {
                if (!commitCursorAndFlag(x, y, 0x0800845B, 0x08008464, 0x2D)) return;
            }
        },
        0x08008468 => {
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(mapRenderFogOverlayBandAAbi, 0x08008471)) return;
            if (!commitCursorAndFlag(x, y, 0x08008479, 0x08008484, 0x89)) return;
        },
        0x08008488 => {
            if (!resolveAndRefreshTile(x, y, 0x08008491, 0x0800849D, 0x080084A7, 0x080084B1)) return;
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(mapTileOverlayChainBAbi, 0x080084B9)) return;
            if (!commitCursorAndFlag(x, y, 0x08008557, 0x08008568, 0x4B)) return;
        },
        0x080084BA => {
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(minimap.mapMinimapCompositeRenderAbi, 0x080084C3)) return;
            if (rt.r[0] != 0) {
                abi.write8(abi.read32(abi.read32(0x080084D0)) +% 0x6A, 0x8A);
            }
        },
        0x080084D4 => {
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(minimap.mapMinimapBorderAndTilesDrawAbi, 0x080084DD)) return;
            if (!commitCursorAndFlag(x, y, 0x08008557, 0x08008568, 0x4B)) return;
        },
        0x080084DE => {
            rt.r[2] = abi.read16(abi.read32(abi.read32(0x08008318)) +% 0x2A);
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(minimap.mapMinimapTerrainLayerAAbi, 0x080084EB)) return;
            if (!commitCursorAndFlag(x, y, 0x080084F3, 0x08008318, 0x88)) return;
        },
        0x080084FA => {
            rt.r[2] = abi.read16(abi.read32(abi.read32(0x08008318)) +% 0x2A);
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(minimap.mapMinimapTerrainLayerAAbi, 0x08008507)) return;
            if (!commitCursorAndFlag(x, y, 0x0800850F, 0x08008318, 0x87)) return;
        },
        0x08008516 => {
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(menu.setup.menuResolveTileByteDispatchAbi, 0x0800851F)) return;
            if (rt.r[0] != 0) {
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(minimap.mapMinimapDispatchLoopAbi, 0x0800852B)) return;
            }
            rt.r[0] = x;
            rt.r[1] = y;
            rt.r[2] = 1;
            if (!terrain.readTileGridCall(0x08008535)) return;
            rt.r[0] = x;
            rt.r[1] = y;
            rt.r[2] = 1;
            if (!abi.call(tile_grid.menuTileGridFullRefreshAbi, 0x0800853F)) return;
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(hw.renderMapTerrainOverlayAbi, 0x08008547)) return;
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(minimap.mapMinimapFogTileStepAbi, 0x0800854F)) return;
            if (!commitCursorAndFlag(x, y, 0x08008557, 0x08008568, 0x4B)) return;
        },
        0x08008560 => {},
        else => {
            dispatch.awre_cpu_bx(target | 1);
            return;
        },
    }
    rt.recompReturn(lr);
}

pub fn mapRenderUnitsAndOverlayAbi() callconv(.c) void {
    if (!abi.enter(0x080085A4)) return;
    const lr = rt.r[14];
    const ws = abi.read32(abi.read32(0x080085F8));
    const faction: i32 = @as(i8, @bitCast(abi.read8(ws +% 0x2F)));
    abi.write16(abi.read32(0x080085F4), @truncate(@as(u32, @bitCast(faction))));
    abi.write16(abi.read32(0x080085FC), @truncate(@as(u32, @bitCast(faction - 1)) << 6));

    const cx = rt.sext16(abi.read16(ws +% 0x8));
    const cy = rt.sext16(abi.read16(ws +% 0xA));
    const cur_val = abi.read16(ws +% 0x24);

    if (cur_val == 0x19) {
        rt.r[0] = 1;
        rt.r[1] = cx;
        rt.r[2] = cy;
        if (!abi.call(mapRenderFocusCursorUnitAbi, 0x080085E5)) return;
        if (rt.r[0] == 0) {
            rt.r[0] = 0;
            rt.recompReturn(lr);
            return;
        }
        if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x080085EF)) return;
        if (!abi.call(menu.setup.menuCacheModeFactionValuesAbi, 0x080086F9)) return;
        rt.r[0] = 2;
        rt.recompReturn(lr);
        return;
    }

    rt.r[0] = cx;
    rt.r[1] = cy;
    if (!abi.call(mapRenderCursorStateSyncAbi, 0x08008609)) return;
    const prev_state = rt.r[0];
    const ws2 = abi.read32(abi.read32(0x080085F8));
    if (prev_state == abi.read16(ws2 +% 0x24)) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }

    var check_val: i32 = @bitCast(prev_state);
    if (prev_state == 0x19) {
        check_val = -1;
    } else {
        const fac2: i32 = @as(i8, @bitCast(abi.read8(ws2 +% 0x2F)));
        rt.r[0] = @bitCast(fac2);
        if (!abi.call(unit.records.countArmyUnits, 0x08008623)) return;
        if (@as(i32, @bitCast(rt.r[0])) > 0x31) {
            const ws3 = abi.read32(abi.read32(0x080085F8));
            const fac3: i32 = @as(i8, @bitCast(abi.read8(ws3 +% 0x2F)));
            const army_slot = (@as(i32, @bitCast(prev_state)) >> 6) + 1;
            if (army_slot != fac3) {
                rt.r[0] = 0xFFFFFFFF;
                rt.recompReturn(lr);
                return;
            }
        }
    }

    const tile = readGridByte(0x080086D4, 0x080086D8, 0x080086DC, cx, cy) & 0x1F;
    const ws4 = abi.read32(abi.read32(0x080086E4));
    const cur_masked = abi.read16(ws4 +% 0x24) & 0x3F;
    const row_off = ((cur_masked << 3) -% cur_masked) << 4;
    const idx_byte = abi.read8(abi.read32(0x080086E0) +% row_off +% 0x60);
    const entry = abi.read8(abi.read32(0x080086D0) +% (idx_byte * 20) +% tile);
    if (entry == 0xFF) {
        rt.r[0] = 0xFFFFFFFF;
        rt.recompReturn(lr);
        return;
    }

    if (check_val > 0) {
        rt.r[0] = 0;
        rt.r[1] = cx;
        rt.r[2] = cy;
        if (!abi.call(mapRenderFocusCursorUnitAbi, 0x0800869B)) return;
    }

    const ws5 = abi.read32(abi.read32(0x080086E4));
    const fac5: i32 = @as(i8, @bitCast(abi.read8(ws5 +% 0x2F)));
    rt.r[0] = @bitCast(fac5);
    if (!abi.call(unit.records.countArmyUnits, 0x080086AB)) return;
    if (@as(i32, @bitCast(rt.r[0])) > 0x31) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }

    const ws6 = abi.read32(abi.read32(0x080086E4));
    rt.r[0] = cx;
    rt.r[1] = cy;
    rt.r[2] = abi.read16(ws6 +% 0x24) & 0x3F;
    if (!abi.call(unit.records.spawnMapUnit, 0x080086C1)) return;
    if ((rt.r[0] & 0xFF) != 1) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }
    if (!abi.call(menu.setup.menuCacheModeFactionValuesAbi, 0x080086F9)) return;
    rt.r[0] = 1;
    rt.recompReturn(lr);
}

pub fn mapRenderTileScanLoopAAbi() callconv(.c) void {
    if (!abi.enter(0x08008ED4)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const tile = readGridByte(0x08008F1C, 0x08008F20, 0x08008F24, rt.r[0], rt.r[1]);
    if (tile == 0xC) {
        rt.r[0] = 1;
        rt.recompReturn(lr);
        return;
    }
    if (tile == 0x7 or tile == 0xD or tile == 0x13) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        if (!abi.call(mapRenderFogClearCheckAAbi, 0x08008F0D)) return;
        const idx = rt.r[0] -% 1;
        if (idx <= 0xD) {
            const target = abi.read32(abi.read32(0x08008F28) +% (idx << 2));
            switch (target & ~@as(u32, 1)) {
                0x08008F64 => {
                    rt.r[0] = @bitCast(x);
                    rt.r[1] = @bitCast(y);
                    if (!abi.call(mapRenderGridRowStepAbi, 0x08008F6D)) return;
                    rt.r[0] = 1;
                },
                0x0800909A => rt.r[0] = 1,
                0x080090AC => rt.r[0] = 0,
                else => {
                    dispatch.awre_cpu_bx(target | 1);
                    return;
                },
            }
        } else {
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y);
            if (!abi.call(mapRenderTileFlagsMaskAbi, 0x08008F77)) return;
            rt.r[0] = if (@as(i32, @bitCast(rt.r[0])) > 0) 1 else 0;
        }
        rt.recompReturn(lr);
        return;
    }

    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    if (!abi.call(mapGridNeighborMaskAbi, 0x08008F89)) return;
    if (rt.r[0] == 0) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    if (!abi.call(mapRenderGridRowStepAbi, 0x08008F99)) return;
    if (rt.r[0] > 9) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }

    const target = abi.read32(abi.read32(0x08008FA8) +% (rt.r[0] << 2));
    var out: u32 = 0;
    switch (target & ~@as(u32, 1)) {
        0x08008FD4 => {
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y);
            if (!abi.call(mapRenderFogClearCheckAAbi, 0x08008FDD)) return;
            if ((rt.r[0] & 6) != 0) {
                out = 1;
            } else {
                const ws = abi.read32(abi.read32(0x08009030));
                const w: i32 = @intCast(abi.read16(ws +% 0x0));
                if (x > 0 and readGridByte(0x08009030, 0x08009034, 0x08009038, @bitCast(x - 1), @bitCast(y)) == 0xC) {
                    out = 1;
                } else if (x < w - 1 and readGridByte(0x08009030, 0x08009034, 0x08009038, @bitCast(x + 1), @bitCast(y)) == 0xC) {
                    out = 1;
                }
            }
        },
        0x0800903C => {
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y);
            if (!abi.call(mapRenderFogClearCheckAAbi, 0x08009045)) return;
            if ((rt.r[0] & 9) != 0) {
                out = 1;
            } else {
                const ws = abi.read32(abi.read32(0x080090A0));
                const h: i32 = @intCast(abi.read16(ws +% 0x2));
                if (y > 0 and readGridByte(0x080090A0, 0x080090A4, 0x080090A8, @bitCast(x), @bitCast(y - 1)) == 0xC) {
                    out = 1;
                } else if (y < h - 1 and readGridByte(0x080090A0, 0x080090A4, 0x080090A8, @bitCast(x), @bitCast(y + 1)) == 0xC) {
                    out = 1;
                }
            }
        },
        0x08009096 => {},
        else => {
            dispatch.awre_cpu_bx(target | 1);
            return;
        },
    }
    rt.r[0] = out;
    rt.recompReturn(lr);
}

fn queryAttrAt(nx: i32, ny: i32, comptime ret_addr: u32) ?bool {
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!terrain.queryTileAttrCall(ret_addr)) return null;
    return rt.r[0] != 0;
}

pub fn mapGridTileAttrFetchAbi() callconv(.c) void {
    if (!abi.enter(0x08009100)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const ws = abi.read32(abi.read32(0x08009134));
    const w: i32 = @intCast(abi.read16(ws +% 0x0));
    const h: i32 = @intCast(abi.read16(ws +% 0x2));
    const tile = readGridHalf(0x08009134, 0x08009138, 0x0800913C, rt.r[0], rt.r[1]);

    var hit = false;
    switch (tile) {
        0xFC => if (y > 0) {
            if (queryAttrAt(x, y - 1, 0x08009163) orelse return) {
                hit = true;
            } else {
                if (x > 0 and (queryAttrAt(x - 1, y - 1, 0x0800917F) orelse return)) {
                    hit = queryAttrAt(x - 1, y, 0x0800918D) orelse return;
                }
                if (!hit and x < w - 1) {
                    hit = (queryAttrAt(x + 1, y - 1, 0x080091B1) orelse return) or
                        (queryAttrAt(x + 1, y, 0x080092C9) orelse return);
                }
            }
        },
        0xFD => if (x < w - 1) {
            if (queryAttrAt(x + 1, y, 0x080091D5) orelse return) {
                hit = true;
            } else {
                if (y > 0) {
                    hit = (queryAttrAt(x + 1, y - 1, 0x080091EF) orelse return) or
                        (queryAttrAt(x, y - 1, 0x080091FB) orelse return);
                }
                if (!hit and y < h - 1) {
                    hit = (queryAttrAt(x + 1, y + 1, 0x080092BD) orelse return) or
                        (queryAttrAt(x, y + 1, 0x080092C9) orelse return);
                }
            }
        },
        0x11C => if (y < h - 1) {
            if (queryAttrAt(x, y + 1, 0x08009213) orelse return) {
                hit = true;
            } else {
                if (x > 0) {
                    hit = (queryAttrAt(x - 1, y + 1, 0x0800922D) orelse return) or
                        (queryAttrAt(x - 1, y, 0x08009239) orelse return);
                }
                if (!hit and x < w - 1) {
                    hit = (queryAttrAt(x + 1, y + 1, 0x08009259) orelse return) or
                        (queryAttrAt(x + 1, y, 0x080092C9) orelse return);
                }
            }
        },
        0x11D => if (x > 0) {
            if (queryAttrAt(x - 1, y, 0x08009277) orelse return) {
                hit = true;
            } else {
                if (y > 0) {
                    hit = (queryAttrAt(x - 1, y - 1, 0x08009291) orelse return) or
                        (queryAttrAt(x, y - 1, 0x0800929D) orelse return);
                }
                if (!hit and y < h - 1) {
                    hit = (queryAttrAt(x - 1, y + 1, 0x080092BD) orelse return) or
                        (queryAttrAt(x, y + 1, 0x080092C9) orelse return);
                }
            }
        },
        else => {},
    }
    rt.r[0] = @intFromBool(hit);
    rt.recompReturn(lr);
}

pub fn mapGridRowScanPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x08009340)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    var flag: u32 = 0;
    const tile_b = readGridByte(0x08009410, 0x08009414, 0x08009418, rt.r[0], rt.r[1]);

    if (tile_b == 0xC) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        if (!abi.call(mapGridSpanFillAAbi, 0x08009379)) return;
        flag = @intFromBool(rt.r[0] != 0);

        const ws = abi.read32(abi.read32(0x08009410));
        const w: i32 = @intCast(abi.read16(ws +% 0x0));
        const h: i32 = @intCast(abi.read16(ws +% 0x2));
        const tile_h = readGridHalf(0x08009410, 0x08009414, 0x0800941C, @bitCast(x), @bitCast(y));

        if (tile_h == 0x16 or tile_h == 0x36) {
            if (x > 0) {
                rt.r[0] = @bitCast(x - 1);
                rt.r[1] = @bitCast(y);
                if (!abi.call(mapGridRowBoundsStepAbi, 0x080093AB)) return;
                if (rt.r[0] != 0) flag = 0;
            }
            if (x < w - 1) {
                rt.r[0] = @bitCast(x + 1);
                rt.r[1] = @bitCast(y);
                if (!abi.call(mapGridRowBoundsStepAbi, 0x080093C5)) return;
                if (rt.r[0] != 0) flag = 0;
            }
            if (flag != 0) {
                var c: u32 = 0;
                if (x > 0 and readGridByte(0x08009410, 0x08009414, 0x08009418, @bitCast(x - 1), @bitCast(y)) == 0xC) {
                    c = 1;
                }
                if (x < w - 1 and readGridByte(0x08009410, 0x08009414, 0x080094C8, @bitCast(x + 1), @bitCast(y)) == 0xC) {
                    c += 1;
                }
                if (c <= 1) flag = 0;
            }
        } else {
            if (y > 0) {
                rt.r[0] = @bitCast(x);
                rt.r[1] = @bitCast(y - 1);
                if (!abi.call(mapGridRowBoundsStepAbi, 0x0800942D)) return;
                if (rt.r[0] != 0) flag = 0;
            }
            if (y < h - 1) {
                rt.r[0] = @bitCast(x);
                rt.r[1] = @bitCast(y + 1);
                if (!abi.call(mapGridRowBoundsStepAbi, 0x08009447)) return;
                if (rt.r[0] != 0) flag = 0;
            }
            if (flag != 0) {
                var c: u32 = 0;
                if (y > 0 and readGridByte(0x080094C0, 0x080094C4, 0x080094C8, @bitCast(x), @bitCast(y - 1)) == 0xC) {
                    c = 1;
                }
                if (y < h - 1 and readGridByte(0x080094C0, 0x080094C4, 0x080094C8, @bitCast(x), @bitCast(y + 1)) == 0xC) {
                    c += 1;
                }
                if (c <= 1) flag = 0;
            }
        }
    }

    rt.r[0] = if (tile_b == 2 or flag != 0) 1 else 0;
    rt.recompReturn(lr);
}

pub fn mapGridRowScanSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x080094CC)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    var flag: u32 = 0;
    const tile_b = readGridByte(0x080095E0, 0x080095E4, 0x080095E8, rt.r[0], rt.r[1]);

    if (tile_b == 0xC) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        if (!abi.call(mapGridSpanFillBAbi, 0x08009507)) return;
        flag = @intFromBool(rt.r[0] != 0);

        const ws = abi.read32(abi.read32(0x080095E0));
        const w: i32 = @intCast(abi.read16(ws +% 0x0));
        const h: i32 = @intCast(abi.read16(ws +% 0x2));
        const tile_h = readGridHalf(0x080095E0, 0x080095E4, 0x080095EC, @bitCast(x), @bitCast(y));

        if (tile_h == 0x16 or tile_h == 0x36) {
            if (x > 0) {
                rt.r[0] = @bitCast(x - 1);
                rt.r[1] = @bitCast(y);
                if (!abi.call(mapGridRowBoundsStepAbi, 0x08009539)) return;
                if (rt.r[0] != 0) flag = 0;
            }
            if (x < w - 1) {
                rt.r[0] = @bitCast(x + 1);
                rt.r[1] = @bitCast(y);
                if (!abi.call(mapGridRowBoundsStepAbi, 0x08009555)) return;
                if (rt.r[0] != 0) flag = 0;
            }
            if (flag != 0) {
                var c: u32 = 0;
                if (x > 0 and readGridByte(0x080095E0, 0x080095E4, 0x080095E8, @bitCast(x - 1), @bitCast(y)) == 0xC) {
                    const lh = readGridHalf(0x080095E0, 0x080095E4, 0x080095EC, @bitCast(x - 1), @bitCast(y));
                    if (lh == 0x16 or lh == 0x36) c = 1;
                }
                if (x < w - 1 and readGridByte(0x080095E0, 0x080095E4, 0x080095E8, @bitCast(x + 1), @bitCast(y)) == 0xC) {
                    const rh = readGridHalf(0x080095E0, 0x080095E4, 0x080095EC, @bitCast(x + 1), @bitCast(y));
                    if (rh == 0x16 or rh == 0x36) c += 1;
                }
                if (c <= 1) flag = 0;
            }
        } else {
            if (y > 0) {
                rt.r[0] = @bitCast(x);
                rt.r[1] = @bitCast(y - 1);
                if (!abi.call(mapGridRowBoundsStepAbi, 0x080095FD)) return;
                if (rt.r[0] != 0) flag = 0;
            }
            if (y < h - 1) {
                rt.r[0] = @bitCast(x);
                rt.r[1] = @bitCast(y + 1);
                if (!abi.call(mapGridRowBoundsStepAbi, 0x08009619)) return;
                if (rt.r[0] != 0) flag = 0;
            }
            if (flag != 0) {
                var c: u32 = 0;
                if (y > 0 and readGridByte(0x080096E4, 0x080096E8, 0x080096EC, @bitCast(x), @bitCast(y - 1)) == 0xC) {
                    const uh = readGridHalf(0x080096E4, 0x080096E8, 0x080096F0, @bitCast(x), @bitCast(y - 1));
                    if (uh == 0x13 or readGridHalf(0x080096E4, 0x080096E8, 0x080096F0, @bitCast(x), @bitCast(y + 1)) == 0x14) {
                        c = 1;
                    }
                }
                if (y < h - 1 and readGridByte(0x080096E4, 0x080096E8, 0x080096EC, @bitCast(x), @bitCast(y + 1)) == 0xC) {
                    const uh = readGridHalf(0x080096E4, 0x080096E8, 0x080096F0, @bitCast(x), @bitCast(y - 1));
                    if (uh == 0x13 or readGridHalf(0x080096E4, 0x080096E8, 0x080096F0, @bitCast(x), @bitCast(y + 1)) == 0x14) {
                        c += 1;
                    }
                }
                if (c <= 1) flag = 0;
            }
        }
    }

    rt.r[0] = if (tile_b == 2 or flag != 0) 1 else 0;
    rt.recompReturn(lr);
}

fn commitOverlayAttr(
    x: i32,
    y: i32,
    val: u32,
    comptime read_ret: u32,
    comptime write_ret: u32,
) bool {
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    rt.r[2] = 2;
    if (!terrain.readTileGridCall(read_ret)) return false;
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    rt.r[2] = val;
    return terrain.writeTileGridCall(write_ret);
}

pub fn mapGridOverlayDrawPassAbi() callconv(.c) void {
    if (!abi.enter(0x08009AA0)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);

    if (!abi.call(mapGridTileAttrBranchAAbi, 0x08009AAF)) return;
    var attr: i32 = @bitCast(rt.r[0]);
    if (attr < 0) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }

    if (attr == 0) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        if (!abi.call(mapGridTileAttrBranchAAbi, 0x08009B37)) return;
        if (@as(i32, @bitCast(rt.r[0])) < 0) {
            rt.r[0] = 0;
            rt.recompReturn(lr);
            return;
        }
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        if (!abi.call(mapGridTileAttrQueryOnlyAbi, 0x08009B43)) return;
        attr = @bitCast(rt.r[0]);
        if (attr == 0) {
            rt.r[0] = 0;
            rt.recompReturn(lr);
            return;
        }
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        if (!abi.call(mapGridSecondaryScanDispatchAbi, 0x08009B51)) return;
        const sec: i32 = @bitCast(rt.r[0]);
        if (sec != 0) attr = sec;
        if (attr <= 0) {
            rt.r[0] = 0;
            rt.recompReturn(lr);
            return;
        }
        if (!commitOverlayAttr(x, y, @bitCast(attr), 0x08009B67, 0x08009B71)) return;
    } else {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        if (!abi.call(mapGridSecondaryScanDispatchAbi, 0x08009AC5)) return;
        const sec: i32 = @bitCast(rt.r[0]);
        if (sec == 0) {
            if (!commitOverlayAttr(x, y, @bitCast(attr), 0x08009B67, 0x08009B71)) return;
        } else if (sec < 0) {
            rt.r[0] = 0;
            rt.recompReturn(lr);
            return;
        } else {
            const masked = @as(u32, @bitCast(attr)) & 0xFE00;
            if (masked == 0x4000) {
                if (!commitOverlayAttr(x, y, @bitCast(sec), 0x08009AED, 0x08009AF7)) return;
            } else if (masked == 0x2000) {
                if (!commitOverlayAttr(x, y, @bitCast(sec), 0x08009B09, 0x08009B13)) return;
            } else if (masked == 0) {
                if (!commitOverlayAttr(x, y, @bitCast(sec), 0x08009B23, 0x08009B2D)) return;
            }
        }
    }

    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    if (!abi.call(mapGridFullLayerRefreshAbi, 0x08009B79)) return;
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    if (!abi.call(mapGridSpanFillAAbi, 0x08009B81)) return;
    if (rt.r[0] != 0) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        if (!abi.call(mapGridTileUpdateChainAbi, 0x08009B8D)) return;
    }

    if (y > 0) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y - 1);
        rt.r[2] = 1;
        if (!abi.call(tile_grid.menuTileGridDispatchCoreAbi, 0x08009B9D)) return;
        if (rt.r[0] != 0) {
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y - 1);
            rt.r[2] = 1;
            if (!terrain.writeTileGridCall(0x08009BAB)) return;
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y - 1);
            if (!abi.call(tile_grid.menuTileWriteDirectAbi, 0x08009BB3)) return;
            if (readGridByte(0x08009C18, 0x08009C1C, 0x08009C20, @bitCast(x), @bitCast(y)) == 3) {
                rt.r[0] = @bitCast(x);
                rt.r[1] = @bitCast(y);
                if (!abi.call(mapTileOverlayChainBAbi, 0x08009BD7)) return;
            }
        }
    }

    const ws = abi.read32(abi.read32(0x08009C18));
    const h: i32 = @intCast(abi.read16(ws +% 0x2));
    if (y < h - 1) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y + 1);
        rt.r[2] = 1;
        if (!abi.call(tile_grid.menuTileGridDispatchCoreAbi, 0x08009BEF)) return;
        if (rt.r[0] != 0) {
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y + 1);
            rt.r[2] = 1;
            if (!abi.call(tile_grid.menuTileGridFullRefreshAbi, 0x08009BFD)) return;
        }
    }

    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    if (!abi.call(tile_grid.menuTileGridCommitWriteAbi, 0x08009C05)) return;
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    if (!abi.call(hw.renderMapTerrainOverlayAbi, 0x08009C0D)) return;
    rt.r[0] = 1;
    rt.recompReturn(lr);
}

fn updateChainNeighbor(
    nx: i32,
    ny: i32,
    expected_half: u32,
    check_dir: u32,
    write_val: u32,
    sync_nx: i32,
    sync_ny: i32,
    check_sync_bound: bool,
    comptime q_ret: u32,
    comptime span_ret: u32,
    comptime r_ret: u32,
    comptime w_ret: u32,
    comptime s_ret: u32,
) bool {
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!abi.call(tile_grid.menuTileCoordQueryAAbi, q_ret)) return false;
    if (rt.r[0] != 0) return true;
    if (readGridHalf(0x08009E5C, 0x08009E60, 0x08009E64, @bitCast(nx), @bitCast(ny)) != expected_half) return true;
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    rt.r[2] = check_dir;
    if (!abi.call(mapTileAttrCheckSpanAbi, span_ret)) return false;
    if (rt.r[0] != 0) return true;
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    rt.r[2] = 2;
    if (!terrain.readTileGridCall(r_ret)) return false;
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    rt.r[2] = write_val;
    if (!terrain.writeTileGridCall(w_ret)) return false;
    if (check_sync_bound and readGridByte(0x08009E5C, 0x08009E60, 0x08009E6C, @bitCast(sync_nx), @bitCast(sync_ny)) == 0xD) {
        rt.r[0] = @bitCast(sync_nx);
        rt.r[1] = @bitCast(sync_ny);
        if (!abi.call(mapTileGridAndMenuSyncAbi, s_ret)) return false;
    }
    return true;
}

pub fn mapGridTileUpdateChainAbi() callconv(.c) void {
    if (!abi.enter(0x08009C24)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const ws = abi.read32(abi.read32(0x08009E5C));
    const w: i32 = @intCast(abi.read16(ws +% 0x0));
    const h: i32 = @intCast(abi.read16(ws +% 0x2));
    const cur_tile = readGridHalf(0x08009E5C, 0x08009E60, 0x08009E64, rt.r[0], rt.r[1]);

    if (cur_tile == 0x39) {
        if (x > 0 and !updateChainNeighbor(
            x - 1,
            y,
            0x39,
            0,
            abi.read32(0x08009E68),
            x - 1,
            y - 1,
            y > 0,
            0x08009C69,
            0x08009C91,
            0x08009C9F,
            0x08009CA9,
            0x08009CD1,
        )) return;
        if (x < w - 1 and !updateChainNeighbor(
            x + 1,
            y,
            0x39,
            1,
            0xFD,
            x + 1,
            y - 1,
            y > 0,
            0x08009CE7,
            0x08009D13,
            0x08009D21,
            0x08009D2B,
            0x08009D51,
        )) return;
    } else if (cur_tile == 0x18) {
        if (y > 0 and !updateChainNeighbor(
            x,
            y - 1,
            0x18,
            2,
            0xFC,
            x - 1,
            y - 1,
            x > 0,
            0x08009D65,
            0x08009D95,
            0x08009DA3,
            0x08009DAD,
            0x08009DD1,
        )) return;
        if (y < h - 1 and !updateChainNeighbor(
            x,
            y + 1,
            0x18,
            4,
            0x11C,
            x - 1,
            y + 1,
            x > 0,
            0x08009DE7,
            0x08009E11,
            0x08009E1F,
            0x08009E2B,
            0x08009E4D,
        )) return;
    }
    rt.recompReturn(lr);
}

fn rebuildNeighborCell(
    nx: i32,
    ny: i32,
    comptime n_ret: u32,
    comptime comp_ret: u32,
    comptime r2_ret: u32,
    comptime w2_ret: u32,
    comptime b_ret: u32,
    comptime br_ret: u32,
    comptime r7_ret: u32,
    comptime w7_ret: u32,
) bool {
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!abi.call(mapGridNeighborMaskAbi, n_ret)) return false;
    if (rt.r[0] != 0) {
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        if (!abi.call(mapGridCompositeEvalAbi, comp_ret)) return false;
        const val: i32 = @bitCast(rt.r[0]);
        if (val > 0) {
            rt.r[0] = @bitCast(nx);
            rt.r[1] = @bitCast(ny);
            rt.r[2] = 2;
            if (!terrain.readTileGridCall(r2_ret)) return false;
            rt.r[0] = @bitCast(nx);
            rt.r[1] = @bitCast(ny);
            rt.r[2] = @bitCast(val);
            if (!terrain.writeTileGridCall(w2_ret)) return false;
        }
    } else {
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        if (!abi.call(mapGridBoundsCheckAbi, b_ret)) return false;
        if (rt.r[0] != 0) {
            rt.r[0] = @bitCast(nx);
            rt.r[1] = @bitCast(ny);
            if (!abi.call(mapGridTileAttrBranchBAbi, br_ret)) return false;
            if (rt.r[0] == 0) {
                rt.r[0] = @bitCast(nx);
                rt.r[1] = @bitCast(ny);
                rt.r[2] = 7;
                if (!terrain.readTileGridCall(r7_ret)) return false;
                rt.r[0] = @bitCast(nx);
                rt.r[1] = @bitCast(ny);
                rt.r[2] = 0x2A;
                if (!terrain.writeTileGridCall(w7_ret)) return false;
            }
        }
    }
    return true;
}

pub fn mapGridNeighborRebuildAbi() callconv(.c) void {
    if (!abi.enter(0x08009F54)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);

    if (y > 0 and !rebuildNeighborCell(x, y - 1, 0x08009F67, 0x08009F73, 0x08009F83, 0x08009F8D, 0x08009F97, 0x08009FA3, 0x08009FB1, 0x08009FBB)) return;
    const ws_y = abi.read32(abi.read32(0x08009FF8));
    const h: i32 = @intCast(abi.read16(ws_y +% 0x2));
    if (y < h - 1 and !rebuildNeighborCell(x, y + 1, 0x08009FD1, 0x08009FDD, 0x08009FED, 0x08009FF7, 0x0800A005, 0x0800A011, 0x0800A01F, 0x0800A029)) return;
    if (x > 0 and !rebuildNeighborCell(x - 1, y, 0x0800A037, 0x0800A043, 0x0800A053, 0x0800A05D, 0x0800A067, 0x0800A073, 0x0800A081, 0x0800A08B)) return;
    const ws_x = abi.read32(abi.read32(0x0800A0C8));
    const w: i32 = @intCast(abi.read16(ws_x +% 0x0));
    if (x < w - 1 and !rebuildNeighborCell(x + 1, y, 0x0800A0A1, 0x0800A0AD, 0x0800A0BD, 0x0800A0C7, 0x0800A0D5, 0x0800A0E1, 0x0800A0EF, 0x0800A0F9)) return;
    rt.recompReturn(lr);
}

fn refreshLayerNeighbor(
    nx: i32,
    ny: i32,
    comptime n_ret: u32,
    comptime sec_ret: u32,
    comptime batch_ret: u32,
    comptime w_ret: u32,
    comptime chain_ret: u32,
) bool {
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!abi.call(mapGridNeighborMaskAbi, n_ret)) return false;
    if (rt.r[0] == 0) return true;

    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!abi.call(mapGridSecondaryScanDispatchAbi, sec_ret)) return false;
    const val: i32 = @bitCast(rt.r[0]);
    if (val < 0) {
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        rt.r[2] = 1;
        if (!abi.call(tile_grid.menuTileGridWriteBatchAbi, batch_ret)) return false;
    } else if (val > 0) {
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        rt.r[2] = @bitCast(val);
        if (!terrain.writeTileGridCall(w_ret)) return false;
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        if (!abi.call(mapGridTileUpdateChainAbi, chain_ret)) return false;
    }
    return true;
}

pub fn mapGridFullLayerRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x0800A100)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);

    if (y > 0 and !refreshLayerNeighbor(x, y - 1, 0x0800A113, 0x0800A11F, 0x0800A12F, 0x0800A13D, 0x0800A145)) return;
    const ws_y = abi.read32(abi.read32(0x0800A178));
    const h: i32 = @intCast(abi.read16(ws_y +% 0x2));
    if (y < h - 1 and !refreshLayerNeighbor(x, y + 1, 0x0800A15B, 0x0800A167, 0x0800A177, 0x0800A189, 0x0800A191)) return;
    if (x > 0 and !refreshLayerNeighbor(x - 1, y, 0x0800A19F, 0x0800A1AB, 0x0800A1BB, 0x0800A1C9, 0x0800A1D1)) return;
    const ws_x = abi.read32(abi.read32(0x0800A204));
    const w: i32 = @intCast(abi.read16(ws_x +% 0x0));
    if (x < w - 1 and !refreshLayerNeighbor(x + 1, y, 0x0800A1E7, 0x0800A1F3, 0x0800A203, 0x0800A215, 0x0800A21D)) return;
    rt.recompReturn(lr);
}

fn queryAttrU32(nx: i32, ny: i32, comptime ret_addr: u32) ?u32 {
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!terrain.queryTileAttrCall(ret_addr)) return null;
    return rt.r[0];
}

pub fn mapTileAttrCheckSpanAbi() callconv(.c) void {
    if (!abi.enter(0x0800A578)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const dir = rt.r[2];
    const ws = abi.read32(abi.read32(0x0800A658));
    const w: i32 = @intCast(abi.read16(ws +% 0x0));
    const h: i32 = @intCast(abi.read16(ws +% 0x2));

    var sum: u32 = 0;
    switch (dir) {
        0 => {
            if (x > 0) {
                if (y > 0) sum +%= queryAttrU32(x - 1, y - 1, 0x0800A5AF) orelse return;
                sum +%= queryAttrU32(x - 1, y, 0x0800A5B9) orelse return;
                if (y < h - 1) sum +%= queryAttrU32(x - 1, y + 1, 0x0800A5CF) orelse return;
            }
            if (y > 0) sum +%= queryAttrU32(x, y - 1, 0x0800A5DD) orelse return;
            if (y < h - 1) sum +%= queryAttrU32(x, y + 1, 0x0800A6E5) orelse return;
        },
        1 => {
            if (x < w - 1) {
                if (y > 0) sum +%= queryAttrU32(x + 1, y - 1, 0x0800A615) orelse return;
                sum +%= queryAttrU32(x + 1, y, 0x0800A61F) orelse return;
                if (y < h - 1) sum +%= queryAttrU32(x + 1, y + 1, 0x0800A635) orelse return;
            }
            if (y > 0) sum +%= queryAttrU32(x, y - 1, 0x0800A643) orelse return;
            if (y < h - 1) sum +%= queryAttrU32(x, y + 1, 0x0800A6E5) orelse return;
        },
        2 => {
            if (y > 0) {
                if (x > 0) sum +%= queryAttrU32(x - 1, y - 1, 0x0800A66F) orelse return;
                sum +%= queryAttrU32(x, y - 1, 0x0800A679) orelse return;
                if (x < w - 1) sum +%= queryAttrU32(x + 1, y - 1, 0x0800A6C1) orelse return;
            }
            if (x > 0) sum +%= queryAttrU32(x - 1, y, 0x0800A6CF) orelse return;
            if (x < w - 1) sum +%= queryAttrU32(x + 1, y, 0x0800A6E5) orelse return;
        },
        4 => {
            if (y < h - 1) {
                if (x > 0) sum +%= queryAttrU32(x - 1, y + 1, 0x0800A6A1) orelse return;
                sum +%= queryAttrU32(x, y + 1, 0x0800A6AB) orelse return;
                if (x < w - 1) sum +%= queryAttrU32(x + 1, y + 1, 0x0800A6C1) orelse return;
            }
            if (x > 0) sum +%= queryAttrU32(x - 1, y, 0x0800A6CF) orelse return;
            if (x < w - 1) sum +%= queryAttrU32(x + 1, y, 0x0800A6E5) orelse return;
        },
        else => {},
    }
    rt.r[0] = sum;
    rt.recompReturn(lr);
}

fn passCProcessCell(
    nx: i32,
    ny: i32,
    comptime bounds_ret: u32,
    comptime branch_ret: u32,
    comptime span_ret: u32,
    comptime fetch_ret: u32,
    comptime read_ret: u32,
    comptime write_ret: u32,
    comptime rebuild_ret: u32,
) bool {
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!abi.call(mapGridBoundsCheckAbi, bounds_ret)) return false;
    if (rt.r[0] == 0) return true;
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!abi.call(mapGridTileAttrBranchBAbi, branch_ret)) return false;
    var do_write = @as(i32, @bitCast(rt.r[0])) < 0;
    if (!do_write) {
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        if (!abi.call(mapGridSpanFillAAbi, span_ret)) return false;
        if (rt.r[0] != 0) {
            rt.r[0] = @bitCast(nx);
            rt.r[1] = @bitCast(ny);
            if (!abi.call(mapGridTileAttrFetchAbi, fetch_ret)) return false;
            do_write = rt.r[0] == 0;
        } else {
            do_write = true;
        }
    }
    if (do_write) {
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        rt.r[2] = 7;
        if (!terrain.readTileGridCall(read_ret)) return false;
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        rt.r[2] = 0x2A;
        if (!terrain.writeTileGridCall(write_ret)) return false;
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        if (!abi.call(mapGridNeighborRebuildAbi, rebuild_ret)) return false;
    }
    return true;
}

pub fn mapTileLayerPassCAbi() callconv(.c) void {
    if (!abi.enter(0x0800A800)) return;
    const x: i32 = @bitCast(rt.r[6]);
    const y: i32 = @bitCast(rt.r[7]);
    const h: i32 = @intCast(abi.read16(rt.r[0] +% 0x2));

    if (y < h - 1) {
        if (!passCProcessCell(x, y + 1, 0x0800A813, 0x0800A821, 0x0800A82D, 0x0800A839, 0x0800A847, 0x0800A851, 0x0800A859)) return;
        if (x > 0 and !passCProcessCell(x - 1, y + 1, 0x0800A867, 0x0800A873, 0x0800A87F, 0x0800A88B, 0x0800A899, 0x0800A8A3, 0x0800A8AB)) return;
        const w: i32 = @intCast(abi.read16(abi.read32(abi.read32(0x0800A9B8)) +% 0x0));
        if (x < w - 1 and !passCProcessCell(x + 1, y + 1, 0x0800A8C1, 0x0800A8CD, 0x0800A8D9, 0x0800A8E5, 0x0800A8F3, 0x0800A8FD, 0x0800A905)) return;
    }
    if (x > 0 and !passCProcessCell(x - 1, y, 0x0800A913, 0x0800A91F, 0x0800A92B, 0x0800A937, 0x0800A945, 0x0800A94F, 0x0800A957)) return;
    const w: i32 = @intCast(abi.read16(abi.read32(abi.read32(0x0800A9B8)) +% 0x0));
    if (x < w - 1 and !passCProcessCell(x + 1, y, 0x0800A96D, 0x0800A979, 0x0800A985, 0x0800A991, 0x0800A99F, 0x0800A9A9, 0x0800A9B1)) return;

    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn dispatchGridCore(nx: i32, ny: i32, mode: u32, comptime ret_addr: u32) ?bool {
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    rt.r[2] = mode;
    if (!abi.call(tile_grid.menuTileGridDispatchCoreAbi, ret_addr)) return null;
    return rt.r[0] != 0;
}

fn writeTileVal(nx: i32, ny: i32, val: u32, comptime ret_addr: u32) bool {
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    rt.r[2] = val;
    return terrain.writeTileGridCall(ret_addr);
}

fn finishBottomOverlaySpan(
    x: i32,
    y: i32,
    comptime y1_ret: u32,
    comptime w0_ret: u32,
    comptime w_cur_val: u32,
    comptime y2_ret: u32,
) bool {
    const has_y1 = dispatchGridCore(x, y + 1, 3, y1_ret) orelse return false;
    if (!has_y1) {
        return writeTileVal(x, y, 0x23, w0_ret);
    }
    if (!writeTileVal(x, y, w_cur_val, if (w0_ret == 0x0800ACB7) 0x0800AC87 else 0x0800AB95)) return false;
    const has_y2 = dispatchGridCore(x, y + 2, 3, y2_ret) orelse return false;
    if (has_y2) {
        return writeTileVal(x, y + 1, 0x22, 0x0800AC9F);
    }
    return writeTileVal(x, y + 1, 0x23, 0x0800ACAB);
}

pub fn mapTileOverlayWriteAndDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x0800AB58)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);

    const above1 = dispatchGridCore(x, y - 1, 1, 0x0800AB69) orelse return;
    var entered_blk2 = above1;
    if (!above1) {
        const above3 = dispatchGridCore(x, y - 1, 3, 0x0800AB77) orelse return;
        if (above3) {
            entered_blk2 = true;
        } else {
            const below3 = dispatchGridCore(x, y + 1, 3, 0x0800AB87) orelse return;
            if (!below3) {
                if (!writeTileVal(x, y, 0x20, 0x0800ABAF)) return;
            } else {
                if (!writeTileVal(x, y, 2, 0x0800AB95)) return;
                const has_y2 = dispatchGridCore(x, y + 2, 3, 0x0800AB9F) orelse return;
                if (has_y2) {
                    if (!writeTileVal(x, y + 1, 0x22, 0x0800AC9F)) return;
                } else {
                    if (!writeTileVal(x, y + 1, 0x23, 0x0800ACAB)) return;
                }
            }
        }
    }

    if (entered_blk2) {
        const above1_again = dispatchGridCore(x, y - 1, 1, 0x0800ABBD) orelse return;
        if (above1_again) {
            rt.r[0] = @bitCast(x - 1);
            rt.r[1] = @bitCast(y - 1);
            if (!abi.call(mapTileIndirectDispatchAbi, 0x0800ABC9)) return;
            if (!writeTileVal(x, y - 1, if (rt.r[0] == 0) 0x43 else 3, 0x0800ABD9)) return;
            const above3_again = dispatchGridCore(x, y - 1, 3, 0x0800ABE3) orelse return;
            if (above3_again) {
                const up2_3 = dispatchGridCore(x, y - 2, 3, 0x0800ABF3) orelse return;
                if (!up2_3 and !(dispatchGridCore(x, y - 2, 1, 0x0800AC01) orelse return)) {
                    if (!writeTileVal(x, y - 1, 2, 0x0800AC0F)) return;
                } else {
                    if (!writeTileVal(x, y - 1, 0x22, 0x0800AC1B)) return;
                }
            }
            if (!finishBottomOverlaySpan(x, y, 0x0800AC27, 0x0800ACAB, 0x22, 0x0800AB9F)) return;
        } else {
            const up2_3 = dispatchGridCore(x, y - 2, 3, 0x0800AC45) orelse return;
            if (!up2_3 and !(dispatchGridCore(x, y - 2, 1, 0x0800AC53) orelse return)) {
                if (!writeTileVal(x, y - 1, 2, 0x0800AC61)) return;
            } else {
                if (!writeTileVal(x, y - 1, 0x22, 0x0800AC6D)) return;
            }
            if (!finishBottomOverlaySpan(x, y, 0x0800AC79, 0x0800ACB7, 0x22, 0x0800AC91)) return;
        }
    }

    const ws = abi.read32(abi.read32(0x0800ACF8));
    const w: i32 = @intCast(abi.read16(ws +% 0x0));
    if (x < w - 2) {
        if (dispatchGridCore(x + 1, y, 1, 0x0800ACCF) orelse return) {
            const h: i32 = @intCast(abi.read16(ws +% 0x2));
            if (y < h - 1) {
                const right_dn3 = dispatchGridCore(x + 1, y + 1, 3, 0x0800ACE7) orelse return;
                if (right_dn3) {
                    if (!writeTileVal(x + 1, y, 3, 0x0800ACF5)) return;
                } else {
                    if (!writeTileVal(x + 1, y, 0x21, 0x0800AD07)) return;
                }
            }
        }
    }
    rt.recompReturn(lr);
}

pub fn mapTileAttrEvalSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x0800B22A)) return;
    const mask = rt.r[1];
    var out: i32 = @bitCast(rt.r[2]);
    const x: i32 = @bitCast(rt.r[4]);
    const y: i32 = @bitCast(rt.r[5]);

    switch (mask) {
        0x400 => {
            if (x <= 0) {
                out = 0xB6;
            } else {
                rt.r[0] = @bitCast(x - 1);
                rt.r[1] = @bitCast(y);
                if (!abi.call(mapTileQueryParamPrepAbi, 0x0800B2F7)) return;
                out = if (rt.r[0] != 0) 0xF3 else 0xB6;
            }
        },
        0x200 => {
            const ws = abi.read32(abi.read32(0x0800B324));
            const w: i32 = @intCast(abi.read16(ws +% 0x0));
            if (x < w - 1) {
                rt.r[0] = @bitCast(x + 1);
                rt.r[1] = @bitCast(y);
                if (!abi.call(mapTileQueryParamPrepAbi, 0x0800B319)) return;
                out = if (rt.r[0] != 0) 0xF2 else 0xB7;
            } else {
                out = 0xB7;
            }
        },
        0x800 => {
            if (x <= 0) {
                out = 0xB6;
            } else {
                rt.r[0] = @bitCast(x);
                rt.r[1] = @bitCast(y - 1);
                if (!abi.call(mapTileQueryParamPrepAbi, 0x0800B335)) return;
                out = if (rt.r[0] != 0) 0xD2 else 0xB6;
            }
        },
        0xA00 => {
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y);
            if (!abi.call(mapTileAttrOffsetCalcAbi, 0x0800B509)) return;
            switch (rt.r[0]) {
                2 => out = 0xF2,
                8 => {
                    if (x > 0 and y > 0 and (queryAttrAt(x - 1, y - 1, 0x0800B545) orelse return)) {
                        out = 0xD3;
                    } else {
                        out = 0xB7;
                    }
                },
                10 => {
                    if (x > 0 and y > 0 and (queryAttrAt(x - 1, y - 1, 0x0800B52D) orelse return)) {
                        out = 0x31;
                    } else {
                        out = 0xF2;
                    }
                },
                else => out = 0xB7,
            }
        },
        else => {},
    }

    if (out > 0) {
        out = @bitCast(@as(u32, @bitCast(out)) & abi.read32(0x0800B5AC));
    }
    rt.r[0] = rt.sext16(@truncate(@as(u32, @bitCast(out))));
    abi.popRegsSeq(&.{ 3 });
    rt.r[8] = rt.r[3];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

fn evalAndWriteNeighbor(
    nx: i32,
    ny: i32,
    comptime prep_ret: u32,
    comptime eval_ret: u32,
    comptime r7_ret: u32,
    comptime w7_ret: u32,
    comptime w_val_ret: u32,
) bool {
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!abi.call(mapTileQueryParamPrepAbi, prep_ret)) return false;
    if (rt.r[0] == 0) return true;

    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!abi.call(mapTileAttrEvalPrimaryAbi, eval_ret)) return false;
    const val: i16 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (val < 0) {
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        rt.r[2] = 7;
        if (!terrain.readTileGridCall(r7_ret)) return false;
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        rt.r[2] = 0x2A;
        if (!terrain.writeTileGridCall(w7_ret)) return false;
    } else {
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        rt.r[2] = @bitCast(@as(i32, val));
        if (!terrain.writeTileGridCall(w_val_ret)) return false;
    }
    return true;
}

pub fn mapTileGridEvalAndWriteAbi() callconv(.c) void {
    if (!abi.enter(0x0800B640)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);

    if (y > 0 and !evalAndWriteNeighbor(x, y - 1, 0x0800B655, 0x0800B661, 0x0800B673, 0x0800B67D, 0x0800B687)) return;
    if (x > 0 and !evalAndWriteNeighbor(x - 1, y, 0x0800B695, 0x0800B6A1, 0x0800B6B3, 0x0800B6BD, 0x0800B6C7)) return;
    const ws_x = abi.read32(abi.read32(0x0800B708));
    const w: i32 = @intCast(abi.read16(ws_x +% 0x0));
    if (x < w - 1 and !evalAndWriteNeighbor(x + 1, y, 0x0800B6DD, 0x0800B6E9, 0x0800B6FB, 0x0800B705, 0x0800B715)) return;
    const ws_y = abi.read32(abi.read32(0x0800B754));
    const h: i32 = @intCast(abi.read16(ws_y +% 0x2));
    if (y < h - 1 and !evalAndWriteNeighbor(x, y + 1, 0x0800B72B, 0x0800B737, 0x0800B749, 0x0800B753, 0x0800B761)) return;
    rt.recompReturn(lr);
}

fn isTile13Or7(nx: i32, ny: i32) u32 {
    const t = readGridByte(0x0800B814, 0x0800B9A4, 0x0800B9A8, @bitCast(nx), @bitCast(ny));
    return @intFromBool(t == 0x13 or t == 0x7);
}

pub fn mapTileBufferZeroFillAbi() callconv(.c) void {
    if (!abi.enter(0x0800B7DC)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const center = readGridByte(0x0800B814, 0x0800B818, 0x0800B81C, rt.r[0], rt.r[1]);
    if (center != 0x13 and center != 0x7) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }

    const ws = abi.read32(abi.read32(0x0800B814));
    const w: i32 = @intCast(abi.read16(ws +% 0x0));
    const h: i32 = @intCast(abi.read16(ws +% 0x2));
    var mask: u32 = 0x10;

    if (y > 0) {
        if (x > 0) mask |= isTile13Or7(x - 1, y - 1) << 8;
        mask |= isTile13Or7(x, y - 1) << 7;
        if (x < w - 1) mask |= isTile13Or7(x + 1, y - 1) << 6;
    }
    if (x > 0) mask |= isTile13Or7(x - 1, y) << 5;
    if (x < w - 1) mask |= isTile13Or7(x + 1, y) << 3;
    if (y < h - 1) {
        if (x > 0) mask |= isTile13Or7(x - 1, y + 1) << 2;
        mask |= isTile13Or7(x, y + 1) << 1;
        if (x < w - 1) mask |= isTile13Or7(x + 1, y + 1);
    }

    rt.r[0] = @intFromBool(mask == abi.read32(0x0800B9AC));
    rt.recompReturn(lr);
}

fn commitFogOverlayWrite(
    x: i32,
    y: i32,
    tile_b: u32,
    write_val: u32,
    comptime mm_ret: u32,
    comptime ov_ret: u32,
    comptime rd_ret: u32,
) bool {
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    if (!abi.call(minimap.mapMinimapDispatchLoopAbi, mm_ret)) return false;
    if (tile_b == 0xD) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        if (!abi.call(tile_grid.menuTileGridOverlayRenderAbi, ov_ret)) return false;
    }
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    rt.r[2] = 0xC;
    if (!terrain.readTileGridCall(rd_ret)) return false;
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    rt.r[2] = write_val;
    if (!terrain.writeTileGridCall(0x08008C91)) return false;
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    return abi.call(tile_grid.menuTileGridCommitWriteAbi, 0x08008C99);
}

pub fn mapRenderFogOverlayBandAAbi() callconv(.c) void {
    if (!abi.enter(0x08008B34)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const tile_b = readGridByte(0x08008B7C, 0x08008B80, 0x08008B84, rt.r[0], rt.r[1]);

    if (tile_b == 0x7 or tile_b == 0xD or tile_b == 0x13) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        if (!abi.call(mapRenderFogClearCheckAAbi, 0x08008B69)) return;
        const idx = rt.r[0] -% 1;
        if (idx <= 0xD) {
            const target = abi.read32(abi.read32(0x08008B88) +% (idx << 2));
            switch (target & ~@as(u32, 1)) {
                0x08008BC4 => {
                    rt.r[0] = @bitCast(x);
                    rt.r[1] = @bitCast(y);
                    if (!abi.call(mapRenderGridRowStepAbi, 0x08008BCD)) return;
                    if (rt.r[0] == 2 or rt.r[0] == 4 or rt.r[0] == 6) {
                        if (!commitFogOverlayWrite(x, y, tile_b, 0x14, 0x08008C71, 0x08008C7D, 0x08008C87)) return;
                    } else {
                        if (!commitFogOverlayWrite(x, y, tile_b, 0x36, 0x08008BE7, 0x08008BF3, 0x08008BFD)) return;
                    }
                },
                0x08008BDE => {
                    if (!commitFogOverlayWrite(x, y, tile_b, 0x36, 0x08008BE7, 0x08008BF3, 0x08008BFD)) return;
                },
                0x08008C04 => {
                    rt.r[0] = @bitCast(x);
                    rt.r[1] = @bitCast(y);
                    if (!abi.call(mapRenderGridRowStepAbi, 0x08008C0D)) return;
                    const step: i32 = @bitCast(rt.r[0]);
                    if (step == 1 or step == 8 or step == 9) {
                        if (!commitFogOverlayWrite(x, y, tile_b, 0x36, 0x08008C25, 0x08008C31, 0x08008C3B)) return;
                    } else {
                        if (!commitFogOverlayWrite(x, y, tile_b, 0x14, 0x08008C71, 0x08008C7D, 0x08008C87)) return;
                    }
                },
                0x08008C42 => {
                    if (!commitFogOverlayWrite(x, y, tile_b, 0x36, 0x08008C4B, 0x08008C57, 0x08008C61)) return;
                },
                0x08008C68 => {
                    if (!commitFogOverlayWrite(x, y, tile_b, 0x14, 0x08008C71, 0x08008C7D, 0x08008C87)) return;
                },
                0x08008E16 => {},
                else => {
                    dispatch.awre_cpu_bx(target | 1);
                    return;
                },
            }
        } else {
            if (tile_b == 0xD) {
                rt.r[0] = @bitCast(x);
                rt.r[1] = @bitCast(y);
                if (!abi.call(minimap.mapMinimapDispatchLoopAbi, 0x08008CA7)) return;
                rt.r[0] = @bitCast(x);
                rt.r[1] = @bitCast(y);
                if (!abi.call(tile_grid.menuTileGridOverlayRenderAbi, 0x08008CAF)) return;
            }
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y);
            if (!abi.call(mapRenderTileFlagsMaskAbi, 0x08008CB7)) return;
            const flags: i32 = @bitCast(rt.r[0]);
            if (flags > 0) {
                rt.r[0] = @bitCast(x);
                rt.r[1] = @bitCast(y);
                if (!abi.call(minimap.mapMinimapDispatchLoopAbi, 0x08008CC7)) return;
                rt.r[0] = @bitCast(x);
                rt.r[1] = @bitCast(y);
                rt.r[2] = 0xC;
                if (!terrain.readTileGridCall(0x08008CD1)) return;
                rt.r[0] = @bitCast(x);
                rt.r[1] = @bitCast(y);
                rt.r[2] = @bitCast(flags);
                if (!terrain.writeTileGridCall(0x08008CDB)) return;
            }
        }
        rt.recompReturn(lr);
        return;
    }

    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    if (!abi.call(mapGridNeighborMaskAbi, 0x08008CE5)) return;
    if (rt.r[0] == 0) {
        rt.recompReturn(lr);
        return;
    }

    var new_tile: i32 = 0;
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    if (!abi.call(mapRenderGridRowStepAbi, 0x08008CF5)) return;
    if (rt.r[0] <= 9) {
        const target = abi.read32(abi.read32(0x08008D04) +% (rt.r[0] << 2));
        switch (target & ~@as(u32, 1)) {
            0x08008D30 => {
                rt.r[0] = @bitCast(x);
                rt.r[1] = @bitCast(y);
                if (!abi.call(mapRenderFogClearCheckAAbi, 0x08008D39)) return;
                if ((rt.r[0] & 6) != 0) {
                    new_tile = 0x13;
                } else {
                    const ws = abi.read32(abi.read32(0x08008D8C));
                    const w: i32 = @intCast(abi.read16(ws +% 0x0));
                    if ((x > 0 and readGridByte(0x08008D8C, 0x08008D90, 0x08008D94, @bitCast(x - 1), @bitCast(y)) == 0xC) or
                        (x < w - 1 and readGridByte(0x08008D8C, 0x08008D90, 0x08008D94, @bitCast(x + 1), @bitCast(y)) == 0xC))
                    {
                        new_tile = 0x13;
                    }
                }
            },
            0x08008D98 => {
                rt.r[0] = @bitCast(x);
                rt.r[1] = @bitCast(y);
                if (!abi.call(mapRenderFogClearCheckAAbi, 0x08008DA1)) return;
                if ((rt.r[0] & 9) != 0) {
                    new_tile = 0x16;
                } else {
                    const ws = abi.read32(abi.read32(0x08008E1C));
                    const h: i32 = @intCast(abi.read16(ws +% 0x2));
                    if ((y > 0 and readGridByte(0x08008E1C, 0x08008E20, 0x08008E24, @bitCast(x), @bitCast(y - 1)) == 0xC) or
                        (y < h - 1 and readGridByte(0x08008E1C, 0x08008E20, 0x08008E24, @bitCast(x), @bitCast(y + 1)) == 0xC))
                    {
                        new_tile = 0x16;
                    }
                }
            },
            0x08008DF6 => {},
            else => {
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    }

    if (new_tile > 0) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        if (!abi.call(minimap.mapMinimapDispatchLoopAbi, 0x08008E03)) return;
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        rt.r[2] = 0xC;
        if (!terrain.readTileGridCall(0x08008E0D)) return;
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        rt.r[2] = @bitCast(new_tile);
        if (!terrain.writeTileGridCall(0x08008E17)) return;
    }
    rt.recompReturn(lr);
}

fn passCBottomAndSideCells(x: i32, y: i32, h: i32) bool {
    if (y < h - 1) {
        if (!passCProcessCell(x, y + 1, 0x0800A813, 0x0800A821, 0x0800A82D, 0x0800A839, 0x0800A847, 0x0800A851, 0x0800A859)) return false;
        if (x > 0 and !passCProcessCell(x - 1, y + 1, 0x0800A867, 0x0800A873, 0x0800A87F, 0x0800A88B, 0x0800A899, 0x0800A8A3, 0x0800A8AB)) return false;
        const w: i32 = @intCast(abi.read16(abi.read32(abi.read32(0x0800A9B8)) +% 0x0));
        if (x < w - 1 and !passCProcessCell(x + 1, y + 1, 0x0800A8C1, 0x0800A8CD, 0x0800A8D9, 0x0800A8E5, 0x0800A8F3, 0x0800A8FD, 0x0800A905)) return false;
    }
    if (x > 0 and !passCProcessCell(x - 1, y, 0x0800A913, 0x0800A91F, 0x0800A92B, 0x0800A937, 0x0800A945, 0x0800A94F, 0x0800A957)) return false;
    const w: i32 = @intCast(abi.read16(abi.read32(abi.read32(0x0800A9B8)) +% 0x0));
    if (x < w - 1 and !passCProcessCell(x + 1, y, 0x0800A96D, 0x0800A979, 0x0800A985, 0x0800A991, 0x0800A99F, 0x0800A9A9, 0x0800A9B1)) return false;
    return true;
}

pub fn mapTileLayerPassAAbi() callconv(.c) void {
    if (!abi.enter(0x0800A6F8)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);

    if (y > 0) {
        if (!passCProcessCell(x, y - 1, 0x0800A70B, 0x0800A719, 0x0800A725, 0x0800A731, 0x0800A73F, 0x0800A749, 0x0800A751)) return;
        if (x > 0 and !passCProcessCell(x - 1, y - 1, 0x0800A75F, 0x0800A76B, 0x0800A777, 0x0800A783, 0x0800A791, 0x0800A79B, 0x0800A7A3)) return;
        const w: i32 = @intCast(abi.read16(abi.read32(abi.read32(0x0800A9B8)) +% 0x0));
        if (x < w - 1 and !passCProcessCell(x + 1, y - 1, 0x0800A7B9, 0x0800A7C5, 0x0800A7D1, 0x0800A7DD, 0x0800A7EB, 0x0800A7F5, 0x0800A7FD)) return;
    }
    const h: i32 = @intCast(abi.read16(abi.read32(abi.read32(0x0800A9B8)) +% 0x2));
    if (!passCBottomAndSideCells(x, y, h)) return;
    rt.recompReturn(lr);
}

pub fn mapTileLayerPassBAbi() callconv(.c) void {
    if (!abi.enter(0x0800A742)) return;
    const x: i32 = @bitCast(rt.r[6]);
    const y: i32 = @bitCast(rt.r[7]);
    const y_top: i32 = @bitCast(rt.r[5]);

    rt.r[2] = 0x2A;
    if (!terrain.writeTileGridCall(0x0800A749)) return;
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y_top);
    if (!abi.call(mapGridNeighborRebuildAbi, 0x0800A751)) return;
    if (x > 0 and !passCProcessCell(x - 1, y_top, 0x0800A75F, 0x0800A76B, 0x0800A777, 0x0800A783, 0x0800A791, 0x0800A79B, 0x0800A7A3)) return;
    const w: i32 = @intCast(abi.read16(abi.read32(abi.read32(0x0800A9B8)) +% 0x0));
    if (x < w - 1 and !passCProcessCell(x + 1, y_top, 0x0800A7B9, 0x0800A7C5, 0x0800A7D1, 0x0800A7DD, 0x0800A7EB, 0x0800A7F5, 0x0800A7FD)) return;

    const h: i32 = @intCast(abi.read16(abi.read32(abi.read32(0x0800A9B8)) +% 0x2));
    if (!passCBottomAndSideCells(x, y, h)) return;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn stepAOldNeighbor(x: i32, ny: i32, comptime clamp_ret: u32, comptime write_ret: u32, comptime step_ret: u32, comptime write2_ret: u32) bool {
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(ny);
    if (!abi.call(mapTileCoordClampAbi, clamp_ret)) return false;
    const c: i32 = @bitCast(rt.r[0]);
    const v: ?u32 = switch (c) {
        0 => 2,
        1 => 0x22,
        -1 => 3,
        else => null,
    };
    if (v) |val| {
        if (!writeTileVal(x, ny, val, write_ret)) return false;
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(ny);
        rt.r[2] = val;
        if (!abi.call(tile_grid.menuTileTableEntryStepAAbi, step_ret)) return false;
        if (!writeTileVal(x, ny, rt.r[0], write2_ret)) return false;
    }
    return true;
}

fn writeClampedOverlayBottom(x: i32, y: i32, comptime clamp_ret: u32) bool {
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y + 1);
    if (!abi.call(mapTileCoordClampAbi, clamp_ret)) return false;
    const c: i32 = @bitCast(rt.r[0]);
    const v: i32 = if (c == 0 or c == -1) 0x23 else if (c == 1) 0x22 else -1;
    return writeTileVal(x, y, @bitCast(v), 0x0800AF1B);
}

pub fn mapTileMenuOverlayWriteAbi() callconv(.c) void {
    if (!abi.enter(0x0800AD54)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const orig_half = readGridHalf(0x0800ADC4, 0x0800ADC8, 0x0800ADCC, rt.r[0], rt.r[1]);

    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    if (!abi.call(mapTileCoordClampAbi, 0x0800AD8B)) return;
    if (rt.r[0] == 0) {
        if (y > 0) {
            if (dispatchGridCore(x, y - 1, 1, 0x0800ADA3) orelse return) {
                if (!stepAOldNeighbor(x, y - 1, 0x0800ADB1, 0x0800ADEB, 0x0800ADF5, 0x0800AE01)) return;
                if (!writeClampedOverlayBottom(x, y, 0x0800AE09)) return;
            } else if (dispatchGridCore(x, y - 1, 3, 0x0800AE3D) orelse return) {
                if (!stepAOldNeighbor(x, y - 1, 0x0800AE4B, 0x0800AE79, 0x0800AE83, 0x0800AE8F)) return;
                if (!writeClampedOverlayBottom(x, y, 0x0800AE97)) return;
            }
        }
        rt.recompReturn(lr);
        return;
    }

    if (orig_half == 0x23) {
        if (!(dispatchGridCore(x, y - 1, 3, 0x0800AED1) orelse return)) {
            if (!writeTileVal(x, y - 1, 1, 0x0800AEE1)) return;
            if (x > 0) {
                rt.r[0] = @bitCast(x - 1);
                rt.r[1] = @bitCast(y - 1);
                if (!abi.call(mapTileIndirectDispatchAbi, 0x0800AEED)) return;
                if (rt.r[0] != 0) {
                    if (!writeTileVal(x, y - 1, 0x21, 0x0800AEFB)) return;
                }
            }
            if (!writeTileVal(x, y, 0x20, 0x0800AF05)) return;
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y - 1);
            rt.r[2] = 1;
            if (!abi.call(tile_grid.menuTileTableEntryStepCAbi, 0x0800AF0F)) return;
            if (!writeTileVal(x, y - 1, rt.r[0], 0x0800AF1B)) return;
        } else {
            const h2 = readGridHalf(0x0800ADC4, 0x0800ADC8, 0x0800ADCC, @bitCast(x), @bitCast(y - 1));
            if (h2 == 0x20 or h2 == 2) {
                if (!writeTileVal(x, y - 1, 0x20, 0x0800AF47)) return;
            } else {
                if (!writeTileVal(x, y - 1, 0x23, 0x0800AF53)) return;
            }
            if (!writeTileVal(x, y, 0x20, 0x0800AF5D)) return;
        }
    } else if (orig_half == 0x22) {
        if (dispatchGridCore(x, y - 1, 1, 0x0800AF6F) orelse return) {
            var v: u32 = 1;
            if (x > 0) {
                rt.r[0] = @bitCast(x - 1);
                rt.r[1] = @bitCast(y - 1);
                if (!abi.call(mapTileIndirectDispatchAbi, 0x0800AF81)) return;
                if (rt.r[0] != 0) v = 0x21;
            }
            if (!writeTileVal(x, y - 1, v, 0x0800AF93)) return;
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y - 1);
            rt.r[2] = 1;
            if (!abi.call(tile_grid.menuTileTableEntryStepCAbi, 0x0800AF9D)) return;
            if (!writeTileVal(x, y - 1, rt.r[0], 0x0800AFA9)) return;
        } else if (dispatchGridCore(x, y - 1, 3, 0x0800AFB5) orelse return) {
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y - 1);
            if (!abi.call(mapTileCoordClampAbi, 0x0800AFC1)) return;
            if (!writeTileVal(x, y - 1, if (rt.r[0] == 0) 0x20 else 0x23, 0x0800AFD1)) return;
        }
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y + 1);
        if (!abi.call(mapTileCoordClampAbi, 0x0800AFD9)) return;
        if (!writeTileVal(x, y, if (rt.r[0] == 1) 2 else 0x20, 0x0800AFF1)) return;
    }
    rt.recompReturn(lr);
}

fn queryParamPrep(nx: i32, ny: i32, comptime ret_addr: u32) ?bool {
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!abi.call(mapTileQueryParamPrepAbi, ret_addr)) return null;
    return rt.r[0] != 0;
}

fn calcAttrOffset(x: i32, y: i32, comptime ret_addr: u32) ?u32 {
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    if (!abi.call(mapTileAttrOffsetCalcAbi, ret_addr)) return null;
    return rt.r[0];
}

pub fn mapTileAttrEvalPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x0800B12C)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const ws = abi.read32(abi.read32(0x0800B200));
    const w: i32 = @intCast(abi.read16(ws +% 0x0));
    const h: i32 = @intCast(abi.read16(ws +% 0x2));

    var mask: u32 = 0;
    if (y > 0) {
        if (x > 0) mask = (queryAttrU32(x - 1, y - 1, 0x0800B14B) orelse return) << 8;
        mask |= (queryAttrU32(x, y - 1, 0x0800B155) orelse return) << 7;
        if (x < w - 1) mask |= (queryAttrU32(x + 1, y - 1, 0x0800B16D) orelse return) << 6;
    }
    if (x > 0) mask |= (queryAttrU32(x - 1, y, 0x0800B17D) orelse return) << 5;
    _ = queryAttrU32(x, y, 0x0800B189) orelse return;
    if (x < w - 1) mask |= (queryAttrU32(x + 1, y, 0x0800B1A3) orelse return) << 3;
    if (y < h - 1) {
        if (x > 0) mask |= (queryAttrU32(x - 1, y + 1, 0x0800B1C1) orelse return) << 2;
        mask |= (queryAttrU32(x, y + 1, 0x0800B1CD) orelse return) << 1;
        if (x < w - 1) mask |= queryAttrU32(x + 1, y + 1, 0x0800B1E5) orelse return;
    }

    mask &= ~@as(u32, 0x10);
    var out: i32 = @bitCast(rt.sext16(abi.read16(abi.read32(0x0800B204) +% (mask << 1))));
    if (out < 0) {
        rt.r[0] = @bitCast(out);
        rt.recompReturn(lr);
        return;
    }

    const masked = @as(u32, @bitCast(out)) & 0x7E00;
    switch (masked) {
        0x0200 => {
            if (x < w - 1 and (queryParamPrep(x + 1, y, 0x0800B319) orelse return)) {
                out = 0xF2;
            } else {
                out = 0xB7;
            }
        },
        0x0400 => {
            if (x > 0 and (queryParamPrep(x - 1, y, 0x0800B2F7) orelse return)) {
                out = 0xF3;
            } else {
                out = 0xB6;
            }
        },
        0x0800 => {
            if (x > 0 and (queryParamPrep(x, y - 1, 0x0800B335) orelse return)) {
                out = 0xD2;
            } else {
                out = 0xB6;
            }
        },
        0x0A00 => {
            const code = calcAttrOffset(x, y, 0x0800B509) orelse return;
            switch (code) {
                2 => out = 0xF2,
                8 => {
                    if (x > 0 and y > 0 and (queryAttrAt(x - 1, y - 1, 0x0800B545) orelse return)) {
                        out = 0xD3;
                    } else {
                        out = 0xB7;
                    }
                },
                10 => {
                    if (x > 0 and y > 0 and (queryAttrAt(x - 1, y - 1, 0x0800B52D) orelse return)) {
                        out = 0x31;
                    } else {
                        out = 0xF2;
                    }
                },
                else => out = 0xB7,
            }
        },
        0x0C00 => {
            const code = calcAttrOffset(x, y, 0x0800B4E9) orelse return;
            out = switch (code) {
                4 => 0xF3,
                8 => 0xD2,
                12 => 0x2F,
                else => 0xB6,
            };
        },
        0x1200 => {
            const code = calcAttrOffset(x, y, 0x0800B57D) orelse return;
            out = switch (code) {
                2 => 0x112,
                1 => 0xB3,
                3 => 0x51,
                else => 0xD7,
            };
        },
        0x1400 => {
            const code = calcAttrOffset(x, y, 0x0800B557) orelse return;
            out = switch (code) {
                4 => @bitCast(abi.read32(0x0800B570)),
                1 => 0xB2,
                5 => 0x4F,
                else => 0xD6,
            };
        },
        0x2200 => {
            const code = calcAttrOffset(x, y, 0x0800B4C5) orelse return;
            out = switch (code & 9) {
                9 => 0x32,
                8 => 0xD0,
                1 => 0xB0,
                else => 0x93,
            };
        },
        0x2400 => {
            const code = calcAttrOffset(x, y, 0x0800B4A1) orelse return;
            out = switch (code & 9) {
                9 => 0x2E,
                8 => 0xCF,
                1 => 0xAF,
                else => 0x92,
            };
        },
        0x2A00 => {
            if (y > 0 and (queryParamPrep(x, y - 1, 0x0800B411) orelse return)) {
                out = 0xD0;
            } else {
                out = 0x93;
            }
        },
        0x2C00 => {
            if (y > 0 and (queryParamPrep(x, y - 1, 0x0800B3D1) orelse return)) {
                out = 0xCF;
            } else {
                out = 0x92;
            }
        },
        0x3200 => {
            if (y < h - 1 and (queryParamPrep(x, y + 1, 0x0800B431) orelse return)) {
                out = 0xB0;
            } else {
                out = 0x93;
            }
        },
        0x3400 => {
            if (y < h - 1 and (queryParamPrep(x, y + 1, 0x0800B3F1) orelse return)) {
                out = 0xAF;
            } else {
                out = 0x92;
            }
        },
        0x4800 => {
            const code = calcAttrOffset(x, y, 0x0800B44D) orelse return;
            out = switch (code & 7) {
                6 => 0x10,
                4 => 0x6E,
                2 => 0x6D,
                else => 0x8F,
            };
        },
        0x4A00 => {
            if (x < w - 1 and (queryParamPrep(x + 1, y, 0x0800B359) orelse return)) {
                out = 0x6D;
            } else {
                out = 0x8F;
            }
        },
        0x4C00 => {
            if (x > 0 and (queryParamPrep(x - 1, y, 0x0800B375) orelse return)) {
                out = 0x6E;
            } else {
                out = 0x8F;
            }
        },
        0x5000 => {
            const code = calcAttrOffset(x, y, 0x0800B477) orelse return;
            out = switch (code & 0xE) {
                6 => 0x50,
                2 => 0xCD,
                4 => 0xCE,
                else => 0xEF,
            };
        },
        0x5200 => {
            if (x < w - 1 and (queryParamPrep(x + 1, y, 0x0800B399) orelse return)) {
                out = 0xCD;
            } else {
                out = 0xEF;
            }
        },
        0x5400 => {
            if (x > 0 and (queryParamPrep(x - 1, y, 0x0800B3B5) orelse return)) {
                out = 0xCE;
            } else {
                out = 0xEF;
            }
        },
        else => {},
    }

    if (out > 0) {
        out = @bitCast(@as(u32, @bitCast(out)) & abi.read32(0x0800B5AC));
    }
    rt.r[0] = rt.sext16(@truncate(@as(u32, @bitCast(out))));
    rt.recompReturn(lr);
}

pub fn mapRenderViewportPassBAbi() callconv(.c) void {
    if (!abi.enter(0x08008306)) return;
    const mode = rt.r[0];
    const ws_ptr = rt.r[4];
    const x = rt.r[5];
    const y = rt.r[6];

    if (mode <= 0x12) {
        const target = abi.read32(abi.read32(0x08008328) +% (mode << 2));
        switch (target & ~@as(u32, 1)) {
            0x08008378 => {
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(tile_grid.menuTileGridOverlayRenderAbi, 0x08008381)) return;
                if (!commitCursorAndFlag(x, y, 0x08008389, 0x08008394, 0x8A)) return;
            },
            0x08008398 => {
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(mapTileAttrLookupCheckedAbi, 0x080083A1)) return;
                if (@as(i32, @bitCast(rt.r[0])) >= 0) {
                    if (!resolveAndRefreshTile(x, y, 0x080083AD, 0x080083B9, 0x080083C3, 0x080083CD)) return;
                }
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(mapTileGridAndMenuSyncAbi, 0x080083D5)) return;
                if (!commitCursorAndFlag(x, y, 0x08008557, 0x08008568, 0x4B)) return;
            },
            0x080083D6 => {
                if (!resolveAndRefreshTile(x, y, 0x080083DF, 0x080083EB, 0x080083F5, 0x080083FF)) return;
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(hw.syncMapCameraScrollAbi, 0x08008407)) return;
                if (!commitCursorAndFlag(x, y, 0x0800840F, 0x08008418, 0x89)) return;
            },
            0x0800841C => {
                if (!resolveAndRefreshTile(x, y, 0x08008425, 0x08008431, 0x0800843B, 0x08008445)) return;
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(mapGridOverlayDrawPassAbi, 0x0800844D)) return;
                if (rt.r[0] != 0) {
                    if (!commitCursorAndFlag(x, y, 0x0800845B, 0x08008464, 0x2D)) return;
                }
            },
            0x08008468 => {
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(mapRenderFogOverlayBandAAbi, 0x08008471)) return;
                if (!commitCursorAndFlag(x, y, 0x08008479, 0x08008484, 0x89)) return;
            },
            0x08008488 => {
                if (!resolveAndRefreshTile(x, y, 0x08008491, 0x0800849D, 0x080084A7, 0x080084B1)) return;
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(mapTileOverlayChainBAbi, 0x080084B9)) return;
                if (!commitCursorAndFlag(x, y, 0x08008557, 0x08008568, 0x4B)) return;
            },
            0x080084BA => {
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(minimap.mapMinimapCompositeRenderAbi, 0x080084C3)) return;
                if (rt.r[0] != 0) {
                    abi.write8(abi.read32(abi.read32(0x080084D0)) +% 0x6A, 0x8A);
                }
            },
            0x080084D4 => {
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(minimap.mapMinimapBorderAndTilesDrawAbi, 0x080084DD)) return;
                if (!commitCursorAndFlag(x, y, 0x08008557, 0x08008568, 0x4B)) return;
            },
            0x080084DE => {
                rt.r[2] = abi.read16(abi.read32(ws_ptr) +% 0x2A);
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(minimap.mapMinimapTerrainLayerAAbi, 0x080084EB)) return;
                if (!commitCursorAndFlag(x, y, 0x080084F3, 0x08008318, 0x88)) return;
            },
            0x080084FA => {
                rt.r[2] = abi.read16(abi.read32(ws_ptr) +% 0x2A);
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(minimap.mapMinimapTerrainLayerAAbi, 0x08008507)) return;
                if (!commitCursorAndFlag(x, y, 0x0800850F, 0x08008318, 0x87)) return;
            },
            0x08008516 => {
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(menu.setup.menuResolveTileByteDispatchAbi, 0x0800851F)) return;
                if (rt.r[0] != 0) {
                    rt.r[0] = x;
                    rt.r[1] = y;
                    if (!abi.call(minimap.mapMinimapDispatchLoopAbi, 0x0800852B)) return;
                }
                rt.r[0] = x;
                rt.r[1] = y;
                rt.r[2] = 1;
                if (!terrain.readTileGridCall(0x08008535)) return;
                rt.r[0] = x;
                rt.r[1] = y;
                rt.r[2] = 1;
                if (!abi.call(tile_grid.menuTileGridFullRefreshAbi, 0x0800853F)) return;
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(hw.renderMapTerrainOverlayAbi, 0x08008547)) return;
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(minimap.mapMinimapFogTileStepAbi, 0x0800854F)) return;
                if (!commitCursorAndFlag(x, y, 0x08008557, 0x08008568, 0x4B)) return;
            },
            0x08008560 => {},
            else => {
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    }

    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn mapRenderCursorStateSyncAbi() callconv(.c) void {
    if (!abi.enter(0x0800875C)) return;
    const x = rt.r[0];
    const y = rt.r[1];
    const ws = abi.read32(abi.read32(0x08008798));
    const row = abi.read16(ws +% abi.read32(0x0800879C) +% (y << 1));
    const val = abi.read8(ws +% 0x12 +% row +% x);
    if (val == 0) {
        rt.r[0] = 0x19;
    } else {
        const flags = val & 0xC0;
        const table = abi.read32(abi.read32(0x080087A0));
        rt.r[0] = abi.read8(table +% (val * 12)) | flags;
    }
    abi.retLr();
}

pub fn mapRenderTileModePrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x08008818)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    if (readGridByte(0x0800884C, 0x08008850, 0x08008854, x, y) != 0xC) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(mapRenderTileModeApplyAbi, 0x08008843)) return;
    rt.r[0] = if (rt.r[0] != 0) 1 else 0;
    rt.recompReturn(lr);
}

pub fn mapRenderTileModeSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x08008832)) return;
    const val = abi.read8(rt.r[1] +% rt.r[0]);
    if (val != 0xC) {
        rt.r[0] = 0;
    } else {
        rt.r[0] = rt.r[3];
        rt.r[1] = rt.r[4];
        if (!abi.call(mapRenderTileModeApplyAbi, 0x08008843)) return;
        rt.r[0] = if (rt.r[0] != 0) 1 else 0;
    }
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn mapRenderTileModeApplyAbi() callconv(.c) void {
    if (!abi.enter(0x08008860)) return;
    const t = readGridHalf(0x08008888, 0x0800888C, 0x08008890, rt.r[0], rt.r[1]);
    rt.r[0] = if (t == 0x13 or t == 0x16) 0 else 1;
    abi.retLr();
}

pub fn mapRenderTileScanLoopBAbi() callconv(.c) void {
    if (!abi.enter(0x08008F10)) return;
    const x = rt.r[5];
    const y = rt.r[4];
    var res: u32 = 0;
    if (rt.CPU_C and !rt.CPU_Z) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(mapRenderTileFlagsMaskAbi, 0x08008F77)) return;
        res = if (@as(i32, @bitCast(rt.r[0])) > 0) 1 else 0;
    } else {
        const target = abi.read32(abi.read32(0x08008F28) +% (rt.r[0] << 2)) & ~@as(u32, 1);
        switch (target) {
            0x08008F64 => {
                rt.r[0] = x;
                rt.r[1] = y;
                if (!abi.call(mapRenderGridRowStepAbi, 0x08008F6D)) return;
                res = 1;
            },
            0x080090AC => res = 0,
            0x0800909A => res = 1,
            else => {
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    }
    rt.r[0] = res;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn mapGridFogAndTerrainSetAbi() callconv(.c) void {
    if (!abi.enter(0x08009F28)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    if (!abi.call(mapGridCompositeEvalAbi, 0x08009F33)) return;
    const val: i32 = @bitCast(rt.r[0]);
    if (val > 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = 2;
        if (!abi.call(terrain.setMapFogOverlayByte, 0x08009F43)) return;
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = @bitCast(val);
        if (!abi.call(terrain.setMapTerrainTile, 0x08009F4D)) return;
    }
    rt.recompReturn(lr);
}

pub fn mapTileIndirectDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x0800AADC)) return;
    const val = readGridByte(0x0800AB0C, 0x0800AB10, 0x0800AB14, rt.r[0], rt.r[1]) & 0x1F;
    const sub = val -% 3;
    if (sub > 0xB) {
        rt.r[0] = 0;
        abi.retLr();
        return;
    }
    const target = abi.read32(abi.read32(0x0800AB18) +% (sub << 2)) & ~@as(u32, 1);
    switch (target) {
        0x0800AB4C => rt.r[0] = 1,
        0x0800AB50 => rt.r[0] = 0,
        else => {
            dispatch.awre_cpu_bx(target | 1);
            return;
        },
    }
    abi.retLr();
}

pub fn mapTileQueryParamPrepAbi() callconv(.c) void {
    if (!abi.enter(0x0800B000)) return;
    const b = readGridByte(0x0800B02C, 0x0800B030, 0x0800B034, rt.r[0], rt.r[1]);
    rt.r[0] = if (b == 0xD) 1 else 0;
    abi.retLr();
}

pub fn mapTileWindowBoundsResetAbi() callconv(.c) void {
    if (!abi.enter(0x0800B768)) return;
    const b = readGridByte(0x0800B790, 0x0800B794, 0x0800B798, rt.r[0], rt.r[1]);
    rt.r[0] = if (b == 0x13 or b == 0x7) 1 else 0;
    abi.retLr();
}

pub fn mapTileWindowStateClearAbi() callconv(.c) void {
    if (!abi.enter(0x0800B7A4)) return;
    const b = readGridByte(0x0800B7C8, 0x0800B7CC, 0x0800B7D0, rt.r[0], rt.r[1]);
    rt.r[0] = if (b == 0x7) 1 else 0;
    abi.retLr();
}

pub fn mapRenderViewportPassCAbi() callconv(.c) void {
    if (!abi.enter(0x08008398)) return;
    const x = rt.r[5];
    const y = rt.r[6];
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(mapTileAttrLookupCheckedAbi, 0x080083A1)) return;
    if (@as(i32, @bitCast(rt.r[0])) >= 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(menu.setup.menuResolveTileByteDispatchAbi, 0x080083AD)) return;
        if (rt.r[0] != 0) {
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(minimap.mapMinimapDispatchLoopAbi, 0x080083B9)) return;
            rt.r[0] = x;
            rt.r[1] = y;
            rt.r[2] = 1;
            if (!terrain.readTileGridCall(0x080083C3)) return;
            rt.r[0] = x;
            rt.r[1] = y;
            rt.r[2] = 1;
            if (!abi.call(tile_grid.menuTileGridFullRefreshAbi, 0x080083CD)) return;
        }
    }
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(mapTileGridAndMenuSyncAbi, 0x080083D5)) return;
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(mapRenderCursorCommitAbi, 0x08008557)) return;
    abi.write8(abi.read32(abi.read32(0x08008568)) +% 0x6A, 0x4B);
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn mapRenderFocusCursorUnitAbi() callconv(.c) void {
    if (!abi.enter(0x08008708)) return;
    const lr = rt.r[14];
    const flag = rt.r[0];
    const x = rt.r[1];
    const y = rt.r[2];
    const ws = abi.read32(abi.read32(0x08008740));
    const row = abi.read16(ws +% abi.read32(0x08008744) +% (y << 1));
    const val = abi.read8(ws +% 0x12 +% row +% x);
    if (val == 0) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }
    const unit_ptr = abi.read32(abi.read32(0x08008748)) +% (val * 12);
    if (flag == 0) {
        abi.write8(unit_ptr, 0);
    } else {
        rt.r[0] = unit_ptr;
        if (!abi.call(unit.overlay.unitFocusCursorAndSpawnSlotAbi, 0x0800873F)) return;
    }
    if (!abi.call(menu.setup.menuCacheModeFactionValuesAbi, 0x08008753)) return;
    rt.r[0] = 1;
    rt.recompReturn(lr);
}

pub fn mapRenderCursorCommitAbi() callconv(.c) void {
    if (!abi.enter(0x080087A4)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    if (!abi.call(mapRenderCursorStateSyncAbi, 0x080087AF)) return;
    const state_val: i32 = @bitCast(rt.r[0]);
    if (state_val > 0) {
        const tile_byte = readGridByte(0x08008808, 0x0800880C, 0x08008810, x, y) & 0x1F;
        const v = @as(u32, @bitCast(state_val)) & 0x3F;
        const tbl3 = abi.read32(0x08008814);
        const slot_byte = abi.read8(tbl3 +% ((v * 7) << 4) +% 0x60);
        const tbl4 = abi.read32(0x08008804);
        if (abi.read8(tbl4 +% (slot_byte * 20) +% tile_byte) == 0xFF) {
            rt.r[0] = 0;
            rt.r[1] = x;
            rt.r[2] = y;
            if (!abi.call(mapRenderFocusCursorUnitAbi, 0x080087FF)) return;
        }
    }
    rt.recompReturn(lr);
}

fn buildNeighborMask4(
    x: i32,
    y: i32,
    ws_ptr_addr: u32,
    comptime target: fn () callconv(.c) void,
    comptime ret_addrs: [4]u32,
) ?u32 {
    const ws = abi.read32(abi.read32(ws_ptr_addr));
    const w: i32 = @intCast(abi.read16(ws +% 0x0));
    const h: i32 = @intCast(abi.read16(ws +% 0x2));
    var mask: u32 = 0;
    if (y > 0) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y - 1);
        if (!abi.call(target, ret_addrs[0])) return null;
        mask = rt.r[0] << 3;
    }
    if (x > 0) {
        rt.r[0] = @bitCast(x - 1);
        rt.r[1] = @bitCast(y);
        if (!abi.call(target, ret_addrs[1])) return null;
        mask |= rt.r[0] << 2;
    }
    if (x < w - 1) {
        rt.r[0] = @bitCast(x + 1);
        rt.r[1] = @bitCast(y);
        if (!abi.call(target, ret_addrs[2])) return null;
        mask |= rt.r[0] << 1;
    }
    if (y < h - 1) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y + 1);
        if (!abi.call(target, ret_addrs[3])) return null;
        mask |= rt.r[0];
    }
    return mask;
}

pub fn mapRenderGridRowStepAbi() callconv(.c) void {
    if (!abi.enter(0x0800889C)) return;
    const lr = rt.r[14];
    const mask = buildNeighborMask4(
        @bitCast(rt.r[0]),
        @bitCast(rt.r[1]),
        0x080088F4,
        mapGridRowScanPrimaryAbi,
        .{ 0x080088AF, 0x080088BD, 0x080088D5, 0x080088EB },
    ) orelse return;
    rt.r[0] = mask;
    rt.recompReturn(lr);
}

pub fn mapRenderFogClearCheckAAbi() callconv(.c) void {
    if (!abi.enter(0x080088F8)) return;
    const lr = rt.r[14];
    const mask = buildNeighborMask4(
        @bitCast(rt.r[0]),
        @bitCast(rt.r[1]),
        0x08008950,
        terrain.isMapTileFogClear,
        .{ 0x0800890B, 0x08008919, 0x08008931, 0x08008947 },
    ) orelse return;
    rt.r[0] = mask;
    rt.recompReturn(lr);
}

pub fn mapRenderFogClearCheckBAbi() callconv(.c) void {
    if (!abi.enter(0x080088FE)) return;
    const mask = buildNeighborMask4(
        @bitCast(rt.r[5]),
        @bitCast(rt.r[4]),
        0x08008950,
        terrain.isMapTileFogClear,
        .{ 0x0800890B, 0x08008919, 0x08008931, 0x08008947 },
    ) orelse return;
    rt.r[0] = mask;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn mapGridBoundsCheckAbi() callconv(.c) void {
    if (!abi.enter(0x080090B4)) return;
    const t = readGridHalf(0x080090F4, 0x080090F8, 0x080090FC, rt.r[0], rt.r[1]);
    const ok = (t -% 0xFC) <= 1 or t == 0x11C or t == 0x11D;
    rt.r[0] = if (ok) 1 else 0;
    abi.retLr();
}

pub fn mapGridRowBoundsStepAbi() callconv(.c) void {
    if (!abi.enter(0x080092E4)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    const b = readGridByte(0x08009314, 0x08009318, 0x0800931C, x, y);
    switch (b) {
        7, 0xD, 0x13 => rt.r[0] = 1,
        2 => {
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(mapGridBoundsCheckAbi, 0x08009335)) return;
        },
        else => rt.r[0] = 0,
    }
    rt.recompReturn(lr);
}

pub fn mapGridNeighborMaskAbi() callconv(.c) void {
    if (!abi.enter(0x080096F4)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    if (readGridByte(0x0800972C, 0x08009730, 0x08009734, x, y) != 2) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(mapGridBoundsCheckAbi, 0x0800971F)) return;
    rt.r[0] = if (rt.r[0] == 0) 1 else 0;
    rt.recompReturn(lr);
}

pub fn mapTileOverlayChainAAbi() callconv(.c) void {
    if (!abi.enter(0x0800AA34)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y: i32 = @bitCast(rt.r[1]);
    if (y > 0) {
        rt.r[0] = x;
        rt.r[1] = @bitCast(y - 1);
        rt.r[2] = 3;
        if (!abi.call(tile_grid.menuTileGridDispatchCoreAbi, 0x0800AA49)) return;
        if (rt.r[0] != 0) {
            rt.r[0] = x;
            rt.r[1] = @bitCast(y - 1);
            if (!abi.call(mapTileOverlayWriteAndDispatchAbi, 0x0800AA55)) return;
        }
    }
    const map_h: i32 = @intCast(abi.read16(abi.read32(abi.read32(0x0800AA80)) +% 0x2));
    if (y < map_h - 1) {
        rt.r[0] = x;
        rt.r[1] = @bitCast(y + 1);
        rt.r[2] = 3;
        if (!abi.call(tile_grid.menuTileGridDispatchCoreAbi, 0x0800AA6D)) return;
        if (rt.r[0] != 0) {
            rt.r[0] = x;
            rt.r[1] = @bitCast(y + 1);
            if (!abi.call(mapTileOverlayWriteAndDispatchAbi, 0x0800AA79)) return;
        }
    }
    rt.recompReturn(lr);
}

pub fn mapTileOverlayChainBAbi() callconv(.c) void {
    if (!abi.enter(0x0800AA84)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    if (!abi.call(tile_grid.menuTileCoordQueryBAbi, 0x0800AA8F)) return;
    if (rt.r[0] == 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = 1;
        if (!terrain.readTileGridCall(0x0800AA9D)) return;
    }
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = 3;
    if (!terrain.readTileGridCall(0x0800AAA7)) return;

    const steps = [_]struct { f: *const fn () callconv(.c) void, ret: u32 }{
        .{ .f = mapTileOverlayWriteAndDispatchAbi, .ret = 0x0800AAAF },
        .{ .f = mapGridFullLayerRefreshAbi, .ret = 0x0800AAB7 },
        .{ .f = mapTileLayerPassAAbi, .ret = 0x0800AABF },
        .{ .f = tile_grid.menuTileGridCommitWriteAbi, .ret = 0x0800AAC7 },
        .{ .f = minimap.mapMinimapFogTileStepAbi, .ret = 0x0800AACF },
        .{ .f = hw.renderMapTerrainOverlayAbi, .ret = 0x0800AAD7 },
    };
    inline for (steps) |step| {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(step.f, step.ret)) return;
    }
    rt.recompReturn(lr);
}

pub fn mapTileCoordClampAbi() callconv(.c) void {
    if (!abi.enter(0x0800AD0C)) return;
    const t = readGridHalf(0x0800AD34, 0x0800AD38, 0x0800AD3C, rt.r[0], rt.r[1]);
    if (t == 2 or t == 0x20) {
        rt.r[0] = 0;
    } else if ((t -% 0x22) <= 1) {
        rt.r[0] = 1;
    } else {
        rt.r[0] = @bitCast(@as(i32, -1));
    }
    abi.retLr();
}

pub fn mapTileAttrOffsetCalcAbi() callconv(.c) void {
    if (!abi.enter(0x0800B0D0)) return;
    const lr = rt.r[14];
    const mask = buildNeighborMask4(
        @bitCast(rt.r[0]),
        @bitCast(rt.r[1]),
        0x0800B128,
        mapTileQueryParamPrepAbi,
        .{ 0x0800B0E3, 0x0800B0F1, 0x0800B109, 0x0800B11F },
    ) orelse return;
    rt.r[0] = mask;
    rt.recompReturn(lr);
}

