//! Map minimap rendering.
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

const autotile = @import("autotile.zig");
const tile_grid = @import("tile_grid.zig");
const viewport = @import("viewport.zig");

pub fn mapMinimapIndirectCallAbi() callconv(.c) void {
    if (!abi.enter(0x0800C2C8)) return;
    const idx = (rt.r[0] & 0x1F) -% 6;
    if (idx <= 8) {
        const target = mem.readU32(mem.readU32(0x0800C2E0) +% (idx << 2)) & ~@as(u32, 1);
        switch (target) {
            0x0800C30C => rt.r[0] = 1,
            0x0800C30E => rt.r[0] = 0,
            0x0800C308 => rt.r[0] = 2,
            else => {
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    } else {
        rt.r[0] = 0;
    }
    abi.retLr();
}

pub fn mapMinimapFogTileStepAbi() callconv(.c) void {
    if (!abi.enter(0x0800B9DC)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const ws = mem.readU32(mem.readU32(0x0800BA68));
    const max_x: i32 = @as(i32, mem.readU16(ws)) - 1;
    const max_y: i32 = @as(i32, mem.readU16(ws +% 2)) - 1;

    const neighbors = [_]struct { dx: i32, dy: i32, ret: u32 }{
        .{ .dx = -1, .dy = -1, .ret = 0x0800B9F5 },
        .{ .dx = 0, .dy = -1, .ret = 0x0800B9FD },
        .{ .dx = 1, .dy = -1, .ret = 0x0800BA11 },
        .{ .dx = -1, .dy = 0, .ret = 0x0800BA1D },
        .{ .dx = 1, .dy = 0, .ret = 0x0800BA31 },
        .{ .dx = -1, .dy = 1, .ret = 0x0800BA49 },
        .{ .dx = 0, .dy = 1, .ret = 0x0800BA51 },
        .{ .dx = 1, .dy = 1, .ret = 0x0800BA63 },
    };
    inline for (neighbors) |n| {
        const nx = x + n.dx;
        const ny = y + n.dy;
        const x_ok = if (n.dx < 0) nx >= 0 else if (n.dx > 0) (x < max_x) else true;
        const y_ok = if (n.dy < 0) ny >= 0 else if (n.dy > 0) (y < max_y) else true;
        if (x_ok and y_ok) {
            rt.r[0] = @bitCast(nx);
            rt.r[1] = @bitCast(ny);
            if (!abi.call(mapMinimapFogTileClearAbi, n.ret)) return;
        }
    }
    rt.recompReturn(lr);
}

pub fn mapMinimapOverlayDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0800BBFC)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    if (!abi.call(tile_grid.menuTileCoordQueryAAbi, 0x0800BC0B)) return;

    if (rt.r[0] != 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(viewport.mapRenderTileModePrimaryAbi, 0x0800BC17)) return;
        if (rt.r[0] != 0) {
            rt.recompReturn(lr);
            return;
        }
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(menu.setup.menuResolveTileByteDispatchAbi, 0x0800BC23)) return;
        if (rt.r[0] != 0) {
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(mapMinimapDispatchLoopAbi, 0x0800BC2F)) return;
        }
        const p_cur = mem.readU32(mem.readU32(0x0800BC74));
        const ws = mem.readU32(mem.readU32(0x0800BC78));
        const row = mem.readU16(ws +% mem.readU32(0x0800BC7C) +% (y << 1));
        const val = mem.readU16(ws +% mem.readU32(0x0800BC80) +% ((row +% x) << 1));
        mem.writeU16(p_cur +% 0x20, val);

        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(hw.renderMapTerrainOverlayAbi, 0x0800BC57)) return;
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = 0x2A;
        if (!terrain.writeTileGridCall(0x0800BC61)) return;
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = 7;
        if (!terrain.readTileGridCall(0x0800BC6B)) return;
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(tile_grid.menuTileGridCommitWriteAbi, 0x0800BC73)) return;
    } else {
        const ws = mem.readU32(mem.readU32(0x0800BCF4));
        const row = mem.readU16(ws +% mem.readU32(0x0800BCF8) +% (y << 1));
        if (mem.readU8(ws +% mem.readU32(0x0800BCFC) +% row +% x) == 7) {
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(tile_grid.menuTileGridOverlayRenderAbi, 0x0800BCB3)) return;
            const ws2 = mem.readU32(mem.readU32(0x0800BCF4));
            const row2 = mem.readU16(ws2 +% mem.readU32(0x0800BCF8) +% (y << 1));
            if (mem.readU16(ws2 +% mem.readU32(0x0800BD00) +% ((row2 +% x) << 1)) != 0x2A) {
                rt.r[0] = x;
                rt.r[1] = y;
                rt.r[2] = 0x2A;
                if (!terrain.writeTileGridCall(0x0800BCD7)) return;
                rt.r[0] = x;
                rt.r[1] = y;
                rt.r[2] = 7;
                if (!terrain.readTileGridCall(0x0800BCE1)) return;
            }
        }
    }
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(viewport.mapRenderCursorCommitAbi, 0x0800BCE9)) return;
    rt.recompReturn(lr);
}

