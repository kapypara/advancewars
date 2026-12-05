//! Map autotile rendering.
//!
//! Lifted map auto-tiling, terrain & minimap rendering (`0x0800CAB8..0x0800E3A0`).

const rt = @import("runtime");
const terrain = @import("terrain.zig");
const abi = @import("../abi.zig");
const dispatch = @import("../dispatch.zig");
const hw = @import("../hw.zig");

const MapGrid = struct {
    ws: u32,
    row_off: u32,
    tile_off: u32,
    w: i32,
    h: i32,

    fn init(ptr_addr: u32, row_addr: u32, tile_addr: u32) MapGrid {
        const ws = abi.read32(abi.read32(ptr_addr));
        return .{
            .ws = ws,
            .row_off = abi.read32(row_addr),
            .tile_off = abi.read32(tile_addr),
            .w = @intCast(abi.read16(ws +% 0x0)),
            .h = @intCast(abi.read16(ws +% 0x2)),
        };
    }

    fn at(self: MapGrid, x: i32, y: i32) u16 {
        const ux: u32 = @bitCast(x);
        const uy: u32 = @bitCast(y);
        const row = abi.read16(self.ws +% self.row_off +% (uy << 1));
        return @truncate(abi.read16(self.ws +% self.tile_off +% ((row +% ux) << 1)));
    }

    fn isSeaOrShoal(self: MapGrid, x: i32, y: i32) bool {
        return (self.at(x, y) -% 0x86) <= 1;
    }

    fn isRange24_25(self: MapGrid, x: i32, y: i32) bool {
        return (self.at(x, y) -% 0x24) <= 1;
    }

    fn isRange64_65(self: MapGrid, x: i32, y: i32) bool {
        return (self.at(x, y) -% 0x64) <= 1;
    }
};

fn callBgTileEntry(x: i32, y: i32, comptime ret_addr: u32) bool {
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    return abi.call(hw.writeMapBgTileEntryAbi, ret_addr);
}

fn callOverlayUpdate(x: i32, y: i32, comptime ret_addr: u32) bool {
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    return terrain.updateTileOverlayCall(ret_addr);
}

