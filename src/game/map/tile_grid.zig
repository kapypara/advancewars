//! Map tile-grid, tile-attribute, and BG tilemap helpers (relocated from `menu/`).

const std = @import("std");
const rt = @import("runtime");
const abi = @import("../abi.zig");
const bios = @import("../bios.zig");
const battle = @import("../battle.zig");
const campaign = @import("../campaign.zig");
const co = @import("../co.zig");
const crt = @import("../crt.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hw = @import("../hw.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const menu = @import("../menu.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

/// Typed cross-module bridge refreshing a BG tile cell (`func_0800E738`).
pub inline fn refreshTileCellCall(comptime ret_addr: u32) bool {
    return abi.call(menuTileTableWriteStepAbi, ret_addr);
}

pub fn menuTileTableLookupDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x080012D0)) return;
    abi.fetches(18);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const base = abi.read32(abi.read32(0x080012F8));
    const row_off = abi.read16(base +% abi.read32(0x080012FC) +% (rt.r[1] << 1));
    const idx = (row_off +% rt.r[0]) << 1;
    rt.r[2] = abi.read16(base +% abi.read32(0x08001300) +% idx);
    if (!abi.call(menuTileTableEntryStepAAbi, 0x080012F1)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    menu.setup.popReturnValue();
}

pub fn menuTileGridTailCheckAbi() callconv(.c) void {
    if (!abi.enter(0x08000DF6)) return;
    abi.fetches(5);
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
}

pub fn menuTileRowHelperAbi() callconv(.c) void {
    if (!abi.enter(0x08001170)) return;
    rt.r[3] = rt.r[0] << 7;
    rt.r[2] = 0xE4 << 1;
    rt.r[0] = 0xE4 << 1;
    abi.retLr();
}

fn tileTableScan(key: i32, match_tbl: u32, ret_tbl: u32) i32 {
    var i: u32 = 0;
    while (i < 0x30) : (i += 1) {
        const off = i * 2;
        if (key == @as(i16, @bitCast(abi.read16(match_tbl +% off)))) {
            return @as(i16, @bitCast(abi.read16(ret_tbl +% off)));
        }
    }
    return -1;
}

fn tileTableEntryStepAWithKeyCheck(x: u32, y: u32, key: i32, key_tbl_init: u32, val_tbl_init: u32) i32 {
    var i: u32 = 0;
    while (i < 0x30) : (i += 1) {
        const off = i * 2;
        if (key == @as(i16, @bitCast(abi.read16(key_tbl_init +% off)))) {
            const val16 = abi.read16(val_tbl_init +% off);
            if (val16 == 0x21) {
                rt.r[0] = x;
                rt.r[1] = y +% 1;
                rt.r[2] = 3;
                if (!abi.call(menuTileGridDispatchCoreAbi, 0x080015BF)) return 0;
                if (rt.r[0] != 0) return 3;
            }
            return @as(i16, @bitCast(val16));
        }
    }
    return -1;
}

pub fn menuTileTableEntryStepAAbi() callconv(.c) void {
    if (!abi.enter(0x08001304)) return;
    const saved_lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y = rt.r[1];
    const key: i32 = @bitCast(rt.r[2]);
    const key_tbl = abi.read32(0x08001330);
    const val_tbl = key_tbl +% 0x62;
    if (x > 0) {
        const ws = abi.read32(abi.read32(0x08001364));
        const row = abi.read16(ws +% abi.read32(0x08001368) +% (y << 1));
        const tile = abi.read8(ws +% abi.read32(0x0800136C) +% (row -% 1 +% @as(u32, @bitCast(x)))) -% 3;
        if (tile <= 0x8B) {
            const target = abi.read32(abi.read32(0x08001370) +% @as(u32, tile) *% 4);
            switch (target & ~@as(u32, 1)) {
                0x080015A4 => {
                    rt.r[0] = @bitCast(tileTableEntryStepAWithKeyCheck(@bitCast(x), y, key, key_tbl, val_tbl));
                    rt.recompReturn(saved_lr);
                    return;
                },
                0x080015E4 => {},
                else => {
                    dispatch.awre_cpu_bx(target | 1);
                    return;
                },
            }
        }
        rt.r[0] = @bitCast(tileTableScan(key, val_tbl, key_tbl));
    } else {
        rt.r[0] = @bitCast(tileTableScan(key, val_tbl, key_tbl));
    }
    rt.recompReturn(saved_lr);
}