pub fn mapMinimapBgWindowPrepAbi() callconv(.c) void {
    if (!abi.enter(0x0800BD04)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const ws = mem.readU32(mem.readU32(0x0800BDA0));
    const max_x: i32 = @as(i32, mem.readU16(ws)) - 1;
    const max_y: i32 = @as(i32, mem.readU16(ws +% 2)) - 1;

    const neighbors = [_]struct { dx: i32, dy: i32, mode: u32, ret: u32 }{
        .{ .dx = -1, .dy = -1, .mode = 0, .ret = 0x0800BD1F },
        .{ .dx = 0, .dy = -1, .mode = 1, .ret = 0x0800BD29 },
        .{ .dx = 1, .dy = -1, .mode = 0, .ret = 0x0800BD3F },
        .{ .dx = -1, .dy = 0, .mode = 1, .ret = 0x0800BD4D },
        .{ .dx = 1, .dy = 0, .mode = 1, .ret = 0x0800BD63 },
        .{ .dx = -1, .dy = 1, .mode = 0, .ret = 0x0800BD7D },
        .{ .dx = 0, .dy = 1, .mode = 1, .ret = 0x0800BD87 },
        .{ .dx = 1, .dy = 1, .mode = 0, .ret = 0x0800BD9B },
    };
    inline for (neighbors) |n| {
        const nx = x + n.dx;
        const ny = y + n.dy;
        const x_ok = if (n.dx < 0) nx >= 0 else if (n.dx > 0) (x < max_x) else true;
        const y_ok = if (n.dy < 0) ny >= 0 else if (n.dy > 0) (y < max_y) else true;
        if (x_ok and y_ok) {
            rt.r[0] = @bitCast(nx);
            rt.r[1] = @bitCast(ny);
            rt.r[2] = n.mode;
            if (!abi.call(mapMinimapBgWindowDrawAbi, n.ret)) return;
        }
    }
    rt.recompReturn(lr);
}

pub fn mapMinimapTerrainLayerBAbi() callconv(.c) void {
    if (!abi.enter(0x0800BF62)) return;
    const x = rt.r[4];
    const y = rt.r[5];
    const v6 = rt.r[6];
    const sp0 = mem.readU32(rt.r[13]);
    const sp4 = mem.readU32(rt.r[13] +% 4);

    rt.r[0] = sp0;
    rt.r[1] = sp4;
    rt.r[2] = 1;
    if (!terrain.readTileGridCall(0x0800BF6D)) return;

    rt.r[0] = sp0;
    rt.r[1] = sp4;
    rt.r[2] = 1;
    if (!abi.call(tile_grid.menuTileGridFullRefreshAbi, 0x0800BF77)) return;

    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(menu.setup.menuResolveTileByteDispatchAbi, 0x0800BF7F)) return;
    if (rt.r[0] == 2) {
        const ws = mem.readU32(mem.readU32(0x0800C038));
        const row = mem.readU16(ws +% mem.readU32(0x0800C03C) +% (y << 1));
        rt.r[0] = mem.readU8(ws +% mem.readU32(0x0800C040) +% row +% x);
        if (!abi.call(mapMinimapCellDrawAbi, 0x0800BF9F)) return;
    }

    rt.r[0] = v6;
    if (!abi.call(menu.system.menuIndirectDispatchBAbi, 0x0800BFA5)) return;
    const tag = (rt.r[0] << 16) >> 16;

    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(menu.setup.menuResolveTileByteDispatchAbi, 0x0800BFB1)) return;
    if (rt.r[0] != 0) {
        const ws = mem.readU32(mem.readU32(0x0800C038));
        const row = mem.readU16(ws +% mem.readU32(0x0800C03C) +% (y << 1));
        if (mem.readU8(ws +% mem.readU32(0x0800C040) +% row +% x) == v6) {
            rt.r[13] +%= 0x8;
            abi.popRegsSeq(&.{ 4, 5, 6, 7 });
            abi.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        }
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(mapMinimapDispatchLoopAbi, 0x0800BFD9)) return;
    }

    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = v6;
    if (!terrain.readTileGridCall(0x0800BFE3)) return;

    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = tag;
    if (!abi.call(tile_grid.menuTileGridFullRefreshAbi, 0x0800BFED)) return;

    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = v6;
    if (!abi.call(mapMinimapPaletteMaskSetAbi, 0x0800BFF7)) return;

    if (!abi.call(terrain.rebuildMapPropertyLists, 0x0800BFFB)) return;

    rt.r[0] = v6;
    rt.r[1] = x;
    rt.r[2] = y;
    if (!abi.call(mapMinimapColComputeAbi, 0x0800C005)) return;

    const tail_steps = [_]struct { f: *const fn () callconv(.c) void, ret: u32 }{
        .{ .f = viewport.mapGridFullLayerRefreshAbi, .ret = 0x0800C00D },
        .{ .f = viewport.mapTileLayerPassAAbi, .ret = 0x0800C015 },
        .{ .f = tile_grid.menuTileGridCommitWriteAbi, .ret = 0x0800C01D },
        .{ .f = mapMinimapFogTileStepAbi, .ret = 0x0800C025 },
        .{ .f = hw.renderMapTerrainOverlayAbi, .ret = 0x0800C02D },
    };
    inline for (tail_steps) |step| {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(step.f, step.ret)) return;
    }

    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn mapMinimapDispatchLoopAbi() callconv(.c) void {
    if (!abi.enter(0x0800C0DC)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    const ws = mem.readU32(mem.readU32(0x0800C164));
    const row = mem.readU16(ws +% mem.readU32(0x0800C168) +% (y << 1));
    const tile = mem.readU8(ws +% mem.readU32(0x0800C16C) +% row +% x);

    rt.r[0] = tile;
    if (!abi.call(mapMinimapIndirectCallAbi, 0x0800C101)) return;
    if (rt.r[0] == 2) {
        rt.r[0] = tile;
        if (!abi.call(mapMinimapCellDrawAbi, 0x0800C10B)) return;
    }

    var entry = mem.readU32(0x0800C170);
    if (mem.readU8(entry) != 0xFF) {
        const p_state = mem.readU32(0x0800C174);
        const tbl2 = mem.readU32(0x0800C178);
        var idx: i32 = 0;
        while (true) {
            if (mem.readU8(entry) != 0 and mem.readU8(entry +% 1) == x and mem.readU8(entry +% 2) == y) {
                mem.writeU8(mem.readU32(tbl2) +% (@as(u32, @intCast(idx)) << 3), 0);
                mem.writeU8(entry, 0);
                const st = mem.readU32(p_state);
                const next_cnt: i32 = @as(i8, @bitCast(mem.readU8(st +% 0x12))) - 1;
                mem.writeU8(st +% 0x12, if (next_cnt < 0) 0 else @truncate(@as(u32, @bitCast(next_cnt))));
            }
            entry +%= 4;
            idx += 1;
            if (idx > 0x5B or mem.readU8(entry) == 0xFF) break;
        }
    }
    rt.recompReturn(lr);
}

pub fn mapMinimapColStepAbi() callconv(.c) void {
    if (!abi.enter(0x0800C3AC)) return;
    const lr = rt.r[14];
    const st = mem.readU32(mem.readU32(0x0800C3FC));
    for (0..4) |k| {
        const ku: u32 = @intCast(k);
        mem.writeU8(st +% 0x17 +% ku, 0xFF);
        mem.writeU8(st +% 0x1B +% ku, 0xFF);
    }

    var count: u32 = 0;
    var tbl = mem.readU32(0x0800C3F8);
    if (mem.readU8(tbl) != 0xFF) {
        const tbl2 = mem.readU32(0x0800C434);
        var off: u32 = 0;
        var idx: i32 = 0;
        while (true) {
            const v = mem.readU8(tbl +% off);
            if (v == 0x28 or v == 0x48 or v == 0x68 or v == 0x88) {
                rt.r[0] = v;
                rt.r[1] = mem.readU8(tbl +% off +% 1);
                rt.r[2] = mem.readU8(tbl +% off +% 2);
                if (!abi.call(mapMinimapColComputeAbi, 0x0800C415)) return;
                count +%= 1;
            }
            off +%= 4;
            idx += 1;
            tbl = tbl2;
            if (idx > 0x5B or mem.readU8(tbl +% off) == 0xFF) break;
        }
    }
    rt.r[0] = count;
    rt.recompReturn(lr);
}

pub fn mapMinimapGridRenderCoreAbi() callconv(.c) void {
    if (!abi.enter(0x0800C438)) return;
    const lr = rt.r[14];
    const code = rt.r[0];
    rt.r[13] -%= 8;
    rt.r[1] = rt.r[13];
    rt.r[2] = rt.r[13] +% 4;
    if (!abi.call(mapMinimapRowComputeAbi, 0x0800C447)) return;
    rt.r[13] +%= 8;
    if (rt.r[0] == 0) {
        rt.r[0] = 0xFFFF_FFFF;
        rt.recompReturn(lr);
        return;
    }

    const sums = [_]struct { code: u32, args: [3]u32, rets: [3]u32 }{
        .{ .code = 0x28, .args = .{ 0x2E, 0x2A, 0x2B }, .rets = .{ 0x0800C471, 0x0800C479, 0x0800C4BD } },
        .{ .code = 0x48, .args = .{ 0x4E, 0x4A, 0x4B }, .rets = .{ 0x0800C485, 0x0800C48D, 0x0800C4BD } },
        .{ .code = 0x68, .args = .{ 0x6E, 0x6A, 0x6B }, .rets = .{ 0x0800C499, 0x0800C4A1, 0x0800C4BD } },
        .{ .code = 0x88, .args = .{ 0x8E, 0x8A, 0x8B }, .rets = .{ 0x0800C4AD, 0x0800C4B5, 0x0800C4BD } },
    };
    var total: u32 = 0;
    inline for (sums) |entry| {
        if (code == entry.code) {
            inline for (0..3) |k| {
                rt.r[0] = entry.args[k];
                if (!abi.call(mapMinimapBoundsCheckAbi, entry.rets[k])) return;
                total +%= rt.r[0];
            }
            break;
        }
    }
    rt.r[0] = total;
    rt.recompReturn(lr);
}

pub fn mapMinimapRenderWithUnitsAbi() callconv(.c) void {
    if (!abi.enter(0x0800C4C8)) return;
    const lr = rt.r[14];
    const slots = [_]struct { code: u32, ret_addr: u32, army: u32, army_ret: u32 }{
        .{ .code = 0x28, .ret_addr = 0x0800C4D7, .army = 1, .army_ret = 0x0800C4E3 },
        .{ .code = 0x48, .ret_addr = 0x0800C4FB, .army = 2, .army_ret = 0x0800C507 },
        .{ .code = 0x68, .ret_addr = 0x0800C51D, .army = 3, .army_ret = 0x0800C529 },
        .{ .code = 0x88, .ret_addr = 0x0800C53F, .army = 4, .army_ret = 0x0800C54B },
    };
    var active_count: i32 = 0;
    var all_nonzero = true;
    for (slots) |slot| {
        rt.r[0] = slot.code;
        if (!abi.call(mapMinimapGridRenderCoreAbi, slot.ret_addr)) return;
        var count: i32 = @bitCast(rt.r[0]);
        if (count == 0) {
            rt.r[0] = slot.army;
            if (!abi.call(unit.records.countArmyUnits, slot.army_ret)) return;
            const units: i32 = @bitCast(rt.r[0]);
            if (units > 0) {
                active_count += 1;
                count = 1;
            }
        } else if (count > 0) {
            active_count += 1;
        }
        if (count == 0) all_nonzero = false;
    }
    rt.r[0] = if (all_nonzero and active_count > 1) 1 else 0;
    rt.recompReturn(lr);
}

pub fn mapMinimapColorLookupAbi() callconv(.c) void {
    if (!abi.enter(0x0800C580)) return;
    const lr = rt.r[14];
    const base = abi.read32(0x0800C5EC);
    const target = [4]u32{
        abi.read8(base +% 0x34),
        abi.read8(base +% 0x35),
        abi.read8(base +% 0x36),
        abi.read8(base +% 0x37),
    };
    const pools = [4]u32{
        abi.read32(0x0800C5F0),
        abi.read32(0x0800C5F4),
        abi.read32(0x0800C5FC),
        abi.read32(0x0800C5F8),
    };
    for (0..16) |idx| {
        const i: u32 = @intCast(idx);
        if ((abi.read8(pools[0] +% i) >> 1) == target[0] and
            (abi.read8(pools[1] +% i) >> 1) == target[1] and
            (abi.read8(pools[2] +% i) >> 1) == target[2] and
            (abi.read8(pools[3] +% i) >> 1) == target[3])
        {
            rt.r[0] = i;
            rt.recompReturn(lr);
            return;
        }
    }
    rt.r[0] = 0;
    rt.recompReturn(lr);
}

pub fn mapMinimapBorderAndTilesDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0800CA04)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    if (!abi.call(menu.setup.menuResolveTileByteDispatchAbi, 0x0800CA0F)) return;
    if (rt.r[0] != 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(mapMinimapDispatchLoopAbi, 0x0800CA1B)) return;
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = 1;
        if (!terrain.readTileGridCall(0x0800CA25)) return;
    }
    const ws = abi.read32(abi.read32(0x0800CAA8));
    const row = abi.read16(ws +% abi.read32(0x0800CAAC) +% (y << 1));
    const cell = row +% x;
    const tile16: u16 = @truncate(abi.read16(ws +% abi.read32(0x0800CAB0) +% (cell << 1)));
    const skip_set_b = ((tile16 -% 0x86) > 1) and (abi.read8(ws +% abi.read32(0x0800CAB4) +% cell) == 4);
    if (!skip_set_b) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(mapMinimapTerrainTileSetBAbi, 0x0800CA5D)) return;
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = 4;
        if (!terrain.readTileGridCall(0x0800CA67)) return;
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = 0x87;
        if (!abi.call(tile_grid.menuTileGridFullRefreshAbi, 0x0800CA71)) return;
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(tile_grid.menuTileWriteDirectAbi, 0x0800CA79)) return;
    }
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(autotile.mapAutotileEmitBandAAbi, 0x0800CA81)) return;
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(viewport.mapGridFullLayerRefreshAbi, 0x0800CA89)) return;
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(viewport.mapTileLayerPassAAbi, 0x0800CA91)) return;
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(tile_grid.menuTileGridCommitWriteAbi, 0x0800CA99)) return;
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(mapMinimapFogTileStepAbi, 0x0800CAA1)) return;
    rt.recompReturn(lr);
}