fn autotilePhaseA(x: i32, y: i32) ?struct { r7: u32, r8: u32, r9: u32, r10: u32, skip_r10: bool } {
    const g0 = MapGrid.init(0x0800CB00, 0x0800CB04, 0x0800CB08);
    if (!g0.isSeaOrShoal(x, y)) {
        if (!abi.call(hw.drawMapTilePairReturnAbi, 0x0800CAEF)) return null;
    }

    var r9: u32 = 0;
    const r10: u32 = 0;
    const left_row: u32 = if (x > 0) blk: {
        rt.r[0] = @bitCast(x - 1);
        rt.r[1] = @bitCast(y);
        if (!abi.call(hw.drawMapTileRowAbi, 0x0800CAFF)) return null;
        break :blk rt.r[0];
    } else 0;

    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    if (!abi.call(hw.drawMapTileRowAbi, 0x0800CB19)) return null;
    const center_row = rt.r[0];

    const right_row: u32 = if (x < g0.w - 1) blk: {
        rt.r[0] = @bitCast(x + 1);
        rt.r[1] = @bitCast(y);
        if (!abi.call(hw.drawMapTileRowAbi, 0x0800CB2F)) return null;
        break :blk rt.r[0];
    } else 0;

    const r8 = left_row & center_row;
    const r7 = center_row & right_row;
    const sub = r8 -% 0x6;
    if (sub > 0x19) {
        return .{ .r7 = r7, .r8 = r8, .r9 = r9, .r10 = r10, .skip_r10 = false };
    }

    const jt = abi.read32(0x0800CB54);
    const target = abi.read32(jt +% (sub << 2)) & ~@as(u32, 1);
    switch (target) {
        0x0800CEAA => return .{ .r7 = r7, .r8 = r8, .r9 = r9, .r10 = r10, .skip_r10 = false },
        0x0800CBC0 => {
            if (x > 0 and y > 0) {
                const g = MapGrid.init(0x0800CC38, 0x0800CC3C, 0x0800CC40);
                if (g.isSeaOrShoal(x - 1, y - 1) and g.isSeaOrShoal(x, y - 1) and g.isSeaOrShoal(x - 1, y)) {
                    if (!callBgTileEntry(x - 1, y - 1, 0x0800CC35)) return null;
                    return .{ .r7 = r7, .r8 = r8, .r9 = r9, .r10 = r10, .skip_r10 = true };
                }
            }
            return .{ .r7 = r7, .r8 = r8, .r9 = r9, .r10 = r10, .skip_r10 = false };
        },
        0x0800CC44 => {
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y + 1);
            if (!abi.call(hw.drawMapTileColumnAbi, 0x0800CC4F)) return null;
            r9 = @bitCast(y + 1);
            const col_res = rt.r[0];
            if (col_res == 1) {
                const g = MapGrid.init(0x0800CCE8, 0x0800CCEC, 0x0800CCF0);
                if (x < g.w - 2 and y < g.h - 2) {
                    if (g.isSeaOrShoal(x + 1, y + 1) and g.isSeaOrShoal(x + 2, y + 1) and g.isSeaOrShoal(x + 2, y + 2)) {
                        if (!callOverlayUpdate(x, y, 0x0800CD97)) return null;
                        return .{ .r7 = r7, .r8 = r8, .r9 = r9, .r10 = r10, .skip_r10 = true };
                    }
                }
            } else if (col_res == 2) {
                const g = MapGrid.init(0x0800CD98, 0x0800CD9C, 0x0800CDA0);
                if (x > 0 and x < g.w - 1 and y < g.h - 2) {
                    if (g.isSeaOrShoal(x - 1, y) and g.isSeaOrShoal(x + 1, y) and g.isSeaOrShoal(x + 1, y + 1) and g.isSeaOrShoal(x + 1, y + 2)) {
                        if (!callOverlayUpdate(x - 1, y, 0x0800CD97)) return null;
                        return .{ .r7 = r7, .r8 = r8, .r9 = r9, .r10 = r10, .skip_r10 = true };
                    }
                }
            }
            return .{ .r7 = r7, .r8 = r8, .r9 = r9, .r10 = r10, .skip_r10 = false };
        },
        0x0800CDA4 => {
            if (x > 0 and y > 0) {
                const g = MapGrid.init(0x0800CE20, 0x0800CE24, 0x0800CE28);
                if (!g.isSeaOrShoal(x - 1, y) and !g.isSeaOrShoal(x, y) and !g.isSeaOrShoal(x - 1, y - 1) and !g.isSeaOrShoal(x, y - 1)) {
                    if (!callBgTileEntry(x - 1, y - 1, 0x0800CE1D)) return null;
                    return .{ .r7 = r7, .r8 = r8, .r9 = r9, .r10 = r10, .skip_r10 = true };
                }
            }
            return .{ .r7 = r7, .r8 = r8, .r9 = r9, .r10 = r10, .skip_r10 = false };
        },
        0x0800CE2C => {
            if (x > 0) {
                const g = MapGrid.init(0x0800CED0, 0x0800CED4, 0x0800CED8);
                if (y < g.h - 1) {
                    if (!g.isSeaOrShoal(x, y) and !g.isSeaOrShoal(x - 1, y) and !g.isSeaOrShoal(x - 1, y + 1) and !g.isSeaOrShoal(x, y + 1)) {
                        if (!callBgTileEntry(x - 1, y, 0x0800CEA7)) return null;
                        return .{ .r7 = r7, .r8 = r8, .r9 = r9, .r10 = 1, .skip_r10 = false };
                    }
                }
            }
            return .{ .r7 = r7, .r8 = r8, .r9 = r9, .r10 = r10, .skip_r10 = false };
        },
        else => {
            dispatch.awre_cpu_bx(target | 1);
            return null;
        },
    }
}