pub fn menuTileTableEntryStepCAbi() callconv(.c) void {
    if (!abi.enter(0x08001604)) return;
    const x: i32 = @bitCast(rt.r[0]);
    const y = rt.r[1];
    const key: i32 = @bitCast(rt.r[2]);
    const val_tbl = abi.read32(0x08001630);
    const key_tbl = val_tbl +% 0x62;
    if (x > 0) {
        const ws = abi.read32(abi.read32(0x08001660));
        const row = abi.read16(ws +% abi.read32(0x08001664) +% (y << 1));
        const tile = abi.read8(ws +% abi.read32(0x08001668) +% (row -% 1 +% @as(u32, @bitCast(x)))) -% 3;
        if (tile <= 0x8B) {
            const target = abi.read32(abi.read32(0x0800166C) +% @as(u32, tile) *% 4);
            switch (target & ~@as(u32, 1)) {
                0x080018A0 => {
                    rt.r[0] = @bitCast(tileTableScan(key, val_tbl, key_tbl));
                    abi.retLr();
                    return;
                },
                0x080018C8 => {},
                else => {
                    dispatch.awre_cpu_bx(target | 1);
                    return;
                },
            }
        }
    }
    rt.r[0] = @bitCast(tileTableScan(key, key_tbl, val_tbl));
    abi.retLr();
}

fn tileCoordQuery(ws_lit: u32, row_lit: u32, grid_lit: u32, check_two: bool) void {
    const ws = abi.read32(abi.read32(ws_lit));
    const row = abi.read16(ws +% abi.read32(row_lit) +% (rt.r[1] << 1));
    const tile = abi.read8(ws +% abi.read32(grid_lit) +% row +% rt.r[0]);
    const matched = tile == 7 or tile == 0xD or tile == 0x13 or (check_two and tile == 2);
    rt.r[0] = if (matched) 0 else 1;
    abi.retLr();
}

pub fn menuTileCoordQueryAAbi() callconv(.c) void {
    if (!abi.enter(0x0800124C)) return;
    tileCoordQuery(0x08001280, 0x08001284, 0x08001288, false);
}

pub fn menuTileCoordQueryBAbi() callconv(.c) void {
    if (!abi.enter(0x0800128C)) return;
    tileCoordQuery(0x080012C4, 0x080012C8, 0x080012CC, true);
}

