//! Random map generator, terrain passes, and minimap border helpers (relocated from `menu/`).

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
const tile_grid = @import("tile_grid.zig");

pub fn menuBuildRandomMapGridAbi() callconv(.c) void {
    if (!abi.enter(0x08003938)) return;
    const saved_lr = rt.r[14];
    if (!abi.call(unit.records.clearAllUnitSlots, 0x0800393F)) return;
    abi.write8(abi.read32(abi.read32(0x08003990)) +% 0x13, 0);
    const ws_ptr = abi.read32(0x08003994);
    const ws = abi.read32(ws_ptr);
    abi.write16(ws +% 0, 0x1E);
    abi.write16(ws +% 2, 0x14);
    abi.write16(ws +% 0x10, 0);
    const row_off_lit = abi.read32(0x08003998);
    var y: u32 = 0;
    while (true) : (y += 1) {
        const w_cur = abi.read32(ws_ptr);
        abi.write16(w_cur +% row_off_lit +% (y << 1), @truncate(abi.read16(w_cur +% 0) *% y));
        if (@as(i32, @bitCast(y + 1)) >= @as(i32, abi.read16(w_cur +% 2))) break;
    }
    const mode = abi.read16(abi.read32(abi.read32(0x0800399C))) & (0xC0 << 2);
    if (mode == (0xC0 << 2)) {
        if (!abi.call(menuMapGenCopyAndBorderAbi, 0x08003989)) return;
        if (!abi.call(menuMapTileOverlayWrapAbi, 0x0800398D)) return;
    } else if (mode == (0x80 << 2)) {
        if (!abi.call(menuMapGenTerrainPassAAbi, 0x080039CD)) return;
        if (!abi.call(menuMapTileOverlayWrapAbi, 0x080039D1)) return;
    } else if (mode == (0x80 << 1)) {
        if (!abi.call(menuMapGenTerrainPassBAbi, 0x080039B5)) return;
        if (!abi.call(menuMapTileOverlayWrapAbi, 0x080039B9)) return;
    } else {
        if (!abi.call(math.advanceRngAbi, 0x080039BF)) return;
        rt.r[1] = 0x64;
        if (!abi.call(bios.modAbi, 0x080039C5)) return;
        if (@as(i32, @bitCast(rt.r[0])) <= 0x1D) {
            if (!abi.call(menuMapGenTerrainPassBAbi, 0x080039D7)) return;
            if (!abi.call(menuMapTileOverlayWrapAbi, 0x080039DB)) return;
        } else {
            if (!abi.call(menuMapGenTerrainPassAAbi, 0x080039CD)) return;
            if (!abi.call(menuMapTileOverlayWrapAbi, 0x080039D1)) return;
        }
    }
    if (!abi.call(map.terrain.rebuildMapPropertyLists, 0x080039DF)) return;
    if (!abi.call(map.minimap.mapMinimapColStepAbi, 0x080039E3)) return;
    if (!abi.call(map.minimap.mapMinimapStateInitAbi, 0x080039E7)) return;
    abi.write8(abi.read32(abi.read32(0x080039F4)) +% 0x12, @truncate(rt.r[0]));
    rt.recompReturn(saved_lr);
}