fn autotilePhaseB(x: i32, y: i32, r7: u32, r8: u32, r9_in: u32, r10: u32, skip_r10: bool) ?u32 {
    var r9 = r9_in;
    if (skip_r10 or r10 != 0) {
        if (r8 == r7) {
            if (!abi.call(hw.drawMapTilePairReturnAbi, 0x0800CEB9)) return null;
        }
    }

    const sub = r7 -% 0x6;
    if (sub > 0x19) return r9;

    const jt = abi.read32(0x0800CEDC);
    const target = abi.read32(jt +% (sub << 2)) & ~@as(u32, 1);
    switch (target) {
        0x0800D4A8 => {},
        0x0800CF48 => {
            const g0 = MapGrid.init(0x0800D048, 0x0800D04C, 0x0800D050);
            const ok_wide = (x < g0.w - 2 and y > 1 and
                g0.isSeaOrShoal(x, y - 1) and g0.at(x + 1, y - 1) == 0x65 and
                g0.at(x + 1, y - 2) == 0x45 and g0.at(x + 2, y - 2) == 0x67 and
                g0.isSeaOrShoal(x, y - 1) and g0.isSeaOrShoal(x, y - 2));
            if (ok_wide) {
                if (!callOverlayUpdate(x, y - 2, 0x0800D0ED)) return null;
            } else {
                const g = MapGrid.init(0x0800D048, 0x0800D04C, 0x0800D050);
                if (x < g.w - 1 and y > 0 and
                    !g.isSeaOrShoal(x, y) and !g.isSeaOrShoal(x + 1, y) and !g.isSeaOrShoal(x, y - 1) and !g.isSeaOrShoal(x + 1, y - 1))
                {
                    if (!callBgTileEntry(x, y - 1, 0x0800D41B)) return null;
                }
            }
        },
        0x0800D054 => {
            const g0 = MapGrid.init(0x0800D0F0, 0x0800D0F4, 0x0800D0F8);
            const ok_wide = (x < g0.w - 2 and y > 1 and
                g0.isSeaOrShoal(x, y) and g0.at(x + 2, y - 2) == 0x27 and
                g0.at(x + 2, y - 1) == 0x47 and g0.at(x + 1, y) == 0x25 and
                g0.isSeaOrShoal(x, y - 1) and g0.isSeaOrShoal(x, y - 2));
            if (ok_wide) {
                if (!callOverlayUpdate(x, y - 2, 0x0800D0ED)) return null;
            } else {
                const g = MapGrid.init(0x0800D16C, 0x0800D170, 0x0800D174);
                if (x < g.w - 1 and y > 0 and
                    !g.isSeaOrShoal(x, y) and !g.isSeaOrShoal(x + 1, y) and !g.isSeaOrShoal(x, y - 1) and !g.isSeaOrShoal(x + 1, y - 1))
                {
                    if (!callBgTileEntry(x, y - 1, 0x0800D41B)) return null;
                }
            }
        },
        0x0800D178 => {
            const g = MapGrid.init(0x0800D208, 0x0800D20C, 0x0800D210);
            if (x < g.w - 1 and y < g.h - 1 and
                !g.isSeaOrShoal(x, y) and !g.isSeaOrShoal(x + 1, y) and !g.isSeaOrShoal(x, y + 1) and !g.isSeaOrShoal(x + 1, y + 1))
            {
                if (!callBgTileEntry(x, y, 0x0800D205)) return null;
            }
        },
        0x0800D214 => {
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y + 1);
            if (!abi.call(hw.drawMapTileColumnAbi, 0x0800D21F)) return null;
            r9 = @bitCast(y + 1);
            const col_res = rt.r[0];
            if (col_res == 1) {
                const g = MapGrid.init(0x0800D2CC, 0x0800D2D0, 0x0800D2D4);
                if (x < g.w - 2 and y < g.h - 2 and
                    !g.isSeaOrShoal(x, y) and !g.isSeaOrShoal(x + 1, y) and !g.isSeaOrShoal(x + 2, y) and
                    !g.isSeaOrShoal(x + 2, y + 1) and !g.isSeaOrShoal(x + 2, y + 2))
                {
                    if (!callOverlayUpdate(x, y, 0x0800D393)) return null;
                }
            } else if (col_res == 2) {
                if (x > 0) {
                    const g = MapGrid.init(0x0800D394, 0x0800D398, 0x0800D39C);
                    if (x < g.w - 1 and y < g.h - 2 and
                        !g.isSeaOrShoal(x, y) and !g.isSeaOrShoal(x - 1, y + 1) and !g.isSeaOrShoal(x, y + 1) and
                        !g.isSeaOrShoal(x + 1, y + 1) and !g.isSeaOrShoal(x + 1, y + 2))
                    {
                        if (!callOverlayUpdate(x - 1, y, 0x0800D393)) return null;
                    }
                }
            }
        },
        0x0800D3A0 => {
            const g = MapGrid.init(0x0800D41C, 0x0800D420, 0x0800D424);
            if (x < g.w - 1 and y > 0 and
                g.isSeaOrShoal(x, y) and g.isSeaOrShoal(x + 1, y) and g.isSeaOrShoal(x, y - 1))
            {
                if (!callBgTileEntry(x, y - 1, 0x0800D41B)) return null;
            }
        },
        0x0800D428 => {
            const g = MapGrid.init(0x0800D678, 0x0800D67C, 0x0800D680);
            if (x < g.w - 1 and y < g.h - 1 and
                g.isSeaOrShoal(x, y) and g.isSeaOrShoal(x + 1, y) and g.isSeaOrShoal(x + 1, y + 1) and g.isSeaOrShoal(x, y + 1))
            {
                if (!callBgTileEntry(x, y, 0x0800D4A9)) return null;
            }
        },
        else => {
            dispatch.awre_cpu_bx(target | 1);
            return null;
        },
    }
    return r9;
}