fn callNeighbor8(
    x: i32,
    y: i32,
    comptime target: fn () callconv(.c) void,
    comptime ret_addrs: [8]u32,
) bool {
    const ws_ptr = abi.read32(0x0800BBF0);
    const map_w: i32 = @intCast(abi.read16(abi.read32(ws_ptr) +% 0x0));
    const map_h: i32 = @intCast(abi.read16(abi.read32(ws_ptr) +% 0x2));
    const ux: u32 = @bitCast(x);
    const uy: u32 = @bitCast(y);

    if (y > 0) {
        if (x > 0) {
            rt.r[0] = ux -% 1;
            rt.r[1] = uy -% 1;
            if (!abi.call(target, ret_addrs[0])) return false;
        }
        rt.r[0] = ux;
        rt.r[1] = uy -% 1;
        if (!abi.call(target, ret_addrs[1])) return false;
        if (x < map_w - 1) {
            rt.r[0] = ux +% 1;
            rt.r[1] = uy -% 1;
            if (!abi.call(target, ret_addrs[2])) return false;
        }
    }
    if (x > 0) {
        rt.r[0] = ux -% 1;
        rt.r[1] = uy;
        if (!abi.call(target, ret_addrs[3])) return false;
    }
    if (x < map_w - 1) {
        rt.r[0] = ux +% 1;
        rt.r[1] = uy;
        if (!abi.call(target, ret_addrs[4])) return false;
    }
    if (y < map_h - 1) {
        if (x > 0) {
            rt.r[0] = ux -% 1;
            rt.r[1] = uy +% 1;
            if (!abi.call(target, ret_addrs[5])) return false;
        }
        rt.r[0] = ux;
        rt.r[1] = uy +% 1;
        if (!abi.call(target, ret_addrs[6])) return false;
        if (x < map_w - 1) {
            rt.r[0] = ux +% 1;
            rt.r[1] = uy +% 1;
            if (!abi.call(target, ret_addrs[7])) return false;
        }
    }
    return true;
}