pub fn menuTileTableEntryStepBAbi() callconv(.c) void {
    if (!abi.enter(0x0800135A)) return;
    const target = abi.read32(abi.read32(0x08001370) +% rt.r[0]);
    const key: i32 = @bitCast(rt.r[5]);
    const res: i32 = switch (target & ~@as(u32, 1)) {
        0x080015A4 => tileTableEntryStepAWithKeyCheck(rt.r[6], rt.r[7], key, rt.r[3], rt.r[4]),
        0x080015E4 => tileTableScan(key, rt.r[4], rt.r[3]),
        else => {
            dispatch.awre_cpu_bx(target | 1);
            return;
        },
    };
    rt.r[0] = @bitCast(res);
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn menuTileGridDispatchCoreAbi() callconv(.c) void {
    if (!abi.enter(0x08000DAC)) return;
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const target: u8 = @truncate(rt.r[2]);
    if (x < 0 or y < 0) {
        rt.r[0] = 0;
        abi.retLr();
        return;
    }
    const ws = abi.read32(abi.read32(0x08000DD4));
    const w: i32 = @intCast(abi.read16(ws +% 0));
    const h: i32 = @intCast(abi.read16(ws +% 2));
    if (y > h - 1 or x > w - 1) {
        rt.r[0] = 0;
        abi.retLr();
        return;
    }
    const row = abi.read16(ws +% abi.read32(0x08000DFC) +% @as(u32, @bitCast(y)) *% 2);
    const val = abi.read8(ws +% abi.read32(0x08000E00) +% row +% @as(u32, @bitCast(x)));
    rt.r[0] = if (val == target) 1 else 0;
    abi.retLr();
}

pub fn menuTileTableWriteStepAbi() callconv(.c) void {
    if (!abi.enter(0x0800E738)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 8;
    abi.write32(rt.r[13], rt.r[4]);
    abi.write32(rt.r[13] +% 4, rt.r[5]);
    rt.r[4] = rt.r[0];
    rt.r[5] = rt.r[1];
    if (!map.terrain.writeTileGridCall(0x0800E743)) return;
    abi.fetches(6);
    rt.r[0] = rt.r[4];
    rt.r[1] = rt.r[5];
    if (!abi.call(menuTileTableLookupDispatchAbi, 0x0800E74B)) return;
    abi.fetches(7);
    rt.r[2] = rt.r[0];
    rt.r[0] = rt.r[4];
    rt.r[1] = rt.r[5];
    if (!map.terrain.writeTileGridCall(0x0800E755)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[5] = abi.read32(rt.r[13] +% 4);
    rt.r[13] +%= 8;
    abi.popReturn();
}

pub fn menuTileGridAttrWrapAbi() callconv(.c) void {
    if (!abi.enter(0x08007940)) return;
    const saved_lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const ws = abi.read32(abi.read32(0x080079D4));
    const max_x: i32 = @as(i32, abi.read16(ws +% 0)) - 1;
    const max_y: i32 = @as(i32, abi.read16(ws +% 2)) - 1;
    const rows = .{
        .{ .cond = y > 0, .ny = y - 1, .rets = .{ 0x08007959, 0x08007961, 0x08007975 } },
        .{ .cond = true, .ny = y, .rets = .{ 0x08007981, 0x08007989, 0x0800799D } },
        .{ .cond = y < max_y, .ny = y + 1, .rets = .{ 0x080079B5, 0x080079BD, 0x080079CF } },
    };
    inline for (rows) |row| {
        if (row.cond) {
            if (x > 0) {
                rt.r[0] = @bitCast(x - 1);
                rt.r[1] = @bitCast(row.ny);
                if (!abi.call(menuTileGridAttrStepAbi, row.rets[0])) return;
            }
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(row.ny);
            if (!abi.call(menuTileGridAttrStepAbi, row.rets[1])) return;
            if (x < max_x) {
                rt.r[0] = @bitCast(x + 1);
                rt.r[1] = @bitCast(row.ny);
                if (!abi.call(menuTileGridAttrStepAbi, row.rets[2])) return;
            }
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn menuTileGridOverlayRenderAbi() callconv(.c) void {
    if (!abi.enter(0x080079D8)) return;
    const saved_lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    rt.r[2] = 7;
    if (!abi.call(menuTileGridDispatchCoreAbi, 0x080079E5)) return;
    if (rt.r[0] != 0) {
        rt.recompReturn(saved_lr);
        return;
    }
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(menu.setup.menuResolveTileByteDispatchAbi, 0x080079F1)) return;
    if (rt.r[0] != 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(map.minimap.mapMinimapDispatchLoopAbi, 0x080079FD)) return;
    }
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(map.viewport.mapGridRowScanPrimaryAbi, 0x08007A05)) return;
    if (rt.r[0] != 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(map.viewport.mapGridBoundsCheckAbi, 0x08007A11)) return;
        if (rt.r[0] != 0) {
            rt.r[0] = x;
            rt.r[1] = y;
            rt.r[2] = 0x2A;
            if (!map.terrain.writeTileGridCall(0x08007A1F)) return;
        } else {
            rt.r[0] = x;
            rt.r[1] = y;
            rt.r[2] = 1;
            if (!abi.call(menuTileGridFullRefreshAbi, 0x08007A2B)) return;
        }
    }
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = 0x13;
    if (!abi.call(menuTileGridDispatchCoreAbi, 0x08007A35)) return;
    if (rt.r[0] != 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = 7;
        if (!map.terrain.readTileGridCall(0x08007A43)) return;
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = 0x2A;
        if (!map.terrain.writeTileGridCall(0x08007A4D)) return;
        rt.recompReturn(saved_lr);
        return;
    }
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(map.viewport.mapRenderTileModePrimaryAbi, 0x08007A57)) return;
    if (rt.r[0] != 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = 7;
        if (!map.terrain.readTileGridCall(0x08007A65)) return;
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(menuTileGridAttrStepAbi, 0x08007A6D)) return;
        rt.recompReturn(saved_lr);
        return;
    }
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = 7;
    if (!map.terrain.readTileGridCall(0x08007A79)) return;
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(menuTileGridAttrWrapAbi, 0x08007A81)) return;
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(map.viewport.mapGridFullLayerRefreshAbi, 0x08007A89)) return;
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(map.viewport.mapTileLayerPassAAbi, 0x08007A91)) return;
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(menuTileGridCommitWriteAbi, 0x08007A99)) return;
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(hw.renderMapTerrainOverlayAbi, 0x08007AA1)) return;
    rt.recompReturn(saved_lr);
}