fn autotilePhaseC(x: i32, y: i32, lr: u32) void {
    // Sections 1 & 2: center sea/shoal check and 8-neighbor ring
    {
        const g = MapGrid.init(0x0800D678, 0x0800D67C, 0x0800D680);
        if (x > 0 and x < g.w - 1 and y > 0 and y < g.h - 1) {
            if (!g.isSeaOrShoal(x, y)) {
                if (!abi.call(hw.drawMapTilePairReturnAbi, 0x0800D4E9)) return;
            }
            if (g.isSeaOrShoal(x - 1, y - 1) and g.isSeaOrShoal(x, y - 1) and g.isSeaOrShoal(x + 1, y - 1) and
                g.isSeaOrShoal(x - 1, y) and g.isSeaOrShoal(x + 1, y) and
                g.isSeaOrShoal(x - 1, y + 1) and g.isSeaOrShoal(x, y + 1) and g.isSeaOrShoal(x + 1, y + 1))
            {
                if (!callOverlayUpdate(x - 1, y - 1, 0x0800D59B)) return;
            }
        }
        if (!g.isSeaOrShoal(x, y)) {
            if (!abi.call(hw.drawMapTilePairReturnAbi, 0x0800D5C5)) return;
        }
    }

    // Section 3: (x, y-1) in 0x64..0x65 or == 0x67
    {
        const g = MapGrid.init(0x0800D678, 0x0800D67C, 0x0800D680);
        const t = g.at(x, y - 1);
        if (t >= 0x64 and t <= 0x65) {
            if (x > 0 and x < g.w - 1 and y > 1 and
                g.at(x + 1, y - 2) == 0x27 and
                g.isSeaOrShoal(x - 1, y - 2) and g.isSeaOrShoal(x - 1, y - 1) and
                g.isSeaOrShoal(x - 1, y) and g.isSeaOrShoal(x + 1, y))
            {
                if (!callOverlayUpdate(x - 1, y - 2, 0x0800D707)) return;
            }
        } else if (t == 0x67) {
            if (x > 0 and x < g.w - 1 and y > 1 and
                g.isRange24_25(x - 1, y - 2) and
                g.isSeaOrShoal(x + 1, y - 2) and g.isSeaOrShoal(x + 1, y - 1) and
                g.isSeaOrShoal(x + 1, y) and g.isSeaOrShoal(x - 1, y))
            {
                if (!callOverlayUpdate(x - 1, y - 2, 0x0800D675)) return;
            }
        }
    }

    // Section 4: (x+1, y-1)
    {
        const g = MapGrid.init(0x0800D770, 0x0800D774, 0x0800D778);
        const t = g.at(x + 1, y - 1);
        if (t > 0x65) {
            if (t == 0x67 and x < g.w - 2 and y > 1 and
                !g.isSeaOrShoal(x, y) and !g.isRange24_25(x, y - 2) and
                !g.isSeaOrShoal(x + 2, y - 2) and !g.isSeaOrShoal(x + 2, y - 1) and
                !g.isSeaOrShoal(x + 2, y) and (g.isSeaOrShoal(x + 1, y) or g.isSeaOrShoal(x + 2, y)))
            {
                if (!callOverlayUpdate(x, y - 2, 0x0800D89B)) return;
            }
        } else if (t >= 0x64) {
            // 0x64..0x65 skipped
        } else if (t >= 0x24 and t <= 0x25) {
            if (x < g.w - 2 and y > 1 and
                !g.isSeaOrShoal(x, y) and g.at(x + 2, y) == 0x67 and
                g.isSeaOrShoal(x, y - 1) and g.isSeaOrShoal(x, y - 2) and
                g.isSeaOrShoal(x + 1, y - 2) and g.isSeaOrShoal(x + 2, y - 2))
            {
                if (!callOverlayUpdate(x, y - 2, 0x0800D90F)) return;
            }
        }
    }

    // Section 6: (x+1, y)
    {
        const g = MapGrid.init(0x0800D9DC, 0x0800D9E0, 0x0800D9E4);
        const t = g.at(x + 1, y);
        if (t < 0x24) {
            // none
        } else if (t <= 0x25) {
            if (x < g.w - 2 and y > 0 and y < g.h - 1 and
                !g.isSeaOrShoal(x, y) and g.at(x + 2, y + 1) == 0x67 and
                g.isSeaOrShoal(x, y + 1) and g.isSeaOrShoal(x, y - 1) and
                g.isSeaOrShoal(x + 1, y - 1) and g.isSeaOrShoal(x + 2, y - 1))
            {
                if (!callOverlayUpdate(x, y - 1, 0x0800D9D9)) return;
            }
        } else if (t >= 0x64 and t <= 0x65) {
            if (x < g.w - 2 and y > 0 and y < g.h - 1 and
                g.isSeaOrShoal(x, y) and g.at(x + 2, y - 1) == 0x27 and
                g.isSeaOrShoal(x, y - 1) and g.isSeaOrShoal(x, y + 1) and
                g.isSeaOrShoal(x + 1, y + 1) and g.isSeaOrShoal(x + 2, y + 1))
            {
                if (!callOverlayUpdate(x, y - 1, 0x0800DA89)) return;
            }
        }
    }

    // Section 7: (x+1, y+1) — note g.at(x+1, y-1)? Wait: B249 uses r10 which is y-1!
    {
        const g = MapGrid.init(0x0800DB54, 0x0800DB58, 0x0800DB5C);
        const t = g.at(x + 1, y - 1);
        if (t >= 0x64 and t <= 0x65) {
            if (x < g.w - 2 and y < g.h - 2 and
                g.isSeaOrShoal(x, y) and g.at(x + 2, y) == 0x27 and
                g.isSeaOrShoal(x, y - 1) and g.isSeaOrShoal(x, y + 2) and
                g.isSeaOrShoal(x + 1, y + 2) and g.isSeaOrShoal(x + 2, y + 2))
            {
                if (!callOverlayUpdate(x, y, 0x0800DC8B)) return;
            }
        } else if (t >= 0x24 and t <= 0x25) {
            if (x < g.w - 2 and y < g.h - 2 and
                g.isSeaOrShoal(x, y) and g.at(x + 2, y + 2) == 0x67 and
                g.isSeaOrShoal(x + 1, y) and g.isSeaOrShoal(x + 2, y) and
                g.isSeaOrShoal(x, y - 1) and (g.isSeaOrShoal(x, y + 2) or g.isSeaOrShoal(x + 2, y + 2)))
            {
                if (!callOverlayUpdate(x, y, 0x0800DBF7)) return;
            }
        }
    }

    // Section 8: (x, y-1)
    {
        const g = MapGrid.init(0x0800DD64, 0x0800DD68, 0x0800DD6C);
        const t = g.at(x, y - 1);
        if (t >= 0x24 and t <= 0x25) {
            if (x > 0 and x < g.w - 1 and y < g.h - 2 and
                g.isSeaOrShoal(x, y) and g.at(x + 1, y + 2) == 0x67 and
                g.isSeaOrShoal(x - 1, y) and g.isSeaOrShoal(x + 1, y) and
                g.isSeaOrShoal(x - 1, y - 1) and g.isSeaOrShoal(x - 1, y + 2))
            {
                if (!callOverlayUpdate(x - 1, y, 0x0800DE0B)) return;
            }
        } else if (t == 0x27) {
            if (x > 0 and x < g.w - 1 and y < g.h - 2 and
                !g.isSeaOrShoal(x, y) and !g.isRange64_65(x - 1, y + 2) and
                g.isSeaOrShoal(x - 1, y) and g.isSeaOrShoal(x + 1, y) and
                g.isSeaOrShoal(x + 1, y - 1) and g.isSeaOrShoal(x + 1, y + 2))
            {
                if (!callOverlayUpdate(x - 1, y, 0x0800DD61)) return;
            }
        }
    }

    // Section 9: (x-1, y-1)
    {
        const g = MapGrid.init(0x0800DE70, 0x0800DE74, 0x0800DE78);
        const t = g.at(x - 1, y - 1);
        if (t == 0x27) {
            if (x > 1 and y < g.h - 2 and
                !g.isSeaOrShoal(x, y) and !g.isRange64_65(x - 2, y + 2) and
                !g.isSeaOrShoal(x - 2, y) and !g.isSeaOrShoal(x - 1, y) and
                !g.isSeaOrShoal(x, y - 1) and (g.isSeaOrShoal(x, y + 2) or g.isSeaOrShoal(x - 2, y + 2)))
            {
                if (!callOverlayUpdate(x - 2, y, 0x0800DFA5)) return;
            }
        } else if (t >= 0x24 and t <= 0x25) {
            if (x > 1 and y < g.h - 2 and
                !g.isSeaOrShoal(x, y) and g.at(x, y + 2) == 0x67 and
                g.isSeaOrShoal(x - 2, y) and g.isSeaOrShoal(x - 1, y) and
                g.isSeaOrShoal(x - 2, y - 1) and g.isSeaOrShoal(x - 2, y + 2))
            {
                if (!callOverlayUpdate(x - 2, y, 0x0800E01B)) return;
            }
        }
    }

    // Section 10: (x-1, y)
    {
        const g = MapGrid.init(0x0800E040, 0x0800E044, 0x0800E048);
        const t = g.at(x - 1, y);
        if (t == 0x27) {
            if (x > 1 and y > 0 and y < g.h - 1 and
                !g.isSeaOrShoal(x, y) and g.isRange64_65(x - 2, y - 1) and
                g.isSeaOrShoal(x - 2, y - 1) and g.isSeaOrShoal(x - 1, y - 1) and
                g.isSeaOrShoal(x, y - 1))
            {
                if (!callOverlayUpdate(x - 2, y - 1, 0x0800E0EF)) return;
            }
        } else if (t == 0x67) {
            if (x > 1 and y > 0 and y < g.h - 1 and
                g.isSeaOrShoal(x, y) and g.isRange24_25(x - 2, y - 1) and
                g.isSeaOrShoal(x, y - 1) and g.isSeaOrShoal(x - 1, y - 1) and
                g.isSeaOrShoal(x - 2, y - 1))
            {
                if (!callOverlayUpdate(x - 2, y - 1, 0x0800E18B)) return;
            }
        }
    }

    // Section 11: (x-1, y-1)
    {
        const g = MapGrid.init(0x0800E1B8, 0x0800E1BC, 0x0800E1C0);
        const t = g.at(x - 1, y - 1);
        if (t > 0x65) {
            if (t == 0x67 and x > 1 and y > 1 and
                !g.isSeaOrShoal(x, y) and !g.isRange24_25(x - 2, y - 2) and
                !g.isSeaOrShoal(x, y - 2) and !g.isSeaOrShoal(x, y - 1) and
                !g.isSeaOrShoal(x - 1, y) and !g.isSeaOrShoal(x - 2, y))
            {
                if (!callOverlayUpdate(x - 2, y - 2, 0x0800E301)) return;
            }
        } else if (t < 0x64 and t == 0x27) {
            if (x > 1 and y > 1 and
                !g.isSeaOrShoal(x, y) and !g.isRange64_65(x - 2, y) and
                !g.isSeaOrShoal(x - 2, y - 2) and !g.isSeaOrShoal(x - 1, y - 2) and
                !g.isSeaOrShoal(x, y - 2) and !g.isSeaOrShoal(x, y - 1))
            {
                if (!callOverlayUpdate(x - 2, y - 2, 0x0800E26B)) return;
            }
        } else if (t >= 0x64 and t <= 0x65) {
            if (x > 1 and y > 1 and
                !g.isSeaOrShoal(x, y) and g.at(x, y - 2) == 0x27 and
                !g.isSeaOrShoal(x - 2, y - 2) and !g.isSeaOrShoal(x - 2, y - 1) and
                !g.isSeaOrShoal(x - 2, y) and !g.isSeaOrShoal(x - 1, y))
            {
                if (!callOverlayUpdate(x - 2, y - 2, 0x0800E38F)) return;
            }
        }
    }

    rt.recompReturn(lr);
}