pub fn mapMinimapCompositeRenderAbi() callconv(.c) void {
    if (!abi.enter(0x0800BA6C)) return;
    const lr = rt.r[14];
    const ux = rt.r[0];
    const uy = rt.r[1];
    const x: i32 = @bitCast(ux);
    const y: i32 = @bitCast(uy);

    if (!abi.call(viewport.mapTileWindowStateClearAbi, 0x0800BA77)) return;
    if (rt.r[0] == 0) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }

    rt.r[0] = ux;
    rt.r[1] = uy;
    if (!abi.call(menu.setup.menuResolveTileByteDispatchAbi, 0x0800BA87)) return;
    if (rt.r[0] != 0) {
        rt.r[0] = ux;
        rt.r[1] = uy;
        if (!abi.call(mapMinimapDispatchLoopAbi, 0x0800BA93)) return;
    }

    const state_ptr = abi.read32(abi.read32(0x0800BBEC));
    const ws = abi.read32(abi.read32(0x0800BBF0));
    const row = abi.read16(ws +% abi.read32(0x0800BBF4) +% (uy << 1));
    const cell = row +% ux;
    const tile16: u16 = @truncate(abi.read16(ws +% abi.read32(0x0800BBF8) +% (cell << 1)));
    abi.write16(state_ptr +% 0x20, tile16);

    rt.r[0] = ux;
    rt.r[1] = uy;
    rt.r[2] = 0x13;
    if (!terrain.readTileGridCall(0x0800BABD)) return;

    rt.r[0] = ux;
    rt.r[1] = uy;
    rt.r[2] = 0x168;
    if (!terrain.writeTileGridCall(0x0800BAC9)) return;

    rt.r[0] = ux;
    rt.r[1] = uy;
    if (!abi.call(hw.renderMapTerrainOverlayAbi, 0x0800BAD1)) return;

    if (!callNeighbor8(x, y, mapMinimapOverlayDrawAbi, .{
        0x0800BAE3, 0x0800BAEB, 0x0800BAFD, 0x0800BB09,
        0x0800BB1D, 0x0800BB35, 0x0800BB3D, 0x0800BB4F,
    })) return;

    if (!callNeighbor8(x, y, mapMinimapBgWindowPrepAbi, .{
        0x0800BB61, 0x0800BB69, 0x0800BB7D, 0x0800BB89,
        0x0800BB9D, 0x0800BBB5, 0x0800BBBD, 0x0800BBCF,
    })) return;

    rt.r[0] = ux;
    rt.r[1] = uy;
    rt.r[2] = 0x13;
    if (!terrain.readTileGridCall(0x0800BBD9)) return;

    rt.r[0] = ux;
    rt.r[1] = uy;
    rt.r[2] = 0x168;
    if (!terrain.writeTileGridCall(0x0800BBE5)) return;

    rt.r[0] = 1;
    rt.recompReturn(lr);
}