pub fn menuTileGridWindowDrawAbi() callconv(.c) void {
    if (!abi.enter(0x08007E10)) return;
    const saved_lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    rt.r[2] = 1;
    if (!abi.call(menuTileGridDispatchCoreAbi, 0x08007E1D)) return;
    if (rt.r[0] != 0) {
        const ws = abi.read32(abi.read32(0x08007EDC));
        const row = abi.read16(ws +% abi.read32(0x08007EE0) +% (y << 1));
        const tile16 = abi.read16(ws +% abi.read32(0x08007EE4) +% ((row +% x) << 1));
        if (tile16 == 0x43 or tile16 == 3) {
            rt.r[0] = x;
            rt.r[1] = y +% 1;
            rt.r[2] = 3;
            if (!abi.call(menuTileGridDispatchCoreAbi, 0x08007E4D)) return;
            if (rt.r[0] == 0) {
                rt.r[0] = x;
                rt.r[1] = y;
                rt.r[2] = 1;
                if (!map.terrain.writeTileGridCall(0x08007E5B)) return;
            }
        }
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(menuTileTableLookupDispatchAbi, 0x08007E63)) return;
        rt.r[2] = rt.r[0];
        rt.r[0] = x;
        rt.r[1] = y;
        if (!map.terrain.writeTileGridCall(0x08007E6D)) return;
    }
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = 3;
    if (!abi.call(menuTileGridDispatchCoreAbi, 0x08007E77)) return;
    if (rt.r[0] != 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(map.viewport.mapTileOverlayWriteAndDispatchAbi, 0x08007E83)) return;
    }
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = 5;
    if (!abi.call(menuTileGridDispatchCoreAbi, 0x08007E8D)) return;
    if (rt.r[0] != 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(hw.drawBgTileWindowAbi, 0x08007E99)) return;
        rt.r[2] = rt.r[0];
        rt.r[0] = x;
        rt.r[1] = y;
        if (!map.terrain.writeTileGridCall(0x08007EA3)) return;
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(menuTileTableLookupDispatchAbi, 0x08007EAB)) return;
        rt.r[2] = rt.r[0];
        rt.r[0] = x;
        rt.r[1] = y;
        if (!map.terrain.writeTileGridCall(0x08007EB5)) return;
    }
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = 0xD;
    if (!abi.call(menuTileGridDispatchCoreAbi, 0x08007EBF)) return;
    if (rt.r[0] != 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(map.viewport.mapTileAttrEvalPrimaryAbi, 0x08007ECB)) return;
        if (@as(i16, @bitCast(@as(u16, @truncate(rt.r[0])))) < 0) {
            rt.r[0] = x;
            rt.r[1] = y;
            if (!abi.call(menuTileGridOverlayRenderAbi, 0x08007EDB)) return;
        } else {
            rt.r[2] = rt.r[0];
            rt.r[0] = x;
            rt.r[1] = y;
            if (!map.terrain.writeTileGridCall(0x08007EF1)) return;
        }
    }
    rt.recompReturn(saved_lr);
}