pub fn menuMapTileOverlayStepAbi() callconv(.c) void {
    if (!abi.enter(0x08003B6C)) return;
    const saved_lr = rt.r[14];
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const kind: i32 = @bitCast(rt.r[2]);
    if (kind == 3) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        if (!abi.call(map.viewport.mapTileOverlayChainBAbi, 0x08003C69)) return;
    } else if (kind == 7) {
        const ws = abi.read32(abi.read32(0x08003BE0));
        const max_x: i32 = @as(i32, abi.read16(ws +% 0)) - 1;
        const row_lit = abi.read32(0x08003BE4);
        const grid_lit = abi.read32(0x08003BE8);
        const row = abi.read16(ws +% row_lit +% (@as(u32, @bitCast(y)) << 1));
        if (x < max_x) {
            const t = abi.read8(ws +% grid_lit +% (row +% 1 +% @as(u32, @bitCast(x))));
            if (t == 1 or t == 0xD) {
                rt.r[0] = @bitCast(x + 1);
                rt.r[1] = @bitCast(y);
                if (!abi.call(tile_grid.menuTileGridCommitWriteAbi, 0x08003BB7)) return;
            }
        }
        if (x > 0) {
            const ws2 = abi.read32(abi.read32(0x08003BE0));
            const row2 = abi.read16(ws2 +% row_lit +% (@as(u32, @bitCast(y)) << 1));
            const t = abi.read8(ws2 +% grid_lit +% (row2 -% 1 +% @as(u32, @bitCast(x))));
            if (t == 1 or t == 0xD) {
                rt.r[0] = @bitCast(x - 1);
                rt.r[1] = @bitCast(y);
                if (!abi.call(tile_grid.menuTileGridCommitWriteAbi, 0x08003C53)) return;
            }
        }
    } else if (kind == 1 and (x & 1) != 0) {
        const ws = abi.read32(abi.read32(0x08003C54));
        const max_y: i32 = @as(i32, abi.read16(ws +% 2)) - 1;
        const row_lit = abi.read32(0x08003C58);
        const grid_lit = abi.read32(0x08003C5C);
        if (y > 0) {
            const row_up = abi.read16(ws +% row_lit +% (@as(u32, @bitCast(y - 1)) << 1));
            const t = abi.read8(ws +% grid_lit +% row_up +% @as(u32, @bitCast(x)));
            if (t == 7 or t == 0xD) {
                rt.r[0] = @bitCast(x);
                rt.r[1] = @bitCast(y);
                if (!abi.call(tile_grid.menuTileGridCommitWriteAbi, 0x08003C21)) return;
            }
        }
        if (y < max_y) {
            const ws2 = abi.read32(abi.read32(0x08003C54));
            const row_dn = abi.read16(ws2 +% row_lit +% (@as(u32, @bitCast(y + 1)) << 1));
            const t = abi.read8(ws2 +% grid_lit +% row_dn +% @as(u32, @bitCast(x)));
            if (t == 7 or t == 0xD) {
                rt.r[0] = @bitCast(x);
                rt.r[1] = @bitCast(y);
                if (!abi.call(tile_grid.menuTileGridCommitWriteAbi, 0x08003C53)) return;
            }
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn menuMapMinimapBorderStepAbi() callconv(.c) void {
    if (!abi.enter(0x08003CD4)) return;
    const saved_lr = rt.r[14];
    const x: i32 = @min(@as(i32, @bitCast(rt.r[0])), 0x1D);
    const y: i32 = @min(@as(i32, @bitCast(rt.r[1])), 0x13);
    const val = rt.r[2];
    const ws = abi.read32(abi.read32(0x08003D20));
    const row_lit = abi.read32(0x08003D24);
    const tile_lit = abi.read32(0x08003D28);
    const row = abi.read16(ws +% row_lit +% (@as(u32, @bitCast(y)) << 1));
    abi.write16(ws +% tile_lit +% ((row +% @as(u32, @bitCast(x))) << 1), @truncate(val));
    const vi: i32 = @bitCast(val);
    if (vi == 0x20) {
        abi.write8(ws +% abi.read32(0x08003D58) +% row +% @as(u32, @bitCast(x)), 3);
    } else if (vi == 1) {
        abi.write8(ws +% abi.read32(0x08003D44) +% row +% @as(u32, @bitCast(x)), @truncate(val));
    } else if (vi == 0x2A) {
        rt.r[0] = @bitCast(x);
        rt.r[1] = @bitCast(y);
        if (!abi.call(tile_grid.menuTileGridOverlayRenderAbi, 0x08003D9D)) return;
    } else if (vi == 0x87) {
        const grid_addr = ws +% abi.read32(0x08003D90) +% row +% @as(u32, @bitCast(x));
        if (abi.read8(grid_addr) != 4) {
            abi.write8(grid_addr, 4);
            const ws2 = abi.read32(abi.read32(0x08003D20));
            const row2 = abi.read16(ws2 +% row_lit +% (@as(u32, @bitCast(y)) << 1));
            abi.write16(ws2 +% tile_lit +% ((row2 +% @as(u32, @bitCast(x))) << 1), @truncate(val));
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y);
            if (!abi.call(map.minimap.mapMinimapBorderAndTilesDrawAbi, 0x08003D8F)) return;
        }
    }
    rt.recompReturn(saved_lr);
}

fn callMenuMapMinimapBorderStep(x: u32, y: u32, tile_val: u32, comptime ret_addr: u32) void {
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = tile_val;
    _ = abi.call(menuMapMinimapBorderStepAbi, ret_addr);
}

fn callMenuMapMinimapBorderWrap(x: u32, y: u32, h: u32, w: u32, tile_val: u32, comptime ret_addr: u32) void {
    abi.write32(rt.r[13], tile_val);
    rt.r[0] = x;
    rt.r[1] = y;
    rt.r[2] = h;
    rt.r[3] = w;
    _ = abi.call(menuMapMinimapBorderWrapAbi, ret_addr);
}

pub fn menuMapMinimapBorderWrapAbi() callconv(.c) void {
    if (!abi.enter(0x08003DAC)) return;
    const saved_lr = rt.r[14];
    const cx: i32 = @bitCast(rt.r[0]);
    const cy: i32 = @bitCast(rt.r[1]);
    const w: i32 = @bitCast(rt.r[2]);
    const h: i32 = @bitCast(rt.r[3]);
    const tile_val = abi.read32(rt.r[13]);

    var y: i32 = @max(@as(i32, 0), cy - @divFloor(h, 2));
    var rem_h = h;
    while (rem_h > 0) : (rem_h -= 1) {
        var x: i32 = @max(@as(i32, 0), cx - @divFloor(w, 2));
        var rem_w = w;
        const next_y = y + 1;
        while (rem_w > 0) : (rem_w -= 1) {
            if (w > 3 or h > 3) {
                const on_y_edge = (rem_h == h or rem_h == 1);
                const on_x_edge = (rem_w == w or rem_w == 1);
                if (!(on_y_edge and on_x_edge)) {
                    callMenuMapMinimapBorderStep(@bitCast(x), @bitCast(y), tile_val, 0x08003E21);
                }
            } else if (w == 3) {
                callMenuMapMinimapBorderStep(@bitCast(x), @bitCast(y), tile_val, 0x08003E05);
            }
            x += 1;
            const map_hdr = abi.read32(abi.read32(0x08003E54));
            const map_w: i32 = @intCast(abi.read16(map_hdr +% 0x0));
            if (x >= map_w) break;
        }
        y = next_y;
        const map_hdr = abi.read32(abi.read32(0x08003E54));
        const map_h: i32 = @intCast(abi.read16(map_hdr +% 0x2));
        if (y >= map_h) break;
    }
    rt.recompReturn(saved_lr);
}

fn nextRngPair(max0: u32, min0: u32, comptime ret0: u32) u32 {
    rt.r[0] = max0;
    rt.r[1] = min0;
    _ = math.nextRngCall(ret0);
    return rt.r[0];
}

fn stampRandomBorderPatch(x: u32, y: u32, comptime ret_h: u32, comptime ret_w: u32, comptime ret_wrap: u32) void {
    const h = nextRngPair(0x4, 0x2, ret_h);
    const w = nextRngPair(0x6 -% h, 0x2, ret_w);
    callMenuMapMinimapBorderWrap(x, y, h, w, 0x20, ret_wrap);
}

fn placeRandomTerrainPatch(
    target_count: i32,
    x_max: u32,
    x_min: u32,
    y_max: u32,
    y_min: u32,
    grid_arg: u32,
    tile_id: u32,
    comptime ret_x: u32,
    comptime ret_y: u32,
    comptime ret_grid: u32,
    comptime ret_refresh: u32,
) void {
    var placed: i32 = 0;
    var tries: i32 = 0x64;
    while (tries > 0) : (tries -= 1) {
        const tx = nextRngPair(x_max, x_min, ret_x);
        const ty = nextRngPair(y_max, y_min, ret_y);
        const map_hdr = abi.read32(abi.read32(0x0800448C));
        const row_off: u32 = abi.read16(map_hdr +% abi.read32(0x08004490) +% (ty << 1));
        const cell = abi.read8(map_hdr +% abi.read32(0x08004498) +% row_off +% tx);
        if (cell == 1) {
            rt.r[0] = tx;
            rt.r[1] = ty;
            rt.r[2] = grid_arg;
            _ = map.terrain.readTileGridCall(ret_grid);
            rt.r[0] = tx;
            rt.r[1] = ty;
            rt.r[2] = tile_id;
            _ = abi.call(tile_grid.menuTileGridFullRefreshAbi, ret_refresh);
            placed += 1;
        }
        if (placed > target_count) break;
    }
}

fn popMapGenFrame() void {
    rt.r[13] +%= 0x8;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn finishRngStepC(prev_cnt: i32) void {
    var extra = @as(i32, 0xC) - prev_cnt;
    while (extra > 0) : (extra -= 1) {
        const px = nextRngPair(0x1C, 0x2, 0x080043E7);
        const py = nextRngPair(0x12, 0x2, 0x080043F1);
        stampRandomBorderPatch(px, py, 0x080043FB, 0x08004407, 0x08004417);
    }
    const target_placed: i32 = @bitCast(nextRngPair(0x64, 0x50, 0x08004425));
    placeRandomTerrainPatch(target_placed, 0x1A, 0x4, 0x10, 0x4, 0x4, 0x87, 0x08004433, 0x0800443D, 0x08004465, 0x0800446F);
}

fn finishRngStepB(limit: i32) void {
    placeRandomTerrainPatch(limit, 0x1D, 0x0, 0x13, 0x0, 0x3, 0x20, 0x0800433F, 0x08004349, 0x08004371, 0x0800437B);
    var rem: i32 = @bitCast(nextRngPair(0xA, 0x7, 0x0800438F));
    const prev_cnt = rem;
    while (rem > 0) : (rem -= 1) {
        const px = nextRngPair(0x1C, 0x2, 0x0800439F);
        const py = nextRngPair(0x12, 0x2, 0x080043A9);
        stampRandomBorderPatch(px, py, 0x080043B3, 0x080043BF, 0x080043CF);
    }
    finishRngStepC(prev_cnt);
}

fn finishRngStepA(rem_init: i32) void {
    var rem = rem_init;
    if (rem > 0) {
        var x = nextRngPair(0x1E, 0x0, 0x080042F3);
        var y = nextRngPair(0x1E, 0x0, 0x080042FD);
        var max0: u32 = 0xC;
        var min0: u32 = 0x4;
        while (true) {
            const h = nextRngPair(max0, min0, 0x08004307);
            const w = nextRngPair(0x10 -% h, 0x4, 0x08004313);
            callMenuMapMinimapBorderWrap(x, y, h, w, 0x1, 0x08004323);
            rem -= 1;
            if (rem <= 0) break;
            x = nextRngPair(0x1E, 0x0, 0x080042F3);
            y = nextRngPair(0x1E, 0x0, 0x080042FD);
            max0 = 0xC;
            min0 = 0x4;
        }
    }
    const limit: i32 = @bitCast(nextRngPair(0x64, 0x5A, 0x08004331));
    finishRngStepB(limit);
}

pub fn menuMapGenRngStepCAbi() callconv(.c) void {
    if (!abi.enter(0x080043A6)) return;
    var x = rt.r[6];
    var y = rt.r[0];
    var rem: i32 = @bitCast(rt.r[7]);
    const prev_cnt: i32 = @bitCast(rt.r[8]);

    while (true) {
        stampRandomBorderPatch(x, y, 0x080043B3, 0x080043BF, 0x080043CF);
        rem -= 1;
        if (rem <= 0) break;
        x = nextRngPair(0x1C, 0x2, 0x0800439F);
        y = nextRngPair(0x12, 0x2, 0x080043A9);
    }
    finishRngStepC(prev_cnt);
    popMapGenFrame();
}

pub fn menuMapGenCopyAndBorderAbi() callconv(.c) void {
    if (!abi.enter(0x0800449C)) return;
    const saved_lr = rt.r[14];
    const tile_table = abi.read32(0x080044C0);
    var pattern_ptr = abi.read32(0x080044C4);

    var y: u32 = 0;
    while (true) : (y += 1) {
        const map_hdr = abi.read32(abi.read32(0x080044C8));
        const map_h: u32 = abi.read16(map_hdr +% 0x2);
        if (@as(i32, @bitCast(y)) >= @as(i32, @bitCast(map_h))) break;

        var x: u32 = 0;
        while (true) : (x += 1) {
            const cur_hdr = abi.read32(abi.read32(0x0800452C));
            const map_w: u32 = abi.read16(cur_hdr +% 0x0);
            if (@as(i32, @bitCast(x)) >= @as(i32, @bitCast(map_w))) break;

            const row_off: u32 = abi.read16(cur_hdr +% abi.read32(0x08004530) +% (y << 1));
            const cell_idx = row_off +% x;
            abi.write16(cur_hdr +% abi.read32(0x08004534) +% (cell_idx << 1), 0x2A);
            abi.write8(cur_hdr +% abi.read32(0x08004538) +% cell_idx, 0x7);
        }
    }

    y = 0;
    while (true) : (y += 1) {
        const map_hdr = abi.read32(abi.read32(0x08004584));
        const map_h: u32 = abi.read16(map_hdr +% 0x2);
        if (@as(i32, @bitCast(y)) >= @as(i32, @bitCast(map_h))) break;

        var x: u32 = 0;
        while (true) : (x += 1) {
            const cur_hdr = abi.read32(abi.read32(0x08004584));
            const map_w: u32 = abi.read16(cur_hdr +% 0x0);
            if (@as(i32, @bitCast(x)) >= @as(i32, @bitCast(map_w))) break;

            const idx: u32 = abi.read8(pattern_ptr);
            pattern_ptr +%= 1;
            const tile_val: u32 = abi.read16(tile_table +% (idx << 1));
            callMenuMapMinimapBorderStep(x, y, tile_val, 0x0800455B);
        }
    }

    rt.recompReturn(saved_lr);
}

pub fn menuGenerateMapLayoutPassAbi() callconv(.c) void {
    if (!abi.enter(0x080039F8)) return;
    const saved_lr = rt.r[14];
    const mode: i32 = @bitCast(rt.r[0]);

    if (mode < 0) {
        _ = abi.call(menuBuildRandomMapGridAbi, 0x08003A0D);
        rt.recompReturn(saved_lr);
        return;
    }

    _ = abi.call(unit.records.clearAllUnitSlots, 0x08003A13);
    abi.write8(abi.read32(abi.read32(0x08003A78)) +% 0x13, 0);

    var y: u32 = 0;
    while (true) : (y += 1) {
        const map_hdr = abi.read32(abi.read32(0x08003A7C));
        const map_h: i32 = @intCast(abi.read16(map_hdr +% 0x2));
        if (@as(i32, @bitCast(y)) >= map_h) break;
        const map_w: u32 = abi.read16(map_hdr +% 0x0);
        abi.write16(map_hdr +% abi.read32(0x08003A80) +% (y << 1), @truncate(map_w *% y));
    }

    y = 0;
    while (true) : (y += 1) {
        const map_hdr = abi.read32(abi.read32(0x08003B64));
        const map_h: i32 = @intCast(abi.read16(map_hdr +% 0x2));
        if (@as(i32, @bitCast(y)) >= map_h) break;

        var x: u32 = 0;
        while (true) : (x += 1) {
            const cur_hdr = abi.read32(abi.read32(0x08003A7C));
            const map_w: i32 = @intCast(abi.read16(cur_hdr +% 0x0));
            if (@as(i32, @bitCast(x)) >= map_w) break;

            if (mode == 3) {
                rt.r[0] = x;
                rt.r[1] = y;
                rt.r[2] = 0x3;
                _ = map.terrain.readTileGridCall(0x08003AEF);
                rt.r[0] = x;
                rt.r[1] = y;
                _ = abi.call(map.viewport.mapTileOverlayWriteAndDispatchAbi, 0x08003AF7);
            } else if (mode == 1) {
                const row_off: u32 = abi.read16(cur_hdr +% abi.read32(0x08003AD8) +% (y << 1));
                const cell_idx = row_off +% x;
                abi.write16(cur_hdr +% abi.read32(0x08003ADC) +% (cell_idx << 1), 1);
                abi.write8(cur_hdr +% abi.read32(0x08003AE0) +% cell_idx, 1);
            } else if (mode == 4 or mode == 7) {
                const row_ptr_off = if (mode == 4) abi.read32(0x08003B58) else abi.read32(0x08003AA8);
                const tile_arr_off = if (mode == 4) abi.read32(0x08003B5C) else abi.read32(0x08003AAC);
                const tile_val: u16 = if (mode == 4) 0x87 else 0x2A;
                const row_off: u32 = abi.read16(cur_hdr +% row_ptr_off +% (y << 1));
                const cell_idx = row_off +% x;
                abi.write16(cur_hdr +% tile_arr_off +% (cell_idx << 1), tile_val);
                abi.write8(cur_hdr +% abi.read32(0x08003B60) +% cell_idx, @truncate(@as(u32, @bitCast(mode))));
            }
        }
    }

    _ = abi.call(map.terrain.rebuildMapPropertyLists, 0x08003B3B);
    _ = abi.call(map.minimap.mapMinimapColStepAbi, 0x08003B3F);
    _ = abi.call(map.minimap.mapMinimapStateInitAbi, 0x08003B43);
    abi.write8(abi.read32(abi.read32(0x08003B68)) +% 0x12, @truncate(rt.r[0]));
    rt.recompReturn(saved_lr);
}

pub fn menuMapGenRngStepAAbi() callconv(.c) void {
    if (!abi.enter(0x08004302)) return;
    var x = rt.r[6];
    var y = rt.r[5];
    var max0 = rt.r[0];
    var min0 = rt.r[1];
    var rem: i32 = @bitCast(rt.r[7]);

    while (true) {
        const h = nextRngPair(max0, min0, 0x08004307);
        const w = nextRngPair(0x10 -% h, 0x4, 0x08004313);
        callMenuMapMinimapBorderWrap(x, y, h, w, 0x1, 0x08004323);
        rem -= 1;
        if (rem <= 0) break;
        x = nextRngPair(0x1E, 0x0, 0x080042F3);
        y = nextRngPair(0x1E, 0x0, 0x080042FD);
        max0 = 0xC;
        min0 = 0x4;
    }

    const limit: i32 = @bitCast(nextRngPair(0x64, 0x5A, 0x08004331));
    finishRngStepB(limit);
    popMapGenFrame();
}

pub fn menuMapGenRngStepBAbi() callconv(.c) void {
    if (!abi.enter(0x08004332)) return;
    finishRngStepB(@bitCast(rt.r[8]));
    popMapGenFrame();
}

fn fillMapDefaultSea(hdr_lit: u32, row_off_lit: u32, tile_off_lit: u32, terr_off_lit: u32) void {
    var y: u32 = 0;
    while (true) : (y += 1) {
        const map_hdr = abi.read32(abi.read32(hdr_lit));
        const map_h: i32 = @intCast(abi.read16(map_hdr +% 0x2));
        if (@as(i32, @bitCast(y)) >= map_h) break;
        var x: u32 = 0;
        while (true) : (x += 1) {
            const cur_hdr = abi.read32(abi.read32(hdr_lit));
            const map_w: i32 = @intCast(abi.read16(cur_hdr +% 0x0));
            if (@as(i32, @bitCast(x)) >= map_w) break;
            const row_off: u32 = abi.read16(cur_hdr +% abi.read32(row_off_lit) +% (y << 1));
            const cell_idx = row_off +% x;
            abi.write16(cur_hdr +% abi.read32(tile_off_lit) +% (cell_idx << 1), 0x2A);
            abi.write8(cur_hdr +% abi.read32(terr_off_lit) +% cell_idx, 0x7);
        }
    }
}

fn readCellTerrain(map_hdr: u32, row_off_lit: u32, terr_off_lit: u32, x: u32, y: u32) u8 {
    const row_off: u32 = abi.read16(map_hdr +% abi.read32(row_off_lit) +% (y << 1));
    return abi.read8(map_hdr +% abi.read32(terr_off_lit) +% row_off +% x);
}

fn stampWrappedPatchLoop(
    count: i32,
    x_max: u32,
    x_min: u32,
    y_max: u32,
    y_min: u32,
    h_max: u32,
    h_min: u32,
    w_sum: u32,
    w_min: u32,
    tile_val: u32,
    comptime ret_x: u32,
    comptime ret_y: u32,
    comptime ret_h: u32,
    comptime ret_w: u32,
    comptime ret_wrap: u32,
) void {
    var rem = count;
    while (rem > 0) : (rem -= 1) {
        const px = nextRngPair(x_max, x_min, ret_x);
        const py = nextRngPair(y_max, y_min, ret_y);
        const h = nextRngPair(h_max, h_min, ret_h);
        const w = nextRngPair(w_sum -% h, w_min, ret_w);
        callMenuMapMinimapBorderWrap(px, py, h, w, tile_val, ret_wrap);
    }
}

pub fn menuMapGenTerrainPassAAbi() callconv(.c) void {
    if (!abi.enter(0x08003E58)) return;
    const saved_lr = rt.r[14];
    rt.r[13] -%= 0x8;

    fillMapDefaultSea(0x080040D0, 0x080040D4, 0x080040D8, 0x080040DC);

    const sea_cnt1: i32 = @bitCast(nextRngPair(0xC, 0x8, 0x08003ED5));
    stampWrappedPatchLoop(sea_cnt1, 0x1C, 0x2, 0x12, 0x2, 0xA, 0x2, 0xC, 0x2, 0x1, 0x08003EE5, 0x08003EEF, 0x08003EF9, 0x08003F05, 0x08003F15);

    const sea_cnt2: i32 = @bitCast(nextRngPair(0xC, 0x8, 0x08003F23));
    stampWrappedPatchLoop(sea_cnt2, 0x1C, 0x2, 0x12, 0x2, 0xA, 0x4, 0xE, 0x4, 0x1, 0x08003F33, 0x08003F3D, 0x08003F47, 0x08003F53, 0x08003F63);

    const target1: i32 = @bitCast(nextRngPair(0x32, 0x28, 0x08003F71));
    placeRandomTerrainPatch(target1, 0x1A, 0x4, 0x10, 0x4, 0x3, 0x20, 0x08003F7F, 0x08003F89, 0x08003FB1, 0x08003FBB);

    const cnt3: i32 = @bitCast(nextRngPair(0x6, 0x3, 0x08003FCF));
    stampWrappedPatchLoop(cnt3, 0x1C, 0x2, 0x12, 0x2, 0x4, 0x1, 0x5, 0x1, 0x20, 0x08003FE1, 0x08003FEB, 0x08003FF5, 0x08004001, 0x08004011);

    const cnt4: i32 = 0x7 - cnt3;
    stampWrappedPatchLoop(cnt4, 0x1C, 0x2, 0x12, 0x2, 0x4, 0x2, 0x6, 0x2, 0x20, 0x0800402D, 0x08004037, 0x08004041, 0x0800404D, 0x0800405D);

    const target2: i32 = @bitCast(nextRngPair(0x32, 0x28, 0x0800406B));
    var placed2: i32 = 0;
    var tries2: i32 = 0x32;
    while (tries2 > 0) : (tries2 -= 1) {
        const tx = nextRngPair(0x1A, 0x4, 0x08004079);
        const ty = nextRngPair(0x10, 0x4, 0x08004083);
        const map_hdr = abi.read32(abi.read32(0x080040D0));
        if (readCellTerrain(map_hdr, 0x080040D4, 0x080040DC, tx, ty) == 1) {
            rt.r[0] = tx;
            rt.r[1] = ty;
            rt.r[2] = 0x4;
            _ = map.terrain.readTileGridCall(0x080040AB);
            rt.r[0] = tx;
            rt.r[1] = ty;
            rt.r[2] = 0x87;
            _ = abi.call(tile_grid.menuTileGridFullRefreshAbi, 0x080040B5);
            placed2 += 1;
        }
        if (placed2 > target2) break;
    }

    const target3: i32 = @bitCast(nextRngPair(0x32, 0x28, 0x080040C9));
    var placed3: i32 = 0;
    var tries3: i32 = 0x64;
    while (tries3 > 0) : (tries3 -= 1) {
        const tx = nextRngPair(0x1C, 0x2, 0x080040EF);
        const ty = nextRngPair(0x12, 0x2, 0x080040F9);
        rt.r[0] = tx;
        rt.r[1] = ty;
        _ = abi.call(map.viewport.mapTileBufferZeroFillAbi, 0x08004103);
        if (rt.r[0] != 0) {
            rt.r[0] = tx;
            rt.r[1] = ty;
            rt.r[2] = 0x13;
            _ = map.terrain.readTileGridCall(0x08004111);
            rt.r[0] = tx;
            rt.r[1] = ty;
            rt.r[2] = 0x168;
            _ = abi.call(tile_grid.menuTileGridFullRefreshAbi, 0x0800411D);
            placed3 += 1;
        }
        if (placed3 > target3) break;
    }

    var y: u32 = 1;
    while (true) : (y += 1) {
        const map_hdr = abi.read32(abi.read32(0x08004210));
        const map_h_lim: i32 = @as(i32, abi.read16(map_hdr +% 0x2)) - 1;
        if (@as(i32, @bitCast(y)) >= map_h_lim) break;

        var x: u32 = 1;
        while (true) : (x += 1) {
            const cur_hdr = abi.read32(abi.read32(0x08004210));
            const map_w_lim: i32 = @as(i32, abi.read16(cur_hdr +% 0x0)) - 1;
            if (@as(i32, @bitCast(x)) >= map_w_lim) break;

            const roll: i32 = @bitCast(nextRngPair(0xC8, 0x64, 0x0800413F));
            if (roll <= 0x95) continue;

            if (readCellTerrain(cur_hdr, 0x08004214, 0x08004218, x, y) != 1) continue;

            if (readCellTerrain(cur_hdr, 0x08004214, 0x08004218, x, y -% 1) == 7) {
                rt.r[0] = x;
                rt.r[1] = y -% 1;
                _ = abi.call(map.viewport.mapTileGridAndMenuSyncAbi, 0x08004183);
            }
            if (readCellTerrain(cur_hdr, 0x08004214, 0x08004218, x, y +% 1) == 7) {
                rt.r[0] = x;
                rt.r[1] = y +% 1;
                _ = abi.call(map.viewport.mapTileGridAndMenuSyncAbi, 0x080041A5);
            }
            if (readCellTerrain(cur_hdr, 0x08004214, 0x08004218, x -% 1, y) == 7) {
                rt.r[0] = x -% 1;
                rt.r[1] = y;
                _ = abi.call(map.viewport.mapTileGridAndMenuSyncAbi, 0x080041C5);
            }
            if (readCellTerrain(cur_hdr, 0x08004214, 0x08004218, x +% 1, y) == 7) {
                rt.r[0] = x +% 1;
                rt.r[1] = y;
                _ = abi.call(map.viewport.mapTileGridAndMenuSyncAbi, 0x080041E5);
            }
        }
    }

    rt.r[13] +%= 0x8;
    rt.recompReturn(saved_lr);
}

pub fn menuMapGenTerrainPassBAbi() callconv(.c) void {
    if (!abi.enter(0x0800421C)) return;
    const saved_lr = rt.r[14];
    rt.r[13] -%= 0x8;

    fillMapDefaultSea(0x0800448C, 0x08004490, 0x08004494, 0x08004498);

    const sea_cnt: i32 = @bitCast(nextRngPair(0x1E, 0x19, 0x08004299));
    stampWrappedPatchLoop(sea_cnt, 0x1E, 0x0, 0x1E, 0x0, 0xA, 0x6, 0x10, 0x6, 0x1, 0x080042A7, 0x080042B1, 0x080042BB, 0x080042C7, 0x080042D7);

    const rem: i32 = @bitCast(nextRngPair(0x1E, 0x19, 0x080042E5));
    finishRngStepA(rem);

    rt.r[13] +%= 0x8;
    rt.recompReturn(saved_lr);
}

pub fn menuMapTileOverlayWrapAbi() callconv(.c) void {
    if (!abi.enter(0x08003C70)) return;
    const saved_lr = rt.r[14];
    const ws_ptr = abi.read32(0x08003CC8);
    const row_lit = abi.read32(0x08003CCC);
    const grid_lit = abi.read32(0x08003CD0);
    var y: i32 = 0;
    while (y < @as(i32, abi.read16(abi.read32(ws_ptr) +% 2))) : (y += 1) {
        var x: i32 = 0;
        while (x < @as(i32, abi.read16(abi.read32(ws_ptr) +% 0))) : (x += 1) {
            const ws = abi.read32(ws_ptr);
            const row = abi.read16(ws +% row_lit +% (@as(u32, @bitCast(y)) << 1));
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y);
            rt.r[2] = abi.read8(ws +% grid_lit +% row +% @as(u32, @bitCast(x)));
            if (!abi.call(menuMapTileOverlayStepAbi, 0x08003CA9)) return;
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn menuMapGenFinishBorderAbi() callconv(.c) void {
    if (!abi.enter(0x08004554)) return;
    var x: i32 = @bitCast(rt.r[4]);
    var y: i32 = @bitCast(rt.r[5]);
    var next_y: i32 = @bitCast(rt.r[6]);
    var ptr = rt.r[9];
    var val = rt.r[2];
    const ws_ptr = abi.read32(0x08004584);
    var first = true;
    while (true) {
        if (!first) {
            if (y >= @as(i32, abi.read16(abi.read32(ws_ptr) +% 2))) break;
            x = 0;
            next_y = y + 1;
        }
        while (x < @as(i32, abi.read16(abi.read32(ws_ptr) +% 0))) : (x += 1) {
            if (!first) {
                val = abi.read16(rt.r[13] +% (@as(u32, abi.read8(ptr)) << 1));
                ptr +%= 1;
            }
            first = false;
            rt.r[0] = @bitCast(x);
            rt.r[1] = @bitCast(y);
            rt.r[2] = val;
            if (!abi.call(menuMapMinimapBorderStepAbi, 0x0800455B)) return;
        }
        y = next_y;
    }
    rt.r[13] +%= 0xC;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