fn readMinimapTileByte(ws: u32, row_off: u32, grid_off: u32, x: u32, y: u32) u32 {
    const row = abi.read16(ws +% row_off +% (y << 1));
    return abi.read8(ws +% grid_off +% row +% x);
}

pub fn mapMinimapBgWindowDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0800BDA4)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    const flag = rt.r[2];

    const ws_ptr = abi.read32(0x0800BEB4);
    const row_off = abi.read32(0x0800BEB8);
    const grid_off = abi.read32(0x0800BEBC);
    const tile_byte = readMinimapTileByte(abi.read32(ws_ptr), row_off, grid_off, x, y);

    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(tile_grid.menuTileAttrEvalModeAAbi, 0x0800BDD5)) return;
    var attr: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    if (attr < 0 and tile_byte == 7) {
        attr = 0x2A;
    }

    if (tile_byte != 2) {
        if (attr == 0x2A) {
            rt.r[0] = x;
            rt.r[1] = y;
            rt.r[2] = 7;
            if (!terrain.readTileGridCall(0x0800BDF5)) return;
        }
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = @bitCast(attr);
        if (!terrain.writeTileGridCall(0x0800BDFF)) return;
    }

    if (flag != 0) {
        const ws = abi.read32(ws_ptr);
        const neighbors = [_]struct { dx: i32, dy: i32, ret_addr: u32 }{
            .{ .dx = 0, .dy = -1, .ret_addr = 0x0800BE31 },
            .{ .dx = 0, .dy = 1, .ret_addr = 0x0800BE55 },
            .{ .dx = -1, .dy = 0, .ret_addr = 0x0800BE79 },
            .{ .dx = 1, .dy = 0, .ret_addr = 0x0800BE9B },
        };
        for (neighbors) |nb| {
            const nx = x +% @as(u32, @bitCast(nb.dx));
            const ny = y +% @as(u32, @bitCast(nb.dy));
            if (readMinimapTileByte(ws, row_off, grid_off, nx, ny) == 2) {
                rt.r[0] = nx;
                rt.r[1] = ny;
                if (!abi.call(viewport.mapGridOverlayDrawPassAbi, nb.ret_addr)) return;
            }
        }
    }

    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(viewport.mapTileLayerPassAAbi, 0x0800BEA3)) return;

    switch (tile_byte) {
        1 => {
            rt.r[0] = x;
            rt.r[1] = y;
            rt.r[2] = 1;
            if (!abi.call(tile_grid.menuTileGridFullRefreshAbi, 0x0800BEB1)) return;
        },
        5 => {
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(hw.drawBgTileWindowAbi, 0x0800BECD)) return;
            const wval = rt.r[0];
            rt.r[0] = x;
            rt.r[1] = y;
            rt.r[2] = wval;
            if (!terrain.writeTileGridCall(0x0800BED9)) return;
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(tile_grid.menuTileTableLookupDispatchAbi, 0x0800BEE1)) return;
            const tval = rt.r[0];
            rt.r[0] = x;
            rt.r[1] = y;
            rt.r[2] = tval;
            if (!terrain.writeTileGridCall(0x0800BEED)) return;
        },
        3 => {
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(viewport.mapTileOverlayWriteAndDispatchAbi, 0x0800BEFB)) return;
        },
        4 => {
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(tile_grid.menuTileTableLookupDispatchAbi, 0x0800BF09)) return;
            const tval = rt.r[0];
            rt.r[0] = x;
            rt.r[1] = y;
            rt.r[2] = tval;
            if (!terrain.writeTileGridCall(0x0800BF15)) return;
        },
        else => {},
    }

    rt.recompReturn(lr);
}

pub fn mapMinimapTerrainLayerAAbi() callconv(.c) void {
    if (!abi.enter(0x0800BF24)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    const val = rt.r[2];

    const mode: i8 = @bitCast(@as(u8, @truncate(abi.read8(abi.read32(abi.read32(0x0800C034)) +% 0x12))));
    if (mode > 0x3B) {
        rt.r[0] = x;
        if (!abi.call(menu.setup.menuResolveTileByteDispatchAbi, 0x0800BF43)) return;
        if (rt.r[0] == 0) {
            rt.recompReturn(lr);
            return;
        }
    }

    rt.r[13] -%= 0x8;
    const sp = rt.r[13];
    rt.r[0] = val;
    rt.r[1] = sp;
    rt.r[2] = sp +% 0x4;
    if (!abi.call(mapMinimapRowComputeAbi, 0x0800BF51)) return;
    if (rt.r[0] != 0) {
        rt.r[0] = val;
        if (!abi.call(mapMinimapCellDrawAbi, 0x0800BF5B)) return;
        const rx = abi.read32(sp +% 0x0);
        const ry = abi.read32(sp +% 0x4);
        rt.r[0] = rx;
        rt.r[1] = ry;
        if (!abi.call(mapMinimapDispatchLoopAbi, 0x0800BF63)) return;
        rt.r[0] = rx;
        rt.r[1] = ry;
        rt.r[2] = 1;
        if (!terrain.readTileGridCall(0x0800BF6D)) return;
        rt.r[0] = rx;
        rt.r[1] = ry;
        rt.r[2] = 1;
        if (!abi.call(tile_grid.menuTileGridFullRefreshAbi, 0x0800BF77)) return;
    }
    rt.r[13] +%= 0x8;

    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(menu.setup.menuResolveTileByteDispatchAbi, 0x0800BF7F)) return;
    const ws_ptr = abi.read32(0x0800C038);
    const row_off = abi.read32(0x0800C03C);
    const grid_off = abi.read32(0x0800C040);
    if (rt.r[0] == 2) {
        rt.r[0] = readMinimapTileByte(abi.read32(ws_ptr), row_off, grid_off, x, y);
        if (!abi.call(mapMinimapCellDrawAbi, 0x0800BF9F)) return;
    }

    rt.r[0] = val;
    if (!abi.call(menu.system.menuIndirectDispatchBAbi, 0x0800BFA5)) return;
    const mask: u16 = @truncate(rt.r[0]);

    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(menu.setup.menuResolveTileByteDispatchAbi, 0x0800BFB1)) return;
    if (rt.r[0] != 0) {
        if (readMinimapTileByte(abi.read32(ws_ptr), row_off, grid_off, x, y) == val) {
            rt.recompReturn(lr);
            return;
        }
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(mapMinimapDispatchLoopAbi, 0x0800BFD9)) return;
    }

    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = val;
    if (!terrain.readTileGridCall(0x0800BFE3)) return;

    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = mask;
    if (!abi.call(tile_grid.menuTileGridFullRefreshAbi, 0x0800BFED)) return;

    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = val;
    if (!abi.call(mapMinimapPaletteMaskSetAbi, 0x0800BFF7)) return;

    if (!abi.call(terrain.rebuildMapPropertyLists, 0x0800BFFB)) return;

    rt.r[0] = val;
    rt.r[1] = x;
    rt.r[2] = y;
    if (!abi.call(mapMinimapColComputeAbi, 0x0800C005)) return;

    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(viewport.mapGridFullLayerRefreshAbi, 0x0800C00D)) return;

    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(viewport.mapTileLayerPassAAbi, 0x0800C015)) return;

    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(tile_grid.menuTileGridCommitWriteAbi, 0x0800C01D)) return;

    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(mapMinimapFogTileStepAbi, 0x0800C025)) return;

    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(hw.renderMapTerrainOverlayAbi, 0x0800C02D)) return;

    rt.recompReturn(lr);
}