fn tileAttrEvalFinish(x: i32, y: i32, mask: u32, pop_frame: bool, saved_lr: u32) void {
    const ws2 = abi.read32(abi.read32(0x08007BEC));
    const row = abi.read16(ws2 +% abi.read32(0x08007BF0) +% (@as(u32, @bitCast(y)) << 1));
    const tile = abi.read8(ws2 +% abi.read32(0x08007BF4) +% row +% @as(u32, @bitCast(x)));
    var res: i32 = 0;
    if (tile == 0xD) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        if (!abi.call(map.viewport.mapTileAttrEvalPrimaryAbi, 0x08007BE7)) return;
        res = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    } else if (tile == 2) {
        res = -1;
    } else if (tile == 0xC) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        if (!abi.call(map.viewport.mapRenderTileModePrimaryAbi, 0x08007C0F)) return;
        res = if (rt.r[0] != 0) -1 else @as(i16, @bitCast(abi.read16(abi.read32(0x08007C20) +% (mask << 1))));
    } else {
        res = @as(i16, @bitCast(abi.read16(abi.read32(0x08007C38) +% (mask << 1))));
    }
    rt.r[0] = @bitCast(res);
    if (pop_frame) {
        abi.popRegsSeq(&.{ 3 });
        rt.r[8] = rt.r[3];
        abi.popRegsSeq(&.{ 4, 5, 6, 7 });
        abi.popRegsSeq(&.{ 1 });
        rt.r[15] = rt.r[1];
        rt.recompReturn(rt.r[1]);
    } else {
        rt.recompReturn(saved_lr);
    }
}

fn tileAttrEvalCore(x: i32, y: i32, force_top: bool, pop_frame: bool) void {
    const saved_lr = if (pop_frame) 0 else rt.r[14];
    var mask: u32 = 0;
    const ws = abi.read32(abi.read32(0x08007BEC));
    const max_x: i32 = @as(i32, abi.read16(ws +% 0)) - 1;
    const max_y: i32 = @as(i32, abi.read16(ws +% 2)) - 1;
    if (force_top or y > 0) {
        const ty = y - 1;
        if (x > 0) {
            rt.r[0] = @bitCast(x - 1);
            rt.r[1] = @bitCast(ty);
            if (!map.terrain.queryTileAttrCall(0x08007B27)) return;
            mask = rt.r[0] << 8;
        }
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(ty);
        if (!map.terrain.queryTileAttrCall(0x08007B31)) return;
        mask |= rt.r[0] << 7;
        if (x < max_x) {
            rt.r[0] = @bitCast(x + 1);
            rt.r[1] = @bitCast(ty);
            if (!map.terrain.queryTileAttrCall(0x08007B49)) return;
            mask |= rt.r[0] << 6;
        }
    }
    if (x > 0) {
        rt.r[0] = @bitCast(x - 1);
        rt.r[1] = @bitCast(y);
        if (!map.terrain.queryTileAttrCall(0x08007B59)) return;
        mask |= rt.r[0] << 5;
    }
    rt.r[0] = @bitCast(x);
    rt.r[1] = @bitCast(y);
    if (!map.terrain.queryTileAttrCall(0x08007B65)) return;
    mask |= rt.r[0] << 4;
    if (x < max_x) {
        rt.r[0] = @bitCast(x + 1);
        rt.r[1] = @bitCast(y);
        if (!map.terrain.queryTileAttrCall(0x08007B7F)) return;
        mask |= rt.r[0] << 3;
    }
    if (y < max_y) {
        const by = y + 1;
        if (x > 0) {
            rt.r[0] = @bitCast(x - 1);
            rt.r[1] = @bitCast(by);
            if (!map.terrain.queryTileAttrCall(0x08007B9D)) return;
            mask |= rt.r[0] << 2;
        }
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(by);
        if (!map.terrain.queryTileAttrCall(0x08007BA9)) return;
        mask |= rt.r[0] << 1;
        if (x < max_x) {
            rt.r[0] = @bitCast(x + 1);
            rt.r[1] = @bitCast(by);
            if (!map.terrain.queryTileAttrCall(0x08007BC1)) return;
            mask |= rt.r[0];
        }
    }
    tileAttrEvalFinish(x, y, mask, pop_frame, saved_lr);
}