pub fn mapAutotileEmitBandAAbi() callconv(.c) void {
    if (!abi.enter(0x0800CAB8)) return;
    const lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);

    const a = autotilePhaseA(x, y) orelse return;
    _ = autotilePhaseB(x, y, a.r7, a.r8, a.r9, a.r10, a.skip_r10) orelse return;
    autotilePhaseC(x, y, lr);
}

pub fn mapAutotileEmitBandBAbi() callconv(.c) void {
    if (!abi.enter(0x0800CC02)) return;
    @panic("unreachable mid-function autotile entry: mapAutotileEmitBandBAbi");
}

pub fn mapAutotileUpdateRegionAAbi() callconv(.c) void {
    if (!abi.enter(0x0800D214)) return;
    @panic("unreachable mid-function autotile entry: mapAutotileUpdateRegionAAbi");
}

pub fn mapAutotileUpdateRegionBAbi() callconv(.c) void {
    if (!abi.enter(0x0800D4B2)) return;
    @panic("unreachable mid-function autotile entry: mapAutotileUpdateRegionBAbi");
}

pub fn mapAutotileUpdateRegionCAbi() callconv(.c) void {
    if (!abi.enter(0x0800D920)) return;
    @panic("unreachable mid-function autotile entry: mapAutotileUpdateRegionCAbi");
}

pub fn mapAutotileUpdateRegionDAbi() callconv(.c) void {
    if (!abi.enter(0x0800DE60)) return;
    @panic("unreachable mid-function autotile entry: mapAutotileUpdateRegionDAbi");
}