const RemapCase = struct {
    hi: u32,
    table_ptr_addr: u32,
    jt_ptr_addr: u32,
    entries: [4]struct { target: u32, ptr_addr: u32 },
    skip_target: u32,
};

const remap_cases = [_]RemapCase{
    .{
        .hi = 0x40,
        .table_ptr_addr = 0x0800C808,
        .jt_ptr_addr = 0x0800C80C,
        .entries = .{
            .{ .target = 0x0800C834, .ptr_addr = 0x0800C838 },
            .{ .target = 0x0800C83C, .ptr_addr = 0x0800C840 },
            .{ .target = 0x0800C844, .ptr_addr = 0x0800C848 },
            .{ .target = 0x0800C84C, .ptr_addr = 0x0800C850 },
        },
        .skip_target = 0x0800C8C8,
    },
    .{
        .hi = 0x20,
        .table_ptr_addr = 0x0800C794,
        .jt_ptr_addr = 0x0800C798,
        .entries = .{
            .{ .target = 0x0800C7C0, .ptr_addr = 0x0800C7C4 },
            .{ .target = 0x0800C7C8, .ptr_addr = 0x0800C7CC },
            .{ .target = 0x0800C7D0, .ptr_addr = 0x0800C7D4 },
            .{ .target = 0x0800C7D8, .ptr_addr = 0x0800C7DC },
        },
        .skip_target = 0x0800C8C8,
    },
    .{
        .hi = 0x60,
        .table_ptr_addr = 0x0800C87C,
        .jt_ptr_addr = 0x0800C880,
        .entries = .{
            .{ .target = 0x0800C8A8, .ptr_addr = 0x0800C8AC },
            .{ .target = 0x0800C8B0, .ptr_addr = 0x0800C8B4 },
            .{ .target = 0x0800C8B8, .ptr_addr = 0x0800C8BC },
            .{ .target = 0x0800C8C0, .ptr_addr = 0x0800C8C4 },
        },
        .skip_target = 0x0800C8C8,
    },
    .{
        .hi = 0x80,
        .table_ptr_addr = 0x0800C8F8,
        .jt_ptr_addr = 0x0800C8FC,
        .entries = .{
            .{ .target = 0x0800C924, .ptr_addr = 0x0800C928 },
            .{ .target = 0x0800C92C, .ptr_addr = 0x0800C930 },
            .{ .target = 0x0800C934, .ptr_addr = 0x0800C938 },
            .{ .target = 0x0800C93C, .ptr_addr = 0x0800C940 },
        },
        .skip_target = 0x0800C95C,
    },
};

fn minimapRemapTileGrid(mask: u32, mode_flag: u32) void {
    const ws_ptr = abi.read32(0x0800C718);
    const row_off = abi.read32(0x0800C754);
    const attr_off = abi.read32(0x0800C758);
    const row_off2 = abi.read32(0x0800C9AC);
    const tile_off = abi.read32(0x0800C9B0);
    const map_h = abi.read16(abi.read32(ws_ptr) +% 0x2);

    var y: u32 = 0;
    while (y < map_h) : (y += 1) {
        const map_w = abi.read16(abi.read32(ws_ptr) +% 0x0);
        var x: u32 = 0;
        while (x < map_w) : (x += 1) {
            const ws = abi.read32(ws_ptr);
            const row = abi.read16(ws +% row_off +% (y << 1));
            const cell_ptr = ws +% attr_off +% row +% x;
            const raw = abi.read8(cell_ptr);
            const hi = raw & 0xE0;
            const rc = for (remap_cases) |c| {
                if (c.hi == hi) break c;
            } else continue;

            const table_addr = abi.read32(rc.table_ptr_addr);
            const table_val = abi.read8(table_addr +% mask +% (mode_flag << 4));
            const new_val = (raw & 0x1F) | (table_val << 4);
            abi.write8(cell_ptr, @truncate(new_val));

            const sub = (new_val & 0x1F) -% 0x6;
            if (sub > 8) continue;

            const jt = abi.read32(rc.jt_ptr_addr);
            const target = abi.read32(jt +% (sub << 2)) & ~@as(u32, 1);
            if (target == rc.skip_target) continue;

            const base_ptr: u32 = if (target == 0x0800C944)
                abi.read32(0x0800C958)
            else blk: {
                for (rc.entries) |e| {
                    if (e.target == target) break :blk abi.read32(e.ptr_addr);
                }
                dispatch.awre_cpu_bx(target | 1);
                return;
            };

            const signed_off: i32 = @as(i32, @intCast(table_val)) -% 2;
            const slot: u32 = @as(u32, @bitCast(signed_off >> 1)) << 1;
            const tile16: i16 = @bitCast(@as(u16, @truncate(abi.read16(base_ptr +% slot))));
            if (tile16 < 0) continue;

            const row2 = abi.read16(ws +% row_off2 +% (y << 1));
            abi.write16(ws +% tile_off +% ((row2 +% x) << 1), @bitCast(tile16));
        }
    }
}