pub fn menuTileAttrEvalModeAAbi() callconv(.c) void {
    if (!abi.enter(0x08007B08)) return;
    tileAttrEvalCore(@bitCast(rt.r[0]), @bitCast(rt.r[1]), false, false);
}

pub fn menuTileAttrEvalModeBAbi() callconv(.c) void {
    if (!abi.enter(0x08007B1E)) return;
    tileAttrEvalCore(@bitCast(rt.r[4]), @bitCast(rt.r[7]), true, true);
}

fn commitNeighborCell(nx: i32, ny: i32, comptime eval_ret: u32, comptime write_ret: u32, comptime draw_ret: u32) bool {
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!abi.call(menuTileAttrEvalModeAAbi, eval_ret)) return false;
    rt.r[2] = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))))));
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!map.terrain.writeTileGridCall(write_ret)) return false;
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!abi.call(menuTileGridWindowDrawAbi, draw_ret)) return false;
    return true;
}

pub fn menuTileGridCommitWriteAbi() callconv(.c) void {
    if (!abi.enter(0x08007CC4)) return;
    const saved_lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const ws = abi.read32(abi.read32(0x08007E0C));
    const max_x: i32 = @as(i32, abi.read16(ws +% 0)) - 1;
    const max_y: i32 = @as(i32, abi.read16(ws +% 2)) - 1;
    const rows = .{
        .{ .cond = y > 0, .ny = y - 1, .center = true, .l = .{ 0x08007CE3, 0x08007CEF, 0x08007CF7 }, .c = .{ 0x08007CFF, 0x08007D0B, 0x08007D13 }, .r = .{ 0x08007D29, 0x08007D35, 0x08007D3D } },
        .{ .cond = true, .ny = y, .center = false, .l = .{ 0x08007D4B, 0x08007D57, 0x08007D5F }, .c = .{ 0, 0, 0 }, .r = .{ 0x08007D77, 0x08007D83, 0x08007D8B } },
        .{ .cond = y < max_y, .ny = y + 1, .center = true, .l = .{ 0x08007DA7, 0x08007DB3, 0x08007DBB }, .c = .{ 0x08007DC3, 0x08007DCF, 0x08007DD7 }, .r = .{ 0x08007DED, 0x08007DF9, 0x08007E01 } },
    };
    inline for (rows) |row| {
        if (row.cond) {
            if (x > 0) {
                if (!commitNeighborCell(x - 1, row.ny, row.l[0], row.l[1], row.l[2])) return;
            }
            if (row.center) {
                if (!commitNeighborCell(x, row.ny, row.c[0], row.c[1], row.c[2])) return;
            }
            if (x < max_x) {
                if (!commitNeighborCell(x + 1, row.ny, row.r[0], row.r[1], row.r[2])) return;
            }
        }
    }
    rt.recompReturn(saved_lr);
}