fn minimapComputeZeroModeMask() ?u32 {
    var mask: u32 = if (@as(i32, @bitCast(rt.r[0])) >= 0) 8 else 0;
    const checks = [_]struct { code: u32, ret_addr: u32, bit: u32 }{
        .{ .code = 0x48, .ret_addr = 0x0800C643, .bit = 4 },
        .{ .code = 0x68, .ret_addr = 0x0800C651, .bit = 2 },
        .{ .code = 0x88, .ret_addr = 0x0800C65F, .bit = 1 },
    };
    for (checks) |chk| {
        rt.r[0] = chk.code;
        if (!abi.call(mapMinimapGridRenderCoreAbi, chk.ret_addr)) return null;
        if (@as(i32, @bitCast(rt.r[0])) >= 0) mask |= chk.bit;
    }

    const out_ptr = abi.read32(0x0800C6C4);
    const lut = abi.read32(0x0800C6C8);
    const tbl_addrs = [4]u32{ 0x0800C6CC, 0x0800C6D0, 0x0800C6D4, 0x0800C6D8 };
    for (tbl_addrs, 0..) |addr, k| {
        const tbl = abi.read32(addr);
        const idx = (abi.read8(tbl +% 0x10 +% mask) >> 1) -% 1;
        abi.write8(out_ptr +% 0x34 +% @as(u32, @intCast(k)), @truncate(abi.read8(lut +% idx)));
    }
    return mask;
}

pub fn mapMinimapRenderVariantBAbi() callconv(.c) void {
    if (!abi.enter(0x0800C632)) return;
    const mask = minimapComputeZeroModeMask() orelse return;
    minimapRemapTileGrid(mask, 0);
    rt.r[0] = mask;
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn mapMinimapRenderVariantAAbi() callconv(.c) void {
    if (!abi.enter(0x0800C618)) return;
    const lr = rt.r[14];
    const mode_flag = rt.r[0];
    const arg1 = rt.r[1];

    if (mode_flag != 0) {
        const base = abi.read32(abi.read32(0x0800C714));
        abi.write8(base +% 0x82, 1);
        abi.write8(base +% 0xEA, 2);
        abi.write8(base +% 0x152, 3);
        abi.write8(base +% 0x1BA, 4);
        minimapRemapTileGrid(arg1, mode_flag);
        rt.r[0] = arg1;
        rt.recompReturn(lr);
        return;
    }

    rt.r[0] = 0x28;
    if (!abi.call(mapMinimapGridRenderCoreAbi, 0x0800C635)) return;
    const mask = minimapComputeZeroModeMask() orelse return;
    minimapRemapTileGrid(mask, 0);
    rt.r[0] = mask;
    rt.recompReturn(lr);
}

pub fn mapMinimapFogTileClearAbi() callconv(.c) void {
    if (!abi.enter(0x0800B9B0)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    rt.r[2] = 0x13;
    if (!abi.call(tile_grid.menuTileGridDispatchCoreAbi, 0x0800B9BD)) return;
    if (rt.r[0] != 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(viewport.mapTileBufferZeroFillAbi, 0x0800B9C9)) return;
        if (rt.r[0] == 0) {
            rt.r[0] = x;
            rt.r[1] = y;
            rt.r[2] = 7;
            if (!abi.call(terrain.setMapFogOverlayByte, 0x0800B9D7)) return;
        }
    }
    rt.recompReturn(lr);
}

pub fn mapMinimapFullSyncAbi() callconv(.c) void {
    if (!abi.enter(0x0800C004)) return;
    const x = rt.r[4];
    const y = rt.r[5];
    const steps = [_]struct { f: *const fn () callconv(.c) void, ret: u32 }{
        .{ .f = viewport.mapGridFullLayerRefreshAbi, .ret = 0x0800C00D },
        .{ .f = viewport.mapTileLayerPassAAbi, .ret = 0x0800C015 },
        .{ .f = tile_grid.menuTileGridCommitWriteAbi, .ret = 0x0800C01D },
        .{ .f = mapMinimapFogTileStepAbi, .ret = 0x0800C025 },
        .{ .f = hw.renderMapTerrainOverlayAbi, .ret = 0x0800C02D },
    };
    inline for (steps) |step| {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(step.f, step.ret)) return;
    }
    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn mapMinimapTileFlagsClearAbi() callconv(.c) void {
    if (!abi.enter(0x0800C082)) return;
    const tbl = rt.r[2];
    const off = rt.r[1];
    const idx = rt.r[3];
    const x = rt.r[5];
    const y = rt.r[6];
    const v4 = rt.r[4];
    const v7 = rt.r[7];
    const r12 = rt.r[12];

    const base0 = mem.readU32(tbl);
    mem.writeU8(off +% rt.r[0] +% 1, @truncate(x));
    mem.writeU8(off +% base0 +% 2, @truncate(y));
    mem.writeU8(off +% base0 +% 3, @truncate(v4));
    mem.writeU8(off +% base0 +% 8, 0xFF);

    const list = mem.readU32(0x0800C0D8);
    const entry = list +% (idx << 2);
    mem.writeU8(entry +% 0, @truncate(v7));
    mem.writeU8(entry +% 1, @truncate(x));
    mem.writeU8(entry +% 2, @truncate(y));
    const next_idx = idx +% 1;
    mem.writeU8(list +% (next_idx << 2), 0xFF);
    mem.writeU8(mem.readU32(r12) +% 0x12, @truncate(next_idx));

    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn mapMinimapStateInitAbi() callconv(.c) void {
    if (!abi.enter(0x0800C348)) return;
    var count: u32 = 0;
    var ptr = mem.readU32(0x0800C370);
    if (mem.readU8(ptr) != 0xFF) {
        const end = ptr +% (0xB6 << 1);
        while (true) {
            if (mem.readU8(ptr) != 0) count +%= 1;
            ptr +%= 4;
            if (@as(i32, @bitCast(ptr)) > @as(i32, @bitCast(end))) break;
            if (mem.readU8(ptr) == 0xFF) break;
        }
    }
    rt.r[0] = count;
    abi.retLr();
}

pub fn mapMinimapTerrainTileSetAAbi() callconv(.c) void {
    if (!abi.enter(0x0800C9B4)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    rt.r[2] = 4;
    if (!abi.call(tile_grid.menuTileGridDispatchCoreAbi, 0x0800C9C1)) return;
    if (rt.r[0] != 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = 0x87;
        if (!abi.call(terrain.setMapTerrainTile, 0x0800C9CF)) return;
    }
    rt.recompReturn(lr);
}

pub fn mapMinimapTerrainTileSetBAbi() callconv(.c) void {
    if (!abi.enter(0x0800C9D4)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    const max_x = @as(i32, mem.readU16(mem.readU32(mem.readU32(0x0800CA00)))) - 1;
    if (@as(i32, @bitCast(x)) < max_x) {
        const nx = x +% 1;
        rt.r[0] = nx;
        if (!abi.call(tile_grid.menuTileTableLookupDispatchAbi, 0x0800C9EF)) return;
        rt.r[2] = rt.r[0];
        rt.r[0] = nx;
        rt.r[1] = y;
        if (!abi.call(terrain.setMapTerrainTile, 0x0800C9F9)) return;
    }
    rt.recompReturn(lr);
}

pub fn mapMinimapPaletteMaskSetAbi() callconv(.c) void {
    if (!abi.enter(0x0800C044)) return;
    const lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    const tag = rt.r[2];
    const p_state = mem.readU32(0x0800C0C4);
    const idx_s: i32 = @as(i8, @bitCast(mem.readU8(mem.readU32(p_state) +% 0x12)));
    if (idx_s <= 0x5B) {
        const idx: u32 = @bitCast(idx_s);
        const ws = mem.readU32(mem.readU32(0x0800C0C8));
        const row = mem.readU16(ws +% mem.readU32(0x0800C0CC) +% (y << 1));
        const cell = row +% x;
        mem.writeU8(ws +% mem.readU32(0x0800C0D0) +% cell, @truncate(idx));

        const tbl = mem.readU32(0x0800C0D4);
        const slot = mem.readU32(tbl) +% (idx << 3);
        mem.writeU8(slot +% 0, @truncate(tag));
        mem.writeU8(slot +% 1, @truncate(x));
        mem.writeU8(slot +% 2, @truncate(y));
        mem.writeU8(slot +% 3, 0);
        mem.writeU8(slot +% 8, 0xFF);

        const list = mem.readU32(0x0800C0D8);
        const entry = list +% (idx << 2);
        mem.writeU8(entry +% 0, @truncate(tag));
        mem.writeU8(entry +% 1, @truncate(x));
        mem.writeU8(entry +% 2, @truncate(y));
        const next_idx = idx +% 1;
        mem.writeU8(list +% (next_idx << 2), 0xFF);
        mem.writeU8(mem.readU32(p_state) +% 0x12, @truncate(next_idx));
    }
    rt.recompReturn(lr);
}

fn decodeMinimapSlot(code: u32) ?u32 {
    return switch (code) {
        0x28 => 0,
        0x48 => 1,
        0x68 => 2,
        0x88 => 3,
        else => null,
    };
}

pub fn mapMinimapRowComputeAbi() callconv(.c) void {
    if (!abi.enter(0x0800C1BC)) return;
    const out_a = rt.r[1];
    const out_b = rt.r[2];
    if (decodeMinimapSlot(rt.r[0])) |slot| {
        const base = mem.readU32(mem.readU32(0x0800C22C));
        const a: i32 = @as(i8, @bitCast(mem.readU8(base +% 0x17 +% slot)));
        const b: i32 = @as(i8, @bitCast(mem.readU8(base +% 0x1B +% slot)));
        if (a >= 0 and b >= 0) {
            mem.writeU32(out_a, @bitCast(a));
            mem.writeU32(out_b, @bitCast(b));
            rt.r[0] = 1;
            abi.retLr();
            return;
        }
    }
    rt.r[0] = 0;
    abi.retLr();
}

pub fn mapMinimapColComputeAbi() callconv(.c) void {
    if (!abi.enter(0x0800C230)) return;
    if (decodeMinimapSlot(rt.r[0])) |slot| {
        const base = mem.readU32(mem.readU32(0x0800C274));
        mem.writeU8(base +% 0x17 +% slot, @truncate(rt.r[1]));
        mem.writeU8(base +% 0x1B +% slot, @truncate(rt.r[2]));
    }
    abi.retLr();
}

pub fn mapMinimapCellDrawAbi() callconv(.c) void {
    if (!abi.enter(0x0800C278)) return;
    if (decodeMinimapSlot(rt.r[0])) |slot| {
        const base = mem.readU32(mem.readU32(0x0800C2C4));
        mem.writeU8(base +% 0x17 +% slot, 0xFF);
        mem.writeU8(base +% 0x1B +% slot, 0xFF);
    }
    abi.retLr();
}

pub fn mapMinimapBoundsCheckAbi() callconv(.c) void {
    if (!abi.enter(0x0800C374)) return;
    const target = rt.r[0];
    var count: u32 = 0;
    var ptr = mem.readU32(0x0800C3A8);
    if (mem.readU8(ptr) != 0xFF) {
        const end = ptr +% (0xB6 << 1);
        while (true) {
            const v = mem.readU8(ptr);
            if (v != 0 and v == target) count +%= 1;
            ptr +%= 4;
            if (@as(i32, @bitCast(ptr)) > @as(i32, @bitCast(end))) break;
            if (mem.readU8(ptr) == 0xFF) break;
        }
    }
    rt.r[0] = count;
    abi.retLr();
}

pub fn mapMinimapOverlayEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0800BBEC)) return;
    abi.fetches(10);
    abi.setRegNz(&rt.r[1], (rt.r[6] << 2) << 8);
    rt.cpuSub(null, rt.r[4], 0xB4, true);
    rt.r[10] = 0;
    abi.setRegNz(&rt.r[2], rt.r[4] >> 8);
    abi.setRegNz(&rt.r[0], 0);
    mapMinimapOverlayDrawAbi();
}