fn queryRefreshNeighborCell(nx: i32, ny: i32, comptime q_ret: u32, comptime r_ret: u32) bool {
    rt.r[0] = @bitCast(nx);
    rt.r[1] = @bitCast(ny);
    if (!map.terrain.queryTileAttrCall(q_ret)) return false;
    if (rt.r[0] != 0) {
        const ws = abi.read32(abi.read32(0x080080D4));
        const row = abi.read16(ws +% abi.read32(0x080080D8) +% (@as(u32, @bitCast(ny)) << 1));
        const tile16 = abi.read16(ws +% abi.read32(0x080080DC) +% ((row +% @as(u32, @bitCast(nx))) << 1));
        rt.r[0] = @bitCast(nx);
        rt.r[1] = @bitCast(ny);
        rt.r[2] = tile16;
        if (!abi.call(menuTileGridFullRefreshAbi, r_ret)) return false;
    }
    return true;
}

pub fn menuTileGridAttrQueryAbi() callconv(.c) void {
    if (!abi.enter(0x08007EF8)) return;
    const saved_lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const ws = abi.read32(abi.read32(0x080080D4));
    const max_x: i32 = @as(i32, abi.read16(ws +% 0)) - 1;
    const max_y: i32 = @as(i32, abi.read16(ws +% 2)) - 1;
    const rows = .{
        .{ .cond = y > 0, .ny = y - 1, .center = true, .l = .{ 0x08007F17, 0x08007F3F }, .c = .{ 0x08007F47, 0x08007F6D }, .r = .{ 0x08007F85, 0x08007FAD } },
        .{ .cond = true, .ny = y, .center = false, .l = .{ 0x08007FBB, 0x08007FE3 }, .c = .{ 0, 0 }, .r = .{ 0x08007FF9, 0x0800801F } },
        .{ .cond = y < max_y, .ny = y + 1, .center = true, .l = .{ 0x0800803B, 0x08008061 }, .c = .{ 0x08008069, 0x0800808F }, .r = .{ 0x080080A5, 0x080080CB } },
    };
    inline for (rows) |row| {
        if (row.cond) {
            if (x > 0) {
                if (!queryRefreshNeighborCell(x - 1, row.ny, row.l[0], row.l[1])) return;
            }
            if (row.center) {
                if (!queryRefreshNeighborCell(x, row.ny, row.c[0], row.c[1])) return;
            }
            if (x < max_x) {
                if (!queryRefreshNeighborCell(x + 1, row.ny, row.r[0], row.r[1])) return;
            }
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn menuTileWriteAndAttrAbi() callconv(.c) void {
    if (!abi.enter(0x08007AE8)) return;
    const saved_lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    if (!abi.call(menuTileAttrEvalModeAAbi, 0x08007AF3)) return;
    if (@as(i16, @bitCast(@as(u16, @truncate(rt.r[0])))) >= 0) {
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(map.terrain.setMapTerrainTile, 0x08007B03)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn menuTileGridModeWriteAbi() callconv(.c) void {
    if (!abi.enter(0x08007890)) return;
    const saved_lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    if (!abi.call(map.viewport.mapRenderTileModePrimaryAbi, 0x0800789B)) return;
    if (rt.r[0] == 0) {
        const ws = abi.read32(abi.read32(0x080078D4));
        const row = abi.read16(ws +% abi.read32(0x080078D8) +% (y << 1));
        const tile = abi.read8(ws +% abi.read32(0x080078DC) +% row +% x);
        if (tile != 0x13) {
            rt.r[0] = x;
            rt.r[1] = y;
            rt.r[2] = 0x2A;
            if (!map.terrain.writeTileGridCall(0x080078C5)) return;
            rt.r[0] = x;
            rt.r[1] = y;
            rt.r[2] = 7;
            if (!map.terrain.readTileGridCall(0x080078CF)) return;
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn menuTileGridAttrStepAbi() callconv(.c) void {
    if (!abi.enter(0x080078E0)) return;
    const saved_lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    if (!abi.call(menuTileAttrEvalModeAAbi, 0x080078EB)) return;
    var val: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    if (val == 0) {
        val = 0x2A;
    } else if (val < 0) {
        const ws = abi.read32(abi.read32(0x08007934));
        const row = abi.read16(ws +% abi.read32(0x08007938) +% (y << 1));
        if (abi.read8(ws +% abi.read32(0x0800793C) +% row +% x) == 7) {
            val = 0x2A;
        }
    }
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = @bitCast(val);
    if (!map.terrain.writeTileGridCall(0x0800791F)) return;
    if (val == 0x2A) {
        rt.r[0] = x;
        rt.r[1] = y;
        rt.r[2] = 7;
        if (!map.terrain.readTileGridCall(0x0800792D)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn menuTileWriteDirectAbi() callconv(.c) void {
    if (!abi.enter(0x08007AA8)) return;
    const saved_lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y = rt.r[1];
    if (!abi.call(menuTileTableLookupDispatchAbi, 0x08007AB3)) return;
    rt.r[2] = rt.r[0];
    rt.r[0] = @bitCast(x);
    rt.r[1] = y;
    if (!map.terrain.writeTileGridCall(0x08007ABD)) return;
    const max_x: i32 = @as(i32, abi.read16(abi.read32(abi.read32(0x08007AE4)) +% 0)) - 2;
    if (x < max_x) {
        rt.r[0] = @bitCast(x + 1);
        rt.r[1] = y;
        if (!abi.call(menuTileTableLookupDispatchAbi, 0x08007AD3)) return;
        rt.r[2] = rt.r[0];
        rt.r[0] = @bitCast(x + 1);
        rt.r[1] = y;
        if (!map.terrain.writeTileGridCall(0x08007ADD)) return;
    }
    rt.recompReturn(saved_lr);
}

pub fn menuTileFogClearEvalAbi() callconv(.c) void {
    if (!abi.enter(0x08007BB6)) return;
    const x: i32 = @bitCast(rt.r[4]);
    const y: i32 = @bitCast(rt.r[7]);
    var mask = rt.r[6];
    if (rt.CPU_N != rt.CPU_V) {
        rt.r[0] = @bitCast(x + 1);
        rt.r[1] = rt.r[5];
        if (!abi.call(map.terrain.isMapTileFogClear, 0x08007BC1)) return;
        mask |= rt.r[0];
    }
    tileAttrEvalFinish(x, y, mask, true, 0);
}

pub fn menuTileGridFullRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x08007C3C)) return;
    const saved_lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    const tile = rt.r[2];
    if (!map.terrain.writeTileGridCall(0x08007C49)) return;
    if (tile == 0x2A) {
        rt.recompReturn(saved_lr);
        return;
    }
    if (tile == 1) {
        rt.r[0] = x;
        rt.r[1] = y -% 1;
        rt.r[2] = 1;
        if (!abi.call(menuTileGridDispatchCoreAbi, 0x08007C5D)) return;
        if (rt.r[0] != 0) {
            rt.r[0] = x;
            rt.r[1] = y -% 1;
            rt.r[2] = 1;
            if (!map.terrain.writeTileGridCall(0x08007C6B)) return;
        }
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(map.viewport.mapTileLayerPassAAbi, 0x08007C73)) return;
    }
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(menuTileWriteDirectAbi, 0x08007C7B)) return;
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(menuTileGridCommitWriteAbi, 0x08007C83)) return;
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(map.viewport.mapGridFullLayerRefreshAbi, 0x08007C8B)) return;
    rt.recompReturn(saved_lr);
}

pub fn menuTileGridWriteBatchAbi() callconv(.c) void {
    if (!abi.enter(0x08007C90)) return;
    const saved_lr = rt.r[14];
    const x = rt.r[0];
    const y = rt.r[1];
    if (!map.terrain.writeTileGridCall(0x08007C9B)) return;
    rt.r[0] = x;
    rt.r[1] = y -% 1;
    rt.r[2] = 1;
    if (!abi.call(menuTileGridDispatchCoreAbi, 0x08007CA7)) return;
    if (rt.r[0] != 0) {
        rt.r[0] = x;
        rt.r[1] = y -% 1;
        rt.r[2] = 1;
        if (!map.terrain.writeTileGridCall(0x08007CB5)) return;
    }
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(menuTileWriteDirectAbi, 0x08007CBD)) return;
    rt.recompReturn(saved_lr);
}

